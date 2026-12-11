# Civ6Fix Compatibility Patch

A Civilization VI mod that lets one large mod list (about 105 mods and DLC) load and play together.
It contains only small repairs: database rows, two short scripts and a final clean-up pass. It
does not include any file from the game or from another mod.

Built and tested on game version **1.0.12.74** (Windows build, run under Proton on Linux).

## What it fixes

| Clash | Result without the patch | What the patch does |
|---|---|---|
| GoldenAge Brave New World + Harmony in Diversity (HiD) | New game fails database validation | Repairs the rows both mods rewrite; where they disagree HiD wins (see content choices) |
| Sukritact's Preserves-- + HiD | Validation fails: HiD needs the Preserve district | Restores the Preserve; Preserves-- is in effect cancelled |
| Warfare Expanded + HiD "Military" game mode | Duplicate unit definitions, validation fails | Lets the Military mode versions of 11 units replace the earlier ones and keeps their tags, upgrades and replacements |
| YnAMP resource check + Sukritact's Oceans and HiD | Oceans sea resources not placed; HiD's guaranteed strategic resource near capitals fails | Puts the game's own resource-placement check back after map generation |
| Concise UI + HiD city and production panels | Production cannot be chosen in a city | HiD's panels win (needs local copies, see below) |
| Sukritact's Thomas Jefferson | His Diplomatic Favor bonus is never given (the script calls a function this game version lacks) | Grants the same +5 Favor through a modifier |
| Naval Tradition and Nanotechnology boosts (GoldenAge + HiD) | **Crash** (access violation) when an AI works towards the boost | Restores the missing unit / improvement |
| Anything else | A row that points at something missing fails validation; a boost missing what its kind needs can crash | Final sweep removes rows with broken references (481 foreign keys) and disarms broken boosts |

Each part only switches on when the mods it repairs are enabled.

## Install

1. Copy this folder into your Civ VI `Mods` folder as `Civ6Fix_Compatibility_Patch`:
   - Windows: `Documents\My Games\Sid Meier's Civilization VI\Mods\`
   - Linux / Proton: `~/.local/share/Steam/steamapps/compatdata/289070/pfx/drive_c/users/steamuser/Documents/My Games/Sid Meier's Civilization VI/Mods/`
2. Optional, for the Concise UI panel fix and the Oceans backstop: copy the files listed in
   [UI/overrides/README.md](UI/overrides/README.md) from your own game and Workshop folders.
   Without them, remove the three `ImportFiles` components and every `UI/overrides/...` line
   from the `.modinfo`, or the game will report missing files.
3. Enable **Civ6Fix Compatibility Patch** under Additional Content.
4. Quit the game fully and start it again. The game only reads a changed mod on a full restart.
5. Start a new game. (Database repairs also apply to an existing save; map changes such as
   Oceans resources need a new map.)

## Content choices

Where two mods want different things, one has to win. In short: Harmony in Diversity wins over
GoldenAge and over Preserves--, because it loads last and its scripts depend on its own data;
Military mode units win over the earlier versions; HiD's panels win over Concise UI's.
[NOTES.md](NOTES.md) lists every choice (14 items) and why.

## Honest limits

- Built around one mod list. Other combinations get only the general safety net.
- About half a day of play testing, up to turn 167 of one game.
- A memory leak in long sessions is **not solved**: memory grew from 12 GB to 28 GB over about 35
  turns in one session. Cause unknown. Restarting the game every hour or two avoids it.
- A few Harmony in Diversity script errors on city capture are left alone; they skip nothing that
  matters (see NOTES.md).
- The safety-net sweep deletes rows with broken references. That makes the game load, but the
  feature the row belonged to may be missing. Removed rows are recorded in the `Civ6Fix_Removed`
  table of the game's debug database.
- `tools/replay.py` rebuilds the database offline to check a change. It reproduces the game's
  loader closely but not perfectly; see [tools/README.md](tools/README.md).

## Credits

This patch exists only because of other people's mods. None of their files are included here.

- Harmony in Diversity, by the Harmony in Diversity team
- GoldenAge Brave New World, by its authors
- Sukritact's Preserves--, Oceans, Thomas Jefferson and Simple UI Adjustments, by Sukritact
- Yet (not) Another Maps Pack, by Gedemon
- Concise UI, by eudaimonia
- Warfare Expanded Complete, by Wolfdog (aka Hizkiyahu), KrumStrashni, siau2tie1, frontstrom and Zipprian
- JFD's Papal States: Pius IX, by JFD and Janboruta
- Sid Meier's Civilization VI, by Firaxis Games

## Licence

MIT for the files in this repository (see [LICENSE](LICENSE)). It does not cover the game or any
other mod.
