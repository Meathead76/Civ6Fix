-- Civ6Fix: put back what other mods had attached to the unit IDs cleared in 03_BeforeMilitaryMode.sql.
-- INSERT OR IGNORE: where the Military mode set its own value, the mode's value stays.

INSERT OR IGNORE INTO TypeTags (Type, Tag)
SELECT Type, Tag FROM Civ6Fix_SavedTypeTags
WHERE Type IN (SELECT Type FROM Types) AND Tag IN (SELECT Tag FROM Tags);

INSERT OR IGNORE INTO UnitReplaces (CivUniqueUnitType, ReplacesUnitType)
SELECT CivUniqueUnitType, ReplacesUnitType FROM Civ6Fix_SavedUnitReplaces
WHERE CivUniqueUnitType IN (SELECT UnitType FROM Units) AND ReplacesUnitType IN (SELECT UnitType FROM Units);

INSERT OR IGNORE INTO UnitUpgrades (Unit, UpgradeUnit)
SELECT Unit, UpgradeUnit FROM Civ6Fix_SavedUnitUpgrades
WHERE Unit IN (SELECT UnitType FROM Units) AND UpgradeUnit IN (SELECT UnitType FROM Units);

DROP TABLE Civ6Fix_SavedTypeTags;
DROP TABLE Civ6Fix_SavedUnitReplaces;
DROP TABLE Civ6Fix_SavedUnitUpgrades;
DROP TABLE Civ6Fix_MilitaryUnits;
