# UI/overrides — optional add-on, local files only

Two fixes work by making the game pick a different copy of a script. Those scripts belong to
Firaxis and Sukritact, so **the files are not in this repository** and `.gitignore` keeps them out.
The published mod does not refer to them and works without them.

Add them only if you need the fix:

| Fix | Needed when |
|---|---|
| Production can be chosen again in a city (NOTES.md item 11) | Concise UI and Harmony in Diversity are both enabled |
| Backstop for Sukritact's Oceans sea resources (NOTES.md item 12) | YnAMP and Sukritact's Oceans are both enabled; usually not needed, the included script already fixes it |

## How to enable

1. Copy these four files from your own installation into this folder, at the paths shown:

| Put here | Copy from | Owner | Change it? |
|---|---|---|---|
| `firaxis/ProductionPanel.lua` | game: `Base/Assets/UI/Panels/ProductionPanel.lua` | Firaxis | no |
| `firaxis/CityPanel_Expansion1.lua` | game: `DLC/Expansion2/UI/Replacements/CityPanel_Expansion1.lua` | Firaxis | no |
| `sukritact/CityPanel.lua` | Workshop 939149009, Sukritact's Simple UI Adjustments: `UI/Common/CityPanel.lua` | Sukritact | no |
| `sukritact/Suk_ResourceGenerator.lua` | Workshop 2542898147, Sukritact's Oceans: `Lua/Suk_ResourceGenerator.lua` | Sukritact | **yes**, see below |

   Workshop mods are in `steamapps/workshop/content/289070/<Workshop ID>/`.

2. In your copy of `sukritact/Suk_ResourceGenerator.lua`, inside `function CanHaveResource` only:
   add this line directly after the `function` line

       local fCan = ResourceBuilder.OldCanHaveResource or ResourceBuilder.CanHaveResource

   and change both `ResourceBuilder.CanHaveResource(pPlot, iResource)` in that function to
   `fCan(pPlot, iResource)`.

3. Run `python3 tools/enable_overrides.py` from the mod folder. It adds the three import
   components to the `.modinfo` and refuses if a file is missing.

4. Quit the game fully and start it again.

These copies are for your own PC. Do not upload or share them without their owners' permission.
After a game update or an update of Sukritact's mods, copy the files again.
