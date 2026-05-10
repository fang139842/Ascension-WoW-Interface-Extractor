CHARACTER_SELECT_ROTATION_START_X = nil;
CHARACTER_SELECT_INITIAL_FACING = nil;

CHARACTER_ROTATION_CONSTANT = 0.6;

MOVING_TEXT_OFFSET = 12;
DEFAULT_TEXT_OFFSET = 0;
AUTO_DRAG_TIME = 0.5;                -- in seconds

MAX_CHARACTERS_DISPLAYED = 10;
MAX_CHARACTERS_PER_REALM = 10;

GAME_MODE_DISABLE_FORMAT = {
	None             = "",
	Random           = ERR_GAME_MODE_UNAVAILABLE,
	Ironman          = ERR_GAME_MODE_UNAVAILABLE,
	Survivalist      = ERR_GAME_MODE_UNAVAILABLE,
	Draft            = ERR_GAME_MODE_DISABLED,
	Resolute         = ERR_GAME_MODE_UNAVAILABLE,
	WildCard         = ERR_GAME_MODE_DISABLED,
	Felforged        = ERR_GAME_MODE_UNAVAILABLE,
	Nightmare        = ERR_GAME_MODE_UNAVAILABLE,
	BuildDraft       = ERR_GAME_MODE_UNAVAILABLE,
	Crusader         = ERR_GAME_MODE_UNAVAILABLE,
	FreepickRarities = ERR_GAME_MODE_DISABLED,
}

local translationTable = {}

function CharacterSelect_OnLoad(self)
	self:SetSequence(0);
	self:SetCamera(0);

	self.createIndex = 0;
	self.selectedIndex = 0;
	self.selectedCharacterId = 0;
	self.selectLast = 0;
	self.currentModel = nil;
	self:RegisterEvent("ADDON_LIST_UPDATE");
	self:RegisterEvent("CHARACTER_LIST_UPDATE");
	self:RegisterEvent("UPDATE_SELECTED_CHARACTER");
	self:RegisterEvent("SELECT_LAST_CHARACTER");
	self:RegisterEvent("SELECT_FIRST_CHARACTER");
	self:RegisterEvent("SUGGEST_REALM");
	self:RegisterEvent("FORCE_RENAME_CHARACTER");

	-- CharacterSelect:SetModel("Interface\\Glues\\Models\\UI_Orc\\UI_Orc.m2");

	-- local fogInfo = CharModelFogInfo["ORC"];
	-- CharacterSelect:SetFogColor(fogInfo.r, fogInfo.g, fogInfo.b);
	-- CharacterSelect:SetFogNear(0);
	-- CharacterSelect:SetFogFar(fogInfo.far);

	SetCharSelectModelFrame("CharacterSelect");

	-- Color edit box backdrops
	local backdropColor = DEFAULT_TOOLTIP_COLOR;
	CharacterSelectCharacterFrame:SetBackdropBorderColor(backdropColor[1], backdropColor[2], backdropColor[3]);
	CharacterSelectCharacterFrame:SetBackdropColor(backdropColor[4], backdropColor[5], backdropColor[6], 0.85);

end

function CharacterSelect_OnShow()
	-- Modified GlueXML.toc files won't load this function properly. It's rare but it locks people out of char select entirely if it happens.
	if LoadAscensionAddOns then
		LoadAscensionAddOns()
	end
	
	HelpTip:Show("GET_ADDONS_ON_LAUNCHER")
	-- request account data times from the server (so we know if we should refresh keybindings, etc...)
	ReadyForAccountDataTimes()

	CharacterSelectAddonsButton:SetShown(C_AddonPanel:HasConfigurableAddons())

	local CurrentModel = CharacterSelect.currentModel;

	if (CurrentModel) then
		PlayGlueAmbience(GlueAmbienceTracks[strupper(CurrentModel)], 4.0);
	end

	local serverName, isPVP, isRP = GetServerName();
	local connected = IsConnectedToServer();
	local serverType = "";
	if (serverName) then
		if (not connected) then
			serverName = serverName .. "\n(" .. SERVER_DOWN .. ")";
		end
		if (isPVP) then
			if (isRP) then
				serverType = RPPVP_PARENTHESES;
			else
				serverType = PVP_PARENTHESES;
			end
		elseif (isRP) then
			serverType = RP_PARENTHESES;
		end
		CharSelectRealmName:SetText(serverName .. " " .. serverType);
		CharSelectRealmName:Show();
	else
		CharSelectRealmName:Hide();
	end

	if (connected) then
		GetCharacterListUpdate();
	else
		UpdateCharacterList();
	end

	-- Gameroom billing stuff (For Korea and China only)
	if (SHOW_GAMEROOM_BILLING_FRAME) then
		local paymentPlan, hasFallBackBillingMethod, isGameRoom = GetBillingPlan();
		if (paymentPlan == 0) then
			-- No payment plan
			GameRoomBillingFrame:Hide();
			CharacterSelectRealmSplitButton:ClearAllPoints();
			CharacterSelectRealmSplitButton:SetPoint("TOP", CharacterSelectLogo, "BOTTOM", 0, -5);
		else
			local billingTimeLeft = GetBillingTimeRemaining();
			-- Set default text for the payment plan
			local billingText = _G["BILLING_TEXT" .. paymentPlan];
			if (paymentPlan == 1) then
				-- Recurring account
				billingTimeLeft = ceil(billingTimeLeft / (60 * 24));
				if (billingTimeLeft == 1) then
					billingText = BILLING_TIME_LEFT_LAST_DAY;
				end
			elseif (paymentPlan == 2) then
				-- Free account
				if (billingTimeLeft < (24 * 60)) then
					billingText = format(BILLING_FREE_TIME_EXPIRE, billingTimeLeft .. " " .. MINUTES_ABBR);
				end
			elseif (paymentPlan == 3) then
				-- Fixed but not recurring
				if (isGameRoom == 1) then
					if (billingTimeLeft <= 30) then
						billingText = BILLING_GAMEROOM_EXPIRE;
					else
						billingText = format(BILLING_FIXED_IGR, MinutesToTime(billingTimeLeft, 1));
					end
				else
					-- personal fixed plan
					if (billingTimeLeft < (24 * 60)) then
						billingText = BILLING_FIXED_LASTDAY;
					else
						billingText = format(billingText, MinutesToTime(billingTimeLeft));
					end
				end
			elseif (paymentPlan == 4) then
				-- Usage plan
				if (isGameRoom == 1) then
					-- game room usage plan
					if (billingTimeLeft <= 600) then
						billingText = BILLING_GAMEROOM_EXPIRE;
					else
						billingText = BILLING_IGR_USAGE;
					end
				else
					-- personal usage plan
					if (billingTimeLeft <= 30) then
						billingText = BILLING_TIME_LEFT_30_MINS;
					else
						billingText = format(billingText, billingTimeLeft);
					end
				end
			end
			-- If fallback payment method add a note that says so
			if (hasFallBackBillingMethod == 1) then
				billingText = billingText .. "\n\n" .. BILLING_HAS_FALLBACK_PAYMENT;
			end
			GameRoomBillingFrameText:SetText(billingText);
			GameRoomBillingFrame:SetHeight(GameRoomBillingFrameText:GetHeight() + 26);
			GameRoomBillingFrame:Show();
			CharacterSelectRealmSplitButton:ClearAllPoints();
			CharacterSelectRealmSplitButton:SetPoint("TOP", GameRoomBillingFrame, "BOTTOM", 0, -10);
		end
	end

	if (IsTrialAccount()) then
		CharacterSelectUpgradeAccountButton:Show();
	else
		CharacterSelectUpgradeAccountButton:Hide();
	end

	-- fadein the character select ui
	GlueFrameFadeIn(CharacterSelectUI, CHARACTER_SELECT_FADE_IN)

	RealmSplitCurrentChoice:Hide();
	RequestRealmSplitInfo();
	CharacterSelect_CheckMaintenance()
end

function CharacterSelect_CheckMaintenance()
	local inMaintenance = false --GetRealmMaintenance()

	CharSelectEnterWorldButton:SetEnabled(not inMaintenance)
end

function CharacterSelect_OnHide()
	if RealmMerge then
		RealmMerge.HideChoiceDialog()
		RealmMerge.HideChangeTarget()
	end
	CharacterDeleteDialog:Hide();
	CharacterRenameDialog:Hide();
	if (DeclensionFrame) then
		DeclensionFrame:Hide();
	end
	SERVER_SPLIT_STATE_PENDING = -1;
end

function CharacterSelect_OnUpdate(elapsed)
	if (SERVER_SPLIT_STATE_PENDING > 0) then
		CharacterSelectRealmSplitButton:Show();

		if (SERVER_SPLIT_CLIENT_STATE > 0) then
			RealmSplit_SetChoiceText();
			RealmSplitPending:SetPoint("TOP", RealmSplitCurrentChoice, "BOTTOM", 0, -10);
		else
			RealmSplitPending:SetPoint("TOP", CharacterSelectRealmSplitButton, "BOTTOM", 0, 0);
			RealmSplitCurrentChoice:Hide();
		end

		if (SERVER_SPLIT_STATE_PENDING > 1) then
			CharacterSelectRealmSplitButton:Disable();
			CharacterSelectRealmSplitButtonGlow:Hide();
			RealmSplitPending:SetText(SERVER_SPLIT_PENDING);
		else
			CharacterSelectRealmSplitButton:Enable();
			CharacterSelectRealmSplitButtonGlow:Show();
			local datetext = SERVER_SPLIT_CHOOSE_BY .. "\n" .. SERVER_SPLIT_DATE;
			RealmSplitPending:SetText(datetext);
		end

		if (SERVER_SPLIT_SHOW_DIALOG and not GlueDialog:IsShown()) then
			SERVER_SPLIT_SHOW_DIALOG = false;
			local dialogString = format(SERVER_SPLIT, SERVER_SPLIT_DATE);
			if (SERVER_SPLIT_CLIENT_STATE > 0) then
				local serverChoice = RealmSplit_GetFormatedChoice(SERVER_SPLIT_REALM_CHOICE);
				local stringWithDate = format(SERVER_SPLIT, SERVER_SPLIT_DATE);
				dialogString = stringWithDate .. "\n\n" .. serverChoice;
				GlueDialog_Show("SERVER_SPLIT_WITH_CHOICE", dialogString);
			else
				GlueDialog_Show("SERVER_SPLIT", dialogString);
			end
		end
	else
		CharacterSelectRealmSplitButton:Hide();
	end

	-- Account Msg stuff
	if ((ACCOUNT_MSG_NUM_AVAILABLE > 0) and not GlueDialog:IsShown()) then
		if (ACCOUNT_MSG_HEADERS_LOADED) then
			if (ACCOUNT_MSG_BODY_LOADED) then
				local dialogString = AccountMsg_GetHeaderSubject(ACCOUNT_MSG_CURRENT_INDEX) .. "\n\n" .. AccountMsg_GetBody();
				GlueDialog_Show("ACCOUNT_MSG", dialogString);
			end
		end
	end

	if floor(CharacterSelectCharacterFrame.ScrollFrame:GetVerticalScrollRange()) == 0 then
		CharacterSelectCharacterFrame:SetWidth(270)
		CharacterSelectCharacterFrame.ScrollFrame:SetPoint("RIGHT", -10, 0)
		CharSelectResetOrderButton:SetWidth(265)
		CharacterSelectDeleteButton:SetWidth(155)
	else
		CharacterSelectCharacterFrame:SetWidth(290)
		CharSelectResetOrderButton:SetWidth(285)
		CharacterSelectDeleteButton:SetWidth(175)
		CharacterSelectCharacterFrame.ScrollFrame:SetPoint("RIGHT", -30, 0)
	end
end

function CharacterSelect_OnKeyDown(self, key)
	if TutorialExpereinceSelect and TutorialExpereinceSelect:IsVisible() then
		return
	end
	
	if (key == "ESCAPE") then
		ToggleEscapeMenu();
	elseif (key == "ENTER") then
		if (CharSelectEnterWorldButton:IsEnabled() and CharacterSelect_IsCorrectClient()) then
			CharacterSelect_EnterWorld();
		end
	elseif (key == "PRINTSCREEN") then
		Screenshot();
	elseif (key == "UP" or key == "LEFT") then
		local numChars = GetNumCharacters();
		if (numChars > 1) then
			if (self.selectedIndex > 1) then
				CharacterSelect_SelectCharacter(self.selectedIndex - 1);
			else
				CharacterSelect_SelectCharacter(numChars);
			end
		end
	elseif (arg1 == "DOWN" or arg1 == "RIGHT") then
		local numChars = GetNumCharacters();
		if (numChars > 1) then
			if (self.selectedIndex < GetNumCharacters()) then
				CharacterSelect_SelectCharacter(self.selectedIndex + 1);
			else
				CharacterSelect_SelectCharacter(1);
			end
		end
	end
end

function CharacterSelect_OnEvent(self, event, ...)
	if (event == "ADDON_LIST_UPDATE") then
		ClearJsonCache() -- clear entire json cache
		self.CheckedJson = false
		CharacterSelectAddonsButton:SetShown(C_AddonPanel:HasConfigurableAddons())
	elseif (event == "CHARACTER_LIST_UPDATE") then
		local json = GetJsonCacheData("CHARACTER_SELECTION_SORT_ORDER_PAYLOAD", 0)
		CharSelectResetOrderButton:Hide()

		-- Check if we have a sort order
		if json then
			local jsonObject = C_Serialize:FromJSON(json)

			if jsonObject then
				-- allow sorting characters
				CharacterSelect.canSort = true
				local order = string.SplitToTable(jsonObject.SortOrder, " ", tonumber)

				if CharacterSelect.justDeleted then
					CharacterSelect.justDeleted = false
					order = tcopy(translationTable)
				end

				-- clear current translationTable
				wipe(translationTable)

				-- create list of character ids available to display
				local availableCharacters = {}

				for i = 1, 10 do
					tinsert(availableCharacters, i)
				end

				local mustUpdate = false

				local numChars = GetNumCharacters()

				for i = 1, numChars do
					-- get character id from sort or i
					local characterId = order[i] or i

					-- character id is greater than our max characters. Reindex
					if characterId > numChars then
						mustUpdate = true
						characterId = characterId - 1
					end

					local found, index = tcontains(availableCharacters, characterId)
					if found then
						tremove(availableCharacters, index)
					else
						mustUpdate = true
						characterId = availableCharacters[1]
						tremove(availableCharacters, 1)
					end

					tinsert(translationTable, characterId)
				end

				if mustUpdate then
					SendTranslationTable()
				end
			end
		else
			-- we have no json data, disallow sorting
			CharacterSelect.canSort = false
			wipe(translationTable)
			for i = 1, 10 do
				tinsert(translationTable, i)
			end
			if not self.CheckedJson then
				self.CheckedJson = true
				Timer.NewTicker(0.2, function(ticker)
					if GetJsonCacheData("CHARACTER_SELECTION_SORT_ORDER_PAYLOAD", 0) then
						ticker:Cancel()
						CharacterSelect_OnEvent(self,
						                        event) -- refresh once just incase we failed to get json the first time.
					end
				end, 5) -- check 5 times every 0.2s (check over a period of 1 second)
			end
		end

		if not self.CheckedJson or self.selectedIndex == 0 then
			self.selectedIndex = GetIndexFromCharID(self.selectedCharacterId)
		end

		self.CheckedJson = true
		CharacterSelect_SelectCharacter(self.selectedIndex, 1)

		UpdateCharacterList();
		CharSelectCharacterName:SetText(GetCharacterInfo(self.selectedCharacterId));
	elseif (event == "UPDATE_SELECTED_CHARACTER") then
		local index = ...;
		if (index == 0) then
			CharSelectCharacterName:SetText("");
		else
			if self.CheckedJson then
				CharSelectCharacterName:SetText(GetCharacterInfo(index));
				self.selectedIndex = GetIndexFromCharID(index);
				self.selectedCharacterId = index
			else
				CharSelectCharacterName:SetText(GetCharacterInfo(index))
				self.selectedIndex = index
				self.selectedCharacterId = index
			end
		end
		UpdateCharacterSelection(self);
	elseif (event == "SELECT_LAST_CHARACTER") then
		self.selectLast = 1;
	elseif (event == "SELECT_FIRST_CHARACTER") then
		CharacterSelect_SelectCharacterID(1, 1);
	elseif (event == "SUGGEST_REALM") then
		if (RealmList:IsShown()) then
			RealmListUpdate();
		else
			RealmList:Show();
		end
	elseif (event == "FORCE_RENAME_CHARACTER") then
		local message = ...;
		CharacterRenameDialog:Show();
		CharacterRenameText1:SetText(_G[message]);
	end
end

function CharacterSelect_UpdateModel(self)
	UpdateSelectionCustomizationScene();
	self:AdvanceTime();
end

function UpdateCharacterSelection(self)
	for i = 1, MAX_CHARACTERS_DISPLAYED, 1 do
		_G["CharSelectCharacterButton" .. i].selected = false
		_G["CharSelectCharacterButton" .. i]:UnlockHighlight();
		_G["CharSelectCharacterButton" .. i].Overlay.FactionIcon:SetDesaturated(true)
		_G["CharSelectCharacterButton" .. i].Overlay.FactionIcon:SetVertexColor(1, 1, 1, 0.5)
	end

	local index = self.selectedIndex;
	if ((index > 0) and (index <= MAX_CHARACTERS_DISPLAYED)) then
		_G["CharSelectCharacterButton" .. index].selected = true
		_G["CharSelectCharacterButton" .. index]:LockHighlight();
		_G["CharSelectCharacterButton" .. index].Overlay.FactionIcon:SetDesaturated(false)
		_G["CharSelectCharacterButton" .. index].Overlay.FactionIcon:SetVertexColor(1, 1, 1, 0.8)
	end
end

function CharacterSelectButton_OnDragUpdate(self)
	-- shouldn't be doing this without an index...
	if (not CharacterSelect.draggedIndex) then
		CharacterSelectButton_OnDragStop(self);
		return ;
	end
	if (CharacterSelect.dragToIndex and CharacterSelect.dragToIndex ~= CharacterSelect.draggedIndex) then
		local button = _G["CharSelectCharacterButton" .. CharacterSelect.dragToIndex];
		if (button and button:IsShown()) then
			MoveCharacter(CharacterSelect.draggedIndex, CharacterSelect.dragToIndex, true);

			for index = 1, MAX_CHARACTERS_DISPLAYED do
				local button = _G["CharSelectCharacterButton" .. index];
				if (index ~= CharacterSelect.draggedIndex) then
					button:SetAlpha(0.6);
					if not button.selected then
						button:UnlockHighlight();
					end
					button.Content.Name:SetPoint("TOPLEFT", DEFAULT_TEXT_OFFSET, -5);
					button.upButton:Hide();
					button.downButton:Hide();
				else
					button:SetAlpha(1)
					button.Content.Name:SetPoint("TOPLEFT", MOVING_TEXT_OFFSET, -5);
					button:LockHighlight();
					if (button.selection:IsShown() and button:IsMouseOver()) then
						button.upButton:Show();
						button.downButton:Show();
					end
				end
			end
		end
	end
end

function CharacterSelectButton_OnDragStart(self)
	if (GetNumCharacters() > 1) then
		CharacterSelect.pressDownButton = nil;
		CharacterSelect.draggedIndex = self:GetID();
		self:SetScript("OnUpdate", CharacterSelectButton_OnDragUpdate);
		for index = 1, MAX_CHARACTERS_DISPLAYED do
			local button = _G["CharSelectCharacterButton" .. index];
			if (button ~= self) then
				button:SetAlpha(0.6);
			end
		end
		self.Content.Name:SetPoint("TOPLEFT", MOVING_TEXT_OFFSET, -5);
		self:LockHighlight();
		self.upButton:Hide();
		self.downButton:Hide();
	end
end

function CharacterSelectButton_OnDragStop(self)
	if not CharacterSelect.draggedIndex then
		return
	end
	CharacterSelect.pressDownButton = nil;
	CharacterSelect.draggedIndex = nil;
	self:SetScript("OnUpdate", nil);
	for index = 1, MAX_CHARACTERS_DISPLAYED do
		local button = _G["CharSelectCharacterButton" .. index];
		button:SetAlpha(1);
		if not button.selected then
			button:UnlockHighlight();
		end
		button.Content.Name:SetPoint("TOPLEFT", DEFAULT_TEXT_OFFSET, -5);
		if (button.selection:IsShown() and button:IsMouseOver()) then
			button.upButton:Show();
			button.downButton:Show();
		end
	end

	SendTranslationTable()
end

function SendTranslationTable()
	local sendTable = tcopy(translationTable)
	for i = 1, 10 do
		sendTable[i] = sendTable[i] or i
	end

	local jsonObject = {
		SortOrder = makeprintable(unpack(sendTable))
	}

	local json = C_Serialize:ToJSON(jsonObject)
	--print("SendJson:", json)
	if json then
		SendJsonMessage("CHARACTER_SELECTION_SET_SORT_ORDER_REQUEST", json)
	end
end

function MoveCharacter(originIndex, targetIndex, fromDrag)
	if (not targetIndex or targetIndex < 1) then
		targetIndex = #translationTable;
	elseif (targetIndex > #translationTable) then
		targetIndex = 1;
	end
	if (originIndex == CharacterSelect.selectedIndex) then
		CharacterSelect.selectedIndex = targetIndex;
		CharacterSelect.selectedCharacterId = translationTable[targetIndex];
	elseif (targetIndex == CharacterSelect.selectedIndex) then
		CharacterSelect.selectedIndex = originIndex;
		CharacterSelect.selectedCharacterId = translationTable[originIndex];
	end
	translationTable[originIndex], translationTable[targetIndex] = translationTable[targetIndex], translationTable[originIndex];
	-- update character list
	if (fromDrag) then
		_G["CharSelectCharacterButton" .. originIndex].selected = false
		_G["CharSelectCharacterButton" .. targetIndex].selected = true
		CharacterSelect.draggedIndex = targetIndex;
	else
		SendTranslationTable()
	end
	UpdateCharacterSelection(CharacterSelect);
	UpdateCharacterList();
end

function GetCharIDFromIndex(index)
	return translationTable[index] or 0;
end

function GetIndexFromCharID(charID)
	-- no need for lookup if the order hasn't changed
	for index = 1, #translationTable do
		if (translationTable[index] == charID) then
			return index;
		end
	end
	return 0;
end

function UpdateCharacterList()
	local numChars = GetNumCharacters();
	CharSelectResetOrderButton:Hide()

	local index = 1;
	local height = 0
	local coords;

	for i = 1, numChars, 1 do
		local charId = GetCharIDFromIndex(i)
		if charId ~= i then
			CharSelectResetOrderButton:Show()
		end
		local name, race, class, level, zone, sex, ghost, PCC, PRC, PFC = GetCharacterInfo(charId);
		local button = _G["CharSelectCharacterButton" .. index];
		button.tooltip = nil
		if (not name) then
			GlueDialog_Show("MUST_RESET_CHARACTER_ORDER")
		else
			button:SetText("")
			button.index = i
			button.upButton:SetEnabled(button.index ~= 1)
			button.downButton:SetEnabled(button.index ~= #translationTable)
			button.Overlay.FactionIcon:Hide()
			local content = button.Content
			if (not zone) then
				zone = "";
			end
			content.Name:SetText(name);
			if class then
				local _, classFile = GetClassInfoByName(class)
				if classFile then
					class = RAID_CLASS_COLORS[classFile]:WrapText(class)
				end
			end
			if (ghost) then
				content.Info:SetFormattedText(CHARACTER_SELECT_INFO_GHOST, level, class);
			else
				content.Info:SetFormattedText(CHARACTER_SELECT_INFO, level, class or "nil");
			end
			content.Location:SetText(zone);

			local gameModeStr = ""
			local json = GetJsonCacheData("CHARACTER_SELECTION_GAME_MODE_PAYLOAD", GetCharIDFromIndex(i))
			if json then
				local jsonObject = C_Serialize:FromJSON(json)
				if jsonObject then
					-- Do Game Modes
					if jsonObject.ActiveGameModes and jsonObject.EnabledGameModes then
						for mode, flag in pairs(Enum.GameMode) do
							if flag ~= Enum.GameMode.None and flag ~= Enum.GameMode.Random and flag ~= Enum.GameMode.FreepickRarities then
								if bit.contains(jsonObject.ActiveGameModes, flag) then
									local modeName = _G[mode:upper() .. "_MODE"] or mode
									--print("HasFlag", "jsonObject.EnabledGameModes =", jsonObject.EnabledGameModes, "Flag =", flag, "Mode =", mode)
									if bit.contains(jsonObject.EnabledGameModes, flag) then
										gameModeStr = gameModeStr .. GAME_MODE_COLOR[mode]:WrapText(modeName) .. " "
									else
										if button.tooltip then
											button.tooltip = button.tooltip .. "\n" .. format(GAME_MODE_DISABLE_FORMAT[mode],
											                                                  GAME_MODE_COLOR[mode]:WrapText(modeName))
										else
											button.tooltip = format(GAME_MODE_DISABLE_FORMAT[mode],
											                        GAME_MODE_COLOR[mode]:WrapText(modeName))
										end
										gameModeStr = gameModeStr .. RED_FONT_COLOR:WrapText(modeName) .. " "
									end
								end
							end
						end
					end

					-- Do Faction Icon
					local icon = button.Overlay.FactionIcon

					local isOutlaw = jsonObject.IsOutlaw
					if isOutlaw then
						icon:SetAtlas("tormentors-event", Const.TextureKit.IgnoreAtlasSize)
						icon:Show()
					else
						local ruleset = jsonObject.RulesetId
						local faction = jsonObject.TeamId

						if faction and faction ~= Enum.CharacterSelect.Faction.Other then
							icon:Show()
							local highRisk = ruleset == Enum.CharacterSelect.Ruleset.HighRisk

							if highRisk then
								if faction == Enum.CharacterSelect.Faction.Alliance then
									icon:SetAtlas("allianceassaultsmapbanner", Const.TextureKit.IgnoreAtlasSize)
								else
									icon:SetAtlas("hordeassaultsmapbanner", Const.TextureKit.IgnoreAtlasSize)
								end
							else
								if faction == Enum.CharacterSelect.Faction.Alliance then
									icon:SetAtlas("alliancewarfrontmapbanner", Const.TextureKit.IgnoreAtlasSize)
								else
									icon:SetAtlas("hordewarfrontmapbanner", Const.TextureKit.IgnoreAtlasSize)
								end
							end
						else
							icon:Hide()
						end
					end
				end
			end

			local hasMail, hasStoreMail
			json = GetJsonCacheData("CHARACTER_SELECTION_MAIL_PAYLOAD", GetCharIDFromIndex(i))
			if json then
				local jsonObject = C_Serialize:FromJSON(json)
				if jsonObject then
					if jsonObject.HasStoreMail then
						hasStoreMail = true
						-- Put store mail icon right of name
						button.StoreMailIndicationButton:ClearAndSetPoint("LEFT", button.Content.Name, "RIGHT", 0, -4)
					end

					if jsonObject.HasMail then
						hasMail = true
						-- Move Store Mail icon right of normal mail icon
						button.StoreMailIndicationButton:ClearAndSetPoint("LEFT", button.Content.Name, "RIGHT", 16, -4)
					end
				end
			end

			button.StoreMailIndicationButton:SetShown(hasStoreMail)
			button.MailIndicationButton:SetShown(hasMail)

			if gameModeStr and gameModeStr ~= "" then
				button:SetHeight(86)
				height = height + 43
				content.GameMode:SetText(gameModeStr)
			else
				button:SetHeight(70)
				height = height + 35
				content.GameMode:SetText("")
			end
		end
		button:Show();

		-- setup paid service buttons
		_G["CharSelectCharacterCustomize" .. index]:Hide();
		_G["CharSelectRaceChange" .. index]:Hide();
		_G["CharSelectFactionChange" .. index]:Hide();
		if (PFC) then
			_G["CharSelectFactionChange" .. index]:Show();
		elseif (PRC) then
			_G["CharSelectRaceChange" .. index]:Show();
		elseif (PCC) then
			_G["CharSelectCharacterCustomize" .. index]:Show();
		end

		index = index + 1;
		if (index > MAX_CHARACTERS_DISPLAYED) then
			break ;
		end
	end

	CharacterSelectCharacterFrame.ScrollFrame.Child:SetHeight(height)
	CharacterSelectCharacterFrame.ScrollFrame.scrollBarHideable = true

	if (numChars == 0) then
		CharacterSelectDeleteButton:Disable();
		CharSelectEnterWorldButton:Disable();
		ScrollFrame_OnScrollRangeChanged(CharacterSelectCharacterFrame.ScrollFrame, 0)
	else
		CharacterSelectDeleteButton:Enable();
		CharSelectEnterWorldButton:Enable();
	end

	CharacterSelect_CheckMaintenance()

	CharacterSelect.createIndex = 0;
	CharacterSelectCharacterFrame.ScrollFrame:SetPoint("BOTTOM", 0, 15)
	CharSelectCreateCharacterButton:Hide();

	local connected = IsConnectedToServer();
	for i = index, MAX_CHARACTERS_DISPLAYED, 1 do
		local button = _G["CharSelectCharacterButton" .. index];
		if ((CharacterSelect.createIndex == 0) and (numChars < MAX_CHARACTERS_PER_REALM)) then
			CharacterSelect.createIndex = index;
			if (connected) then
				--If can create characters position and show the create button
				CharSelectCreateCharacterButton:SetID(index);
				--CharSelectCreateCharacterButton:SetPoint("TOP", button, "TOP", 0, -5);
				CharSelectCreateCharacterButton:Show();
				CharacterSelectCharacterFrame.ScrollFrame:SetPoint("BOTTOM", 0, 60)
			end
		end
		_G["CharSelectCharacterCustomize" .. index]:Hide();
		_G["CharSelectFactionChange" .. index]:Hide();
		_G["CharSelectRaceChange" .. index]:Hide();
		button:Hide();
		index = index + 1;
	end

	if (numChars == 0) and connected then
		CharacterSelect.selectedIndex = 0;
		CharacterSelect.selectedCharacterId = 0;
		CharacterSelect_SelectCharacter(CharacterSelect.selectedIndex, 1);

		local numChars = GetNumCharacters()

		if CharacterSelect_IsCorrectClient() and not RealmMerge.CheckForRealmMerge() then
			if not CHARACTER_SELECT_BACK_FROM_CREATE and CONNECTED_SAFE_CHECK then
				CharSelectCreateCharacterButton:GetScript("OnClick")(CharSelectCreateCharacterButton)
			end

			CHARACTER_SELECT_BACK_FROM_CREATE = false
		end

		return ;
	end

	if (CharacterSelect.selectLast == 1) then
		CharacterSelect.selectLast = 0;
		CharacterSelect_SelectCharacter(numChars, 1);
		return ;
	end

	if ((CharacterSelect.selectedIndex == 0) or (CharacterSelect.selectedIndex > numChars)) then
		CharacterSelect.selectedIndex = 1;
		CharacterSelect.selectedCharacterId = GetCharIDFromIndex(1);
	end
	CharacterSelect_SelectCharacter(CharacterSelect.selectedIndex, 1);
end

function CharacterSelectButton_OnClick(self)
	local id = self:GetID();
	if (id ~= CharacterSelect.selectedIndex) then
		CharacterSelect_SelectCharacter(id);
	end
end

function CharacterSelectButton_OnDoubleClick(self)
	local id = self:GetID();
	if (id ~= CharacterSelect.selectedIndex) then
		CharacterSelect_SelectCharacter(id);
	end
	CharacterSelect_EnterWorld();
end

function CharacterSelect_TabResize(self)
	local buttonMiddle = _G[self:GetName() .. "Middle"];
	local buttonMiddleDisabled = _G[self:GetName() .. "MiddleDisabled"];
	local width = self:GetTextWidth() - 8;
	local leftWidth = _G[self:GetName() .. "Left"]:GetWidth();
	buttonMiddle:SetWidth(width);
	buttonMiddleDisabled:SetWidth(width);
	self:SetWidth(width + (2 * leftWidth));
end

function CharacterSelect_SelectCharacter(id, noCreate)
	if (id == CharacterSelect.createIndex) then
		if (not noCreate) then
			PlaySound("gsCharacterSelectionCreateNew");
			SetGlueScreen("charcreate");
		end
	else
		CharacterSelect.currentModel = GetSelectBackgroundModel(GetCharIDFromIndex(id));
		SetBackgroundModel(CharacterSelect, CharacterSelect.currentModel);

		SelectCharacter(GetCharIDFromIndex(id));

		local scrollHeight = CharacterSelectCharacterFrameScrollFrame:GetHeight()
		local top = CharacterSelectCharacterFrameScrollFrame:GetVerticalScroll()
		local bottom = scrollHeight + top
		local buttonTop = (id - 1) * 57
		local buttonBottom = id * 57
		if top <= buttonTop and bottom >= buttonBottom then
			return
		else
			local maxValue = CharacterSelectCharacterFrameScrollFrame:GetVerticalScrollRange()
			local offset
			if buttonBottom > bottom then
				offset = buttonBottom - scrollHeight
			elseif buttonTop < top then
				offset = max(0, buttonTop)
			end
			CharacterSelectCharacterFrameScrollFrame:SetVerticalScroll(min(offset, maxValue))
		end
	end
end

function CharacterSelect_SelectCharacterID(id, noCreate)
	if (id == CharacterSelect.createIndex) then
		if (not noCreate) then
			PlaySound("gsCharacterSelectionCreateNew");
			SetGlueScreen("charcreate");
		end
	else
		CharacterSelect.currentModel = GetSelectBackgroundModel(id);
		SetBackgroundModel(CharacterSelect, CharacterSelect.currentModel);

		SelectCharacter(id);
	end
end

function CharacterDeleteDialog_OnShow()
	local name, race, class, level = GetCharacterInfo(GetCharIDFromIndex(CharacterSelect.selectedIndex));
	CharacterDeleteText1:SetFormattedText(CONFIRM_CHAR_DELETE, name, level, class);
	CharacterDeleteBackground:SetHeight(16 + CharacterDeleteText1:GetHeight() + CharacterDeleteText2:GetHeight() + 23 + CharacterDeleteEditBox:GetHeight() + 8 + CharacterDeleteButton1:GetHeight() + 16);
	CharacterDeleteButton1:Disable();
end

function CharacterSelect_EnterWorld()
	C_Hook:SendEvent("PLAYER_ENTERING_WORLD")
	PlaySound("gsCharacterSelectionEnterWorld");
	StopGlueAmbience();
	C_AddonPanel:EnableHiddenAddons()
	EnterWorld();
end

function CharacterSelect_Exit()
	PlaySound("gsCharacterSelectionExit");
	DisconnectFromServer();
	SetGlueScreen("login");
end

function CharacterSelect_AccountOptions()
	PlaySound("gsCharacterSelectionAcctOptions");
end

function CharacterSelect_TechSupport()
	PlaySound("gsCharacterSelectionAcctOptions");
	LaunchURL(TECH_SUPPORT_URL);
end

function CharacterSelect_Delete()
	PlaySound("gsCharacterSelectionDelCharacter");
	if (CharacterSelect.selectedIndex > 0) then
		CharacterDeleteDialog:Show();
	end
end

function CharacterSelect_DeleteSelectedCharacter()
	if not CharacterSelect.selectedIndex then return end
	tremove(translationTable, CharacterSelect.selectedIndex)
	for i = 1, #translationTable do
		if translationTable[i] > CharacterSelect.selectedCharacterId then
			translationTable[i] = translationTable[i] - 1
		end
	end
	if HasJsonCacheData("CHARACTER_SELECTION_SORT_ORDER_PAYLOAD", 0) then
		SendTranslationTable()
	end
	CharacterSelect.justDeleted = true
	DeleteCharacter(CharacterSelect.selectedCharacterId);
	CharacterDeleteDialog:Hide();
	PlaySound("gsTitleOptionOK");
end

function CharacterSelect_ChangeRealm()
	PlaySound("gsCharacterSelectionDelCharacter");
	RequestRealmList(1);
end

function CharacterSelectFrame_OnMouseDown(button)
	if (button == "LeftButton") then
		CHARACTER_SELECT_ROTATION_START_X = GetCursorPosition();
		CHARACTER_SELECT_INITIAL_FACING = GetCharacterSelectFacing();
	end
end

function CharacterSelectFrame_OnMouseUp(button)
	if (button == "LeftButton") then
		CHARACTER_SELECT_ROTATION_START_X = nil
	end
end

function CharacterSelectFrame_OnUpdate()
	if (CHARACTER_SELECT_ROTATION_START_X) then
		local x = GetCursorPosition();
		local diff = (x - CHARACTER_SELECT_ROTATION_START_X) * CHARACTER_ROTATION_CONSTANT;
		CHARACTER_SELECT_ROTATION_START_X = GetCursorPosition();
		SetCharacterSelectFacing(GetCharacterSelectFacing() + diff);
	end
end

function CharacterSelectRotateRight_OnUpdate(self)
	if (self:GetButtonState() == "PUSHED") then
		SetCharacterSelectFacing(GetCharacterSelectFacing() + CHARACTER_FACING_INCREMENT);
	end
end

function CharacterSelectRotateLeft_OnUpdate(self)
	if (self:GetButtonState() == "PUSHED") then
		SetCharacterSelectFacing(GetCharacterSelectFacing() - CHARACTER_FACING_INCREMENT);
	end
end

function CharacterSelect_ManageAccount()
	PlaySound("gsCharacterSelectionAcctOptions");
	LaunchURL(AUTH_NO_TIME_URL);
end

function RealmSplit_GetFormatedChoice(formatText)
	if (SERVER_SPLIT_CLIENT_STATE == 1) then
		realmChoice = SERVER_SPLIT_SERVER_ONE;
	else
		realmChoice = SERVER_SPLIT_SERVER_TWO;
	end
	return format(formatText, realmChoice);
end

function RealmSplit_SetChoiceText()
	RealmSplitCurrentChoice:SetText(RealmSplit_GetFormatedChoice(SERVER_SPLIT_CURRENT_CHOICE));
	RealmSplitCurrentChoice:Show();
end

function CharacterSelect_PaidServiceOnClick(self, button, down, service)
	PAID_SERVICE_CHARACTER_ID = GetCharIDFromIndex(self:GetID());
	PAID_SERVICE_TYPE = service;
	PlaySound("gsCharacterSelectionCreateNew");
	SetGlueScreen("charcreate");
end

function CharacterSelect_ResetCharacterOrder()
	wipe(translationTable)
	for i = 1, GetNumCharacters() do
		translationTable[i] = i
	end
	SendTranslationTable()
	UpdateCharacterList()
	CharacterSelect_SelectCharacter(1)
end

function CharacterSelect_IsCorrectClient()
	if false --[[GetRealmMaintenance()]] then
		return false, "This realm is currently in maintenance and will be available soon.|nCheck the Ascension Discord for more information."
	elseif IsGMClient then
		return true
	elseif PTR_CLIENT and not C_Realm.IsPTR() then
		return false, "PTR Client Cannot Connect to Live Realms! Use the Live Client from the Launcher!"
	elseif not PTR_CLIENT and C_Realm.IsPTR() and GetRealmId() ~= 8 then
		return false, "Live Client Cannot Connect to PTR Realms! Use the PTR Client from the Launcher!"
	end
	
	return true
end

function CharacterSelect_CheckRealmMask(button)
	button:SetEnabled(CharacterSelect_IsCorrectClient())
end

CharacterSelectMailIndicationButtonMixin = {}

function CharacterSelectMailIndicationButtonMixin:OnLoad()
	self:SetMailSenders()
end

function CharacterSelectMailIndicationButtonMixin:OnEnter()
	GlueTooltip:SetOwner(self, "ANCHOR_LEFT")
	GlueTooltip:SetText("Unread Mail")
	GlueTooltip:Show()

	-- cant actually handle senders server side atm
	--[[if #self.mailSenders >= 1 then
		GlueTooltip:SetOwner(self, "ANCHOR_LEFT")
		local str = HAVE_MAIL_FROM .. "|cffFFFFFF"
		for _, sender in ipairs(self.mailSenders) do
			str = str .. "\n" .. sender
		end
		
		str = str.."|r"
		
		GlueTooltip:SetText(str)
		GlueTooltip:Show()
	end]]
end

function CharacterSelectMailIndicationButtonMixin:OnLeave()
	GlueTooltip:Hide()
end

function CharacterSelectMailIndicationButtonMixin:SetMailSenders(mailSenders)
	if not mailSenders then
		mailSenders = {}
	end
	self.mailSenders = mailSenders
end