# Civ6Fix Compatibility Patch — notes

Mod id `f51d953c-81f0-48ed-bc7e-8c00d20d429b`, version 1. Written 2026-12-10 for Civilization VI 1.0.12.74.

## What it is for

With Harmony in Diversity v2.2 (HiD), GoldenAge· Brave New World (GoldenAge) and Sukritact's
Preserves-- all enabled, starting a new game failed database validation and dropped back to the
main menu. This mod repairs those clashes. It changes no other mod's files.

Each part only runs when the mods it repairs are enabled:

| File | LoadOrder | Runs when |
|---|---|---|
| `SQL/01_RestorePreserve.sql` | 2 | Vietnam and Kublai Khan Pack + Preserves-- + HiD are all enabled |
| `SQL/02_BeforeHarmony.sql` | 16009 | GoldenAge + HiD are both enabled |
| `SQL/99_Final.sql` | 20000000 | always |

## Content choices (which mod wins)

1. **Preserve district: HiD wins, Preserves-- loses.** The Preserve district, Grove and Sanctuary
   are put back exactly as the Vietnam and Kublai Khan Pack defines them. Preserves-- is therefore
   cancelled while HiD is enabled: Preserves are in the game. HiD then applies its own changes to
   them (for example it ends up at cost 60, Grove 75, Sanctuary 160). The alternative, keeping them
   removed, would mean stripping HiD rows from 14+ files, and HiD's Lua scripts name these buildings.
2. **Mimar Sinan (Great Engineer): HiD wins.** GoldenAge's two effects (+2 culture, +2 science on a
   tile) are dropped; he has HiD's culture-bomb effect.
3. **Entertainment Complex, Water Park, Street Carnival, Water Street Carnival, Hippodrome trade
   route yields: HiD wins.** GoldenAge's culture and gold trade yields for these districts are
   dropped; each gives HiD's value (+3 gold as a domestic destination).
4. **Cathedral great work slots: HiD wins.** GoldenAge's relic slot is dropped; the Cathedral has
   HiD's 2 art slots and 1 music slot.
5. **Six beliefs GoldenAge removes are back, because HiD rebuilds them:** Holy Waters, Reliquaries,
   Warrior Monks (follower beliefs, HiD's versions) and Monument to the Gods, City Patron Goddess,
   God of the Forge (pantheons, vanilla name and text with HiD's effects).
   God of Healing stays removed; both mods remove it.
6. **Itinerant Preachers: HiD wins.** GoldenAge had made it a follower belief; it is an enhancer
   belief again, as HiD expects. It carries both HiD's and GoldenAge's effects.
7. **Statue of Zeus (HiD wonder): two pantheon bonuses are not doubled.** HiD's "double your
   pantheon" effect has no copy of GoldenAge's Hungary influence-token bonus or of the God of the
   Forge unit-production bonus (GoldenAge changed that bonus's requirement). Both were half-built
   rows that failed validation; `99_Final.sql` removes them. Every other pantheon bonus is doubled
   as HiD intends.

## Version 2 (2026-12-10): Military game mode and the safety net

8. **HiD's Military game mode wins for Composite Bowman and Reiter.** Warfare Expanded and HiD's
   Military mode both create `UNIT_COMPOSITE_BOWMAN` and `UNIT_REITER`. The clash made the game
   reject the mode's whole unit file, so its other nine units were never created and two leftover
   references (Velite, Armor Cavalry) failed validation. When the mode is on,
   `03_BeforeMilitaryMode.sql` clears those two IDs just before the mode's file so it loads in
   full; the two units then have the mode's stats, not Warfare Expanded's.
   `04_AfterMilitaryMode.sql` puts back the tags, upgrade paths and unique-unit links other mods
   had attached to them (for example Archer upgrades to Composite Bowman, Mamluk to Reiter),
   unless the mode set its own. With the mode off, both files do nothing and Warfare Expanded's
   units are untouched.
9. **Safety net: broken references are removed instead of stopping the game.** `98_Sweep.sql`
   runs after every mod and deletes any row that points at something that no longer exists
   (two passes, 481 base-game foreign keys). In the tested setup it removes one row: GoldenAge's
   Milestone add-on gives the Civil Engineering civic a prerequisite, but HiD deletes that civic.
   This is what lets a new mod or game-mode combination start instead of returning to the menu.
   The cost: the broken row's content is silently missing in game. Every removal is recorded in
   the table `Civ6Fix_Removed` of the gameplay database (after a successful start:
   `Cache/DebugGameplay.sqlite`), so it can be looked up and fixed properly. Tables that mods
   create themselves are not covered, and a file that fails to load (duplicate ID, typo) is
   still skipped by the game; the sweep only cleans up after it.

## Version 3 (2026-12-10): first successful start, one script repair

Version 2 started a game (2026-12-10 16:34, Seven Seas, 16 civilizations, 24 city-states, Military
mode on): Gameplay passed validation and all five parts applied.

10. **Phoenicia keeps its vanilla Move Capital project (HiD wins).** GoldenAge deletes
    `PROJECT_COTHON_CAPITAL_MOVE` and gives everyone a general Move Capital project instead. HiD's
    `CivilizationTraits.lua` looks the deleted project up while loading and stops there, which
    switched off the last ~900 lines of HiD's civilization-ability scripts for every game.
    `02_BeforeHarmony.sql` now restores the three vanilla rows, so the script loads. Phoenicia
    can therefore build both the Cothon project and GoldenAge's general one.

11. **Version 4: HiD's city panel and production panel win over Concise UI's.** In the version 2
    game no production could be chosen. Concise UI replaces the scripts `CityPanel.lua`,
    `CityPanel_Expansion1.lua` and `ProductionPanel.lua`; HiD's panels include those names but
    load HiD's own layouts, which lack Concise UI's controls (`ManageTileCheck`,
    `QueueOnDetault`), so both panels stopped while starting up. The patch now imports, after
    Concise UI, the scripts HiD's layouts were built for: the game's own `ProductionPanel.lua`
    and `CityPanel_Expansion1.lua` (Firaxis), and `CityPanel.lua` from Sukritact's Simple UI
    Adjustments (Sukritact). These are unmodified copies kept in `UI/overrides/`, local only and
    not to be published (see the README there); the owner approved the copies on 2026-12-10.
    Concise UI's own city-panel and production-queue extras are therefore not shown; the rest of
    Concise UI is untouched. Checked statically only: every control those scripts use exists in
    HiD's layouts. Seen working in game on 2026-12-10 (production can be chosen).

## Version 5 (2026-12-10): three script errors

12. **The game's own resource-placement check is put back after YnAMP's map generation.** YnAMP's
    `Override/AssignStartingPlots.lua` (lines 6222-6223) replaces `ResourceBuilder.CanHaveResource`
    with its own function and keeps the game's as `OldCanHaveResource`. After map generation its
    function fails at line 4621, for every later caller. Seen in the log: Sukritact's Oceans
    (`Suk_ResourceGenerator.lua`, its sea resources were not placed) and Harmony in Diversity
    (`Gameplay/Misc.lua:214`, the guaranteed strategic resource near each new city, 16 times).
    Two repairs:
    - `Scripts/Civ6Fix_ResourceBuilder.lua` (our own, 4 lines) puts the game's function back when
      gameplay scripts load. Only when YnAMP is enabled.
    - `UI/overrides/sukritact/Suk_ResourceGenerator.lua`: a **modified copy** of Sukritact's Oceans
      (Workshop 2542898147, author Sukritact) `Lua/Suk_ResourceGenerator.lua`, in case that script
      runs before ours. Changed only inside `function CanHaveResource` (original lines 109-115):
      two lines added after the `function` line (a comment and
      `local fCan = ResourceBuilder.OldCanHaveResource or ResourceBuilder.CanHaveResource`), and
      on original lines 111 and 113 `ResourceBuilder.CanHaveResource(pPlot, iResource)` became
      `fCan(pPlot, iResource)`. Local only, not to be published; approved by the owner on
      2026-12-10. Only when YnAMP and Sukritact's Oceans are both enabled.
    Side effect: YnAMP's region rules for resources (a resource limited to one part of a real-world
    map) are not applied to resources placed after map generation by those two mods.
    Sea resources need a new map; the strategic-resource repair applies to cities founded after a
    reload.
13. **Sukritact's Jefferson gets his Diplomatic Favor from a modifier.** His script
    (`Suk_Jefferson_CoreFunctions.lua:58`) calls `Player:ChangeDiplomaticFavor`, which this game
    version does not have, so the +5 Favor per technology and per Eureka was never given. The
    script is loaded by path and cannot be replaced, so `Scripts/Civ6Fix_Jefferson.lua` (our own)
    listens to the same two events and attaches `CIV6FIX_JEFFERSON_FAVOR` (`SQL/05_Jefferson.sql`,
    +5 Favor once, same shape as the game's `GOODY_DIPLOMACY_GRANT_FAVOR`). The original script
    still logs its error each time; that is now harmless. If a game update brings the function
    back, our script does nothing.

## Version 6 (2026-12-10): crash on turn 82

14. **Two half-rewritten boosts repaired, plus a safety net.** The game crashed on turn 82 during
    Egypt's (AI) turn: access violation reading address 0x14. The crash dump's call stack is inside
    the AI's "Seek Civic Boost" code in `GameCore_XP2`, at the instruction that reads the unit of a
    boost; the unit pointer was null. The boost was Naval Tradition: GoldenAge makes it "have 2
    Lighthouses" (`GoldenAge_Civics.sql:198`), then HiD changes only its kind to "own units"
    (`DL_Boosts.sql:11`, text "Own 1 Quadrireme"), leaving an own-units boost with no unit.
    `SQL/99_Final.sql` now:
    - gives Naval Tradition its Quadrireme back (HiD wins, matching its text);
    - gives Nanotechnology its Aluminum Mine back (HiD: "build an Aluminum Mine and own a
      Helicopter"; the mine was missing, the same kind of fault, waiting in the late game);
    - turns any other boost that still lacks what its kind needs into a boost with no trigger, so
      it cannot crash. This changes nothing in the unmodded game (checked).
    Logs and dump of the crash: `tools/local/crash-2026-12-10-1740/`.

Not changed: JFD's Pius IX script logs an error on load because it includes `Civ6Common.lua`, a
UI-only base game file, from a gameplay script. The failed include is skipped and the rest of the
script runs; it uses nothing from that file, so the error is noise.

## Known rough edges this patch does not try to fix

- GoldenAge and HiD both rewrite religion, great people, districts and governors. Where they do
  not collide outright, HiD silently overwrites GoldenAge because it loads later. Example: God of
  War is an enhancer belief (GoldenAge) carrying HiD's pantheon effects. The game loads; the
  balance is nobody's design.
- God of the Forge's unit-production bonus keeps GoldenAge's requirement (city follows a religion),
  so as a pantheon bonus it may not apply until a religion is present.
- "no such table: Suk_Resources" in Database.log (Localization) is still expected. It only affects
  Chinese text for the Suk Oceans game mode and does not block loading.

## How it was checked

Offline only. The game's own base database was copied and all 824 database files from the
enabled mods were replayed into it in the order Modding.log recorded, then foreign keys were
checked. Without this mod the replay reproduces Database.log exactly (4 file errors, 24 distinct
invalid references, 74 rows). With it: 0 file errors, 0 invalid references. It has not been run
in the game itself, and Lua scripts are not covered by that check.

Version 1 was then run in game (2026-12-10 16:19): all three parts applied and the 24 old invalid
references were gone, but the start failed on the Military mode clash above. Replaying that start:
1 file error and 3 invalid references with version 1 (identical to Database.log), 0 and 0 with
version 2 (901 files). Version 2 has not been run in the game yet.

Version 5 was checked offline only: Lua syntax of the three scripts, a mock run of the Jefferson
script (`AttachModifierByID` on a player is the call HiD's own scripts use), and
`SQL/05_Jefferson.sql` against the game's cached database. Seen working in game the same day:
Oceans placed its sea resources and HiD's strategic resources ran without errors. The Jefferson
script has not been exercised yet. Version 6 was seen working in game (the turn-82 save got past the
crash point).

## Published copy and the local add-on

The published `.modinfo` has no `UI/overrides` components, so the mod works as downloaded. Items 11
and 12's imports are an optional add-on: `UI/overrides/README.md` says which files to copy and
`tools/enable_overrides.py` adds the components. A PC that uses the add-on has a `.modinfo` that
differs from the published one in exactly those lines.

## Releasing a new version

The README's download link points at the latest GitHub release. Each new version needs a new
release with a ZIP named `Civ6Fix_Compatibility_Patch.zip`, built from the tracked files with no
top-level folder inside (`git archive --format=zip -o Civ6Fix_Compatibility_Patch.zip HEAD`), so
that Windows "Extract All" produces one correctly named folder.

## Removing it

Disable it in Additional Content, or delete this folder. Saves made with it enabled need it.
