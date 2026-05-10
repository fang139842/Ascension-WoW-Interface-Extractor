-- globalstrings
StaticPopupDialogs["ASC_APPLY_EC_CONFIRM"] = { -- TODO: Replace with improved input block frame
        --text = "ERROR!",
        button1 = ACCEPT,
        button2 = CANCEL,
        whileDead = true,
        timeout = 0,
        hideOnEscape = true,
        OnShow = function(self, data)
            self.button1:SetEnabled(StaticPopupDialogs["ASC_APPLY_EC_CONFIRM"].canPay)
            C_Hook:SendEvent("ENCHANTCOLLECTION_DIALOGUE_SHOW")
        end,
        OnHide = function(self)
            C_Hook:SendEvent("ENCHANTCOLLECTION_DIALOGUE_HIDE")
        end,
}
-------------------------------------------------------------------------------
--                           EnchantCollectionUtil                           --
-------------------------------------------------------------------------------
EnchantCollectionUtil = CreateFrame("FRAME")
EnchantCollectionUtil:HookEvent("MYSTIC_ALTAR_USED")
EnchantCollectionUtil:HookEvent("MYSTIC_ALTAR_CLOSED")
EnchantCollectionUtil:HookEvent("MYSTIC_SCROLL_USED")
EnchantCollectionUtil:HookEvent("MYSTIC_ENCHANT_UNLOCK_PRESET_USED")
EnchantCollectionUtil:HookEvent("MYSTIC_ENCHANT_LEARNED")
EnchantCollectionUtil:HookEvent("MYSTIC_ENCHANT_PROGRESS_UPDATE")

EnchantCollectionUtil.tempSlotData = {}
EnchantCollectionUtil.maxSlots = NUM_MYSTIC_ENCHANT_SLOTS
EnchantCollectionUtil.maxCollectionButtons = 18
EnchantCollectionUtil.unknownEnchantColor = CreateColorFromCode("|cff5d50bf")

EnchantCollectionUtil.dialogues = {
	"ASC_APPLY_EC_CONFIRM",
}

EnchantCollectionUtil.specialErrors = {
	RE_REFORGE_NO_MYSTIC_ALTAR = true,
	RE_COLLECTION_REFORGE_NO_MYSTIC_ALTAR = true,
	RE_DISENCHANT_NO_MYSTIC_ALTAR = true,
	RE_APPLY_NO_MYSTIC_ALTAR = true,
	RE_PURCHASE_NO_MYSTIC_ALTAR = true,
}

-- TODO: Calculate
local function CalcPos(fi, radius)
    return radius*cos(fi), radius*sin(fi)
end

local RADIUS_1 = 96
local RADIUS_2 = 192

-- TODO: To local variable?
EnchantCollectionUtil.slotSettings = {
	{scale = 1.1,  quality = Enum.ItemQuality.Legendary, point = {"CENTER", 0, 0}, emptySlot = "EnchantSlotEmptyBig1", requiredLevel = 1},
	-- inner circle
	{scale = 1, quality = Enum.ItemQuality.Epic, point = {"CENTER", CalcPos(-30, RADIUS_1*0.8)}, emptySlot = "EnchantSlotEmptyBig1", requiredLevel = 1},
	{scale = 1, quality = Enum.ItemQuality.Epic, point = {"CENTER", CalcPos(-150, RADIUS_1*0.8)}, emptySlot = "EnchantSlotEmptyBig1", requiredLevel = 1},
	{scale = 1, quality = Enum.ItemQuality.Epic, point = {"CENTER", CalcPos(90, RADIUS_1*0.8)}, emptySlot = "EnchantSlotEmptyBig1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-90, RADIUS_1)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(150, RADIUS_1)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(30, RADIUS_1)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},

	-- outer circle
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(45, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(15, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-15, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-45, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-75, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-105, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-135, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(-165, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(165, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
	{scale = 0.8, quality = 0, point = {"CENTER", CalcPos(135, RADIUS_2)}, emptySlot = "EnchantSlotEmptyNormal1", requiredLevel = 1},
}

-------------------------------------------------------------------------------
--                              Game Mode Stuff                              --
-------------------------------------------------------------------------------
function EnchantCollectionUtil.OnGameModeChanged()
	if C_Player:IsDefaultClass() then
		EnchantCollectionUtil.slotSettings[1].quality = Enum.ItemQuality.Legendary
		EnchantCollectionUtil.slotSettings[1].requiredLevel = 30

		EnchantCollectionUtil.slotSettings[2].requiredLevel = 15

		EnchantCollectionUtil.slotSettings[3].requiredLevel = 25

		EnchantCollectionUtil.slotSettings[4].requiredLevel = 40

		EnchantCollectionUtil.slotSettings[5].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[5].requiredLevel = 10
		EnchantCollectionUtil.slotSettings[5].point = {"CENTER", CalcPos(45, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[6].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[6].requiredLevel = 45
		EnchantCollectionUtil.slotSettings[6].point = {"CENTER", CalcPos(0, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[7].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[7].requiredLevel = 50
		EnchantCollectionUtil.slotSettings[7].point = {"CENTER", CalcPos(-45, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[8].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[8].requiredLevel = 55
		EnchantCollectionUtil.slotSettings[8].point = {"CENTER", CalcPos(-135, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[9].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[9].requiredLevel = 58
		EnchantCollectionUtil.slotSettings[9].point = {"CENTER", CalcPos(-180, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[10].quality = Enum.ItemQuality.Rare
		EnchantCollectionUtil.slotSettings[10].requiredLevel = 60
		EnchantCollectionUtil.slotSettings[10].point = {"CENTER", CalcPos(135, RADIUS_2)}

		EnchantCollectionUtil.slotSettings[11].quality = Enum.ItemQuality.Vanity
		EnchantCollectionUtil.slotSettings[11].requiredLevel = 35
		EnchantCollectionUtil.slotSettings[11].point = {"CENTER", CalcPos(-90, RADIUS_2-42)}
		EnchantCollectionUtil.slotSettings[11].scale = 1

		EnchantCollectionUtil.slotSettings[12].hidden = true
		EnchantCollectionUtil.slotSettings[13].hidden = true
		EnchantCollectionUtil.slotSettings[14].hidden = true
		EnchantCollectionUtil.slotSettings[15].hidden = true
		EnchantCollectionUtil.slotSettings[16].hidden = true
		EnchantCollectionUtil.slotSettings[17].hidden = true
		return
	end

	if C_GameMode:IsGameModeActive(Enum.GameMode.WildCard) then
		EnchantCollectionUtil.slotSettings[1].quality = 0
		EnchantCollectionUtil.slotSettings[2].quality = 0
		EnchantCollectionUtil.slotSettings[3].quality = 0
		EnchantCollectionUtil.slotSettings[4].quality = 0
	else
		EnchantCollectionUtil.slotSettings[1].quality = Enum.ItemQuality.Legendary
		EnchantCollectionUtil.slotSettings[2].quality = Enum.ItemQuality.Epic
		EnchantCollectionUtil.slotSettings[3].quality = Enum.ItemQuality.Epic
		EnchantCollectionUtil.slotSettings[4].quality = Enum.ItemQuality.Epic
	end
end

EnchantCollectionUtil.OnGameModeChangeHandle = C_GameMode:RegisterCallbackWithHandle("OnGameModeChanged",  EnchantCollectionUtil.OnGameModeChanged)

-------------------------------------------------------------------------------
--                              Fake Slot Stuff                              --
-------------------------------------------------------------------------------
EnchantCollectionUtil.defaultSlotMap = {}
EnchantCollectionUtil.slotMap = {}

for i = 1, #EnchantCollectionUtil.slotSettings do
	EnchantCollectionUtil.defaultSlotMap[i] = i
	EnchantCollectionUtil.slotMap[i] = i
end

function EnchantCollectionUtil:GetFakePositionMapDefaultClass(slotData)
	local newMap = {unpack(self.defaultSlotMap)}
	local finalMap = {}

	local qualityMax = {}
	local slotDataByQuality = {}

	local emptySlots = {}

	for slotID, slotData in pairs(self.slotSettings) do
		qualityMax[slotData.quality] = (qualityMax[slotData.quality] or 0) + 1
	end
	
	for i = 1, #slotData do
		local REData = C_MysticEnchant.GetEnchantInfoBySpell(slotData[i])
		local quality = REData and EnchantCollectionUtil:GetQualityFromQualityName(REData.Quality)

		if quality then
			slotDataByQuality[quality] = slotDataByQuality[quality] or {}
			table.insert(slotDataByQuality[quality], i)

			local qualityTotal = #slotDataByQuality[quality]

			if qualityTotal > qualityMax[quality] then
				dprint("EnchantCollectionUtil: Map contains wrong data, don't sort.")
				dprint("quality: "..quality.." x"..qualityTotal.." comp with: "..(qualityMax[quality] or "NO QUALITY DATA MAX"))
				return newMap
			end
		else
			table.insert(emptySlots, i)
		end
	end

	for slotID in pairs(newMap) do
		local referenceQuality = self.slotSettings[slotID].quality

		if slotDataByQuality[referenceQuality] and (next(slotDataByQuality[referenceQuality])) then
			local realSlotID = slotDataByQuality[referenceQuality][1]

			finalMap[slotID] = realSlotID

			table.remove(slotDataByQuality[referenceQuality], 1)
		end
	end

	-- fill the rest
	for slotID in pairs(newMap) do
		if not finalMap[slotID] then
			finalMap[slotID] = emptySlots[1]
			table.remove(emptySlots, 1)
		end
	end

	return finalMap
end


function EnchantCollectionUtil:GetFakePositionMap(slotData)
	if C_Player:IsDefaultClass() then
		return self:GetFakePositionMapDefaultClass(slotData)
	end

	local newMap = {unpack(self.defaultSlotMap)}

	local leg = {}
	local epic = {}
	local rare = {}
	local normal = {}
	local empty = {}

	local MAX_LEG = 1
	local MAX_EPIC = C_Player:IsDefaultClass() and 3 or 3
	local MAX_RARE = C_Player:IsDefaultClass() and 6 or nil

	local firstAvailableSlot = 2 -- any rarity can start from slot 2

	for i = 1, #slotData do
		local REData = C_MysticEnchant.GetEnchantInfoBySpell(slotData[i])
		local quality = REData and EnchantCollectionUtil:GetQualityFromQualityName(REData.Quality)

		if not(quality) then
			table.insert(empty, i)
		elseif (quality == Enum.ItemQuality.Legendary) then
			table.insert(leg, i)
		elseif (quality == Enum.ItemQuality.Epic) then
			table.insert(epic, i)
		elseif MAX_RARE and (quality == Enum.ItemQuality.Rare) then
			table.insert(rare, i)
		else
			table.insert(normal, i)
		end
	end

	if (#leg > MAX_LEG) or (#epic > MAX_EPIC) or (MAX_RARE and (#rare > MAX_RARE)) then
		dprint("EnchantCollectionUtil: Map contains wrong data, don't sort.")
		return newMap
	end

	if next(leg) then
		for i = 1, #leg do -- legendary always go to slot 1. Or leave slot 1 empty
			newMap[1] = leg[i]
		end
	else
		newMap[1] = next(empty) and empty[1]
		table.remove(empty, 1)
	end

	if next(epic) then
		for i = 1, #epic do
			newMap[firstAvailableSlot] = epic[i]
			firstAvailableSlot = firstAvailableSlot + 1
		end
	end

	if MAX_RARE and next(rare) then
		for i = 1, #rare do
			newMap[firstAvailableSlot] = rare[i]
			firstAvailableSlot = firstAvailableSlot + 1
		end
	end

	if next(normal) then
		for i = 1, #normal do
			newMap[firstAvailableSlot] = normal[i]
			firstAvailableSlot = firstAvailableSlot + 1
		end
	end

	if next(empty) then
		for i = 1, #empty do
			newMap[firstAvailableSlot] = empty[i]
			firstAvailableSlot = firstAvailableSlot + 1
		end
	end

	return newMap
end

function EnchantCollectionUtil:GetSlotMapForEnchants(slotData)
	local needsFix = false

	for i = 1, #slotData do
		local REData = C_MysticEnchant.GetEnchantInfoBySpell(slotData[i]) or {Quality = "RE_QUALITY_UNCOMMON"}
		local quality = EnchantCollectionUtil:GetQualityFromQualityName(REData.Quality)

		if not(self:CanApplyQualityToSlot(i, quality)) then
			needsFix = true
		end
	end

	if not(needsFix) then
		return self.defaultSlotMap
	else
		return self:GetFakePositionMap(slotData)
	end
end

-- this should really happen but if so - purge slot map and re-create it
function EnchantCollectionUtil:CheckSlotMap()
	local slotData = {}
	
	for i = 1, #self.slotSettings do
		slotData[i] = self:GetSlotData(i)
	end

	local needsFix = false

	for i = 1, #slotData do
		local REData = C_MysticEnchant.GetEnchantInfoBySpell(slotData[i])
		local quality = REData and EnchantCollectionUtil:GetQualityFromQualityName(REData.Quality)

		if REData and not(self:CanApplyQualityToSlot(i, quality)) then
			dprint("EnchantCollectionUtil: Can not apply slot "..i.." quality "..quality.." spellID: "..slotData[i])
			needsFix = true
		end
	end

	if needsFix then
		dprint("EnchantCollectionUtil: SLOT MAP NEEDS UPDATE")
		return false
	else
		dprint("EnchantCollectionUtil: SLOT MAP IS FINE")
		return true
	end
end

function EnchantCollectionUtil:Init()
	local activePresetIndex = MysticEnchantManagerUtil.GetActivePreset()
	local slotMap = MysticEnchantManagerUtil.GetPresetSlotMap(activePresetIndex)
  	
  	-- always have self.slotMap self:GetSlotData recieves values according to self.slotMap
	if not(slotMap) then
		local slotData = {}
		
		for i = 1, #self.slotSettings do
			slotData[i] = self:GetSlotData(i)
		end

		dprint("EnchantCollectionUtil: Generating new map for spec "..activePresetIndex)

		self.slotMap = self:GetSlotMapForEnchants(slotData)

		MysticEnchantManagerUtil.UpdatePresetSlotMap(activePresetIndex, self.slotMap)
	else
		self.slotMap = slotMap
		-- edit real slot map to check it
		if not(self:CheckSlotMap()) then
			self.slotMap = {unpack(self.defaultSlotMap)}
			MysticEnchantManagerUtil.UpdatePresetSlotMap(activePresetIndex, nil)
			self:Init()
		end
	end

	C_Hook:SendEvent("MYSTIC_ENCHANT_SLOT_MAP_REFRESH")
end

function EnchantCollectionUtil:GetRealSlotID(slot)
	return self.slotMap[slot]
end

function EnchantCollectionUtil:GetFakeSlotID(slot)
	for i = 1, self.maxCollectionButtons do
		if (self.slotMap[i] == slot) then
			return i
		end
	end
end

-------------------------------------------------------------------------------
--                                 Main logic                                --
-------------------------------------------------------------------------------
function EnchantCollectionUtil:MYSTIC_ENCHANT_LEARNED(spellID)
	if (EnchantCollection and EnchantCollection:IsVisible()) then
		return
	end

	if Collections then Collections:GoToTab(Collections.Tabs.MysticEnchants) end

	if (EnchantCollection) then
		EnchantCollection:MYSTIC_ENCHANT_LEARNED(spellID)
	else
		Timer.After(0.5, function() C_Hook:SendEvent("MYSTIC_ENCHANT_LEARNED", spellID) end)
	end
end

function EnchantCollectionUtil:MYSTIC_ENCHANT_PROGRESS_UPDATE(progress, level)
	if (EnchantCollection and EnchantCollection:IsVisible()) then
		return
	end

	if Collections then Collections:GoToTab(Collections.Tabs.MysticEnchants) end

	if (EnchantCollection) then
		EnchantCollection:MYSTIC_ENCHANT_PROGRESS_UPDATE(progress, level)
	else
		Timer.After(0.5, function() C_Hook:SendEvent("MYSTIC_ENCHANT_PROGRESS_UPDATE", progress, level) end)
	end
end
function EnchantCollectionUtil:MYSTIC_ALTAR_USED()
	if Collections then Collections:GoToTab(Collections.Tabs.MysticEnchants) end
end

function EnchantCollectionUtil:MYSTIC_SCROLL_USED(itemID)
	if Collections then Collections:GoToTab(Collections.Tabs.MysticEnchants) end
	
	if (EnchantCollection) then
		EnchantCollection:MYSTIC_SCROLL_USED(itemID)
	else
		Timer.After(0.5, function() C_Hook:SendEvent("MYSTIC_SCROLL_USED", itemID) end)
	end
end

function EnchantCollectionUtil:MYSTIC_ALTAR_CLOSED()
	if Collections and Collections:IsVisible() then
		if Collections:GetCurrentTabID() == Collections.Tabs.MysticEnchants then
			HideUIPanel(Collections)
		end
	end
end

function EnchantCollectionUtil:MYSTIC_ENCHANT_UNLOCK_PRESET_USED()
	if Collections then Collections:GoToTab(Collections.Tabs.MysticEnchants) end

	if EnchantCollection then
		EnchantCollection:MYSTIC_ENCHANT_UNLOCK_PRESET_USED()
	end
end

function EnchantCollectionUtil:HandleError(func, funcArgs, success, errorStr, ...)
	--dprint(errorStr)
	--DevTools_Dump(funcArgs)

	if success then
		return false
	end

	if type(errorStr) ~= "string" or string.isNilOrEmpty(errorStr) then
		return false
	end

	if string.find(errorStr, "_OK$") then
		C_Logger.Error("EnchantCollectionUtil:HandleError: Error string %s ends with _OK but success is false.", errorStr)
		return false
	end

	if (self.specialErrors[errorStr]) then
		C_Hook:SendEvent("MYSTIC_ALTAR_CLOSED")
	end

	local error = _G[errorStr] or errorStr

	if errorStr == "RE_COLLECTION_REFORGE_NO_MONEY" then
		if func == "CanCollectionReforgeSlot" then
			local slotID, spellID = unpack(funcArgs)
			if spellID then
				local tokenCost, moneyCost = C_MysticEnchant.GetCollectionReforgeSlotCost(spellID)
				error = error:format(tokenCost, BreakUpLargeMoneyString(moneyCost, true))
			end
		elseif func == "CanCollectionReforgeItem" then
			local itemID, spellID = unpack(funcArgs)
			if spellID then
				local tokenCost, moneyCost = C_MysticEnchant.GetCollectionReforgeItemCost(spellID)
				error = error:format(tokenCost, BreakUpLargeMoneyString(moneyCost, true))
			end
		else
			local _, _, totalRequiredMoney, totalRequiredTokens = ...
			error = error:format(totalRequiredTokens, BreakUpLargeMoneyString(totalRequiredMoney, true))
		end
	end
	SendSystemMessage("|cffFF0000"..error.."|r")
	UIErrorsFrame:AddMessage(error, 1, 0, 0)
	
	return true
end

function EnchantCollectionUtil:HandleCheck(checkFunc, ...)
	if self:HandleError(checkFunc, {...}, C_MysticEnchant[checkFunc](...)) then
		return false
	end

	return true
end

function EnchantCollectionUtil:AttemptOperation(func, checkFunc, ...)
	dprint("EnchantCollectionUtil:AttemptOperation "..func..", "..checkFunc)

	if self:HandleCheck(checkFunc, ...) then
		C_MysticEnchant[func](...)
		return true
	end

	return false
end

function EnchantCollectionUtil:GetAltar()
	return C_MysticEnchant.HasNearbyMysticAltar()
end

function EnchantCollectionUtil:GetQualityFromQualityName(quality)
	return Enum.EnchantQualityEnum[quality] or Enum.ItemQuality.Uncommon
end

function EnchantCollectionUtil:GetSlotSettings(id)
	return self.slotSettings[id]
end

function EnchantCollectionUtil:GetBorderStyleForSlot(slot)
	local state = slot:GetState() or Enum.ECSlotStates.Unknown
	local quality = slot:GetQuality()

	if (state == Enum.ECSlotStates.Known) then
		return Enum.ECSlotBorderStylesKnown[quality] or "EnchantSlotBorderKnownEpic"
	elseif (state == Enum.ECSlotStates.Unknown) then
		return Enum.ECSlotBorderStylesUnKnown[quality] or "EnchantSlotBorderUnknownNormal"
	end

	return "EnchantSlotBorderUnknownNormal"
end

function EnchantCollectionUtil:GetBorderStyleAnimated(slot)
	local quality = slot:GetQuality()

	return Enum.ECSlotBorderStylesAnimated[quality] or "EnchantSlotBorderAnimatedNormal"
end


function EnchantCollectionUtil:GetQuestionMarkStyle(slot)
	local quality = slot:GetQuality()
	return Enum.ECQuestionMarkStyles[quality] or "EnchantSlotQuestionMarkNormal"
end

-- TODO: Maybe worth replacing later via pre-calculated texture coordinates
function EnchantCollectionUtil:SetTexRotationWithCoord(region, radians, L, R, T, B)
	radians = (math.pi / 4) - radians
	local Cx, Cy = (L + R) / 2, (T + B) / 2
	local Z = math.sqrt((R - Cx)^2 + (B - Cy)^2)
	local Zcos, Zsin = Z * math.cos(radians), Z * math.sin(radians)

	region:SetTexCoord(Cx - Zsin, Cy - Zcos, Cx - Zcos, Cy + Zsin, Cx + Zcos, Cy - Zsin, Cx + Zsin, Cy + Zcos)
end

function EnchantCollectionUtil:IsItemDataPosAndEntryEqual(itemDataA, itemDataB)
	if not(itemDataA.Entry == itemDataB.Entry) then
		return false
	end

	if not(itemDataA.Bag == itemDataB.Bag) then
		return false
	end

	if not(itemDataA.Slot == itemDataB.Slot) then
		return false
	end

	return true
end

function EnchantCollectionUtil:IsItemGUIDLowEqual(itemDataA, itemDataB)
	if not(itemDataA.Entry == itemDataB.Entry) then
		return false
	end

	if not(itemDataA.Guid == itemDataB.Guid) then
		return false
	end

	return true
end

function EnchantCollectionUtil:GetTempSlotData(slot)
	for i, tempEnchData in pairs(self.tempSlotData) do
		if ((tempEnchData.RESlot == slot) or (tempEnchData.Slot == slot)) and tempEnchData.Enchant then
			return tempEnchData.Enchant.SpellID
		end
	end
end

function EnchantCollectionUtil:GetSlotData(slot)
	slot = self:GetRealSlotID(slot)

	return self:GetTempSlotData(slot) or C_MysticEnchant.GetAppliedEnchant("player", slot)
end

function EnchantCollectionUtil:RefreshTempData()
	self.tempSlotData = C_MysticEnchant.GetApplyChanges()

	if not(self:HasStagedChanges()) then
		self.tempSlotData = C_MysticEnchant.GetCollectionReforgeChanges()
	end
end

function EnchantCollectionUtil:HasRequiredLevelForSlot(slot)
	local reqLevel = self.slotSettings[slot].requiredLevel or 1

	if UnitLevel("player") < reqLevel then
		return false, reqLevel
	end

	return true
end

function EnchantCollectionUtil:CanApplyQualityToSlot(slot, quality)
	-- Legendary can be applied only to legendary, epic only to epic and rare/uncommon to anywhere besides legendary.
	
	-- rare only to rare for og classes
	if ((quality == Enum.ItemQuality.Legendary) or (quality == Enum.ItemQuality.Epic) or (quality == Enum.ItemQuality.Vanity) or (C_Player:IsDefaultClass() and (quality == Enum.ItemQuality.Rare))) and (quality ~= self.slotSettings[slot].quality) then
		return false
	end

	-- legendary to legendary only, artifact to artifact
	if (quality ~= self.slotSettings[slot].quality) and ( (self.slotSettings[slot].quality == Enum.ItemQuality.Vanity) or (self.slotSettings[slot].quality == Enum.ItemQuality.Vanity) ) then
		return false
	end

	return true
end

function EnchantCollectionUtil:ApplyScrollEnchant(slot, itemData)
	if not(itemData) then
		return false, "Item data not found for scroll"
	end

	local item = Item:CreateFromID(itemData.Entry)

	if not(self.slotSettings[slot]) then
		return false, "Such slot does not exist "..slot
	end

	if not(self:CanApplyQualityToSlot(slot, item:GetQuality())) then
		return false, ENCHANT_ERROR_SCROLL_POS
	end

	slot = self:GetRealSlotID(slot)

	local result = EnchantCollectionUtil:AttemptOperation("ApplySlot", "CanApplySlot", slot, itemData.Guid)

	self:RefreshTempData()

	C_Hook:SendEvent("MYSTIC_ENCHANT_SLOT_UPDATE", slot)
	return result
end

function EnchantCollectionUtil:ApplyCollectionEnchant(slot, spellID)
	local REData = C_MysticEnchant.GetEnchantInfoBySpell(spellID)

	if not(REData) then
		return false, "REData not found for enchant"
	end

	if not(self.slotSettings[slot]) then
		return false, "Such slot does not exist "..slot
	end

	local quality = EnchantCollectionUtil:GetQualityFromQualityName(REData.Quality)

	if not(self:CanApplyQualityToSlot(slot, quality)) then
		return false, ENCHANT_ERROR_SCROLL_POS
	end

	slot = self:GetRealSlotID(slot)

	local result = EnchantCollectionUtil:AttemptOperation("CollectionReforgeSlot", "CanCollectionReforgeSlot", slot, spellID)

	self:RefreshTempData()

	C_Hook:SendEvent("MYSTIC_ENCHANT_SLOT_UPDATE", slot)
	return result
end

-- TODO: Not used atm
function EnchantCollectionUtil:RefundEnchant(slot)
	if not(self.slotSettings[slot]) then
		return false, "Such slot does not exist "..slot
	end

	slot = self:GetRealSlotID(slot)

	if (self:GetTempSlotData(slot)) then
		C_MysticEnchant.UndoApply(slot)
		C_MysticEnchant.UndoCollectionReforge(slot)
		
		self:RefreshTempData()

		C_Hook:SendEvent("MYSTIC_ENCHANT_SLOT_UPDATE", slot)
		return true
	else
		return false
	end
end

function EnchantCollectionUtil:HasStagedChanges()
	local hasChanges = false
	local isOverwritingUncollected = false
	local appliedEnchantID, appliedEnchant
	for _, tempEnchData in pairs(self.tempSlotData) do
		if tempEnchData.Enchant then
			hasChanges = true
			appliedEnchantID = C_MysticEnchant.GetAppliedEnchant("player", tempEnchData.Slot)
			if appliedEnchantID then
				appliedEnchant = C_MysticEnchant.GetEnchantInfoBySpell(appliedEnchantID)
				if appliedEnchant and not appliedEnchant.Known then
					isOverwritingUncollected = true
				end
			end
		end
	end

	return hasChanges, isOverwritingUncollected
end

function EnchantCollectionUtil:IsCollectionReforge()
	local hasChanges = false
	local isOverwritingUncollected = false
	local appliedEnchantID, appliedEnchant
	for _, tempEnchData in pairs(self.tempSlotData) do
		if tempEnchData.Enchant and tempEnchData.Slot then
			hasChanges = true
			appliedEnchantID = C_MysticEnchant.GetAppliedEnchant("player", tempEnchData.Slot)
			if appliedEnchantID then
				appliedEnchant = C_MysticEnchant.GetEnchantInfoBySpell(appliedEnchantID)
				if appliedEnchant and not appliedEnchant.Known then
					isOverwritingUncollected = true
				end
			end
		end
	end

	return hasChanges, isOverwritingUncollected
end

function EnchantCollectionUtil:ClearStagedChanges()
	for _, tempEnchData in pairs(self.tempSlotData) do
		local slot = nil
		if (tempEnchData.RESlot) then
			slot = tempEnchData.RESlot
			C_MysticEnchant.UndoApply(slot)
		elseif (tempEnchData.Slot) then
			slot = tempEnchData.Slot
			C_MysticEnchant.UndoCollectionReforge(slot)
		end

		self:RefreshTempData()

		C_Hook:SendEvent("MYSTIC_ENCHANT_SLOT_UPDATE", slot)
	end
end

function EnchantCollectionUtil:Apply()
	dprint("EnchantCollectionUtil:Apply")

	if (self:IsCollectionReforge()) then
		local result = EnchantCollectionUtil:AttemptOperation("SaveCollectionReforge", "CanSaveCollectionReforge")

		if (result) then
			self:ClearStagedChanges()
			return true
		end

		return false
	end

	local result = EnchantCollectionUtil:AttemptOperation("SaveApply", "CanSaveApply")

	if (result) then
		self:ClearStagedChanges()
		return true
	end

	return false
end

-- TODO: Move costs to its own util probably
function EnchantCollectionUtil:GetCollectionReforgeSlotCost(spellID)
	local tokenCost, moneyCost = C_MysticEnchant.GetCollectionReforgeSlotCost(spellID)

	local cost = { 
		[Enum.UnlearnCost.MarksOfAscension] = tokenCost or 0,
		[Enum.UnlearnCost.Gold] = moneyCost or 0 
	}

	return cost
end

function EnchantCollectionUtil:GetCollectionReforgeItemCost(spellID)
	local _, moneyCost = C_MysticEnchant.GetCollectionReforgeItemCost(spellID)

	local cost = { 
		[Enum.UnlearnCost.Gold] = moneyCost or 0 
	}
	
	local items = {
	}

	local indexTable = {Enum.UnlearnCost.Gold}
	local finalCost = {}

	CostUtil:FinalazeCost(items, cost, finalCost, indexTable)

	return finalCost
end

function EnchantCollectionUtil:GetCollectionReforgeSlotCostWithAppliedChanges(spellID)
	local tokenCost, moneyCost = C_MysticEnchant.GetCollectionReforgeSlotCost(spellID)

	local costOfChanges = EnchantCollectionUtil:CalculateCollectionReforgeCost()

	local items = {
		[Enum.UnlearnCost.MarksOfAscension] = GetItemCount(ItemData.MARK_OF_ASCENSION),
	}

	if costOfChanges and (costOfChanges[Enum.UnlearnCost.MarksOfAscension]) then
		if (items[Enum.UnlearnCost.MarksOfAscension] - costOfChanges[Enum.UnlearnCost.MarksOfAscension] - tokenCost) < 0 then
			return {[Enum.UnlearnCost.Gold] = moneyCost}
		end
	elseif (items[Enum.UnlearnCost.MarksOfAscension] - tokenCost) < 0 then
		return {[Enum.UnlearnCost.Gold] = moneyCost}
	end

	return {[Enum.UnlearnCost.MarksOfAscension] = tokenCost}
end

function EnchantCollectionUtil:CalculateCollectionReforgeCost()
	if not(self:IsCollectionReforge()) then
		return
	end

	local items = {
		[Enum.UnlearnCost.MarksOfAscension] = GetItemCount(ItemData.MARK_OF_ASCENSION),
	}

	local indexTable = {Enum.UnlearnCost.MarksOfAscension, Enum.UnlearnCost.Gold}
	local finalCost = {}

	for _, tempEnchData in pairs(self.tempSlotData) do
		if tempEnchData.Enchant then
			CostUtil:FinalazeCost(items, self:GetCollectionReforgeSlotCost(tempEnchData.Enchant.SpellID), finalCost, indexTable)
		end
	end

	return finalCost
end

function EnchantCollectionUtil:CalculateExtractCost(SpellID)
	local items = {
		[Enum.UnlearnCost.MysticExtract] = GetItemCount(ItemData.MYSTIC_EXTRACT),
		[Enum.UnlearnCost.MarksOfAscension] = GetItemCount(ItemData.MARK_OF_ASCENSION),
	}

	local indexTable = {Enum.UnlearnCost.MysticExtract, Enum.UnlearnCost.MarksOfAscension}
	local finalCost = {}

	local tokenCost, markCost = C_MysticEnchant.GetDisenchantCost(SpellID, MysticEnchantUtil.NeedsToPurchaseExtract())

	local cost = {
		[Enum.UnlearnCost.MysticExtract] = tokenCost or 0,
		[Enum.UnlearnCost.MarksOfAscension] = markCost or 0,
	}

	CostUtil:FinalazeCost(items, cost, finalCost, indexTable)

	return finalCost
end

function EnchantCollectionUtil:CalculateReforgeCost()
	local items = {
		[Enum.UnlearnCost.MarksOfAscension] = GetItemCount(ItemData.MARK_OF_ASCENSION),
	}

	local indexTable = {Enum.UnlearnCost.MarksOfAscension}
	local finalCost = {}

	local tokenCost = C_MysticEnchant.GetReforgeCost()
	local cost = { 
		[Enum.UnlearnCost.MarksOfAscension] = tokenCost or 0,
	}

	CostUtil:FinalazeCost(items, cost, finalCost, indexTable)

	return finalCost
end

function EnchantCollectionUtil:ShowDestroySlotDialogue(slot, spellID)
	slot = self:GetRealSlotID(slot)

	local Closure = function() if self:AttemptOperation("Destroy", "CanDestroy", slot) then PlaySound(SOUNDKIT.SPELL_PR_ARTIFACT_LIGHTSWRATH_CAST_05) end end

	EnchantCollectionUtil:HandleCostDialogue(string.format(ENCHANT_COLLECTION_DESTROY_SLOT, (LinkUtil:GetSpellLink(spellID) or "")), Closure, nil)
end

function EnchantCollectionUtil:ShowApplyDialogue(func)
	local isReforge, hasUncollectedChanges = self:IsCollectionReforge()
	if isReforge then
		local cost = self:CalculateCollectionReforgeCost()
		if hasUncollectedChanges then
			self:HandleCostDialogue(ENCHANT_COLLECTION_APPLY_COLLECTION_REFORGE_WARN, func, cost)
		else
			self:HandleCostDialogue(ENCHANT_COLLECTION_APPLY_COLLECTION_REFORGE, func, cost)
		end
		return
	elseif (self:HasStagedChanges()) then
		func()
		return
	end
end

function EnchantCollectionUtil:ShowDisenchantItemDialogue(itemID, GUIDLow)
	local Closure = function() self:AttemptOperation("DisenchantItem", "CanDisenchantItem", GUIDLow, MysticEnchantUtil.NeedsToPurchaseExtract()) end
	local item = Item:CreateFromID(itemID)
	local msg = string.format(ENCHANT_COLLECTION_DISENCHANT_ITEM, (item:GetLink() or ""))

	local REData = C_MysticEnchant.GetEnchantInfoByItem(itemID)
	EnchantCollectionUtil:HandleCostDialogue(msg, Closure, self:CalculateExtractCost(REData.SpellID))
end

function EnchantCollectionUtil:ShowDisenchantSlotDialogue(slot, spellID)
	slot = self:GetRealSlotID(slot)

	local Closure = function() self:AttemptOperation("DisenchantSlot", "CanDisenchantSlot", slot, MysticEnchantUtil.NeedsToPurchaseExtract()) end
	local msg = string.format(ENCHANT_COLLECTION_DISENCHANT_SLOT, (LinkUtil:GetSpellLink(spellID) or ""))

	EnchantCollectionUtil:HandleCostDialogue(msg, Closure, self:CalculateExtractCost(spellID))
end

function EnchantCollectionUtil:ShowCollectionReforgeItemDialogue(itemID, GUIDLow, spellID, func)
	local Closure = function() if self:AttemptOperation("CollectionReforgeItem", "CanCollectionReforgeItem", GUIDLow, spellID) then func() end end
	local item = Item:CreateFromID(itemID)
	local msg = string.format(ENCHANT_COLLECTION_SCROLL_COLLECTION_REFORGE_DIALOGUE, (LinkUtil:GetSpellLink(spellID) or ""), (item:GetLink() or ""))

	EnchantCollectionUtil:HandleCostDialogue(msg, Closure, self:GetCollectionReforgeItemCost(spellID))
end

-- TODO: Consider moving to CostUtil
function EnchantCollectionUtil:FormatCostIconOnly(cost)
	local msg = ""
	local canPay = CostUtil:CanPayThePrice(cost)
	local colorStr = canPay and "|cffFFFFFF" or "|cffFF0000"

	local indexCount = 1

    for index, amount in pairs(cost) do
    	local costStr = CostUtil:FormatCost(index, amount, true)

    	if (amount == 1) then
    		costStr = string.gsub(costStr, "^x1", "")
    	end

        msg = msg..colorStr..costStr.."|r"

        if (indexCount > 1) then
        	msg = msg.."\n"
        end

        indexCount = indexCount + 1
    end

    return msg
end

function EnchantCollectionUtil:HandleCostDialogue(msg, func, cost)
	StaticPopupDialogs["ASC_APPLY_EC_CONFIRM"].OnAccept = func

	local canPay, isFree = CostUtil:CanPayThePrice(cost)

	if not(isFree) then
		msg = msg..THIS_WOULD_REQUIRE

	    for index, amount in pairs(cost) do
	        msg = msg..CostUtil:FormatCost(index, amount).."\n"
	    end
	end

    StaticPopupDialogs["ASC_APPLY_EC_CONFIRM"].canPay = canPay
    StaticPopupDialogs["ASC_APPLY_EC_CONFIRM"].text = msg
	StaticPopup_Show("ASC_APPLY_EC_CONFIRM")
end

function EnchantCollectionUtil:GetSpecString(REData)
	local specString = nil

	if not REData.ClassRequirements then
		return ""
	end

	local existingClasses = {}
	
	for i, classRequirement in ipairs(REData.ClassRequirements) do
		local class = classRequirement.ClassType

		if not existingClasses[class] then
			local classFileName = CharacterAdvancementUtil.GetClassFileByDBC(class)
			local coloredStr = ClassInfoUtil.GetColoredClassName(classFileName)

			existingClasses[class] = true

			if coloredStr then
				if class then
					specString = (coloredStr or "")..(specString and ", "..specString or "")
				end
			end
		end
	end

	return specString
end

function EnchantCollectionUtil.IsClassAndSpecAppropriate(enchant)
	local missingAE, missingTE
	local investedAE, investedTE

	if enchant and enchant.ClassRequirements then
		for i, classRequirement in ipairs(enchant.ClassRequirements) do
			for _, tabType in ipairs(classRequirement.TabTypes) do
				investedAE = C_CharacterAdvancement.GetLearnedAE(classRequirement.ClassType, tabType.Tab)
				investedTE = C_CharacterAdvancement.GetLearnedTE(classRequirement.ClassType, tabType.Tab)

				if tabType.RequiredTE > 0 then
					if investedTE < tabType.RequiredTE then
						missingTE = true
					else
						return true
					end
				end

				if tabType.RequiredAE > 0 then
					if investedAE < tabType.RequiredAE then
						missingAE = true
					else
						return true
					end
				end
			end
		end
	end
	
	return not missingAE and not missingTE
end 