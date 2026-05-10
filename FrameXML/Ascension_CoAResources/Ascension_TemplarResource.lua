if not IsCustomClass() then return end

local class = C_Player:GetClass()

if class ~= "MONK" then return end

local COMBO_AURAS = {
	804903, -- Holy Cleave
	804904, -- Righteous Lunge
	804922, -- Tyr's Hammer
	804924, -- Retribution
	805332, -- Sanctified Smash
}

local AURA_ORDER = {
	"TOPLEFT", "TOP", "TOPRIGHT"
}
local COMBO_CHAIN_AURA = 704576
local LOCAL_AURA_DURATION = 0

--
-- Controller
--
ClassMixinTemplar = {}

function ClassMixinTemplar:OnLoad()
	self:OnPlayerAura()
	MixinAndLoadScripts(CoASpellActivationOverlay, "CoASpellActivationOverlayMixinTemplar")

	CoASpellActivationOverlay.clockwiseLocations = {
	"TOPLEFT",
	"TOP",
	"TOPRIGHT",
}
end

function ClassMixinTemplar:OnPlayerAura()
	if not CoASpellActivationOverlay or not CoASpellActivationOverlay.listening then
		return
	end

	local _, _, _, _, _, _, durTime = AuraUtil.GetBuff("player", COMBO_CHAIN_AURA, true, AuraUtil.Predicate.MatchesSpellID)

	if not durTime then
		CoASpellActivationOverlay:HideAllOverlays()
		return
	end

	LOCAL_AURA_DURATION = durTime

	for _, spellID in pairs(COMBO_AURAS) do
		local stacks = select(4, AuraUtil.GetBuff("player", spellID, true, AuraUtil.Predicate.MatchesSpellID))
		
		if stacks and (stacks > 0) then
			local diff = stacks - CoASpellActivationOverlay:GetTotalShownLocations(spellID)

			if diff > 0 then
				for i = 1, diff do
					local location = CoASpellActivationOverlay:GetNextFreeClockwisePosition()

					if location then
						CoASpellActivationOverlay:SPELL_ACTIVATION_SHOW(spellID, location, 1, 255, 255, 255)
					end
				end
			end
		end
	end
end

--
-- CoASpellOverlayMixin overwrites
--
CoASpellOverlayMixinTemplar = {}

function CoASpellOverlayMixinTemplar:OnLoad()
	self.init = true

	self.Texture:ClearAllPoints()
	self.Texture:SetPoint("CENTER", 0, 0)
	self.Texture:SetSize(88, 88)

	self.Texture:Show()

	self:SetSize(128, 128)

	self.Texture.AlphaPulse = self.Texture:CreateAnimationGroup()

	self.Texture.AlphaPulse.AlphaDown = self.Texture.AlphaPulse:CreateAnimation("ALPHA")
	self.Texture.AlphaPulse.AlphaDown:SetChange(-1)
	self.Texture.AlphaPulse.AlphaDown:SetDuration(0.5)
	self.Texture.AlphaPulse.AlphaDown:SetSmoothing("IN")
	self.Texture.AlphaPulse.AlphaDown:SetOrder(1)

	self.Texture.AlphaPulse.AlphaUp = self.Texture.AlphaPulse:CreateAnimation("ALPHA")
	self.Texture.AlphaPulse.AlphaUp:SetChange(1)
	self.Texture.AlphaPulse.AlphaUp:SetDuration(0.5)
	self.Texture.AlphaPulse.AlphaUp:SetSmoothing("OUT")
	self.Texture.AlphaPulse.AlphaUp:SetOrder(2)
	self.Texture.AlphaPulse:SetLooping("REPEAT")
end

function CoASpellOverlayMixinTemplar:OnUpdate(elapsed)
	local diff = LOCAL_AURA_DURATION - GetTime()

	if diff <= 5 then
		self.Texture.AlphaPulse:Play()
	elseif self.Texture.AlphaPulse:IsPlaying() then
		self.Texture.AlphaPulse:Stop()
	end
end

function CoASpellOverlayMixinTemplar:FrameFadeOut(duration)
	self.Texture.AlphaPulse:Stop()
	CoASpellOverlayMixin.FrameFadeOut(self, duration)
end

--
-- CoASpellActivationOverlay overwrites
--
CoASpellActivationOverlayMixinTemplar = {}

-- overwrites GetOverlay
function CoASpellActivationOverlayMixinTemplar:GetOverlay(spellID, position)
	local overlay = CoASpellActivationOverlayMixin.GetOverlay(self, spellID, position)

	if overlay and not overlay.init then
		MixinAndLoadScripts(overlay, CoASpellOverlayMixinTemplar)
	end

	return overlay
end

-- overwrites ShowOverlay
function CoASpellActivationOverlayMixinTemplar:ShowOverlay(spellID, position, scale, r, g, b, vFlip, hFlip)
	local overlay = self:GetOverlay(spellID, position)
	
	overlay:ClearAllPoints()
	
	if position == "CENTER" then
		overlay:SetPoint("CENTER", self, "CENTER", 0, 0)
	elseif position == "LEFT" then
		overlay:SetPoint("RIGHT", self, "LEFT", 0, 0)
	elseif position == "RIGHT" then
		overlay:SetPoint("LEFT", self, "RIGHT", 0, 0)
	elseif position == "TOP" then
		overlay:SetPoint("BOTTOM", self, "TOP")
	elseif position == "BOTTOM" then
		overlay:SetPoint("TOP", self, "BOTTOM")
	elseif position == "TOPRIGHT" then
		overlay:SetPoint("BOTTOMLEFT", self, "TOPRIGHT", -64, -32)
	elseif position == "TOPLEFT" then
		overlay:SetPoint("BOTTOMRIGHT", self, "TOPLEFT", 64, -32)
	elseif position == "BOTTOMRIGHT" then
		overlay:SetPoint("TOPLEFT", self, "BOTTOMRIGHT", 0, 0)
	elseif position == "BOTTOMLEFT" then
		overlay:SetPoint("TOPRIGHT", self, "BOTTOMLEFT", 0, 0)
	else
		return
	end
	
	PlaySound(SOUNDKIT.UI_PETBATTLE_CAMERAROTATE)

	local _, _, icon = GetSpellInfo(spellID)

	if icon then
		overlay.Texture:SetTexture(icon)
	end

	overlay:FrameFadeIn(0.1)
	overlay.Pulse:Play()
end