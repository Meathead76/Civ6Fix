-- Civ6Fix: last file to load. Removes rows that point at nothing, which would fail validation.

-- Harmony in Diversity's HD_Last.sql copies the arguments of every pantheon modifier for its
-- Statue of Zeus effect, but only creates the modifier itself for the kinds it knows.
DELETE FROM ModifierArguments WHERE ModifierId NOT IN (SELECT ModifierId FROM Modifiers);

-- safety net for beliefs
DELETE FROM Beliefs WHERE BeliefType NOT IN (SELECT Type FROM Types);
DELETE FROM BeliefModifiers WHERE BeliefType NOT IN (SELECT BeliefType FROM Beliefs);

-- Boosts (Eurekas / Inspirations) left half-rewritten by two mods. A boost whose kind needs a unit,
-- improvement, etc. but has none crashes the game (access violation reading 0x14) when an AI player
-- works towards it. Seen on turn 82: Naval Tradition.
-- GoldenAge makes Naval Tradition "have 2 Lighthouses"; HiD then changes only the kind to "own units"
-- (its text: "Own 1 Quadrireme") and the unit is gone. HiD wins.
UPDATE Boosts SET Unit1Type = 'UNIT_QUADRIREME', BuildingType = NULL
WHERE CivicType = 'CIVIC_NAVAL_TRADITION' AND BoostClass = 'BOOST_TRIGGER_OWN_X_UNITS_OF_TYPE' AND Unit1Type IS NULL
  AND EXISTS (SELECT 1 FROM Units WHERE UnitType = 'UNIT_QUADRIREME');
-- Nanotechnology: HiD's "build an Aluminum Mine and own a Helicopter" has lost its mine.
UPDATE Boosts SET ImprovementType = 'IMPROVEMENT_MINE', ResourceType = 'RESOURCE_ALUMINUM'
WHERE TechnologyType = 'TECH_NANOTECHNOLOGY' AND BoostClass = 'BOOST_TRIGGER_HAVE_UNIT_AND_IMPROVEMENT' AND ImprovementType IS NULL
  AND EXISTS (SELECT 1 FROM Resources WHERE ResourceType = 'RESOURCE_ALUMINUM');
-- safety net for any other mod combination: a boost still missing what its kind needs becomes a
-- boost with no trigger (it can no longer be earned, but it cannot crash).
UPDATE Boosts SET BoostClass = 'BOOST_TRIGGER_NONE_LATE_GAME_CRITICAL_TECH'
WHERE (BoostClass IN ('BOOST_TRIGGER_OWN_X_UNITS_OF_TYPE','BOOST_TRIGGER_TRAIN_UNIT','BOOST_TRIGGER_KILL_WITH','BOOST_TRIGGER_HAVE_UNIT_AND_IMPROVEMENT') AND Unit1Type IS NULL)
   OR (BoostClass IN ('BOOST_TRIGGER_HAVE_X_IMPROVEMENTS','BOOST_TRIGGER_HAVE_UNIT_AND_IMPROVEMENT') AND ImprovementType IS NULL)
   OR (BoostClass IN ('BOOST_TRIGGER_HAVE_X_BUILDINGS','BOOST_TRIGGER_CONSTRUCT_BUILDING') AND BuildingType IS NULL)
   OR (BoostClass = 'BOOST_TRIGGER_IMPROVE_SPECIFIC_RESOURCE' AND ResourceType IS NULL)
   OR (BoostClass = 'BOOST_TRIGGER_HAVE_X_DISTRICTS' AND DistrictType IS NULL)
   OR (BoostClass = 'BOOST_TRIGGER_RESEARCH_TECH' AND BoostingTechType IS NULL)
   OR (BoostClass = 'BOOST_TRIGGER_CULTURVATE_CIVIC' AND BoostingCivicType IS NULL);
