if not IsCustomClass() then return end

local class = C_Player:GetClass()

if class ~= "TINKER" then return end

local SegmentTemplates = {
	segments = {
		[8] = "TinkerAmmoSegmentFillYellow",
		[6] = "TinkerAmmoSegmentFillRed",
		[4] = "TinkerAmmoSegmentFillBlue",
	},

	ThreeSliceBGNormal = {Left = "TinkerAmmoBGLeft", Middle = "TinkerAmmoBGMiddle", Right = "TinkerAmmoBGRight"},
	ThreeSliceBGScrap = {Left = "TinkerScrapBGLeft", Middle = "TinkerScrapBGMiddle", Right = "TinkerScrapBGRight"},
}

local AMMO_SPELL_ID = 500238
local SCRAP_CA_ENTRY_ID = 31199
local SCRAP_SPELL_ID = 801816

--
-- Controller
--
ClassMixinTinker = {}

function ClassMixinTinker:OnLoad()
	CoAResourceSegmentBar.ResourceBar = CoAResourceBar

	MixinAndLoad(CoAResourceSegmentBar, CoAResourceSegmentBarMixinTinker)
	MixinAndLoadScripts(CoAResourceBar, CoAResourceBarMixinTinker)

	CoAResourceSegmentBar:ShowTemplate("TinkerAmmo", 0, 8, AMMO_SPELL_ID)

	CoAResourceBar:SetParent(CoAResourceSegmentBar)
	CoAResourceBar:ClearAndSetPoint("TOPLEFT", CoAResourceSegmentBar, "BOTTOMLEFT", 46.5, 1)

	CoAResourceBar:SetScript("OnDragStart", function()
		CoAResourceSegmentBar:StartMoving()
	end)

	CoAResourceBar:SetScript("OnDragStop", function()
		CoAResourceSegmentBar:StopMovingOrSizing()
	end)

	CoAResourceBar:SetFrameLevel(CoAResourceSegmentBar:GetFrameLevel()-1)

	CoAResourceBar:SetSpellID(SCRAP_SPELL_ID)

	self:OnPlayerAura()
end

function ClassMixinTinker:OnPlayerAura()
	if C_CharacterAdvancement.IsKnownID(SCRAP_CA_ENTRY_ID) then
		if not CoAResourceBar:IsVisible() then
			CoAResourceBar:ShowTemplate(nil, 0, 100)
		end

		local scrapStacks = select(4, AuraUtil.GetBuff("player", SCRAP_SPELL_ID, true, AuraUtil.Predicate.MatchesSpellID))

		CoAResourceBar:SetValue(scrapStacks or 0)
		CoAResourceSegmentBar:SetUsingScrap(true)
	else
		CoAResourceSegmentBar:SetUsingScrap(false)
		CoAResourceBar:Hide()
	end

	local ammoStacks = select(4, AuraUtil.GetBuff("player", AMMO_SPELL_ID, true, AuraUtil.Predicate.MatchesSpellID))
	CoAResourceSegmentBar:SetValue(ammoStacks or 0)

	if C_Player:HasAura(801647) then
		CoAResourceSegmentBar:SetMaxValue(4)
	elseif C_Player:HasAura(801651) then
		CoAResourceSegmentBar:SetMaxValue(6)
	else
		CoAResourceSegmentBar:SetMaxValue(8)
	end

	CoAResourceBar:SetWidth(CoAResourceSegmentBar:GetWidth()-95.25)
end

--
-- The gun
--
CoAResourceSegmentBarMixinTinker = {}

function CoAResourceSegmentBarMixinTinker:SetLocked(locked)
	CoAResourceMixin.SetLocked(self, locked)
	self.ResourceBar:SetLocked(locked)
end

function CoAResourceSegmentBarMixinTinker:OnLoad()
	self:SetShowText(C_CVar.GetBool(self.ResourceBar.cvarShowText))
	self:Layout()
end

function CoAResourceSegmentBarMixinTinker:SetShowText(show)
	self.AlwaysShowText = show
	CoAResourceBarMixin.SetShowText(self.ResourceBar, show)
end

function CoAResourceSegmentBarMixinTinker:SetUsingScrap(value)
	self.usingScrap = value
end

function CoAResourceSegmentBarMixinTinker:IsUsingScrap(value)
	return self.usingScrap
end

function CoAResourceSegmentBarMixinTinker:Update()
	CoAResourceSegmentBarMixin.Update(self)

	local elementSize = self.template.ElementSize

	local fill = SegmentTemplates.segments[self.maxValue] or SegmentTemplates.segments[8]

	for i = 1, self.maxValue do
		local segment

		if self.segments[i] then
			segment = self.segments[i]

			segment.Fill:SetAtlas(fill, Const.TextureKit.UseAtlasSize)

			if i == 1 then
				segment:ClearAndSetPoint("LEFT", 48.0, 0)
			elseif (i-1) == (self.maxValue/2) then
				segment:ClearAndSetPoint("LEFT", self.segments[i-1], "RIGHT", 8, 0)
			else
				segment:ClearAndSetPoint("LEFT", self.segments[i-1], "RIGHT", 1, 0)
			end
		end
	end

	self.ActiveGlowBackAdd:Hide()
	self.ActiveGlowBack:Hide()
	self.ActiveGlowOverlay:Hide()

	if self:IsUsingScrap() then
		self.BgLeft:ClearAndSetPoint("LEFT", 0, -10)
		self.BgRight:ClearAndSetPoint("RIGHT", 0, -10)
		self:SetWidth(((self.maxValue*elementSize)+113.25))
		self.BgLeft:SetAtlas(SegmentTemplates.ThreeSliceBGScrap.Left, Const.TextureKit.UseAtlasSize)
		self.BgRight:SetAtlas(SegmentTemplates.ThreeSliceBGScrap.Right, Const.TextureKit.UseAtlasSize)
		self.BgMiddle:SetAtlas(SegmentTemplates.ThreeSliceBGScrap.Middle, Const.TextureKit.UseAtlasSize)

		if self.ResourceBar:GetValue() == 100 then
			self.ActiveGlowBackAdd:Show()
			self.ActiveGlowBack:Show()
			self.ActiveGlowOverlay:Show()
		end
 	else
		self.BgLeft:ClearAndSetPoint("LEFT", 0, -8)
		self.BgRight:ClearAndSetPoint("RIGHT", 0, -8)
		self:SetWidth((self.maxValue*elementSize)+93.0)
		self.BgLeft:SetAtlas(SegmentTemplates.ThreeSliceBGNormal.Left, Const.TextureKit.UseAtlasSize)
		self.BgRight:SetAtlas(SegmentTemplates.ThreeSliceBGNormal.Right, Const.TextureKit.UseAtlasSize)
		self.BgMiddle:SetAtlas(SegmentTemplates.ThreeSliceBGNormal.Middle, Const.TextureKit.UseAtlasSize)
	end
end

function CoAResourceSegmentBarMixinTinker:Layout()
	self.BgLeft:SetDrawLayer("BORDER")
	self.BgMiddle:SetDrawLayer("BORDER")
	self.BgRight:SetDrawLayer("BORDER")

	self.ActiveGlowBack = self:CreateTexture(nil, "BACKGROUND")
	self.ActiveGlowBack:SetAtlas("TinkerScrapGlowBack", Const.TextureKit.UseAtlasSize)
	self.ActiveGlowBack:SetPoint("RIGHT", 16, 0)

	self.ActiveGlowBackAdd = self:CreateTexture(nil, "ARTWORK")
	self.ActiveGlowBackAdd:SetAtlas("TinkerScrapGlowBack", Const.TextureKit.UseAtlasSize)
	self.ActiveGlowBackAdd:SetPoint("RIGHT", 16, 0)
	self.ActiveGlowBackAdd:SetBlendMode("ADD")
	self.ActiveGlowBackAdd:SetAlpha(0)

	self.ActiveGlowBackAdd.AG = self.ActiveGlowBackAdd:CreateAnimationGroup()
	self.ActiveGlowBackAdd.AG:SetLooping("REPEAT")

	self.ActiveGlowBackAdd.AG.Breath = self.ActiveGlowBackAdd.AG:CreateAnimation("ALPHA")
	self.ActiveGlowBackAdd.AG.Breath:SetOrder(1)
	self.ActiveGlowBackAdd.AG.Breath:SetChange(0.5)
	self.ActiveGlowBackAdd.AG.Breath:SetDuration(0.5)

	self.ActiveGlowBackAdd.AG.Breath2 = self.ActiveGlowBackAdd.AG:CreateAnimation("ALPHA")
	self.ActiveGlowBackAdd.AG.Breath2:SetOrder(2)
	self.ActiveGlowBackAdd.AG.Breath2:SetChange(-0.5)
	self.ActiveGlowBackAdd.AG.Breath2:SetDuration(0.5)

	self.ActiveGlowBackAdd.AG:Play()

	self.ActiveGlowOverlay = self:CreateTexture(nil, "OVERLAY")
	self.ActiveGlowOverlay:SetAtlas("TinkerScrapGlowOverlay", Const.TextureKit.UseAtlasSize)
	self.ActiveGlowOverlay:SetPoint("RIGHT", 4, -7)
end
--
-- Scrap resource bar
--
CoAResourceBarMixinTinker = {}

function CoAResourceBarMixinTinker:OnLoad()
	self:SetHeight(13)
	self:SetMinMaxValues(0, 100)
	self:Layout()
end

-- both share same drop down
function CoAResourceBarMixinTinker:OnClick(button)
	self:GetParent().OnClick(self:GetParent(), button)
end

function CoAResourceBarMixinTinker:OnEnter()
	GameTooltip_SetDefaultAnchor(GameTooltip, self)
	GameTooltip:SetHyperlink("|Hspell:"..(self:GetSpellID() or 0))
	GameTooltip:AddLine(COA_RESOURCE_CUSTOMIZE_HELPER, 0, 0.8, 1, true)
	GameTooltip:Show()
end

function CoAResourceBarMixinTinker:SetSpellID(value)
	self.spellID = value
end

function CoAResourceBarMixinTinker:GetSpellID()
	return self.spellID
end

function CoAResourceBarMixinTinker:OnLeave()
	GameTooltip:Hide()
end

function CoAResourceBarMixinTinker:Update()
	local pct = self:GetValue() / select(2, self:GetMinMaxValues())
	pct = math.clamp(pct, 0, 1) * 100

	self.Border:SetTexture()
	self:SetStatusBarColor(1, 1, 1)
	self.Text:SetText(format(self.defaultFormat, pct))
	self.Background:SetTexture(0, 0, 0, 0.5)
end 

function CoAResourceBarMixinTinker:Layout()
	self.StatusBarTex = self:CreateTexture(nil, "ARTWORK")
	self.StatusBarTex:SetAtlas("TinkerStatusBar", Const.TextureKit.UseAtlasSize)
	--self.StatusBarTex:SetPoint("LEFT")

	self:SetStatusBarTexture(self.StatusBarTex)

	self.Text:SetPoint("CENTER", 0, 1)
end