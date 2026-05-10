WildCardUtil = CreateFrame("FRAME")
WildCardUtil.CHARACTER_ADVANCEMENT_LEVEL_SORT_IDS = {}

--
-- List of possible internal IDs per level
--
function WildCardUtil.CheckCAData(data)
	if bit.contains(data.Flags, Enum.CharacterAdvancementFlag.HiddenClientside) then
		return false
	end

	if (data.Type ~= "Talent") and (data.Type ~= "Ability") then
		return false
	end

	return true
end

--[[function WildCardUtil.InitFakeIDTable(sourceTable)
	for class, classData in pairs(sourceTable) do
		for tab, tabData in pairs(classData) do
			for internalID, data in pairs(tabData) do
				if WildCardUtil.CheckCAData(data) then
					local spellID = CharacterAdvancementUtil.GetSpellByID(internalID)
					for level = data.RequiredLevel, GetMaxLevel() do
						WildCardUtil.CHARACTER_ADVANCEMENT_LEVEL_SORT_IDS[level] = WildCardUtil.CHARACTER_ADVANCEMENT_LEVEL_SORT_IDS[level] or {}
						if not C_CharacterAdvancement.IsMastery(spellID) then
							table.insert(WildCardUtil.CHARACTER_ADVANCEMENT_LEVEL_SORT_IDS[level], internalID)
						end
					end
				end
			end
		end
	end
end

function WildCardUtil.InitFakeIDTables()
	WildCardUtil.InitFakeIDTable(CHARACTER_ADVANCEMENT_SPELLS)
	WildCardUtil.InitFakeIDTable(CHARACTER_ADVANCEMENT_TALENTS)
end

function WildCardUtil.GetFakeIDTable(level)
	local currTime = GetTime()

	local tbl = {}
	local sourceTable = WildCardUtil.CHARACTER_ADVANCEMENT_LEVEL_SORT_IDS[level]

	for i = 1, math.min(#sourceTable, 100) do
		local internalID = sourceTable[math.random(1, #sourceTable)]

		if not(C_CharacterAdvancement.IsKnownID(internalID)) then
			table.insert(tbl, internalID)
		end
	end

	return tbl
end]]--

function WildCardUtil.IsDiceVisible()
	if not C_GameMode:IsGameModeActive(Enum.GameMode.WildCard) then
		return false
	end

	if not(IsAddOnLoaded("Ascension_WildCard")) then
		return false
	end

	if not(WildCardDice) or not(WildCardStartingDice) then
		return false
	end

	if WildCardDice:IsVisible() or WildCardStartingDice:IsVisible() then
		return true
	end
end

function WildCardUtil.GetVisibleDice()
	if WildCardUtil.IsDiceVisible() then
		return WildCardDice:IsVisible() and WildCardDice or (WildCardStartingDice:IsVisible() and WildCardStartingDice)
	end
end

function WildCardUtil.IsRapidRolling()
	return WildCardDice and WildCardDice.isRapidRolling
end

--
-- Loading stuff
--
function WildCardUtil.CheckForRolls()
	if C_Wildcard.CanRollAbilities() then
		if not(IsAddOnLoaded("Ascension_WildCard")) then
			WildCardUtil.LoadWildCardUI()
			return
		end

		return
	end
 end

function WildCardUtil.LoadWildCardUI()
	if not C_GameMode:IsGameModeActive(Enum.GameMode.WildCard) then
		ChatFrame_RemoveMessageEventFilter("CHAT_MSG_SYSTEM", WildCardUtil.FilterLearnMessages)
		if IsAddOnLoaded("Ascension_WildCard") then
			WildCard:CheckForRolls()
		end
		return
	end

	WildCard_LoadUI()

	--[[if WildCardUtil.OnGameModeChangeHandle then
		WildCardUtil.OnGameModeChangeHandle:Unregister()
		WildCardUtil.OnGameModeChangeHandle = nil
	end]]--
end

WildCardUtil.OnGameModeChangeHandle = C_GameMode:RegisterCallbackWithHandle("OnGameModeChanged",  WildCardUtil.LoadWildCardUI)

local learnSpellMessage = ERR_LEARN_SPELL_S:gsub("%%s", "(.+)")
local learnAbilityMessage = ERR_LEARN_ABILITY_S:gsub("%%s", "(.+)")
-- filter learn messages since wild card shows what rank is learned
function WildCardUtil.FilterLearnMessages(chatFrame, event, message)
	if message:match(learnSpellMessage) or message:match(learnAbilityMessage) then
		return true
	end
	
	return false
end
--
-- Events
--
C_Hook:Register(WildCardUtil, "PLAYER_ENTERING_WORLD")

function WildCardUtil:PLAYER_ENTERING_WORLD()
	WildCardUtil.CheckForRolls()
end