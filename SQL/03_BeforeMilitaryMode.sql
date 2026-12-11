-- Civ6Fix: Harmony in Diversity's "Military" game mode (ArmsComplement_Gameplay.xml, LoadOrder 28102)
-- adds units with plain inserts. If another mod (here Warfare Expanded) already owns one of those
-- unit IDs, the whole file is rejected and the mode's other units never get created.
-- Fix: when the mode is on, clear the clashing IDs just before so the mode's file loads in full.
-- What other mods attached to those IDs is saved here and put back by 04_AfterMilitaryMode.sql.
-- The mode is on exactly when UNIT_ENGINEER_CORP exists (created by the mode's ArmsSupport.xml at 12000).

CREATE TABLE Civ6Fix_MilitaryUnits (UnitType TEXT PRIMARY KEY);
INSERT INTO Civ6Fix_MilitaryUnits
SELECT Type FROM Types
WHERE Type IN ('UNIT_HALBERDMAN', 'UNIT_COMPOSITE_BOWMAN', 'UNIT_ARMOR_CAVALRY', 'UNIT_CANNON', 'UNIT_LANCER', 'UNIT_REITER',
               'UNIT_ARRAY_INFANTRY', 'UNIT_MORTER_NEW', 'UNIT_VELITE', 'UNIT_CHASSEUR', 'UNIT_PIRATE')
  AND EXISTS (SELECT 1 FROM Types WHERE Type = 'UNIT_ENGINEER_CORP');

CREATE TABLE Civ6Fix_SavedTypeTags AS
SELECT Type, Tag FROM TypeTags WHERE Type IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits);
CREATE TABLE Civ6Fix_SavedUnitReplaces AS
SELECT CivUniqueUnitType, ReplacesUnitType FROM UnitReplaces
WHERE ReplacesUnitType IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits) OR CivUniqueUnitType IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits);
CREATE TABLE Civ6Fix_SavedUnitUpgrades AS
SELECT Unit, UpgradeUnit FROM UnitUpgrades
WHERE UpgradeUnit IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits) OR Unit IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits);

-- cascades remove the earlier definition of each clashing unit
DELETE FROM Types WHERE Type IN (SELECT UnitType FROM Civ6Fix_MilitaryUnits);
