-- One-off +5 Diplomatic Favor, attached by Scripts/Civ6Fix_Jefferson.lua. Same shape as the game's
-- GOODY_DIPLOMACY_GRANT_FAVOR.
INSERT OR IGNORE INTO Modifiers (ModifierId, ModifierType, RunOnce, Permanent)
VALUES ('CIV6FIX_JEFFERSON_FAVOR', 'MODIFIER_PLAYER_ADD_FAVOR', 1, 1);
INSERT OR IGNORE INTO ModifierArguments (ModifierId, Name, Value)
VALUES ('CIV6FIX_JEFFERSON_FAVOR', 'Amount', '5');
