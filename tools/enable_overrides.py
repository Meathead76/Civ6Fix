"""Adds the optional UI/overrides components to the .modinfo (see UI/overrides/README.md).

Run from anywhere:  python3 tools/enable_overrides.py
Safe to run twice. Refuses if one of the four local files is missing.
"""
import os, sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
MODINFO = os.path.join(HERE, "Civ6Fix_Compatibility_Patch.modinfo")
FILES = ["UI/overrides/firaxis/ProductionPanel.lua", "UI/overrides/firaxis/CityPanel_Expansion1.lua",
         "UI/overrides/sukritact/CityPanel.lua", "UI/overrides/sukritact/Suk_ResourceGenerator.lua"]

# (text that must already be in the published .modinfo, text to insert just before it)
INSERTS = [
    ("    <!-- around Harmony in Diversity's Military", """\
    <!-- Concise UI imports its own city/production panel scripts at LoadOrder 12-13; Harmony in Diversity's panels
         include those names but use Harmony's own layouts. These put back the scripts Harmony's layouts were built for. -->
    <ImportFiles id="Civ6Fix_UI_ProductionPanel" criteria="Civ6Fix_ConciseUI_And_Harmony">
      <Properties><LoadOrder>16</LoadOrder></Properties>
      <File>UI/overrides/firaxis/ProductionPanel.lua</File>
      <File>UI/overrides/firaxis/CityPanel_Expansion1.lua</File>
    </ImportFiles>
    <ImportFiles id="Civ6Fix_UI_CityPanel" criteria="Civ6Fix_ConciseUI_Harmony_And_SukUI">
      <Properties><LoadOrder>16</LoadOrder></Properties>
      <File>UI/overrides/sukritact/CityPanel.lua</File>
    </ImportFiles>
    <!-- backstop: makes Sukritact's Oceans use the game's resource check even if its script runs before ours -->
    <ImportFiles id="Civ6Fix_Lua_SukOceans" criteria="Civ6Fix_YnAMP_And_SukOceans">
      <Properties><LoadOrder>16</LoadOrder></Properties>
      <File>UI/overrides/sukritact/Suk_ResourceGenerator.lua</File>
    </ImportFiles>
"""),
    ("    <File>Scripts/Civ6Fix_ResourceBuilder.lua</File>\n    <File>Scripts/Civ6Fix_Jefferson.lua</File>",
     "".join("    <File>%s</File>\n" % f for f in FILES)),
]


def enable(text):
    for anchor, block in INSERTS:
        if block in text:
            continue
        assert text.count(anchor) == 1, "cannot find where to insert: " + anchor[:50]
        text = text.replace(anchor, block + anchor)
    return text


if __name__ == "__main__":
    missing = [f for f in FILES if not os.path.exists(os.path.join(HERE, f))]
    if missing:
        sys.exit("Copy these files first (see UI/overrides/README.md):\n  " + "\n  ".join(missing))
    old = open(MODINFO, encoding="utf-8").read()
    new = enable(old)
    assert enable(new) == new  # self-check: running twice changes nothing
    if new != old:
        open(MODINFO, "w", encoding="utf-8").write(new)
    print("overrides enabled" if new != old else "already enabled")
