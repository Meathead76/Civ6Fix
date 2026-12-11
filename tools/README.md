# replay.py — offline check of the Civ6 gameplay database build

Rebuilds the gameplay database outside the game, in the order the game last tried to build it,
then checks foreign keys the way the game's validation does. It never writes to the game, the
workshop folder or the mod registry; its output goes to the system temp folder.

## Run

    python3 -I replay.py                       # what the last failed game start produced
    python3 -I replay.py --patch ..            # the same, with this patch mod's SQL inserted by LoadOrder
    python3 -I replay.py --patch .. --diff-file 99_Final   # row-count changes caused by one file

    python3 -I replay.py --base local/BaseGameplay.sqlite --snapshot local/failed-start-2026-12-10-1619 --patch ..
                                               # replay a saved failed start (works after a clean start too)
    python3 -I replay.py ... --query "select * from Civ6Fix_Removed"   # run SQL on the finished database
    python3 -I gen_sweep.py                    # regenerate ../SQL/98_Sweep.sql from the base schema

With `--patch`, an installed copy of the patch that is already in the log is replaced by the folder given.

Other options: `--base DB`, `--registry DB`, `--out DB`, `-v` (list every file), `--rollback`.
Needs only Python 3.12+ (standard library).

## What it reads

- `Logs/Modding.log`: the list and order of UpdateDatabase components and files from the most
  recent game start that ended in "Failed to apply updates to gameplay database".
- `Mods.sqlite`: which mod folder and LoadOrder each component belongs to.
- `Cache/DebugGameplay.sqlite` (`--base`): the unmodded base database the replay starts from.
- `Logs/Database.log`: only to compare its "Invalid Reference" lines with the replay's.

## What it assumes

- **A failed start is in the log.** After a successful start there is no failed section to replay
  and the script stops with an error.
- **The base database is really the base.** The game leaves the unmodded database in
  `Cache/DebugGameplay.sqlite` after a failed start (it rolls back to it). After a successful start
  that file holds the modded database instead; the script refuses it. Pass `--base` with a saved
  copy of the unmodded one in that case.
- **Types that come from the game DLL exist.** Effect, collection and requirement types of the
  expansions are not in any file, so references to them are not checked (about 422).
- **`Make_Hash` is a stand-in**, so hash values differ from the game's. Nothing checked depends on them.
- **A failing .sql file keeps the statements that ran before the failing one.** That matches the
  game; `--rollback` shows the other behaviour.
- **XML is read as the game reads it**: attributes may touch, values are trimmed, empty values are NULL.
  A file whose closing tags are missing is applied up to where it ends, with no error.
  XML `<Table>` schema elements are not supported.
- **Files a mod lists but does not ship are skipped**, as the game does.
- **Every `--patch` component is treated as active.** Its criteria in the modinfo are not evaluated,
  and the order among components with the same LoadOrder is not known.
- **Only the gameplay database is covered.** Lua, text, icons, art and the front-end database are not.

On 2026-12-10, with no patch, it reproduced Database.log exactly: 4 file errors and 24 distinct
invalid references (74 rows).

## tools/local/

`local/BaseGameplay.sqlite` is a copy of the game's unmodded gameplay database (Civilization VI
1.0.12.74, taken 2026-12-10), kept so the replay still works after a successful game start:

    python3 -I replay.py --base local/BaseGameplay.sqlite --patch ..

That folder holds a copy of Firaxis game data for local use only. It must never be published,
uploaded to the Workshop or committed; `local/.gitignore` excludes everything in it. A game update
makes the copy stale: replace it with a fresh `Cache/DebugGameplay.sqlite` taken after a failed start.

`local/failed-start-2026-12-10-1619/` holds Modding.log, Database.log and Mods.sqlite from the failed
start with patch version 1 and HiD's Military game mode on (load order of 324 components).
