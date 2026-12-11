-- Civ6Fix: undo the GoldenAge changes that make Harmony in Diversity's own files abort.
-- Runs after GoldenAge's main components and immediately before Harmony in Diversity's DL_Balance.

-- DL_GreatPeople.sql rewrites Mimar Sinan's single action modifier; GoldenAge gave him two.
DELETE FROM GreatPersonIndividualActionModifiers
WHERE GreatPersonIndividualType = 'GREAT_PERSON_INDIVIDUAL_MIMAR_SINAN'
  AND rowid NOT IN (SELECT MIN(rowid) FROM GreatPersonIndividualActionModifiers
                    WHERE GreatPersonIndividualType = 'GREAT_PERSON_INDIVIDUAL_MIMAR_SINAN');

-- DL_TradeRoute.sql turns each Entertainment Complex / Water Park trade yield into gold;
-- GoldenAge gave those districts several yield rows, so keep one row per district.
DELETE FROM District_TradeRouteYields
WHERE (DistrictType IN ('DISTRICT_ENTERTAINMENT_COMPLEX', 'DISTRICT_WATER_ENTERTAINMENT_COMPLEX')
       OR DistrictType IN (SELECT CivUniqueDistrictType FROM DistrictReplaces
                           WHERE ReplacesDistrictType IN ('DISTRICT_ENTERTAINMENT_COMPLEX', 'DISTRICT_WATER_ENTERTAINMENT_COMPLEX')))
  AND rowid NOT IN (SELECT MIN(rowid) FROM District_TradeRouteYields GROUP BY DistrictType);

-- HD_Belief_Worships.sql turns the Cathedral's great work slot into an art slot;
-- GoldenAge added a second (relic) slot.
DELETE FROM Building_GreatWorks
WHERE BuildingType = 'BUILDING_CATHEDRAL' AND GreatWorkSlotType = 'GREATWORKSLOT_RELIC';

-- GoldenAge deletes these belief types; Harmony in Diversity's DL_Beliefs.sql rebuilds on top of them.
INSERT OR IGNORE INTO Types (Type, Kind) VALUES
	('BELIEF_HOLY_WATERS',          'KIND_BELIEF'),
	('BELIEF_RELIQUARIES',          'KIND_BELIEF'),
	('BELIEF_WARRIOR_MONKS',        'KIND_BELIEF'),
	('BELIEF_MONUMENT_TO_THE_GODS', 'KIND_BELIEF'),
	('BELIEF_CITY_PATRON_GODDESS',  'KIND_BELIEF'),
	('BELIEF_GOD_OF_THE_FORGE',     'KIND_BELIEF');

INSERT OR IGNORE INTO Beliefs (BeliefType, Name, Description, BeliefClassType) VALUES
	('BELIEF_MONUMENT_TO_THE_GODS', 'LOC_BELIEF_MONUMENT_TO_THE_GODS_NAME', 'LOC_BELIEF_MONUMENT_TO_THE_GODS_DESCRIPTION', 'BELIEF_CLASS_PANTHEON'),
	('BELIEF_CITY_PATRON_GODDESS',  'LOC_BELIEF_CITY_PATRON_GODDESS_NAME',  'LOC_BELIEF_CITY_PATRON_GODDESS_DESCRIPTION',  'BELIEF_CLASS_PANTHEON'),
	('BELIEF_GOD_OF_THE_FORGE',     'LOC_BELIEF_GOD_OF_THE_FORGE_NAME',     'LOC_BELIEF_GOD_OF_THE_FORGE_DESCRIPTION',     'BELIEF_CLASS_PANTHEON');

-- GoldenAge made Itinerant Preachers a follower belief; Harmony in Diversity deletes every follower
-- belief and then expects Itinerant Preachers to still be there as an enhancer belief.
UPDATE Beliefs SET BeliefClassType = 'BELIEF_CLASS_ENHANCER' WHERE BeliefType = 'BELIEF_ITINERANT_PREACHERS';

-- Version 3: GoldenAge deletes Phoenicia's Move Capital project, but Harmony in Diversity's
-- CivilizationTraits.lua looks it up while loading and stops at that line when it is missing,
-- which switches off every script below it (about 900 lines of civilization abilities).
-- Restore the three vanilla rows (Gathering Storm values) so the script loads.
INSERT OR IGNORE INTO Types (Type, Kind) VALUES ('PROJECT_COTHON_CAPITAL_MOVE', 'KIND_PROJECT');
INSERT OR IGNORE INTO Projects (ProjectType, Name, ShortName, Description, PrereqDistrict, Cost, AdvisorType, CostProgressionModel, CostProgressionParam1)
SELECT 'PROJECT_COTHON_CAPITAL_MOVE', 'LOC_PROJECT_COTHON_CAPITAL_MOVE_NAME', 'LOC_PROJECT_COTHON_CAPITAL_MOVE_SHORT_NAME',
       'LOC_PROJECT_COTHON_CAPITAL_MOVE_DESCRIPTION', 'DISTRICT_COTHON', 100, 'ADVISOR_GENERIC', 'COST_PROGRESSION_GAME_PROGRESS', 1500
WHERE EXISTS (SELECT 1 FROM Districts WHERE DistrictType = 'DISTRICT_COTHON');
INSERT OR IGNORE INTO Projects_XP2 (ProjectType, MaxSimultaneousInstances)
SELECT 'PROJECT_COTHON_CAPITAL_MOVE', 1 WHERE EXISTS (SELECT 1 FROM Projects WHERE ProjectType = 'PROJECT_COTHON_CAPITAL_MOVE');
