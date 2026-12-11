# Civ6Fix Compatibility Patch

**[Download the latest version (ZIP)](https://github.com/Meathead76/Civ6Fix/releases/latest/download/Civ6Fix_Compatibility_Patch.zip)** · [install steps](#install-step-by-step-no-experience-needed)

A Civilization VI mod that lets one large mod list (about 105 mods and DLC) load and play together.
It contains only small repairs: database rows, two short scripts and a final clean-up pass. It
does not include any file from the game or from another mod, and it works as downloaded.

Built and tested on game version **1.0.12.74** (Windows build, run under Proton on Linux).

## Install (step by step, no experience needed)

You do not need to know anything about files or folders beyond these steps. It takes about five
minutes. These steps are for Windows; notes for Linux, Steam Deck and Mac follow.

**1. Download the patch**

- Click this link: **[Download Civ6Fix_Compatibility_Patch.zip](https://github.com/Meathead76/Civ6Fix/releases/latest/download/Civ6Fix_Compatibility_Patch.zip)**
- Your browser saves `Civ6Fix_Compatibility_Patch.zip`, normally in your **Downloads** folder.

(Do not use the green "Code > Download ZIP" button for installing. That ZIP has a different folder
name and needs renaming.)

**2. Unpack it**

- Open **File Explorer** (the yellow folder icon on the taskbar) and click **Downloads** on the left.
- Right-click `Civ6Fix_Compatibility_Patch.zip`, choose **Extract All...**, then click **Extract**.
- You now have a normal folder called `Civ6Fix_Compatibility_Patch`. That folder is the mod.
  Nothing needs renaming.
- Using 7-Zip or another tool instead? Choose "Extract to Civ6Fix_Compatibility_Patch\", not
  "Extract here".

**3. Move that folder into the game's Mods folder**

- Right-click the `Civ6Fix_Compatibility_Patch` folder (the folder, not the .zip) and choose **Cut**.
- Click in the address bar at the top of File Explorer (the box that shows where you are), paste
  this line exactly, and press Enter:

      %USERPROFILE%\Documents\My Games\Sid Meier's Civilization VI

  If Windows says it cannot find it, start Civilization VI once, quit, and try again. If it still
  fails, your Documents are probably in OneDrive; use
  `%USERPROFILE%\OneDrive\Documents\My Games\Sid Meier's Civilization VI` instead.
- Open the folder called **Mods**. If there is no Mods folder, right-click an empty area, choose
  **New > Folder** and name it `Mods`, then open it.
- Right-click an empty area and choose **Paste**.

When you are done it looks like this:

    Documents
      My Games
        Sid Meier's Civilization VI
          Mods
            Civ6Fix_Compatibility_Patch      <- the folder you moved
              Civ6Fix_Compatibility_Patch.modinfo
              SQL
              Scripts
              ...

**4. Switch it on in the game**

- Start Civilization VI.
- On the main menu choose **Additional Content**, then the **Mods** tab.
- Find **Civ6Fix Compatibility Patch** in the list and make sure it is enabled (ticked).
- **Quit the game completely and start it again.** The game only notices a new mod after a full
  restart. Going back to the main menu is not enough.

**5. Play**

- Start a **new game**. The repairs also apply to a saved game you load, but map changes (such as
  Sukritact's Oceans sea resources) only appear on a newly created map.

**How to tell it is working:** with the mods listed below, starting a game without the patch ends
with an error about the gameplay database and returns you to the menu. With the patch, the game
starts.

**To remove it:** untick it under Additional Content, or delete the
`Civ6Fix_Compatibility_Patch` folder from the Mods folder.

**To update it:** download the ZIP again from the same link, delete the old `Civ6Fix_Compatibility_Patch` folder
from the Mods folder, put the new one in its place the same way, and fully restart the game.

**Other systems**

- **Linux and Steam Deck (Proton):** the Mods folder is
  `~/.local/share/Steam/steamapps/compatdata/289070/pfx/drive_c/users/steamuser/Documents/My Games/Sid Meier's Civilization VI/Mods/`.
  The `.local` folder is hidden; switch on "show hidden files" in your file manager (Ctrl+H in
  most). A way to get close without typing: in Steam, right-click Civilization VI, choose
  **Manage > Browse local files**, go up two folders to `steamapps`, then open `compatdata`,
  `289070`, `pfx`, `drive_c`, `users`, `steamuser`, `Documents`, `My Games`.
- **Mac:** the Mods folder should be
  `~/Library/Application Support/Sid Meier's Civilization VI/Mods/`. Not tested on a Mac.

**If you know what you are doing:** `git clone` this repository into the Mods folder as
`Civ6Fix_Compatibility_Patch`, or use Code > Download ZIP and rename the `Civ6Fix-main` folder.

### If something goes wrong

- **The patch is not in the Mods list.** The folder is one level too deep or in the wrong place.
  Compare your folders with the picture in step 3: inside `Mods` there must be the folder
  `Civ6Fix_Compatibility_Patch`, and directly inside that the file
  `Civ6Fix_Compatibility_Patch.modinfo`. If there is a second folder in between, move the inner one
  up. Then restart the game.
- **Starting a game still returns to the main menu.** Check the patch is ticked and that you fully
  restarted the game after ticking it. If it still happens, your mod list has a clash this patch
  does not know about. Open an issue on this page (the **Issues** tab) and attach the three log
  files below.
- **Where the log files are.** In File Explorer's address bar paste
  `%LOCALAPPDATA%\Firaxis Games\Sid Meier's Civilization VI\Logs` and press Enter. If that folder
  does not exist, look for a `Logs` folder next to the `Mods` folder. Attach `Database.log`,
  `Modding.log` and `Lua.log`. The game overwrites them each time it starts, so copy them before
  restarting.
- **Never share `FiraxisLive.log`.** It is in the same folder and contains your 2K login token.

### Advanced and optional: Concise UI panels and the Oceans backstop

Beginners can skip this. Without it you miss only the two fixes named here.

Two fixes need copies of files that belong to Firaxis and Sukritact, so they are **not** in this
repository and are switched off in the published mod:

- Concise UI + Harmony in Diversity: production cannot be chosen in a city.
- A backstop for Sukritact's Oceans sea resources (the main fix for those is already included).

If you need them (this part does need some comfort with files), copy the files from your own
game and Workshop folders as described in
[UI/overrides/README.md](UI/overrides/README.md), then run `python3 tools/enable_overrides.py`
and restart the game.

## What it fixes

| Clash | Result without the patch | What the patch does |
|---|---|---|
| GoldenAge Brave New World + Harmony in Diversity (HiD) | New game fails database validation | Repairs the rows both mods rewrite; where they disagree HiD wins (see content choices) |
| Sukritact's Preserves-- + HiD | Validation fails: HiD needs the Preserve district | Restores the Preserve; Preserves-- is in effect cancelled |
| Warfare Expanded + HiD "Military" game mode | Duplicate unit definitions, validation fails | Lets the Military mode versions of 11 units replace the earlier ones and keeps their tags, upgrades and replacements |
| YnAMP resource check + Sukritact's Oceans and HiD | Oceans sea resources not placed; HiD's guaranteed strategic resource near capitals fails | Puts the game's own resource-placement check back after map generation |
| Concise UI + HiD city and production panels | Production cannot be chosen in a city | HiD's panels win (optional add-on, see Install) |
| Sukritact's Thomas Jefferson | His Diplomatic Favor bonus is never given (the script calls a function this game version lacks) | Grants the same +5 Favor through a modifier |
| Naval Tradition and Nanotechnology boosts (GoldenAge + HiD) | **Crash** (access violation) when an AI works towards the boost | Restores the missing unit / improvement |
| Anything else | A row that points at something missing fails validation; a boost missing what its kind needs can crash | Final sweep removes rows with broken references (481 foreign keys) and disarms broken boosts |

Each part only switches on when the mods it repairs are enabled.

## The mod list it was built for

The patch was built and tested with exactly this set enabled: all 35 official packs (both
expansions, the New Frontier Pass, the Leader Pass and the earlier civilization and scenario
packs) and the 63 Steam Workshop mods below, on game version 1.0.12.74. You do not need all of
them. Each repair only switches on when the mods it concerns are enabled, and the final safety
net runs for any mod list. It may help other setups that share these clashes, but it has only
been tested with this list. "Yes" marks the 9 mods the patch contains a specific repair for; the
rest were enabled during testing and only get the safety net.

<details>
<summary><b>Show the 63 Workshop mods</b></summary>

| Mod | Workshop ID | Patch repairs it? |
|---|---|---|
| [BD - Denser Vegetation (Standalone)](https://steamcommunity.com/sharedfiles/filedetails/?id=2115981252) | 2115981252 | tested alongside |
| [Better Builder Charges Tracking](https://steamcommunity.com/sharedfiles/filedetails/?id=2409116842) | 2409116842 | tested alongside |
| [Better Loading Screen (UI)](https://steamcommunity.com/sharedfiles/filedetails/?id=1579019534) | 1579019534 | tested alongside |
| [Better Report Screen (UI)](https://steamcommunity.com/sharedfiles/filedetails/?id=1312585482) | 1312585482 | tested alongside |
| [Better Trade Screen](https://steamcommunity.com/sharedfiles/filedetails/?id=873246701) | 873246701 | tested alongside |
| [CIVILIZATION IV: ST PETERS BASILICA](https://steamcommunity.com/sharedfiles/filedetails/?id=2511437298) | 2511437298 | tested alongside |
| [CIVITAS City-States](https://steamcommunity.com/sharedfiles/filedetails/?id=1331757859) | 1331757859 | tested alongside |
| [Colorized Historic Moments](https://steamcommunity.com/sharedfiles/filedetails/?id=1679150838) | 1679150838 | tested alongside |
| [Concise UI](https://steamcommunity.com/sharedfiles/filedetails/?id=1671978687) | 1671978687 | **yes** |
| [Detailed Map Tacks](https://steamcommunity.com/sharedfiles/filedetails/?id=2428969051) | 2428969051 | tested alongside |
| [Enhanced Camera](https://steamcommunity.com/sharedfiles/filedetails/?id=2484412297) | 2484412297 | tested alongside |
| [Enhanced Community FrontEnd](https://steamcommunity.com/sharedfiles/filedetails/?id=3145434774) | 3145434774 | tested alongside |
| [Enhanced Mod Manager](https://steamcommunity.com/sharedfiles/filedetails/?id=1601259406) | 1601259406 | tested alongside |
| [Enhanced Natural Wonders Selection](https://steamcommunity.com/sharedfiles/filedetails/?id=2273495829) | 2273495829 | tested alongside |
| [Environment Skin: Sid Meier’s Civilization](https://steamcommunity.com/sharedfiles/filedetails/?id=1702339134) | 1702339134 | tested alongside |
| [Envoy Quest List](https://steamcommunity.com/sharedfiles/filedetails/?id=2533189420) | 2533189420 | tested alongside |
| [Extended Diplomacy Ribbon](https://steamcommunity.com/sharedfiles/filedetails/?id=1360462633) | 1360462633 | tested alongside |
| [Extended Eras](https://steamcommunity.com/sharedfiles/filedetails/?id=2123444827) | 2123444827 | tested alongside |
| [Extended Policy Cards](https://steamcommunity.com/sharedfiles/filedetails/?id=2266952591) | 2266952591 | tested alongside |
| [Gift It To Me](https://steamcommunity.com/sharedfiles/filedetails/?id=1683750352) | 1683750352 | tested alongside |
| [GoldenAge· Brave New World](https://steamcommunity.com/sharedfiles/filedetails/?id=2209309479) | 2209309479 | **yes** |
| [GoldenAge· Infinity Pinnacle](https://steamcommunity.com/sharedfiles/filedetails/?id=2582452031) | 2582452031 | tested alongside |
| [Harmony in Diversity v2.2: Civ6 Plus](https://steamcommunity.com/sharedfiles/filedetails/?id=2465378070) | 2465378070 | **yes** |
| [Hillier Hills](https://steamcommunity.com/sharedfiles/filedetails/?id=2361535448) | 2361535448 | tested alongside |
| [Historicity++](https://steamcommunity.com/sharedfiles/filedetails/?id=870885310) | 870885310 | tested alongside |
| [JFD's Papal States](https://steamcommunity.com/sharedfiles/filedetails/?id=899279001) | 899279001 | tested alongside |
| [JFD's Papal States: Gregory I](https://steamcommunity.com/sharedfiles/filedetails/?id=1345483115) | 1345483115 | tested alongside |
| [JFD's Papal States: Pius IX](https://steamcommunity.com/sharedfiles/filedetails/?id=1586546671) | 1586546671 | tested alongside |
| [Latin American Resources](https://steamcommunity.com/sharedfiles/filedetails/?id=2155632734) | 2155632734 | tested alongside |
| [Leugi's Unique District Icons](https://steamcommunity.com/sharedfiles/filedetails/?id=882664162) | 882664162 | tested alongside |
| [NotificationClear](https://steamcommunity.com/sharedfiles/filedetails/?id=3063966792) | 3063966792 | tested alongside |
| [Port Lime - Bridge Districts](https://steamcommunity.com/sharedfiles/filedetails/?id=2331527458) | 2331527458 | tested alongside |
| [Quick Start](https://steamcommunity.com/sharedfiles/filedetails/?id=1658551717) | 1658551717 | tested alongside |
| [R.E.D. Modpack](https://steamcommunity.com/sharedfiles/filedetails/?id=870768749) | 870768749 | tested alongside |
| [Real Great People](https://steamcommunity.com/sharedfiles/filedetails/?id=900089445) | 900089445 | tested alongside |
| [Religion Expanded](https://steamcommunity.com/sharedfiles/filedetails/?id=1178185727) | 1178185727 | tested alongside |
| [Removable Districts](https://steamcommunity.com/sharedfiles/filedetails/?id=970184582) | 970184582 | tested alongside |
| [Select Natural Wonders++](https://steamcommunity.com/sharedfiles/filedetails/?id=2215414456) | 2215414456 | tested alongside |
| [Sukritact's Angel Falls (Kerepakupai Merú)](https://steamcommunity.com/sharedfiles/filedetails/?id=2984762028) | 2984762028 | tested alongside |
| [Sukritact's Civ Selection Screen](https://steamcommunity.com/sharedfiles/filedetails/?id=893502507) | 893502507 | tested alongside |
| [Sukritact's Embarkation++](https://steamcommunity.com/sharedfiles/filedetails/?id=2830394969) | 2830394969 | tested alongside |
| [Sukritact's Fuji](https://steamcommunity.com/sharedfiles/filedetails/?id=899159291) | 899159291 | tested alongside |
| [Sukritact's Global Relations Panel](https://steamcommunity.com/sharedfiles/filedetails/?id=1753346735) | 1753346735 | tested alongside |
| [Sukritact's Grand Canyon](https://steamcommunity.com/sharedfiles/filedetails/?id=1471380224) | 1471380224 | tested alongside |
| [Sukritact's Great Blue Hole](https://steamcommunity.com/sharedfiles/filedetails/?id=1437226966) | 1437226966 | tested alongside |
| [Sukritact's Hadrian (Rome)](https://steamcommunity.com/sharedfiles/filedetails/?id=1581525246) | 1581525246 | tested alongside |
| [Sukritact's Kangiqtualuk Uqquqti](https://steamcommunity.com/sharedfiles/filedetails/?id=3127454210) | 3127454210 | tested alongside |
| [Sukritact's More City and Unit Info Stack](https://steamcommunity.com/sharedfiles/filedetails/?id=2781905367) | 2781905367 | tested alongside |
| [Sukritact's Ngorongoro Crater](https://steamcommunity.com/sharedfiles/filedetails/?id=1511352952) | 1511352952 | tested alongside |
| [Sukritact's Oceans](https://steamcommunity.com/sharedfiles/filedetails/?id=2542898147) | 2542898147 | **yes** |
| [Sukritact's Preserves--](https://steamcommunity.com/sharedfiles/filedetails/?id=2460921364) | 2460921364 | **yes** |
| [Sukritact's Resources](https://steamcommunity.com/sharedfiles/filedetails/?id=1150492115) | 1150492115 | tested alongside |
| [Sukritact's Simple UI Adjustments](https://steamcommunity.com/sharedfiles/filedetails/?id=939149009) | 939149009 | **yes** |
| [Sukritact's Te Otukapuarangi](https://steamcommunity.com/sharedfiles/filedetails/?id=3040385614) | 3040385614 | tested alongside |
| [Sukritact's Thomas Jefferson (America)](https://steamcommunity.com/sharedfiles/filedetails/?id=1791255161) | 1791255161 | **yes** |
| [Sukritact's Tonlé Sap](https://steamcommunity.com/sharedfiles/filedetails/?id=902785246) | 902785246 | tested alongside |
| [Sukritact’s Monument Valley (Tsé Bii’ Ndzisgaii)](https://steamcommunity.com/sharedfiles/filedetails/?id=2949095377) | 2949095377 | tested alongside |
| [TCS Kingdom of Jerusalem](https://steamcommunity.com/sharedfiles/filedetails/?id=1135036035) | 1135036035 | tested alongside |
| [Terra Mirabilis](https://steamcommunity.com/sharedfiles/filedetails/?id=1461463960) | 1461463960 | tested alongside |
| [Tomatekh's Historical Religions](https://steamcommunity.com/sharedfiles/filedetails/?id=870850597) | 870850597 | tested alongside |
| [Tsunami Waves Lite](https://steamcommunity.com/sharedfiles/filedetails/?id=1477315433) | 1477315433 | tested alongside |
| [Warfare Expanded Complete](https://steamcommunity.com/sharedfiles/filedetails/?id=1527621312) | 1527621312 | **yes** |
| [Yet (not) Another Maps Pack](https://steamcommunity.com/sharedfiles/filedetails/?id=871861883) | 871861883 | **yes** |

</details>

Game modes used in testing: Apocalypse, Barbarian Clans, Dramatic Ages, Heroes & Legends,
Monopolies and Corporations, Secret Societies, and Harmony in Diversity's "Military" mode, on a
YnAMP map with 16 civilizations and 24 city-states at Marathon speed.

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

This patch exists only because of other people's mods. **No file from Firaxis or from any other
mod is included in this repository.** Author names are as listed in each mod's own files.

| Mod | Workshop ID | Authors |
|---|---|---|
| [Harmony in Diversity](https://steamcommunity.com/sharedfiles/filedetails/?id=2465378070) | 2465378070 | see its Workshop page |
| [GoldenAge Brave New World](https://steamcommunity.com/sharedfiles/filedetails/?id=2209309479) | 2209309479 | see its Workshop page |
| [Sukritact's Preserves--](https://steamcommunity.com/sharedfiles/filedetails/?id=2460921364) | 2460921364 | Sukritact |
| [Sukritact's Oceans](https://steamcommunity.com/sharedfiles/filedetails/?id=2542898147) | 2542898147 | Sukritact |
| [Sukritact's Thomas Jefferson (America)](https://steamcommunity.com/sharedfiles/filedetails/?id=1791255161) | 1791255161 | Sukritact |
| [Sukritact's Simple UI Adjustments](https://steamcommunity.com/sharedfiles/filedetails/?id=939149009) | 939149009 | Sukritact |
| [Yet (not) Another Maps Pack](https://steamcommunity.com/sharedfiles/filedetails/?id=871861883) | 871861883 | Gedemon |
| [Concise UI](https://steamcommunity.com/sharedfiles/filedetails/?id=1671978687) | 1671978687 | eudaimonia |
| [Warfare Expanded Complete](https://steamcommunity.com/sharedfiles/filedetails/?id=1527621312) | 1527621312 | Wolfdog (aka Hizkiyahu), KrumStrashni, siau2tie1, frontstrom and Zipprian |
| [JFD's Papal States: Pius IX](https://steamcommunity.com/sharedfiles/filedetails/?id=1586546671) | 1586546671 | JFD and Janboruta |

Sid Meier's Civilization VI is by Firaxis Games.

## Licence

MIT for the files in this repository (see [LICENSE](LICENSE)). It does not cover the game or any
other mod.
