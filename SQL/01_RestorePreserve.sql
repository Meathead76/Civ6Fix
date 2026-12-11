-- Civ6Fix: put the Preserve district back.
-- Sukritact's Preserves-- deletes three Types rows, which cascades away exactly the rows below.
-- Harmony in Diversity then adds rows (and runs Lua) that need them, so validation fails.
-- These are the unmodified rows from the Vietnam and Kublai Khan Pack; nothing else is added.

INSERT OR IGNORE INTO Types (Type, Kind) VALUES
	('DISTRICT_PRESERVE',  'KIND_DISTRICT'),
	('BUILDING_GROVE',     'KIND_BUILDING'),
	('BUILDING_SANCTUARY', 'KIND_BUILDING');

INSERT OR IGNORE INTO Districts
	(DistrictType, Name, Description, PrereqCivic, PlunderType, PlunderAmount, AdvisorType, Cost,
	 CostProgressionModel, CostProgressionParam1, RequiresPlacement, RequiresPopulation, Aqueduct,
	 NoAdjacentCity, InternalOnly, ZOC, CaptureRemovesBuildings, CaptureRemovesCityDefenses,
	 MilitaryDomain, Housing, Appeal)
VALUES
	('DISTRICT_PRESERVE', 'LOC_DISTRICT_PRESERVE_NAME', 'LOC_DISTRICT_PRESERVE_DESCRIPTION', 'CIVIC_MYSTICISM',
	 'PLUNDER_GOLD', 50, 'ADVISOR_GENERIC', 54, 'COST_PROGRESSION_GAME_PROGRESS', 1000, 1, 1, 0,
	 1, 0, 1, 0, 0, 'NO_DOMAIN', 1, 1);

INSERT OR IGNORE INTO Buildings
	(BuildingType, Name, Description, PrereqCivic, PrereqDistrict, PurchaseYield, Cost, AdvisorType)
VALUES
	('BUILDING_GROVE',     'LOC_BUILDING_GROVE_NAME',     'LOC_BUILDING_GROVE_DESCRIPTION',     'CIVIC_MYSTICISM',   'DISTRICT_PRESERVE', 'YIELD_GOLD', 150, 'ADVISOR_CULTURE'),
	('BUILDING_SANCTUARY', 'LOC_BUILDING_SANCTUARY_NAME', 'LOC_BUILDING_SANCTUARY_DESCRIPTION', 'CIVIC_CONSERVATION', 'DISTRICT_PRESERVE', 'YIELD_GOLD', 440, 'ADVISOR_CULTURE');

INSERT OR IGNORE INTO Adjacent_AppealYieldChanges
	(DistrictType, MinimumValue, MaximumValue, YieldChange, YieldType, Unimproved, Description, BuildingType)
VALUES
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_FAITH',      1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_GROVE'),
	('DISTRICT_PRESERVE', 2, 3,   1, 'YIELD_FAITH',      1, 'LOC_TOOLTIP_APPEAL_CHARMING',     'BUILDING_GROVE'),
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_FOOD',       1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_GROVE'),
	('DISTRICT_PRESERVE', 2, 3,   1, 'YIELD_FOOD',       1, 'LOC_TOOLTIP_APPEAL_CHARMING',     'BUILDING_GROVE'),
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_CULTURE',    1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_GROVE'),
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_GOLD',       1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_SANCTUARY'),
	('DISTRICT_PRESERVE', 2, 3,   1, 'YIELD_GOLD',       1, 'LOC_TOOLTIP_APPEAL_CHARMING',     'BUILDING_SANCTUARY'),
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_SCIENCE',    1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_SANCTUARY'),
	('DISTRICT_PRESERVE', 2, 3,   1, 'YIELD_SCIENCE',    1, 'LOC_TOOLTIP_APPEAL_CHARMING',     'BUILDING_SANCTUARY'),
	('DISTRICT_PRESERVE', 4, 100, 2, 'YIELD_PRODUCTION', 1, 'LOC_TOOLTIP_APPEAL_BREATHTAKING', 'BUILDING_SANCTUARY');

INSERT OR IGNORE INTO AppealHousingChanges (DistrictType, MinimumValue, AppealChange, Description) VALUES
	('DISTRICT_PRESERVE', 4,    2,  'LOC_TOOLTIP_APPEAL_BREATHTAKING'),
	('DISTRICT_PRESERVE', 2,    1,  'LOC_TOOLTIP_APPEAL_CHARMING'),
	('DISTRICT_PRESERVE', -1,   0,  'LOC_TOOLTIP_APPEAL_AVERAGE'),
	('DISTRICT_PRESERVE', -3,   -1, 'LOC_TOOLTIP_APPEAL_UNINVITING'),
	('DISTRICT_PRESERVE', -100, -1, 'LOC_TOOLTIP_APPEAL_DISGUSTING');

-- the primary key of StartingBuildings contains a NULL column, so OR IGNORE cannot spot a duplicate
INSERT INTO StartingBuildings (Era, Building, District)
SELECT 'ERA_RENAISSANCE', 'BUILDING_GROVE', 'DISTRICT_PRESERVE'
WHERE NOT EXISTS (SELECT 1 FROM StartingBuildings WHERE Building = 'BUILDING_GROVE' AND Era = 'ERA_RENAISSANCE');

INSERT OR IGNORE INTO MomentIllustrations (MomentIllustrationType, MomentDataType, GameDataType, Texture) VALUES
	('MOMENT_ILLUSTRATION_UNIQUE_DISTRICT', 'MOMENT_DATA_DISTRICT', 'DISTRICT_PRESERVE', 'MomentSTK_Preserve.dds');
