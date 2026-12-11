# Civ6Fix Compatibility Patch

A Civilization VI mod that lets a large mod list load and play together. It repairs database
clashes between mods (mainly Harmony in Diversity, GoldenAge Brave New World, Sukritact's mods and
YnAMP), removes leftover broken references so a new game passes validation, and fixes a few script
errors.

- Tested on game version 1.0.12.74 (Windows build under Proton) with one mod list.
- Every content choice and every fix is explained in [NOTES.md](NOTES.md).
- The offline checking tools are described in [tools/README.md](tools/README.md).

## Install

Copy this folder to `Documents/My Games/Sid Meier's Civilization VI/Mods/Civ6Fix_Compatibility_Patch`,
enable the mod, and fully restart the game.

## Not in this repository

- `UI/overrides/` holds copies of files that belong to Firaxis and Sukritact. They are needed for
  two of the fixes (NOTES.md items 11 and 12) but are not ours to publish. See
  `UI/overrides/README.md` for where each file comes from.
- `tools/local/` holds a copy of the game's database, logs and crash dumps.
