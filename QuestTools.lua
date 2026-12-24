--[[

QuestTools.lua
Shared quest selection, styled filter and context menus, and copyable quest-reference links

]]


--------------------------------------------------
-- #1. 🧰 Shared Quest-Tool State & Helpers
--------------------------------------------------

	-------------------------------------------------------
	-- #1a. Namespace, Menu State & Restorable Selection Fields
	-------------------------------------------------------

	-- Shared quest-selection and right-click menus, plus copyable reference links.
	-- Quest ordering and search matching remain owned by each client's tracker.
	local RQE = RQE
	local menus = {}
	local stateKeys = {
		"ShowAllQuestLogQuests", "ZoneQuestFilterMapID", "HiddenQuestLogQuests",
		"ShowOnlyAllCompleteVirtualQuests", "AllCompleteVirtualQuestWatches",
		"ClassicVirtualQuestWatches", "ClassicManualVirtualQuestWatches",
		"AutoQuestProgressVirtualWatches", "AutoQuestProgressWatchTokens",
		"QuestTrackerSearchResults", "QuestTrackerSearchRestoreState", "QuestMenuSelection",
	}

	-------------------------------------------------------
	-- #1b. Shared Data & Client API Helpers
	-------------------------------------------------------

	-- Creates a recursive copy so saved selection snapshots cannot be changed through shared table references.
	local function Copy(value)
		if type(value) ~= "table" then return value end
		local result = {}
		for key, child in pairs(value) do result[key] = Copy(child) end
		return result
	end

	-- Reports whether the active client uses RQE's virtual quest-watch compatibility layer.
	local function LegacyTracker()
		return type(RQE.AddClassicVirtualQuestWatch) == "function"
	end

	-- Resolves and invokes an optional client API without assuming it exists on every supported client.
	local function ClientCall(path, ...)
		local fn = RQE.API.ResolveClientAPI(path)
		if type(fn) == "function" then return fn(...) end
	end

	-- Collects ordinary quest-log entries while excluding headers, tasks, and world quests.
	local function QuestLogEntries()
		local result = {}
		for index = 1, RQE.API.GetNumQuestLogEntries() or 0 do
			local info = RQE.API.GetQuestLogInfo(index)
			local id = info and tonumber(info.questID)
			if id and not info.isHeader and not info.isTask
				and not (RQE.API.IsWorldQuest and RQE.API.IsWorldQuest(id)) then
				result[#result + 1] = info
			end
		end
		return result
	end

	-- Determines turn-in readiness through the best available client API, with objective completion as a fallback.
	local function ReadyForTurnIn(info)
		if info.isComplete == -1 then return false end
		local ready = ClientCall("C_QuestLog.ReadyForTurnIn", info.questID)
		if ready ~= nil then return ready == true or ready == 1 end
		local complete = ClientCall("C_QuestLog.IsComplete", info.questID)
		if complete ~= nil then return complete == true or complete == 1 end
		if info.isComplete == true or info.isComplete == 1 then return true end
		local objectives = RQE.API.GetQuestObjectives(info.questID) or {}
		if #objectives == 0 then return false end
		for _, objective in ipairs(objectives) do
			if objective.finished ~= true and objective.finished ~= 1 then return false end
		end
		return true
	end

	local instanceTags = { [62] = true, [81] = true, [85] = true,
		[88] = true, [89] = true, [98] = true, [288] = true }
	local autoCategoryChoices = {
		{ key = "campaign", text = "Auto-track Campaign", kind = "campaign", retailOnly = true },
		{ key = "meta", text = "Auto-track Meta", kind = "meta", retailOnly = true },
		{ key = "frequency", text = "Auto-track Daily / Weekly", kind = "frequency" },
		{ key = "instance", text = "Auto-track Instance", kind = "instance" },
	}

	-- Retail meta quests have their own classification, independent of daily/weekly frequency.
	local function IsRetailMetaQuest(questID)
		return RQE.IsRetail and ClientCall("C_QuestLog.IsMetaQuest", questID) == true
	end

	-- Identifies quests marked as daily or weekly repeatable quests.
	local function IsDailyOrWeeklyQuest(info)
		local frequency = info.frequency
		local daily = Enum and Enum.QuestFrequency and Enum.QuestFrequency.Daily or 1
		local weekly = Enum and Enum.QuestFrequency and Enum.QuestFrequency.Weekly or 2
		return frequency == daily or frequency == weekly
	end



--------------------------------------------------
-- #2. 🎯 Quest Matching & Watch Selection
--------------------------------------------------

	-------------------------------------------------------
	-- #2a. Quest-Log Matching & Result Counts
	-------------------------------------------------------

	-- Builds a quest-ID set matching the requested menu filter across supported clients.
	function RQE:GetQuestMenuMatches(kind, value)
		local result = {}
		local zoneSet = {}
		if kind == "zone" and value then
			self.ScanAndCacheZoneQuests()
			for _, id in ipairs(self.ZoneQuests[value] or {}) do zoneSet[id] = true end
		end
		if kind == "line" then
			local line = self.QuestLines and self.QuestLines[value]
			for _, id in ipairs(line and line.quests or {}) do zoneSet[id] = true end
		end
		for _, info in ipairs(QuestLogEntries()) do
			local id, matches = info.questID, false
			if kind == "all" then matches = true
			elseif kind == "zone" then matches = zoneSet[id] == true
			elseif kind == "ready" then matches = ReadyForTurnIn(info)
			elseif kind == "incomplete" then matches = not ReadyForTurnIn(info)
			elseif kind == "frequency" then matches = IsDailyOrWeeklyQuest(info)
			elseif kind == "meta" then matches = IsRetailMetaQuest(id)
			elseif kind == "meta-frequency" then
				matches = RQE.IsRetail and (IsDailyOrWeeklyQuest(info) or IsRetailMetaQuest(id))
			elseif kind == "campaign" then
				local campaignID = ClientCall("C_CampaignInfo.GetCampaignID", id) or info.campaignID
				matches = value and campaignID == value or (not value
					and (ClientCall("C_CampaignInfo.IsCampaignQuest", id) == true
						or (tonumber(campaignID) or 0) > 0))
			elseif kind == "instance" then
				local tag = ClientCall("C_QuestLog.GetQuestTagInfo", id)
				local questType = ClientCall("C_QuestLog.GetQuestType", id)
				matches = instanceTags[tag and tag.tagID] or instanceTags[questType] or false
			elseif kind == "type" then
				local questType = ClientCall("C_QuestLog.GetQuestType", id)
				matches = value == "Misc" and (questType == 0 or questType == 261
					or questType == 270 or questType == 282) or questType == value
			elseif kind == "line" then
				matches = zoneSet[id] == true
			end
			if matches then result[id] = true end
		end
		return result
	end

	-- Counts the keys in a set-style table for live menu result totals.
	local function Count(set)
		local count = 0
		for _ in pairs(set) do count = count + 1 end
		return count
	end

	-- Auto categories are profile choices; unsupported Retail categories never activate on legacy clients.
	function RQE:HasAutoQuestCategories()
		local enabled = self.db and self.db.profile and self.db.profile.autoTrackQuestCategories or {}
		for _, choice in ipairs(autoCategoryChoices) do
			if (not choice.retailOnly or self.IsRetail) and enabled[choice.key] then return true end
		end
		return false
	end

	-- Returns the auto quest category matches.
	function RQE:GetAutoQuestCategoryMatches()
		local selected = {}
		local enabled = self.db.profile.autoTrackQuestCategories or {}
		for _, choice in ipairs(autoCategoryChoices) do
			if (not choice.retailOnly or self.IsRetail) and enabled[choice.key] then
				for questID in pairs(self:GetQuestMenuMatches(choice.kind)) do selected[questID] = true end
			end
		end
		return selected
	end

	-- Checks whether two quest-ID sets contain the same entries.
	local function SameSet(a, b)
		for id in pairs(a or {}) do if not b[id] then return false end end
		for id in pairs(b or {}) do if not a or not a[id] then return false end end
		return true
	end

	-------------------------------------------------------
	-- #2b. Native & Legacy Watch Synchronization
	-------------------------------------------------------

	-- Captures Blizzard's currently watched quest IDs as a set.
	local function NativeWatches()
		local result = {}
		for index = 1, ClientCall("C_QuestLog.GetNumQuestWatches") or 0 do
			local id = ClientCall("C_QuestLog.GetQuestIDForQuestWatchIndex", index)
			if id then result[id] = true end
		end
		return result
	end

	-- Diffs the desired selection against native watches without disturbing unrelated tracker sources.
	local function SetNativeWatches(selected, previousSelection)
		local watched = NativeWatches()
		local inLog = {}
		-- Only player-log quests belong to this menu; other tracker sources retain
		-- their watches. Apply a diff so unchanged watches do not generate events.
		for _, info in ipairs(QuestLogEntries()) do
			local id = info.questID
			inLog[id] = true
			if watched[id] and not selected[id] then ClientCall("C_QuestLog.RemoveQuestWatch", id)
			elseif selected[id] and not watched[id] then ClientCall("C_QuestLog.AddQuestWatch", id) end
		end
		-- A removed quest may linger in Blizzard's watched list briefly. Only
		-- clean up IDs previously selected by this automatic category mode.
		for id in pairs(previousSelection or {}) do
			if not inLog[id] and not RQE.API.IsOnQuest(id)
				and watched[id] and not selected[id] then
				ClientCall("C_QuestLog.RemoveQuestWatch", id)
			end
		end
	end

	-- Checks whether native quest watches still match the saved selection.
	local function NativeSelectionMatches(selected, previousSelection)
		local watched = NativeWatches()
		for _, info in ipairs(QuestLogEntries()) do
			local id = info.questID
			if (watched[id] == true) ~= (selected[id] == true) then return false end
		end
		for id in pairs(previousSelection or {}) do
			if watched[id] and not selected[id] and not RQE.API.IsOnQuest(id) then return false end
		end
		return true
	end

	-- Saves the explicit virtual-watch selection after legacy restoration has completed.
	local function PersistLegacySelection()
		if LegacyTracker() and RQECharacterDB and not RQE.PendingTrackerStateRestore then
			RQECharacterDB.rqeQuestMenuSelection = Copy(RQE.QuestMenuSelection)
		end
	end

	-- Rebuilds the tracker after a selection change while preserving focus, scroll position, and saved watches.
	local function RefreshTracker(focused)
		RQE:ClearRQEQuestFrame()
		UpdateRQEQuestFrame()
		if SortQuestsByProximity then SortQuestsByProximity() end
		-- Membership changes do not request a different helper quest or route.
		if focused and focused > 0 and RQE.API.IsOnQuest(focused)
			and RQE.API.GetSuperTrackedQuestID() ~= focused and RQE.AutoSetSuperTrackedQuestID then
			RQE:AutoSetSuperTrackedQuestID(focused)
		end
		if RQE.QuestScrollFrameToTop then RQE.QuestScrollFrameToTop(true) end
		if RQE.SaveTrackedQuestsToCharacter then RQE:SaveTrackedQuestsToCharacter() end
		PersistLegacySelection()
	end

	-------------------------------------------------------
	-- #2c. Selection Capture, Application & Restoration
	-------------------------------------------------------

	-- Snapshots native and RQE tracking state so an explicit menu selection can later be restored.
	function RQE:CaptureQuestMenuTracking()
		local snapshot = { nativeWatches = NativeWatches(),
			autoTrackZoneQuests = self.db.profile.autoTrackZoneQuests,
			autoTrackQuestCategories = Copy(self.db.profile.autoTrackQuestCategories),
			lastAction = self.QuestMenuLastAction }
		for _, key in ipairs(stateKeys) do snapshot[key] = Copy(self[key]) end
		self.QuestMenuRestoreState = snapshot
	end

	-- Restores RQE-owned selection fields and automatic-zone state from a captured snapshot.
	local function RestoreSnapshotFields(snapshot)
		for _, key in ipairs(stateKeys) do RQE[key] = Copy(snapshot[key]) end
		RQE.db.profile.autoTrackZoneQuests = snapshot.autoTrackZoneQuests
		RQE.db.profile.autoTrackQuestCategories = Copy(snapshot.autoTrackQuestCategories) or {}
		RQE.QuestMenuLastAction = snapshot.lastAction
		if RQE.UpdateQuestTrackerSearchRestoreButton then RQE:UpdateQuestTrackerSearchRestoreButton() end
	end

	-- Disables automatic and search-driven membership before applying an explicit selection.
	local function PrepareManualSelection()
		RQE.db.profile.autoTrackZoneQuests = false
		RQE.db.profile.autoTrackQuestCategories = {}
		RQE.AutoQuestCategorySelected = nil
		RQE.QuestTrackerSearchResults, RQE.QuestTrackerSearchRestoreState = nil, nil
		if RQE.UpdateQuestTrackerSearchRestoreButton then RQE:UpdateQuestTrackerSearchRestoreButton() end
	end

	-- Reconcile only ordinary quest-log membership; world quests and bonus objectives remain independent.
	function RQE:ReconcileAutoQuestCategories(force)
		if not self:HasAutoQuestCategories() or self.db.profile.autoTrackZoneQuests then return false end
		if ClientCall("InCombatLockdown") then
			self.AutoQuestCategoryRefreshPending = true
			return false
		end
		self.AutoQuestCategoryRefreshPending = false
		local selected = self:GetAutoQuestCategoryMatches()
		local focused = self.API.GetSuperTrackedQuestID and self.API.GetSuperTrackedQuestID()
		if LegacyTracker() then
			-- An explicit empty selection must still replace nil, which otherwise
			-- falls through to native and virtual quest watches on legacy clients.
			if not force and self.QuestMenuSelection ~= nil
				and SameSet(self.QuestMenuSelection, selected) then return false end
			self.QuestMenuSelection = selected
			self.ClassicVirtualQuestWatches = Copy(selected)
			self.ClassicManualVirtualQuestWatches = Copy(selected)
			self.AutoQuestProgressVirtualWatches, self.AutoQuestProgressWatchTokens = {}, {}
			self.HiddenQuestLogQuests = {}
			self.ShowAllQuestLogQuests, self.ZoneQuestFilterMapID = false, nil
			self.ShowOnlyAllCompleteVirtualQuests = false
		else
			if not force and NativeSelectionMatches(selected, self.AutoQuestCategorySelected) then
				self.AutoQuestCategorySelected = Copy(selected)
				return false
			end
			SetNativeWatches(selected, self.AutoQuestCategorySelected)
			self.AutoQuestCategorySelected = Copy(selected)
		end
		RefreshTracker(focused)
		return true
	end

	-- Queues the auto quest category refresh.
	function RQE:QueueAutoQuestCategoryRefresh(delay)
		if not self:HasAutoQuestCategories() or self.db.profile.autoTrackZoneQuests
			or self.AutoQuestCategoryRefreshQueued then return end
		self.AutoQuestCategoryRefreshQueued = true
		-- Clears the queued flag and reconciles automatic quest-category tracking.
		self.API.Client.C_Timer.After(delay or 0.4, function()
			self.AutoQuestCategoryRefreshQueued = false
			self:ReconcileAutoQuestCategories()
		end)
	end

	-- Toggles the auto quest category.
	function RQE:ToggleAutoQuestCategory(key)
		if ClientCall("InCombatLockdown") then return false end
		local choice
		for _, candidate in ipairs(autoCategoryChoices) do
			if candidate.key == key then choice = candidate; break end
		end
		if not choice or (choice.retailOnly and not self.IsRetail) then return false end
		local profile = self.db.profile
		local currentlyEnabled = profile.autoTrackQuestCategories
			and profile.autoTrackQuestCategories[key] == true
		if not currentlyEnabled and not self:HasAutoQuestCategories() then
			self:CaptureQuestMenuTracking()
		end
		if profile.autoTrackZoneQuests then self:SetAutoTrackZoneQuestsEnabled(false) end
		profile.autoTrackQuestCategories = profile.autoTrackQuestCategories or {}
		profile.autoTrackQuestCategories[key] = not currentlyEnabled or nil
		self.QuestMenuLastAction = choice.text
		self.QuestTrackerSearchResults, self.QuestTrackerSearchRestoreState = nil, nil
		if self.UpdateQuestTrackerSearchRestoreButton then self:UpdateQuestTrackerSearchRestoreButton() end
		if self:HasAutoQuestCategories() then self:ReconcileAutoQuestCategories(true) end
		if not self:HasAutoQuestCategories() then self.AutoQuestCategorySelected = nil end
		return true
	end

	-- All zone controls, including settings panels, disable the category checkboxes on either toggle.
	local originalZoneSetter = RQE.SetAutoTrackZoneQuestsEnabled
	-- Enables or disables automatic tracking of the current zone's quests.
	function RQE:SetAutoTrackZoneQuestsEnabled(enabled)
		self.db.profile.autoTrackQuestCategories = {}
		self.AutoQuestCategorySelected = nil
		if originalZoneSetter then return originalZoneSetter(self, enabled) end
		self.db.profile.autoTrackZoneQuests = enabled == true
		if enabled then self.DisplayCurrentZoneQuests() end
	end

	-- Applies a filter result as the native or virtual quest selection and refreshes the tracker.
	function RQE:ApplyQuestMenuSelection(kind, value, label)
		if ClientCall("InCombatLockdown") then
			print("RQE quest tracking changes are unavailable during combat.")
			return false
		end
		local selected = kind == "none" and {} or self:GetQuestMenuMatches(kind, value)
		local focused = self.API.GetSuperTrackedQuestID and self.API.GetSuperTrackedQuestID()
		self:CaptureQuestMenuTracking()
		PrepareManualSelection()
		self.QuestMenuLastAction = label
		if LegacyTracker() then
			-- Use a dedicated RQE-only source rather than filling Classic's limited
			-- native tracker. The existing distance comparator consumes this source.
			self.QuestMenuSelection = selected
			self.ClassicVirtualQuestWatches = Copy(selected)
			self.ClassicManualVirtualQuestWatches = Copy(selected)
			-- Explicit selections are persistent watches; an older progress-watch
			-- expiry must not remove them after this menu has claimed the quest.
			self.AutoQuestProgressVirtualWatches, self.AutoQuestProgressWatchTokens = {}, {}
			self.HiddenQuestLogQuests = {}
			self.ShowAllQuestLogQuests, self.ZoneQuestFilterMapID = false, nil
			self.ShowOnlyAllCompleteVirtualQuests = false
		else
			SetNativeWatches(selected)
		end
		RefreshTracker(focused)
		return true
	end

	-- Restores the tracking snapshot captured before the most recent explicit menu selection.
	function RQE:RestoreQuestMenuTracking()
		local snapshot = self.QuestMenuRestoreState
		if not snapshot or ClientCall("InCombatLockdown") then return false end
		local focused = self.API.GetSuperTrackedQuestID and self.API.GetSuperTrackedQuestID()
		SetNativeWatches(snapshot.nativeWatches)
		RestoreSnapshotFields(snapshot)
		self.QuestMenuRestoreState = nil
		if self:HasAutoQuestCategories() then self:ReconcileAutoQuestCategories(true)
		else
			RefreshTracker(focused)
			if self.db.profile.autoTrackZoneQuests then self.DisplayCurrentZoneQuests() end
		end
		return true
	end



--------------------------------------------------
-- #3. 🔗 Existing Tracker Integration Hooks
--------------------------------------------------

	-------------------------------------------------------
	-- #3a. Filter & Shortcut Wrappers
	-------------------------------------------------------

	-- Existing header shortcuts and filters retain their implementations. Leaving
	-- an explicit menu selection releases only the additional virtual source.
	for _, name in ipairs({ "filterAllTrackedQuests", "filterAllCompleteQuests", "filterCompleteQuests",
		"filterDailyWeeklyQuests", "filterByZone", "filterByCampaign", "filterByQuestType",
		"filterByQuestLine", "TrackQuestsNotInDB" }) do
		local original = RQE[name]
		if type(original) == "function" then
			-- Clears automatic category selection before applying a manual quest filter.
			RQE[name] = function(...)
				RQE.QuestMenuSelection = nil
				RQE.db.profile.autoTrackQuestCategories = {}
				RQE.AutoQuestCategorySelected = nil
				PersistLegacySelection()
				return original(...)
			end
		end
	end

	-------------------------------------------------------
	-- #3b. Legacy Virtual-Watch Wrappers
	-------------------------------------------------------

	for _, name in ipairs({ "AddClassicVirtualQuestWatch", "RemoveClassicVirtualQuestWatch", "UntrackQuestEverywhere" }) do
		local original = RQE[name]
		if type(original) == "function" then
			local adds = name == "AddClassicVirtualQuestWatch"
			-- Keeps manual quest selection synchronized with explicit watch changes.
			RQE[name] = function(self, id, ...)
				local questID = tonumber(id)
				local temporary = adds and select(1, ...) == true
				if questID and self.QuestMenuSelection and not self.PendingTrackerStateRestore and not temporary then
					self.QuestMenuSelection[questID] = adds and true or nil
					PersistLegacySelection()
				end
				return original(self, id, ...)
			end
		end
	end



--------------------------------------------------
-- #4. 🖼️ Styled Menu Framework
--------------------------------------------------

	-------------------------------------------------------
	-- #4a. Menu Tree Lifecycle & Interaction
	-------------------------------------------------------

	-- Provides a cross-client mouse-over check for visible menu frames.
	local function MouseOver(frame)
		if not frame or not frame:IsShown() then return false end
		if frame.IsMouseOver then return frame:IsMouseOver() end
		return ClientCall("MouseIsOver", frame) == true
	end

	-- Closes every root and child menu managed by the shared quest-tool menu system.
	function RQE:CloseQuestFilterMenus()
		for _, menu in pairs(menus) do menu:Hide() end
	end

	-- Reports whether the filter launcher or any open menu in its flyout tree is under the cursor.
	local function TreeHovered()
		if MouseOver(RQE.QTQuestFilterButton) then return true end
		if MouseOver(RQE.TargetNPCButton) then return true end
		for _, menu in pairs(menus) do if MouseOver(menu) then return true end end
		return false
	end

	-- Registers a named frame for Blizzard's global Escape-key closure behavior.
	local function RegisterEscape(frame)
		UISpecialFrames = UISpecialFrames or {}
		for _, name in ipairs(UISpecialFrames) do if name == frame:GetName() then return end end
		UISpecialFrames[#UISpecialFrames + 1] = frame:GetName()
	end

	-- Routes deferred menu work through the client-compatible timer wrapper.
	local function After(delay, callback)
		RQE.API.Client.C_Timer.After(delay, callback)
	end

	-------------------------------------------------------
	-- #4b. Menu Theme Colors & Styling
	-------------------------------------------------------

	-- Returns the active theme's menu background and accent colors, with neutral Basic fallbacks.
	local function MenuColors()
		if RQE.UI and RQE.UI:IsEnabled() then
			local c = RQE.UI.Colors
			if c and c.charcoal and c.gold then
				return c.charcoal[1], c.charcoal[2], c.charcoal[3], c.gold[1], c.gold[2], c.gold[3]
			end
		end
		-- Basic uses the original tooltip border and a neutral, dark menu palette.
		return 0.025, 0.025, 0.025, 0.78, 0.78, 0.78
	end

	-- Applies active-theme colors to a menu and each visible row state.
	local function StyleMenu(menu)
		local r, g, b, hr, hg, hb = MenuColors()
		menu:SetBackdropColor(r, g, b, 0.97)
		for _, row in ipairs(menu.rows) do
			row.highlight:SetColorTexture(hr, hg, hb, 0.16)
			row.line:SetColorTexture(hr, hg, hb, 0.25)
			if row.RQEMenuKind == "heading" then row.label:SetTextColor(hr, hg, hb)
			elseif row.disabled then row.label:SetTextColor(0.5, 0.53, 0.58)
			else row.label:SetTextColor(0.94, 0.94, 0.9) end
		end
	end

	-------------------------------------------------------
	-- #4c. Menu Creation & Flyout Positioning
	-------------------------------------------------------

	-- Creates or reuses a pooled scrollable menu frame for the requested role.
	local function GetMenu(key)
		if menus[key] then return menus[key] end
		local menu = CreateFrame("Frame", "RQEQuestFilter" .. key .. "Menu", UIParent, "BackdropTemplate")
		menu:Hide()
		menu:SetFrameStrata("DIALOG")
		menu:SetFrameLevel(100)
		menu:SetClampedToScreen(true)
		menu:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
			insets = { left = 3, right = 3, top = 3, bottom = 3 } })
		menu.scroll = CreateFrame("ScrollFrame", nil, menu)
		menu.scroll:SetPoint("TOPLEFT", 6, -6)
		menu.scroll:SetPoint("BOTTOMRIGHT", -6, 6)
		menu.content = CreateFrame("Frame", nil, menu.scroll)
		menu.scroll:SetScrollChild(menu.content)
		menu.rows = {}
		menu:EnableMouse(true)
		menu:EnableMouseWheel(true)
		-- Moves the scroll position in response to the mouse wheel.
		menu:SetScript("OnMouseWheel", function(_, delta)
			local range = math.max(0, menu.content:GetHeight() - menu.scroll:GetHeight())
			menu.scroll:SetVerticalScroll(math.max(0, math.min(range, menu.scroll:GetVerticalScroll() - delta * 54)))
		end)
		-- Closes the quest filter menus.
		menu:SetScript("OnLeave", function()
			-- Closes the quest filter menus.
			After(0.3, function() if not TreeHovered() then RQE:CloseQuestFilterMenus() end end)
		end)
		-- Closes child flyout menus when their parent menu is hidden.
		menu:SetScript("OnHide", function()
			for _, child in pairs(menus) do if child.parentMenu == menu then child:Hide() end end
		end)
		RegisterEscape(menu)
		menus[key] = menu
		if RQE.UI then RQE.UI:StylePanel(menu, 0.97, "menu") end
		return menu
	end

	local BuildMenu

	-- Converts an anchor's horizontal bounds into UIParent coordinate space.
	local function HorizontalBounds(anchor)
		local scale = anchor:GetEffectiveScale() / UIParent:GetEffectiveScale()
		return (anchor:GetLeft() or 0) * scale, (anchor:GetRight() or 0) * scale
	end

	-- Positions and opens a root menu or nested flyout while preventing ancestor overlap.
	local function ShowMenu(menu, anchor, parent)
		local left, right = HorizontalBounds(parent or anchor)
		local screenWidth = UIParent:GetWidth()
		local direction = parent and parent.openDirection
		if parent then
			-- Descendants continue away from the root. Reversing an individual
			-- flyout would place it over an ancestor, even with room on that side.
			if not direction then
				direction = right + menu:GetWidth() + 4 <= screenWidth and "right" or "left"
			end
			local available = direction == "left" and left - 4 or screenWidth - right - 4
			if parent.parentMenu and available < menu:GetWidth() then
				-- On a narrow screen, replace the intermediate column and provide a
				-- back row instead of clamping the next column over the main menu.
				local previous = parent
				local items = { { text = "< Back to " .. previous.anchorRow.item.text, backMenu = previous } }
				for _, item in ipairs(menu.items) do items[#items + 1] = item end
				parent, anchor = previous.parentMenu, previous.anchorRow
				left, right = HorizontalBounds(parent)
				available = direction == "left" and left - 4 or screenWidth - right - 4
				BuildMenu(menu, items, math.max(1, available))
				menu.parentMenu = parent
				previous:Hide()
			elseif available < menu:GetWidth() then
				local otherAvailable = direction == "left" and screenWidth - right - 4 or left - 4
				if otherAvailable > available then
					direction = direction == "left" and "right" or "left"
					available = otherAvailable
				end
				BuildMenu(menu, menu.items, math.max(1, available))
			end
		end
		for _, other in pairs(menus) do
			if other ~= menu and other.parentMenu == parent then other:Hide() end
		end
		menu.parentMenu = parent
		menu.openDirection = direction
		menu:SetFrameLevel(parent and parent:GetFrameLevel() + 10 or 100)
		menu:ClearAllPoints()
		if parent then
			local uiScale = UIParent:GetEffectiveScale()
			local topOffset = (anchor:GetTop() or 0) * anchor:GetEffectiveScale() / uiScale
				- (parent:GetTop() or 0) * parent:GetEffectiveScale() / uiScale
			if direction == "right" then
				menu:SetPoint("TOPLEFT", parent, "TOPRIGHT", 4, topOffset)
			else menu:SetPoint("TOPRIGHT", parent, "TOPLEFT", -4, topOffset) end
		else
			local fitsRight = left + menu:GetWidth() <= screenWidth
			local openAbove = menu.rootAtCursor and (anchor:GetBottom() or 0) < menu:GetHeight() + 4
			if openAbove then
				if fitsRight then menu:SetPoint("BOTTOMLEFT", anchor, "TOPLEFT", 0, 4)
				else menu:SetPoint("BOTTOMRIGHT", anchor, "TOPRIGHT", 0, 4) end
			elseif fitsRight then
				menu:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -4)
			else menu:SetPoint("TOPRIGHT", anchor, "BOTTOMRIGHT", 0, -4) end
		end
		menu:Show()
	end

	-------------------------------------------------------
	-- #4d. Menu Row Construction & Layout
	-------------------------------------------------------

	-- Builds or refreshes pooled rows, sizing the menu and wiring actions, tooltips, and flyouts.
	BuildMenu = function(menu, items, maximumWidth)
		menu.items = items
		for _, row in ipairs(menu.rows) do row:Hide() end
		local width, y = 244, 0
		for index, item in ipairs(items) do
			local row = menu.rows[index]
			if not row then
				row = CreateFrame("Button", nil, menu.content)
				row.RQEControlTooltip = true
				row.label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				row.label:SetPoint("LEFT", 22, 0)
				row.label:SetJustifyH("LEFT")
				row.label:SetWordWrap(false)
				row.detail = row:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
				row.detail:SetPoint("RIGHT", -22, 0)
				row.arrow = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				row.arrow:SetPoint("RIGHT", -6, 0)
				row.arrow:SetText(">")
				row.check = row:CreateTexture(nil, "OVERLAY")
				row.check:SetSize(16, 16)
				row.check:SetPoint("LEFT", 3, 0)
				row.check:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
				row.highlight = row:CreateTexture(nil, "HIGHLIGHT")
				row.highlight:SetAllPoints()
				row.line = row:CreateTexture(nil, "ARTWORK")
				row.line:SetColorTexture(0.5, 0.5, 0.5, 0.25)
				row.line:SetHeight(1)
				row.line:SetPoint("LEFT", 6, 0)
				row.line:SetPoint("RIGHT", -6, 0)
				-- Shows this control's tooltip while the pointer is over it.
				row:SetScript("OnEnter", function(self)
					if self.tooltip then
						GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
						if self.previewTooltip then
							GameTooltip:SetText(self.item.text or "Template")
							GameTooltip:AddLine(self.tooltip, 1, 0.82, 0, true)
						else
							GameTooltip:SetText(self.tooltip)
						end
						GameTooltip:Show()
					end
				end)
				-- Hides the tooltip when the pointer leaves this control.
				row:SetScript("OnLeave", function()
					GameTooltip:Hide()
					-- Closes the quest filter menus.
					After(0.3, function() if not TreeHovered() then RQE:CloseQuestFilterMenus() end end)
				end)
				menu.rows[index] = row
			end
			row.item, row.RQEMenuKind, row.disabled = item, item.kind, item.disabled
			row.previewTooltip = item.previewTooltip
			row.tooltip = item.tooltip
			row.label:SetWidth(10000)
			row.label:SetText(item.text or "")
			row.detail:SetText(item.count ~= nil and tostring(item.count) or "")
			local measured = row.label:GetStringWidth() + (row.detail:GetStringWidth() or 0) + 70
			width = math.max(width, measured)
			local height = item.kind == "separator" and 9 or item.kind == "heading" and 24 or 24
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", 0, -y)
			row:SetHeight(height)
			row.label:SetShown(item.kind ~= "separator")
			row.line:SetShown(item.kind == "separator")
			row.detail:SetShown(item.count ~= nil)
			row.arrow:SetShown(item.submenu ~= nil)
			row.check:SetShown(item.checked == true)
			if item.disabled or item.kind == "heading" or item.kind == "separator" then row:Disable()
			else row:Enable() end
			-- Opens the clicked flyout submenu or executes its available action.
			row:SetScript("OnClick", function(self)
				local entry = self.item
				if entry.backMenu then
					menu:Hide()
					local previous = entry.backMenu
					ShowMenu(previous, previous.anchorRow, previous.parentMenu)
				elseif entry.submenu then
					local child = GetMenu(entry.submenu)
					if child:IsShown() and child.anchorRow == self then child:Hide(); return end
					child.anchorRow = self
					-- Refreshes the layout.
					child.RefreshLayout = function()
						for _, descendant in pairs(menus) do
							if descendant.parentMenu == child then descendant:Hide() end
						end
						if child:IsShown() and child.anchorRow and child.anchorRow.item then
							BuildMenu(child, child.anchorRow.item.build())
						end
					end
					BuildMenu(child, entry.build())
					ShowMenu(child, self, menu)
				elseif entry.action then
					entry.action()
					if entry.keepOpen then
						local scroll = menu.scroll:GetVerticalScroll()
						if menu.RefreshLayout then menu:RefreshLayout() end
						menu.scroll:SetVerticalScroll(scroll)
					else
						RQE:CloseQuestFilterMenus()
					end
				end
			end)
			row:Show()
			y = y + height
		end
		width = math.min(width, 430, UIParent:GetWidth() - 24, maximumWidth and maximumWidth - 12 or 430)
		width = math.max(1, width)
		menu:SetWidth(width + 12)
		menu.content:SetSize(width, math.max(1, y))
		menu:SetHeight(math.min(y + 12, UIParent:GetHeight() - 36))
		for index, item in ipairs(items) do
			local row = menu.rows[index]
			row:SetWidth(width)
			row.label:SetWidth(math.max(1, width - 54 - row.detail:GetStringWidth()))
			if row.label.IsTruncated and row.label:IsTruncated() then row.tooltip = item.tooltip or item.text end
		end
		menu.scroll:SetVerticalScroll(0)
		StyleMenu(menu)
	end



--------------------------------------------------
-- #5. 📋 Quest Filter Menu
--------------------------------------------------

	-------------------------------------------------------
	-- #5a. Reusable Filter Row Adapters
	-------------------------------------------------------

	-- Creates a filter row with its live match count, availability, tooltip, and selection callback.
	local function SelectionRow(text, kind, value)
		local count = Count(RQE:GetQuestMenuMatches(kind, value))
		return { text = text, count = count, disabled = count == 0,
			tooltip = kind == "instance"
				and "Track dungeon, raid, delve, and scenario quests currently in your quest log. Outdoor group quests are excluded."
				or "Select matching quests currently in your quest log once. This replaces the quest-log selection and turns Auto-track current zone off.",
			-- Applies the quest menu selection.
			action = function() RQE:ApplyQuestMenuSelection(kind, value, text) end }
	end

	-- Adapts an existing client filter action to the shared menu and restoration workflow.
	local function ExistingFilterRow(item, kind)
		if kind and not item.disabled then
			local id = tonumber(item.text:match("^(%d+):"))
			local row = SelectionRow(item.text, kind, id or "Misc")
			return row
		end
		return { text = item.text, disabled = item.disabled,
			-- Captures the quest menu tracking.
			action = function()
				if ClientCall("InCombatLockdown") then return end
				local previousRestore = RQE.QuestMenuRestoreState
				RQE:CaptureQuestMenuTracking()
				local snapshot = RQE.QuestMenuRestoreState
				PrepareManualSelection()
				RQE.QuestMenuSelection = nil
				PersistLegacySelection()
				RQE.QuestMenuLastAction = item.text
				local result = item.func()
				if item.preserveOnFalse and result == false then
					RestoreSnapshotFields(snapshot)
					RQE.QuestMenuRestoreState = previousRestore
					PersistLegacySelection()
				end
			end }
	end

	-- Runs an optional cache scan and converts a client filter list into shared menu rows.
	local function ExistingList(builder, scanner, kind)
		if scanner then scanner() end
		local items = {}
		for _, item in ipairs(builder()) do items[#items + 1] = ExistingFilterRow(item, kind) end
		return items
	end

	-- Checks whether the optional RQE Contribution addon is currently available.
	local function ContributionLoaded()
		return ClientCall("C_AddOns.IsAddOnLoaded", "RQE_Contribution") == true
			or (RQE.API.IsAddOnLoaded and RQE.API.IsAddOnLoaded("RQE_Contribution") == true)
	end

	-------------------------------------------------------
	-- #5b. Main Quest Filter Composition
	-------------------------------------------------------

	-- Composes the complete quest-filter menu from shared choices and client-provided filters.
	local function MainMenuItems()
		local mapID = ClientCall("C_Map.GetBestMapForUnit", "player")
		local items = {
			{ text = "Track quests", kind = "heading" },
			SelectionRow("All quests", "all"),
			SelectionRow("Current zone", "zone", mapID),
			{ text = "Campaign", count = Count(RQE:GetQuestMenuMatches("campaign")),
				-- Builds the campaign menu list.
				submenu = "Campaign", build = function()
					local campaigns = { SelectionRow("All campaign quests", "campaign") }
					RQE.ScanAndCacheCampaigns()
					for _, item in ipairs(RQE.BuildCampaignMenuList()) do
						campaigns[#campaigns + 1] = ExistingFilterRow(item, "campaign")
					end
					return campaigns
				end },
			SelectionRow("Daily / Weekly", "frequency"),
			SelectionRow("Instance", "instance"),
			SelectionRow("Incomplete", "incomplete"),
			SelectionRow("Ready for turn-in", "ready"),
			-- Builds the additional quest-filter submenu categories.
			{ text = "More filters", submenu = "MoreFilters", build = function()
				return {
					-- Builds a flyout list from the existing quest-filter menu provider.
					{ text = "Zone quests", submenu = "Zone", build = function()
						return ExistingList(RQE.BuildZoneQuestMenuList, RQE.ScanAndCacheZoneQuests)
					end },
					-- Builds a flyout list from the existing quest-filter menu provider.
					{ text = "Quest type", submenu = "Type", build = function()
						return ExistingList(RQE.BuildQuestTypeMenuList, RQE.ScanQuestTypes, "type")
					end },
					-- Builds a flyout list from the existing quest-filter menu provider.
					{ text = "Quest line", submenu = "Line", build = function()
						return ExistingList(RQE.BuildQuestLineMenuList, RQE.RequestAndCacheQuestLines, "line")
					end },
				}
			end },
			{ kind = "separator" },
			{ text = "Automatic", kind = "heading" },
			{ text = "Auto-track current zone", keepOpen = true, checked = RQE.db.profile.autoTrackZoneQuests,
				tooltip = "Keep the current zone's quest selection updated using RQE's existing automatic zone tracking.",
				-- Captures the quest menu tracking.
				action = function()
					local enabled = not RQE.db.profile.autoTrackZoneQuests
					if ClientCall("InCombatLockdown") then return end
					if enabled then
						RQE:CaptureQuestMenuTracking()
						PrepareManualSelection()
						RQE.QuestMenuSelection = nil
						PersistLegacySelection()
					end
					if RQE.SetAutoTrackZoneQuestsEnabled then RQE:SetAutoTrackZoneQuestsEnabled(enabled)
					else
						RQE.db.profile.autoTrackZoneQuests = enabled
						if enabled then RQE.DisplayCurrentZoneQuests() end
					end
				end },
			-- Builds the menu explaining the current automatic quest-sorting behavior.
			{ text = "Sorting", submenu = "Sorting", build = function()
				return {
					{ text = "RQE automatic proximity order", kind = "heading",
						tooltip = "RQE keeps its existing client-specific proximity ordering and distance fallbacks." },
					{ text = "Existing sorting remains active", disabled = true },
				}
			end },
			{ kind = "separator" },
			{ text = "Restore previous tracking", disabled = not RQE.QuestMenuRestoreState,
				-- Restores the quest menu tracking.
				action = function() RQE:RestoreQuestMenuTracking() end },
			{ text = "Untrack quest-log quests",
				-- Applies the quest menu selection.
				action = function() RQE:ApplyQuestMenuSelection("none", nil, "Untrack quest-log quests") end },
		}
		if RQE.IsRetail then
			-- Keep the Retail-only choices directly below Campaign and above Daily / Weekly.
			table.insert(items, 5, SelectionRow("Meta", "meta"))
			table.insert(items, 6, SelectionRow("Meta / Daily / Weekly", "meta-frequency"))
		end
		local sortingIndex
		for index, item in ipairs(items) do
			if item.text == "Sorting" then sortingIndex = index; break end
		end
		for _, choice in ipairs(autoCategoryChoices) do
			if not choice.retailOnly or RQE.IsRetail then
				local key = choice.key
				table.insert(items, sortingIndex, {
					text = choice.text, keepOpen = true,
					checked = (RQE.db.profile.autoTrackQuestCategories or {})[key] == true,
					tooltip = "Keep matching quests in your quest log tracked as quests are accepted or removed.",
					-- Toggles the auto quest category.
					action = function() RQE:ToggleAutoQuestCategory(key) end,
				})
				sortingIndex = sortingIndex + 1
			end
		end
		if ContributionLoaded() then
			-- Builds the Contribution-specific quest tracking and filter actions.
			items[#items + 1] = { text = "Contribution", submenu = "Contribution", build = function()
				local contribution = {
					ExistingFilterRow({ text = "Track quests not in DB", func = RQE.TrackQuestsNotInDB }),
				}
				if RQE_Contribution and type(RQE_Contribution.TrackQuestLogMissingEntries) == "function" then
					contribution[#contribution + 1] = ExistingFilterRow({
							text = "Track quests missing both DBs", preserveOnFalse = true,
							func = RQE_Contribution.TrackQuestLogMissingEntries })
				end
				return contribution
			end }
		end
		return items
	end

	-------------------------------------------------------
	-- #5c. Quest Filter Display
	-------------------------------------------------------

	-- Builds and toggles the quest-filter root menu beneath the tracker filter button.
	function RQE:ShowQuestFilterMenu()
		local menu = GetMenu("Main")
		menu.rootAtCursor = nil
		self.QuestFilterDropDownMenu = menu
		-- Existing Contribution actions refresh the old filter frame through this
		-- method. Keep that integration while rebuilding the new compact rows.
		menu.RefreshLayout = menu.RefreshLayout or function()
			if menu:IsShown() then BuildMenu(menu, MainMenuItems()) end
		end
		if menu:IsShown() then self:CloseQuestFilterMenus(); return end
		self:CloseQuestFilterMenus()
		BuildMenu(menu, MainMenuItems())
		ShowMenu(menu, self.QTQuestFilterButton)
	end

	local descriptionTargetDefaults = {
		["Cast Spell on Object/NPC"] = "NPCNAME",
		["Use Item on Object/NPC"] = "NPCNAME",
		["Turn In Quest"] = "NPC",
	}
	local descriptionOmitSingleCount = {
		["Purchase Item from Merchant/Auction House"] = true,
		["Use Item on Object/NPC"] = true,
	}
	local descriptionTargetMarker = "\001target\001"
	local itemOnlyStatus = "Using the item-only description."
	local defaultWeakenAction = "interact"
	local weakenCountSlot = "|cFFffcc33{objectiveRemaining}|r"
	local weakenItemPlaceholder = "{item:ITEMID:ITEMNAME}"
	local weakenSpellPlaceholder = "{spell:SPELLID:SPELLNAME}"
	local defeatLootPresets = {
		["Kill Single Mob +Loot single item"] = "single",
		["Kill Multiple mobs and loot multiple items"] = "count",
		["Kill Mob until looting an item"] = "drop",
	}
	local contributionMacroGroups = {
		{ name = "Kill", options = {
			{ "Single target", "Kill macro" },
			{ "Priority targets", "Priority Kill Macro" },
		} },
		{ name = "Kill and Use Item", options = {
			{ "Single target", "Kill and Use Item Macro" },
			{ "Priority targets", "Priority Kill and Use Item Macro" },
			{ "Kill or Speak", "Kill or Speak and Use Item Macro" },
		} },
		{ name = "Kill or Interact / Speak", options = {
			{ "Interact", "Kill or Interact Macro", secondaryLabel = "Interact" },
			{ "Speak", "Kill or Speak Macro" },
		} },
		{ name = "Interact or Speak (NPC/Object)", optionalObjectName = true, options = {
			{ "Interact with NPC", "Interact Macro" },
			{ "Speak with NPC", "Speak with Target Macro" },
			{ "Speak to Object", "Speak to Unknown Object Macro", alias = "Speak to Object Macro" },
			{ "Speak, then target another NPC", "Speak, then target another NPC" },
		} },
		{ name = "Look At/Near NPC", options = {
			{ "Look At/Near NPC", "Look At/Near NPC" },
			{ "Interact with Object near NPC", "Interact with Object near NPC Macro" },
		} },
		{ name = "Purchase Item", options = {
			{ "Merchant", "Merchant Buy Macro" },
			{ "Merchant with Gossip", "Merchant Buy with Gossip Macro" },
			{ "Auction House", "Auction House Purchase Macro" },
		} },
		{ name = "Use Item", itemTooltip = true, options = {
			{ "Simple Use", "Simple Use Macro" },
			{ "Use on Target", "Use on Target Macro" },
		} },
	}
	local hiddenContributionMacroTemplates = {
		["Target and Speak to Object Macro"] = true,
		["Turn in Quest Macro w/Multi Window"] = true,
	}

	-- Omits the Auction House quantity argument when the current quest objective supplies it.
	local function ContributionPurchaseMacroBody(body, useObjectiveRemaining)
		if not useObjectiveRemaining then return body end
		return (body:gsub("(RQE:SearchPreparePurchaseConfirmAH%(%s*ITEMID)%s*,%s*NUMBER%s*%)", "%1)"))
	end

	-- Groups flyout recipes with matching item tooltips on the active client.
	local function ContributionMacroChoices(templates)
		local available, choices = {}, {}
		for _, template in ipairs(templates) do available[template.name] = template end
		for _, group in ipairs(contributionMacroGroups) do
			local modes, tooltipID = {}, nil
			for _, option in ipairs(group.options) do
				local template = available[option[2]]
				if not template then break end
				local body = template.body
				if group.itemTooltip then body = body:gsub("^#showtooltip\n", "#showtooltip item:ITEMID\n", 1) end
				local id = body:match("^#showtooltip item:([^\n]+)")
				if not id or (tooltipID and id ~= tooltipID) then break end
				local alias = option.alias and available[option.alias]
				if option.alias and (not alias or alias.body:match("^#showtooltip item:([^\n]+)") ~= id) then break end
				tooltipID = id
				modes[#modes + 1] = { label = option[1], template = template, body = body,
					secondaryLabel = option.secondaryLabel }
			end
			if #modes == #group.options then
				choices[#choices + 1] = { name = group.name, body = modes[1].body, modes = modes,
					optionalObjectName = group.optionalObjectName }
				for _, option in ipairs(group.options) do
					available[option[2]] = nil
					if option.alias then available[option.alias] = nil end
				end
			end
		end
		for _, template in ipairs(templates) do
			if available[template.name] and not hiddenContributionMacroTemplates[template.name] then
				choices[#choices + 1] = template
			end
		end
		return choices
	end

	-- Finds the authored count slot, including legacy fixed quantities and placeholders.
	local function DescriptionCountSlot(text)
		return text:match("|cFFffcc33{objectiveRemaining}|r") or text:match("|cFFffcc33##|r")
			or text:match("|cFFffcc33%d+|r") or text:match("##")
	end

	-- Finds the nearby object's slot in a description template or its menu example.
	local function NearbyObjectPlaceholder(text)
		return text:match("{object3d:OBJECTID:OBJECTNAME}") or text:match("{object:OBJECTID:OBJECTNAME}")
			or text:match('"OBJECT"') or "OBJECT"
	end

	-- Removes the leading authoring marker from text shown by the Contribution dropdown.
	local function StripContributionDescriptionMarker(text)
		return (text:gsub("^![ \t]+", "", 1))
	end

	-- Starts speech instructions without a dialogue clause unless the author supplies one.
	local function RemoveDescriptionDialoguePlaceholder(text)
		return (text:gsub(' and select, "XX%."$', ".", 1))
	end

	-- Builds a weaken instruction with an optional count and the chosen action on the same targets.
	local function WeakenWithFollowUp(target, health, action, reference, omitCount)
		local threshold = health and (" to %d%% health"):format(health) or ""
		local countPrefix = omitCount and "" or weakenCountSlot .. " "
		local followUp = "interact with them"
		if action == "item" or action == "spell" then
			local verb = action == "spell" and "cast" or "use"
			followUp = verb .. " " .. reference .. " on them"
		end
		return ("|cFFFF3333WEAKEN|r %s%s%s, then %s at SUBZONE, ZONE."):format(
			countPrefix, target, threshold, followUp)
	end

	-- Shows the default target references supplied by the copy tool in its menu preview.
	local function DescriptionMenuPreview(template)
		local example = template.tooltip or template.text
		if type(example) ~= "string" then return end
		example = StripContributionDescriptionMarker(example)
		local npcName = descriptionTargetDefaults[template.name]
		if npcName then
			local npc = "{npc:NPCID:" .. npcName .. "}"
			return (example:gsub("OBJECT/NPC", npc):gsub("{npc:NPCID:[%u_]+}", npc))
		elseif template.name == "Look/Interact with Object near NPC" then
			return (example:gsub(NearbyObjectPlaceholder(example), "{object3d:OBJECTID:OBJECTNAME}", 1)
				:gsub("{npc:NPCID:NPCTARGET}", "{npc:NPCID:NPCNAME}"))
		elseif template.name == "Speak with NPC" then
			return RemoveDescriptionDialoguePlaceholder(example)
		elseif template.name == "Weaken NPC" then
			local target = example:match("{npc:NPCID:[%u_]+}") or "{npc:NPCID:NPCTARGET}"
			return WeakenWithFollowUp(target, nil, defaultWeakenAction)
		elseif template.name == "Purchase Item from Merchant/Auction House" then
			return (example:gsub("{objectiveRemaining}", "##", 1))
		end
		return example
	end

	-- Opens Contribution tools with the same compact, themed rows and flyouts as the filter menu.
	function RQE:ShowTargetNPCMenu()
		if not ContributionLoaded() or not self.TargetNPCButton then return end
		local menu = GetMenu("TargetNPC")
		if menu:IsShown() then self:CloseQuestFilterMenus(); return end
		self:CloseQuestFilterMenus()
		menu.rootAtCursor = nil
		BuildMenu(menu, {
			{ text = "Contribution", kind = "heading" },
			-- Builds the NPC description-template submenu and its copy actions.
			{ text = "Descriptions", submenu = "TargetNPCDescriptions", build = function()
				local templates = RQE_Contribution and RQE_Contribution.GetStepEditorDescriptionTemplates
					and RQE_Contribution.GetStepEditorDescriptionTemplates() or {}
				local choices, loot = {}, {}
				for _, template in ipairs(templates) do
					local preset = defeatLootPresets[template.name]
					if preset then loot[preset] = template
					else choices[#choices + 1] = template end
				end
				local lootPreset = loot.count and "count" or loot.single and "single" or "drop"
				local firstLoot = loot[lootPreset]
				if firstLoot then
					choices[#choices + 1] = {
						name = "Defeat & Loot", text = firstLoot.text, lootPresets = loot, lootPreset = lootPreset,
					}
				end
				-- Orders templates alphabetically by their case-insensitive display names.
				table.sort(choices, function(left, right) return left.name:lower() < right.name:lower() end)
				local rows = {}
				for _, template in ipairs(choices) do
					local selectedTemplate = template
					rows[#rows + 1] = {
						text = selectedTemplate.name, tooltip = DescriptionMenuPreview(selectedTemplate), previewTooltip = true,
						-- Shows the contribution description copy.
						action = function() self:ShowContributionDescriptionCopy(selectedTemplate) end,
					}
				end
				return rows
			end },
			-- Builds the NPC macro-template submenu and its copy actions.
			{ text = "Macros", submenu = "TargetNPCMacros", build = function()
				local templates = RQE_Contribution and RQE_Contribution.GetStepEditorMacroTemplates
					and RQE_Contribution.GetStepEditorMacroTemplates() or {
						{ name = "Speak with Target Macro", body = "#showtooltip item:5830\n/tar NPCNAME\n/run RQE.SelectMultipleGossipOptions(\"NPCNAME\", 0)\n/tm 0\n/tm ~2", primaryNpcPlaceholder = "NPCNAME" },
					}
				local choices = ContributionMacroChoices(templates)
				choices[#choices + 1] = {
					name = "Cancel Aura",
					body = "#showtooltip item:" .. (RQE.IsRetail and "153541" or "54068") .. "\n/cancelaura SPELLNAME",
				}
				local descriptions = RQE_Contribution and RQE_Contribution.GetStepEditorDescriptionTemplates
					and RQE_Contribution.GetStepEditorDescriptionTemplates() or {}
				for _, description in ipairs(descriptions) do
					if description.name == "Cast Spell on Object/NPC" then
						choices[#choices + 1] = {
							name = description.name, descriptionTemplate = description,
							tooltip = "Generate a macro for a player spell, action bar button, or the Extra Action Button.",
						}
						break
					end
				end
				-- Orders templates alphabetically by their case-insensitive display names.
				table.sort(choices, function(left, right) return left.name:lower() < right.name:lower() end)
				local rows = {}
				for _, template in ipairs(choices) do
					local selectedTemplate = template
					rows[#rows + 1] = {
						text = selectedTemplate.name, tooltip = selectedTemplate.tooltip or selectedTemplate.body, previewTooltip = true,
						-- Opens the matching macro controls directly for spells or the standard macro copy dialog.
						action = function()
							if selectedTemplate.descriptionTemplate then
								return self:ShowContributionDescriptionCopy(selectedTemplate.descriptionTemplate, true)
							end
							self:ShowContributionMacroCopy(selectedTemplate)
						end,
					}
				end
				return rows
			end },
			-- Lists commands that contributors can run directly or copy into chat.
			{ text = "Scripts and Run Cmds", submenu = "TargetNPCScripts", build = function()
				return {
					-- Opens the viewer and GUID reader together so a live object can be previewed or copied.
					{ text = "Object viewer and interaction GUID", action = function()
						self:ShowCopyableReferenceText("Object viewer and interaction GUID",
							"Enter an object ID or open an interaction and click Read GUID.", "", { runCommand = true })
					end },
				}
			end },
			{ kind = "separator" },
			-- Opens the pickup table editor for an NPC or an object.
			{ text = "Copy pickup NPC/object table", action = function()
				self:ShowTargetNPCTableCopy()
			end },
			-- Copies the current target's NPC reference.
			{ text = "Copy target NPC reference", action = function()
				self:ShowTargetNPCCopy()
			end },
			-- Opens the catalog lookup for a standalone picture or model link.
			{ text = "Object Hyperlink", tooltip = "Enter an object ID to copy its 3D model or 2D picture link.",
				action = function()
					self:ShowCopyableReferenceText("Object Hyperlink", "Enter an object ID to look up its catalog name.",
						"", { objectLink = true })
				end },
			-- Opens the standalone object/item hyperlink builder.
			{ text = "Object+Item Hyperlink", tooltip = "{object3ditem:OBJECTID:ITEMID:OBJECTNAME:ITEMNAME}",
				action = function() self:ShowContributionObjectItemCopy() end },
			-- Opens the saved coordinate lookup for an NPC or object by its numeric ID.
			{ text = "Look up NPC/object coordinates", action = function()
				self:ShowQuestEntityLocationLookup()
			end },
			-- Prints the player's continent coordinates for diagnostics.
			{ text = "Copy player locations", action = function()
				RQE.DebugPrintPlayerContinentPosition(nil, "locations")
			end },
			-- Combines the displayed quest's saved location with the player's continent position.
			{ text = "Copy player locations from existing", action = function()
				self:ShowPlayerCoordinatesCopy("locations", true)
			end },
			-- Prints the player's continent coordinates for diagnostics.
			{ text = "Copy player coordinate hotspots", action = function()
				RQE.DebugPrintPlayerContinentPosition(nil, "coordinateHotspots")
			end },
			-- Combines the displayed step's saved coordinates with the player's continent position.
			{ text = "Copy player coordinate hotspots for existing entry", action = function()
				self:ShowPlayerCoordinatesCopy("coordinateHotspots", true)
			end },
			-- Opens one authoring frame for location, pickup NPC, and turn-in hotspot snippets.
			{ text = "Copy quest location, pickup, and turn-in", action = function()
				self:ShowCombinedContributionCopy()
			end },
			-- Shows the player zone copy.
			{ text = "Copy subzone and zone", action = function()
				self:ShowPlayerZoneCopy()
			end },
			-- Opens the standalone copy field for a dynamic objective count or a fixed number.
			{ text = "Copy objective quantity", action = function()
				self:ShowContributionQuantityCopy()
			end },
			-- Opens the item ID field for copying an inventory count and its item link.
			{ text = "Copy inventory count", action = function()
				self:ShowContributionInventoryCountCopy()
			end },
		})
		ShowMenu(menu, self.TargetNPCButton)
	end



--------------------------------------------------
-- #6. 🖱️ Styled Quest Context Menus
--------------------------------------------------

	-------------------------------------------------------
	-- #6a. Context Item Cleanup & Shared Registries
	-------------------------------------------------------

	-- The right-click menus keep their client-specific callbacks and conditions.
	-- This small description adapter only turns them into the same rows and
	-- flyouts used by the quest filter. Contribution actions are collected into
	-- one flyout while Open Sandbox remains a root action.
	local function CleanContextItems(items)
		local clean = {}
		for _, item in ipairs(items) do
			if item.kind ~= "separator" then
				clean[#clean + 1] = item
			elseif #clean > 0 and clean[#clean].kind ~= "separator" then
				clean[#clean + 1] = item
			end
		end
		if clean[#clean] and clean[#clean].kind == "separator" then
			table.remove(clean)
		end
		return clean
	end

	local questContextActionKeys, questContextActions = {}, {}

	-------------------------------------------------------
	-- #6b. Scenario Card Preview Choices
	-------------------------------------------------------

	local scenarioCardTestChoices = {
		{ "Follower Dungeon", "follower" },
		{ "Normal Dungeon", "normal" },
		{ "Heroic Dungeon", "heroic" },
		{ "Mythic-0 Dungeon", "mythic" },
		{ "Torghast", "torghast" },
		{ "Timed Scenario", "timed" },
		{ "Delves", "delve" },
	}

	-- Builds the Contribution scenario-preview submenu and marks the selected sample.
	local function BuildScenarioCardTestChoices()
		local items = {}
		for _, choice in ipairs(scenarioCardTestChoices) do
			local label, kind = choice[1], choice[2]
			items[#items + 1] = { text = label, checked = RQE.ScenarioCardTestKind == kind,
				-- Selects which scenario-card type the preview displays.
				action = function() RQE:SetScenarioCardTestKind(kind) end }
		end
		return items
	end

	-------------------------------------------------------
	-- #6c. Context Action Registration
	-------------------------------------------------------

	-- Registers or replaces a keyed companion action provider for quest context menus.
	function RQE:RegisterQuestContextAction(key, provider)
		if type(key) ~= "string" or key == "" or type(provider) ~= "function" then return false end
		if not questContextActionKeys[key] then
			questContextActionKeys[key] = #questContextActions + 1
			questContextActions[#questContextActions + 1] = { key = key, provider = provider }
		else
			questContextActions[questContextActionKeys[key]].provider = provider
		end
		return true
	end

	-------------------------------------------------------
	-- #6d. Context Menu Assembly & Display
	-------------------------------------------------------

	-- Adapts a client-built quest context description into the shared themed flyout menu.
	function RQE:ShowStyledContextMenu(builder)
		local raw = {}
		local description = {}
		-- Converts context button requests and separator rows into the shared intermediate item list.
		local function AddButton(text, callback, contribution)
			local item
			if type(text) == "string" and text:match("^|cff[%x]+%-+|r$") then
				item = { kind = "separator" }
			else
				item = { text = text, action = callback, contribution = contribution }
			end
			raw[#raw + 1] = item
			return item
		end
		-- Adds a standard client action to the shared quest context menu.
		function description:CreateButton(text, callback)
			return AddButton(text, callback, false)
		end
		-- Adds an action that will be grouped inside the Contribution flyout.
		function description:CreateContributionButton(text, callback)
			return AddButton(text, callback, true)
		end
		-- Appends valid actions returned by registered companion providers for the selected quest.
		function description:AppendQuestContextActions(questID)
			questID = tonumber(questID)
			if not questID then return end
			for _, registration in ipairs(questContextActions) do
				local ok, text, callback = pcall(registration.provider, questID)
				if ok and type(text) == "string" and text ~= "" and type(callback) == "function" then
					AddButton(text, callback, false)
				end
			end
		end
		builder(UIParent, description)
		for index, item in ipairs(raw) do
			if item.kind == "separator" then
				local before, after = index - 1, index + 1
				while raw[before] and raw[before].kind == "separator" do before = before - 1 end
				while raw[after] and raw[after].kind == "separator" do after = after + 1 end
				item.contribution = raw[before] and raw[before].contribution
					and raw[after] and raw[after].contribution or false
			end
		end

		local root, contribution = {}, {}
		-- Builds the Contribution flyout, including optional scenario-card preview controls.
		local function BuildContextContribution()
			local items = CleanContextItems(contribution)
			if ContributionLoaded() and RQE.IsRetail and RQE.SetScenarioCardTestEnabled then
				if #items > 0 then items[#items + 1] = { kind = "separator" } end
				local enabled = RQE:IsScenarioCardTestEnabled()
				items[#items + 1] = { text = "Test Scenario Cards", checked = enabled, keepOpen = true,
					tooltip = "Show sample scenario cards in the tracker using the selected theme and card style.",
					-- Enables or disables the scenario-card preview mode.
					action = function() RQE:SetScenarioCardTestEnabled(not enabled) end }
				if enabled then
					items[#items + 1] = { text = "Choose card to preview", submenu = "ScenarioCardTest",
						build = BuildScenarioCardTestChoices }
				end
			end
			return items
		end
		local contributionInserted = false
		for _, item in ipairs(raw) do
			if item.contribution then
				contribution[#contribution + 1] = item
				if not contributionInserted then
					root[#root + 1] = { text = "Contribution", submenu = "ContextContribution",
						build = BuildContextContribution }
					contributionInserted = true
				end
			else
				root[#root + 1] = item
			end
		end
		if not contributionInserted and ContributionLoaded() and RQE.IsRetail then
			root[#root + 1] = { text = "Contribution", submenu = "ContextContribution",
				build = BuildContextContribution }
		end
		for index, item in ipairs(root) do
			if item.text == "Open Sandbox" then
				table.remove(root, index)
				table.insert(root, 1, item)
				break
			end
		end

		self:CloseQuestFilterMenus()
		local menu = GetMenu("Context")
		menu.rootAtCursor = true
		BuildMenu(menu, CleanContextItems(root))
		local anchor = self.ContextMenuCursorAnchor
		if not anchor then
			anchor = CreateFrame("Frame", nil, UIParent)
			anchor:SetSize(1, 1)
			self.ContextMenuCursorAnchor = anchor
		end
		local x, y = GetCursorPosition()
		local scale = UIParent:GetEffectiveScale()
		anchor:ClearAllPoints()
		anchor:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", x / scale, y / scale)
		ShowMenu(menu, anchor)
	end



--------------------------------------------------
-- #7. 🔗 Quest Reference Links
--------------------------------------------------

	-------------------------------------------------------
	-- #7a. Reference Text & URL Helpers
	-------------------------------------------------------

	-- Reusable, movable copy dialog. SetFocus precedes HighlightText, and the
	-- deferred pass runs after the context menu has released keyboard focus.
	local function SelectReferenceText(frame)
		if not frame:IsShown() then return end
		local state = frame.descriptionState
		if state and state.castSpellMacroOnly then
			local box = frame.descriptionFlyout.matchingMacroCopy
			if box:IsShown() then
				box:SetFocus()
				box:SetCursorPosition(0)
				box:HighlightText()
			elseif state.spellName and state.castSpellSource == "actionBar" then
				frame.descriptionFlyout.inputs.castSpellActionButton:SetFocus()
			else
				frame.macroIDInput:SetFocus()
			end
			return
		end
		if frame.objectLink and frame.copyValue == "" then
			frame.objectLinkControls.input:SetFocus()
			return
		end
		if frame.runCommand and frame.copyValue == "" then
			frame.commandControls.input:SetFocus()
			return
		end
		if frame.descriptionState and frame.descriptionState.inventoryCount and frame.copyValue == "" then
			frame.macroIDInput:SetFocus()
			return
		end
		frame.editBox:SetFocus()
		frame.editBox:SetCursorPosition(0)
		frame.editBox:HighlightText()
	end

	-- Defers URL focus and full-text selection until menu focus has been released.
	local function QueueReferenceSelection(frame)
		-- Selects the reference text.
		After(0, function() SelectReferenceText(frame) end)
	end

	-- Resolves a quest title from the client API, quest log, or RQE database.
	local function ReferenceTitle(id)
		local title = RQE.API.GetTitleForQuestID(id)
		if type(title) == "string" and title ~= "" then return title end
		for _, info in ipairs(QuestLogEntries()) do if info.questID == id then return info.title end end
		local data = RQE.getQuestData and RQE.getQuestData(id)
		return data and data.title
	end

	-- Returns the best available title for a numeric quest ID.
	function RQE:GetQuestReferenceTitle(questID)
		questID = tonumber(questID)
		return questID and ReferenceTitle(questID) or nil
	end

	-- Percent-encodes text for safe use in an external quest-search query string.
	local function EncodeQuery(text)
		-- Percent-encodes a character for use in a URL query.
		return text:gsub("[^A-Za-z0-9%-%_%.~]", function(char) return string.format("%%%02X", string.byte(char)) end)
	end

	-------------------------------------------------------
	-- #7b. Copyable Reference Dialog
	-------------------------------------------------------

	-- Keeps source text intact and escapes display pipes so copying preserves literal WoW formatting codes.
	local function SetReferenceCopyValue(frame, value)
		frame.copyValue = value
		frame.copyDisplayValue = value:gsub("|", "||")
		frame.editBox:SetText(frame.copyDisplayValue)
	end

	-- Resolves a localized item name through Contribution, or reads the client cache when only RQE is available.
	local function RequestContributionItemName(id, callback)
		if RQE_Contribution and RQE_Contribution.GetItemName then
			RQE_Contribution:GetItemName(id, callback)
		else
			local name = ClientCall("C_Item.GetItemNameByID", id) or ClientCall("GetItemInfo", id)
			callback(id, name)
		end
	end

	local itemUnavailable = "Item name unavailable. Enter ID:Item Name or press Update to retry."

	-- Fills an editable object title from the catalog or item until the author supplies a name.
	local function UpdateContributionObjectName(state, idInput, nameInput, itemName, editedName)
		if editedName then state.manualObjectName = nameInput:GetText():find("%S") ~= nil end
		if state.manualObjectName then return end
		local title = RQE.API.GetDefaultObjectTitle(itemName, idInput:GetText())
		if nameInput:GetText() ~= title then nameInput:SetText(title) end
		if editedName and title ~= "" then nameInput:HighlightText() end
	end

	-- Keeps the ground object's editable draft and the last valid ID used in the copy text correctly named.
	local function UpdateGroundObjectTitle(frame, state)
		if not state.hasObjectItemOption or state.manualObjectName then return end
		state.objectName = RQE.API.GetDefaultObjectTitle(state.itemName, state.objectID)
		UpdateContributionObjectName(state, frame.descriptionObjectIDInput, frame.descriptionObjectNameInput, state.itemName)
	end

	-- Resolves the latest item ID for descriptions, named macros and inventory snippets without interrupting typing.
	local function UpdateContributionNamedItem(frame, submit)
		local state = frame.descriptionState or frame.macroState
		local id, suppliedName, input = RQE.API.ReadAuthoringItemID(frame.macroIDInput:GetText())
		if id and state.itemID == id and state.suppliedName == suppliedName then
			if state.itemName then
				if submit then SelectReferenceText(frame) end
				return
			end
			if state.loading and (state.requestStarted or not submit) then
				if submit then SelectReferenceText(frame) end
				state.selectOnLoad = submit or state.selectOnLoad
				return
			end
		end

		state.lookupSerial = (state.lookupSerial or 0) + 1
		state.itemID, state.itemName, state.suppliedName = id, nil, suppliedName
		UpdateGroundObjectTitle(frame, state)
		state.loading, state.requestStarted, state.selectOnLoad = id ~= nil, false, submit
		state.needsItemName = input ~= ""
		state.itemLookupStatus = nil
		-- Rebuild the active tool using its current target, quantity and preview selection.
		local function refresh()
			if frame.descriptionState == state then RQE:RefreshContributionDescriptionCopy(frame, true)
			else RQE:RefreshContributionMacroCopy(frame, true) end
		end
		if not id then
			state.itemLookupStatus = input ~= "" and "Enter a valid positive item ID." or nil
			frame.macroStatus:SetText(state.itemLookupStatus or "Enter an item ID.")
			refresh()
			return
		end
		state.itemLookupStatus = "Loading item name..."
		refresh()
		if submit then SelectReferenceText(frame) end
		local serial = state.lookupSerial
		-- Ignore previously typed IDs and requests from a closed or repurposed dialog.
		local function isCurrent()
			return (frame.descriptionState == state or frame.macroState == state)
				and state.lookupSerial == serial and frame:IsShown()
		end
		-- Apply a resolved or author-supplied label to this item and its automatically named ground object.
		local function applyName(resolvedID, name)
			if not isCurrent() or id ~= resolvedID then return end
			state.loading = false
			if type(name) ~= "string" or not name:find("%S") or name:find("[{}\r\n]") then
				state.itemLookupStatus = itemUnavailable
				frame.macroStatus:SetText(itemUnavailable)
				if frame.descriptionState == state and state.showMatchingMacro then refresh() end
				return
			end
			state.itemLookupStatus, state.itemName = nil, name
			UpdateGroundObjectTitle(frame, state)
			frame.macroStatus:SetText(state.inventoryCount and "" or ("Updated item: " .. name))
			refresh()
			if state.inventoryCount and state.selectOnLoad then SelectReferenceText(frame)
			elseif frame.editBox:HasFocus() then frame.editBox:HighlightText() end
		end
		if suppliedName then return applyName(id, suppliedName) end
		-- Looks up only the latest ID once typing settles or the player submits it.
		local function requestName()
			if not isCurrent() then return end
			state.requestStarted = true
			RequestContributionItemName(id, applyName)
		end
		if submit then requestName() else After(0.25, requestName) end
	end

	-- Adds the three editable hyperlink fields and their single Update button to the shared copy dialog.
	local function CreateObjectItemCopyControls(frame)
		frame.objectItemInputs, frame.objectItemRows = {}, {}
		local fields = { "itemID", "objectID", "objectName" }
		for index, field in ipairs(fields) do
			local row = CreateFrame("Frame", nil, frame.macroControls)
			row:SetHeight(26)
			local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetSize(90, 22)
			label:SetPoint("LEFT", row, "LEFT", 0, 0)
			label:SetText(field)
			local input = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
			input:SetSize(field == "objectName" and 350 or 120, 22)
			input:SetPoint("LEFT", label, "RIGHT", 8, 0)
			input:SetAutoFocus(false)
			input:SetMaxLetters(field == "objectID" and 64 or 255)
			-- Updates suggested names as the author types and keeps edits in the draft until Update or Enter.
			input:SetScript("OnTextChanged", function(box, userInput)
				local state = frame.objectItemState
				if not userInput or not state then return end
				state.editSerial = state.editSerial + 1
				if field == "itemID" then
					RQE:LookupContributionObjectItem(frame)
				else
					local inputs = frame.objectItemInputs
					UpdateContributionObjectName(state, inputs.objectID, inputs.objectName, state.itemName, field == "objectName")
				end
			end)
			-- Applies all current fields and selects the resulting hyperlink for copying.
			input:SetScript("OnEnterPressed", function() RQE:UpdateContributionObjectItemCopy(frame) end)
			-- Closes the hyperlink popup when Escape is pressed in an input field.
			input:SetScript("OnEscapePressed", function() frame:Hide() end)
			-- Cycles through the authoring fields without changing their contents.
			input:SetScript("OnTabPressed", function(box)
				box:ClearFocus()
				local nextInput = frame.objectItemInputs[fields[index % #fields + 1]]
				nextInput:SetFocus()
				nextInput:HighlightText()
			end)
			frame.objectItemInputs[field], frame.objectItemRows[field] = input, row
			if RQE.UI then RQE.UI:StyleSearchBox(input) end
			input:SetTextInsets(12, 10, 0, 0)
		end
		frame.objectItemUpdateButton = CreateFrame("Button", nil, frame.objectItemRows.itemID, "UIPanelButtonTemplate")
		frame.objectItemUpdateButton:SetSize(150, 24)
		frame.objectItemUpdateButton:SetPoint("LEFT", frame.objectItemInputs.itemID, "RIGHT", 14, 0)
		frame.objectItemUpdateButton.label = frame.objectItemUpdateButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		frame.objectItemUpdateButton.label:SetPoint("CENTER")
		frame.objectItemUpdateButton.label:SetText("Update")
		-- Rebuilds the copyable hyperlink from the current item and object fields.
		frame.objectItemUpdateButton:SetScript("OnClick", function() RQE:UpdateContributionObjectItemCopy(frame) end)
		if RQE.UI then RQE.UI:StyleTextButton(frame.objectItemUpdateButton) end
	end

	local descriptionTargetChoices = {
		{ "npc", "NPC" },
		{ "npcOrAddon", "NPC or RQE addon", true },
		{ "addon", "RQE addon", true },
		{ "object", "Object (2D)" },
		{ "object3d", "Object (3D)" },
	}

	-- Returns whether the target choice uses the NPC draft and the current in-game target.
	local function IsDescriptionNPCMode(mode)
		return mode == "npc" or mode == "npcOrAddon"
	end

	-- Adds exclusive target choices and the editable ID and name shared by their descriptions.
	local function CreateDescriptionTargetControls(frame)
		local row = CreateFrame("Frame", nil, frame.macroControls)
		row:SetHeight(26)
		frame.descriptionTargetModeRow, frame.descriptionTargetModes = row, {}
		for _, choice in ipairs(descriptionTargetChoices) do
			local mode = choice[1]
			local check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
			check:SetSize(24, 24)
			local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetPoint("LEFT", check, "RIGHT", 3, 0)
			label:SetText(choice[2])
			check.caption = label
			check.turnInOnly = choice[3]
			-- Selects one target kind and shows the fields saved for it.
			check:SetScript("OnClick", function() RQE:SetContributionDescriptionTargetMode(frame, mode) end)
			frame.descriptionTargetModes[mode] = check
		end
		for _, field in ipairs({ "ID", "Name" }) do
			local fieldRow = CreateFrame("Frame", nil, frame.macroControls)
			fieldRow:SetHeight(26)
			local label = fieldRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetSize(90, 22)
			label:SetPoint("LEFT", fieldRow, "LEFT", 0, 0)
			local input = CreateFrame("EditBox", nil, fieldRow, "InputBoxTemplate")
			input:SetPoint("LEFT", label, "RIGHT", 8, 0)
			input:SetSize(field == "ID" and 120 or 350, 22)
			input:SetMaxLetters(field == "ID" and 64 or 255)
			input:SetAutoFocus(false)
			-- Fills object titles and updates the selected target link as the author edits either field.
			input:SetScript("OnTextChanged", function(_, userInput)
				local state = frame.descriptionState
				if not userInput or not state or not state.targetMode or state.targetMode == "addon" then return end
				if not IsDescriptionNPCMode(state.targetMode) then
					UpdateContributionObjectName(state.objectDraft, frame.descriptionTargetIDInput,
						frame.descriptionTargetNameInput, nil, field == "Name")
				end
				RQE:UpdateContributionDescriptionTarget(frame, true)
			end)
			-- Selects the finished description for copying after the player submits either field.
			input:SetScript("OnEnterPressed", function() RQE:UpdateContributionDescriptionTarget(frame) end)
			-- Transfers focus between the target's ID and name.
			input:SetScript("OnTabPressed", function(box)
				box:ClearFocus()
				local nextBox = field == "ID" and frame.descriptionTargetNameInput or frame.descriptionTargetIDInput
				nextBox:SetFocus()
				nextBox:HighlightText()
			end)
			-- Returns focus to the copyable description when Escape is pressed.
			input:SetScript("OnEscapePressed", function(box) box:ClearFocus(); SelectReferenceText(frame) end)
			if RQE.UI then RQE.UI:StyleSearchBox(input) end
			input:SetTextInsets(12, 10, 0, 0)
			frame["descriptionTarget" .. field .. "Row"] = fieldRow
			frame["descriptionTarget" .. field .. "Label"] = label
			frame["descriptionTarget" .. field .. "Input"] = input
		end
	end

	-- Places the target choices and shows the inputs used by the selected choice.
	local function ShowDescriptionTargetFields(frame)
		local state = frame.descriptionState
		local isNPC = IsDescriptionNPCMode(state.targetMode)
		local turnIn = state.descriptionTemplateName == "Turn In Quest"
		local row = frame.descriptionTargetModeRow
		local width = math.max(1, frame:GetWidth() - 64)
		local x, y = 0, 0
		for _, choice in ipairs(descriptionTargetChoices) do
			local mode = choice[1]
			local check = frame.descriptionTargetModes[mode]
			local visible = turnIn or not check.turnInOnly
			check:SetShown(visible)
			check.caption:SetShown(visible)
			check:SetChecked(mode == state.targetMode)
			if visible then
				local choiceWidth = turnIn and (27 + check.caption:GetStringWidth()) or 132
				if turnIn and x > 0 and x + choiceWidth > width then x, y = 0, y - 28 end
				check:ClearAllPoints()
				check:SetPoint("TOPLEFT", row, "TOPLEFT", x, y)
				x = x + choiceWidth + (turnIn and 14 or 0)
			end
		end
		row:SetHeight(26 - y)
		local hasTargetFields = state.targetMode ~= "addon"
		frame.descriptionTargetIDRow:SetShown(hasTargetFields)
		frame.descriptionTargetNameRow:SetShown(hasTargetFields)
		frame.macroNPCRow:SetShown(isNPC)
		frame.macroNPCprimary:SetShown(isNPC)
		if not hasTargetFields then
			frame.descriptionTargetIDInput:ClearFocus()
			frame.descriptionTargetNameInput:ClearFocus()
			return
		end
		local draft = isNPC and state.npcDraft or state.objectDraft
		frame.descriptionTargetIDLabel:SetText(isNPC and "NPC ID" or "Object ID")
		frame.descriptionTargetNameLabel:SetText(isNPC and "NPC name" or "Object name")
		frame.descriptionTargetIDInput:SetText(draft.id)
		frame.descriptionTargetNameInput:SetText(draft.name)
	end

	-- Accepts positive decimal object IDs that fit the client's unsigned 32-bit field.
	local function ReadContributionObjectID(input)
		local digits = input:match("^%s*(%d+)%s*$")
		local id = tonumber(digits)
		if id and id > 0 and id <= 4294967295 then return id end
	end

	-- Builds a standalone quest tag using the catalog name for the current game edition.
	local function BuildContributionObjectLink(id, viewer)
		local name = RQE.API.GetDefaultObjectTitle(nil, id, true)
		if name == "" or name:find("[|%c]") then return end
		local tag = viewer == "Object3D" and "object3d" or "object"
		return "{" .. tag .. ":" .. id .. ":" .. name .. "}"
	end

	-- Adds the exclusive 3D model and 2D picture choices used by the object copy tools.
	local function CreateObjectViewerChoices(controls, onSelect)
		local choices = {}
		for index, choice in ipairs({ { "Object3D", "3D model" }, { "Object", "2D picture" } }) do
			local viewer = choice[1]
			local check = CreateFrame("CheckButton", nil, controls, "UICheckButtonTemplate")
			check:SetPoint("TOPLEFT", (index - 1) * 125, -32)
			check:SetSize(24, 24)
			local caption = controls:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			caption:SetPoint("LEFT", check, "RIGHT", 3, 0)
			caption:SetText(choice[2])
			choices[viewer] = check
			-- Applies the chosen viewer and selects the updated copy text.
			check:SetScript("OnClick", function() onSelect(viewer) end)
		end
		return choices
	end

	-- Creates the standalone object ID input, viewer choices, and lookup feedback.
	local function CreateObjectLinkControls(frame)
		local controls = CreateFrame("Frame", nil, frame)
		controls:SetPoint("TOPLEFT", frame.editBox, "BOTTOMLEFT", 0, -10)
		controls:SetPoint("TOPRIGHT", frame.editBox, "BOTTOMRIGHT", 0, -10)
		controls:SetHeight(82)
		local label = controls:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		label:SetPoint("TOPLEFT", 0, -5)
		label:SetText("Object ID")
		local input = CreateFrame("EditBox", nil, controls, "InputBoxTemplate")
		input:SetPoint("TOPLEFT", 76, 0)
		input:SetSize(120, 24)
		input:SetAutoFocus(false)
		controls.input = input
		local button = CreateFrame("Button", nil, controls, "UIPanelButtonTemplate")
		button:SetPoint("LEFT", input, "RIGHT", 14, 0)
		button:SetSize(96, 24)
		button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		button.label:SetPoint("CENTER")
		button.label:SetText("Update")
		local status = controls:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		status:SetPoint("TOPLEFT", 0, -62)
		status:SetPoint("TOPRIGHT", 0, -62)
		status:SetJustifyH("LEFT")
		if RQE.UI then
			RQE.UI:StyleSearchBox(input)
			RQE.UI:StyleTextButton(button)
		end
		input:SetTextInsets(12, 10, 0, 0)

		-- Refreshes the tag for the draft ID and only moves keyboard focus on submission.
		local function updateLink(selectResult)
			local draft = input:GetText()
			local id = ReadContributionObjectID(draft)
			local value = id and BuildContributionObjectLink(id, controls.viewer)
			SetReferenceCopyValue(frame, value or "")
			local message = ""
			if id and not value then
				message = "No usable catalog name was found for this object ID."
			elseif not id and draft:find("%S") then
				message = "Enter a positive whole-number object ID."
			end
			status:SetText(message)
			if selectResult then SelectReferenceText(frame) end
		end

		-- Checks only the selected viewer and updates the currently entered object's link.
		local function selectFormat(viewer, selectResult)
			controls.viewer = viewer
			for key, check in pairs(controls.choices) do check:SetChecked(key == viewer) end
			updateLink(selectResult)
		end
		-- Selects the new link for copying when the preview choice changes.
		controls.choices = CreateObjectViewerChoices(controls, function(viewer) selectFormat(viewer, true) end)
		-- Looks up the draft ID as the player types without interrupting their input.
		input:SetScript("OnTextChanged", function(_, userInput)
			if userInput then updateLink(false) end
		end)
		-- Highlights the generated tag after the player submits the object ID.
		input:SetScript("OnEnterPressed", function() updateLink(true) end)
		-- Highlights the generated tag after the player clicks Update.
		button:SetScript("OnClick", function() updateLink(true) end)
		-- Closes the dialog while the object ID field has focus.
		input:SetScript("OnEscapePressed", function() frame:Hide() end)
		-- Starts each new object link with a blank ID and the 3D model selected.
		function controls:Reset()
			input:SetText("")
			selectFormat("Object3D", false)
		end
		return controls
	end

	-- Creates the viewer, interaction reader, and copyable object reference in a single command panel.
	local function CreateRunCommandControls(frame)
		local controls = CreateFrame("Frame", nil, frame)
		controls:SetPoint("TOPLEFT", frame.editBox, "BOTTOMLEFT", 0, -10)
		controls:SetPoint("TOPRIGHT", frame.editBox, "BOTTOMRIGHT", 0, -10)
		controls:SetHeight(152)

		-- Builds a labeled field and keeps generated results intact for copying.
		local function createField(title, top, rightInset, copyOnly)
			local label = controls:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetPoint("TOPLEFT", 0, top - 5)
			label:SetText(title)
			local box = CreateFrame("EditBox", nil, controls, "InputBoxTemplate")
			box:SetPoint("TOPLEFT", 76, top)
			box:SetPoint("TOPRIGHT", -rightInset, top)
			box:SetHeight(24)
			box:SetAutoFocus(false)
			if RQE.UI then RQE.UI:StyleSearchBox(box) end
			box:SetTextInsets(10, 8, 0, 0)
			-- Closes the command dialog from any of its fields.
			box:SetScript("OnEscapePressed", function() frame:Hide() end)
			if copyOnly then
				-- Restores the generated text after an attempted edit.
				box:SetScript("OnTextChanged", function(field, userInput)
					if userInput then field:SetText(field.copyValue); field:HighlightText() end
				end)
				-- Selects the complete field even if it already has keyboard focus.
				box:SetScript("OnMouseUp", function(field) field:SetFocus(); field:HighlightText() end)
			end
			return box
		end

		-- Places a themed action button beside the corresponding field.
		local function createButton(title, top)
			local button = CreateFrame("Button", nil, controls, "UIPanelButtonTemplate")
			button:SetPoint("TOPRIGHT", 0, top)
			button:SetSize(96, 24)
			button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			button.label:SetPoint("CENTER")
			button.label:SetText(title)
			if RQE.UI then RQE.UI:StyleTextButton(button) end
			return button
		end

		-- Stores a generated value and displays it without changing the player's current input focus.
		local function setField(box, value)
			box.copyValue = value
			box:SetText(value)
			box:SetCursorPosition(0)
		end
		controls.input = createField("Object ID", 0, 108, false)
		controls.viewButton = createButton("View", 0)
		controls.reference = createField("Reference", -64, 0, true)
		controls.dumpCommand = createField("Command", -96, 108, true)
		setField(controls.dumpCommand, '/dump UnitGUID("npc")')
		controls.readButton = createButton("Read GUID", -96)
		controls.guidResult = createField("Full GUID", -128, 0, true)

		-- Updates the viewer command and the quest reference whenever the ID or preview format changes.
		local function updateObjectCommand()
			local id = ReadContributionObjectID(controls.input:GetText())
			controls.viewButton:SetEnabled(id ~= nil)
			SetReferenceCopyValue(frame, id and ("/run RQE." .. controls.viewer .. "(" .. id .. ")") or "")
			setField(controls.reference, id and (BuildContributionObjectLink(id, controls.viewer) or tostring(id)) or "")
		end

		-- Checks the selected format and rebuilds the command and reference for that viewer.
		local function selectFormat(viewer)
			controls.viewer = viewer
			for key, check in pairs(controls.choices) do check:SetChecked(key == viewer) end
			updateObjectCommand()
		end
		-- Changes the preview format and selects the updated command for copying.
		controls.choices = CreateObjectViewerChoices(controls, function(viewer)
			selectFormat(viewer)
			SelectReferenceText(frame)
		end)
		-- Retains manually typed IDs as the fallback when a later interaction has no readable object.
		controls.input:SetScript("OnTextChanged", function(box, userInput)
			if userInput then controls.manualID = box:GetText(); updateObjectCommand() end
		end)
		-- Selects the current viewer command when the player submits an ID.
		controls.input:SetScript("OnEnterPressed", function() SelectReferenceText(frame) end)
		-- Calls the chosen viewer directly without requiring an active quest.
		controls.viewButton:SetScript("OnClick", function()
			local id = ReadContributionObjectID(controls.input:GetText())
			if id then RQE[controls.viewer](id) end
		end)
		-- Reads the open interaction and uses field six of a GameObject GUID as its object entry ID.
		controls.readButton:SetScript("OnClick", function()
			local ok, guid = pcall(UnitGUID, "npc")
			local result, id
			if not ok or (issecretvalue and issecretvalue(guid)) then
				result = "Unavailable"
			elseif type(guid) == "string" then
				result = guid
				local entry = guid:match("^GameObject%-%d+%-%d+%-%d+%-%d+%-(%d+)%-%x+$")
				if entry then id = ReadContributionObjectID(entry) end
			else
				result = "nil"
			end
			setField(controls.guidResult, result)
			controls.input:SetText(id and tostring(id) or controls.manualID)
			updateObjectCommand()
			local selected = id and controls.reference or controls.guidResult
			selected:SetFocus()
			selected:HighlightText()
		end)
		-- Discards prior command drafts and starts a new viewer session in 3D.
		function controls:Reset()
			self.manualID = ""
			self.input:SetText("")
			setField(self.guidResult, "")
			selectFormat("Object3D")
		end
		return controls
	end

	-- Updates the wrapped preview with the readable names and authored colors from the description.
	local function SetDescriptionFlyoutPreview(frame, body)
		local ui = frame.descriptionFlyout
		local state = frame.descriptionState
		if not ui or not state or not state.flyout or state.castSpellMacroOnly then return end
		local text = body or "Finish the fields to preview the description."
		text = text:gsub("{coords:([^;}]+)[^}]*}", "[%1]")
			:gsub("{object3?d?item:[^:}]+:[^:}]+:[^:}]+:([^}]+)}", "[%1]")
			:gsub("{npc:[^:}]+:([^}]+)}", "[%1]")
			:gsub("{item:[^:}]+:([^}]+)}", "[%1]")
			:gsub("{spell:[^:}]+:([^}]+)}", "[%1]")
			:gsub("{object3?d?:[^:}]+:([^}]+)}", "[%1]")
			:gsub("{objectiveRemaining}", "[objective remaining]")
		ui.previewContent:SetWidth(math.max(1, frame:GetWidth() - 64))
		if ui.previewText:GetText() ~= text then
			ui.previewText:SetText(text)
			ui.preview:SetVerticalScroll(0)
		end
		ui.previewContent:SetHeight(math.max(ui.preview:GetHeight(), ui.previewText:GetStringHeight() + 8))
	end

	-- Fits a label inside the visible part of the wide button artwork, including side padding.
	local function FitDescriptionButtonWidth(button, defaultWidth, fitLabel)
		local width = defaultWidth
		if fitLabel then
			-- Allow for the transparent margins and beveled corners in the built-in artwork.
			width = math.max(width, math.ceil((button.label:GetStringWidth() + 16) / 0.60))
		end
		button:SetWidth(width)
	end

	-- Creates a wrapped, scrollable preview above the copy field.
	local function CreateReferencePreview(frame, height, parent)
		local preview = CreateFrame("ScrollFrame", nil, parent or frame)
		preview:SetPoint("TOPLEFT", frame.questTitle, "BOTTOMLEFT", 3, -10)
		preview:SetPoint("TOPRIGHT", frame.questTitle, "BOTTOMRIGHT", 0, -10)
		preview:SetHeight(height)
		preview:EnableMouseWheel(true)
		local content = CreateFrame("Frame", nil, preview)
		preview:SetScrollChild(content)
		local text = content:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
		text:SetPoint("TOPLEFT", 4, -3)
		text:SetPoint("TOPRIGHT", -4, -3)
		text:SetJustifyH("LEFT")
		text:SetWordWrap(true)
		-- Scrolls content that exceeds the visible preview.
		preview:SetScript("OnMouseWheel", function(scroll, delta)
			local range = math.max(0, content:GetHeight() - scroll:GetHeight())
			scroll:SetVerticalScroll(math.max(0, math.min(range, scroll:GetVerticalScroll() - delta * 24)))
		end)
		return preview, content, text
	end

	-- Matches the themed tracker button at 175% of its size.
	local macroPreviewToggleSize = 25 * 1.75
	local macroPreviewLeftInset = macroPreviewToggleSize + 10

	-- Switches between plain commands and the bordered copy field.
	local function SetMacroPreviewCopyEnabled(preview, enabled)
		local box = preview.copyBox
		preview.copyEnabled = enabled == true and (box.copyDisplayValue or "") ~= ""
		preview.commandMeasure:SetShown(not preview.copyEnabled)
		preview.copyBorder:SetShown(preview.copyEnabled)
		box:SetShown(preview.copyEnabled)
		preview.copyToggle.icon:SetAlpha(preview.copyEnabled and 1 or 0.8)
		if not preview.copyEnabled then box:ClearFocus() end
	end

	-- Builds a scrollable command preview with a separate toggle and copy field.
	local function CreateMacroCommandPreview(frame, parent)
		local preview = CreateFrame("Frame", nil, parent or frame)
		preview:SetPoint("TOPLEFT", frame.questTitle, "BOTTOMLEFT", 3, -10)
		preview:SetPoint("TOPRIGHT", frame.questTitle, "BOTTOMRIGHT", 0, -10)
		local scroll, content, measure = CreateReferencePreview(frame, 24, preview)
		scroll:ClearAllPoints()
		scroll:SetPoint("TOPLEFT", preview, "TOPLEFT", macroPreviewLeftInset, 0)
		preview.scrollFrame = scroll
		measure:ClearAllPoints()
		measure:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -6)
		preview.commandMeasure = measure
		local border = CreateFrame("Frame", nil, preview, "BackdropTemplate")
		border:SetAllPoints(scroll)
		border:SetFrameLevel(preview:GetFrameLevel())
		if RQE.UI and RQE.UI.StyleMacroPreviewCopyFrame then RQE.UI:StyleMacroPreviewCopyFrame(border) end
		preview.copyBorder = border
		local box = CreateFrame("EditBox", nil, content)
		box:SetPoint("TOPLEFT", content, "TOPLEFT", 8, -6)
		box:SetFontObject("GameFontHighlight")
		box:SetMultiLine(true)
		box:SetAutoFocus(false)
		box:SetMaxLetters(0)
		box:SetHyperlinksEnabled(false)
		box:EnableMouse(true)
		preview.copyBox = box
		-- Selects the complete command body when the preview receives keyboard focus.
		box:SetScript("OnEditFocusGained", function(edit)
			if preview.copyEnabled then edit:HighlightText() else edit:ClearFocus() end
		end)
		-- Keeps a mouse click ready to copy the complete command body.
		box:SetScript("OnMouseUp", function(edit)
			if not preview.copyEnabled then return end
			if not edit:HasFocus() then edit:SetFocus() end
			edit:HighlightText()
		end)
		-- Restores the generated commands when someone tries to edit the preview.
		box:SetScript("OnTextChanged", function(edit, userInput)
			if userInput and edit:GetText() ~= edit.copyDisplayValue then
				edit:SetText(edit.copyDisplayValue or "")
				edit:HighlightText()
			end
		end)
		-- Closes the contribution dialog from the command preview.
		box:SetScript("OnEscapePressed", function() frame:Hide() end)
		local toggle = CreateFrame("Button", nil, preview)
		toggle:SetSize(macroPreviewToggleSize, macroPreviewToggleSize)
		toggle:SetPoint("TOPLEFT", preview, "TOPLEFT", 3, 0)
		toggle.icon = toggle:CreateTexture(nil, "ARTWORK")
		toggle.icon:SetPoint("CENTER")
		toggle.icon:SetSize(21 * 1.75, 21 * 1.75)
		toggle.icon:SetTexture("Interface\\AddOns\\RQE\\Media\\UI\\Icons\\AzureGold_CopyPreview.tga")
		preview.copyToggle = toggle
		-- Enables copying and selects the current commands on the same click.
		toggle:SetScript("OnClick", function()
			SetMacroPreviewCopyEnabled(preview, not preview.copyEnabled)
			if preview.copyEnabled then box:SetFocus() end
		end)
		-- Explains the action the parchment button will perform.
		toggle:SetScript("OnEnter", function(button)
			GameTooltip:SetOwner(button, "ANCHOR_RIGHT")
			GameTooltip:SetText(preview.copyEnabled and "Disable preview copying" or "Enable preview copying")
			GameTooltip:Show()
		end)
		-- Hides the button tooltip after the pointer leaves.
		toggle:SetScript("OnLeave", function() GameTooltip:Hide() end)
		SetMacroPreviewCopyEnabled(preview, false)
		return preview, content, box
	end

	-- Shows raw macro commands and returns the change in preview height.
	local function SetMacroCommandPreview(frame, preview, content, box, body)
		local previousHeight = preview:GetHeight()
		local oldWidth = math.max(1, frame:GetWidth() - 64)
		local width = math.max(1, oldWidth * 0.835 - macroPreviewLeftInset)
		local textWidth = math.max(1, width - 16)
		local measure = preview.commandMeasure
		local scroll = preview.scrollFrame
		scroll:SetWidth(width)
		content:SetWidth(width)
		box:SetWidth(textWidth)
		measure:SetWidth(textWidth)
		local commands = body and body:gsub("|", "||") or ""
		if box.copyDisplayValue ~= commands then
			box.copyDisplayValue = commands
			box:SetText(commands)
			measure:SetText(commands)
			scroll:SetVerticalScroll(0)
			if box:HasFocus() then box:HighlightText() end
		end
		preview.copyToggle:SetShown(commands ~= "")
		if commands == "" then SetMacroPreviewCopyEnabled(preview, false) end
		local height = math.max(24, measure:GetStringHeight() + 12)
		local visibleHeight = math.min(height, 144)
		scroll:SetHeight(visibleHeight)
		preview:SetHeight(commands ~= "" and math.max(macroPreviewToggleSize, visibleHeight) or visibleHeight)
		content:SetHeight(height)
		box:SetHeight(height - 12)
		return preview:GetHeight() - previousHeight
	end

	-- Fits a database copy field to its explicit and wrapped lines while preserving its original text.
	local function ResizeMacroDatabaseCopy(frame, box, minimumHeight)
		if not box.macroCopyMeasure then
			box.macroCopyMeasure = box:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
			box.macroCopyMeasure:SetWordWrap(true)
			if box.macroCopyMeasure.SetNonSpaceWrap then box.macroCopyMeasure:SetNonSpaceWrap(true) end
			box.macroCopyMeasure:Hide()
		end
		local measure = box.macroCopyMeasure
		local font, size, flags = box:GetFont()
		if font and size then measure:SetFont(font, size, flags) end
		local width = box:GetWidth()
		measure:SetWidth(math.max(1, (width > 0 and width or frame:GetWidth() - 60) - 22))
		local text = box:GetText() or ""
		local textHeight = 0
		for line in (text .. "\n"):gmatch("(.-)\n") do
			measure:SetText(line == "" and " " or line:gsub("\t", "    "))
			textHeight = textHeight + measure:GetStringHeight()
		end
		local height = math.max(24, math.ceil(textHeight + 8))
		box:SetMultiLine(minimumHeight ~= nil or height > 24 or text:find("\n", 1, true) ~= nil)
		box:SetTextInsets(12, 10, 4, 4)
		box:SetHeight(math.max(height, minimumHeight or 0))
	end

	-- Builds the preview and editing rows used exclusively by the Descriptions flyout.
	local function CreateDescriptionFlyoutControls(frame)
		local ui = { rows = {}, choices = {}, inputs = {} }
		ui.container = CreateFrame("Frame", nil, frame.macroControls)
		ui.container:SetAllPoints()
		ui.preview, ui.previewContent, ui.previewText = CreateReferencePreview(frame, 76)

		-- Registers a row that can be placed or hidden when the active choices change.
		local function row(key)
			local control = CreateFrame("Frame", nil, ui.container)
			control:SetHeight(26)
			ui.rows[key] = control
			return control
		end

		-- Adds a labeled choice group with one selected value.
		local function choices(key, labelText, options)
			local control = row(key)
			local heading = control:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
			heading:SetPoint("LEFT", 0, 0)
			heading:SetText(labelText)
			ui.choices[key] = {}
			local previous = heading
			for _, option in ipairs(options) do
				local value, label = option[1], option[2]
				local check = CreateFrame("CheckButton", nil, control, "UICheckButtonTemplate")
				check:SetSize(24, 24)
				check:SetPoint("LEFT", previous, "RIGHT", 8, 0)
				local caption = control:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				caption:SetPoint("LEFT", check, "RIGHT", 2, 0)
				caption:SetText(label)
				check.caption = caption
				ui.choices[key][value], previous = check, caption
				-- Applies the clicked choice and updates the output.
				check:SetScript("OnClick", function() RQE:ChooseContributionDescriptionOption(frame, key, value) end)
			end
			return heading
		end

		-- Adds an optional text field and updates its contribution as the author types.
		local function input(key, labelText, maxLetters, rightInset)
			local control = row(key)
			local label = control:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetPoint("LEFT", 0, 0)
			label:SetText(labelText)
			local box = CreateFrame("EditBox", nil, control, "InputBoxTemplate")
			box:SetPoint("LEFT", control, "LEFT", 96, 0)
			if rightInset then box:SetPoint("RIGHT", control, "RIGHT", -rightInset, 0) end
			box:SetHeight(22)
			box:SetAutoFocus(false)
			box:SetMaxLetters(maxLetters)
			if RQE.UI then RQE.UI:StyleSearchBox(box) end
			box:SetTextInsets(12, 8, 0, 0)
			-- Applies the current input while leaving focus in the field.
			box:SetScript("OnTextChanged", function(edit, userInput)
				if userInput then RQE:UpdateContributionDescriptionDetail(frame, key, edit:GetText()) end
			end)
			-- Selects the copyable description after the author confirms the field.
			box:SetScript("OnEnterPressed", function() SelectReferenceText(frame) end)
			-- Closes the active description dialog from the focused field.
			box:SetScript("OnEscapePressed", function() frame:Hide() end)
			ui.inputs[key] = box
			return control
		end

		choices("loot", "Loot", { { "single", "Loot one" }, { "count", "Collect a quantity" }, { "drop", "Until it drops" } })
		ui.countHeading = choices("count", "Count", { { "remaining", "Objective remaining" }, { "fixed", "Fixed count" } })
		choices("ground", "Preview", { { "item", "Item only" }, { "object", "2D picture" }, { "object3d", "3D model" } })
		choices("purchase", "Buy from", { { "merchant", "Merchant" }, { "auction", "Auction House" } })
		choices("weaken", "Then", { { "interact", "Interact" }, { "item", "Use Item" }, { "spell", "Cast Spell" } })
		choices("castSpellSource", "Ability", {
			{ "player", "Player Spell/Ability" }, { "actionBar", "Action Bar Ability" }, { "extra", "Extra Action Button" },
		})
		choices("castSpellVerb", "Command", { { "cast", "Cast" }, { "use", "Use" } })
		input("castSpellActionButton", "Button number", 8, 290)
		input("dialogue", "Dialogue choice", 255, 0)
		input("health", "Target health %", 3, 290)
		local weakenShiftRow = row("weakenShift")
		ui.weakenShift = CreateFrame("CheckButton", nil, weakenShiftRow, "UICheckButtonTemplate")
		ui.weakenShift:SetSize(24, 24)
		ui.weakenShift:SetPoint("LEFT")
		local weakenShiftLabel = weakenShiftRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		weakenShiftLabel:SetPoint("LEFT", ui.weakenShift, "RIGHT", 4, 0)
		weakenShiftLabel:SetText("Require Shift for follow-up")
		-- Updates both the description and macro when the author requires Shift for the follow-up.
		ui.weakenShift:SetScript("OnClick", function(check)
			RQE:ChooseContributionDescriptionOption(frame, "weakenShift", check:GetChecked() == true)
		end)
		input("followUp", "Follow-up item ID", 255, 0)
		input("note", "Notes / warning", 500, 0)
		local waypointRow = input("waypointTitle", "Waypoint title", 100)
		local clear = CreateFrame("Button", nil, waypointRow, "UIPanelButtonTemplate")
		clear:SetPoint("RIGHT")
		clear:SetSize(60, 24)
		clear.label = clear:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		clear.label:SetPoint("CENTER")
		clear.label:SetText("Clear")
		-- Removes the captured waypoint and keeps its title available for reuse.
		clear:SetScript("OnClick", function() RQE:SetContributionDescriptionWaypoint(frame, false) end)
		local capture = CreateFrame("Button", nil, waypointRow, "UIPanelButtonTemplate")
		capture:SetPoint("RIGHT", clear, "LEFT", -8, 0)
		capture:SetSize(142, 24)
		capture.label = capture:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		capture.label:SetPoint("CENTER")
		capture.label:SetText("Use current position")
		-- Captures a waypoint at the player's current position.
		capture:SetScript("OnClick", function() RQE:SetContributionDescriptionWaypoint(frame, true) end)

		local extras = CreateFrame("CheckButton", nil, row("extras"), "UICheckButtonTemplate")
		extras:SetSize(24, 24)
		extras:SetPoint("LEFT")
		local extrasLabel = ui.rows.extras:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		extrasLabel:SetPoint("LEFT", extras, "RIGHT", 4, 0)
		extrasLabel:SetText("Edit waypoint and notes")
		-- Expands the optional waypoint and note controls.
		extras:SetScript("OnClick", function(check)
			RQE:ChooseContributionDescriptionOption(frame, "extras", check:GetChecked() == true)
		end)
		ui.extras, ui.extrasLabel = extras, extrasLabel

		local matchingToggleRow = row("matchingMacro")
		ui.matchingMacro = CreateFrame("CheckButton", nil, matchingToggleRow, "UICheckButtonTemplate")
		ui.matchingMacro:SetSize(24, 24)
		ui.matchingMacro:SetPoint("LEFT")
		local matchingLabel = matchingToggleRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		matchingLabel:SetPoint("LEFT", ui.matchingMacro, "RIGHT", 4, 0)
		matchingLabel:SetText("Show matching macro")
		-- Expands the copyable macro without changing the description.
		ui.matchingMacro:SetScript("OnClick", function(check)
			RQE:ChooseContributionDescriptionOption(frame, "matchingMacro", check:GetChecked() == true)
		end)
		input("matchingGossip", "Gossip options", 80, 0)
		ui.matchingMacroPreview, ui.matchingMacroPreviewContent, ui.matchingMacroPreviewText =
			CreateMacroCommandPreview(frame, ui.container)
		local matchingOutput = row("matchingMacroOutput")
		local macroCopy = CreateFrame("EditBox", nil, matchingOutput, "InputBoxTemplate")
		macroCopy:SetPoint("LEFT", matchingOutput, "LEFT", 4, 0)
		macroCopy:SetPoint("RIGHT", matchingOutput, "RIGHT", 0, 0)
		macroCopy:SetHeight(24)
		macroCopy:SetAutoFocus(false)
		macroCopy:SetMaxLetters(0)
		-- Selects the generated Lua line when the author focuses the copy field.
		macroCopy:SetScript("OnEditFocusGained", function(box) box:HighlightText() end)
		-- Reselects the generated line after the author clicks anywhere in it.
		macroCopy:SetScript("OnMouseUp", function(box) box:HighlightText() end)
		-- Keeps the generated macro read-only while allowing its text to be selected and copied.
		macroCopy:SetScript("OnTextChanged", function(box, userInput)
			if userInput and box:GetText() ~= box.copyDisplayValue then
				box:SetText(box.copyDisplayValue or "")
				box:HighlightText()
			end
		end)
		-- Closes the reference dialog from the matching macro's copy field.
		macroCopy:SetScript("OnEscapePressed", function() frame:Hide() end)
		local matchingStatus = matchingOutput:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		matchingStatus:SetPoint("LEFT", 4, 0)
		ui.matchingMacroCopy, ui.matchingMacroStatus = macroCopy, matchingStatus
		local matchingHint = row("matchingMacroHint"):CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		matchingHint:SetPoint("LEFT", 4, 0)
		ui.matchingMacroHint = matchingHint
		-- Selects the generated macro when the author confirms the gossip options.
		ui.inputs.matchingGossip:SetScript("OnEnterPressed", function()
			if macroCopy:IsShown() then macroCopy:SetFocus() end
		end)
		if RQE.UI then
			RQE.UI:StyleTextButton(capture)
			RQE.UI:StyleTextButton(clear)
			RQE.UI:StyleSearchBox(macroCopy)
		end
		macroCopy:SetTextInsets(12, 10, 0, 0)
		FitDescriptionButtonWidth(capture, 142, true)
		FitDescriptionButtonWidth(clear, 60, true)
		ui.inputs.waypointTitle:SetPoint("RIGHT", capture, "LEFT", -10, 0)
		return ui
	end

	-- Fits only the controls used by the active description and preserves all current drafts.
	local function LayoutDescriptionFlyout(frame)
		local ui, state = frame.descriptionFlyout, frame.descriptionState
		local macroOnly = state.castSpellMacroOnly
		local offset = 0
		-- Places a visible input row and leaves hidden rows out of the layout.
		local function place(row, visible, height)
			row:SetShown(visible == true)
			if not visible then return end
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", frame.macroControls, "TOPLEFT", 0, -offset)
			row:SetPoint("TOPRIGHT", frame.macroControls, "TOPRIGHT", 0, -offset)
			offset = offset + (height or 30)
		end
		local hasCount = state.quantityPlaceholder ~= nil
		local fixedCount = hasCount and not state.useObjectiveRemaining
		local objectFields = state.hasNearbyObject or state.useObjectItem
		local targetChoice = state.targetMode ~= nil
		frame.descriptionQuantityModeRow:Hide()
		frame.descriptionObjectItemModeRow:Hide()
		frame.macroQuantityRow:SetAlpha(1)
		frame.macroQuantityInput:SetEnabled(fixedCount)
		frame.macroQuantityButton:SetEnabled(fixedCount)
		frame.descriptionObjectIDInput:SetEnabled(objectFields)
		frame.descriptionObjectNameInput:SetEnabled(objectFields)
		frame.descriptionObjectIDRow:SetAlpha(1)
		frame.descriptionObjectNameRow:SetAlpha(1)
		frame.macroControls:Show()
		place(ui.rows.loot, state.lootPresets ~= nil)
		place(ui.rows.purchase, state.purchaseSource ~= nil)
		place(ui.rows.weaken, state.canWeaken)
		place(ui.rows.castSpellSource, state.castSpellSource ~= nil)
		place(ui.rows.castSpellVerb, state.castSpellSource == "player")
		place(ui.rows.castSpellActionButton, state.castSpellSource == "actionBar")
		place(frame.macroIDRow, state.idKind ~= nil)
		place(ui.rows.count, hasCount and not macroOnly)
		place(frame.macroQuantityRow, fixedCount and not macroOnly)
		place(ui.rows.ground, state.hasObjectItemOption)
		place(frame.objectPreviewFormatRow, state.hasNearbyObject)
		place(frame.descriptionObjectIDRow, objectFields)
		place(frame.descriptionObjectNameRow, objectFields)
		place(frame.macroObjectRow, state.hasObject)
		place(frame.descriptionTargetModeRow, targetChoice, frame.descriptionTargetModeRow:GetHeight() + 4)
		place(frame.descriptionTargetIDRow, targetChoice and state.targetMode ~= "addon")
		place(frame.descriptionTargetNameRow, targetChoice and state.targetMode ~= "addon")
		if not targetChoice then
			place(frame.macroNPCRow, state.hasNPCButton and state.purchaseSource ~= "auction")
		end
		place(ui.rows.dialogue, state.canSpeak)
		place(ui.rows.health, state.canWeaken)
		local hasWeakenFollowUp = state.weakenAction == "item" or state.weakenAction == "spell"
		place(ui.rows.weakenShift, hasWeakenFollowUp)
		ui.weakenShift:SetChecked(hasWeakenFollowUp and state.weakenRequireShift == true)
		place(ui.rows.extras, not macroOnly)
		place(ui.rows.followUp, state.showExtras and state.lootPresets ~= nil)
		place(ui.rows.waypointTitle, state.showExtras)
		place(ui.rows.note, state.showExtras)
		local canShowMatchingMacro = RQE:CanResolveContributionDescriptionMacro(state)
		local showMatchingMacro = canShowMatchingMacro and state.showMatchingMacro == true
		place(ui.rows.matchingMacro, canShowMatchingMacro and not macroOnly)
		place(ui.rows.matchingGossip, showMatchingMacro and state.canSpeak)
		local showPreview = showMatchingMacro and state.matchingMacroHasPreview == true
		place(ui.matchingMacroPreview, showPreview, ui.matchingMacroPreview:GetHeight() + 6)
		if not showPreview then SetMacroPreviewCopyEnabled(ui.matchingMacroPreview, false) end
		local outputHeight = ui.matchingMacroCopy:GetHeight() + 2
		ui.rows.matchingMacroOutput:SetHeight(outputHeight)
		place(ui.rows.matchingMacroOutput, showMatchingMacro, outputHeight + 4)
		place(ui.rows.matchingMacroHint, showMatchingMacro and state.matchingMacroHasHint)
		ui.matchingMacro:SetChecked(showMatchingMacro)
		if not showMatchingMacro then
			ui.inputs.matchingGossip:ClearFocus()
			ui.matchingMacroCopy:ClearFocus()
			ui.matchingMacroCopy:Hide()
		end
		local remaining, fixed = ui.choices.count.remaining, ui.choices.count.fixed
		local merchant = state.purchaseSource == "merchant"
		remaining:SetShown(not merchant)
		remaining.caption:SetShown(not merchant)
		fixed:ClearAllPoints()
		fixed:SetPoint("LEFT", merchant and ui.countHeading or remaining.caption, "RIGHT", 8, 0)
		local selected = { count = state.useObjectiveRemaining and "remaining" or "fixed",
			ground = state.useObjectItem and (state.use3DObject and "object3d" or "object") or "item",
			castSpellSource = state.castSpellSource, castSpellVerb = state.castSpellVerb,
			purchase = state.purchaseSource, loot = state.lootPreset, weaken = state.weakenAction }
		for key, choices in pairs(ui.choices) do
			for value, check in pairs(choices) do
				check:SetChecked(selected[key] == value)
				if key == "loot" and state.lootPresets then check:SetEnabled(state.lootPresets[value] ~= nil) end
			end
		end
		ui.extras:SetChecked(state.showExtras == true)
		ui.extrasLabel:SetText(state.lootPresets and "Edit follow-up, waypoint, and notes" or "Edit waypoint and notes")
		if state.nearBody then frame.macroIDLabel:SetText("Use item ID") end
		if state.canWeaken and state.idKind then
			frame.macroIDLabel:SetText(state.idKind == "item" and "Item ID" or "Spell ID")
			frame.macroIDInput:SetMaxLetters(state.idKind == "item" and 255 or 12)
		end
		frame.macroControls:SetHeight(offset + 18)
		frame.macroStatus:ClearAllPoints()
		frame.macroStatus:SetPoint("TOPLEFT", frame.macroControls, "TOPLEFT", 0, -offset)
		frame.hint:ClearAllPoints()
		frame.hint:SetPoint("TOPRIGHT", frame.macroControls, "BOTTOMRIGHT", 0, -6)
		local descriptionHeight = macroOnly and 0 or ui.preview:GetHeight() + 24
		frame:SetHeight(106 + frame.questTitle:GetStringHeight() + descriptionHeight + offset + 18)
	end

	-- Reuses up to two columns of choices for the active macro group.
	local function LayoutContributionMacroModes(frame, state)
		local modes = state and state.modes
		local row = frame.macroModeRow
		if not modes then
			if row then row:Hide() end
			return 0
		end
		if not row then
			row = CreateFrame("Frame", nil, frame.macroControls)
			row.choices = {}
			frame.macroModeRow = row
		end
		for index, mode in ipairs(modes) do
			local check = row.choices[index]
			if not check then
				check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
				check:SetSize(24, 24)
				check:SetPoint("TOPLEFT", row, index % 2 == 1 and "TOPLEFT" or "TOP", 0,
					-26 * math.floor((index - 1) / 2))
				check.label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				check.label:SetPoint("LEFT", check, "RIGHT", 2, 0)
				-- Selects this macro recipe and rebuilds the fields for it.
				check:SetScript("OnClick", function() RQE:ChooseContributionMacroMode(frame, index) end)
				row.choices[index] = check
			end
			check.label:SetText(mode.label)
			if check.SetHitRectInsets then check:SetHitRectInsets(0, -check.label:GetStringWidth() - 2, 0, 0) end
			check:SetChecked(index == state.modeIndex)
			check:Show()
		end
		for index = #modes + 1, #row.choices do row.choices[index]:Hide() end
		local height = 26 * math.ceil(#modes / 2)
		row:SetHeight(height)
		row:Show()
		return height + 6
	end

	-- Shows the two count options for an Auction House macro.
	local function LayoutContributionMacroCount(frame, state)
		local row = frame.macroCountModeRow
		local hasCountChoice = state and state.supportsObjectiveRemaining == true
		if hasCountChoice and not row then
			row = CreateFrame("Frame", nil, frame.macroControls)
			row:SetHeight(26)
			row.choices = {}
			frame.macroCountModeRow = row
			for _, option in ipairs({ { "fixed", "Fixed count" }, { "remaining", "Objective remaining" } }) do
				local isRemaining = option[1] == "remaining"
				local check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
				check:SetSize(24, 24)
				check:SetPoint("TOPLEFT", row, isRemaining and "TOP" or "TOPLEFT")
				local label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				label:SetPoint("LEFT", check, "RIGHT", 2, 0)
				label:SetText(option[2])
				if check.SetHitRectInsets then check:SetHitRectInsets(0, -label:GetStringWidth() - 2, 0, 0) end
				-- Selects a fixed quantity or lets the Auction House use the remaining objective count.
				check:SetScript("OnClick", function() RQE:UpdateContributionMacroCountMode(frame, isRemaining) end)
				row.choices[option[1]] = check
			end
		end
		if row then
			row:SetShown(hasCountChoice == true)
			if hasCountChoice then
				row.choices.fixed:SetChecked(not state.auctionObjectiveRemaining)
				row.choices.remaining:SetChecked(state.auctionObjectiveRemaining == true)
			end
		end
		return hasCountChoice
	end

	-- Creates or updates the movable copy dialog and selects the supplied text.
	function RQE:ShowCopyableReferenceText(header, title, value, options)
		local macroState = options and options.macroState
		local descriptionState = options and options.descriptionState
		local macroOnly = descriptionState and descriptionState.castSpellMacroOnly
		local runCommand = options and options.runCommand
		local objectLink = options and options.objectLink
		if type(header) ~= "string" or header == "" or type(value) ~= "string" then return end
		if value == "" and not macroOnly and not (descriptionState and descriptionState.inventoryCount)
			and not (macroState and macroState.modes)
			and not runCommand
			and not objectLink then return end
		self:CloseQuestFilterMenus()
		if self.CombinedContributionCopyFrame then self.CombinedContributionCopyFrame:Hide() end
		if self.QuestEntityLocationFrame then self.QuestEntityLocationFrame:Hide() end
		local frame = self.QuestReferenceLinkFrame
		if not frame then
			frame = CreateFrame("Frame", "RQEQuestReferenceLinkFrame", UIParent, "BackdropTemplate")
			frame:Hide()
			frame:SetPoint("CENTER")
			frame:SetFrameStrata("DIALOG")
			frame:SetClampedToScreen(true)
			frame:SetMovable(true)
			frame:EnableMouse(true)
			frame:RegisterForDrag("LeftButton")
			frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
				insets = { left = 4, right = 4, top = 4, bottom = 4 } })
			frame:SetBackdropColor(0.025, 0.035, 0.055, 0.98)
			frame.provider = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.provider:SetPoint("TOPLEFT", 18, -12)
			frame.provider:SetPoint("TOPRIGHT", -38, -12)
			frame.questTitle = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
			frame.questTitle:SetPoint("TOPLEFT", frame.provider, "BOTTOMLEFT", 0, -7)
			frame.questTitle:SetPoint("TOPRIGHT", frame.provider, "BOTTOMRIGHT", 0, -7)
			frame.questTitle:SetWordWrap(true)
			frame.editBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
			frame.editBox:SetAutoFocus(false)
			frame.editBox:SetFontObject("GameFontHighlight")
			frame.editBox:SetMaxLetters(0)
			frame.editBox:SetHeight(24)
			frame.editBox:SetPoint("TOPLEFT", frame.questTitle, "BOTTOMLEFT", 3, -14)
			frame.editBox:SetPoint("TOPRIGHT", frame.questTitle, "BOTTOMRIGHT", 0, -14)
			frame.editBox:SetHyperlinksEnabled(false)
			-- Selects the edit box text for copying or replacement.
			frame.editBox:SetScript("OnEditFocusGained", function(box) box:HighlightText() end)
			-- Queues the reference selection.
			frame.editBox:SetScript("OnMouseUp", function() QueueReferenceSelection(frame) end)
			-- Hides the associated frame or control.
			frame.editBox:SetScript("OnEscapePressed", function() frame:Hide() end)
			-- Hides the associated frame or control.
			frame.editBox:SetScript("OnEnterPressed", function() frame:Hide() end)
			-- Queues the reference selection.
			frame.editBox:SetScript("OnTextChanged", function(box, userInput)
				if userInput and box:GetText() ~= frame.copyDisplayValue then
					box:SetText(frame.copyDisplayValue)
					QueueReferenceSelection(frame)
				end
			end)
			frame.hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
			frame.hint:SetPoint("TOPRIGHT", frame.editBox, "BOTTOMRIGHT", 0, -6)
			frame.hint:SetText("Ctrl+C to copy  |  Esc to close")
			frame.macroControls = CreateFrame("Frame", nil, frame)
			CreateDescriptionTargetControls(frame)
			CreateObjectItemCopyControls(frame)
			frame.macroIDRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroIDRow:SetPoint("TOPLEFT", frame.macroControls, "TOPLEFT")
			frame.macroIDRow:SetPoint("TOPRIGHT", frame.macroControls, "TOPRIGHT")
			frame.macroIDRow:SetHeight(26)
			frame.macroIDLabel = frame.macroIDRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.macroIDLabel:SetSize(68, 22)
			frame.macroIDLabel:SetPoint("LEFT", frame.macroIDRow, "LEFT", 0, 0)
			frame.macroIDInput = CreateFrame("EditBox", nil, frame.macroIDRow, "InputBoxTemplate")
			frame.macroIDInput:SetSize(120, 22)
			frame.macroIDInput:SetPoint("LEFT", frame.macroIDLabel, "RIGHT", 8, 0)
			frame.macroIDInput:SetAutoFocus(false)
			frame.macroIDInput:SetMaxLetters(12)
			-- Starts a lookup as the player types an ID into a tool that needs a localized item name.
			frame.macroIDInput:SetScript("OnTextChanged", function(_, userInput)
				local state = frame.descriptionState or frame.macroState
				if userInput and state and state.idKind == "item" and (frame.descriptionState or state.hasItemName) then
					UpdateContributionNamedItem(frame, false)
				end
			end)
			frame.macroIDButton = CreateFrame("Button", nil, frame.macroIDRow, "UIPanelButtonTemplate")
			frame.macroIDButton:SetSize(150, 24)
			frame.macroIDButton:SetPoint("LEFT", frame.macroIDInput, "RIGHT", 14, 0)
			frame.macroIDButton.label = frame.macroIDButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.macroIDButton.label:SetPoint("CENTER")
			frame.macroIDButton.label:SetText("Update macro")
			-- Updates the contribution description ID.
			frame.macroIDButton:SetScript("OnClick", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionID(frame)
				else RQE:UpdateContributionMacroID(frame) end
			end)
			-- Updates the contribution description ID.
			frame.macroIDInput:SetScript("OnEnterPressed", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionID(frame)
				else RQE:UpdateContributionMacroID(frame) end
			end)
			-- Closes the inventory tool or returns focus to the current template's copy field.
			frame.macroIDInput:SetScript("OnEscapePressed", function(box)
				local state = frame.descriptionState
				if state and (state.inventoryCount or state.castSpellMacroOnly) then frame:Hide(); return end
				box:ClearFocus()
				SelectReferenceText(frame)
			end)
			frame.macroQuantityRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroQuantityRow:SetHeight(26)
			frame.macroQuantityLabel = frame.macroQuantityRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.macroQuantityLabel:SetSize(68, 22)
			frame.macroQuantityLabel:SetPoint("LEFT", frame.macroQuantityRow, "LEFT", 0, 0)
			frame.macroQuantityLabel:SetText("Quantity")
			frame.macroQuantityInput = CreateFrame("EditBox", nil, frame.macroQuantityRow, "InputBoxTemplate")
			frame.macroQuantityInput:SetSize(120, 22)
			frame.macroQuantityInput:SetPoint("LEFT", frame.macroQuantityLabel, "RIGHT", 8, 0)
			frame.macroQuantityInput:SetAutoFocus(false)
			frame.macroQuantityInput:SetMaxLetters(12)
			-- Updates a manual description count while preserving focus in the quantity input.
			frame.macroQuantityInput:SetScript("OnTextChanged", function(_, userInput)
				if userInput and frame.descriptionState then
					RQE:UpdateContributionDescriptionQuantity(frame, true)
				end
			end)
			frame.macroQuantityButton = CreateFrame("Button", nil, frame.macroQuantityRow, "UIPanelButtonTemplate")
			frame.macroQuantityButton:SetSize(150, 24)
			frame.macroQuantityButton:SetPoint("LEFT", frame.macroQuantityInput, "RIGHT", 14, 0)
			frame.macroQuantityButton.label = frame.macroQuantityButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.macroQuantityButton.label:SetPoint("CENTER")
			frame.macroQuantityButton.label:SetText("Update macro")
			-- Updates the contribution description quantity.
			frame.macroQuantityButton:SetScript("OnClick", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionQuantity(frame)
				else RQE:UpdateContributionMacroQuantity(frame) end
			end)
			-- Updates the contribution description quantity.
			frame.macroQuantityInput:SetScript("OnEnterPressed", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionQuantity(frame)
				else RQE:UpdateContributionMacroQuantity(frame) end
			end)
			-- Releases keyboard focus when Escape is pressed.
			frame.macroQuantityInput:SetScript("OnEscapePressed", function(box) box:ClearFocus(); SelectReferenceText(frame) end)
			frame.descriptionQuantityModeRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.descriptionQuantityModeRow:SetHeight(26)
			frame.descriptionQuantityMode = CreateFrame("CheckButton", nil,
				frame.descriptionQuantityModeRow, "UICheckButtonTemplate")
			frame.descriptionQuantityMode:SetSize(24, 24)
			frame.descriptionQuantityMode:SetPoint("LEFT", frame.descriptionQuantityModeRow, "LEFT", 0, 0)
			frame.descriptionQuantityModeLabel = frame.descriptionQuantityModeRow:CreateFontString(nil,
				"OVERLAY", "GameFontHighlightSmall")
			frame.descriptionQuantityModeLabel:SetPoint("LEFT", frame.descriptionQuantityMode, "RIGHT", 4, 0)
			frame.descriptionQuantityModeLabel:SetText("Use objective remaining")
			-- Switches between the literal remaining-objective token and a manual description count.
			frame.descriptionQuantityMode:SetScript("OnClick", function()
				RQE:UpdateContributionDescriptionQuantityMode(frame)
			end)
			frame.descriptionObjectItemModeRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.descriptionObjectItemModeRow:SetHeight(26)
			frame.descriptionObjectItemMode = CreateFrame("CheckButton", nil,
				frame.descriptionObjectItemModeRow, "UICheckButtonTemplate")
			frame.descriptionObjectItemMode:SetSize(24, 24)
			frame.descriptionObjectItemMode:SetPoint("LEFT", frame.descriptionObjectItemModeRow, "LEFT", 0, 0)
			frame.descriptionObjectItemModeLabel = frame.descriptionObjectItemModeRow:CreateFontString(nil,
				"OVERLAY", "GameFontHighlightSmall")
			frame.descriptionObjectItemModeLabel:SetPoint("LEFT", frame.descriptionObjectItemMode, "RIGHT", 4, 0)
			frame.descriptionObjectItemModeLabel:SetText("Show object preview with item")
			-- Switches the ground-collection description between an item link and its combined object/item link.
			frame.descriptionObjectItemMode:SetScript("OnClick", function()
				RQE:UpdateContributionDescriptionObjectItemMode(frame)
			end)
			frame.objectPreviewFormatRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.objectPreviewFormatRow:SetHeight(26)
			frame.objectPreviewFormatCheck = CreateFrame("CheckButton", nil, frame.objectPreviewFormatRow, "UICheckButtonTemplate")
			frame.objectPreviewFormatCheck:SetSize(24, 24)
			frame.objectPreviewFormatCheck:SetPoint("LEFT", frame.objectPreviewFormatRow, "LEFT", 0, 0)
			frame.objectPreviewFormatLabel = frame.objectPreviewFormatRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.objectPreviewFormatLabel:SetPoint("LEFT", frame.objectPreviewFormatCheck, "RIGHT", 4, 0)
			-- Switches the open dialog between a model and a picture without clearing its fields.
			frame.objectPreviewFormatCheck:SetScript("OnClick", function()
				RQE:UpdateContributionObjectPreviewFormat(frame)
			end)
			for _, field in ipairs({ "ID", "Name" }) do
				local row = CreateFrame("Frame", nil, frame.macroControls)
				row:SetHeight(26)
				local label = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				label:SetSize(90, 22)
				label:SetPoint("LEFT", row, "LEFT", 0, 0)
				label:SetText(field == "ID" and "Object ID" or "Object name")
				local input = CreateFrame("EditBox", nil, row, "InputBoxTemplate")
				input:SetSize(field == "ID" and 120 or 350, 22)
				input:SetPoint("LEFT", label, "RIGHT", 8, 0)
				input:SetAutoFocus(false)
				input:SetMaxLetters(field == "ID" and 64 or 255)
				-- Applies valid object edits without moving keyboard focus away from the field being typed in.
				input:SetScript("OnTextChanged", function(_, userInput)
					local state = frame.descriptionState
					if not userInput or not state then return end
					UpdateContributionObjectName(state, frame.descriptionObjectIDInput, frame.descriptionObjectNameInput,
						state.itemName, field == "Name")
					RQE:UpdateContributionDescriptionObjectItem(frame, true)
				end)
				-- Applies object edits and selects the finished description for copying.
				input:SetScript("OnEnterPressed", function()
					RQE:UpdateContributionDescriptionObjectItem(frame)
				end)
				-- Returns keyboard focus to the copy field when Escape is pressed.
				input:SetScript("OnEscapePressed", function(box) box:ClearFocus(); SelectReferenceText(frame) end)
				-- Moves between the two object fields while keeping their text ready for replacement.
				input:SetScript("OnTabPressed", function(box)
					box:ClearFocus()
					local nextInput = field == "ID" and frame.descriptionObjectNameInput or frame.descriptionObjectIDInput
					nextInput:SetFocus()
					nextInput:HighlightText()
				end)
				-- Explains accepted object keys and the separators reserved by the combined-tag format.
				input:SetScript("OnEnter", function(box)
					GameTooltip:SetOwner(box, "ANCHOR_RIGHT")
					local state = frame.descriptionState
					local idHelp = state and state.use3DObject and "Positive numeric object ID. Leave blank to use OBJECTID."
						or ("Object ID or custom key such as bt002. Leave blank to use "
							.. (state and state.hasNearbyObject and "OBJECTID." or "x99."))
					local nameHelp = state and state.hasObjectItemOption
						and "Clear to use the catalog name or item name. Omit colons, braces, and line breaks."
						or "Clear to use the catalog name when available. Omit colons, braces, and line breaks."
					GameTooltip:SetText(field == "ID" and idHelp or nameHelp, 1, 1, 1, 1, true)
					GameTooltip:Show()
				end)
				-- Hides the object-field help when the pointer leaves it.
				input:SetScript("OnLeave", function() GameTooltip:Hide() end)
				frame["descriptionObject" .. field .. "Row"] = row
				frame["descriptionObject" .. field .. "Input"] = input
			end
			frame.macroObjectIDRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroObjectIDRow:SetHeight(26)
			local objectIDLabel = frame.macroObjectIDRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			objectIDLabel:SetSize(90, 22)
			objectIDLabel:SetPoint("LEFT")
			objectIDLabel:SetText("Object ID")
			frame.macroObjectIDInput = CreateFrame("EditBox", nil, frame.macroObjectIDRow, "InputBoxTemplate")
			frame.macroObjectIDInput:SetSize(120, 22)
			frame.macroObjectIDInput:SetPoint("LEFT", objectIDLabel, "RIGHT", 8, 0)
			frame.macroObjectIDInput:SetAutoFocus(false)
			frame.macroObjectIDInput:SetMaxLetters(12)
			-- Uses the catalog as the object ID changes without taking focus from the author.
			frame.macroObjectIDInput:SetScript("OnTextChanged", function(_, userInput)
				if userInput then RQE:UpdateContributionMacroObjectID(frame) end
			end)
			-- Moves to the manual name after a lookup miss, or selects the completed macro.
			frame.macroObjectIDInput:SetScript("OnEnterPressed", function()
				if frame.macroState and frame.macroState.needsObjectName then frame.macroObjectInput:SetFocus()
				else SelectReferenceText(frame) end
			end)
			-- Returns focus to the copy field from the object ID.
			frame.macroObjectIDInput:SetScript("OnEscapePressed", function(box)
				box:ClearFocus()
				SelectReferenceText(frame)
			end)
			frame.macroObjectRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroObjectRow:SetHeight(26)
			frame.macroObjectLabel = frame.macroObjectRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.macroObjectLabel:SetSize(90, 22)
			frame.macroObjectLabel:SetPoint("LEFT", frame.macroObjectRow, "LEFT", 0, 0)
			frame.macroObjectLabel:SetText("Object name")
			frame.macroObjectInput = CreateFrame("EditBox", nil, frame.macroObjectRow, "InputBoxTemplate")
			frame.macroObjectInput:SetSize(208, 22)
			frame.macroObjectInput:SetPoint("LEFT", frame.macroObjectLabel, "RIGHT", 8, 0)
			frame.macroObjectInput:SetAutoFocus(false)
			frame.macroObjectInput:SetMaxLetters(100)
			frame.macroObjectButton = CreateFrame("Button", nil, frame.macroObjectRow, "UIPanelButtonTemplate")
			frame.macroObjectButton:SetSize(150, 24)
			frame.macroObjectButton:SetPoint("LEFT", frame.macroObjectInput, "RIGHT", 14, 0)
			frame.macroObjectButton.label = frame.macroObjectButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.macroObjectButton.label:SetPoint("CENTER")
			frame.macroObjectButton.label:SetText("Update macro")
			-- Updates the contribution description object.
			frame.macroObjectButton:SetScript("OnClick", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionObject(frame)
				else RQE:UpdateContributionMacroObject(frame) end
			end)
			-- Updates the contribution description object.
			frame.macroObjectInput:SetScript("OnEnterPressed", function()
				if frame.descriptionState then RQE:UpdateContributionDescriptionObject(frame)
				else RQE:UpdateContributionMacroObject(frame) end
			end)
			-- Releases keyboard focus when Escape is pressed.
			frame.macroObjectInput:SetScript("OnEscapePressed", function(box) box:ClearFocus(); SelectReferenceText(frame) end)
			frame.macroGossipRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroGossipRow:SetHeight(26)
			frame.macroGossipLabel = frame.macroGossipRow:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.macroGossipLabel:SetSize(90, 22)
			frame.macroGossipLabel:SetPoint("LEFT", frame.macroGossipRow, "LEFT", 0, 0)
			frame.macroGossipLabel:SetText("Gossip options")
			frame.macroGossipInput = CreateFrame("EditBox", nil, frame.macroGossipRow, "InputBoxTemplate")
			frame.macroGossipInput:SetSize(208, 22)
			frame.macroGossipInput:SetPoint("LEFT", frame.macroGossipLabel, "RIGHT", 8, 0)
			frame.macroGossipInput:SetAutoFocus(false)
			frame.macroGossipInput:SetMaxLetters(100)
			frame.macroGossipButton = CreateFrame("Button", nil, frame.macroGossipRow, "UIPanelButtonTemplate")
			frame.macroGossipButton:SetSize(150, 24)
			frame.macroGossipButton:SetPoint("LEFT", frame.macroGossipInput, "RIGHT", 14, 0)
			frame.macroGossipButton.label = frame.macroGossipButton:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.macroGossipButton.label:SetPoint("CENTER")
			frame.macroGossipButton.label:SetText("Update macro")
			-- Updates the contribution macro gossip.
			frame.macroGossipButton:SetScript("OnClick", function() RQE:UpdateContributionMacroGossip(frame) end)
			-- Updates the contribution macro gossip.
			frame.macroGossipInput:SetScript("OnEnterPressed", function() RQE:UpdateContributionMacroGossip(frame) end)
			-- Releases keyboard focus when Escape is pressed.
			frame.macroGossipInput:SetScript("OnEscapePressed", function(box) box:ClearFocus(); SelectReferenceText(frame) end)
			frame.macroNPCRow = CreateFrame("Frame", nil, frame.macroControls)
			frame.macroNPCRow:SetPoint("TOPRIGHT", frame.macroControls, "TOPRIGHT")
			frame.macroNPCRow:SetHeight(26)
			for _, slot in ipairs({ "primary", "secondary" }) do
				local button = CreateFrame("Button", nil, frame.macroNPCRow, "UIPanelButtonTemplate")
				button:SetSize(150, 24)
				button.label = button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
				button.label:SetPoint("CENTER")
				-- Refreshes the current tool's NPC reference or the chosen macro target slot.
				button:SetScript("OnClick", function()
					if frame.targetNPCMode then RQE:UpdateTargetNPCCopy(frame)
					elseif frame.descriptionState then RQE:UpdateContributionDescriptionNPC(frame)
					else RQE:UpdateContributionMacroNPC(frame, slot) end
				end)
				frame["macroNPC" .. slot] = button
			end
			frame.macroNPCprimary:SetPoint("LEFT", frame.macroNPCRow, "LEFT", 0, 0)
			frame.macroNPCsecondary:SetPoint("LEFT", frame.macroNPCprimary, "RIGHT", 12, 0)
			frame.macroStatus = frame.macroControls:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
			frame.macroStatus:SetPoint("LEFT", frame.macroControls, "LEFT", 0, 0)
			frame.macroStatus:SetText("")
			frame.closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
			frame.closeButton:SetSize(22, 22)
			frame.closeButton:SetPoint("TOPRIGHT", -7, -6)
			-- Hides the associated frame or control.
			frame.closeButton:SetScript("OnClick", function() frame:Hide() end)
			frame:SetScript("OnDragStart", frame.StartMoving)
			-- Stops dragging the frame and retains its final position.
			frame:SetScript("OnDragStop", function()
				frame:StopMovingOrSizing()
				QueueReferenceSelection(frame)
			end)
			-- Queues the reference selection.
			frame:SetScript("OnShow", function() QueueReferenceSelection(frame) end)
			-- Stops moving the copy window and clears its temporary selection state.
			frame:SetScript("OnHide", function()
				frame:StopMovingOrSizing()
				frame.editBox:ClearFocus()
				frame.macroIDInput:ClearFocus()
				frame.macroQuantityInput:ClearFocus()
				frame.descriptionTargetIDInput:ClearFocus()
				frame.descriptionTargetNameInput:ClearFocus()
				frame.descriptionObjectIDInput:ClearFocus()
				frame.descriptionObjectNameInput:ClearFocus()
				frame.macroObjectIDInput:ClearFocus()
				frame.macroObjectInput:ClearFocus()
				frame.macroGossipInput:ClearFocus()
				if frame.macroPreview then SetMacroPreviewCopyEnabled(frame.macroPreview, false) end
				for _, input in pairs(frame.objectItemInputs) do input:ClearFocus() end
				if frame.descriptionFlyout then
					for _, input in pairs(frame.descriptionFlyout.inputs) do input:ClearFocus() end
					SetMacroPreviewCopyEnabled(frame.descriptionFlyout.matchingMacroPreview, false)
					frame.descriptionFlyout.matchingMacroCopy:ClearFocus()
				end
				frame.macroState = nil
				frame.descriptionState = nil
				frame.targetNPCMode = nil
				if frame.pickupControls then frame.pickupControls:ClearInputFocus() end
				frame.objectItemState = nil
				if frame.commandControls then frame.commandControls.input:ClearFocus() end
				frame.runCommand = nil
				if frame.objectLinkControls then frame.objectLinkControls.input:ClearFocus() end
				frame.objectLink = nil
			end)
			RegisterEscape(frame)
			self.QuestReferenceLinkFrame = frame
			if self.UI then
				self.UI:StylePanel(frame, 0.98, "menu")
				self.UI:StyleSearchBox(frame.editBox)
				self.UI:StyleSearchBox(frame.macroIDInput)
				self.UI:StyleSearchBox(frame.macroQuantityInput)
				self.UI:StyleSearchBox(frame.descriptionObjectIDInput)
				self.UI:StyleSearchBox(frame.descriptionObjectNameInput)
				self.UI:StyleSearchBox(frame.macroObjectIDInput)
				self.UI:StyleSearchBox(frame.macroObjectInput)
				self.UI:StyleSearchBox(frame.macroGossipInput)
				self.UI:StyleTextButton(frame.macroIDButton)
				self.UI:StyleTextButton(frame.macroQuantityButton)
				self.UI:StyleTextButton(frame.macroObjectButton)
				self.UI:StyleTextButton(frame.macroGossipButton)
				self.UI:StyleTextButton(frame.macroNPCprimary)
				self.UI:StyleTextButton(frame.macroNPCsecondary)
				self.UI:StyleIconButton(frame.closeButton, "Close", { size = 22 })
			end
			-- InputBoxTemplate and the themed border share the edit-box edge.
			-- Keep the caret and selected copy text clear of that artwork.
			for _, box in ipairs({ frame.editBox, frame.macroIDInput,
				frame.macroQuantityInput, frame.descriptionObjectIDInput, frame.descriptionObjectNameInput,
				frame.macroObjectIDInput, frame.macroObjectInput, frame.macroGossipInput }) do
				box:SetTextInsets(12, 10, 0, 0)
			end
		end
		local multiline = value:find("\n", 1, true) ~= nil
		local flyout = descriptionState and descriptionState.flyout
		frame:SetWidth(math.min(multiline and 960 or flyout and 600 or 540, UIParent:GetWidth() - 40))
		frame.provider:SetText(header)
		frame.questTitle:SetText(title or "")
		frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
		frame.editBox:SetMultiLine(multiline)
		frame.editBox:SetHeight(multiline and 170 or 24)
		frame.editBox:SetTextInsets(12, 10, 0, 0)
		if macroOnly then frame.editBox:ClearFocus() end
		frame.editBox:SetShown(not macroOnly)
		local objectItemState = options and options.objectItemState
		local pickupTable = options and options.pickupTable
		local keepMacroPreviewCopy = macroState and frame.macroState == macroState and frame:IsShown()
		frame.macroState = macroState
		frame.descriptionState = descriptionState
		if flyout and not frame.descriptionFlyout then frame.descriptionFlyout = CreateDescriptionFlyoutControls(frame) end
		frame.editBox:ClearAllPoints()
		local previewAnchor = frame.questTitle
		local macroPreviewHeight = 0
		if macroState and not frame.macroPreview then
			frame.macroPreview, frame.macroPreviewContent, frame.macroPreviewText = CreateMacroCommandPreview(frame)
		end
		if frame.macroPreview then
			if not keepMacroPreviewCopy then SetMacroPreviewCopyEnabled(frame.macroPreview, false) end
			frame.macroPreview:SetShown(macroState ~= nil)
			if macroState then
				SetMacroCommandPreview(frame, frame.macroPreview, frame.macroPreviewContent,
					frame.macroPreviewText, options.macroBody)
				macroPreviewHeight = frame.macroPreview:GetHeight() + 10
				previewAnchor = frame.macroPreview
			end
		end
		if frame.descriptionFlyout then
			local ui = frame.descriptionFlyout
			SetMacroPreviewCopyEnabled(ui.matchingMacroPreview, false)
			ui.matchingMacroCopy:ClearFocus()
			for _, input in pairs(ui.inputs) do
				input:ClearFocus()
				if flyout then input:SetText("") end
			end
			ui.container:SetShown(flyout == true)
			ui.preview:SetShown(flyout == true and not macroOnly)
			if flyout then
				ui.inputs.matchingGossip:SetText(descriptionState.matchingGossipOptions or "")
				if not macroOnly then
					previewAnchor = ui.preview
					ui.preview:SetVerticalScroll(0)
					SetDescriptionFlyoutPreview(frame, options.descriptionBody)
				end
			end
		end
		frame.editBox:SetPoint("TOPLEFT", previewAnchor, "BOTTOMLEFT", flyout and 0 or 3, -14)
		frame.editBox:SetPoint("TOPRIGHT", previewAnchor, "BOTTOMRIGHT", 0, -14)
		local controlsAnchor = macroOnly and frame.questTitle or frame.editBox
		frame.macroControls:ClearAllPoints()
		frame.macroControls:SetPoint("TOPLEFT", controlsAnchor, "BOTTOMLEFT", 0, -10)
		frame.macroControls:SetPoint("TOPRIGHT", controlsAnchor, "BOTTOMRIGHT", 0, -10)
		frame.targetNPCMode = options and options.targetNPCMode
		frame.objectItemState = objectItemState
		frame.runCommand = runCommand
		frame.objectLink = objectLink
		if runCommand and not frame.commandControls then frame.commandControls = CreateRunCommandControls(frame) end
		if frame.commandControls then
			frame.commandControls:SetShown(runCommand ~= nil)
			if runCommand then frame.commandControls:Reset() end
		end
		if objectLink and not frame.objectLinkControls then frame.objectLinkControls = CreateObjectLinkControls(frame) end
		if frame.objectLinkControls then
			frame.objectLinkControls:SetShown(objectLink ~= nil)
			if objectLink then frame.objectLinkControls:Reset() end
		end
		if pickupTable and not frame.pickupControls then
			-- Updates the standalone table and keeps a focused result selected for copying.
			frame.pickupControls = self:CreateContributionPickupControls(frame, true, function(title, text, selectResult)
				frame.questTitle:SetText(title)
				frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
				SetReferenceCopyValue(frame, text)
				if selectResult then SelectReferenceText(frame)
				elseif frame.editBox:HasFocus() then frame.editBox:HighlightText() end
			end)
		end
		if frame.pickupControls then frame.pickupControls:SetShown(pickupTable == true) end
		for field, input in pairs(frame.objectItemInputs) do
			input:ClearFocus()
			input:SetText("")
			frame.objectItemRows[field]:SetShown(objectItemState ~= nil)
		end
		local idKind = (macroState and macroState.idKind) or (descriptionState and descriptionState.idKind)
		local hasID = idKind ~= nil
		local hasQuantity = (macroState and macroState.hasQuantity) or (descriptionState and descriptionState.hasQuantity)
		local hasObject = (macroState and macroState.hasObject) or (descriptionState and descriptionState.hasObject)
		local hasMacroObject = macroState and macroState.hasObject == true
		local hasObjectItemOption = descriptionState and descriptionState.hasObjectItemOption or false
		local useObjectItem = hasObjectItemOption and descriptionState.useObjectItem == true
		local hasNearbyObject = descriptionState and descriptionState.hasNearbyObject or false
		local showObjectFields = hasObjectItemOption or hasNearbyObject
		local enableObjectFields = useObjectItem or hasNearbyObject
		local hasObjectFormat = objectItemState ~= nil or showObjectFields
		local formatState = objectItemState or descriptionState
		local is3D = formatState and formatState.use3DObject == true
		local hasGossip = macroState and macroState.hasGossip
		local hasDualNPC = macroState and macroState.dualNPC == true
		local hasNPCButton = (macroState and type(macroState.primary) == "string" and macroState.primary ~= "")
			or (descriptionState and descriptionState.hasNPCButton) or frame.targetNPCMode ~= nil
		local modeHeight = LayoutContributionMacroModes(frame, macroState)
		local hasMacroCountChoice = LayoutContributionMacroCount(frame, macroState)
		local showQuantity = hasQuantity and not (hasMacroCountChoice and macroState.auctionObjectiveRemaining)
		local hasControls = modeHeight > 0 or hasID or hasQuantity or hasObject or hasObjectFormat or hasGossip or hasNPCButton
		local controlsHeight = 0
		frame.macroControls:SetShown(hasControls)
		frame.macroIDRow:SetShown(hasID or false)
		frame.macroQuantityRow:SetShown(showQuantity or false)
		frame.macroQuantityButton:SetShown(not (descriptionState and descriptionState.quantityOnly))
		frame.descriptionQuantityModeRow:SetShown(descriptionState and hasQuantity or false)
		local useObjectiveRemaining = descriptionState and hasQuantity and descriptionState.useObjectiveRemaining or false
		frame.descriptionQuantityMode:SetChecked(useObjectiveRemaining)
		frame.macroQuantityInput:SetEnabled(not useObjectiveRemaining)
		frame.macroQuantityButton:SetEnabled(not useObjectiveRemaining)
		frame.macroQuantityRow:SetAlpha(useObjectiveRemaining and 0.5 or 1)
		frame.descriptionObjectItemModeRow:SetShown(hasObjectItemOption)
		frame.descriptionObjectItemMode:SetChecked(useObjectItem)
		frame.objectPreviewFormatRow:SetShown(hasObjectFormat)
		frame.objectPreviewFormatLabel:SetText(hasNearbyObject and "Use 2D object picture" or "Use 3D object model")
		frame.objectPreviewFormatCheck:SetChecked((hasNearbyObject and not is3D) or (not hasNearbyObject and is3D) or false)
		frame.objectPreviewFormatCheck:SetEnabled(not hasObjectItemOption or useObjectItem)
		frame.objectPreviewFormatRow:SetAlpha(hasObjectItemOption and not useObjectItem and 0.5 or 1)
		frame.descriptionObjectIDRow:SetShown(showObjectFields)
		frame.descriptionObjectNameRow:SetShown(showObjectFields)
		frame.descriptionObjectIDInput:SetEnabled(enableObjectFields)
		frame.descriptionObjectNameInput:SetEnabled(enableObjectFields)
		frame.descriptionObjectIDRow:SetAlpha(enableObjectFields and 1 or 0.5)
		frame.descriptionObjectNameRow:SetAlpha(enableObjectFields and 1 or 0.5)
		frame.descriptionObjectIDInput:SetText(showObjectFields and descriptionState.objectID or "")
		frame.descriptionObjectNameInput:SetText(showObjectFields and descriptionState.objectName or "")
		frame.macroObjectIDRow:SetShown(hasMacroObject or false)
		frame.macroObjectRow:SetShown(hasObject or false)
		frame.macroGossipRow:SetShown(hasGossip or false)
		frame.macroNPCRow:SetShown(hasNPCButton or false)
		frame.macroNPCsecondary:SetShown(hasDualNPC or false)
		local hasTargetChoice = descriptionState and descriptionState.targetMode ~= nil or false
		frame.descriptionTargetModeRow:SetShown(hasTargetChoice)
		frame.descriptionTargetIDRow:SetShown(hasTargetChoice)
		frame.descriptionTargetNameRow:SetShown(hasTargetChoice)
		frame.macroNPCprimary:Show()
		frame.hint:ClearAllPoints()
		if hasControls then
			local rowTop = 0
			-- Places a visible flyout row and advances the layout cursor.
			local function positionRow(row, visible)
				if not visible then return end
				row:ClearAllPoints()
				row:SetPoint("TOPLEFT", frame.macroControls, "TOPLEFT", 0, rowTop)
				row:SetPoint("TOPRIGHT", frame.macroControls, "TOPRIGHT", 0, rowTop)
				rowTop = rowTop - 32
			end
			positionRow(frame.macroModeRow, modeHeight > 0)
			if modeHeight > 0 then rowTop = -modeHeight end
			positionRow(frame.macroIDRow, hasID)
			positionRow(frame.macroCountModeRow, hasMacroCountChoice)
			positionRow(frame.descriptionQuantityModeRow, descriptionState and hasQuantity)
			positionRow(frame.macroQuantityRow, showQuantity)
			positionRow(frame.descriptionObjectItemModeRow, hasObjectItemOption)
			positionRow(frame.objectPreviewFormatRow, hasObjectFormat)
			positionRow(frame.descriptionObjectIDRow, showObjectFields)
			positionRow(frame.descriptionObjectNameRow, showObjectFields)
			positionRow(frame.macroObjectIDRow, hasMacroObject)
			positionRow(frame.macroObjectRow, hasObject)
			positionRow(frame.descriptionTargetModeRow, hasTargetChoice)
			positionRow(frame.descriptionTargetIDRow, hasTargetChoice)
			positionRow(frame.descriptionTargetNameRow, hasTargetChoice)
			positionRow(frame.macroGossipRow, hasGossip)
			positionRow(frame.macroNPCRow, hasNPCButton and not hasTargetChoice)
			if hasTargetChoice then
				frame.macroNPCRow:ClearAllPoints()
				frame.macroNPCRow:SetPoint("LEFT", frame.descriptionTargetIDInput, "RIGHT", 14, 0)
				frame.macroNPCRow:SetSize(150, 26)
				ShowDescriptionTargetFields(frame)
			end
			positionRow(frame.objectItemRows.itemID, objectItemState ~= nil)
			positionRow(frame.objectItemRows.objectID, objectItemState ~= nil)
			positionRow(frame.objectItemRows.objectName, objectItemState ~= nil)
			controlsHeight = -rowTop + 18
			frame.macroControls:SetHeight(controlsHeight)
			frame.macroIDLabel:SetText(hasID and (idKind == "item" and "Item ID" or "Spell ID") or "")
			frame.macroIDInput:SetMaxLetters(idKind == "item" and (descriptionState or macroState.hasItemName) and 255 or 12)
			frame.macroObjectLabel:SetText(descriptionState and descriptionState.objectPlaceholder == "OBJECT/NPC"
				and "Object/NPC" or macroState and macroState.optionalObjectName and "Object (optional)" or "Object name")
			local draft = macroState and macroState.draft or {}
			frame.macroIDInput:SetText(hasID and draft.itemID or "")
			frame.macroQuantityInput:SetText(hasQuantity and draft.quantity or "")
			frame.macroObjectIDInput:SetText(hasMacroObject and draft.objectID or "")
			frame.macroObjectInput:SetText(hasObject and draft.objectName or "")
			frame.macroGossipInput:SetText(hasGossip and (draft.gossipOptions or macroState.originalGossipOptions) or "")
			frame.macroNPCprimary.label:SetText(descriptionState and descriptionState.npcButtonLabel
				or hasDualNPC and macroState.primaryLabel or "NPC target")
			frame.macroNPCsecondary.label:SetText(macroState and macroState.secondaryLabel or "Second NPC")
			local buttonText = descriptionState and not macroOnly and "Update description" or "Update macro"
			frame.macroIDButton.label:SetText(descriptionState and descriptionState.inventoryCount and "Update" or buttonText)
			frame.macroQuantityButton.label:SetText(buttonText)
			frame.macroObjectButton.label:SetText(buttonText)
			frame.macroStatus:ClearAllPoints()
			frame.macroStatus:SetPoint("TOPLEFT", frame.macroControls, "TOPLEFT", 0, -controlsHeight + 18)
			frame.macroStatus:SetText(macroState and macroState.itemLookupStatus
				or hasMacroObject and macroState.objectLookupStatus
				or hasObjectItemOption and not useObjectItem and itemOnlyStatus or "")
			frame.hint:SetPoint("TOPRIGHT", frame.macroControls, "BOTTOMRIGHT", 0, -6)
		elseif runCommand or objectLink or pickupTable then
			local controls = pickupTable and frame.pickupControls
				or runCommand and frame.commandControls or frame.objectLinkControls
			controlsHeight = controls:GetHeight()
			frame.hint:SetPoint("TOPRIGHT", controls, "BOTTOMRIGHT", 0, -6)
		else
			frame.hint:SetPoint("TOPRIGHT", frame.editBox, "BOTTOMRIGHT", 0, -6)
		end
		SetReferenceCopyValue(frame, value)
		if macroState then ResizeMacroDatabaseCopy(frame, frame.editBox) end
		frame:SetHeight(82 + frame.editBox:GetHeight() + frame.questTitle:GetStringHeight() + macroPreviewHeight
			+ (controlsHeight > 0 and controlsHeight + 10 or 0))
		for _, button in ipairs({ frame.macroIDButton, frame.macroQuantityButton,
			frame.macroObjectButton, frame.macroNPCprimary }) do
			FitDescriptionButtonWidth(button, 150, flyout)
		end
		if flyout then LayoutDescriptionFlyout(frame) end
		if pickupTable then frame.pickupControls:Reset() end
		frame:Show()
		if macroOnly then self:RefreshContributionDescriptionCopy(frame, true) end
		SelectReferenceText(frame)
		QueueReferenceSelection(frame)
		return frame
	end

	-- Validates typed object fields for picture or model links and leaves blank drafts available for placeholders.
	local function ReadContributionObjectFields(frame, idInput, nameInput, is3D)
		local id = idInput:GetText():match("^%s*(.-)%s*$")
		if id ~= "" and is3D and (not id:match("^%d+$") or tonumber(id) < 1) then
			frame.macroStatus:SetText("Enter a positive whole-number object ID for a 3D preview.")
			return nil
		end
		if id ~= "" and not id:match("^[%a%d]+$") then
			frame.macroStatus:SetText("Object ID must contain only letters and numbers.")
			return nil
		end
		local name = nameInput:GetText():match("^%s*(.-)%s*$")
		if name:find("[:{}\r\n]") then
			frame.macroStatus:SetText("Object name cannot contain colons, braces, or line breaks.")
			return nil
		end
		return id, name
	end

	-- Builds the raw object/item tag from current fields, retaining placeholders for unfinished values.
	function RQE:RefreshContributionObjectItemCopy(frame, keepFocus)
		local state = frame and frame.objectItemState
		if not state then return end
		local inputs = frame.objectItemInputs
		local itemID, _, itemText = RQE.API.ReadAuthoringItemID(inputs.itemID:GetText())
		if itemText ~= "" and not itemID then
			frame.macroStatus:SetText("Enter a positive whole-number item ID.")
			return false
		end
		local objectID, objectName = ReadContributionObjectFields(frame, inputs.objectID, inputs.objectName, state.use3DObject)
		if not objectID then return false end
		local itemName = state.itemID == itemID and state.itemName
		if itemName and itemName:find("[{}\r\n]") then
			frame.macroStatus:SetText("Item name cannot contain braces or line breaks.")
			return false
		end
		local tag = state.use3DObject and "object3ditem" or "objectitem"
		local value = ""
		if not itemID or itemName then
			value = string.format("{%s:%s:%s:%s:%s}", tag, objectID ~= "" and objectID or "OBJECTID",
				itemID and string.format("%.0f", itemID) or "ITEMID", objectName ~= "" and objectName or "OBJECTNAME",
				itemName or "ITEMNAME")
		end
		SetReferenceCopyValue(frame, value)
		if not keepFocus then
			for _, input in pairs(inputs) do input:ClearFocus() end
			SelectReferenceText(frame)
			QueueReferenceSelection(frame)
		end
		return true
	end

	-- Resolves typed item IDs and replaces automatic object names while preserving the author's own choice.
	function RQE:LookupContributionObjectItem(frame, immediate)
		local state = frame and frame.objectItemState
		if not state then return end
		local id, suppliedName, itemText = RQE.API.ReadAuthoringItemID(frame.objectItemInputs.itemID:GetText())
		if id and state.itemID == id and state.suppliedName == suppliedName then
			if state.itemName then
				frame.macroStatus:SetText("Item: " .. state.itemName)
				return
			end
			if state.loading and (not immediate or state.requestStarted) then return end
		end
		state.lookupSerial = state.lookupSerial + 1
		state.itemID, state.itemName, state.suppliedName = id, nil, suppliedName
		local inputs = frame.objectItemInputs
		UpdateContributionObjectName(state, inputs.objectID, inputs.objectName)
		state.loading, state.requestStarted = id ~= nil, false
		frame.questTitle:SetText("Create an object and item reference")
		if not id then
			frame.macroStatus:SetText(itemText == "" and "Enter an item ID to look up its name."
				or "Enter a positive whole-number item ID.")
			return
		end
		frame.macroStatus:SetText("Loading item name...")
		local serial = state.lookupSerial
		-- Fills the editable default name and completes an applied draft without interrupting newer edits.
		local function itemLoaded(resolvedID, itemName)
			if frame.objectItemState ~= state or state.lookupSerial ~= serial or state.itemID ~= resolvedID
				or not frame:IsShown() then return end
			state.loading = false
			if type(itemName) == "string" and itemName:find("%S") and not itemName:find("[{}\r\n]") then
				state.itemName = itemName
				UpdateContributionObjectName(state, inputs.objectID, inputs.objectName, itemName)
				frame.macroStatus:SetText("Item: " .. itemName)
			else
				frame.macroStatus:SetText(itemUnavailable)
			end
			if state.appliedSerial == state.editSerial then
				self:RefreshContributionObjectItemCopy(frame, true)
				if frame.editBox:HasFocus() then frame.editBox:HighlightText() end
			end
		end
		if suppliedName then return itemLoaded(id, suppliedName) end
		-- Starts only the latest requested lookup after typing settles, or immediately when Update is pressed.
		local function requestName()
			if frame.objectItemState ~= state or state.lookupSerial ~= serial or not frame:IsShown() then return end
			state.requestStarted = true
			RequestContributionItemName(id, itemLoaded)
		end
		if immediate then requestName() else After(0.25, requestName) end
	end

	-- Applies the player's current fields and refreshes any missing item name before selecting the hyperlink.
	function RQE:UpdateContributionObjectItemCopy(frame)
		local state = frame and frame.objectItemState
		if not state then return end
		state.appliedSerial = state.editSerial
		self:LookupContributionObjectItem(frame, true)
		self:RefreshContributionObjectItemCopy(frame)
	end

	-- Opens a fresh standalone object/item hyperlink draft in the themed reference-copy window.
	function RQE:ShowContributionObjectItemCopy()
		if not ContributionLoaded() then return end
		return self:ShowCopyableReferenceText("Object+Item Hyperlink", "Create an object and item reference",
			"{object3ditem:OBJECTID:ITEMID:OBJECTNAME:ITEMNAME}",
			{ objectItemState = { use3DObject = true, editSerial = 0, lookupSerial = 0 } })
	end

	-- Keeps existing quest-link callers on the shared copy dialog.
	function RQE:ShowCopyableQuestURL(header, questID, url, title)
		questID = tonumber(questID)
		if not questID then return end
		return self:ShowCopyableReferenceText(header, title or ReferenceTitle(questID)
			or ("Quest " .. questID), url)
	end

	-- Reads a Creature/Vehicle target, optionally retaining its name when the NPC ID is unavailable.
	local function TargetNPC(allowUnknownID)
		local name = ClientCall("UnitName", "target")
		local guid = ClientCall("UnitGUID", "target")
		if (issecretvalue and issecretvalue(name)) or type(name) ~= "string" or name == "" then
			return
		end
		if issecretvalue and issecretvalue(guid) then guid = nil end
		if type(guid) == "string" then
			local unitType = guid:match("^([^-]+)")
			if unitType ~= "Creature" and unitType ~= "Vehicle" then return end
			local npcID = tonumber(guid:match("^[^-]+%-[^-]*%-[^-]*%-[^-]*%-[^-]*%-(%d+)"))
			if npcID and npcID > 0 then return name, npcID end
		end
		if allowUnknownID then
			local isPlayer = ClientCall("UnitIsPlayer", "target")
			if not (issecretvalue and issecretvalue(isPlayer)) and not isPlayer then return name end
		end
	end

	-- Escapes text for a double-quoted database field.
	local function EscapeLuaString(value)
		local escaped = value:gsub("\\", "\\\\"):gsub('"', '\\"')
		return (escaped:gsub("\r", "\\r"):gsub("\n", "\\n"))
	end

	-- Formats one pickup entry and adds a model preview only for an identified 3D object.
	local function PickupTableValue(field, name, id, show3D)
		local idText = id and string.format("%.0f", id) or '"x99"'
		local preview = show3D and id and ", show3D = true" or ""
		return '\t\t\tnpcs = {\n\t\t\t\t{ ' .. field .. ' = "' .. EscapeLuaString(name or "")
			.. '", id = ' .. idText .. preview .. ' },\n\t\t\t},'
	end

	-- Formats the current NPC for reference or table copying, retaining each format's unknown-target defaults.
	local function TargetNPCCopyValue(mode)
		local name, npcID = TargetNPC(true)
		if mode == "table" then
			return name or "No NPC targeted", PickupTableValue(name and "npc" or "object", name, npcID)
		end
		local escapedName = EscapeLuaString(name or "")
		local value = name and (npcID and string.format("{npc:%d:%s}", npcID, escapedName) or escapedName)
			or "{npc:NPCID:NPCNAME}"
		return name or "NPC template", value
	end

	-- Creates the same pickup editor for the standalone and combined copy panels.
	function RQE:CreateContributionPickupControls(frame, standalone, writeResult)
		local controls = CreateFrame("Frame", nil, frame)
		controls:SetHeight(78)
		local modes = {}
		local placeholder = CreateFrame("CheckButton", nil, controls, "UICheckButtonTemplate")
		placeholder:SetPoint("TOPLEFT", 252, 0)
		placeholder:SetSize(24, 24)
		local placeholderLabel = controls:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		placeholderLabel:SetPoint("LEFT", placeholder, "RIGHT", 4, 0)
		placeholderLabel:SetText("Use x99")

		local fields = CreateFrame("Frame", nil, controls)
		fields:SetPoint("TOPLEFT", 0, -30)
		fields:SetPoint("BOTTOMRIGHT")

		-- Adds a themed text field and its label to the object editor.
		local function createInput(labelText, labelX, inputX)
			local label = fields:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetPoint("TOPLEFT", labelX, -5)
			label:SetText(labelText)
			local input = CreateFrame("EditBox", nil, fields, "InputBoxTemplate")
			input:SetPoint("TOPLEFT", inputX, 0)
			input:SetHeight(24)
			input:SetAutoFocus(false)
			if RQE.UI then RQE.UI:StyleSearchBox(input) end
			input:SetTextInsets(12, 10, 0, 0)
			-- Closes the containing copy panel while typing an object field.
			input:SetScript("OnEscapePressed", function() frame:Hide() end)
			-- Applies the typed ID or name and selects the resulting table.
			input:SetScript("OnEnterPressed", function() controls:Refresh(true) end)
			return input
		end

		local objectID = createInput("Object ID", 0, 68)
		objectID:SetWidth(112)
		local objectName = createInput("Object name", 206, 296)
		objectName:SetPoint("TOPRIGHT")
		local namedObjectDraft, placeholderDraft = "", ""
		local status = fields:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		status:SetPoint("BOTTOMLEFT", 0, 0)
		status:SetPoint("BOTTOMRIGHT", 0, 0)
		status:SetJustifyH("LEFT")

		-- Regenerates the table from the live target or from the current object fields.
		function controls:Refresh(selectResult)
			if self.mode == "npc" then
				local title, value = TargetNPCCopyValue("table")
				writeResult(title, value, selectResult)
				return
			end
			local draftID = objectID:GetText() or ""
			local usePlaceholder = placeholder:GetChecked() or not draftID:find("%S")
			local id = not usePlaceholder and ReadContributionObjectID(draftID)
			local title = self.mode == "object3d" and "3D object" or "2D object"
			if not usePlaceholder and not id then
				status:SetText("Enter a positive whole-number object ID or select Use x99.")
				writeResult(title, "", false)
				return
			end
			local name = (objectName:GetText() or ""):match("^%s*(.-)%s*$")
			status:SetText(id and name == "" and "No catalog name found. Enter an object name." or "")
			writeResult(title, PickupTableValue("object", name, id, self.mode == "object3d"), selectResult)
		end

		-- Preserves the object draft while switching between NPC, 2D object, and 3D object.
		local function selectMode(mode)
			controls.mode = mode
			for key, check in pairs(modes) do check:SetChecked(key == mode) end
			fields:SetShown(mode ~= "npc")
			placeholder:SetShown(mode ~= "npc")
			placeholderLabel:SetShown(mode ~= "npc")
			controls:Refresh()
		end

		for index, choice in ipairs({ { "npc", "NPC" }, { "object", "2D object" }, { "object3d", "3D object" } }) do
			local mode = choice[1]
			local check = CreateFrame("CheckButton", nil, controls, "UICheckButtonTemplate")
			check:SetPoint("TOPLEFT", (index - 1) * 84, 0)
			check:SetSize(24, 24)
			local label = controls:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			label:SetPoint("LEFT", check, "RIGHT", 4, 0)
			label:SetText(choice[2])
			modes[mode] = check
			-- Selects one pickup kind and refreshes its copy text.
			check:SetScript("OnClick", function() selectMode(mode) end)
		end

		-- Suggests the new ID's catalog name and updates the copy text while the ID field retains focus.
		objectID:SetScript("OnTextChanged", function(input, userInput)
			if not userInput then return end
			local id = ReadContributionObjectID(input:GetText() or "")
			objectName:SetText(id and RQE.API.GetDefaultObjectTitle(nil, id, true) or "")
			controls:Refresh()
		end)
		-- Switches to a separate placeholder name without discarding the identified object draft.
		placeholder:SetScript("OnClick", function(check)
			local checked = check:GetChecked()
			if ReadContributionObjectID(objectID:GetText() or "") then
				if checked then
					namedObjectDraft = objectName:GetText() or ""
					objectName:SetText(placeholderDraft)
				else
					placeholderDraft = objectName:GetText() or ""
					objectName:SetText(namedObjectDraft)
				end
			end
			objectID:SetEnabled(not checked)
			objectID:SetAlpha(checked and 0.5 or 1)
			controls:Refresh()
		end)

		if standalone then
			controls:SetPoint("TOPLEFT", frame.editBox, "BOTTOMLEFT", 0, -10)
			controls:SetPoint("TOPRIGHT", frame.editBox, "BOTTOMRIGHT", 0, -10)
			local button = CreateFrame("Button", nil, controls, "UIPanelButtonTemplate")
			button:SetSize(96, 24)
			button:SetPoint("TOPRIGHT")
			button:SetText("Update")
			-- Applies any edited name and selects the generated table.
			button:SetScript("OnClick", function() controls:Refresh(true) end)
			if RQE.UI then RQE.UI:StyleTextButton(button) end
		end

		-- Releases any focused object input when the copy dialog closes or is reused.
		function controls:ClearInputFocus()
			objectID:ClearFocus()
			objectName:ClearFocus()
		end

		-- Starts each new pickup copy in NPC mode with an empty object draft.
		function controls:Reset()
			self:ClearInputFocus()
			namedObjectDraft, placeholderDraft = "", ""
			objectID:SetText("")
			objectName:SetText("")
			objectID:SetEnabled(true)
			objectID:SetAlpha(1)
			placeholder:SetChecked(false)
			selectMode("npc")
		end
		return controls
	end

	-- Updates a target reference or table without rebuilding the dialog or interrupting typing during live refreshes.
	function RQE:UpdateTargetNPCCopy(frame, keepFocus)
		if not frame or not frame.targetNPCMode then return end
		local title, value = TargetNPCCopyValue(frame.targetNPCMode)
		frame.questTitle:SetText(title)
		frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
		SetReferenceCopyValue(frame, value)
		if not keepFocus then
			SelectReferenceText(frame)
			QueueReferenceSelection(frame)
		end
	end

	-- Opens an NPC reference that follows the target, including name-only and unknown-target fallbacks.
	function RQE:ShowTargetNPCCopy()
		if not ContributionLoaded() then return end
		local title, value = TargetNPCCopyValue("reference")
		return self:ShowCopyableReferenceText("Target NPC reference", title, value, { targetNPCMode = "reference" })
	end

	-- Opens the pickup table editor in live NPC mode.
	function RQE:ShowTargetNPCTableCopy()
		if not ContributionLoaded() then return end
		local title, value = TargetNPCCopyValue("table")
		return self:ShowCopyableReferenceText("Pickup NPC/object table", title, value, { pickupTable = true })
	end

	-- Ignores icon-only placeholders when deciding whether the macro needs an ID field.
	local function MacroBodyIDKind(body)
		local commands = body
		if commands:find("#showtooltip", 1, true) == 1 then
			commands = commands:match("\n(.*)") or ""
		end
		local hasItemID = commands:find("ITEMID", 1, true) ~= nil
		local hasItemName = commands:find("ITEMNAME", 1, true) ~= nil
		local hasSpellID = commands:find("SPELLID", 1, true) ~= nil
		local hasSpellName = commands:find("SPELLNAME", 1, true) ~= nil
		return (hasItemID or hasItemName) and "item" or (hasSpellID or hasSpellName) and "spell" or nil,
			hasItemName, hasSpellName
	end

	-- The Step Editor labels distinguish the two priority targets from ordinary Kill/Speak slots.
	local function MacroNPCButtonLabel(placeholder, editorLabel)
		local labels = { KILL = "Kill", SPEAK = "Speak", FIRST_KILL = "Kill #1", SECOND_KILL = "Kill #2" }
		return labels[placeholder] or (editorLabel and (editorLabel:gsub("^Populate%s+", ""))) or placeholder
	end

	-- Builds raw commands from untouched template text, keeping each authoring field independent.
	local function BuildContributionMacroBody(state)
		if state.needsItemName and not state.itemName then return end
		if state.hasObject and state.needsObjectName then return end
		local macro = ContributionPurchaseMacroBody(state.body,
			state.supportsObjectiveRemaining and state.auctionObjectiveRemaining)
		local pending = {}
		-- Defers literal values so later placeholder substitutions cannot alter them.
		local function protect(value)
			local marker = "\001" .. (#pending + 1) .. "\002"
			pending[#pending + 1] = { marker, value }
			return marker
		end
		local gossip = RQE.FindGossipCall(macro)
		if gossip then
			if state.gossipOptions then
				macro = macro:sub(1, gossip.optionsStart - 1) .. protect(state.gossipOptions)
					.. macro:sub(gossip.optionsEnd + 1)
			end
			local name = state.npcValues[gossip.name] or (state.hasObject and state.objectName)
			local literal = name and RQE.FormatGossipName(name) or macro:sub(gossip.nameStart, gossip.nameEnd)
			macro = macro:sub(1, gossip.nameStart - 1) .. protect(literal) .. macro:sub(gossip.nameEnd + 1)
		end
		-- Protects matching macro text while template placeholders are substituted.
		local function mask(pattern, value)
			macro = macro:gsub(pattern, protect(value))
		end
		local npcSlots = {}
		if state.primary and state.npcValues[state.primary] then
			npcSlots[#npcSlots + 1] = { state.primary, state.npcValues[state.primary] }
		end
		if state.secondary and state.npcValues[state.secondary] then
			npcSlots[#npcSlots + 1] = { state.secondary, state.npcValues[state.secondary] }
		end
		-- Orders NPC placeholders longest first to avoid partial replacements.
		table.sort(npcSlots, function(left, right) return #left[1] > #right[1] end)
		for _, slot in ipairs(npcSlots) do
			mask('"' .. slot[1] .. '"', RQE.FormatGossipName(slot[2]))
			mask(slot[1], slot[2])
		end
		if state.questID then mask("QUESTID", tostring(state.questID)) end
		if state.idKind == "item" then
			if state.itemID then mask("ITEMID", tostring(state.itemID)) end
			if state.itemName then mask("ITEMNAME", state.itemName) end
		elseif state.idKind == "spell" then
			if state.spellID then mask("SPELLID", tostring(state.spellID)) end
			if state.spellName then mask("SPELLNAME", state.spellName) end
		end
		if state.quantity then mask("NUMBER", tostring(state.quantity)) end
		for _, replacement in ipairs(pending) do
			-- Returns the literal replacement text without pattern-substitution expansion.
			macro = macro:gsub(replacement[1], function() return replacement[2] end)
		end
		return macro
	end

	-- Returns the standalone macro's database text and readable commands.
	local function RenderContributionMacro(state)
		local body = BuildContributionMacroBody(state)
		if not body then return "" end
		return RQE.FormatMacroForDatabase(body), body
	end

	-- Refreshes the macro copy, preserving keyboard focus when the target changes automatically.
	function RQE:RefreshContributionMacroCopy(frame, keepFocus)
		local state = frame and frame.macroState
		if not state or not frame:IsShown() then return end
		local value, body = RenderContributionMacro(state)
		local oldCopyHeight = frame.editBox:GetHeight()
		SetReferenceCopyValue(frame, value)
		ResizeMacroDatabaseCopy(frame, frame.editBox)
		if frame.macroPreview then
			local heightChange = SetMacroCommandPreview(frame, frame.macroPreview, frame.macroPreviewContent,
				frame.macroPreviewText, body) + frame.editBox:GetHeight() - oldCopyHeight
			if heightChange ~= 0 then frame:SetHeight(frame:GetHeight() + heightChange) end
		end
		if state.itemLookupStatus then frame.macroStatus:SetText(state.itemLookupStatus) end
		if state.hasObject and state.objectLookupStatus then frame.macroStatus:SetText(state.objectLookupStatus) end
		if not keepFocus then
			SelectReferenceText(frame)
			QueueReferenceSelection(frame)
		end
	end

	-- Refreshes one macro target; dual-NPC buttons keep the other slot and retain assignments without a target.
	function RQE:UpdateContributionMacroNPC(frame, slot, keepFocus)
		local state = frame and frame.macroState
		if not state or (slot ~= "primary" and slot ~= "secondary") or not state[slot] then return end
		local name = TargetNPC(true)
		if not name and state.dualNPC then
			frame.macroStatus:SetText("Target an NPC, then press its button.")
			return
		end
		state.npcValues[state[slot]] = name
		if not state.dualNPC then
			frame.questTitle:SetText(name or "Macro template")
			frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
		end
		frame.macroStatus:SetText(name and ((slot == "primary" and state.primaryLabel or state.secondaryLabel) .. ": " .. name)
			or "No readable NPC target; restored the template placeholder.")
		self:RefreshContributionMacroCopy(frame, keepFocus)
	end

	-- One ID field updates item or spell placeholders, resolving display names when present.
	function RQE:UpdateContributionMacroID(frame)
		local state = frame and frame.macroState
		if not state or not state.idKind then return end
		if state.hasItemName and state.idKind == "item" then return UpdateContributionNamedItem(frame, true) end
		local id = tonumber(frame.macroIDInput:GetText())
		if not id or id < 1 or id % 1 ~= 0 then
			frame.macroStatus:SetText("Enter a positive whole-number " .. state.idKind .. " ID.")
			return
		end
		if state.idKind == "spell" then
			state.spellID, state.spellName = id, nil
			if state.hasSpellName and RQE.API.GetSpellPresentation then
				local spellName = RQE.API.GetSpellPresentation(id)
				if type(spellName) == "string" and spellName ~= "" then state.spellName = spellName end
			end
			frame.macroStatus:SetText(state.hasSpellName and not state.spellName
				and "Spell name unavailable; the ID was updated." or ("Updated spell ID " .. id .. "."))
			return self:RefreshContributionMacroCopy(frame)
		end
		state.itemID = id
		frame.macroStatus:SetText("Updated item ID " .. id .. ".")
		self:RefreshContributionMacroCopy(frame)
	end

	-- Purchase templates share one count field, separate from the item ID.
	function RQE:UpdateContributionMacroQuantity(frame)
		local state = frame and frame.macroState
		if not state or not state.hasQuantity or (state.supportsObjectiveRemaining and state.auctionObjectiveRemaining) then
			return
		end
		local digits = (frame.macroQuantityInput:GetText() or ""):match("^%s*(%d+)%s*$")
		local quantity = digits and tonumber(digits)
		if not quantity or quantity < 1 then
			frame.macroStatus:SetText("Enter a positive whole-number quantity.")
			return
		end
		state.quantity = quantity
		frame.macroStatus:SetText("Updated quantity to " .. quantity .. ".")
		self:RefreshContributionMacroCopy(frame)
	end

	-- Changes the Auction House count mode and retains the fixed-quantity draft.
	function RQE:UpdateContributionMacroCountMode(frame, useObjectiveRemaining)
		local state = frame and frame.macroState
		if not state or not state.supportsObjectiveRemaining then return end
		if (state.auctionObjectiveRemaining == true) == useObjectiveRemaining then
			LayoutContributionMacroCount(frame, state)
			return
		end
		state.draft.itemID = frame.macroIDInput:GetText()
		state.draft.quantity = frame.macroQuantityInput:GetText()
		state.auctionObjectiveRemaining = useObjectiveRemaining
		local value, preview = RenderContributionMacro(state)
		self:ShowCopyableReferenceText(state.name, frame.questTitle:GetText(), value,
			{ macroState = state, macroBody = preview })
	end

	-- Fills the editable gossip target from the catalog and clears names left over from earlier IDs.
	function RQE:UpdateContributionMacroObjectID(frame)
		local state = frame and frame.macroState
		if not state or not state.hasObject then return end
		local input = frame.macroObjectIDInput:GetText()
		if input == state.draft.objectID then return end
		state.draft.objectID = input
		local id = ReadContributionObjectID(input)
		local name = id and RQE.API.GetDefaultObjectTitle(nil, id, true) or ""
		if name:find("[|%c]") then name = "" end
		state.objectName = name ~= "" and name or state.optionalObjectName and "" or nil
		state.needsObjectName = name == "" and input:find("%S") ~= nil
		state.objectLookupStatus = state.needsObjectName and (id and "Object ID missing from the catalog. Enter its name or clear the ID."
			or "Enter a positive whole-number object ID or supply the name.") or nil
		frame.macroObjectInput:SetText(name)
		frame.macroStatus:SetText(state.objectLookupStatus or "")
		self:RefreshContributionMacroCopy(frame, true)
	end

	-- Applies a manual object name or an intentional blank for object modes that allow one.
	function RQE:UpdateContributionMacroObject(frame)
		local state = frame and frame.macroState
		if not state or not state.hasObject then return end
		local objectName = (frame.macroObjectInput:GetText() or ""):match("^%s*(.-)%s*$")
		objectName = objectName:match('^"(.*)"$') or objectName:match("^'(.*)'$") or objectName
		if objectName == "" and state.needsObjectName then
			frame.macroStatus:SetText(state.objectLookupStatus)
			return
		end
		if objectName == "" and not state.optionalObjectName then
			frame.macroStatus:SetText("Enter an object name.")
			return
		end
		state.objectName = objectName
		state.needsObjectName, state.objectLookupStatus = false, nil
		frame.macroStatus:SetText(objectName == "" and "Using an unnamed object." or "Updated object name.")
		self:RefreshContributionMacroCopy(frame)
	end

	-- Updates only the option indices in a gossip call, leaving its target and other author fields intact.
	function RQE:UpdateContributionMacroGossip(frame)
		local state = frame and frame.macroState
		if not state or not state.hasGossip then return end
		local options = RQE.FormatGossipOptions(frame.macroGossipInput:GetText())
		if not options then
			frame.macroStatus:SetText("Enter comma-separated gossip indices, such as 0, 2, 4.")
			return
		end
		state.gossipOptions = options
		frame.macroGossipInput:SetText(options)
		frame.macroStatus:SetText("Updated gossip options to " .. options .. ".")
		self:RefreshContributionMacroCopy(frame)
	end

	-- Applies the selected recipe to the copy dialog while retaining its draft inputs.
	local function ShowContributionMacroRecipe(addon, state, template, mode)
		local body = mode and mode.body or template.body
		local primary, secondary = template.primaryNpcPlaceholder, template.secondaryNpcPlaceholder
		local dualNPC = type(primary) == "string" and primary ~= ""
			and type(secondary) == "string" and secondary ~= "" and secondary ~= primary
		local name = not dualNPC and (primary or not state.modes) and TargetNPC(true) or nil
		state.body, state.primary, state.secondary, state.dualNPC = body, primary, secondary, dualNPC
		if primary and not dualNPC then state.npcValues[primary] = name end
		state.idKind, state.hasItemName, state.hasSpellName = MacroBodyIDKind(body)
		state.hasQuantity = body:find("NUMBER", 1, true) ~= nil
		state.supportsObjectiveRemaining = template.name == "Auction House Purchase Macro"
		local gossip = RQE.FindGossipCall(body)
		state.hasObject = gossip ~= nil and gossip.name ~= primary and gossip.name ~= secondary
		state.hasGossip = gossip ~= nil
		state.originalGossipOptions = gossip and gossip.options
		state.primaryLabel = MacroNPCButtonLabel(primary, template.primaryButtonText)
		state.secondaryLabel = mode and mode.secondaryLabel or MacroNPCButtonLabel(secondary, template.secondaryButtonText)
		state.questID = nil
		if body:find("QUESTID", 1, true) and addon.API and addon.API.GetSuperTrackedQuestID then
			local trackedID = addon.API.GetSuperTrackedQuestID()
			if not (issecretvalue and issecretvalue(trackedID)) then
				trackedID = tonumber(trackedID)
				if trackedID and trackedID > 0 and trackedID % 1 == 0 then state.questID = trackedID end
			end
		end
		local value, preview = RenderContributionMacro(state)
		return addon:ShowCopyableReferenceText(state.name,
			dualNPC and "Choose NPC targets below" or (name or "Macro template"),
			value, { macroState = state, macroBody = preview })
	end

	-- Opens a fresh macro copy dialog with the first recipe selected for a group.
	function RQE:ShowContributionMacroCopy(template)
		if not ContributionLoaded() then return end
		if type(template) ~= "table" or type(template.body) ~= "string" then return end
		local state = { name = template.name, modes = template.modes, modeIndex = 1, npcValues = {}, draft = {},
			optionalObjectName = template.optionalObjectName }
		local mode = state.modes and state.modes[1]
		return ShowContributionMacroRecipe(self, state, mode and mode.template or template, mode)
	end

	-- Switches recipes and keeps shared inputs and captured targets available.
	function RQE:ChooseContributionMacroMode(frame, index)
		local state = frame.macroState
		local mode = state and state.modes and state.modes[index]
		if not mode then return end
		if index == state.modeIndex then
			frame.macroModeRow.choices[index]:SetChecked(true)
			return
		end
		local draft = state.draft
		if state.idKind then draft.itemID = frame.macroIDInput:GetText() end
		if state.hasQuantity then draft.quantity = frame.macroQuantityInput:GetText() end
		if state.hasObject then draft.objectName = frame.macroObjectInput:GetText() end
		if state.hasGossip then draft.gossipOptions = frame.macroGossipInput:GetText() end
		state.modeIndex = index
		ShowContributionMacroRecipe(self, state, mode.template, mode)
	end

	-- Retains the public shortcut for the original Speak macro.
	function RQE:ShowSpeakToNPCMacroCopy()
		local templates = RQE_Contribution and RQE_Contribution.GetStepEditorMacroTemplates
			and RQE_Contribution.GetStepEditorMacroTemplates() or {}
		for _, template in ipairs(templates) do
			if template.name == "Speak with Target Macro" then
				return self:ShowContributionMacroCopy(template)
			end
		end
		return self:ShowContributionMacroCopy({
			name = "Speak with Target Macro",
			body = "#showtooltip item:5830\n/tar NPCNAME\n/run RQE.SelectMultipleGossipOptions(\"NPCNAME\", 0)\n/tm 0\n/tm ~2",
			primaryNpcPlaceholder = "NPCNAME",
		})
	end

	-- Returns a readable finite number for coordinate formatting without inspecting secret values.
	local function CoordinateCopyNumber(value)
		if issecretvalue and issecretvalue(value) then return end
		local number = tonumber(value)
		if number and number == number and number ~= math.huge and number ~= -math.huge then return number end
	end

	-- Resolves the displayed quest and its selected DB step, including searches and virtual supertracking.
	local function CoordinateCopyQuest()
		local questID = CoordinateCopyNumber(RQE.searchedQuestID)
		if not questID or questID <= 0 then questID = CoordinateCopyNumber(RQE.DisplayedQuestID) end
		if not questID or questID <= 0 then questID = CoordinateCopyNumber(RQE.API.GetSuperTrackedQuestID()) end
		if not questID or questID <= 0 then return end
		local data = RQE.getQuestData and RQE.getQuestData(questID)
		if type(data) ~= "table" then return questID end
		local maxStep = 0
		for index, step in pairs(data) do
			if type(index) == "number" and index > maxStep and index % 1 == 0 and type(step) == "table" then
				maxStep = index
			end
		end
		local stepIndex
		if RQE.ManualStepPreview and tonumber(RQE.ManualPreviewQuestID) == questID then
			stepIndex = CoordinateCopyNumber(RQE.ManualPreviewStepIndex)
		elseif tonumber(RQE.CurrentDisplayedQuestID) == questID then
			stepIndex = CoordinateCopyNumber(RQE.CurrentDisplayedStepIndex)
		end
		stepIndex = stepIndex or CoordinateCopyNumber(RQE.AddonSetStepIndex) or 1
		if stepIndex > 0 and maxStep > 0 then stepIndex = math.min(stepIndex, maxStep) end
		return questID, data, stepIndex, maxStep > 0
	end

	-- Copies player positions or a saved quest/step point paired with the player's current continent position.
	function RQE:ShowPlayerCoordinatesCopy(mode, fromExisting)
		if not ContributionLoaded() then return end
		if mode ~= "locations" and mode ~= "coordinateHotspots" then return end
		local header = mode == "locations" and "Player locations" or "Player coordinate hotspots"
		local title = "Current position"
		local sourceMapID, sourceX, sourceY, requireContinent
		if fromExisting then
			header = header .. (mode == "locations" and " from existing" or " for existing entry")
			-- A failed conversion must not leave a previous copy result looking like the new output.
			if self.QuestReferenceLinkFrame then self.QuestReferenceLinkFrame:Hide() end
			local questID, data, stepIndex, hasSteps = CoordinateCopyQuest()
			local source
			if mode == "locations" then
				source = data and data.location
				requireContinent = true
			elseif hasSteps then
				local step = data[stepIndex]
				source = type(step) == "table" and step.coordinates
				requireContinent = true
			end
			if requireContinent then
				if type(source) == "table" then
					sourceMapID = CoordinateCopyNumber(source.mapID)
					sourceX, sourceY = CoordinateCopyNumber(source.x), CoordinateCopyNumber(source.y)
				end
				if not sourceMapID or sourceMapID <= 0 or sourceMapID % 1 ~= 0
					or not sourceX or not sourceY or sourceX < 0 or sourceX > 100 or sourceY < 0 or sourceY > 100 then
					print(mode == "locations" and "RQE: The displayed quest has no valid single location entry to copy."
						or "RQE: The displayed quest step has no valid single coordinates entry to copy.")
					return
				end
				title = (data.title or ("Quest " .. questID))
					.. (mode == "coordinateHotspots" and (" - Step " .. stepIndex) or "")
			end
		end

		local mapID, x, y = self:GetCurrentPlayerMapPosition()
		if fromExisting and not mapID then mapID = ClientCall("C_Map.GetBestMapForUnit", "player") end
		mapID, x, y = CoordinateCopyNumber(mapID), CoordinateCopyNumber(x), CoordinateCopyNumber(y)
		local continentID, map, seen = nil, mapID, {}
		while map and map > 0 and not seen[map] do
			seen[map] = true
			local info = ClientCall("C_Map.GetMapInfo", map)
			if not info then break end
			if info.mapType == 2 then
				continentID = CoordinateCopyNumber(info.mapID) or map
				break
			end
			map = CoordinateCopyNumber(info.parentMapID)
		end
		local cx, cy
		if continentID and (fromExisting or continentID ~= mapID) then
			local continentPosition = ClientCall("C_Map.GetPlayerMapPosition", continentID, "player")
			if continentPosition then cx, cy = continentPosition:GetXY() end
			cx, cy = CoordinateCopyNumber(cx), CoordinateCopyNumber(cy)
		end
		if requireContinent and (not cx or not cy) then
			print("RQE: continentID is n/a for current player position.")
			return
		end
		if sourceMapID then
			mapID, x, y = sourceMapID, sourceX / 100, sourceY / 100
		end
		if not mapID or not x or not y then
			if fromExisting then print("RQE: Unable to determine current map position."); return end
			return self:ShowCopyableReferenceText(header, title, "Unable to determine current map position.")
		end

		local prefix = mode == "locations" and "\t\t\t" or "\t\t\t\t"
		local value
		if cx and cy then
			local rowPrefix = prefix .. "\t"
			if mode == "locations" then
				value = prefix .. "locations = {\n"
					.. string.format("%s{ x = %.2f, y = %.2f, mapID = %d },\n", rowPrefix, x * 100, y * 100, mapID)
					.. string.format("%s{ x = %.2f, y = %.2f, continentID = %d },\n", rowPrefix, cx * 100, cy * 100, continentID)
					.. prefix .. "},"
			else
				local suffix = ", priorityBias = 1, minSwitchYards = 15, visitedRadius = 35 },\n"
				value = prefix .. "coordinateHotspots = {\n"
					.. string.format("%s{ x = %.2f, y = %.2f, mapID = %d", rowPrefix, x * 100, y * 100, mapID) .. suffix
					.. string.format("%s{ x = %.2f, y = %.2f, continentID = %d", rowPrefix, cx * 100, cy * 100, continentID) .. suffix
					.. prefix .. "},"
			end
		elseif mode == "locations" then
			value = prefix .. string.format("location = { x = %.2f, y = %.2f, mapID = %d },", x * 100, y * 100, mapID)
		else
			value = prefix .. string.format("coordinates = { x = %.2f, y = %.2f, mapID = %d },", x * 100, y * 100, mapID)
		end
		return self:ShowCopyableReferenceText(header, title, value)
	end

	-- Resolves the same minimap subzone and map zone for both copy actions.
	local function PlayerZoneText()
		local subzone = ClientCall("GetMinimapZoneText")
		local mapID = ClientCall("C_Map.GetBestMapForUnit", "player")
		local mapInfo = mapID and ClientCall("C_Map.GetMapInfo", mapID)
		local zone = mapInfo and mapInfo.name
		if issecretvalue and issecretvalue(subzone) then subzone = nil end
		if issecretvalue and issecretvalue(zone) then zone = nil end
		if type(subzone) ~= "string" or subzone == "" then subzone = nil end
		if type(zone) ~= "string" or zone == "" then
			zone = ClientCall("GetZoneText")
			if issecretvalue and issecretvalue(zone) then zone = nil end
		end
		if type(zone) ~= "string" or zone == "" then zone = nil end
		if subzone and zone and subzone ~= zone then
			return subzone .. ", " .. zone
		end
		return subzone or zone
	end

	-- Copies the minimap label followed by the current map's zone name.
	function RQE:ShowPlayerZoneCopy()
		if not ContributionLoaded() then return end
		local value = PlayerZoneText() or "Unable to determine current subzone or zone."
		return self:ShowCopyableReferenceText("Player subzone and zone", "Current position", value)
	end

	-- Comments each authored line while preserving its original indentation.
	local function CommentContributionLines(value)
		-- Places a Lua comment marker after each line's indentation.
		local commented = value:gsub("([^\n]+)", function(line)
			local indentation, content = line:match("^(%s*)(.*)$")
			return content:find("^%-%- ") and line or indentation .. "-- " .. content
		end)
		return commented
	end

	-- Returns a valid saved map point in percentage coordinates.
	local function CombinedCopyPoint(source)
		if type(source) ~= "table" then return end
		local mapID = CoordinateCopyNumber(source.mapID)
		local x, y = CoordinateCopyNumber(source.x), CoordinateCopyNumber(source.y)
		if mapID and mapID > 0 and mapID % 1 == 0 and x and y
			and x >= 0 and x <= 100 and y >= 0 and y <= 100 then
			return mapID, x, y
		end
	end

	local combinedUpdateWidth, combinedUpdateGap = 120, 24

	-- Builds the turn-in description from the current target and zone.
	local function CombinedTurnInDescription()
		local name, npcID = TargetNPC(true)
		local npc = name and (npcID and string.format("{npc:%d:%s}", npcID, EscapeLuaString(name))
			or EscapeLuaString(name)) or "{npc:NPCID:NPC}"
		local zone = PlayerZoneText() or "SUBZONE, ZONE"
		return string.format('description = "Turn in the quest to %s at %s.",', npc, EscapeLuaString(zone))
	end

	-- Builds the location and turn-in coordinates using saved map points when requested.
	local function CombinedContributionCoordinates(locationSource, coordinateSource)
		local mapID, x, y = RQE:GetCurrentPlayerMapPosition()
		mapID, x, y = CoordinateCopyNumber(mapID), CoordinateCopyNumber(x), CoordinateCopyNumber(y)
		local continentID, map, seen = nil, mapID, {}
		while map and map > 0 and not seen[map] do
			seen[map] = true
			local info = ClientCall("C_Map.GetMapInfo", map)
			if not info then break end
			if info.mapType == 2 then
				continentID = CoordinateCopyNumber(info.mapID) or map
				break
			end
			map = CoordinateCopyNumber(info.parentMapID)
		end
		local cx, cy
		if continentID and (locationSource or coordinateSource or continentID ~= mapID) then
			local position = ClientCall("C_Map.GetPlayerMapPosition", continentID, "player")
			if position then cx, cy = position:GetXY() end
			cx, cy = CoordinateCopyNumber(cx), CoordinateCopyNumber(cy)
		end
		local locationMapID, locationX, locationY = mapID, x and x * 100, y and y * 100
		local hotspotMapID, hotspotX, hotspotY = locationMapID, locationX, locationY
		if locationSource then locationMapID, locationX, locationY = CombinedCopyPoint(locationSource) end
		if coordinateSource then hotspotMapID, hotspotX, hotspotY = CombinedCopyPoint(coordinateSource) end
		local location, turnIn
		if locationMapID and locationX and locationY then
			if cx and cy then
				location = "\t\t\tlocations = {\n"
					.. string.format("\t\t\t\t{ x = %.2f, y = %.2f, mapID = %d },\n", locationX, locationY, locationMapID)
					.. string.format("\t\t\t\t{ x = %.2f, y = %.2f, continentID = %d },\n", cx * 100, cy * 100, continentID)
					.. "\t\t\t},"
			else
				location = string.format("\t\t\tlocation = { x = %.2f, y = %.2f, mapID = %d },", locationX, locationY, locationMapID)
			end
		else
			location = "Unable to determine current map position."
		end
		if hotspotMapID and hotspotX and hotspotY then
			if cx and cy then
				turnIn = "\t\t\t\tcoordinateHotspots = {\n"
					.. string.format("\t\t\t\t\t{ x = %.2f, y = %.2f, mapID = %d, priorityBias = 1, minSwitchYards = 15, visitedRadius = 35 },\n", hotspotX, hotspotY, hotspotMapID)
					.. string.format("\t\t\t\t\t{ x = %.2f, y = %.2f, continentID = %d, priorityBias = 1, minSwitchYards = 15, visitedRadius = 35 },\n", cx * 100, cy * 100, continentID)
					.. "\t\t\t\t},"
			else
				turnIn = string.format("\t\t\t\tcoordinates = { x = %.2f, y = %.2f, mapID = %d },", hotspotX, hotspotY, hotspotMapID)
			end
		else
			turnIn = "\t\t\t\t-- Unable to determine current map position."
		end
		return location, turnIn
	end

	-- Finds the quest's saved starting point in either location format.
	local function CombinedCopySavedLocation(data)
		if type(data) ~= "table" then return end
		if CombinedCopyPoint(data.location) then return data.location end
		if type(data.locations) == "table" then
			for _, point in ipairs(data.locations) do
				if CombinedCopyPoint(point) then return point end
			end
		end
	end

	-- Reports whether the database entry has an authored numeric step.
	local function CombinedCopyHasSteps(data)
		if type(data) ~= "table" then return false end
		for index, step in pairs(data) do
			if type(index) == "number" and index > 0 and index % 1 == 0 and type(step) == "table" then
				return true
			end
		end
		return false
	end

	-- Displays generated text for one copy box, applying the comment option to the turn-in snippet.
	local function SetCombinedCopyText(frame, index, value)
		if index == 3 and frame.comment:GetChecked() then value = CommentContributionLines(value) end
		local box = frame.boxes[index]
		box.copyDisplayValue = value:gsub("|", "||")
		box:SetText(box.copyDisplayValue)
	end

	-- Builds the reusable dialog for copying all saved coordinates of one NPC or object.
	local function CreateQuestEntityLocationFrame()
		local frame = CreateFrame("Frame", "RQEQuestEntityLocationFrame", UIParent, "BackdropTemplate")
		frame:SetPoint("CENTER")
		frame:SetFrameStrata("DIALOG")
		frame:SetClampedToScreen(true)
		frame:SetMovable(true)
		frame:EnableMouse(true)
		frame:RegisterForDrag("LeftButton")
		frame:SetScript("OnDragStart", frame.StartMoving)
		frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
		frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
			edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
			insets = { left = 4, right = 4, top = 4, bottom = 4 } })
		frame:SetBackdropColor(0.025, 0.035, 0.055, 0.98)
		local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		title:SetPoint("TOP", 0, -14)
		title:SetText("NPC and object coordinates")
		local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
		close:SetPoint("TOPRIGHT", -7, -6)
		close:SetSize(22, 22)
		-- Closes the coordinate lookup from its title bar.
		close:SetScript("OnClick", function() frame:Hide() end)
		local label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		label:SetPoint("TOPLEFT", 24, -53)
		label:SetText("ID")
		local input = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
		input:SetPoint("LEFT", label, "RIGHT", 12, 0)
		input:SetSize(115, 24)
		input:SetAutoFocus(false)
		frame.idInput = input
		frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		frame.status:SetPoint("TOPLEFT", 24, -111)
		frame.status:SetJustifyH("LEFT")
		frame.boxes, frame.kindChecks, frame.scopeChecks = {}, {}, {}
		local panels = {}
		local firstHeadingTop, labelSpace, sectionGap, footerSpace = 137, 18, 14, 38

		-- Fit both panels to their wrapped text, sharing the available height when scrolling is needed.
		local function fitCoordinatePanels()
			local width = math.min(850, UIParent:GetWidth() - 36)
			frame:SetWidth(width)
			for _, box in ipairs(frame.boxes) do
				box:SetWidth(math.max(1, width - 78))
				ResizeMacroDatabaseCopy(frame, box, 0)
			end
			local fixedHeight = firstHeadingTop + 2 * labelSpace + sectionGap + footerSpace
			local available = math.max(2, UIParent:GetHeight() - 36 - fixedHeight)
			local pickupHeight = frame.boxes[1]:GetHeight() + 10
			local stepHeight = frame.boxes[2]:GetHeight() + 10
			-- Give the longer field any space the shorter one doesn't use.
			pickupHeight = math.min(pickupHeight, math.max(math.floor(available / 2), available - stepHeight))
			stepHeight = math.min(stepHeight, available - pickupHeight)
			panels[1]:SetHeight(pickupHeight)
			panels[2]:SetHeight(stepHeight)
			frame:SetHeight(fixedHeight + pickupHeight + stepHeight)
		end

		-- Fills known target IDs automatically and builds both snippets from the same saved rows.
		function frame:Lookup(kind, useTarget)
			local lookup = RQE_Contribution and RQE_Contribution.GetQuestEntityLocationRows
			local format = RQE_Contribution and RQE_Contribution.FormatQuestEntityLocations
			local rows, missingTarget, reason
			for key, check in pairs(self.scopeChecks) do check:SetChecked(key == self.scope) end
			if self.scope == "current" and lookup then
				lookup = RQE_Contribution.GetCurrentQuestEntityLocationRows
				if not lookup then reason = "editionUnavailable" end
			end
			if useTarget then
				local _, npcID = TargetNPC()
				if npcID and lookup and format then rows, reason = lookup(kind, npcID) end
				if rows and #rows > 0 then
					self.idInput:SetText(tostring(npcID))
					self.targetFilled = true
					if self.idInput:HasFocus() then self.idInput:HighlightText() end
				else
					missingTarget = rows ~= nil
					rows = nil
					if self.targetFilled then
						self.idInput:SetText("")
					elseif self.kind == kind and self.idInput:GetText() ~= "" then
						return -- Keep the current manual lookup and its copy selection.
					end
					self.targetFilled = false
				end
			elseif kind == "objects" then
				self.targetFilled = false
			end
			self.kind = kind
			for key, checkbox in pairs(self.kindChecks) do checkbox:SetChecked(key == kind) end
			local text = self.idInput:GetText():match("^%s*(.-)%s*$")
			local id = text:match("^%d+$") and tonumber(text)
			local validID = id and id >= 1 and id <= 4294967295
			local who = kind == "npcs" and "NPC" or "object"
			local message, locations, coordinates = nil, "", ""
			if validID and lookup and format and not rows then rows, reason = lookup(kind, id) end
			if reason == "editionUnavailable" then
				message = "Game version filtering is unavailable. Select All versions to view saved coordinates."
			elseif text == "" then
				message = missingTarget and "No coordinates for this target in this view. Enter an NPC ID."
					or (kind == "npcs" and "Enter an NPC ID." or "Enter an object ID.")
			elseif not validID then
				message = "Enter a positive whole-number ID."
			elseif not (lookup and format) then
				message = "Contribution coordinate data is unavailable."
			else
				if #rows > 0 then
					locations, coordinates = format(rows)
					local noun = #rows == 1 and "coordinate" or "coordinates"
					message = ("%d saved %s for %s %d."):format(#rows, noun, who, id)
				else
					message = ("No saved coordinates for %s %d%s."):format(who, id,
						self.scope == "current" and " in this game version" or "")
				end
			end
			self.status:SetText(message)
			self.boxes[1]:SetSnippet(locations)
			self.boxes[2]:SetSnippet(coordinates)
			fitCoordinatePanels()
		end

		for index, key in ipairs({ "npcs", "objects" }) do
			local kind = key
			local check = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
			check:SetSize(24, 24)
			check:SetPoint("LEFT", input, "RIGHT", 22 + (index - 1) * 76, 0)
			local caption = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			caption:SetPoint("LEFT", check, "RIGHT", 2, 0)
			caption:SetText(kind == "npcs" and "NPC" or "Object")
			-- Looks up the active NPC target when switching back from the object catalog.
			check:SetScript("OnClick", function() frame:Lookup(kind, kind == "npcs" and frame.kind ~= kind) end)
			frame.kindChecks[kind] = check
		end

		local previousCaption
		for _, scopeKey in ipairs({ "current", "all" }) do
			local scope = scopeKey
			local check = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
			check:SetSize(24, 24)
			if previousCaption then
				check:SetPoint("LEFT", previousCaption, "RIGHT", 16, 0)
			else
				check:SetPoint("TOPLEFT", 24, -75)
			end
			local caption = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			caption:SetPoint("LEFT", check, "RIGHT", 2, 0)
			caption:SetText(scope == "current" and "Current game version" or "All versions")
			if check.SetHitRectInsets then check:SetHitRectInsets(0, -caption:GetStringWidth() - 2, 0, 0) end
			previousCaption = caption
			-- Refresh both fields for the chosen scope, preserving a manually entered ID.
			check:SetScript("OnClick", function()
				frame.scope = scope
				frame:Lookup(frame.kind, frame.kind == "npcs" and (frame.targetFilled or input:GetText() == ""))
			end)
			frame.scopeChecks[scope] = check
		end

		for index, caption in ipairs({ "Locations", "Coordinates" }) do
			local heading = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			if index == 1 then
				heading:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -firstHeadingTop)
				heading:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -24, -firstHeadingTop)
			else
				heading:SetPoint("TOPLEFT", panels[1], "BOTTOMLEFT", 0, -sectionGap)
				heading:SetPoint("TOPRIGHT", panels[1], "BOTTOMRIGHT", 0, -sectionGap)
			end
			heading:SetJustifyH("LEFT")
			heading:SetText(caption)
			local panel = CreateFrame("Frame", nil, frame, "BackdropTemplate")
			panel:SetPoint("TOPLEFT", heading, "TOPLEFT", 0, -labelSpace)
			panel:SetPoint("TOPRIGHT", heading, "TOPRIGHT", 0, -labelSpace)
			panels[index] = panel
			panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 10 })
			panel:SetBackdropColor(0.04, 0.04, 0.05, 0.92)
			if RQE.UI then RQE.UI:StyleSearchBox(panel) end
			local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
			scroll:SetPoint("TOPLEFT", 5, -5)
			scroll:SetPoint("BOTTOMRIGHT", -25, 5)
			local box = CreateFrame("EditBox", nil, scroll)
			scroll:SetScrollChild(box)
			box:SetMultiLine(true)
			box:SetAutoFocus(false)
			box:SetFontObject("GameFontHighlight")
			box:SetMaxLetters(0)
			box:SetHyperlinksEnabled(false)
			box:SetJustifyV("TOP")
			frame.boxes[index] = box
			-- Fit the focused or unfocused text inside the existing panel without moving it during a copy.
			local function showCopyText(value)
				box:SetText(value)
				ResizeMacroDatabaseCopy(frame, box, panel:GetHeight() - 10)
				box:SetCursorPosition(0)
			end
			-- Shows readable indentation in the preview and keeps the original tabs for copying.
			function box:SetSnippet(value)
				self.copyDisplayValue = value
				local indent = value:match("^\t*")
				self.previewValue = value:sub(#indent + 1):gsub("\n" .. indent, "\n"):gsub("\t", "    ")
				self:SetText(self:HasFocus() and value or self.previewValue)
				self:SetCursorPosition(0)
				scroll:SetVerticalScroll(0)
				if self:HasFocus() then self:HighlightText() end
			end
			-- Selects the full database-indented snippet for Ctrl+C whenever focus enters the field.
			box:SetScript("OnEditFocusGained", function(edit)
				showCopyText(edit.copyDisplayValue or "")
				edit:HighlightText()
			end)
			-- Restores the readable preview after copying or tabbing to the other field.
			box:SetScript("OnEditFocusLost", function(edit) showCopyText(edit.previewValue or "") end)
			-- Selects the complete snippet again on subsequent clicks.
			box:SetScript("OnMouseUp", function(edit)
				if not edit:HasFocus() then edit:SetFocus() end
				edit:HighlightText()
			end)
			-- Restores the generated value if the player tries to edit the copy field.
			box:SetScript("OnTextChanged", function(edit, userInput)
				if userInput then edit:SetText(edit.copyDisplayValue); edit:HighlightText() end
			end)
			local nextIndex = index % 2 + 1
			-- Moves keyboard focus between the two independent copy fields.
			box:SetScript("OnTabPressed", function(edit) edit:ClearFocus(); frame.boxes[nextIndex]:SetFocus() end)
			-- Closes the lookup when Escape is pressed inside a snippet.
			box:SetScript("OnEscapePressed", function() frame:Hide() end)
		end
		-- Refreshes both snippets as the player types without taking focus away from the ID field.
		input:SetScript("OnTextChanged", function(_, userInput)
			if userInput then
				frame.targetFilled = false
				frame:Lookup(frame.kind)
			end
		end)
		-- Selects the location snippet for immediate copying when an ID has a match.
		local function selectLocations()
			if frame.boxes[1].copyDisplayValue ~= "" then input:ClearFocus(); frame.boxes[1]:SetFocus() end
		end
		input:SetScript("OnEnterPressed", selectLocations)
		input:SetScript("OnTabPressed", selectLocations)
		-- Closes the lookup from the ID field.
		input:SetScript("OnEscapePressed", function() frame:Hide() end)
		frame:RegisterEvent("UI_SCALE_CHANGED")
		frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
		-- Refit an open lookup when the available screen space or text wrapping changes.
		frame:SetScript("OnEvent", function(self) if self:IsShown() then fitCoordinatePanels() end end)
		-- Releases focus from every editable region when the window is dismissed.
		frame:SetScript("OnHide", function()
			input:ClearFocus()
			for _, box in ipairs(frame.boxes) do box:ClearFocus() end
		end)
		local hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
		hint:SetPoint("BOTTOMRIGHT", -24, 14)
		hint:SetText("Click a field, then Ctrl+C to copy  |  Esc to close")
		if RQE.UI then
			RQE.UI:StylePanel(frame, 0.98, "menu")
			RQE.UI:StyleIconButton(close, "Close", { size = 22 })
			RQE.UI:StyleSearchBox(input)
		end
		input:SetTextInsets(12, 10, 0, 0)
		RegisterEscape(frame)
		return frame
	end

	-- Opens in NPC mode with the current target's ID or a blank field ready for typing.
	function RQE:ShowQuestEntityLocationLookup()
		if not ContributionLoaded() then return end
		self:CloseQuestFilterMenus()
		if self.QuestReferenceLinkFrame then self.QuestReferenceLinkFrame:Hide() end
		if self.CombinedContributionCopyFrame then self.CombinedContributionCopyFrame:Hide() end
		local frame = self.QuestEntityLocationFrame or CreateQuestEntityLocationFrame()
		self.QuestEntityLocationFrame = frame
		frame.idInput:SetText("")
		frame.targetFilled = false
		frame.scope = "current"
		frame:Show()
		frame:Lookup("npcs", true)
		frame.idInput:SetFocus()
		if frame.targetFilled then frame.idInput:HighlightText() end
		return frame
	end

	-- Validates the database selection and refreshes one or both coordinate snippets.
	function RQE:RefreshCombinedContributionCopy(frame, index)
		if not frame then return end
		local questText = (frame.questIDInput:GetText() or ""):match("^%s*(.-)%s*$")
		local questID = questText:match("^%d+$") and tonumber(questText)
		local data = questID and questID > 0 and self.getQuestData and self.getQuestData(questID)
		local savedLocation = CombinedCopySavedLocation(data)
		local hasSteps = CombinedCopyHasSteps(data)
		local available = savedLocation ~= nil and hasSteps
		local reason
		if questText == "" then reason = "Enter a quest ID to use saved coordinates."
		elseif not questID or questID <= 0 then reason = "Enter a positive whole-number quest ID."
		elseif not data then reason = "No database entry was found for this quest ID."
		elseif not hasSteps then reason = "This database entry has no authored steps."
		elseif not savedLocation then reason = "This database entry has no saved location."
		end
		frame.existing:SetEnabled(available)
		frame.existing:SetAlpha(available and 1 or 0.5)
		frame.existing.label:SetAlpha(available and 1 or 0.5)
		frame.stepInput:SetEnabled(available)
		frame.stepInput:SetAlpha(available and 1 or 0.5)
		frame.stepLabel:SetAlpha(available and 1 or 0.5)
		frame.existingDisabledHover:SetShown(not available)
		frame.stepDisabledHover:SetShown(not available)
		frame.existingHelp = reason or "Use the saved quest location and coordinates from the selected step."
		if not available then frame.existing:SetChecked(false) end
		local stepPoint
		if available and frame.existing:GetChecked() then
			local stepText = (frame.stepInput:GetText() or ""):match("^%s*(.-)%s*$")
			local stepIndex = stepText:match("^%d+$") and tonumber(stepText)
			local step = stepIndex and stepIndex > 0 and data[stepIndex]
			if type(step) ~= "table" then
				reason = "Enter a step index that exists in this quest's database entry."
			elseif not CombinedCopyPoint(step.coordinates) then
				reason = "The selected step has no valid saved coordinates."
			else
				stepPoint = step.coordinates
				reason = "Using saved quest location and step " .. stepIndex .. " coordinates."
			end
			if not stepPoint then frame.existing:SetChecked(false) end
		end
		local location, turnInCoordinates = CombinedContributionCoordinates(stepPoint and savedLocation, stepPoint)
		if not index or index == 1 then SetCombinedCopyText(frame, 1, location) end
		if not index or index == 3 then
			frame.turnInValue = "\t\t\t\t" .. frame.descriptionValue .. "\n" .. turnInCoordinates
			SetCombinedCopyText(frame, 3, frame.turnInValue)
		end
		frame.status:SetText(reason or "")
	end

	-- Recaptures live data for the requested snippet, or for all snippets when no index is supplied.
	local function UpdateCombinedContributionCopy(frame, index)
		if not index then frame.pickupControls:Refresh() end
		if not index or index == 3 then frame.descriptionValue = CombinedTurnInDescription() end
		RQE:RefreshCombinedContributionCopy(frame, index)
	end

	-- Adds a themed update button and selects its refreshed text for copying when clicked.
	local function CreateCombinedCopyUpdateButton(frame, anchor, anchorPoint, yOffset, index)
		local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
		button:SetSize(combinedUpdateWidth, 28)
		button:SetPoint("LEFT", anchor, anchorPoint, combinedUpdateGap, yOffset)
		button:SetText(index and "Update" or "Update All")
		-- Refreshes the requested data and focuses the corresponding copy box.
		button:SetScript("OnClick", function()
			if index == 2 then
				frame.pickupControls:Refresh(true)
				return
			end
			UpdateCombinedContributionCopy(frame, index)
			local box = frame.boxes[index or 1]
			box:SetFocus()
			box:HighlightText()
		end)
		if RQE.UI then RQE.UI:StyleTextButton(button) end
	end

	-- Opens a three-region copy frame with a comment toggle for the turn-in description and coordinates.
	function RQE:ShowCombinedContributionCopy()
		if not ContributionLoaded() then return end
		self:CloseQuestFilterMenus()
		if self.QuestReferenceLinkFrame then self.QuestReferenceLinkFrame:Hide() end
		if self.QuestEntityLocationFrame then self.QuestEntityLocationFrame:Hide() end
		local frame = self.CombinedContributionCopyFrame
		if not frame then
			frame = CreateFrame("Frame", "RQECombinedContributionCopyFrame", UIParent, "BackdropTemplate")
			frame:SetPoint("CENTER")
			frame:SetFrameStrata("DIALOG")
			frame:SetClampedToScreen(true)
			frame:SetMovable(true)
			frame:EnableMouse(true)
			frame:RegisterForDrag("LeftButton")
			frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8",
				edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
				insets = { left = 4, right = 4, top = 4, bottom = 4 } })
			frame:SetBackdropColor(0.025, 0.035, 0.055, 0.98)
			frame.title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			frame.title:SetPoint("TOP", 0, -14)
			frame.title:SetText("Quest contribution snippets")
			frame.boxes = {}
			local labels = { "Locations", "Pickup NPC/object", "Turn-in description and coordinates" }
			local heights = { 88, 80, 150 }
			local previous
			for index, labelText in ipairs(labels) do
				local label = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
				if previous then
					label:SetPoint("TOPLEFT", previous, "BOTTOMLEFT", -4, -16)
				else
					label:SetPoint("TOPLEFT", frame, "TOPLEFT", 24, -46)
				end
				label:SetText(labelText)
				local box = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
				box:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 4, -8)
				box:SetHeight(heights[index])
				box:SetMultiLine(true)
				box:SetAutoFocus(false)
				box:SetFontObject("GameFontHighlight")
				box:SetMaxLetters(0)
				box:SetHyperlinksEnabled(false)
				frame.boxes[index] = box
				local nextIndex = index % #labels + 1
				-- Selects only this region when the player clicks or tabs into it.
				box:SetScript("OnEditFocusGained", function(selfBox) selfBox:HighlightText() end)
				-- Keeps a mouse click on the copy region ready for Ctrl+C.
				box:SetScript("OnMouseUp", function(selfBox) selfBox:HighlightText() end)
				-- Restores generated text if the player types into a copy-only region.
				box:SetScript("OnTextChanged", function(selfBox, userInput)
					if userInput and selfBox:GetText() ~= selfBox.copyDisplayValue then
						selfBox:SetText(selfBox.copyDisplayValue)
						selfBox:HighlightText()
					end
				end)
				-- Moves focus to the next independent copy region.
				box:SetScript("OnTabPressed", function(selfBox)
					selfBox:ClearFocus()
					local nextBox = frame.boxes[nextIndex]
					nextBox:SetFocus()
					nextBox:HighlightText()
				end)
				-- Closes the combined copy frame on Escape.
				box:SetScript("OnEscapePressed", function() frame:Hide() end)
				if self.UI then self.UI:StyleSearchBox(box) end
				box:SetTextInsets(12, 10, 6, 4)
				CreateCombinedCopyUpdateButton(frame, box, "RIGHT", 0, index)
				previous = box
				if index == 2 then
					-- Updates only the middle copy box and selects it when the player applies a draft.
					frame.pickupControls = self:CreateContributionPickupControls(frame, false, function(_, text, selectResult)
						SetCombinedCopyText(frame, 2, text)
						if selectResult then box:SetFocus() end
						if box:HasFocus() then box:HighlightText() end
					end)
					frame.pickupControls:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -10)
					frame.pickupControls:SetPoint("TOPRIGHT", box, "BOTTOMRIGHT", 0, -10)
					previous = frame.pickupControls
				end
			end
			frame.comment = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
			frame.comment:SetSize(24, 24)
			frame.comment:SetPoint("TOPLEFT", frame.boxes[3], "BOTTOMLEFT", -4, -12)
			frame.comment.label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.comment.label:SetPoint("LEFT", frame.comment, "RIGHT", 4, 0)
			frame.comment.label:SetText("Comment out turn-in lines")
			-- Regenerates the third copy region when the comment mode changes.
			frame.comment:SetScript("OnClick", function()
			SetCombinedCopyText(frame, 3, frame.turnInValue)
				local box = frame.boxes[3]
				box:SetFocus()
				box:HighlightText()
			end)
			frame.existing = CreateFrame("CheckButton", nil, frame, "UICheckButtonTemplate")
			frame.existing:SetSize(24, 24)
			frame.existing:SetPoint("TOPLEFT", frame.comment, "TOPLEFT", 240, 0)
			frame.existing.label = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			frame.existing.label:SetPoint("LEFT", frame.existing, "RIGHT", 4, 0)
			frame.existing.label:SetText("Use existing DB coordinates")
			-- Applies a saved quest location and step coordinate when both inputs are valid.
			frame.existing:SetScript("OnClick", function() RQE:RefreshCombinedContributionCopy(frame) end)
			-- Explains the saved-coordinate option when it is available.
			frame.existing:SetScript("OnEnter", function(control)
				GameTooltip:SetOwner(control, "ANCHOR_RIGHT")
				GameTooltip:SetText(frame.existingHelp, 1, 1, 1, 1, true)
				GameTooltip:Show()
			end)
			-- Hides the saved-coordinate help when the pointer leaves the checkbox.
			frame.existing:SetScript("OnLeave", function() GameTooltip:Hide() end)
		local questRowOffset, questRowHeight = -50, 22
		frame.questIDLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		frame.questIDLabel:SetSize(58, questRowHeight)
		frame.questIDLabel:SetPoint("TOPLEFT", frame.boxes[3], "BOTTOMLEFT", -4, questRowOffset)
			frame.questIDLabel:SetText("Quest ID")
			frame.questIDInput = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
		frame.questIDInput:SetSize(120, questRowHeight)
			frame.questIDInput:SetPoint("LEFT", frame.questIDLabel, "RIGHT", 8, 0)
			frame.questIDInput:SetAutoFocus(false)
			frame.questIDInput:SetMaxLetters(12)
			-- Enables existing coordinates only when the entered quest has authored steps.
			frame.questIDInput:SetScript("OnTextChanged", function(_, userInput)
				if userInput then RQE:RefreshCombinedContributionCopy(frame) end
			end)
			-- Applies a completed quest ID without closing the copy frame.
			frame.questIDInput:SetScript("OnEnterPressed", function()
				RQE:RefreshCombinedContributionCopy(frame)
			end)
			-- Closes the combined copy frame on Escape from the quest ID field.
			frame.questIDInput:SetScript("OnEscapePressed", function() frame:Hide() end)
			frame.stepLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		frame.stepLabel:SetSize(76, questRowHeight)
			frame.stepLabel:SetPoint("LEFT", frame.questIDInput, "RIGHT", 36, 0)
			frame.stepLabel:SetText("Step index")
			frame.stepInput = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
		frame.stepInput:SetSize(70, questRowHeight)
			frame.stepInput:SetPoint("LEFT", frame.stepLabel, "RIGHT", 8, 0)
			frame.stepInput:SetAutoFocus(false)
			frame.stepInput:SetMaxLetters(5)
			-- Rebuilds saved-coordinate snippets when the selected step changes.
			frame.stepInput:SetScript("OnTextChanged", function(_, userInput)
				if userInput then RQE:RefreshCombinedContributionCopy(frame) end
			end)
			-- Applies the selected step without closing the copy frame.
			frame.stepInput:SetScript("OnEnterPressed", function()
				RQE:RefreshCombinedContributionCopy(frame)
			end)
			-- Closes the combined copy frame on Escape from the step field.
			frame.stepInput:SetScript("OnEscapePressed", function() frame:Hide() end)
		CreateCombinedCopyUpdateButton(frame, frame.boxes[3], "BOTTOMRIGHT", questRowOffset - questRowHeight / 2)
			frame.status = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
			frame.status:SetPoint("TOPLEFT", frame.questIDLabel, "BOTTOMLEFT", 0, -7)
			frame.status:SetJustifyH("LEFT")
			for _, detail in ipairs({
				{ key = "existingDisabledHover", anchor = frame.existing, width = 230 },
				{ key = "stepDisabledHover", anchor = frame.stepLabel, width = 175 },
			}) do
				local hover = CreateFrame("Frame", nil, frame)
				hover:SetSize(detail.width, 26)
				hover:SetPoint("LEFT", detail.anchor, "LEFT", 0, 0)
				hover:SetFrameLevel(frame:GetFrameLevel() + 10)
				hover:EnableMouse(true)
				-- Explains why the saved-coordinate control is currently unavailable.
				hover:SetScript("OnEnter", function(control)
					GameTooltip:SetOwner(control, "ANCHOR_RIGHT")
					GameTooltip:SetText(frame.existingHelp, 1, 1, 1, 1, true)
					GameTooltip:Show()
				end)
				-- Hides the unavailable-control help when the pointer leaves it.
				hover:SetScript("OnLeave", function() GameTooltip:Hide() end)
				hover:Hide()
				frame[detail.key] = hover
			end
			frame.hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
			frame.hint:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -24, 20)
			frame.hint:SetText("Click a field, then Ctrl+C to copy  |  Esc to close")
			frame.closeButton = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
			frame.closeButton:SetSize(22, 22)
			frame.closeButton:SetPoint("TOPRIGHT", -7, -6)
			-- Closes the combined contribution copy frame.
			frame.closeButton:SetScript("OnClick", function() frame:Hide() end)
			frame:SetScript("OnDragStart", frame.StartMoving)
			-- Stops moving the frame when dragging ends.
			frame:SetScript("OnDragStop", function() frame:StopMovingOrSizing() end)
			-- Releases edit-box focus when the combined frame closes.
			frame:SetScript("OnHide", function()
				for _, box in ipairs(frame.boxes) do box:ClearFocus() end
				frame.questIDInput:ClearFocus()
				frame.stepInput:ClearFocus()
				frame.pickupControls:ClearInputFocus()
			end)
			if self.UI then
				self.UI:StylePanel(frame, 0.98, "menu")
				self.UI:StyleIconButton(frame.closeButton, "Close", { size = 22 })
				self.UI:StyleSearchBox(frame.questIDInput)
				self.UI:StyleSearchBox(frame.stepInput)
			end
			frame.questIDInput:SetTextInsets(12, 10, 0, 0)
			frame.stepInput:SetTextInsets(12, 10, 0, 0)
			RegisterEscape(frame)
			self.CombinedContributionCopyFrame = frame
		end
		frame:SetSize(math.min(960, UIParent:GetWidth() - 40), 605 + frame.pickupControls:GetHeight())
		frame.comment:SetChecked(false)
		frame.existing:SetChecked(false)
		frame.questIDInput:SetText("")
		frame.stepInput:SetText("")
		frame.status:SetWidth(frame:GetWidth() - 48)
		local boxWidth = frame:GetWidth() - 60 - combinedUpdateWidth - combinedUpdateGap
		for _, box in ipairs(frame.boxes) do
			box:SetWidth(boxWidth)
		end
		frame.pickupControls:Reset()
		UpdateCombinedContributionCopy(frame)
		frame:Show()
		frame.boxes[1]:SetFocus()
		frame.boxes[1]:HighlightText()
		return frame
	end

	-- Chooses an NPC button label appropriate to the description template.
	local function DescriptionNPCButtonLabel(name, objectPlaceholder)
		if objectPlaceholder == "OBJECT/NPC" then return "Target NPC" end
		if name:find("^Kill") or name == "Defeat & Loot" then return "Kill target" end
		if name:find("^Speak") then return "Speak target" end
		if name:find("^Weaken") then return "Weaken target" end
		if name:find("Interact") then return "Interact target" end
		return "NPC target"
	end

	-- Returns the authored NPC name once it can be used by a targeting command.
	local function MatchingDescriptionNPCName(state)
		local name = IsDescriptionNPCMode(state.targetMode) and state.npcDraft and state.npcDraft.name or state.matchingNPCName
		name = name and name:match("^%s*(.-)%s*$")
		if name == "" or (name and name:find("%c")) then return nil end
		return name
	end

	-- Checks whether the author has entered an ID or name for the selected object.
	local function HasCastSpellObjectTarget(state)
		local draft = state.targetMode ~= "npc" and state.objectDraft
		return draft and ((draft.id and draft.id:find("%S")) or (draft.name and draft.name:find("%S")))
	end

	-- Builds the spell description outline with the selected action source and any authored target.
	local function CastSpellDescriptionOutline(state)
		local spell = "{spell:SPELLID:SPELL}"
		local description
		if state.castSpellSource == "actionBar" then
			description = ("Use Button |cFFffcc33#%s:|r %s"):format(state.castSpellActionButton or "NUMBER", spell)
		elseif state.castSpellSource == "player" then
			description = (state.castSpellVerb == "use" and "Use " or "Cast ") .. spell
		else
			description = "Cast " .. spell .. " (extra action button)"
		end
		if HasCastSpellObjectTarget(state) or (state.targetMode == "npc" and MatchingDescriptionNPCName(state)) then
			local count = state.quantityPlaceholder or "|cFFffcc33{objectiveRemaining}|r"
			description = description .. " on " .. count .. " " .. descriptionTargetMarker
		end
		return description .. " at SUBZONE, ZONE."
	end

	local turnInAddonInstruction = "by selecting the questID/questName in the RQE addon frame."

	-- Returns copyable Lua and the unescaped body used by the description preview.
	local function RenderContributionDescription(state)
		if state.needsItemName and not state.itemName then return "" end
		if state.followUpStatus then return "" end
		if state.inventoryCount then
			if not state.itemName then return "" end
			local mint = RQE.FontColorOptions["Pale Mint"].hex
			return ("|cFF%s{inventoryCount:%d}|r {item:%d:%s}"):format(mint, state.itemID, state.itemID, state.itemName)
		end
		if state.targetMode and state.targetMode ~= "addon" and not state.targetReference then return "" end
		local description = state.castSpellSource and CastSpellDescriptionOutline(state)
			or (state.purchaseSource == "auction" and state.auctionText or state.text)
		if state.targetMode == "npcOrAddon" then
			description = description:gsub("%.$", "") .. " or " .. turnInAddonInstruction
		elseif state.targetMode == "addon" then
			description = "Turn in the quest " .. turnInAddonInstruction
		end
		if state.weakenAction then
			local target = "{npc:NPCID:" .. (state.npcPlaceholder or "NPCTARGET") .. "}"
			local reference
			if state.weakenAction == "item" then
				reference = state.itemID and state.itemName
					and ("{item:%d:%s}"):format(state.itemID, state.itemName) or weakenItemPlaceholder
			elseif state.weakenAction == "spell" then
				reference = state.spellID and ("{spell:%d:%s}"):format(state.spellID, state.spellName or "SPELLNAME")
					or weakenSpellPlaceholder
			end
			if reference and state.weakenRequireShift then reference = reference .. " (Holding Shift)" end
			local omitCount = not state.useObjectiveRemaining and state.quantity == 1
			description = WeakenWithFollowUp(target, state.health, state.weakenAction, reference, omitCount)
		end
		if state.hasQuantity and (state.quantityOnly or state.quantityPlaceholder) then
			local quantity = state.useObjectiveRemaining and "{objectiveRemaining}" or tostring(state.quantity or "##")
			local quantityCode = "|cFFffcc33" .. quantity .. "|r"
			if state.quantityOnly then return quantityCode end
			if state.omitSingleCount and not state.useObjectiveRemaining and state.quantity == 1 then
				description = description:gsub(state.quantityPlaceholder .. " ", "", 1)
			else
				-- Replaces the template count before inserting names or other user-supplied text.
				description = description:gsub(state.quantityPlaceholder, function()
					return quantityCode
				end)
			end
		end
		-- Uses the existing fallback label for the near-body action when no item ID is entered.
		description = description:gsub("{item:71967:item}", function()
			return "{item:71967:" .. state.nearBodyItemLabel .. "}"
		end, 1)
		if not state.weakenAction and (state.itemID or state.itemName) then
			-- Replaces the template's item slot before adding any user-authored names or notes.
			description = description:gsub("{item:%d+:[^}]+}", function(reference)
				local sourceID, sourceName = reference:match("{item:(%d+):([^}]+)}")
				return "{item:" .. (state.itemID or sourceID) .. ":" .. (state.itemName or sourceName) .. "}"
			end, 1)
		end
		if state.hasObjectItemOption and state.useObjectItem then
			description = RQE.API.RewriteGroundCollectionReference(description, {
				useObjectItem = true, objectKey = state.objectID, objectName = state.objectName,
				is3D = state.use3DObject, allowPlaceholder = true,
			}) or description
		end
		if not state.weakenAction and (state.spellID or state.spellName) then
			-- Replaces the spell placeholder with the selected spell reference.
			description = description:gsub("{spell:SPELLID:SPELL}", function()
				return "{spell:" .. (state.spellID or "SPELLID") .. ":" .. (state.spellName or "SPELL") .. "}"
			end)
		end
		-- Fills the authored location before adding references or user text.
		description = description:gsub("SUBZONE, ZONE", function() return state.location end)
		if state.npcPlaceholder then
			local fallback = state.npcPlaceholder == "NPC" and "NPC" or "NPCNAME"
			local npcReference = state.npcReference or "{npc:NPCID:" .. fallback .. "}"
			-- Inserts the selected NPC without interpreting characters in its name as replacements.
			description = description:gsub("{npc:NPCID:" .. state.npcPlaceholder .. "}", function() return npcReference end)
		end
		if state.hasNearbyObject then
			local tag = state.use3DObject and "object3d" or "object"
			local key = state.objectID and state.objectID ~= "" and state.objectID or "OBJECTID"
			local name = state.objectName and state.objectName ~= "" and state.objectName or "OBJECTNAME"
			-- Insert the nearby object last so its name cannot be interpreted as another template field.
			description = description:gsub(state.objectPlaceholder, function()
				return string.format("{%s:%s:%s}", tag, key, name)
			end, 1)
		elseif state.objectValue and state.objectPlaceholder then
			-- Returns the object value.
			description = description:gsub(state.objectPlaceholder, function() return state.objectValue end)
		end
		if state.targetMode and state.targetReference then
			-- Insert the selected reference literally, including punctuation and percent signs in names.
			description = description:gsub(descriptionTargetMarker, function() return state.targetReference end, 1)
		end
		if state.dialogue and state.dialogue ~= "" then
			description = description:gsub("%.$", "") .. ' and select "' .. state.dialogue .. '".'
		end
		if state.followUpItem then
			local item = state.followUpItem
			local target = state.lootPreset == "count" and "the fallen enemies" or "the fallen target"
			description = description .. ("\n\nUse {item:%d:%s} near %s."):format(item.id, item.name, target)
		end
		if state.waypoint then
			local point = state.waypoint
			local title = state.waypointTitle or "Waypoint"
			description = ('|cFF00ff00%s @|r {coords:%.2f,%.2f,%d;waypointTitle:"%s"}.\n\n'):format(
				title, point.x, point.y, point.mapID, title) .. description
		end
		if state.note and state.note ~= "" then
			description = description .. "\n\n|cFFFF3333" .. state.note .. "|r"
		end
		return 'description = "' .. EscapeLuaString(description) .. '",', description
	end

	local matchingDescriptionRecipes = {
		["Interact with NPC"] = "Interact Macro",
		["Kill Mob +Use Item near body"] = "Kill and Use Item Macro",
		["Kill Mobs"] = "Kill macro",
		["Speak with NPC"] = "Speak with Target Macro",
		["Turn In Quest"] = "Turn In Quest Macro",
		["Use ITEM at LOCATION"] = "Simple Use Macro",
		["Weaken NPC"] = "Weaken Target Macro",
	}

	-- Checks whether this description and target type support automatic macro selection.
	function RQE:CanResolveContributionDescriptionMacro(state)
		local name = state and state.descriptionTemplateName
		if name == "Turn In Quest" then return IsDescriptionNPCMode(state.targetMode) end
		return matchingDescriptionRecipes[name] ~= nil or name == "Cast Spell on Object/NPC" or name == "Defeat & Loot"
			or name == "Look/Interact with Object near NPC" or name == "Purchase Item from Merchant/Auction House"
			or name == "Use Item on Object/NPC"
	end

	-- Looks up the original recipe, reusing a cached template list when the caller provides it.
	local function MatchingDescriptionRecipe(state, name)
		if state.matchingRecipes then return state.matchingRecipes[name] end
		local getTemplates = RQE_Contribution and RQE_Contribution.GetStepEditorMacroTemplates
		if not getTemplates then return nil end
		for _, recipe in ipairs(getTemplates()) do
			if recipe.name == name then return recipe end
		end
	end

	-- Resolves the selected spell action and its tooltip metadata for a single macroArray entry.
	local function ResolveMatchingCastSpellMacro(state, npc)
		local spellID = tonumber(state.spellID)
		if not spellID or spellID < 1 or spellID % 1 ~= 0 or not state.spellName then
			return nil, "Enter a spell ID to generate the macro."
		end
		local source = state.castSpellSource or "extra"
		local command, hint
		if source == "extra" then
			command = "/click ExtraActionButton1"
			if npc then command = "#showtooltip\n/tar " .. npc .. "\n/tm 0\n/tm ~2\n" .. command end
			if HasCastSpellObjectTarget(state) then hint = "Aim the extra action at the object if a targeting cursor appears." end
		else
			if source == "actionBar" then
				local button = tonumber(state.castSpellActionButton)
				if not button or button < 1 or button > 12 or button % 1 ~= 0 then
					return nil, "Enter an action bar button number from 1 to 12."
				end
				command = "/click ActionButton" .. button
			else
				local verb = state.castSpellVerb == "use" and "use" or "cast"
				command = "/" .. verb .. " " .. state.spellName
			end
			local targeting = npc and ("/tar " .. npc .. "\n/cleartarget [dead]\n/tm 0\n/tm ~7\n") or ""
			command = "#showtooltip\n" .. targeting .. command
			if HasCastSpellObjectTarget(state) then hint = "Aim the ability at the object if a targeting cursor appears." end
		end
		local entry = {
			macro = command, spellIDTooltip = spellID,
			iconFileID = state.spellIconFileID and tostring(state.spellIconFileID) or nil,
		}
		return { body = command, macroArray = { entry } }, nil, hint
	end

	-- Resolves a description's macro commands, saved macro type, and any message for the author.
	function RQE:ResolveContributionDescriptionMacro(state)
		if not self:CanResolveContributionDescriptionMacro(state) then
			return nil, "No matching macro is available for this description and target."
		end
		local description = state.descriptionTemplateName
		if state.targetMode and not state.targetReference then
			return nil, "Correct the target fields to generate the macro."
		end
		local objectTarget = state.targetMode and not IsDescriptionNPCMode(state.targetMode)
		local npc = MatchingDescriptionNPCName(state)
		local recipeName = matchingDescriptionRecipes[description]
		local itemID, itemName = state.itemID, state.itemName
		local useObjectiveRemaining, hint

		if description == "Cast Spell on Object/NPC" then
			return ResolveMatchingCastSpellMacro(state, not objectTarget and npc)
		elseif description == "Defeat & Loot" then
			if state.followUpStatus then return nil, state.followUpStatus end
			if state.followUpItem then
				recipeName = "Kill and Use Item Macro"
				itemID, itemName = state.followUpItem.id, state.followUpItem.name
			else
				recipeName = "Kill macro"
			end
		elseif description == "Look/Interact with Object near NPC" then
			local hasObject = state.objectID and state.objectID ~= "" or state.objectName and state.objectName ~= ""
			recipeName = hasObject and "Interact with Object near NPC Macro" or "Look At/Near NPC"
		elseif description == "Purchase Item from Merchant/Auction House" then
			local auction = state.purchaseSource == "auction"
			recipeName = auction and "Auction House Purchase Macro" or "Merchant Buy Macro"
			if not itemID or not itemName then
				return nil, state.itemLookupStatus or "Enter an item ID to generate the macro."
			end
			if not auction and not npc then return nil, "Choose a merchant NPC to generate the macro." end
			useObjectiveRemaining = auction and state.useObjectiveRemaining
			if not useObjectiveRemaining and not state.quantity then
				return nil, "Enter a fixed quantity to generate the macro."
			end
		elseif description == "Use Item on Object/NPC" then
			recipeName = objectTarget and "Simple Use Macro" or "Use on Target Macro"
			if objectTarget then hint = "Use the macro, then click the object if a targeting cursor appears." end
		end

		local template = MatchingDescriptionRecipe(state, recipeName)
		if not template then return nil, "The matching macro template is unavailable." end
		local primary = template.primaryNpcPlaceholder
		if primary and not npc then return nil, "Choose an NPC target to generate the macro." end
		if template.hasGossip and state.matchingGossipError then return nil, state.matchingGossipError end
		local body = ContributionPurchaseMacroBody(template.body, useObjectiveRemaining)
		if recipeName == "Simple Use Macro" or recipeName == "Use on Target Macro" then
			body = body:gsub("^#showtooltip\n", "#showtooltip item:ITEMID\n", 1)
		end
		if description == "Weaken NPC" and state.weakenAction ~= "interact" then
			local condition = state.weakenRequireShift and "[mod:shift,@target,exists,nodead]" or "[@target,exists,nodead]"
			if state.weakenAction == "item" then
				body = body .. "\n/use " .. condition .. " item:ITEMID"
			elseif state.weakenAction == "spell" then
				if not state.spellID or not state.spellName then return nil, "Enter a spell ID to generate the macro." end
				body = body .. "\n/cast " .. condition .. " SPELLNAME"
			end
			if state.weakenRequireShift then
				hint = state.health and ("Hold Shift for the follow-up when the target reaches %d%% health."):format(state.health)
					or "Hold Shift for the follow-up once the target is weakened."
			end
		end
		local idKind = MacroBodyIDKind(body)
		if idKind == "item" and (not itemID or not itemName) then
			return nil, state.itemLookupStatus or "Enter an item ID to generate the macro."
		end
		local commands = BuildContributionMacroBody({
			body = body, idKind = idKind, itemID = itemID, itemName = itemName, spellName = state.spellName,
			quantity = state.purchaseSource and state.quantity, primary = primary, npcValues = primary and { [primary] = npc } or {},
			gossipOptions = state.matchingGossipOptions or "0",
		})
		return { body = commands, recipeName = recipeName }, nil, hint
	end

	-- Converts the shared result to the flyout's copyable database format and raw preview text.
	local function RenderMatchingDescriptionMacro(state)
		local macro, message, hint = RQE:ResolveContributionDescriptionMacro(state)
		if not macro then return "", message, hint end
		if not macro.macroArray then return RQE.FormatMacroForDatabase(macro.body), nil, hint, macro.body end
		local entry = macro.macroArray[1]
		local iconField = entry.iconFileID
			and (', iconFileID = "%s"'):format(EscapeLuaString(entry.iconFileID)) or ""
		local value = ('\t\t\t\tmacroArray = {\n\t\t\t\t\t{ macro = "%s", spellIDTooltip = %d%s },\n\t\t\t\t},')
			:format(EscapeLuaString(entry.macro), entry.spellIDTooltip, iconField)
		return value, nil, hint, macro.body
	end

	-- Updates the separate read-only macro line while preserving the author's focus.
	local function RefreshMatchingDescriptionMacro(frame)
		local state, ui = frame.descriptionState, frame.descriptionFlyout
		if not (ui and state.flyout and state.showMatchingMacro and RQE:CanResolveContributionDescriptionMacro(state)) then return end
		local value, message, hint, body = RenderMatchingDescriptionMacro(state)
		local box = ui.matchingMacroCopy
		local oldCopyHeight = box:GetHeight()
		box.copyDisplayValue = value:gsub("|", "||")
		box:SetText(box.copyDisplayValue)
		ResizeMacroDatabaseCopy(frame, box)
		box:SetShown(value ~= "")
		if value == "" then box:ClearFocus()
		elseif box:HasFocus() then box:HighlightText() end
		ui.matchingMacroStatus:SetText(message or "")
		ui.matchingMacroStatus:SetShown(value == "")
		ui.matchingMacroHint:SetText(hint or "")
		local hasHint = value ~= "" and hint ~= nil
		local hasPreview = value ~= "" and body ~= nil
		local previewHeightChange = SetMacroCommandPreview(frame, ui.matchingMacroPreview,
			ui.matchingMacroPreviewContent, ui.matchingMacroPreviewText, body)
		if hasHint ~= (state.matchingMacroHasHint == true) or box:GetHeight() ~= oldCopyHeight
			or hasPreview ~= (state.matchingMacroHasPreview == true) or previewHeightChange ~= 0 then
			state.matchingMacroHasHint = hasHint
			state.matchingMacroHasPreview = hasPreview
			LayoutDescriptionFlyout(frame)
		end
	end

	-- Refreshes the description copy without moving keyboard focus during automatic or live field updates.
	function RQE:RefreshContributionDescriptionCopy(frame, keepFocus)
		local state = frame and frame.descriptionState
		if not state or not frame:IsShown() then return end
		local value, body = RenderContributionDescription(state)
		SetReferenceCopyValue(frame, value)
		SetDescriptionFlyoutPreview(frame, body)
		RefreshMatchingDescriptionMacro(frame)
		if state.flyout and frame.editBox:HasFocus() then frame.editBox:HighlightText() end
		local lookupStatus = state.itemLookupStatus or state.followUpStatus
		if lookupStatus then frame.macroStatus:SetText(lookupStatus) end
		if not keepFocus then
			SelectReferenceText(frame)
			QueueReferenceSelection(frame)
		end
	end

	-- Rebuilds the selected target link from its editable fields, retaining an invalid draft for correction.
	function RQE:UpdateContributionDescriptionTarget(frame, keepFocus)
		local state = frame and frame.descriptionState
		if not state or not state.targetMode or state.targetMode == "addon" then return end
		local isNPC = IsDescriptionNPCMode(state.targetMode)
		local draft = isNPC and state.npcDraft or state.objectDraft
		local idInput, nameInput = frame.descriptionTargetIDInput, frame.descriptionTargetNameInput
		draft.id, draft.name = idInput:GetText(), nameInput:GetText()
		local id, name
		if isNPC then
			id = draft.id:match("^%s*(.-)%s*$")
			name = draft.name:match("^%s*(.-)%s*$")
			if id ~= "" and (not id:match("^%d+$") or tonumber(id) < 1) then
				frame.macroStatus:SetText("Enter a positive whole-number NPC ID.")
				id = nil
			elseif name:find("[{}\r\n]") then
				frame.macroStatus:SetText("NPC name cannot contain braces or line breaks.")
				id = nil
			end
		else
			id, name = ReadContributionObjectFields(frame, idInput, nameInput, state.targetMode == "object3d")
		end
		if not id then
			state.targetReference = nil
			SetReferenceCopyValue(frame, "")
			SetDescriptionFlyoutPreview(frame)
			RefreshMatchingDescriptionMacro(frame)
			return
		end
		if isNPC and id == "" and not draft.seenID and name ~= "" and name == draft.seenName then
			state.targetReference = name
		else
			if id == "" then id = isNPC and "NPCID" or "OBJECTID" end
			if name == "" then name = isNPC and state.targetNPCDefault or "OBJECTNAME" end
			state.targetReference = string.format("{%s:%s:%s}", isNPC and "npc" or state.targetMode, id, name)
		end
		frame.macroStatus:SetText("")
		self:RefreshContributionDescriptionCopy(frame, keepFocus)
	end

	-- Switches target format while keeping typed object fields apart from automatic NPC updates.
	function RQE:SetContributionDescriptionTargetMode(frame, mode)
		local state = frame and frame.descriptionState
		local check = frame and frame.descriptionTargetModes and frame.descriptionTargetModes[mode]
		local turnIn = state and state.descriptionTemplateName == "Turn In Quest"
		if not state or not state.targetMode or not check or (check.turnInOnly and not turnIn) then return end
		if state.targetMode == mode then
			frame.descriptionTargetModes[mode]:SetChecked(true)
			return
		end
		state.targetMode = mode
		ShowDescriptionTargetFields(frame)
		local isNPC = IsDescriptionNPCMode(mode)
		local title = state.castSpellMacroOnly and "Macro template" or "Description template"
		frame.questTitle:SetText(isNPC and state.npcDraft.name ~= "" and state.npcDraft.name or title)
		frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
		if mode == "addon" then
			state.targetReference = nil
			frame.macroStatus:SetText("")
			self:RefreshContributionDescriptionCopy(frame, true)
		elseif isNPC then
			local name, id = TargetNPC(true)
			if name ~= state.npcDraft.seenName or id ~= state.npcDraft.seenID then
				self:UpdateContributionDescriptionNPC(frame, true)
			else
				self:UpdateContributionDescriptionTarget(frame, true)
			end
		else
			self:UpdateContributionDescriptionTarget(frame, true)
		end
		if turnIn then LayoutDescriptionFlyout(frame) end
	end

	-- Refreshes the description's target, using its name alone or restoring placeholders when needed.
	function RQE:UpdateContributionDescriptionNPC(frame, keepFocus)
		local state = frame and frame.descriptionState
		if not state or not state.hasNPCButton or (state.targetMode and not IsDescriptionNPCMode(state.targetMode)) then return end
		local name, npcID = TargetNPC(true)
		local reference = name and (npcID and string.format("{npc:%d:%s}", npcID, name) or name) or nil
		if state.targetMode then
			state.npcDraft.id, state.npcDraft.name = npcID and tostring(npcID) or "", name or ""
			state.npcDraft.seenName, state.npcDraft.seenID = name, npcID
			state.targetReference = reference or "{npc:NPCID:" .. state.targetNPCDefault .. "}"
			ShowDescriptionTargetFields(frame)
		end
		state.followTargetNPC = true
		if state.hasNPC then state.npcReference = reference end
		state.matchingNPCName = name
		if state.objectPlaceholder == "OBJECT/NPC" then
			state.objectValue = reference
			if not keepFocus then frame.macroObjectInput:SetText("") end
		end
		frame.questTitle:SetText(name or (state.castSpellMacroOnly and "Macro template" or "Description template"))
		frame.questTitle:SetHeight(frame.questTitle:GetStringHeight())
		frame.macroStatus:SetText(name and ("Updated NPC: " .. name)
			or "No readable NPC target; restored the template placeholder.")
		self:RefreshContributionDescriptionCopy(frame, keepFocus)
	end

	-- Updates the contribution description ID.
	function RQE:UpdateContributionDescriptionID(frame)
		local state = frame and frame.descriptionState
		if not state or not state.idKind then return end
		if state.idKind == "item" then return UpdateContributionNamedItem(frame, true) end
		local id = tonumber(frame.macroIDInput:GetText())
		if not id or id < 1 or id % 1 ~= 0 then
			frame.macroStatus:SetText("Enter a positive whole-number " .. state.idKind .. " ID.")
			if state.castSpellSource then
				state.spellID, state.spellName, state.spellIconFileID = nil, nil, nil
				self:RefreshContributionDescriptionCopy(frame, true)
			end
			return
		end
		state.spellID, state.spellName, state.spellIconFileID = id, nil, nil
		if RQE.API.GetSpellPresentation then
			local spellName, iconID = RQE.API.GetSpellPresentation(id)
			if type(spellName) == "string" and spellName ~= "" then state.spellName = spellName end
			if state.castSpellSource then state.spellIconFileID = iconID end
		end
		frame.macroStatus:SetText(state.spellName and ("Updated spell: " .. state.spellName)
			or "Spell name unavailable; the ID was updated.")
		self:RefreshContributionDescriptionCopy(frame)
	end

	-- Resets the description count and enables manual entry when the remaining-objective option is unchecked.
	function RQE:UpdateContributionDescriptionQuantityMode(frame)
		local state = frame and frame.descriptionState
		if not state or not state.hasQuantity or state.purchaseSource == "merchant" then return end
		state.useObjectiveRemaining = frame.descriptionQuantityMode:GetChecked() == true
		state.quantity = nil
		frame.macroQuantityInput:SetText("")
		frame.macroQuantityInput:SetEnabled(not state.useObjectiveRemaining)
		frame.macroQuantityButton:SetEnabled(not state.useObjectiveRemaining)
		frame.macroQuantityRow:SetAlpha(state.useObjectiveRemaining and 0.5 or 1)
		frame.macroStatus:SetText(state.useObjectiveRemaining and "Using the literal {objectiveRemaining} token."
			or "Enter a positive whole-number quantity, or keep ## as a placeholder.")
		self:RefreshContributionDescriptionCopy(frame)
	end

	-- Updates the manual description count without interrupting typing when requested.
	function RQE:UpdateContributionDescriptionQuantity(frame, keepQuantityFocus)
		local state = frame and frame.descriptionState
		if not state or not state.hasQuantity or state.useObjectiveRemaining then return end
		local text = frame.macroQuantityInput:GetText() or ""
		if text:match("^%s*$") then
			state.quantity = nil
			frame.macroStatus:SetText("Keeping ## as the quantity placeholder.")
			return self:RefreshContributionDescriptionCopy(frame, keepQuantityFocus)
		end
		local digits = text:match("^%s*(%d+)%s*$")
		local quantity = digits and tonumber(digits)
		if not quantity or quantity < 1 then
			frame.macroStatus:SetText("Enter a positive whole-number quantity.")
			if state.purchaseSource then
				state.quantity = nil
				self:RefreshContributionDescriptionCopy(frame, keepQuantityFocus)
			end
			return
		end
		state.quantity = quantity
		frame.macroStatus:SetText("Updated quantity to " .. quantity .. ".")
		self:RefreshContributionDescriptionCopy(frame, keepQuantityFocus)
	end

	-- Updates the contribution description object.
	function RQE:UpdateContributionDescriptionObject(frame)
		local state = frame and frame.descriptionState
		if not state or not state.hasObject then return end
		local objectName = (frame.macroObjectInput:GetText() or ""):match("^%s*(.-)%s*$")
		objectName = objectName:match('^"(.*)"$') or objectName:match("^'(.*)'$") or objectName
		if objectName == "" then
			frame.macroStatus:SetText("Enter an object or NPC name.")
			return
		end
		state.objectValue = objectName
		if state.objectPlaceholder == "OBJECT/NPC" then state.followTargetNPC = false end
		frame.macroStatus:SetText("Updated object or NPC name.")
		self:RefreshContributionDescriptionCopy(frame)
	end

	-- Applies valid nearby or ground object fields while keeping the last valid description during edits.
	function RQE:UpdateContributionDescriptionObjectItem(frame, keepFocus)
		local state = frame and frame.descriptionState
		if not state or not (state.hasNearbyObject or (state.hasObjectItemOption and state.useObjectItem)) then return false end
		local key, name = ReadContributionObjectFields(frame, frame.descriptionObjectIDInput,
			frame.descriptionObjectNameInput, state.use3DObject)
		if not key then return false end
		if state.hasObjectItemOption then
			local updated, message = RQE.API.RewriteGroundCollectionReference(state.text, {
				useObjectItem = true, objectKey = key, objectName = name, is3D = state.use3DObject,
				itemID = state.itemID, itemName = state.itemName, allowPlaceholder = true,
			})
			if not updated then
				frame.macroStatus:SetText(message)
				return false
			end
		end
		state.objectID, state.objectName = key, name
		frame.macroStatus:SetText("")
		self:RefreshContributionDescriptionCopy(frame, keepFocus)
		return true
	end

	-- Applies the chosen picture or model format if the current fields can produce the requested link.
	function RQE:UpdateContributionObjectPreviewFormat(frame)
		local state = frame.objectItemState or frame.descriptionState
		if not state or (state.hasObjectItemOption and not state.useObjectItem) then return end
		local checked = frame.objectPreviewFormatCheck:GetChecked() == true
		local previous = state.use3DObject
		state.use3DObject = (state.hasNearbyObject and not checked) or (not state.hasNearbyObject and checked)
		local applied
		if frame.objectItemState then
			applied = self:RefreshContributionObjectItemCopy(frame, true)
			if applied then
				state.appliedSerial = state.editSerial
				local message = state.itemName and ("Item: " .. state.itemName) or state.loading and "Loading item name..."
				if message or not state.itemID then frame.macroStatus:SetText(message or "") end
			end
		else
			applied = self:UpdateContributionDescriptionObjectItem(frame, true)
		end
		if not applied then
			state.use3DObject = previous
			frame.objectPreviewFormatCheck:SetChecked(not checked)
		elseif frame.editBox.HasFocus and frame.editBox:HasFocus() then
			frame.editBox:HighlightText()
		end
	end

	-- Enables combined ground-item links or restores the original item-only description without losing its fields.
	function RQE:UpdateContributionDescriptionObjectItemMode(frame)
		local state = frame and frame.descriptionState
		if not state or not state.hasObjectItemOption then return end
		local wasEnabled = state.useObjectItem == true
		state.useObjectItem = frame.descriptionObjectItemMode:GetChecked() == true
		if state.useObjectItem then
			if not self:UpdateContributionDescriptionObjectItem(frame) then
				state.useObjectItem = wasEnabled
				frame.descriptionObjectItemMode:SetChecked(wasEnabled)
			end
		else
			frame.macroStatus:SetText(itemOnlyStatus)
			self:RefreshContributionDescriptionCopy(frame)
		end
		frame.descriptionObjectIDInput:SetEnabled(state.useObjectItem)
		frame.descriptionObjectNameInput:SetEnabled(state.useObjectItem)
		frame.descriptionObjectIDRow:SetAlpha(state.useObjectItem and 1 or 0.5)
		frame.descriptionObjectNameRow:SetAlpha(state.useObjectItem and 1 or 0.5)
		frame.objectPreviewFormatCheck:SetEnabled(state.useObjectItem)
		frame.objectPreviewFormatRow:SetAlpha(state.useObjectItem and 1 or 0.5)
	end

	-- Changes a flyout preset or control mode while retaining the other authored fields.
	function RQE:ChooseContributionDescriptionOption(frame, key, choice)
		local state = frame and frame.descriptionState
		if not state or not state.flyout then return end
		if key == "loot" and state.lootPresets and state.lootPresets[choice] then
			state.lootPreset = choice
			state.text = StripContributionDescriptionMarker(state.lootPresets[choice].text)
			state.npcPlaceholder = state.text:match("{npc:NPCID:([%u_]+)}")
			state.quantityPlaceholder = DescriptionCountSlot(state.text)
			state.hasQuantity = state.quantityPlaceholder ~= nil
		elseif key == "count" and state.hasQuantity then
			state.useObjectiveRemaining = choice == "remaining" and state.purchaseSource ~= "merchant"
			if state.purchaseSource == "auction" then state.auctionObjectiveRemaining = state.useObjectiveRemaining end
			if state.useObjectiveRemaining then frame.macroQuantityInput:ClearFocus() end
		elseif key == "ground" and state.hasObjectItemOption then
			local previousItem, previous3D = state.useObjectItem, state.use3DObject
			state.useObjectItem = choice ~= "item"
			state.use3DObject = choice == "object3d"
			if state.useObjectItem and not self:UpdateContributionDescriptionObjectItem(frame, true) then
				state.useObjectItem, state.use3DObject = previousItem, previous3D
				LayoutDescriptionFlyout(frame)
				return
			end
		elseif key == "purchase" and state.purchaseSource and (choice == "merchant" or choice == "auction") then
			state.purchaseSource = choice
			state.useObjectiveRemaining = choice == "auction" and state.auctionObjectiveRemaining
			if state.useObjectiveRemaining then frame.macroQuantityInput:ClearFocus() end
			if choice == "merchant" then self:UpdateContributionDescriptionNPC(frame, true) end
		elseif key == "matchingMacro" and self:CanResolveContributionDescriptionMacro(state) then
			state.showMatchingMacro = choice
		elseif key == "castSpellSource" and state.castSpellSource then
			state.castSpellSource = choice
			if choice ~= "actionBar" then frame.descriptionFlyout.inputs.castSpellActionButton:ClearFocus() end
		elseif key == "castSpellVerb" and state.castSpellSource == "player" then
			state.castSpellVerb = choice
		elseif key == "weakenShift" and (state.weakenAction == "item" or state.weakenAction == "spell") then
			state.weakenRequireShift = choice
		elseif key == "weaken" and state.canWeaken then
			if state.weakenAction ~= choice then
				local input = frame.macroIDInput
				if state.idKind then state.weakenDrafts[state.weakenAction] = input:GetText() end
				input:ClearFocus()
				state.weakenAction = choice
				state.idKind = choice ~= "interact" and choice or nil
				-- Ignore pending item callbacks after leaving item mode, and resolve its draft again on return.
				state.lookupSerial = (state.lookupSerial or 0) + 1
				state.loading, state.requestStarted, state.needsItemName, state.itemLookupStatus = nil, nil, nil, nil
				input:SetMaxLetters(choice == "item" and 255 or 12)
				input:SetText(state.weakenDrafts[choice] or "")
				if choice == "item" then UpdateContributionNamedItem(frame, false) end
			end
		elseif key == "extras" then
			state.showExtras = choice
			if not choice then
				frame.descriptionFlyout.inputs.followUp:ClearFocus()
				frame.descriptionFlyout.inputs.note:ClearFocus()
				frame.descriptionFlyout.inputs.waypointTitle:ClearFocus()
			end
		else
			return
		end
		frame.macroStatus:SetText("")
		LayoutDescriptionFlyout(frame)
		self:RefreshContributionDescriptionCopy(frame, true)
	end

	-- Resolves the follow-up item independently of the loot slot and rejects stale lookup responses.
	local function UpdateDescriptionFollowUpItem(frame, state, value)
		local id, suppliedName = RQE.API.ReadAuthoringItemID(value)
		local serial = (state.followUpSerial or 0) + 1
		state.followUpSerial, state.followUpItem = serial, nil
		if value == "" then state.followUpStatus = nil
		elseif not id then state.followUpStatus = "Enter a positive follow-up item ID."
		else state.followUpStatus = "Loading follow-up item name..." end
		frame.macroStatus:SetText(state.followUpStatus or "")
		RQE:RefreshContributionDescriptionCopy(frame, true)
		if not id then return end

		-- Fills only the currently entered follow-up item when its name is available.
		local function onName(resolvedID, name)
			if frame.descriptionState ~= state or state.followUpSerial ~= serial or resolvedID ~= id
				or not frame:IsShown() then return end
			if type(name) == "string" and name:find("%S") and not name:find("[{}\r\n]") then
				state.followUpItem = { id = id, name = name }
				state.followUpStatus = nil
			else
				state.followUpStatus = "Follow-up name unavailable. Enter ID:Item Name."
			end
			frame.macroStatus:SetText(state.followUpStatus or "")
			RQE:RefreshContributionDescriptionCopy(frame, true)
		end
		if suppliedName then
			onName(id, suppliedName)
		else
			-- Debounces lookup while preserving the current input and loot selection.
			After(0.25, function()
				if frame.descriptionState == state and state.followUpSerial == serial and frame:IsShown() then
					RequestContributionItemName(id, onName)
				end
			end)
		end
	end

	-- Applies optional description details or matching macro gossip as the author types.
	function RQE:UpdateContributionDescriptionDetail(frame, key, value)
		local state = frame and frame.descriptionState
		if not state or not state.flyout then return end
		value = (value or ""):match("^%s*(.-)%s*$")
		if key == "dialogue" and state.canSpeak then
			state.dialogue = value:match('^"(.*)"$') or value
		elseif key == "castSpellActionButton" and state.castSpellSource == "actionBar" then
			local button = value:match("^%d+$") and tonumber(value)
			state.castSpellActionButton = button and button >= 1 and button <= 12 and button or nil
		elseif key == "matchingGossip" and state.canSpeak then
			local options = RQE.FormatGossipOptions(value == "" and "0" or value)
			if options then
				state.matchingGossipOptions = options
				state.matchingGossipError = nil
			else
				state.matchingGossipError = "Enter gossip options as comma-separated numbers."
			end
		elseif key == "followUp" and state.lootPresets then
			return UpdateDescriptionFollowUpItem(frame, state, value)
		elseif key == "note" then
			state.note = value
		elseif key == "waypointTitle" then
			if value:find('["{}|%c]') then
				frame.macroStatus:SetText("Waypoint titles cannot contain quotes, braces, pipes, or control characters.")
				return
			end
			state.waypointTitle = value ~= "" and value or nil
		elseif key == "health" and state.canWeaken then
			local health = value:match("^%d+$") and tonumber(value)
			if value ~= "" and (not health or health < 1 or health > 99) then
				frame.macroStatus:SetText("Enter a whole-number health percentage from 1 to 99.")
				return
			end
			state.health = health
		else
			return
		end
		frame.macroStatus:SetText("")
		self:RefreshContributionDescriptionCopy(frame, true)
	end

	-- Captures the player position for a clickable waypoint cue or removes the current cue.
	function RQE:SetContributionDescriptionWaypoint(frame, capture)
		local state = frame and frame.descriptionState
		if not state or not state.flyout then return end
		if capture then
			local mapID, x, y = self:GetCurrentPlayerMapPosition()
			mapID, x, y = CoordinateCopyNumber(mapID), CoordinateCopyNumber(x), CoordinateCopyNumber(y)
			if not mapID or mapID < 1 or mapID % 1 ~= 0 or not x or not y
				or x < 0 or x > 1 or y < 0 or y > 1 then
				frame.macroStatus:SetText("Unable to read the current map position.")
				return
			end
			state.waypoint = { mapID = mapID, x = x * 100, y = y * 100 }
		else
			state.waypoint = nil
		end
		frame.macroStatus:SetText(capture and "Captured the current position." or "Removed the waypoint.")
		self:RefreshContributionDescriptionCopy(frame)
	end

	-- Opens description authoring or its spell macro controls with the current target and zone.
	function RQE:ShowContributionDescriptionCopy(template, macroOnly)
		if not ContributionLoaded() then return end
		if type(template) ~= "table" or type(template.text) ~= "string" then return end
		local name, npcID = TargetNPC(true)
		local npcReference = name and (npcID and string.format("{npc:%d:%s}", npcID, name) or name) or nil
		local npcPlaceholder = template.text:match("{npc:NPCID:([%u_]+)}")
		local hasNPC = npcPlaceholder ~= nil
		local hasNearbyObject = template.name == "Look/Interact with Object near NPC"
		local hasObjectItemOption = template.supportsObjectItem == true or template.name == "Collect Items from Ground"
		local objectPlaceholder = template.text:find("OBJECT/NPC", 1, true) and "OBJECT/NPC"
			or template.text:find("OBJECT", 1, true) and "OBJECT" or nil
		if hasNearbyObject then
			objectPlaceholder = NearbyObjectPlaceholder(template.text)
		end
		local quantityPlaceholder = DescriptionCountSlot(template.text)
		local state = {
			flyout = true,
			descriptionTemplateName = template.name,
			matchingNPCName = name, matchingRecipes = {},
			text = StripContributionDescriptionMarker(template.text), location = PlayerZoneText() or "SUBZONE, ZONE",
			npcReference = hasNPC and npcReference or nil,
			npcPlaceholder = npcPlaceholder,
			nearBodyItemLabel = name and "ITEMNAME" or "ITEM",
			hasNPC = hasNPC,
			hasNPCButton = hasNPC or objectPlaceholder == "OBJECT/NPC",
			npcButtonLabel = DescriptionNPCButtonLabel(template.name, objectPlaceholder),
			idKind = template.text:find("{spell:SPELLID:SPELL}", 1, true) and "spell"
				or template.text:find("{item:%d+:[^}]+}") and "item" or nil,
			hasQuantity = quantityPlaceholder ~= nil, quantityPlaceholder = quantityPlaceholder,
			useObjectiveRemaining = true,
			omitSingleCount = descriptionOmitSingleCount[template.name],
			hasNearbyObject = hasNearbyObject, hasObject = objectPlaceholder ~= nil and not hasNearbyObject,
			objectPlaceholder = objectPlaceholder,
			objectValue = objectPlaceholder == "OBJECT/NPC" and npcReference or nil,
			hasObjectItemOption = hasObjectItemOption, use3DObject = hasNearbyObject or hasObjectItemOption,
			useObjectItem = false,
		}
		local templates = RQE_Contribution and RQE_Contribution.GetStepEditorMacroTemplates
			and RQE_Contribution.GetStepEditorMacroTemplates() or {}
		for _, recipe in ipairs(templates) do
			state.matchingRecipes[recipe.name] = recipe
		end
		state.canSpeak = template.name == "Speak with NPC"
		if template.name == "Cast Spell on Object/NPC" then
			state.castSpellSource, state.castSpellVerb = "extra", "cast"
			state.castSpellMacroOnly = macroOnly == true
			state.showMatchingMacro = state.castSpellMacroOnly
		end
		if state.canSpeak then
			state.text = RemoveDescriptionDialoguePlaceholder(state.text)
			state.matchingGossipOptions = "0"
		end
		state.canWeaken = template.name == "Weaken NPC"
		if state.canWeaken then
			state.weakenAction = defaultWeakenAction
			state.hasQuantity, state.quantityPlaceholder = true, weakenCountSlot
			state.weakenDrafts = {}
		end
		state.nearBody = template.name == "Kill Mob +Use Item near body"
		if template.name == "Purchase Item from Merchant/Auction House" then
			state.purchaseSource = "merchant"
			state.useObjectiveRemaining, state.auctionObjectiveRemaining = false, true
			state.auctionText = state.text:gsub(" from .*$", "", 1) .. " from the Auction House."
		end
		if template.lootPresets then
			state.lootPresets = template.lootPresets
			state.lootPreset = template.lootPreset
		end
		local targetDefault = descriptionTargetDefaults[template.name]
		if targetDefault then
			state.targetMode, state.targetNPCDefault = "npc", targetDefault
			-- Mark the authored target before inserting spell, item, or zone names that could also contain its text.
			local placeholder = npcPlaceholder and ("{npc:NPCID:" .. npcPlaceholder .. "}") or "OBJECT/NPC"
			state.text = state.text:gsub(placeholder, descriptionTargetMarker, 1)
			state.targetReference = npcReference or "{npc:NPCID:" .. targetDefault .. "}"
			state.npcDraft = { id = npcID and tostring(npcID) or "", name = name or "", seenName = name, seenID = npcID }
			state.objectDraft = { id = "", name = "" }
			state.hasNPCButton, state.npcButtonLabel = true, "Target NPC"
			state.npcPlaceholder, state.hasObject, state.objectPlaceholder = nil, false, nil
		end
		local value, body = RenderContributionDescription(state)
		local title = state.castSpellMacroOnly and "Macro template" or "Description template"
		return self:ShowCopyableReferenceText(template.name, name or title,
			value, { descriptionState = state, descriptionBody = body })
	end

	-- Opens a fresh quantity snippet with the objective-remaining token selected by default.
	function RQE:ShowContributionQuantityCopy()
		if not ContributionLoaded() then return end
		local state = { hasQuantity = true, useObjectiveRemaining = true, quantityOnly = true }
		return self:ShowCopyableReferenceText("Copy objective quantity", nil,
			RenderContributionDescription(state), { descriptionState = state })
	end

	-- Opens an empty item ID field for copying the pale-mint count and localized item link.
	function RQE:ShowContributionInventoryCountCopy()
		if not ContributionLoaded() then return end
		local state = { idKind = "item", inventoryCount = true, lookupSerial = 0 }
		return self:ShowCopyableReferenceText("Copy inventory count", "Enter an item ID to look up its name.", "",
			{ descriptionState = state })
	end

	-- Follows target changes only for visible single-NPC choices, preserving multi-NPC button assignments.
	function RQE:RefreshContributionTargetCopy()
		local lookup = self.QuestEntityLocationFrame
		if lookup and lookup:IsShown() and lookup.kind == "npcs" then lookup:Lookup("npcs", true) end
		local combined = self.CombinedContributionCopyFrame
		if combined and combined:IsShown() and combined.pickupControls.mode == "npc" then
			combined.pickupControls:Refresh()
		end
		local frame = self.QuestReferenceLinkFrame
		if not frame or not frame:IsShown() then return end
		if frame.pickupControls and frame.pickupControls:IsShown() and frame.pickupControls.mode == "npc" then
			frame.pickupControls:Refresh()
		elseif frame.targetNPCMode then
			self:UpdateTargetNPCCopy(frame, true)
		elseif frame.descriptionState and frame.descriptionState.hasNPCButton
			and frame.descriptionState.purchaseSource ~= "auction"
			and (not frame.descriptionState.targetMode or IsDescriptionNPCMode(frame.descriptionState.targetMode))
			and frame.descriptionState.followTargetNPC ~= false then
			self:UpdateContributionDescriptionNPC(frame, true)
		elseif frame.macroState and frame.macroState.primary and not frame.macroState.dualNPC then
			self:UpdateContributionMacroNPC(frame, "primary", true)
		end
	end

	-------------------------------------------------------
	-- #7c. Reference Providers & Convenience Links
	-------------------------------------------------------

	-- Builds the requested Wowhead or Warcraft Wiki URL and opens the shared copy dialog.
	function RQE:ShowQuestReferenceLink(provider, questID)
		questID = tonumber(questID)
		if not questID then return end
		local title = ReferenceTitle(questID)
		if provider ~= "Wowhead" and not title then
			print("Quest title not available for Quest ID: " .. questID)
			return
		end
		local url
		if provider == "Wowhead" then url = "https://www.wowhead.com/quest=" .. questID
		elseif provider == "Warcraft Wiki" then
			url = "https://warcraft.wiki.gg/index.php?search=" .. EncodeQuery(title)
				.. "&title=Special%3ASearch&profile=default&fulltext=1"
		else return end
		local header = provider == "Wowhead" and "Wowhead quest link" or provider .. " quest search"
		return self:ShowCopyableQuestURL(header, questID, url, title)
	end

	-- Opens the selected quest's Wowhead URL in the shared copy dialog.
	function RQE:ShowWowheadLink(questID) self:ShowQuestReferenceLink("Wowhead", questID) end
	-- Opens a Warcraft Wiki search for the selected quest in the shared copy dialog.
	function RQE:ShowWowWikiLink(questID) self:ShowQuestReferenceLink("Warcraft Wiki", questID) end



--------------------------------------------------
-- #8. 🔄 Theme Refresh & Addon Lifecycle
--------------------------------------------------

	-------------------------------------------------------
	-- #8a. Live Quest-Tool Theme Refresh
	-------------------------------------------------------

	-- Reapplies current theme colors to every existing shared quest-tool menu.
	function RQE:RefreshQuestToolTheme()
		for _, menu in pairs(menus) do StyleMenu(menu) end
	end

	-------------------------------------------------------
	-- #8b. Login & Contribution Addon Watcher
	-------------------------------------------------------

	local watcher = CreateFrame("Frame")
	RQE.QuestToolEventWatcher = watcher
	watcher:RegisterEvent("PLAYER_LOGIN")
	watcher:RegisterEvent("ADDON_LOADED")
	watcher:RegisterEvent("PLAYER_ENTERING_WORLD")
	watcher:RegisterEvent("PLAYER_REGEN_ENABLED")
	watcher:RegisterEvent("QUEST_ACCEPTED")
	watcher:RegisterEvent("QUEST_REMOVED")
	watcher:RegisterEvent("QUEST_TURNED_IN")
	watcher:RegisterEvent("PLAYER_TARGET_CHANGED")
	-- Maintains quest-tool menus and watches, and refreshes visible single-NPC copy choices when targeting changes.
	watcher:SetScript("OnEvent", function(_, event, ...)
		if event == "PLAYER_TARGET_CHANGED" then
			RQE:RefreshContributionTargetCopy()
		elseif event == "PLAYER_LOGIN" and LegacyTracker() and RQECharacterDB then
			RQE.QuestMenuSelection = Copy(RQECharacterDB.rqeQuestMenuSelection)
		elseif event == "ADDON_LOADED" and select(1, ...) == "RQE_Contribution" then
			RQE:CloseQuestFilterMenus()
		elseif event == "PLAYER_ENTERING_WORLD" then
			local isLogin, isReload = ...
			if isLogin or isReload then RQE:QueueAutoQuestCategoryRefresh(1.5) end
		elseif event == "QUEST_ACCEPTED" then
			RQE:QueueAutoQuestCategoryRefresh(0.5)
			-- RQE's rapid-accept watch repair runs four seconds later. Recheck once
			-- afterward so it cannot leave an unmatched quest in the selected list.
			if RQE:HasAutoQuestCategories() then
				-- Queues the auto quest category refresh.
				RQE.API.Client.C_Timer.After(4.2, function()
					RQE:QueueAutoQuestCategoryRefresh(0)
				end)
			end
		elseif event == "QUEST_REMOVED" or event == "QUEST_TURNED_IN" then
			RQE:QueueAutoQuestCategoryRefresh(0.5)
		elseif event == "PLAYER_REGEN_ENABLED" and RQE.AutoQuestCategoryRefreshPending then
			RQE:QueueAutoQuestCategoryRefresh(0)
		end
	end)
