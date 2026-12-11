-- Sukritact's Jefferson grants 5 Diplomatic Favor per technology and per Eureka with
-- Player:ChangeDiplomaticFavor, which this game version does not have. Grant it with a modifier instead
-- (CIV6FIX_JEFFERSON_FAVOR, SQL/05_Jefferson.sql). Does nothing if the game has the function again.
local sTrait = "TRAIT_LEADER_SUK_LOUISIANA_PURCHASE"

local function HasTrait(iPlayer)
	local pConfig = PlayerConfigurations[iPlayer]
	local sLeader = pConfig and pConfig:GetLeaderTypeName()
	for row in GameInfo.LeaderTraits() do
		if row.LeaderType == sLeader and row.TraitType == sTrait then return true end
	end
	return false
end

local function Grant(iPlayer, iTech, bEureka)
	local pPlayer = Players[iPlayer]
	if not pPlayer or pPlayer.ChangeDiplomaticFavor or not HasTrait(iPlayer) then return end
	local pTech = GameInfo.Technologies[iTech]
	if not pTech or pTech.Cost < 1 then return end
	pPlayer:AttachModifierByID("CIV6FIX_JEFFERSON_FAVOR")
	-- same message the original shows
	local fMessage = iPlayer == Game.GetLocalPlayer() and ExposedMembers.SukEvents and ExposedMembers.SukEvents.StatusMessage
	if fMessage then
		local sTag = bEureka and "LOC_TRAIT_LEADER_SUK_LOUISIANA_PURCHASE_EUREKA" or "LOC_TRAIT_LEADER_SUK_LOUISIANA_PURCHASE_RESEARCH"
		fMessage(Locale.Lookup(sTag, 5, Locale.Lookup(pTech.Name)), 0, ReportingStatusTypes.DEFAULT)
	end
end

Events.ResearchCompleted.Add(function(iPlayer, iTech) Grant(iPlayer, iTech, false) end)
Events.TechBoostTriggered.Add(function(iPlayer, iTech) Grant(iPlayer, iTech, true) end)
