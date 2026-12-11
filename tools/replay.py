#!/usr/bin/env python3
"""Offline replay of Civ6's gameplay-database build, in the order Modding.log recorded.

usage: replay.py [--rollback] [--patch MODDIR] [--base DB] [--registry DB] [--out DB] [-v]
  --rollback roll a failing .sql file back completely. Default keeps the statements that ran
             before the failing one; only that default reproduces Database.log exactly.
  --patch    a mod folder whose .modinfo UpdateDatabase components are inserted by LoadOrder
"""
import os, re, sys, shutil, sqlite3, argparse, collections, tempfile
import xml.etree.ElementTree as ET

STEAM = os.path.expanduser("~/.local/share/Steam")
GAME = STEAM + "/steamapps/common/Sid Meier's Civilization VI"
APPDATA = STEAM + "/steamapps/compatdata/289070/pfx/drive_c/users/steamuser/AppData/Local/Firaxis Games/Sid Meier's Civilization VI"
LOGS = APPDATA + "/Logs"

ap = argparse.ArgumentParser()
ap.add_argument("--rollback", action="store_true")
ap.add_argument("--patch")
ap.add_argument("--base", default=APPDATA + "/Cache/DebugGameplay.sqlite", help="the unmodded base gameplay database")
ap.add_argument("--registry", default=APPDATA + "/Mods.sqlite", help="the game's mod registry")
ap.add_argument("--out", default=os.path.join(tempfile.gettempdir(), "civ6fix_replay", "work.sqlite"))
ap.add_argument("-v", action="store_true")
ap.add_argument("--query", action="append", default=[], help="SQL to run on the finished database before the check (repeatable)")
ap.add_argument("--snapshot", help="a folder holding Modding.log, Database.log and Mods.sqlite saved from a failed start, used instead of the live ones")
ap.add_argument("--diff-file", help="print per-table row-count changes caused by the file whose path contains this text")
args = ap.parse_args()


def resolve_ci(base, rel):
    """Case-insensitive path resolve (the game runs on a case-insensitive filesystem)."""
    cur = base
    for part in rel.replace("\\", "/").split("/"):
        if part in ("", "."):
            continue
        if part == "..":
            cur = os.path.dirname(cur)
            continue
        cand = os.path.join(cur, part)
        if not os.path.exists(cand):
            try:
                m = [e for e in os.listdir(cur) if e.lower() == part.lower()]
            except OSError:
                return None
            if not m:
                return None
            cand = os.path.join(cur, m[0])
        cur = cand
    return cur


# ---- 1. the applied UpdateDatabase components, in logged order (last game-start attempt) ----
if args.snapshot:
    LOGS = args.snapshot
    args.registry = os.path.join(args.snapshot, "Mods.sqlite")
lines = open(LOGS + "/Modding.log", encoding="utf-8", errors="replace").read().splitlines()
start = max(i for i, l in enumerate(lines) if "Modding Framework - Applying Components" in l
            and any("Failed to apply updates to gameplay database" in x for x in lines[i:]))
end = next(i for i in range(start, len(lines)) if "Failed to apply updates to gameplay database" in lines[i])
steps = []  # [name, [files]]
cur = None
for l in lines[start:end]:
    m = re.search(r"\] Applying Component - (.*) \((\w+)\)$", l)
    if m:
        cur = [m.group(1), []] if m.group(2) == "UpdateDatabase" else None
        if cur:
            steps.append(cur)
        continue
    m = re.search(r"\] UpdateDatabase - Loading (.*)$", l)
    if m and cur is not None:
        cur[1].append(m.group(1))

# ---- 2. map each component to its mod folder + LoadOrder through the game's own mod registry ----
reg = sqlite3.connect("file:" + args.registry.replace("?", "%3f") + "?mode=ro&immutable=1", uri=True)  # never written to
comp = collections.defaultdict(list)  # name -> [(rowid, moddir, loadorder, {files})]
for rowid, name, path in reg.execute(
        "select c.ComponentRowId, c.ComponentId, s.Path from Components c join Mods m using(ModRowId) "
        "join ScannedFiles s using(ScannedFileRowId) where c.ComponentType='UpdateDatabase'"):
    moddir = os.path.dirname(path.replace("S:", STEAM, 1).replace("C:", STEAM + "/steamapps/compatdata/289070/pfx/drive_c", 1))
    if not moddir.startswith("/"):  # official content is registered relative to the game binary folder
        moddir = os.path.normpath(os.path.join(GAME + "/Base/Binaries/Win64Steam", moddir))
    lo = reg.execute("select Value from ComponentProperties where ComponentRowId=? and Name='LoadOrder'", (rowid,)).fetchone()
    files = {r[0].lower() for r in reg.execute(
        "select f.Path from ComponentFiles cf join ModFiles f using(FileRowId) where cf.ComponentRowId=?", (rowid,))}
    comp[name].append((rowid, moddir, int(lo[0]) if lo else 0, files))

plan = []  # (loadorder, label, moddir, [files])
unresolved = []
used = set()
for name, files in steps:
    want = {f.lower() for f in files}
    c = [x for x in comp.get(name, []) if want <= x[3] and x[0] not in used]
    if not c:
        unresolved.append((name, files))
        continue
    # identical component name + file list in several mods: hand them out in registry order
    used.add(c[0][0])
    plan.append((c[0][2], name, c[0][1], files))
print(f"components: {len(steps)} logged, {len(plan)} resolved, {len(unresolved)} unresolved")
for u in unresolved:
    print("  UNRESOLVED", u)
los = [p[0] for p in plan]
print("log order is non-decreasing by LoadOrder:", all(a <= b for a, b in zip(los, los[1:])))

# ---- 3. optional patch mod, inserted by LoadOrder (after every existing component <= its order) ----
if args.patch:
    mi = [f for f in os.listdir(args.patch) if f.endswith(".modinfo")][0]
    root = ET.parse(os.path.join(args.patch, mi)).getroot()
    # an installed copy of the patch is already in the log: replace it with the folder given
    plan = [p for p in plan if os.path.realpath(p[2]) != os.path.realpath(args.patch)]
    for ud in root.find("InGameActions").findall("UpdateDatabase"):
        lo = int(ud.findtext("Properties/LoadOrder", "0"))
        files = [f.text.strip() for f in ud.findall("File")]
        idx = max([i for i, p in enumerate(plan) if p[0] <= lo], default=-1) + 1
        plan.insert(idx, (lo, "PATCH:" + ud.get("id"), args.patch, files))
        print(f"patch component {ud.get('id')} (LoadOrder {lo}) inserted at position {idx}/{len(plan)}")

# ---- 4. replay ----
os.makedirs(os.path.dirname(args.out), exist_ok=True)
shutil.copyfile(args.base, args.out)  # the game's "original state" database
_chk = sqlite3.connect(args.out)
if _chk.execute("select count(*) from Types where Type='DISTRICT_GOVERNMENT'").fetchone()[0]:
    sys.exit("--base already contains expansion/mod content, so it is not the unmodded base database. See tools/README.md.")
_chk.close()
db = sqlite3.connect(args.out, isolation_level=None)
for flag in ("SQLITE_DBCONFIG_DQS_DML", "SQLITE_DBCONFIG_DQS_DDL"):
    db.setconfig(getattr(sqlite3, flag), True)  # mods use "double-quoted" string literals
import zlib
db.create_function("Make_Hash", 1, lambda t: zlib.crc32(str(t).encode()) - 2**31, deterministic=True)  # stand-in for the game's hash
db.execute("PRAGMA foreign_keys=ON")  # cascades must fire, as they do in game
db.execute("BEGIN")
db.execute("PRAGMA defer_foreign_keys=ON")  # orphans are only judged at the end, as in game

_cols = {}
def coltypes(table):
    if table not in _cols:
        _cols[table] = {r[1].lower(): (r[2] or "").upper() for r in db.execute(f'PRAGMA table_info("{table}")')}
    return _cols[table]

def conv(table, col, val):
    if val is None:
        return None
    val = val.strip()  # the game trims XML values
    if val == "":
        return None  # and stores empty ones as NULL
    t = coltypes(table).get(col.lower(), "")
    if ("BOOL" in t or "INT" in t) and val.strip().lower() in ("true", "false"):
        return 1 if val.strip().lower() == "true" else 0
    return val

def fields(table, el):
    d = dict(el.attrib)
    for ch in el:
        d[ch.tag] = ch.text if ch.text is not None else ""
    return {k: conv(table, k, v) for k, v in d.items()}

def where(d):
    return " AND ".join(f'"{k}" IS ?' for k in d), list(d.values())

def run_xml(path):
    text = open(path, "rb").read().decode("utf-8-sig", errors="replace")
    # the game's XML reader tolerates attributes with no space between them
    text = re.sub(r'"(?=[A-Za-z_][A-Za-z0-9_]*=")', '" ', text)
    try:
        root = ET.fromstring(text)
    except ET.ParseError as e:
        if "no element found" not in str(e):
            raise
        # an unclosed file: the game logs nothing and applies what it read (checked against Database.log 2026-12-10)
        pp = ET.XMLPullParser(("start",))
        pp.feed(text)
        root = next(pp.read_events())[1]
    for tbl in root:
        t = tbl.tag
        if t in ("Table", "Index"):
            raise RuntimeError("XML schema element <%s> not supported by replay" % t)
        for op in tbl:
            if not isinstance(op.tag, str):
                continue
            if op.tag in ("Row", "Replace", "InsertOrIgnore"):
                d = fields(t, op)
                if not d:
                    continue
                verb = {"Row": "INSERT", "Replace": "INSERT OR REPLACE", "InsertOrIgnore": "INSERT OR IGNORE"}[op.tag]
                db.execute(f'{verb} INTO "{t}" ({",".join(chr(34)+k+chr(34) for k in d)}) VALUES ({",".join("?"*len(d))})',
                           list(d.values()))
            elif op.tag == "Update":
                w, s = op.find("Where"), op.find("Set")
                wd, sd = fields(t, w) if w is not None else {}, fields(t, s)
                wc, wv = where(wd)
                db.execute(f'UPDATE "{t}" SET {",".join(chr(34)+k+chr(34)+"=?" for k in sd)}' + (f" WHERE {wc}" if wd else ""),
                           list(sd.values()) + wv)
            elif op.tag == "Delete":
                wd = fields(t, op)
                wc, wv = where(wd)
                db.execute(f'DELETE FROM "{t}"' + (f" WHERE {wc}" if wd else ""), wv)
            else:
                raise RuntimeError(f"unknown XML op <{op.tag}> in <{t}>")

def run_sql(path):
    raw = open(path, "rb").read()
    text = raw.decode("utf-16") if raw[:2] in (b"\xff\xfe", b"\xfe\xff") else raw.decode("utf-8-sig", errors="replace")
    buf = ""
    for piece in re.split(r"(;)", text):
        buf += piece
        if piece == ";" and sqlite3.complete_statement(buf):
            db.execute(buf)
            buf = ""
    if re.sub(r"--[^\n]*|/\*.*?\*/", "", buf, flags=re.S).strip():
        db.execute(buf)

errors = []
missing = []
nfiles = 0
for lo, name, moddir, files in plan:
    for f in files:
        p = resolve_ci(moddir, f)
        nfiles += 1
        if not p:
            missing.append(f)  # listed in a modinfo but absent on disk; the game skips these silently
            continue
        watch = args.diff_file and args.diff_file in f
        if watch:
            tabs = [r[0] for r in db.execute("select name from sqlite_master where type='table'")]
            before = {t: db.execute(f'select count(*) from "{t}"').fetchone()[0] for t in tabs}
        db.execute("SAVEPOINT f")
        try:
            (run_xml if p.lower().endswith(".xml") else run_sql)(p)
        except Exception as e:
            errors.append((name, f, f"{type(e).__name__}: {e}"))
            if args.rollback or not p.lower().endswith(".sql"):
                db.execute("ROLLBACK TO f")
        db.execute("RELEASE f")
        if watch:
            for t in tabs:
                n = db.execute(f'select count(*) from "{t}"').fetchone()[0]
                if n != before[t]:
                    print(f"  DIFF {f}: {t} {before[t]} -> {n}")
        _cols.clear()
        if args.v:
            print(lo, name, f)

print(f"\nfiles replayed: {nfiles}")
print(f"files listed but absent on disk (skipped, as in game): {len(missing)}")
print(f"== load errors ({len(errors)})")
for name, f, e in errors:
    print(f"  [{name}] {f}: {e}")

# ---- 5. foreign-key validation, worded like Database.log ----
# effect/collection/requirement types of the expansions come from the game DLL
# ("Updating gameplay database with embedded GameCore data"), not from any file we can replay
ENGINE = {("DynamicModifiers", "EffectType"), ("DynamicModifiers", "CollectionType"), ("Requirements", "RequirementType")}
engine = 0
fk = collections.Counter()
fkl = {}
for table, rowid, parent, fkid in db.execute("PRAGMA foreign_key_check"):
    if (table, fkid) not in fkl:
        fkl[(table, fkid)] = [(r[3], r[4]) for r in db.execute(f'PRAGMA foreign_key_list("{table}")') if r[0] == fkid]
    for frm, to in fkl[(table, fkid)]:
        if parent == "Types" and (table, frm) in ENGINE:
            engine += 1
            continue
        try:
            val = db.execute(f'SELECT "{frm}" FROM "{table}" WHERE rowid=?', (rowid,)).fetchone()[0]
        except Exception:
            val = "?"
        fk[f'Invalid Reference on {table}.{frm} - "{val}" does not exist in {parent}'] += 1
for q in args.query:
    print("--", q)
    for r in db.execute(q):
        print("  ", "|".join(map(str, r)))
print(f"references to DLL-provided engine types not checked: {engine}")
# compare with what the game itself logged
game = collections.Counter(m.group(1) for m in re.finditer(r"\[Gameplay\] ERROR: (Invalid Reference .*)", open(LOGS + "/Database.log", errors="replace").read()))
if not args.patch:
    only_game = {k: v for k, v in game.items() if fk.get(k) != v}
    only_replay = {k: v for k, v in fk.items() if game.get(k) != v}
    print(f"== vs Database.log: game logged {len(game)} distinct / {sum(game.values())} rows; "
          f"{len(game) - len(only_game)} match exactly; {len(only_game)} game-only or count differs; {len(only_replay)} replay-only or count differs")
    for k, v in sorted(only_game.items()):
        print(f"  GAME   {v:3d} (replay {fk.get(k, 0)})  {k}")
    for k, v in sorted(only_replay.items()):
        if k not in game:
            print(f"  REPLAY {v:3d}  {k}")
print(f"== foreign key violations: {sum(fk.values())} rows, {len(fk)} distinct")
for k in sorted(fk):
    print(f"  {fk[k]:3d}  {k}")
# second, independent check: with the DLL-provided types filled in, SQLite itself must accept the commit
kinds = {"EffectType": "KIND_EFFECT", "CollectionType": "KIND_COLLECTION", "RequirementType": "KIND_REQUIREMENT"}
for (t, c) in ENGINE:
    db.execute(f'INSERT OR IGNORE INTO Types (Type, Kind) SELECT DISTINCT "{c}", ? FROM "{t}" WHERE "{c}" NOT IN (SELECT Type FROM Types)', (kinds[c],))
try:
    db.execute("COMMIT")
    print("sqlite commit with foreign keys enforced: accepted")
except sqlite3.IntegrityError as e:
    print("sqlite commit with foreign keys enforced: REFUSED -", e)
    if not fk:
        errors.append(("commit", "-", str(e)))
    db.execute("ROLLBACK")
print("\nRESULT:", "PASS (no load errors, no invalid references)" if not errors and not fk else
      f"FAIL ({len(errors)} load errors, {len(fk)} distinct invalid references)")
