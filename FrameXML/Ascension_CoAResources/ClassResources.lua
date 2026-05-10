if not IsCustomClass() then return end

local class = C_Player:GetClass()

local ClassMixin = {
	minLevel = 1
}

if class == "CULTIST" then
	ClassMixin.minLevel = 2

	function ClassMixin:OnLoad()
		MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinCultist)
		CoAResourceOrb:Show()
		--CoAResourceSegmentBar:ShowTemplate("DoomVoid", 0, 6, 800431)
	end

	function ClassMixin:OnPlayerAura()
		local stacks = select(4, AuraUtil.GetDebuff("player", 500706, true, AuraUtil.Predicate.MatchesSpellID))

		local max = 100 --GetSpellMaxStack(500706)
		local value = math.min(100, stacks or 0)
		--local pct = (value*100)/max
		CoAResourceOrb:SetProgress(value, value, max)

		stacks = select(4, AuraUtil.GetBuff("player", 800431, true, AuraUtil.Predicate.MatchesSpellID))
		--CoAResourceSegmentBar:SetValue(stacks or 0)
	end

elseif class == "FLESHWARDEN" then -- Knight of Xoroth
	function ClassMixin:OnLoad()
		local maxOrbs = 6
		CoAResourceSegmentBar:ShowTemplate("FleshOrbs", 0, maxOrbs, 500906)
	end

	function ClassMixin:OnPlayerAura()
		local stacks = select(4, AuraUtil.GetBuff("player", 500906, true, AuraUtil.Predicate.MatchesSpellID))
		CoAResourceSegmentBar:SetValue(stacks or 0)

		--[[if C_Player:GetLevel() >= 25 then
			CoAResourceSegmentBar:SetMaxValue(6)
		else
			CoAResourceSegmentBar:SetMaxValue(4)
		end]]--
	end
	
elseif class == "PYROMANCER" then
	function ClassMixin:OnLoad()
		self:OnPlayerAura()
	end
	
	function ClassMixin:OnPlayerAura()
		if C_CharacterAdvancement.IsKnownID(4039) then
			if not CoAResourceSegmentBar:IsShown() then
				CoAResourceSegmentBar:ShowTemplate("PyroBreath", 0, 5, 801907)
			end
		else
			CoAResourceSegmentBar:HideTemplate("PyroBreath")
			return
		end
		local stacks = select(4, AuraUtil.GetDebuff("player", 801907, true, AuraUtil.Predicate.MatchesSpellID))
		if stacks then
			CoAResourceSegmentBar:SetValue(stacks)
		else
			CoAResourceSegmentBar:ShowTemplate("PyroBreath", 0, 5)
		end
	end

elseif class == "RANGER" then
	function ClassMixin:OnLoad()
		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if IsSpellKnown(802036) then
			if not CoAResourceSegmentBar:IsShown() then
				CoAResourceSegmentBar:ShowTemplate("RangerCombo", 0, 5, 804329)
			end

			local stacks = select(4, AuraUtil.GetBuff("player", 804329, true, AuraUtil.Predicate.MatchesSpellID))
			CoAResourceSegmentBar:SetValue(stacks or 0)
		end
	end

elseif class == "REAPER" then
	ClassMixin.minLevel = 2
	Mixin(ClassMixin, ClassMixinReaper)
elseif class == "SPIRITMAGE" then
	Mixin(ClassMixin, ClassMixinRuneMaster)
elseif class == "CHRONOMANCER" then
	Mixin(ClassMixin, ClassMixinChronomancer)
elseif class == "STORMBRINGER" then
	ClassMixin.minLevel = 2
	Mixin(ClassMixin, ClassMixinStormbringer)
elseif class == "MONK" then
	--Mixin(ClassMixin, ClassMixinTemplar)
elseif class == "NECROMANCER" then
	ClassMixin.minLevel = 1

	function ClassMixin:OnPlayerAura()
		local stacks = select(4, AuraUtil.GetDebuff("player", 525004, true, AuraUtil.Predicate.MatchesSpellID)) or 0
		local maxStacks = GetSpellMaxStack and GetSpellMaxStack(525004) or 4

		CoAMultiCastActionBarFrame:SetNumButtons(maxStacks)
		CoAMultiCastActionBarFrame:UpdateResource(stacks, maxStacks)
		CoAMultiCastActionBarFrame:UPDATE_MULTI_CAST_ACTIONBAR()
	end

	function ClassMixin:OnLoad()
		MixinAndLoadScripts(CoAMultiCastActionBarFrame, CoANecromancerMultiCastMixin)
		CoAMultiCastActionBarFrame:SetSpells(NECROMANCER_SUMMON_SPELLS)
		CoAMultiCastActionBarFrame:SetDefaultTexture("Interface\\Icons\\inv_necro_life_force_empty")
		self:OnPlayerAura()
	end
elseif class == "DEMONHUNTER" then
	local buff = 800058

	function ClassMixin:OnLoad()
		CoAResourceSegmentBar:ShowTemplate("DHCharges", 0, GetSpellMaxStack(buff), buff)
	end

	function ClassMixin:OnPlayerAura()
		local stacks = select(4, AuraUtil.GetBuff("player", buff, true, AuraUtil.Predicate.MatchesSpellID))
		CoAResourceSegmentBar:SetMaxValue(GetSpellMaxStack(buff) or 4)
		CoAResourceSegmentBar:SetValue(stacks or 0)
	end
elseif class == "SONOFARUGAL" then
	ClassMixin.minLevel = 10

	function ClassMixin:OnLoad()
		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if C_CharacterAdvancement.IsKnownID(9905) then
			if not CoAResourceOrb:IsShown() then
				if not(CoAResourceOrb.init) then
					MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinWorgen)
				end

				CoAResourceOrb:SetWorgen()	
				CoAResourceOrb:Show()
			end

			local stacks = select(4, AuraUtil.GetDebuff("player", 680687, true, AuraUtil.Predicate.MatchesSpellID)) or 0
			CoAResourceOrb:SetProgress(stacks*10, stacks, 10)
		elseif IsSpellKnown(500107) then -- TODO: Replace with proper check
			if not CoAResourceOrb:IsShown() then
				if not(CoAResourceOrb.init) then
					MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinWorgen)
				end

				CoAResourceOrb:SetThirst()	
				CoAResourceOrb:Show()
			end

			local stacks = select(4, AuraUtil.GetDebuff("player", 706613, true, AuraUtil.Predicate.MatchesSpellID)) or 0
			CoAResourceOrb:SetProgress(stacks*10, stacks, 10)
		else
			CoAResourceOrb:Hide()
			return
		end
	end
elseif class == "SUNCLERIC" then
	ClassMixin.minLevel = 2
	
	function ClassMixin:OnLoad()
		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if not CoAResourceOrb.init then
			MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbSunCleric)
			CoAResourceOrb:Show()
		end

		local stacks = select(4, AuraUtil.GetBuff("player", 500149, true, AuraUtil.Predicate.MatchesSpellID)) or 0
		local sunsetStacks = select(4, AuraUtil.GetDebuff("player", 804584, true, AuraUtil.Predicate.MatchesSpellID)) or 0

		if sunsetStacks and (sunsetStacks ~= 0) then
			CoAResourceOrb:SetSunset(true)
			local max = C_CharacterAdvancement.GetTalentRankByID(29182)
			CoAResourceOrb:SetProgress(sunsetStacks, sunsetStacks, 5+max) -- TODO: Properly define max sunset
		else
			CoAResourceOrb:SetSunset(false)
			CoAResourceOrb:SetProgress(stacks, stacks, GetSpellMaxStack(500149))
		end
	end
elseif class == "BARBARIAN" then
	ClassMixin.minLevel = 10

	function ClassMixin:OnLoad()
		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if C_CharacterAdvancement.IsKnownID(31153) then
			if not CoAResourceOrb:IsShown() then
				if not(CoAResourceOrb.init) then
					MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinBarbarian)
				end
				CoAResourceOrb:Show()
			end

			local stacks = select(4, AuraUtil.GetBuff("player", 805813, true, AuraUtil.Predicate.MatchesSpellID)) or 0
			CoAResourceOrb:SetProgress(stacks*10, stacks, 10)
		else
			CoAResourceOrb:Hide()
			return
		end
	end
elseif class == "WILDWALKER" then
	function ClassMixin:OnLoad()
		MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinPrimalist)

		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if C_CharacterAdvancement.IsKnownID(7535) then
			CoAResourceOrb:Show()
			local stacks = select(4, AuraUtil.GetBuff("player", 680441, true, AuraUtil.Predicate.MatchesSpellID)) or 0
			CoAResourceOrb:SetProgress(stacks, stacks, 15)
		else
			CoAResourceOrb:Hide()
			return
		end
	end
elseif class == "STARCALLER" then
	function ClassMixin:OnLoad()
		MixinAndLoadScripts(CoAResourceOrb, CoAResourceOrbMixinStarcaller)

		self:OnPlayerAura()
	end

	function ClassMixin:OnPlayerAura()
		if C_CharacterAdvancement.IsKnownID(31067) then
			CoAResourceOrb:Show()
			local stacks = select(4, AuraUtil.GetBuff("player", 802985, true, AuraUtil.Predicate.MatchesSpellID)) or 0
			local maxStacks = GetSpellMaxStack(802985) or 4

			--[[if C_CharacterAdvancement.IsKnownID(29662) then
				local currentRank, maxRanks = C_CharacterAdvancement.GetTalentRankByID(29662)
				maxStacks = maxStacks + currentRank*2
			end]]--
			
			CoAResourceOrb:SetProgress(stacks, stacks, maxStacks)
		else
			CoAResourceOrb:Hide()
			return
		end
	end
end

local EventHandler = {
	Mixin = ClassMixin
}

function EventHandler:UNIT_AURA(unit)
	if unit == "player" then
		if self.Mixin and self.Mixin.OnPlayerAura then
			self.Mixin:OnPlayerAura()
		end
	elseif unit == "target" then
		if self.Mixin and self.Mixin.OnTargetAura then
			self.Mixin:OnTargetAura()
		end
	end
end

function EventHandler:CHARACTER_ADVANCEMENT_PENDING_BUILD_UPDATED()
	if self.Mixin and self.Mixin.OnPlayerAura then
		self.Mixin:OnPlayerAura()
	end
end

function EventHandler:PLAYER_TARGET_CHANGED()
	if self.Mixin and self.Mixin.OnTargetAura then
		self.Mixin:OnTargetAura()
	end
end

function EventHandler:PLAYER_LEVEL_UP(level)
	if not self.Mixin or not self.Mixin.minLevel then
		return
	end

	if level >= self.Mixin.minLevel then
		if self.Mixin.OnLoad then
			self.Mixin:OnLoad()
		end
		C_Hook:Unregister(self, "PLAYER_LEVEL_UP")
	end
end

function EventHandler:PLAYER_ENTERING_WORLD()
	if self.Mixin and self.Mixin.OnLoad then
		if self.Mixin.minLevel and C_Player:GetLevel() >= self.Mixin.minLevel then
			self.Mixin:OnLoad()
		else
			C_Hook:Register(self, "PLAYER_LEVEL_UP")
		end
	end
	
	C_Hook:Unregister(self, "PLAYER_ENTERING_WORLD")
end

C_Hook:Register(EventHandler, "UNIT_AURA, PLAYER_TARGET_CHANGED, PLAYER_ENTERING_WORLD, CHARACTER_ADVANCEMENT_PENDING_BUILD_UPDATED")
