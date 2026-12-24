--[[ 

EventManager.lua
Retail event dispatch, quest-state callbacks, and frame coordination

]]


--------------------------------------------------
-- #1. 🌐 Namespace & Persistent Event State
--------------------------------------------------

	-------------------------------------------------------
	-- #1a. Addon Namespace & Persistent Quest State
	-------------------------------------------------------

	-- Initialize RQE namespace and Buttons sub-table
	RQE = RQE or {}

	if RQE and RQE.debugLog then
		RQE.debugLog("Your message here")
	else
		RQE.debugLog("RQE or RQE.debugLog is not initialized.")
	end

	---@class RQEDatabase
	---@field public profileKeys table
	RQE.db = RQE.db or {}
	RQE.db.profile = RQE.db.profile or {}

	RQE.Buttons = RQE.Buttons or {}
	RQE.Frame = RQE.Frame or {}
	RQE.WorldQuestsInfo = RQE.WorldQuestsInfo or {}
	RQE.ActiveTaskQuests = RQE.ActiveTaskQuests or {}

	RQEDatabase = RQEDatabase or {}
	RQEMacro = RQEMacro or {}
	RQE.DelayedQuestWatchCheck = RQE.DelayedQuestWatchCheck or {}
	-- A missing searched quest is nil, never a table. Repair the old empty-table
	-- placeholder before passing the saved value to quest APIs.
	RQECharacterDB = RQECharacterDB or {}
	RQECharacterDB.searchedQuestID = tonumber(RQECharacterDB.searchedQuestID)


--------------------------------------------------
-- #2. ⏱️ Event Frames & Timing State
--------------------------------------------------

	-------------------------------------------------------
	-- #2a. Dispatcher Frames & Map Update Timer
	-------------------------------------------------------

	-- Create event frames
	local Frame = CreateFrame("Frame")
	local mapRqeFrame = CreateFrame("Frame")

	local timeElapsedRQEMap = 0


--------------------------------------------------
-- #3. 📡 Event Registration Catalog
--------------------------------------------------

	-------------------------------------------------------
	-- #3a. Registered Event Catalog
	-------------------------------------------------------

	-- Register events to the frame
	-- Define a list of events to register
	local eventsToRegister = {
		"ACHIEVEMENT_EARNED",
		"AREA_POIS_UPDATED",
		"ADDON_LOADED",
		"BAG_NEW_ITEMS_UPDATED",
		"BAG_UPDATE",
		"BAG_UPDATE_DELAYED",
		"BANKFRAME_OPENED",
		"BOSS_KILL",
		"CLIENT_SCENE_CLOSED",
		"CLIENT_SCENE_OPENED",
		"CONTENT_TRACKING_UPDATE",
		"CRAFTINGORDERS_CAN_REQUEST",
		"CURRENCY_DISPLAY_UPDATE",
		"CRITERIA_EARNED",
		"ENCOUNTER_END",
		-- "FOG_OF_WAR_UPDATED",
		"GARRISON_MISSION_COMPLETE_RESPONSE",
		"GOSSIP_CLOSED",
		-- "GOSSIP_CONFIRM",
		"GOSSIP_CONFIRM_CANCEL",
		"GET_ITEM_INFO_RECEIVED",
		"GOSSIP_SHOW",
		"ITEM_COUNT_CHANGED",
		"JAILERS_TOWER_LEVEL_UPDATE",
		-- "LEAVE_PARTY_CONFIRMATION",
		"LFG_LIST_ACTIVE_ENTRY_UPDATE",
		"MAIL_SUCCESS",
		"MERCHANT_UPDATE",
		-- "MINIMAP_UPDATE_ZOOM",
		"NAVIGATION_DESTINATION_REACHED",
		"NEW_WMO_CHUNK",
		--"OBJECT_ENTERED_AOI",
		--"OBJECT_LEFT_AOI",
		"PLAYERBANKSLOTS_CHANGED",
		"PLAYER_CONTROL_GAINED",
		"PLAYER_CONTROL_LOST",
		"PLAYER_ENTERING_WORLD",
		"PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED",
		"PLAYER_LOGIN",
		"PLAYER_LOGOUT",
		"PLAYER_MAP_CHANGED",
		"PLAYER_MOUNT_DISPLAY_CHANGED",
		"PLAYER_REGEN_DISABLED",
		"PLAYER_REGEN_ENABLED",
		"PLAYER_STARTED_MOVING",
		"PLAYER_STOPPED_MOVING",
		"PLAYER_TARGET_CHANGED",
		"QUEST_ACCEPTED",
		"QUEST_AUTOCOMPLETE",
		"QUEST_COMPLETE",
		"QUEST_CURRENCY_LOOT_RECEIVED",
		"QUEST_DETAIL",
		"QUEST_FINISHED",
		"QUEST_LOG_CRITERIA_UPDATE",
		"QUEST_LOG_UPDATE",				-- Necessary for updating RQEFrame and RQEQuestFrame when partial quest progress is made
		"QUEST_LOOT_RECEIVED",			-- ONLY AVAILABLE in RETAIL (7.0.3+)
		-- "QUEST_POI_UPDATE",			-- Possible High Lag and unnecessary event firing/frequency
		"QUEST_PROGRESS",
		"QUEST_REMOVED",
		"QUEST_TURNED_IN",
		"QUEST_WATCH_LIST_CHANGED",		-- Frequent fires... trying to move bits out of this function into better locations that won't trigger as frequently
		"QUEST_WATCH_UPDATE",
		-- "QUESTLINE_UPDATE",			-- Commenting out as this fires too often resulting in some lag
		"SCENARIO_COMPLETED",
		"SCENARIO_CRITERIA_UPDATE",
		"SCENARIO_UPDATE",
		"SPELLS_CHANGED",
		"START_TIMER",
		"SUPER_TRACKING_CHANGED",	-- USE: SUPER_TRACKED_QUEST_CHANGED for classic projects
		--"SUPER_TRACKING_PATH_UPDATED",	-- Should no longer be needed as RQE:StartPeriodicChecks() will fire when the mapID actually changes
		"TASK_PROGRESS_UPDATE",
		"TRACKED_ACHIEVEMENT_UPDATE",
		"TRACKED_RECIPE_UPDATE",
		"UI_INFO_MESSAGE",
		"UNIT_AURA",
		"UNIT_ENTERING_VEHICLE",
		"UNIT_EXITING_VEHICLE",
		"UNIT_INVENTORY_CHANGED",
		"UNIT_MODEL_CHANGED",
		"UNIT_QUEST_LOG_CHANGED",
		"UNIT_SPELLCAST_SUCCEEDED",
		"UPDATE_INSTANCE_INFO",
		"UPDATE_OVERRIDE_ACTIONBAR",
		"UPDATE_VEHICLE_ACTIONBAR",
		"UPDATE_MOUSEOVER_UNIT",
		-- "UPDATE_SHAPESHIFT_COOLDOWN",
		-- "UPDATE_SHAPESHIFT_FORM",
		-- "UPDATE_UI_WIDGET",
		-- "USER_WAYPOINT_UPDATED",
		"VARIABLES_LOADED",
		-- "WAYPOINT_UPDATE",
		"WORLD_STATE_TIMER_START",
		"WORLD_STATE_TIMER_STOP",
		"ZONE_CHANGED",
		"ZONE_CHANGED_INDOORS",
		"ZONE_CHANGED_NEW_AREA"
	}
	if RQE.API.GameVersion.apiProfile == "retail" then
		table.insert(eventsToRegister, "BANKFRAME_CLOSED")
	end


--------------------------------------------------
-- #4. 🧩 Event Step Predicates
--------------------------------------------------

	-------------------------------------------------------
	-- #4a. Current-Step Objective Status Detection
	-------------------------------------------------------

	-- Returns true when the current DB step uses CheckDBObjectiveStatus
	local function CurrentStepUsesObjectiveStatus(questID)
		if not questID then
			return false
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			return false
		end

		local stepIndex =
			tonumber(RQE.AddonSetStepIndex)
			or tonumber(RQE.StoredStepIndex)
			or 1

		local stepData = questData[stepIndex]
		if not stepData then
			return false
		end

		if stepData.funct == "CheckDBObjectiveStatus" then
			return true
		end

		if stepData.checks then
			for _, checkData in ipairs(stepData.checks) do
				if checkData.funct == "CheckDBObjectiveStatus" then
					return true
				end
			end
		end

		return false
	end

	-- A consumed quest item may only change the bags, without changing a quest
	-- objective. Recheck only when the active DB step depends on inventory.
	local function CurrentStepUsesInventoryCheck(questID)
		local questData = questID and RQE.getQuestData(questID)
		local stepIndex = tonumber(RQE.AddonSetStepIndex)
			or (RQE.LastClickedButtonRef and tonumber(RQE.LastClickedButtonRef.stepIndex))
			or 1
		local stepData = questData and questData[stepIndex]
		if not stepData then return false end
		if stepData.funct == "CheckDBInventory" then return true end
		for _, checkData in ipairs(stepData.checks or {}) do
			if checkData.funct == "CheckDBInventory" then return true end
		end
		if stepData.failedfunc == "CheckDBInventory" and stepData.failedcheck then
			return true
		end
		for _, checkData in ipairs(stepData.failedchecks or {}) do
			if checkData.funct == "CheckDBInventory" then return true end
		end
		return false
	end


	-- Retail refreshes quest-map pins as part of super-tracking changes. An
	-- automatic change made from an event handler during any combat can taint that
	-- refresh before Blizzard reaches the protected map-pin button setup. Manual
	-- tracker clicks deliberately bypass this helper and remain available.

	local function IsWorldMapShown()
		return WorldMapFrame and WorldMapFrame:IsShown()
	end

	-- Cancel pending empty-focus work even when the player reselects the same quest or clears an empty helper.
	function RQE:CancelUnfocusedQuestSelection()
		if self.CancelNewestQuestSelection then self:CancelNewestQuestSelection() end
		if not self.IsRetail then return end
		self.QuestFocusRevision = (self.QuestFocusRevision or 0) + 1
		self.PendingUnfocusedQuestSelection = nil
	end

	-- Observe native calls without replacing Blizzard's setters or treating RQE waypoints as quest focus.
	if RQE.IsRetail and C_SuperTrack and type(hooksecurefunc) == "function" then
		for _, method in ipairs({ "SetSuperTrackedQuestID", "ClearAllSuperTracked" }) do
			if type(C_SuperTrack[method]) == "function" then
				-- Invalidate delayed selections for manual, external, and already-applied automatic quest changes.
				hooksecurefunc(C_SuperTrack, method, function()
					RQE:CancelUnfocusedQuestSelection()
				end)
			end
		end
	end

	-- Check live eligibility; area objectives must still be active and in the player's area after any delay.
	local function IsUnfocusedQuestCandidate(questID)
		if not questID or RQE.API.IsWorldQuest(questID) then return false end
		local client = RQE.API.Client
		local classification = client.C_QuestInfoSystem.GetQuestClassification(questID)
		local isAreaQuest = client.C_QuestLog.IsQuestTask(questID)
			or client.C_QuestLog.IsThreatQuest(questID) or classification == 8 or classification == 9
		if isAreaQuest then
			local isInArea = client.GetTaskInfo(questID)
			return not client.C_QuestLog.IsComplete(questID) and isInArea == true
				and (RQE.API.IsOnQuest(questID) or client.C_TaskQuest.IsActive(questID))
		end
		return RQE.API.IsOnQuest(questID)
			and (tonumber(client.C_QuestLog.GetLogIndexForQuestID(questID)) or 0) > 0
	end

	-- Resolve each pickup burst using movement policy first, otherwise the first eligible accepted quest.
	function RQE:ProcessUnfocusedQuestSelection(request)
		if not self.IsRetail or self.PendingUnfocusedQuestSelection ~= request then return end
		if self:IsNewestQuestSelectionEnabled() then
			self.PendingUnfocusedQuestSelection = nil
			return
		end
		local now = self.API.Client.GetTime()
		local movement = self.db.profile.enableAutoSuperTrackSwap
		if not (movement or self.db.profile.enableNearestSuperTrack) or self.API.IsAutomaticQuestSelectionBlocked()
			or request.revision ~= (self.QuestFocusRevision or 0) or now >= request.expiresAt
			or (tonumber(self.API.GetSuperTrackedQuestID()) or 0) > 0
			or (self.CanNavigateSearchedQuestSteps and self:CanNavigateSearchedQuestSteps(self.searchedQuestID)) then
			self.PendingUnfocusedQuestSelection = nil
			return
		end

		local questID
		if movement then
			questID = self:GetClosestTrackedQuest()
		elseif #request.accepted > 0 then
			-- Acceptance order is stable; duplicate events and later pickups cannot replace the winner.
			for _, candidate in ipairs(request.accepted) do
				if IsUnfocusedQuestCandidate(candidate) then questID = candidate; break end
			end
		else
			local nearest = self:GetClosestTrackedQuest()
			if IsUnfocusedQuestCandidate(nearest) then questID = nearest end
			if not questID then
				for _, candidate in ipairs(request.watched) do
					if self.API.Client.C_QuestLog.GetQuestWatchType(candidate) ~= nil
						and IsUnfocusedQuestCandidate(candidate) then questID = candidate; break end
				end
			end
		end

		-- Allow a short data-settle window, but do not revive abandoned quests or departed area objectives.
		if not questID and now >= request.dataReadyUntil then
			self.PendingUnfocusedQuestSelection = nil
			return
		end
		if not questID or self.API.Client.InCombatLockdown() or IsWorldMapShown()
			or (movement and self.API.Client.UnitOnTaxi("player")) then
			-- Recheck focus, settings, quest activity, and request identity instead of using the generic queues.
			self.API.Client.C_Timer.After(0.5, function()
				RQE:ProcessUnfocusedQuestSelection(request)
			end)
			return
		end

		self.PendingUnfocusedQuestSelection = nil
		if self:AutoSetSuperTrackedQuestID(questID, true) then
			self:SaveSuperTrackedQuestToCharacter()
			UpdateFrame(questID)
		end
	end

	-- Combine Retail accept/watch events before choosing empty focus according to the enabled tracking mode.
	function RQE:QueueUnfocusedQuestSelection(questID, reason)
		if self:IsNewestQuestSelectionEnabled() then
			self.PendingUnfocusedQuestSelection = nil
			if reason == "accepted" then self:QueueNewestQuestSelection(questID) end
			return
		end
		if not self.IsRetail or not (self.db.profile.enableNearestSuperTrack or self.db.profile.enableAutoSuperTrackSwap)
			or self.API.IsAutomaticQuestSelectionBlocked()
			or (tonumber(self.API.GetSuperTrackedQuestID()) or 0) > 0 then return end
		if reason == "watch-list" and self.RestoringAutomaticQuestWatches then return end
		questID = tonumber(questID)
		if not questID or questID <= 0
			or (self.API.IsWorldQuest(questID) and not self.db.profile.enableAutoSuperTrackSwap) then return end
		local now = self.API.Client.GetTime()
		local request = self.PendingUnfocusedQuestSelection
		if not request then
			request = { accepted = {}, watched = {}, seenAccepted = {}, seenWatched = {},
				revision = self.QuestFocusRevision or 0, expiresAt = now + 30, dataReadyUntil = now + 3 }
			self.PendingUnfocusedQuestSelection = request
			-- Let either event order and a burst of acceptances settle before making a single selection.
			self.API.Client.C_Timer.After(1.5, function()
				RQE:ProcessUnfocusedQuestSelection(request)
			end)
		end
		local list = reason == "accepted" and request.accepted or request.watched
		local seen = reason == "accepted" and request.seenAccepted or request.seenWatched
		if not seen[questID] then
			seen[questID] = true
			list[#list + 1] = questID
			request.dataReadyUntil = math.min(request.expiresAt, now + 3)
		end
	end

	local FlushPendingMapSafeSuperTrack

	-- Apply a deferred super-tracked quest once the World Map no longer makes the update unsafe.
	FlushPendingMapSafeSuperTrack = function()
		local questID = RQE.PendingMapSafeSuperTrackQuestID
		local isNearestSelection = RQE.PendingMapSafeSuperTrackIsNearestSelection
		local selectionContext = RQE.PendingMapSafeSuperTrackContext
		if not questID then
			RQE.PendingMapSafeSuperTrackIsNearestSelection = nil
			RQE.PendingMapSafeSuperTrackContext = nil
			RQE.MapSafeSuperTrackRetryQueued = false
			return
		end
		if isNearestSelection and RQE.API.IsAutomaticQuestSelectionBlocked() then
			RQE.PendingMapSafeSuperTrackQuestID = nil
			RQE.PendingMapSafeSuperTrackIsNearestSelection = nil
			RQE.PendingMapSafeSuperTrackContext = nil
			RQE.MapSafeSuperTrackRetryQueued = false
			return
		end

		-- Area POI tooltips and quest pins are built under WorldMapFrame. Do not
		-- start an automatic map refresh until the player has finished using it.
		if IsWorldMapShown() then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, FlushPendingMapSafeSuperTrack)
			RQE.API.Client.C_Timer.After(0.25, FlushPendingMapSafeSuperTrack)
			return
		end

		RQE.PendingMapSafeSuperTrackQuestID = nil
		RQE.PendingMapSafeSuperTrackIsNearestSelection = nil
		RQE.PendingMapSafeSuperTrackContext = nil
		RQE.MapSafeSuperTrackRetryQueued = false

		-- A hardware-driven manual selection made while the map was open wins over
		-- an older automatic request.
		if RQE.ManualSuperTrack
			and RQE.ManualSuperTrackedQuestID
			and RQE.ManualSuperTrackedQuestID ~= questID
		then
			return
		end

		RQE:AutoSetSuperTrackedQuestID(questID, isNearestSelection, selectionContext)
	end

	-- Set or defer automatic super-tracking so World Map interaction cannot immediately overwrite the choice.
	function RQE:AutoSetSuperTrackedQuestID(questID, isNearestSelection, selectionContext)
		if isNearestSelection and self:ShouldWaitForNewestQuestSelection() then return false end
		if not questID then
			return false
		end
		-- Nearest selection can be queued outdoors and replayed after zoning.
		-- Saved/manual focus restoration uses this helper too and remains allowed.
		if isNearestSelection and RQE.API.IsAutomaticQuestSelectionBlocked() then return false end
		if self.IsRetail and isNearestSelection then
			local profile = self.db.profile
			if not (profile.enableAutoSuperTrackSwap or profile.enableNearestSuperTrack) then return false end
			-- The accept/watch batch owns empty focus until it selects once, expires, or is cancelled.
			if self.PendingUnfocusedQuestSelection then return false end
			local currentFocus = tonumber(self.API.GetSuperTrackedQuestID()) or 0
			local revision = self.QuestFocusRevision or 0
			if selectionContext and (selectionContext.revision ~= revision
				or selectionContext.focus ~= currentFocus
				or selectionContext.movement ~= profile.enableAutoSuperTrackSwap
				or selectionContext.choose ~= profile.enableNearestSuperTrack
				or selectionContext.campaignMax ~= profile.enableNearestSuperTrackCampaign
				or selectionContext.campaignLeveling ~= profile.enableNearestSuperTrackCampaignLevelingOnly) then
				return false
			end
			selectionContext = selectionContext or { revision = revision, focus = currentFocus,
				movement = profile.enableAutoSuperTrackSwap, choose = profile.enableNearestSuperTrack,
				campaignMax = profile.enableNearestSuperTrackCampaign,
				campaignLeveling = profile.enableNearestSuperTrackCampaignLevelingOnly }
		end

		if IsWorldMapShown() then
			RQE.PendingMapSafeSuperTrackQuestID = questID
			RQE.PendingMapSafeSuperTrackIsNearestSelection = isNearestSelection
			RQE.PendingMapSafeSuperTrackContext = selectionContext
			if not RQE.MapSafeSuperTrackRetryQueued then
				RQE.MapSafeSuperTrackRetryQueued = true
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, FlushPendingMapSafeSuperTrack)
				RQE.API.Client.C_Timer.After(0.25, FlushPendingMapSafeSuperTrack)
			end
			return false
		end

		-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
		if RQE.API.Client.InCombatLockdown() then
			RQE.PendingCombatSuperTrackQuestID = questID
			RQE.PendingCombatSuperTrackIsNearestSelection = isNearestSelection
			RQE.PendingCombatSuperTrackContext = selectionContext
			return false
		end

		-- Previous Blizzard call changed 2026.09.25: C_SuperTrack.SetSuperTrackedQuestID(questID)
		RQE.API.Client.C_SuperTrack.SetSuperTrackedQuestID(questID)
		return true
	end


--------------------------------------------------
-- #5. ⚡ Event Dispatch & Handler Families
--------------------------------------------------

	-------------------------------------------------------
	-- #5a. Central Event Dispatcher
	-------------------------------------------------------

	local supplementalEventTraceFlags = {
		ADDON_LOADED = "showAddonLoaded",
		CLIENT_SCENE_CLOSED = "ClientSceneClosed",
		QUEST_LOOT_RECEIVED = "QuestLootReceived",
		QUEST_REMOVED = "QuestRemoved",
		UPDATE_INSTANCE_INFO = "UpdateInstanceInfo",
	}

	-- On Event Handler
	local function HandleEvents(frame, event, ...)
		local profile = RQE.db.profile
		local supplementalFlag = supplementalEventTraceFlags[event]
		if profile.debugMode and profile.debugLevel == "INFO+" and supplementalFlag
			and profile[supplementalFlag] and (event ~= "ADDON_LOADED" or select(1, ...) == "RQE") then
			print("RQE event:", event)
		end
		-- List of events to exclude from printing
		if (profile.debugLevel == "INFO" or profile.debugLevel == "INFO+") and profile.showEventDebugInfo then
			local excludeEvents = {
				["ADDON_LOADED"] = true,
				["BAG_UPDATE"] = true,
				["CHAT_MSG_CHANNEL"] = true,
				["CHAT_MSG_LOOT"] = true,
				["UNIT_INVENTORY_CHANGED"] = true,
				["NAME_PLATE_CREATED"] = true,
				["NAME_PLATE_UNIT_ADDED"] = true,
				["NAME_PLATE_UNIT_REMOVED"] = true,
				["PLAYER_STARTED_MOVING"] = true,
				["PLAYER_STOPPED_MOVING"] = true,
				["QUEST_LOG_UPDATE"] = true,
				["UNIT_AURA"] = true,
				["UNIT_SPELLCAST_RETICLE_CLEAR"] = true,
				["UNIT_SPELLCAST_RETICLE_TARGET"] = true,
				["UNIT_SPELLCAST_START"] = true,
				["UNIT_SPELLCAST_STOP"] = true,
				["UNIT_SPELLCAST_SUCCEEDED"] = true,
				["UPDATE_INVENTORY_DURABILITY"] = true,
			}

			-- Check if the event is not in the exclude list before printing
			if not excludeEvents[event] then
				print("|cffffff00EventHandler triggered with event:|r", event)	-- Print the event name in yellow

				-- Get the current memory usage of the addon
				local addonName = "RQE"
				RQE:CheckMemoryUsage()
				-- Previous Blizzard call changed 2026.09.25: local memoryUsage = GetAddOnMemoryUsage(addonName)
				local memoryUsage = RQE.API.Client.GetAddOnMemoryUsage(addonName)
				local memUsageText = string.format("|cffffc0cbRQE Usage: %.2f KB|r", memoryUsage)	-- Print the current memory usage with the event in pink
				print(memUsageText)
			end
		end

		-- Build the handler map on the first event and reuse it. Rebuilding this
		-- ~95-entry table on every event, including every UNIT_AURA, was wasted work.
		-- Every handler is defined at file level before any event fires and nothing
		-- replaces them afterwards, so the cached map stays current.
		local handlers = RQE.EventHandlerMap or {
			-- Previous code (commented out 2026.10.30): rebuilt this table on every event
			-- local handlers = {
			ACHIEVEMENT_EARNED = RQE.handleAchievementTracking,
			AREA_POIS_UPDATED = RQE.handleAreaPOI,
			ADDON_LOADED = RQE.handleAddonLoaded,
			BAG_NEW_ITEMS_UPDATED = RQE.BagNewItemsAdded,
			BAG_UPDATE = RQE.ReagentBagUpdate,
			BAG_UPDATE_DELAYED = RQE.handleBagUpdateDelayed,
			BANKFRAME_CLOSED = RQE.handleBankInventoryUpdate,
			BANKFRAME_OPENED = RQE.handleBankInventoryUpdate,
			BOSS_KILL = RQE.handleBossKill,
			CLIENT_SCENE_CLOSED = RQE.HandleClientSceneClosed,
			CLIENT_SCENE_OPENED = RQE.HandleClientSceneOpened,  -- MAY NEED TO COMMENT OUT AGAIN
			CONTENT_TRACKING_UPDATE = RQE.handleContentUpdate,
			CRAFTINGORDERS_CAN_REQUEST = RQE.handleCraftingOrdersCanRequest,
			CURRENCY_DISPLAY_UPDATE = RQE.handleRecipeMaterialUpdate,
			CRITERIA_EARNED = RQE.handleCriteriaEarned,
			ENCOUNTER_END = RQE.handleBossKill,
			FOG_OF_WAR_UPDATED = RQE.handleFogOfWarUpdate,
			GARRISON_MISSION_COMPLETE_RESPONSE = RQE.handleGarrisonMissionComplete,
			GOSSIP_CLOSED = RQE.handleGossipClosed,
			--GOSSIP_CONFIRM = RQE.handleGossipConfirm,
			GOSSIP_CONFIRM_CANCEL = RQE.handleGossipConfirmCancel,
			GET_ITEM_INFO_RECEIVED = RQE.handleRecipeMaterialUpdate,
			GOSSIP_SHOW = RQE.handleGossipShow,
			ITEM_COUNT_CHANGED = RQE.handleItemCountChanged,
			JAILERS_TOWER_LEVEL_UPDATE = RQE.handleJailersUpdate,
			--LEAVE_PARTY_CONFIRMATION = RQE.handleScenarioEvent,
			LFG_LIST_ACTIVE_ENTRY_UPDATE = RQE.handleLFGActive,
			MAIL_SUCCESS = RQE.handleMailSuccess,
			MERCHANT_UPDATE = RQE.handleMerchantUpdate,
			MINIMAP_UPDATE_ZOOM =  RQE.handleMiniMapZoom,
			NAVIGATION_DESTINATION_REACHED = RQE.handleNavDestinationReached,
			NEW_WMO_CHUNK = RQE.handleNewWMOChunk,
			OBJECT_ENTERED_AOI = RQE.handleObjectEnteredLeft,
			OBJECT_LEFT_AOI = RQE.handleObjectEnteredLeft,
			PLAYERBANKSLOTS_CHANGED = RQE.handleBankInventoryUpdate,
			PLAYER_CONTROL_GAINED = RQE.handlePlayerControlGained,
			PLAYER_CONTROL_LOST = RQE.handlePlayerControlLost,
			PLAYER_ENTERING_WORLD = RQE.handlePlayerEnterWorld,
			PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED = RQE.PlayerInsideQuestBlobStateChanged,
			PLAYER_LOGIN = RQE.handlePlayerLogin,
			PLAYER_LOGOUT = RQE.handlePlayerLogout,
			PLAYER_MAP_CHANGED = RQE.handlePlayerMapChanged,
			PLAYER_MOUNT_DISPLAY_CHANGED = RQE.handlePlayerMountDisplayChanged,
			PLAYER_REGEN_DISABLED = RQE.handlePlayerRegenDisabled,
			PLAYER_REGEN_ENABLED = RQE.handlePlayerRegenEnabled,
			PLAYER_STARTED_MOVING = RQE.handlePlayerStartedMoving,
			PLAYER_STOPPED_MOVING = RQE.handlePlayerStoppedMoving,
			PLAYER_TARGET_CHANGED = RQE.handleUpdateMouseoverUnit,
			QUEST_ACCEPTED = RQE.handleQuestAccepted,
			QUEST_AUTOCOMPLETE = RQE.handleQuestAutoComplete,
			QUEST_COMPLETE = RQE.handleQuestComplete,
			QUEST_CURRENCY_LOOT_RECEIVED = RQE.handleQuestCurrencyLootReceived,
			QUEST_DETAIL = RQE.handleQuestDetail,
			QUEST_FINISHED = RQE.handleQuestFinished,
			QUEST_LOG_CRITERIA_UPDATE = RQE.handleQuestLogCriteriaUpdate,
			QUEST_LOG_UPDATE = RQE.handleQuestStatusUpdate,
			QUEST_LOOT_RECEIVED = RQE.handleQuestLootReceived,
			-- QUEST_POI_UPDATE = RQE.handleQuestStatusUpdate,
			QUEST_PROGRESS = RQE.handleQuestProgress,
			QUEST_REMOVED = RQE.handleQuestRemoved,
			QUEST_TURNED_IN = RQE.handleQuestTurnIn,
			QUEST_WATCH_LIST_CHANGED = RQE.handleQuestWatchListChanged,
			QUEST_WATCH_UPDATE = RQE.handleQuestWatchUpdate,
			QUESTLINE_UPDATE = RQE.handleQuestlineUpdate,
			SCENARIO_COMPLETED = RQE.handleScenarioComplete,
			SCENARIO_CRITERIA_UPDATE = RQE.handleScenarioCriteriaUpdate,
			SCENARIO_UPDATE = RQE.handleScenarioUpdate,
			SPELLS_CHANGED = RQE.handleSpellsChanged,
			START_TIMER = RQE.handleStartTimer,
			SUPER_TRACKING_CHANGED = RQE.handleSuperTracking,
			SUPER_TRACKING_PATH_UPDATED = RQE.handleSuperTrackingPathUpdate,
			TASK_PROGRESS_UPDATE = RQE.handleQuestStatusUpdate,
			TRACKED_ACHIEVEMENT_UPDATE = RQE.handleTrackedAchieveUpdate,
			TRACKED_RECIPE_UPDATE = RQE.handleTrackedRecipeUpdate,
			UI_INFO_MESSAGE = RQE.handleUIInfoMessage,
			UNIT_AURA = RQE.handleUnitAura,
			UNIT_ENTERING_VEHICLE = RQE.handleUnitEnterVehicle,
			UNIT_EXITING_VEHICLE = RQE.handleZoneChange,
			UNIT_INVENTORY_CHANGED = RQE.handleUnitInventoryChange,
			UNIT_MODEL_CHANGED = RQE.handleUnitModelChange,
			UNIT_SPELLCAST_SUCCEEDED = RQE.handleUnitSpellCastSucceeded,
			UNIT_QUEST_LOG_CHANGED = RQE.handleUnitQuestLogChange,
			UPDATE_INSTANCE_INFO = RQE.handleInstanceInfoUpdate,
			UPDATE_OVERRIDE_ACTIONBAR = RQE.handleOverrideActionBar,
			UPDATE_VEHICLE_ACTIONBAR = RQE.handleVehicleActionBar,
			UPDATE_MOUSEOVER_UNIT = RQE.handleUpdateMouseoverUnit,
			UPDATE_SHAPESHIFT_COOLDOWN = RQE.handleUpdateShapeShiftCD,
			UPDATE_SHAPESHIFT_FORM = RQE.handleUpdateShapeShiftForm,
			-- UPDATE_UI_WIDGET = RQE.handleUpdateWidgetID,
			USER_WAYPOINT_UPDATED = RQE.handleUserWaypointUpdated,
			VARIABLES_LOADED = RQE.handleVariablesLoaded,
			WAYPOINT_UPDATE = RQE.handleWaypointUpdate,
			WORLD_STATE_TIMER_START = RQE.handleWorldStateTimerStart,
			WORLD_STATE_TIMER_STOP = RQE.handleWorldStateTimerStop,
			ZONE_CHANGED = RQE.handleZoneChange,
			ZONE_CHANGED_INDOORS = RQE.handleZoneChange,
			ZONE_CHANGED_NEW_AREA = RQE.handleZoneNewAreaChange
		}
		RQE.EventHandlerMap = handlers

		if handlers[event] then
			-- Pass the payload straight through. This avoids a new table per event, and
			-- unlike unpack({...}) it never drops arguments that follow a nil.
			handlers[event](frame, event, ...)
			-- Previous code (commented out 2026.10.30): copied the payload into a new table on every event
			-- handlers[event](frame, event, unpack({...}))
		else
			RQE.debugLog("Unhandled event:", event)
		end
	end


	-------------------------------------------------------
	-- #5b. Event Unregistration Stub
	-------------------------------------------------------

	-- Example: Unregister events that are no longer needed
	function RQE.UnregisterUnusedEvents()
		--Frame:UnregisterEvent("EVENT_NAME")
		return
	end


	-------------------------------------------------------
	-- #5c. Achievement, Content, Criteria & Mission Events
	-------------------------------------------------------

	-- Handles ACHIEVEMENT_EARNED events
	-- Fired when an achievement is gained
	function RQE.handleAchievementTracking(...)
		local event = select(2, ...)
		local achievementID = select(3, ...)
		local alreadyEarned = select(4, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventAchievementEarned then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: ACHIEVEMENT_EARNED event triggered for achivementID: " .. achievementID .. ", Already Earned Check: " .. tostring(alreadyEarned), 0xFA, 0x80, 0x72) -- Salmon color
		end

		RQE.UpdateTrackedAchievementList()
	end


	-- Handles CONTENT_TRACKING_UPDATE Events
	function RQE.handleContentUpdate(...)
		local event = select(2, ...)
		local contentType = select(3, ...)
		local id = select(4, ...)
		local isTracked = select(5, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if contentType == Enum.ContentTrackingType.Achievement then
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventContentTrackingUpdate then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: CONTENT_TRACKING_UPDATE event triggered for type: " .. tostring(contentType) .. ", id: " .. tostring(id) .. ", isTracked: " .. tostring(isTracked), 0xFA, 0x80, 0x72) -- Salmon color
			end

			RQE.UpdateTrackedAchievements(contentType, id, isTracked)
		end
	end


	-- Handles CRITERIA_EARNED event
	function RQE.handleCriteriaEarned(achievementID, description)
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventCriteriaEarned then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: CRITERIA_EARNED event triggered for achievementID: " .. tostring(achievementID) .. ", description: " .. description, 0xFA, 0x80, 0x72) -- Salmon color
		end
		RQE.UpdateTrackedAchievementList()
	end


	-- Handles TRACKED_ACHIEVEMENT_UPDATE event
	-- Fired when a timed event for an achievement begins or ends. The achievement does not have to be actively tracked for this to trigger
	function RQE.handleTrackedAchieveUpdate(achievementID, criteriaID, elapsed, duration)
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showTrackedAchievementUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: TRACKED_ACHIEVEMENT_UPDATE event triggered for achievementID: " .. tostring(achievementID) .. ", criteriaID: " .. tostring(criteriaID) .. ", elapsed: " .. tostring(elapsed) .. ", duration: " .. tostring(duration), 0xFA, 0x80, 0x72) -- Salmon color		
		end
		RQE.UpdateTrackedAchievementList()
	end


	-- Handles the FOG_OF_WAR_UPDATED event function
	function RQE.handleFogOfWarUpdate()
		-- Previous Blizzard call changed 2026.09.25: if IsFlying("player") then return end
		if RQE.API.Client.IsFlying("player") then return end
		-- Previous Blizzard call changed 2026.09.25: if IsMounted() then return end
		if RQE.API.Client.IsMounted() then return end
	end


	-- Handles the GARRISON_MISSION_COMPLETE_RESPONSE event function
	-- Fires when the player views the outcome of missions at a Command Table. 
	function RQE.handleGarrisonMissionComplete(...)
		local event = select(2, ...)
		local missionID = select(3, ...)
		local canComplete = select(4, ...)
		local success = select(5, ...)
		local overmaxSucceeded = select(6, ...)
		local followerDeaths = select(7, ...)
		local autoCombatResult = select(8, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		UpdateRQEQuestFrame()

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if isSuperTracking then
			UpdateFrame()
		end
	end


	-------------------------------------------------------
	-- #5d. Gossip Lifecycle Events
	-------------------------------------------------------

	-- Function that handles the GOSSIP_CLOSED event
	-- Fired when you close the talk window for an npc. (Seems to be called twice) 
	function RQE.handleGossipClosed()
		RQE:UpdateSeparateFocusFrame()	-- Updates the Focus Frame within the RQE when GOSSIP_CLOSED event fires acting as a fail safe for some "gossip' quests that may not trigger what is necessary to update this frame otherwise

		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super tracked quest ID found, skipping aura checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Determine the current stepIndex
		local stepIndex = RQE.AddonSetStepIndex or 1
		local stepData = questData[stepIndex]
		if not stepData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No step data available for quest ID:", questID, "stepIndex:", stepIndex)
			end
			return
		end

		-- Check if CheckDBBuff or CheckDBDebuff exists anywhere in the supertracked quest's data
		local function hasCheckDBBuffDebuff(data)
			for _, step in ipairs(data) do
				-- Check `check` field
				if stepData.funct and (stepData.funct == "CheckDBBuff" or stepData.funct == "CheckDBDebuff") then
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(4.5, function()
					-- Starts the periodic checks.
					RQE.API.Client.C_Timer.After(4.5, function()
						-- print("CheckDBBuff/CheckDBDebuff is present within the 'check' or 'checks' of the DB entry")
						RQE:StartPeriodicChecks()
					end)
				end

				-- Check `checks` field
				if step.checks then
					for _, checkData in ipairs(step.checks) do
						if checkData.funct and (checkData.funct == "CheckDBBuff" or checkData.funct == "CheckDBDebuff") then
							-- Previous Blizzard call changed 2026.09.25: C_Timer.After(4.5, function()
							-- Starts the periodic checks.
							RQE.API.Client.C_Timer.After(4.5, function()
								-- print("CheckDBBuff/CheckDBDebuff is present within the 'check' or 'checks' of the DB entry")
								RQE:StartPeriodicChecks()
							end)
						end
					end
				end
			end
			-- print("CheckDBBuff/CheckDBDebuff is NOT present within the 'check' or 'checks' of the DB entry")
		end

		local isBuffOrDebuffCheck = hasCheckDBBuffDebuff(questData)

		RQE.SelectGossipOption(nil, nil)
	end


	-- Function that handles the GOSSIP_CONFIRM event
	function RQE.handleGossipConfirm(...)
		local event = select(2, ...)
		local gossipID = select(3, ...)
		local text = select(4, ...)
		local cost = select(5, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end
	end


	-- Function that handles the GOSSIP_CONFIRM_CANCEL event
	function RQE.handleGossipConfirmCancel()
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if not isSuperTracking then return end

		-- Nils out the npcName and Gossip optionIndex so that the same selection won't be run over and over again
		RQE.SelectGossipOption(nil, nil)
	end


	-- Function that handles the GOSSIP_SHOW event
	-- Fires when you talk to an npc. 
	-- This event typically fires when you are given several choices, including choosing to sell item, select available and active quests, just talk about something, or bind to a location. Even when the the only available choices are quests, this event is often used instead of QUEST_GREETING.
	function RQE.handleGossipShow(...)
		local event = select(2, ...)
		local uiTextureKit = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if not isSuperTracking then return end

		if RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+" then
			RQE.GetAvailableQuests()
		else
			return
		end
	end


	-------------------------------------------------------
	-- #5e. Inventory, Bag, Mail & Merchant Events
	-------------------------------------------------------

	-- Handles ITEM_COUNT_CHANGED event
	function RQE.handleItemCountChanged(...)
		local event = select(2, ...)
		local itemID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showItemCountChanged then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: ITEM_COUNT_CHANGED event triggered for event: " .. tostring(event) .. ", ItemID: " .. tostring(itemID), 1, 0.65, 0.5) -- Light Salmon
		end

		-- Check if we need to run StartPeriodicChecks
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super-tracked quest ID found, skipping inventory checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		local currentStep =
			tonumber(RQE.AddonSetStepIndex)
			or (RQE.LastClickedButtonRef and RQE.LastClickedButtonRef.stepIndex)
			or 1

		local stepData = questData[currentStep]
		if not stepData then return end

		-- Determine whether THIS step uses CheckDBInventory
		local function stepUsesInventoryCheck(step)
			-- direct funct
			if step.funct == "CheckDBInventory" then
				return true
			end

			-- checks[] sub-entries
			if step.checks then
				for _, checkData in ipairs(step.checks) do
					if checkData.funct == "CheckDBInventory" then
						return true
					end
				end
			end

			return false
		end

		local shouldRun = stepUsesInventoryCheck(stepData)

		-- ================================
		-- ONLY RUN PERIODIC CHECKS IF CURRENT STEP NEEDS IT
		-- ================================
		if shouldRun then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("ITEM_COUNT_CHANGED relevant for current stepIndex:", currentStep, "-> running StartPeriodicChecks()")
			end

			-- slight delay to let item count settle
			if questID then
				RQE:QueuePeriodicChecks("ITEM_COUNT_CHANGED", 0.2, questID)
			else
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after ITEM_COUNT_CHANGED fires
				end)
			end
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("ITEM_COUNT_CHANGED ignored: current step does not require CheckDBInventory")
			end
		end
	end


	-- Refresh displayed item counts and recheck inventory-based steps after bag changes settle.
	function RQE.handleBagUpdateDelayed()
		RQE:QueueInventoryCountDisplayRefresh()
		if RQE.recipeTrackingFrame then RQE:UpdateRecipeTrackingFrame() end
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not CurrentStepUsesInventoryCheck(questID) then return end
		RQE:QueuePeriodicChecks("BAG_UPDATE_DELAYED", 0.2, questID)
	end

	-- Handles BAG_NEW_ITEMS_UPDATED event
	function RQE.BagNewItemsAdded()
		-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then return end
		if RQE.API.Client.InCombatLockdown() then return end

		if RQE.db.profile.debugLevel == "INFO+" then
			print("|cffffff00BAG_NEW_ITEMS_UPDATED triggered.|r")
		end

		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super-tracked quest ID found, skipping inventory checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Check if CheckDBInventory exists anywhere in the supertracked quest's data
		local currentStep =
			tonumber(RQE.AddonSetStepIndex) or
			(RQE.LastClickedButtonRef and RQE.LastClickedButtonRef.stepIndex) or 1

		local stepData = questData[currentStep]
		if not stepData then return end

		-- Return whether the current step contains a direct or grouped inventory requirement.
		local function stepUsesInventoryCheck(step)
			if step.funct == "CheckDBInventory" then return true end
			if step.checks then
				for _, chk in ipairs(step.checks) do
					if chk.funct == "CheckDBInventory" then return true end
				end
			end
			return false
		end

		local isInventoryCheck = stepUsesInventoryCheck(stepData)

		if isInventoryCheck then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.2, function()
			-- Starts the periodic checks.
			RQE.API.Client.C_Timer.After(1.2, function()
				RQE:StartPeriodicChecks()
			end)
		end
	end


	-- Handles BAG_UPDATE event:
	-- Fired when a bags inventory changes
	function RQE.ReagentBagUpdate(...)
		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- BAG_UPDATE_DELAYED evaluates inventory steps after the bag change settles.
	end


	-- Function that handles the MAIL_SUCCESS event
	function RQE.handleMailSuccess(...)
		local event = select(2, ...)
		local itemID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if not isSuperTracking then return end

		local questID = RQE.API.GetSuperTrackedQuestID()
		local questData = questID and RQE.getQuestData(questID)
		if not questData then return end

		local currentStep =
			tonumber(RQE.AddonSetStepIndex) or
			(RQE.LastClickedButtonRef and RQE.LastClickedButtonRef.stepIndex) or 1

		local stepData = questData[currentStep]
		if not stepData then return end

		-- Return whether the current step contains a direct or grouped inventory requirement.
		local function stepUsesInventoryCheck(step)
			if step.funct == "CheckDBInventory" then return true end
			if step.checks then
				for _, chk in ipairs(step.checks) do
					if chk.funct == "CheckDBInventory" then return true end
				end
			end
			return false
		end

		if stepUsesInventoryCheck(stepData) then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
			-- Starts the periodic checks.
			RQE.API.Client.C_Timer.After(3, function()
				RQE:StartPeriodicChecks()
			end)
		end
	end


	-- Handles MERCHANT_UPDATE event:
	-- Fires when an item is bought
	function RQE.handleMerchantUpdate()
		if not RQE.db.profile.autoClickWaypointButton then return end

		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super-tracked quest ID found, skipping merchant update checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Determine the current stepIndex
		local stepIndex = RQE.LastClickedButtonRef and RQE.LastClickedButtonRef.stepIndex or 1
		local stepData = questData[stepIndex]

		-- Validate that stepData exists before continuing
		if not stepData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No step data available for quest ID:", questID, "stepIndex:", stepIndex)
			end
			return
		end

		-- Check if the current step relies on inventory checks
		local function stepUsesInventoryCheck(step)
			if step.funct == "CheckDBInventory" then
				return true
			end
			if step.checks then
				for _, chk in ipairs(step.checks) do
					if chk.funct == "CheckDBInventory" then
						return true
					end
				end
			end
			return false
		end

		local isInventoryCheck = stepUsesInventoryCheck(stepData)

		-- local isInventoryCheck = false
		-- if stepData.funct and stepData.funct == "CheckDBInventory" then
			-- isInventoryCheck = true
		-- elseif stepData.checks then
			-- for _, checkData in ipairs(stepData.checks) do
				-- if checkData.funct and checkData.funct == "CheckDBInventory" then
					-- isInventoryCheck = true
					-- break
				-- end
			-- end
		-- end

		-- If the current step is tied to inventory checks, re-run periodic checks
		if isInventoryCheck then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("MERCHANT_UPDATE related to current stepIndex:", stepIndex, "for questID:", questID)
			end
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
			-- Starts the periodic checks.
			RQE.API.Client.C_Timer.After(1.3, function()
				if RQE.db.profile.debugLevel == "INFO+" then
					print("~~ Running RQE:StartPeriodicChecks() from MERCHANT_UPDATE ~~")
				end
				RQE:StartPeriodicChecks() -- Checks 'funct' for current quest in DB after MERCHANT_UPDATE fires
			end)
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("MERCHANT_UPDATE not related to current stepIndex:", stepIndex, "for questID:", questID)
			end
		end
	end


	-- Handles UNIT_INVENTORY_CHANGED event
	-- Rechecks active inventory steps when the player's inventory or equipment changes
	function RQE.handleUnitInventoryChange(...)
		local unitTarget = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if unitTarget ~= "player" then return end
		if not RQE.db.profile.autoClickWaypointButton then return end

		local questID = RQE.API.GetSuperTrackedQuestID()
		if not CurrentStepUsesInventoryCheck(questID) then return end
		RQE:QueuePeriodicChecks("UNIT_INVENTORY_CHANGED", 0.2, questID)
	end


	-------------------------------------------------------
	-- #5f. Combat Lockdown & Deferred Replay
	-------------------------------------------------------

	-- Function that handles PLAYER_REGEN_DISABLED event
	-- Fired whenever you enter combat, as normal regen rates are disabled during combat. This means that either you are in the hate list of a NPC or that you've been taking part in a pvp action (either as attacker or victim). 
	function RQE.handlePlayerRegenDisabled()
		if RQE.EnforceObjectiveTrackerVisibility then RQE:EnforceObjectiveTrackerVisibility() end
	end


	-- Function that runs after leaving combat or PLAYER_REGEN_ENABLED
	-- Fired after ending combat, as regen rates return to normal. Useful for determining when a player has left combat. 
	-- This occurs when you are not on the hate list of any NPC, or a few seconds after the latest pvp attack that you were involved with.
	function RQE.handlePlayerRegenEnabled()
		if RQE._inventoryRefreshAfterCombat then RQE:QueueInventoryCountDisplayRefresh() end
		local mythicMode = RQE.db.profile.mythicScenarioMode
		if RQE.EnforceObjectiveTrackerVisibility then RQE:EnforceObjectiveTrackerVisibility() end

		-- Reapply the latest tracker settings after a combat-time visibility request.
		if RQE.UpdateTrackerVisibilityAfterCombat then
			RQE.UpdateTrackerVisibilityAfterCombat = nil
			RQE:UpdateTrackerVisibility()
		end

		-- Apply the latest automatic tracking request deferred by combat only after
		-- Blizzard's combat UI transition has settled. The common helper also keeps
		-- this deferred request out of an open World Map refresh.
		if RQE.PendingCombatSuperTrackQuestID then
			local questID = RQE.PendingCombatSuperTrackQuestID
			local isNearestSelection = RQE.PendingCombatSuperTrackIsNearestSelection
			local selectionContext = RQE.PendingCombatSuperTrackContext
			RQE.PendingCombatSuperTrackQuestID = nil
			RQE.PendingCombatSuperTrackIsNearestSelection = nil
			RQE.PendingCombatSuperTrackContext = nil
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
			-- Selects the appropriate quest for automatic supertracking.
			RQE.API.Client.C_Timer.After(0.5, function()
				RQE:AutoSetSuperTrackedQuestID(questID, isNearestSelection, selectionContext)
			end)
		end

		-- Macro edits made in combat were queued but never replayed on Retail or
		-- Forever, so a quest finished in combat could leave its macro behind. Once
		-- the deferred supertrack above has applied, drop the stale queues and match
		-- the macro to the RQEFrame: clear it when the frame is empty, otherwise
		-- rebuild it for the current step (or searched preview) with the usual flag.
		RQE.API.Client.C_Timer.After(0.6, function()
			if RQE.API.Client.InCombatLockdown() or not RQEMacro then return end
			-- A manual switch to a quest without DB guidance still owns its queued
			-- clear: CreateMacroForCurrentStep cannot rebuild that quest's macro.
			local pendingQuestMacroClear = false
			for _, operation in ipairs(RQEMacro.pendingMacroClears or {}) do
				local name = type(operation) == "table" and operation.name or operation
				if name == "RQE Macro" then pendingQuestMacroClear = true; break end
			end
			RQEMacro.pendingMacroSets = {}
			RQEMacro.pendingMacroOperations = {}
			RQEMacro.pendingMacroClears = {}

			local isSearchedPreview = RQE.CanNavigateSearchedQuestSteps
				and RQE:CanNavigateSearchedQuestSteps(tonumber(RQE.searchedQuestID))
			local displayedQuestID = tonumber(RQE.DisplayedQuestID)
			local currentQuestID = tonumber(RQE.API.GetSuperTrackedQuestID())
			local cannotRebuildPendingClear = pendingQuestMacroClear
				and (not currentQuestID or currentQuestID <= 0 or not RQE.getQuestData(currentQuestID))
			if not isSearchedPreview and (not displayedQuestID or displayedQuestID == 0 or cannotRebuildPendingClear) then
				RQEMacro:ClearMacroContentByName("RQE Macro")
				RQE.Buttons.UpdateMagicButtonVisibility()
			else
				RQE.isCheckingMacroContents = true
				RQEMacro:CreateMacroForCurrentStep()	-- Rebuilds the macro after combat for the quest shown in RQEFrame
				-- Releases the macro-content inspection guard.
				RQE.API.Client.C_Timer.After(0.3, function()
					RQE.isCheckingMacroContents = false
				end)
			end
		end)

		-- Clears the SeparateFocusFrame after combat ends
		if RQE.ClearSeparateFocusFrameAfterCombat then
			RQE:ClearSeparateFocusFrame()
			RQE.ClearSeparateFocusFrameAfterCombat = false

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
			-- Creates the macro for current step.
			RQE.API.Client.C_Timer.After(1.3, function()
				RQE.isCheckingMacroContents = true
				RQEMacro:CreateMacroForCurrentStep()-- Checks for macro status if PLAYER_REGEN_ENABLED event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.3, function()
				-- Releases the macro-content inspection guard.
				RQE.API.Client.C_Timer.After(0.3, function()
					RQE.isCheckingMacroContents = false
				end)
			end)
		end

		-- Combat prevents secure macro edits. Rebuild the currently selected
		-- search preview now, rather than replaying an older pickup/step macro.
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID)
			and RQEMacro and RQEMacro.CreateMacroForCurrentStep then
			RQEMacro:CreateMacroForCurrentStep()
			RQE:UpdateSeparateFocusFrame()
		end

		-- Updates RQEWorldQuestFrame after combat ends
		if RQE.RunUpdateRQEWorldQuestFrame then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Updates the RQE world quest frame.
			RQE.API.Client.C_Timer.After(0.2, function()
				-- Clear first so a redraw blocked by renewed combat can request another retry.
				RQE.RunUpdateRQEWorldQuestFrame = false
				UpdateRQEWorldQuestFrame()
				-- Previous code (commented out 2026.10.31): cleared a retry requested when combat resumed before this callback
				-- UpdateRQEWorldQuestFrame()
				-- RQE.RunUpdateRQEWorldQuestFrame = false
			end)
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerRegenEnabled then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Entering handlePlayerRegenEnabled function.", 1, 0.65, 0.5) -- Light Salmon
		end

		if not mythicMode then
			-- Check and execute any deferred scenario updates
			if RQE.deferredScenarioCriteriaUpdate then
				RQE.updateScenarioCriteriaUI()
				RQE.deferredScenarioCriteriaUpdate = false
			end

			-- Check and execute any deferred scenario updates
			if RQE.deferredScenarioUpdate then
				RQE.updateScenarioUI()
				RQE.deferredScenarioUpdate = false
			end
		end

		-- After leaving combat, only start periodic checks if the current DB step contains a CheckDBInventory check
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.85, function()
		RQE.API.Client.C_Timer.After(0.85, function()
			-- Don’t do anything if we somehow re-entered combat
			-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
			if RQE.API.Client.InCombatLockdown() then
				return
			end

			-- Get the currently super-tracked quest
			local questID = RQE.API.GetSuperTrackedQuestID()
			if not questID or questID <= 0 then
				return
			end

			local questData = RQE.getQuestData(questID)
			if not questData then
				return
			end

			-- Checks to make sure that the SeparateFocusFrame contains information when it should
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.15, function()
			RQE.API.Client.C_Timer.After(1.15, function()
				RQE:CheckAndRefreshSeparateFocusFrame()		-- Checks SeparateFocusFrame and refreshes it if RQEFrame has quest data but SeparateFocusFrame is empty when PLAYER_REGEN_ENABLED event fires
			end)

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.75, function()
			-- Checks the separate focus has text but RQE frame missing quest.
			RQE.API.Client.C_Timer.After(1.75, function()
				RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()		-- Checks if SeparateFocusFrame has meaningful text while RQEFrame is missing quest info when PLAYER_REGEN_ENABLED event fires
			end)

			-- Determine the current stepIndex (same general approach you use elsewhere)
			local stepIndex = tonumber(RQE.AddonSetStepIndex) or 1
			local stepData = questData[stepIndex]
			if not stepData then
				return
			end

			-- Check for CheckDBInventory in either stepData.funct or stepData.checks[*].funct
			local hasInventoryCheck = false

			if type(stepData.checks) == "table" then
				for _, checkData in ipairs(stepData.checks) do
					if checkData and checkData.funct == "CheckDBInventory" then
						hasInventoryCheck = true
						break
					end
				end
			elseif type(stepData.funct) == "string" then
				-- funct can be a single name or a space-separated list in your DB
				if stepData.funct:find("CheckDBInventory", 1, true) then
					hasInventoryCheck = true
				end
			end

			if hasInventoryCheck then
				RQE:StartPeriodicChecks()
				if RQE.db.profile.debugLevel == "INFO+" then
					DEFAULT_CHAT_FRAME:AddMessage(("PLAYER_REGEN_ENABLED: StartPeriodicChecks() (Inventory check) | QID: %s | Step: %s"):format(tostring(questID), tostring(stepIndex)), 0.46, 0.62, 1)
				end
			else
				if RQE.db.profile.debugLevel == "INFO+" then
					DEFAULT_CHAT_FRAME:AddMessage(("PLAYER_REGEN_ENABLED: Skipped StartPeriodicChecks() (no Inventory check) | QID: %s | Step: %s"):format(tostring(questID), tostring(stepIndex)), 0.46, 0.62, 1)
				end
			end
		end)
	end


	-------------------------------------------------------
	-- #5g. Player Lifecycle, Map & Addon Events
	-------------------------------------------------------

	-- Function that handles the PLAYER_MAP_CHANGED event
	function RQE.handlePlayerMapChanged(...)
		local event = select(2, ...)
		local oldMapID = select(3, ...)
		local newMapID = select(4, ...)

		-- Auto-Track Zone Quests must use the exact same path as the ZQ button for
		-- every player-map transition, including transitions that do not reach
		-- ZONE_CHANGED_NEW_AREA.  Wait briefly for Blizzard's player map to settle
		-- and suppress duplicate PLAYER_MAP_CHANGED notifications for the same map.
		if RQE.db and RQE.db.profile and RQE.db.profile.autoTrackZoneQuests then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Refreshes automatic zone-quest tracking after the player's map settles.
			RQE.API.Client.C_Timer.After(0.1, function()
				if not (RQE.db and RQE.db.profile and RQE.db.profile.autoTrackZoneQuests) then
					return
				end

				-- Previous Blizzard call changed 2026.09.25: local currentMapID = C_Map.GetBestMapForUnit("player")
				local currentMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
				if not currentMapID or RQE.LastAutoTrackedZoneMapID == currentMapID then
					return
				end

				RQE.LastAutoTrackedZoneMapID = currentMapID
				RQE.DisplayCurrentZoneQuests()
			end)
		else
			RQE.LastAutoTrackedZoneMapID = nil
		end

		-- Tracker steps are intentionally re-evaluated on real map transitions,
		-- never on the movement-distance ticker. Use the event's old map as a first
		-- baseline when available so the character cache survives an ordinary reload.
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
		RQE.API.Client.C_Timer.After(0.15, function()
			-- Previous Blizzard call changed 2026.09.25: local currentMapID = C_Map.GetBestMapForUnit("player") or tonumber(newMapID)
			local currentMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player") or tonumber(newMapID)
			local previousMapID = RQE.LastTrackerStepCacheMapID or tonumber(oldMapID)
			RQE.LastTrackerStepCacheMapID = currentMapID or previousMapID

			if currentMapID and previousMapID and currentMapID ~= previousMapID then
				if RQE.RefreshTrackedQuestStepIndexes then
					RQE:RefreshTrackedQuestStepIndexes()
				end
				RQE.trackerBlizzardPOICache = nil
				if UpdateRQEQuestFrame then
					UpdateRQEQuestFrame()
				end
			end
		end)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end
	end


	-- Function that runs after leaving combat or PLAYER_MOUNT_DISPLAY_CHANGED
	function RQE.handlePlayerMountDisplayChanged()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerMountDisplayChanged then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Entering handlePlayerRegenEnabled function.", 1, 0.65, 0.5) -- Light Salmon
		end

		RQE:UpdateCoordinates()
		RQE.StepDistanceOverride = true
		RQE:UpdateStepDistance()
		RQE.StepDistanceOverride = false

		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()

		if not OnTaxi and not isResting then
			if not RQE.hoveringOnFrame then
				RQE.SortOnly = true
				RQE:SortWatchedQuestsByProximity()	-- Sorts RQEQuestFrame when PLAYER_MOUNT_DISPLAY_CHANGED event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
				-- Clears the temporary sort-only refresh mode.
				RQE.API.Client.C_Timer.After(0.5, function()
					RQE.SortOnly = false
				end)
			end
		end

		-- Previous Blizzard call changed 2026.09.25: if not InCombatLockdown() then
		if not RQE.API.Client.InCombatLockdown() then
			-- Previous Blizzard call changed 2026.09.25: local isMounted = IsMounted()
			local isMounted = RQE.API.Client.IsMounted()
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Selects the closest quest after a confirmed mount-state change.
			RQE.API.Client.C_Timer.After(0.1, function()
				if isMounted then
					RQE:AutoSuperTrackClosestQuest()	-- Fires with the PLAYER_MOUNT_DISPLAY_CHANGED event
				end
			end)
		end

		-- Check to advance to next step in quest
		if RQE.db.profile.autoClickWaypointButton then
			local extractedQuestID
			if RQE.QuestIDText and RQE.QuestIDText:GetText() then
				extractedQuestID = RQE.DisplayedQuestID
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerMountDisplayChanged then
					DEFAULT_CHAT_FRAME:AddMessage("Debug: ExtractedQuestID: " .. tostring(extractedQuestID), 1, 0.65, 0.5) -- Light Salmon
				end
			else
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerMountDisplayChanged then
					DEFAULT_CHAT_FRAME:AddMessage("Debug: No quest ID extracted from text.", 1, 0.65, 0.5) -- Light Salmon
				end
			end

			-- Determine questID based on various fallbacks
			local questID = RQE.searchedQuestID or extractedQuestID or RQE.API.GetSuperTrackedQuestID()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerMountDisplayChanged then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Final QuestID for advancing step: " .. tostring(questID), 1, 0.65, 0.5) -- Light Salmon
			end
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerMountDisplayChanged then
				DEFAULT_CHAT_FRAME:AddMessage("PLAYER_REGEN_ENABLED Debug: Checked memory usage.", 0.46, 0.62, 1)	-- Cornflower Blue
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end
	end


	-- Function that handles the PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event
	function RQE.PlayerInsideQuestBlobStateChanged(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local inBlobState = select(4, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()

		if inBlobState then
			RQE.ActiveTaskQuests[questID] = true
		else
			RQE.ActiveTaskQuests[questID] = nil
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.55, function()
			-- Creates the macro for current step.
			RQE.API.Client.C_Timer.After(0.55, function()
				RQE.isCheckingMacroContents = true
				RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Releases the macro-content inspection guard.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE.isCheckingMacroContents = false
				end)
			end)
		end

		-- TQ visibility is defined by the blob state, so refresh on both entry and exit.
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
		RQE.API.Client.C_Timer.After(0.1, function()
			if UpdateRQEQuestFrame then
				UpdateRQEQuestFrame()
			end
		end)
	end


	-- Handling PLAYER_LOGIN Event
	-- Triggered immediately before PLAYER_ENTERING_WORLD on login and UI Reload, but NOT when entering/leaving instances
	function RQE.handlePlayerLogin()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerLogin then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Entering handlePlayerLogin function.", 0.68, 0.85, 0.9)	-- Light Blue
		end

		-- Initialize other components of your AddOn
		RQE:InitializeAddon()
		RQE:InitializeFrame()
		RQE:InitializeObjectiveTrackerHooks()

		-- ProfileManager schedules character-state restoration after world entry,
		-- independently of errors in these gameplay initialization calls.

		-- Add this line to update coordinates when player logs in
		RQE:UpdateCoordinates()
		RQE.StepDistanceOverride = true
		RQE:UpdateStepDistance()
		RQE.StepDistanceOverride = false

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Fetch current MapID to have option of appearing with Frame
		RQE:UpdateMapIDDisplay()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.75, function()
		-- Updates the tracker visibility.
		RQE.API.Client.C_Timer.After(1.75, function()
			RQE:UpdateTrackerVisibility()
		end)

		-- AceDB is initialized once by OnInitialize; never construct a placeholder DB here.
		if RQE.db.profile.removeWQatLogin then
			RemoveAllTrackedWorldQuests()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showPlayerLogin then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Removed all tracked World Quests.", 0.68, 0.85, 0.9)	-- Light Blue
			end
		end

		RQE:ConfigurationChanged()

		-- Use AceDB's actual selection, including a deliberately assigned Default.
		RQE:RequestProfileApply()
		if RQE.db.profile.debugLevel == "INFO+" then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Active profile: " .. RQE.db:GetCurrentProfile(), 0.68, 0.85, 0.9)
		end

		RQE:WatchAutoCompletableUnwatchedQuests(true)	-- Auto-watch only auto-completable quests on login

		if RQE.db.profile.autoTrackZoneQuests then
			RQE.DisplayCurrentZoneQuests()
			if RQE.db.profile.debugLevel == "INFO+" then
				DEFAULT_CHAT_FRAME:AddMessage("Debug (From PLAYER_LOGIN): Updated tracked quests to current zone.", 0.68, 0.85, 0.9)	-- Light Blue
			end
		end

		RQE:SetupOverrideMacroBinding()  -- Set the key binding using the created MagicButton
		RQE:ReapplyMacroBinding()
		RQE:RemoveWorldQuestsIfOutOfSubzone()	-- Removes WQ that are auto watched that are not in the current player's area
		RQE.UntrackAutomaticWorldQuests()

		-- Check if autoClickWaypointButton is selected in the configuration
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
		RQE.API.Client.C_Timer.After(2.5, function()
			if RQE.db.profile.autoClickWaypointButton then
				local currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
				-- Click the "W" Button is autoclick is selected and no steps or questData exist
				RQE.ClickQuestLogIndexButton(currentSuperTrackedQuestID)
			end
		end)

		local loginDebugLogCaptureGeneration = RQE.GetDebugLogCaptureGeneration and RQE:GetDebugLogCaptureGeneration() or nil
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(6, function()
		-- Runs the delayed login log sweep without replacing a newer capture session.
		RQE.API.Client.C_Timer.After(6, function()
			-- Do not let the delayed login sweep overwrite a quest-data capture that
			-- started afterwards, or revive a Debug Log the player has since closed.
			if RQE.IsDebugLogQuestCaptureActive and RQE:IsDebugLogQuestCaptureActive() then
				return
			end
			if loginDebugLogCaptureGeneration and RQE.GetDebugLogCaptureGeneration
				and RQE:GetDebugLogCaptureGeneration() ~= loginDebugLogCaptureGeneration then
				return
			end

			RQE.GetMissingQuestData()	-- This will run a function in a sister add-on to obtain information for the DB file, but will only call that function if user is on the correct bnet account
		end)

		if RQE.db.profile.autoClickWaypointButton then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(12, function()
			-- Finds the quest zone transition.
			RQE.API.Client.C_Timer.After(12, function()
				local isSuperTracking = RQE.API.IsSuperTrackingQuest()
				if isSuperTracking then
				local questID = RQE.API.GetSuperTrackedQuestID()
					RQE.DontPrintTransitionBits = true
					RQE:FindQuestZoneTransition(questID)
					RQE.DontPrintTransitionBits = false
				end
			end)
		end
	end


	-- Handles the AREA_POIS_UPDATED event function
	function RQE.handleAreaPOI()
		-- Previous Blizzard call changed 2026.09.25: if IsFlying("player") then return end
		if RQE.API.Client.IsFlying("player") then return end

		-- Previous Blizzard call changed 2026.09.25: local isInRaid = IsInRaid()
		local isInRaid = RQE.API.Client.IsInRaid()
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()
		-- Previous Blizzard call changed 2026.09.25: local isIndoors = IsIndoors()
		local isIndoors = RQE.API.Client.IsIndoors()

		if not isInRaid then
			-- AREA_POIS_UPDATED is raised while Retail's map provider builds Area POI
			-- tooltips and their UI widgets. Do not restore super-tracking here: that
			-- writes to the same map state and can taint the widget layout. Saved
			-- super-tracking is restored on login and PLAYER_ENTERING_WORLD instead.
			if isResting and isIndoors then
				UpdateFrame()
				RQE:StartPeriodicChecks()
			end
		end
	end


	-- Function to handle ADDON_LOADED
	-- Fires after an AddOn has been loaded and is typically the first event to fire (running after all .lua files have been run and SavedVariables have loaded)
	function RQE.handleAddonLoaded(self, event, addonName, containsBindings)
		-- TomTom can finish loading after RQE. Its saved pins are restored by its
		-- ADDON_LOADED handler, so reconcile on the next frame after both handlers.
		if addonName == "TomTom" then
			-- Reconciles saved flight-master waypoint ownership after login.
			RQE.API.Client.C_Timer.After(0, function() RQE:ReconcileFlightMasterWaypointAfterLogin() end)
			return
		end

		-- Only proceed if RQE is the addon being loaded
		if addonName == "RQE" then
			RQE.infoLog("ADDON_LOADED for Rhodan's Quest Explorer")
		else
			return
		end

		if RQE.RestoreFramePosition then
			RQE:RestoreFramePosition()
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("RestoreFramePosition() is not available during ADDON_LOADED.")
			end
		end

		-- Initialize Flags
		RQE.AddonLoadedonPlayerEnteringWorldFirstTime = true
		RQE.BagNewItemsRunning = false
		RQE.BlacklistUnderway = false
		RQE.CheckClickWButtonPossible = false
		RQE.CheckNClickWButtonAfterCombat = false
		RQE.ClearButtonPressed = false
		RQE.CreateMacroForCheckAndSetFinalStep = false
		RQE.CreateMacroForQuestLogIndexButton = false
		RQE.CreateMacroForSetInitialWaypoint = false
		RQE.CreateMacroForUpdateSeparateFocusFrame = false
		RQE.DataDeletedfromDBFile = false
		RQE.deferredScenarioUpdate = false
		RQE.DontCloseMap = false
		RQE.DontUpdateFrame = false
		RQE.DirectionChangedUpdateRQEFrame = false
		RQE.GreaterThanOneProgress = false
		RQE.HasPortaledOrHearthed = false
		RQE.hoveringOnRQEFrameAndButton = false
		RQE.isCheckingCoordinateDistanceConditional = false
		RQE.isCheckingMacroContents = false
		RQE.isMonitoringCoordinateDistance = false
		RQE.OkayCheckBonusQuests = false
		RQE.OkayToUpdateFollowingTrack = true
		RQE.OkayToUpdateSeparateFF = false
		RQE.OkayToUpdateSeparateFFOnce = true
		RQE.OkayWaypointButtonToMove = false
		RQE.ManualStepOverrideQLIB = false
		RQE.NavigationDestinationReached = false
		RQE.NearestFlightMasterSet = false
		RQE.PeriodicIsFiring = false
		RQE.QuestAddedForWatchListChanged = false
		RQE.QuestRemoved = false
		RQE.QuestLogIndexButtonPressed = false
		RQE.QuestTrackerHiddenSuperTrackedPressed = false
		RQE.QuestWatchFiringNoUnitQuestLogUpdateNeeded = false
		RQE.QuestWatchUpdateFired = false
		RQE.RebuildOnlyOnce = false
		RQE.ReClickQuestLogIndexButtonAfterCombat = false
		RQE.ReEnableRQEFrames = false
		RQE.ShapeshiftUpdated = false
		RQE.SortOnly = false
		RQE.StartPerioFromInstanceInfoUpdate = false
		RQE.StartPerioFromItemCountChanged = false
		RQE.StartPerioFromPlayerControlGained = false
		RQE.StartPerioFromPlayerEnteringWorld = false
		RQE.StartPerioFromQuestAccepted = false
		RQE.StartPerioFromQuestComplete = false
		RQE.StartPerioFromQuestTurnedIn = false
		RQE.StartPerioFromQuestWatchUpdate = false
		RQE.StartPerioFromSuperTrackChange = false
		RQE.StartPerioFromUnitQuestLogChanged = false
		RQE.StartPerioFromUQLC = false
		RQE.StepDistanceOverride = false
		RQE.SuperTrackChangeRanStartPeriodicChecks = false
		RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded = false
		RQE.UIInfoUpdateFired = false
		RQE.UnitQuestLogChangedFired = false
		RQE.WaypointButtonHover = false

		-- Making sure that the variables are cleared
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if not isSuperTracking then
			RQE.CurrentlySuperQuestID = nil
			RQE.isSuperTracking = false
			RQE.SuperTrackChangeToDifferentQuestOccurred = false
			RQE.SuperTrackUpdatingFrameWithStepTextInfo = false
		else
			RQE.CurrentlySuperQuestID = RQE.API.GetSuperTrackedQuestID()
		end

		-- Initialize the saved variable if it doesn't exist
		RQE_TrackedAchievements = RQE_TrackedAchievements or {}

		-- Ensure your addon uses this saved variable for tracking
		RQE.TrackedAchievementIDs = RQE_TrackedAchievements

		-- Add this line to update tracked achievements as soon as the addon is loaded
		if RQE.UpdateTrackedAchievements then
			RQE.UpdateTrackedAchievements()
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("UpdateTrackedAchievements() is not available during ADDON_LOADED.")
			end
		end

		if RQE.UpdateTrackedAchievementList then
			RQE.UpdateTrackedAchievementList()
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("UpdateTrackedAchievementList() is not available during ADDON_LOADED.")
			end
		end

		-- Hide the default objective tracker and make other UI adjustments after a short delay
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		RQE.API.Client.C_Timer.After(0.5, function()
			HideObjectiveTracker()

			if AdjustQuestItemWidths then
				AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())  -- Adjust quest item widths based on frame width
			end

			if RQE.UpdateFrameOpacity then
				RQE:UpdateFrameOpacity()  -- Update the frame opacity
			end
		end)
	end


	-------------------------------------------------------
	-- #5h. Scenario, Group & Timer Events
	-------------------------------------------------------

	-- Function to handle BOSS_KILL or ENCOUNTER_END events to update Scenario Frame
	function RQE.handleBossKill(...)
		local event = select(2, ...)

		-- Print messages based on the event
		if event == "BOSS_KILL" then
			local encounterID = select(3, ...)
			local encounterName = select(4, ...)

			-- Print Event-specific Args
			if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
				local args = {...}  -- Capture all arguments into a table
				for i, arg in ipairs(args) do
					if type(arg) == "table" then
						print("Arg " .. i .. ": (table)")
						for k, v in pairs(arg) do
							print("  " .. tostring(k) .. ": " .. tostring(v))
						end
					else
						print("Arg " .. i .. ": " .. tostring(arg))
					end
				end
			end

			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not isSuperTracking then return end

			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.BossKill then
				DEFAULT_CHAT_FRAME:AddMessage("BOSS_KILL event triggered. EncounterID: " .. tostring(encounterID) .. ", Encounter Name: " .. tostring(encounterName), 0.85, 0.33, 0.83)  -- Fuchsia Color
			end

		elseif event == "ENCOUNTER_END" then
			local encounterID = select(3, ...)
			local encounterName = select(4, ...)
			local difficultyID = select(5, ...)
			local groupSize = select(6, ...)
			local success = select(7, ...)

			-- Print Event-specific Args
			if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
				local args = {...}  -- Capture all arguments into a table
				for i, arg in ipairs(args) do
					if type(arg) == "table" then
						print("Arg " .. i .. ": (table)")
						for k, v in pairs(arg) do
							print("  " .. tostring(k) .. ": " .. tostring(v))
						end
					else
						print("Arg " .. i .. ": " .. tostring(arg))
					end
				end
			end

			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not isSuperTracking then return end

			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.EncounterEnd then
				DEFAULT_CHAT_FRAME:AddMessage("ENCOUNTER_END event triggered: EncounterID: " .. tostring(encounterID) .. ", Encounter Name: " .. tostring(encounterName) .. ", DifficultyID: " .. difficultyID .. ", Group Size: " .. tostring(groupSize) .. ", Success Check: " .. tostring(success), 0, 1, 0)  -- Bright Green
			end
		end
	end


	-- Function to handle LFG_LIST_ACTIVE_ENTRY_UPDATE event
	function RQE.handleLFGActive(...)
		local event = select(2, ...)
		local created = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if created == true then
			RQE.LFGActive = true
		else
			RQE.LFGActive = false
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.LFGActiveEntryUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("LFG-A Debug: " .. tostring(event) .. ". Created: " .. tostring(created), 0.9, 0.7, 0.9)	-- French Lilac
		end
	end


	-- Function to handle SCENARIO_COMPLETED event
	function RQE.handleScenarioComplete(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local xp = select(4, ...)
		local money = select(5, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" then
			DEFAULT_CHAT_FRAME:AddMessage("SC Debug: " .. tostring(event) .. " completed. Quest ID: " .. tostring(questID) .. ", XP: " .. tostring(xp) .. ", Money: " .. tostring(money), 0.9, 0.7, 0.9)	-- French Lilac
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.6, function()
		-- Updates the RQE quest frame.
		RQE.API.Client.C_Timer.After(1.6, function()
			-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
			if not RQE.API.Client.C_Scenario.IsInScenario() then
				UpdateRQEQuestFrame()
			end
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Updates the tracker visibility.
		RQE.API.Client.C_Timer.After(0.5, function()
			RQE:UpdateTrackerVisibility()
			-- RQE.updateScenarioUI()
		end)
	end

	-- Function to handle SCENARIO_UPDATE event
	function RQE.handleScenarioUpdate(...)
		local event = select(2, ...)
		local newStep = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.2, function()
		-- Updates the RQE quest frame.
		RQE.API.Client.C_Timer.After(1.2, function()
			if RQE.ScenarioChildFrame:IsVisible() then
				UpdateRQEQuestFrame()
			end
		end)

		-- if not C_Scenario.IsInScenario() then
			-- if not RQE.ScenarioChildFrame:IsVisible() then
				-- -- print("Not in scenario... Ending")
				-- return
			-- -- else
				-- -- print("In scenario... Continuing")
			-- end
		-- -- else
			-- -- print("In scenario... Continuing")
		-- end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
		-- Updates the tracker visibility.
		RQE.API.Client.C_Timer.After(0.1, function()
			RQE:UpdateTrackerVisibility()
		end)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("SU Debug: " .. tostring(event) .. " triggered. New Step: " .. tostring(newStep), 0.9, 0.7, 0.9)	-- French Lilac
		end

		if RQE.db.profile.autoClickWaypointButton then
			RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after SCENARIO_UPDATE fires
		end

		RQE.updateScenarioUI()
		RQE.UpdateCampaignFrameAnchor()

		RQE.SetScenarioChildFrameHeight()	-- Updates the height of the scenario child frame based on the number of criteria called
	end


	-- Function to handle SCENARIO_CRITERIA_UPDATE event
	function RQE.handleScenarioCriteriaUpdate(...)
		local event = select(2, ...)
		local criteriaID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioCriteriaUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("SCU Debug: " .. tostring(event) .. " triggered. Criteria ID: " .. tostring(criteriaID), 0.9, 0.7, 0.9)	-- French Lilac
		end

		RQE.scenarioCriteriaUpdate = true
		RQE.UpdateScenarioFrame()
		RQE.updateScenarioCriteriaUI()

		RQE.SetScenarioChildFrameHeight()	-- Updates the height of the scenario child frame based on the number of criteria called
	end


	-- Function to save different types of scenario data
	function RQE.saveScenarioData(self, event, ...)
		local args = {...}

		-- Initialize the storage table if it doesn't already exist
		RQE.ScenarioData = RQE.ScenarioData or {}

		-- Handle data based on event type
		if event == "SCENARIO_COMPLETED" then
			local questID, xp, money = unpack(args)
			if questID and xp and money then  -- Make sure all data is present
				table.insert(RQE.ScenarioData, {type = event, questID = questID, xp = xp, money = money})
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioCompleted then
					DEFAULT_CHAT_FRAME:AddMessage("SC Debug: " .. tostring(event) .. " completed. Quest ID: " .. tostring(questID) .. ", XP: " .. tostring(xp) .. ", Money: " .. tostring(money), 0.9, 0.7, 0.9)	-- French Lilac
				end
			end

		elseif event == "SCENARIO_UPDATE" then
			local newStep = unpack(args)
			if newStep then  -- Check if the step information is present
				table.insert(RQE.ScenarioData, {type = event, newStep = newStep})
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioUpdate then
					DEFAULT_CHAT_FRAME:AddMessage("SU 01 Debug: " .. tostring(event) .. " triggered. New Step: " .. tostring(newStep), 0.9, 0.7, 0.9)	-- French Lilac
				end
			end

		elseif event == "SCENARIO_CRITERIA_UPDATE" then
			local criteriaID = unpack(args)
			if criteriaID then
				table.insert(RQE.ScenarioData, {type = event, criteriaID = criteriaID})
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioCriteriaUpdate then
					DEFAULT_CHAT_FRAME:AddMessage("Saved Criteria Update Data: Criteria ID=" .. tostring(criteriaID), 0.9, 0.7, 0.9)	-- French Lilac
				end
			end
		end
	end


	-- Function to handle SPELLS_CHANGED event
	-- Fires when spells in the spellbook change in any way. Can be trivial (e.g.: icon changes only), or substantial (e.g.: learning or unlearning spells/skills). 
	function RQE.handleSpellsChanged()
		RQE:StartPeriodicChecks()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
		-- Checks the current macro contents.
		RQE.API.Client.C_Timer.After(0.1, function()
			RQE.isCheckingMacroContents = true
			local isMacroCorrect = RQE.CheckCurrentMacroContents()

			if isMacroCorrect then
				return
			end

			RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if SPELLS_CHANGED event fires
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Releases the macro-content inspection guard.
			RQE.API.Client.C_Timer.After(0.2, function()
				RQE.isCheckingMacroContents = false
			end)
		end)
	end


	-- Function to handle START_TIMER event, logging the timer details:
	function RQE.handleStartTimer(...)
		local event = select(2, ...)
		local timerType = select(3, ...)
		local timeRemaining = select(4, ...)
		local totalTime = select(5, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.StartTimer then
			DEFAULT_CHAT_FRAME:AddMessage("ST 01 Debug: START_TIMER event triggered. Timer Type: " .. tostring(timerType) .. ", Time Remaining: " .. tostring(timeRemaining) .. "s, Total Time: " .. tostring(totalTime) .. "s", 0.85, 0.33, 0.83)  -- Fuchsia Color
		end
		RQE:SaveWorldQuestWatches()
	end


	-- Handles the WAYPOINT_UPDATE event Function
	function RQE.handleWaypointUpdate()
	end


	-- Function to handle WORLD_STATE_TIMER_START:
	function RQE.handleWorldStateTimerStart(...)
		local event = select(2, ...)
		local timerID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.WorldStateTimerStart then
			DEFAULT_CHAT_FRAME:AddMessage("WSTS 01 Debug: " .. tostring(event) .. " triggered. Timer ID: " .. tostring(timerID), 0.9, 0.7, 0.9)	-- French Lilac
		end

		RQE.StopScenarioTimer()
		RQE.StartScenarioTimer()
		RQE.CheckScenarioStartTime()

		RQE.updateScenarioUI()
		UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when Scenario Frame update fires (possible duplicate)
	end


	-- Function to handle WORLD_STATE_TIMER_STOP:
	function RQE.handleWorldStateTimerStop(...)
		local event = select(2, ...)
		local timerID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.WorldStateTimerStop then
			DEFAULT_CHAT_FRAME:AddMessage("WSTST 01 Debug: " .. tostring(event) .. " triggered. Timer ID: " .. tostring(timerID), 0.9, 0.7, 0.9)	-- French Lilac
		end

		-- A world timer has stopped; you might want to stop your timer as well
		-- RQE.StopTimer()
	end


	-- Handles JAILERS_TOWER_LEVEL_UPDATE event
	function RQE.handleJailersUpdate(...)
		local event = select(2, ...)
		local level = select(3, ...)
		local type = select(4, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.JailorsTowerLevelUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Entering handleJailersUpdate function. Level: " .. tostring(level) .. ", Type: " .. tostring(type), 0.0, 1.0, 1.0)	-- Aqua
		end

		RQE.UpdateTorghastDetails(level, type)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.JailorsTowerLevelUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Scheduled InitializeScenarioFrame after 4 seconds.", 0.0, 1.0, 1.0)	-- Aqua
		end
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(4, function()
		-- Updates the scenario UI.
		RQE.API.Client.C_Timer.After(4, function()
			RQE.updateScenarioUI()
			UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when Scenario Frame update fires (possible duplicate)
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.JailorsTowerLevelUpdate then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Initialized Scenario Frame.", 0.0, 1.0, 1.0)	-- Aqua
			end
		end)
	end


	-------------------------------------------------------
	-- #5i. Navigation, World Geometry & Movement Events
	-------------------------------------------------------

	-- Handles the MINIMAP_UPDATE_ZOOM event
	-- Fired when the minimap scaling factor is changed. This happens, generally, whenever the player moves indoors from outside, or vice versa. To test the player's location, compare the minimapZoom and minimapInsideZoom CVars with the current minimap zoom level (see Minimap:GetZoom). 
	function RQE.handleMiniMapZoom()
		-- Persistent state to avoid redundant checks
		local lastCheckedZone = ""
		local lastCheckedStepIndex = nil

		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("[RQE] No supertracked questID found.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("[RQE] No quest data available for questID:", questID)
			end
			return
		end

		-- Normalize current minimap zone text
		-- Previous Blizzard call changed 2026.09.25: local currentMinimapZone = GetMinimapZoneText() or ""
		local currentMinimapZone = RQE.API.Client.GetMinimapZoneText() or ""
		-- Previous Blizzard call changed 2026.09.25: local currentRealZone = GetRealZoneText() or ""
		local currentRealZone = RQE.API.Client.GetRealZoneText() or ""
		currentMinimapZone = currentMinimapZone:lower()
		currentRealZone = currentRealZone:lower()
		if RQE.db.profile.debugLevel == "INFO+" then
			print("[RQE] Current Minimap Zone:", currentMinimapZone)
		end

		-- Track if any step has a CheckDBZoneChange
		local isZoneChangeCheck = false
		local isFailedZoneCheck = false
		local matchedStepIndex = nil

		-- Helper: Loop through steps
		for stepIndex, step in ipairs(questData) do
			if step.funct == "CheckDBZoneChange" then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("[RQE] Found top-level CheckDBZoneChange in step", stepIndex)
				end
				isZoneChangeCheck = true
				matchedStepIndex = stepIndex
			end

			local checks = step.checks or (step.funct == "CheckDBZoneChange" and { step }) or {}
			for _, checkData in ipairs(checks) do
				if checkData.funct == "CheckDBZoneChange" then
					isZoneChangeCheck = true
					matchedStepIndex = stepIndex

					local requiredZones = type(checkData.check) == "table" and checkData.check or { checkData.check }
					for _, zone in ipairs(requiredZones) do
						local requiredZone = tostring(zone):lower()
						if checkData.logic == "NOT" then
							if currentMinimapZone == requiredZone or currentRealZone == requiredZone then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("[RQE] Failed NOT zone check: current minimap zone matches forbidden zone:", requiredZone)
								end
								isFailedZoneCheck = true
								break
							end
						else
							if currentMinimapZone == requiredZone or currentRealZone == requiredZone then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("[RQE] Passed zone check: current minimap zone matches required zone:", requiredZone)
								end
								isFailedZoneCheck = false
								break
							end
						end
					end

					if isFailedZoneCheck then
						if RQE.db.profile.debugLevel == "INFO+" then
							print("[RQE] Breaking early due to failed zone match.")
						end
						break
					end
				end
			end

			if isZoneChangeCheck then
				break -- We only need to find one relevant match
			end
		end

		-- Handle firing logic
		if isZoneChangeCheck then
			if questID then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("[RQE] Detected CheckDBZoneChange logic. Scheduling RQE:StartPeriodicChecks()...")
					print("[RQE] RQE:StartPeriodicChecks() running from MINIMAP_UPDATE_ZOOM")
				end
				RQE:QueuePeriodicChecks("MINIMAP_UPDATE_ZOOM", 1.3, questID)
			else
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(1.3, function()
					if RQE.db.profile.debugLevel == "INFO+" then
						print("[RQE] Detected CheckDBZoneChange logic. Scheduling RQE:StartPeriodicChecks()...")
						print("[RQE] RQE:StartPeriodicChecks() running from MINIMAP_UPDATE_ZOOM")
					end

					RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after MINIMAP_UPDATE_ZOOM fires
				end)
			end

			-- Optional: Trigger quest button click on zone mismatch
			if isFailedZoneCheck and matchedStepIndex == RQE.AddonSetStepIndex then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("[RQE] Failed zone check matches AddonSetStepIndex. Triggering button click.")
				end
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Selects the matching quest-log row in the RQE helper.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE.ClickQuestLogIndexButton(questID)
				end)
			end
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("[RQE] No CheckDBZoneChange logic found for any step in questID:", questID)
			end
		end
	end


	-- Handles the NAVIGATION_DESTINATION_REACHED event function
	function RQE.handleNavDestinationReached(...)
		local event = select(2, ...)
		local isWaypoint = select(3, ...)

		-- Print Event-specific Args
		if RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		RQE.NavigationDestinationReached = true
	end


	-- Handles the NEW_WMO_CHUNK event function
	function RQE.handleNewWMOChunk()
		-- Previous Blizzard call changed 2026.09.25: if IsFlying("player") then return end
		if RQE.API.Client.IsFlying("player") then return end
		-- Previous Blizzard call changed 2026.09.25: if IsMounted() then return end
		if RQE.API.Client.IsMounted() then return end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.4, function()
		-- Updates the frame.
		RQE.API.Client.C_Timer.After(1.4, function()
			if RQE.NavigationDestinationReached then
				UpdateFrame()
				RQE.CheckAndClickSeparateWaypointButtonButton()
				RQE.NavigationDestinationReached = false
			end
		end)
	end


	-- Function that handles OBJECT_ENTERED_AOI and OBJECT_LEFT_AOI
	function RQE.handleObjectEnteredLeft(...)
		local event = select(2, ...)
		local guid = select(3, ...)

		-- Print Event-specific Args
		if RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end
	end


	-- A saved TomTom flight-master pin outlives RQE's in-memory ownership on reload.
	-- Wait until TomTom has initialized, and never let deferred login cleanup remove
	-- a flight master explicitly selected in this session.
	function RQE:ReconcileFlightMasterWaypointAfterLogin()
		if not self.PendingFlightMasterLoginCleanup then return end
		if self.API.Client.UnitOnTaxi("player") then
			self.TaxiFlightInProgress = true
			return
		end
		if self.ManualFlightMasterWaypointMapID or self.ManualFlightMasterWaypointUID then
			self.PendingFlightMasterLoginCleanup = nil
			return
		end
		if not (TomTom and TomTom.RemoveWaypoint and type(TomTom.waypoints) == "table") then return end
		self:ReleaseManualFlightMasterWaypoint()
		self.PendingFlightMasterLoginCleanup = nil
	end


	-- Handles PLAYER_CONTROL_GAINED event
	-- Fires after the PLAYER_CONTROL_LOST event, when control has been restored to the player (typically after landing from a taxi)
	function RQE.handlePlayerControlGained()
		-- Landing after a taxi ride ends the nearest-flight-master waypoint. Only the
		-- flight master waypoint is removed; quest waypoints tagged "RQE" stay.
		if RQE.TaxiFlightInProgress and not RQE.API.Client.UnitOnTaxi("player") then
			RQE.TaxiFlightInProgress = false
			if RQE.ReleaseManualFlightMasterWaypoint then
				RQE:ReleaseManualFlightMasterWaypoint()
			end
			RQE:ReconcileFlightMasterWaypointAfterLogin()
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.5, function()
		-- Updates the map ID display.
		RQE.API.Client.C_Timer.After(1.5, function()
			RQE:UpdateMapIDDisplay()
			RQE:UpdateCoordinates()
			RQE.StepDistanceOverride = true
			RQE:UpdateStepDistance()
			RQE.StepDistanceOverride = false
		end)

		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")

		if not OnTaxi then
			if not RQE.hoveringOnFrame then
				RQE.SortOnly = true
				UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when PLAYER_MOUNT_DISPLAY_CHANGED event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
				-- Clears the temporary sort-only refresh mode.
				RQE.API.Client.C_Timer.After(0.5, function()
					RQE.SortOnly = false
				end)
			end
		end

		RQE.canSortQuests = true
		SortQuestsByProximity()
		RQE:AutoClickQuestLogIndexWaypointButton()

		-- Only run periodic checks if objectives actually changed
		if RQE.db.profile.autoClickWaypointButton then
			local questID = RQE.API.GetSuperTrackedQuestID()

			if questID then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
				-- Queues the periodic checks.
				RQE.API.Client.C_Timer.After(0.25, function()

					RQE:QueuePeriodicChecks("PLAYER_CONTROL_GAINED", 0.1, questID)
				end)
			end
		end

		-- Validation check
		if not RQE.QuestIDText or not RQE.QuestIDText:GetText() then
			return
		end

		local extractedQuestID = RQE.DisplayedQuestID
		local currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
		local questID = RQE.searchedQuestID or extractedQuestID or currentSuperTrackedQuestID
		RQE:FindQuestZoneTransition(questID)
	end


	-- Handling PLAYER_CONTROL_LOST event
	-- Fires whenever the player is unable to control the character. Examples are when afflicted by fear, mind controlled, or when using a taxi. 
	function RQE.handlePlayerControlLost()
		-- Release only the nearest-flight-master destination as soon as control is lost.
		-- The helper uses its hidden RQE_FlightMaster tag, preserving RQE and /way pins.
		RQE:ReleaseManualFlightMasterWaypoint()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
		-- Records a confirmed taxi flight after the control-loss event settles.
		RQE.API.Client.C_Timer.After(2.5, function()
			-- Previous Blizzard call changed 2026.09.25: if UnitOnTaxi("player") then
			if RQE.API.Client.UnitOnTaxi("player") then
				RQE.NearestFlightMasterSet = false
				-- Remember the taxi ride so PLAYER_CONTROL_GAINED can recognize the landing
				RQE.TaxiFlightInProgress = true
			end
		end)
	end


	-- Handling PLAYER_STARTED_MOVING Event
	function RQE.handlePlayerStartedMoving()
		if RQE.IsRetail then RQE:RefreshMovementQuestTracking() end
		if RQE.db.profile.debugLevel == "INFO+" then
			RQE:EstimatePlayerSpeed(5)
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerStartedMoving then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Player started moving.", 0.56, 0.93, 0.56)	-- Light Green
		end

		-- Enable coordinate-distance monitoring
		RQE.isMonitoringCoordinateDistance = true
		RQE.lastWholeX, RQE.lastWholeY = nil, nil

		-- Checks to see if showCoordinates is selected as true for an option before calling the applicable function
		if RQE.db.profile.showCoordinates then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.3, function()
			-- Starts the updating coordinates.
			RQE.API.Client.C_Timer.After(0.3, function()
				RQE:StartUpdatingCoordinates()
			end)
		end

		-- When player starts moving if not super tracking it will clear the RQEFrame of bad/outdated display info as long as player not in a scenario
		-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then return end
		if RQE.API.Client.C_Scenario.IsInScenario() then return end
		if not RQE.db.profile.autoClickWaypointButton then return end

	 	-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
	 	if RQE.API.Client.InCombatLockdown() then
			return
		end

		-- Previous Blizzard call changed 2026.09.25: local isFlying = IsFlying("player")
		local isFlying = RQE.API.Client.IsFlying("player")
		-- Previous Blizzard call changed 2026.09.25: local isMounted = IsMounted()
		local isMounted = RQE.API.Client.IsMounted()
		-- Previous Blizzard call changed 2026.09.25: local onTaxi = UnitOnTaxi("player")
		local onTaxi = RQE.API.Client.UnitOnTaxi("player")
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()

		if not isFlying and not isMounted and not onTaxi then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.3, function()
			-- Checks the current macro contents.
			RQE.API.Client.C_Timer.After(0.3, function()
				-- Get the macro index for 'RQE Macro'
				-- Previous Blizzard call changed 2026.09.25: local macroIndex = GetMacroIndexByName("RQE Macro")
				local macroIndex = RQE.API.Client.GetMacroIndexByName("RQE Macro")

				-- If the macro exists, retrieve its content
				if macroIndex > 0 then
					-- Previous Blizzard call changed 2026.09.25: local _, _, macroBody = GetMacroInfo(macroIndex)
					local _, _, macroBody = RQE.API.Client.GetMacroInfo(macroIndex)

					-- Check if the macro body has content
					if macroBody and macroBody == "" then
						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
						-- Checks the current macro contents.
						RQE.API.Client.C_Timer.After(0.25, function()
							RQE.isCheckingMacroContents = true
							local isMacroCorrect = RQE.CheckCurrentMacroContents()

							if isMacroCorrect then
								return
							end

							RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if PLAYER_STARTED_MOVING event fires
							-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
							-- Releases the macro-content inspection guard.
							RQE.API.Client.C_Timer.After(0.1, function()
								RQE.isCheckingMacroContents = false
							end)
						end)
					end
				end
			end)
		end

		-- Previous Blizzard call changed 2026.09.25: if IsMounted() then
		if RQE.API.Client.IsMounted() then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.1, function()
			-- Updates the RQE quest frame.
			RQE.API.Client.C_Timer.After(1.1, function()
				-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
				if not RQE.API.Client.C_Scenario.IsInScenario() then
					UpdateRQEQuestFrame()
				end
			end)
		end
	end


	-- Handling PLAYER_STOPPED_MOVING Event
	function RQE.handlePlayerStoppedMoving()
		if RQE.IsRetail then RQE.MovementQuestTrackingToken = (RQE.MovementQuestTrackingToken or 0) + 1 end
		-- Previous Blizzard call changed 2026.09.25: local isInRaid = IsInRaid()
		local isInRaid = RQE.API.Client.IsInRaid()
		-- Previous Blizzard call changed 2026.09.25: local groupSize = GetNumGroupMembers()
		local groupSize = RQE.API.Client.GetNumGroupMembers()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerStoppedMoving then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Player stopped moving.", 0.93, 0.82, 0.25)	-- Festival
		end
	 
		RQE:StopUpdatingCoordinates()

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths()

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			-- Previous Blizzard call changed 2026.09.25: if not InCombatLockdown() then
			if not RQE.API.Client.InCombatLockdown() then
				RQE:CheckMemoryUsage()
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerStoppedMoving then
					DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 0.93, 0.82, 0.25)	-- Festival
				end
			end
		end
	end


	-- Function handling the UPDATE_OVERRIDE_ACTIONBAR event function
	function RQE.handleOverrideActionBar()
		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super tracked quest ID found, skipping aura checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Determine the current stepIndex
		local stepIndex = RQE.AddonSetStepIndex or 1
		local stepData = questData[stepIndex]
		if not stepData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No step data available for quest ID:", questID, "stepIndex:", stepIndex)
			end
			return
		end

		-- Check if CheckDBBuff or CheckDBDebuff exists anywhere in the supertracked quest's data
		local function hasCheckDBBuffDebuff(data)
			for _, step in ipairs(data) do
				-- Check `check` field
				if stepData.funct and (stepData.funct == "CheckDBBuff" or stepData.funct == "CheckDBDebuff") then
					return true
				end

				-- Check `checks` field
				if step.checks then
					for _, checkData in ipairs(step.checks) do
						if checkData.funct and (checkData.funct == "CheckDBBuff" or checkData.funct == "CheckDBDebuff") then
							return true
						end
					end
				end
			end
			return false
		end

		local isBuffOrDebuffCheck = hasCheckDBBuffDebuff(questData)

		-- If the current step is tied to buff or debuff checks, re-run periodic checks
		if isBuffOrDebuffCheck then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("UPDATE_OVERRIDE_ACTIONBAR related to current stepIndex:", stepIndex, "for questID:", questID)
			end
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Selects the matching quest-log row in the RQE helper.
			RQE.API.Client.C_Timer.After(0.2, function()
				if RQE.db.profile.debugLevel == "INFO+" then
					print("~~ Running RQE:StartPeriodicChecks() from UPDATE_OVERRIDE_ACTIONBAR ~~")
				end
				RQE.ClickQuestLogIndexButton(RQE.API.GetSuperTrackedQuestID())
				if questID then
					RQE:QueuePeriodicChecks("UPDATE_OVERRIDE_ACTIONBAR", 0.5, questID)
				else
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
					-- Starts the periodic checks.
					RQE.API.Client.C_Timer.After(0.5, function()
						RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after UNIT_MODEL_CHANGED fires
					end)
				end
			end)
		end
	end


	-- Recheck the active vehicle-related quest steps when the vehicle action bar changes.
	function RQE.handleVehicleActionBar()
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then return end
		if RQE.CanRunHybridNavigation and RQE:CanRunHybridNavigation() then
			RQE:QueueHybridPeriodicChecks("UPDATE_VEHICLE_ACTIONBAR", 0.4, questID)
			return
		end

		-- Vehicle and override bar updates can arrive together. Keep only the latest
		-- vehicle callback and let the player's aura state settle before inspecting it.
		if RQE._vehicleActionBarTimer then
			RQE._vehicleActionBarTimer:Cancel()
		end
		-- Previous Blizzard call changed 2026.09.25: RQE._vehicleActionBarTimer = C_Timer.NewTimer(0.4, function()
		-- Activates the waypoint button for index.
		RQE._vehicleActionBarTimer = RQE.API.Client.C_Timer.NewTimer(0.4, function()
			RQE._vehicleActionBarTimer = nil

			-- A different quest may have become supertracked during the delay.
			if RQE.API.GetSuperTrackedQuestID() ~= questID then return end

			local questData = RQE.getQuestData(questID)
			local stepIndex = tonumber(RQE.AddonSetStepIndex)
				or (RQE.LastClickedButtonRef and tonumber(RQE.LastClickedButtonRef.stepIndex))
				or 1
			local currentStep = questData and questData[stepIndex]
			local previousStep = questData and questData[stepIndex - 1]
			if not currentStep then return end

			-- Return whether a condition checks for either a player buff or debuff.
			local function IsAuraCheck(checkData)
				return checkData and (checkData.funct == "CheckDBBuff" or checkData.funct == "CheckDBDebuff")
			end

			-- Both the single `check` form and each entry in `checks` can test an aura.
			local function StepHasAuraCheck(stepData)
				if not stepData then return false end
				if IsAuraCheck(stepData) then return true end
				if type(stepData.checks) == "table" then
					for _, checkData in ipairs(stepData.checks) do
						if IsAuraCheck(checkData) then return true end
					end
				end
				return false
			end

			local currentHasAuraCheck = StepHasAuraCheck(currentStep)
			local previousHasAuraCheck = StepHasAuraCheck(previousStep)
			if not currentHasAuraCheck and not previousHasAuraCheck then return end

			-- When the selected action step follows an aura gate, losing that aura
			-- requires selecting the gate again. Periodic checks alone retain the
			-- current step when an earlier check fails.
			local function PositiveAuraCheckFailed(checkData, checkStepIndex)
				if not IsAuraCheck(checkData) or checkData.mod == "NOT" or checkData.logic == "NOT" then
					return false
				end
				if type(checkData.check) ~= "table" or #checkData.check == 0
					or type(checkData.neededAmt) ~= "table" or #checkData.neededAmt == 0 then
					return false
				end
				return not RQE[checkData.funct](RQE, questID, checkStepIndex, checkData.check, checkData.neededAmt)
			end

			local previousGateFailed = false
			if not currentHasAuraCheck and previousHasAuraCheck then
				previousGateFailed = PositiveAuraCheckFailed(previousStep, stepIndex - 1)
				if type(previousStep.checks) == "table" then
					for _, checkData in ipairs(previousStep.checks) do
						if PositiveAuraCheckFailed(checkData, stepIndex - 1) then
							previousGateFailed = true
							break
						end
					end
				end
			end

			if previousGateFailed then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("UPDATE_VEHICLE_ACTIONBAR: Aura gate failed; returning quest", questID,
						"from step", stepIndex, "to step", stepIndex - 1)
				end
				RQE:ClickWaypointButtonForIndex(stepIndex - 1)
			elseif RQE.db.profile.debugLevel == "INFO+" then
				print("UPDATE_VEHICLE_ACTIONBAR: Rechecking quest", questID, "at step", stepIndex)
			end

			-- Queue after any rewind so the checker starts from the selected step.
			RQE:QueuePeriodicChecks("UPDATE_VEHICLE_ACTIONBAR", 0.2, questID)
		end)
	end


	-------------------------------------------------------
	-- #5j. Mouseover, Shapeshift, Widget & World Entry Events
	-------------------------------------------------------

	-- Function handling the UPDATE_MOUSEOVER_UNIT and PLAYER_TARGET_CHANGED event
	-- Fired when the mouseover object needs to be updated. 
	-- This event is fired whenever the player's target is changed, including when the target is lost. 
	function RQE.handleUpdateMouseoverUnit()
		RQE:MarkQuestMobOnMouseover()
	end


	-- Handling UPDATE_SHAPESHIFT_COOLDOWN event
	function RQE.handleUpdateShapeShiftCD()
		-- local isBearFormSpellKnown = IsPlayerSpell(5487)
		-- if not isBearFormSpellKnown then
			-- if RQE.db.profile.debugLevel == "INFO+" then
				-- print("SpellID 5487 is not known by player")
			-- end
			-- return
		-- end

	 	-- if InCombatLockdown() then
			-- return
		-- end

		-- if not RQE.ShapeshiftUpdated then return end
		-- local isInInstance, instanceType = IsInInstance()

		-- -- Adds a check if player is in party or raid instance, if so, will not allow macro check to run further
		-- if isInInstance and (instanceType == "party" or instanceType == "raid") then
			-- return
		-- end

		-- local isSuperTracking = C_SuperTrack.IsSuperTrackingQuest()
		-- if not RQE.isSuperTracking or not isSuperTracking then return end

		-- RQE.isCheckingMacroContents = true
		-- RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if UPDATE_SHAPESHIFT_COOLDOWN event fires
		-- RQE.isCheckingMacroContents = false
	end


	-- Handling UPDATE_SHAPESHIFT_FORM event
	-- Fired when the current form changes
	function RQE.handleUpdateShapeShiftForm()
		-- Previous Blizzard call changed 2026.09.25: local isBearFormSpellKnown = IsPlayerSpell(5487)
		local isBearFormSpellKnown = RQE.API.Client.IsPlayerSpell(5487)
		if not isBearFormSpellKnown then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("SpellID 5487 is not known by player")
			end
			return
		end

	 	-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
	 	if RQE.API.Client.InCombatLockdown() then
			return
		end

		-- Get the macro index for 'RQE Macro'
		-- Previous Blizzard call changed 2026.09.25: local macroIndex = GetMacroIndexByName("RQE Macro")
		local macroIndex = RQE.API.Client.GetMacroIndexByName("RQE Macro")

		-- If the macro exists, retrieve its content
		if macroIndex > 0 then
			-- Previous Blizzard call changed 2026.09.25: local _, _, macroBody = GetMacroInfo(macroIndex)
			local _, _, macroBody = RQE.API.Client.GetMacroInfo(macroIndex)

			-- Check if the macro body has content
			if macroBody and macroBody ~= "" then
				RQE.ShapeshiftUpdated = false  -- Macro has content, so set flag to true
			else
				RQE.ShapeshiftUpdated = true -- Macro is empty, so set flag to false
			end
		else
			-- If macro doesn't exist, consider it empty
			RQE.ShapeshiftUpdated = true
		end

		-- Optional: Debugging messages to see the status
		if RQE.db.profile.debugLevel == "INFO+" then
			if RQE.ShapeshiftUpdated then
				print("RQE Macro has content. ShapeshiftUpdated is set to true.")
			else
				print("RQE Macro is empty or doesn't exist. ShapeshiftUpdated is set to false.")
			end
		end
	end


	-- Function to handle the UPDATE_UI_WIDGET event
	function RQE.handleUpdateWidgetID(...)
		if RQE.db.profile.debugLevel ~= "INFO+" then return end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end
	end


	-- Handles the USER_WAYPOINT_UPDATED event function
	function RQE.handleUserWaypointUpdated()
	end


	-- Handling VARIABLES_LOADED Event
	-- Fired in response to the CVars, Keybindings and other associated "Blizzard" variables being loaded
	function RQE.handleVariablesLoaded()
		RQE:InitializeFrame()
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Hides the objective tracker.
		RQE.API.Client.C_Timer.After(0.5, function()
			HideObjectiveTracker()
		end)

		-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then
		if RQE.API.Client.C_Scenario.IsInScenario() then
			RQE.ScenarioChildFrame:Show()
		else
			RQE.ScenarioChildFrame:Hide()
		end

		RQE:QuestType() -- Runs UpdateRQEQuestFrame and UpdateRQEWorldQuestFrame as quest list is generated
		SortQuestsByProximity()

		-- Initialize StepsText (or other fields that need early initialization)
		if not RQE.StepsText then
			RQE.StepsText = {}  -- Code to initialize StepsText
		end

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Load time End timer
		-- Previous Blizzard call changed 2026.09.25: RQE.endTime = debugprofilestop()
		RQE.endTime = RQE.API.Client.debugprofilestop()
		RQE.loadTime = RQE.endTime - RQE.startTime
		local loadTimeSeconds = RQE.loadTime / 1000
		RQE.infoLog("Rhodan's Quest Explorer (RQE) loaded in " .. RQE.loadTime .. " ms. (" .. loadTimeSeconds .. " seconds)")

		-- Restore both frames together once the world is ready and combat permits.
		RQE:RequestProfileApply()

		-- Initialize QuestNameText (or other fields that need early initialization)
		if not RQE.QuestNameText then
			-- Create/Initialize QuestNameText on PLAYER_LOGIN
			RQE.QuestNameText = RQEFrame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			RQE.QuestNameText:SetPoint("TOPLEFT", RQEFrame, "TOPLEFT", 10, -10)
		end

		-- Initialize the minimap icon based on saved settings
		if RQE.db.profile.showMinimapIcon then
			RQE.MinimapButton:Show()
		else
			RQE.MinimapButton:Hide()
		end

		-- Geometry is owned by ProfileManager; no independent startup resize/anchor.

		-- Clear frame data and waypoints
		-- Previous Blizzard call changed 2026.09.25: C_Map.ClearUserWaypoint()
		RQE.API.Client.C_Map.ClearUserWaypoint()

		-- Check if TomTom is loaded and compatibility is enabled
		-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
		local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
		if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility then
			RQE:ClearRQETomTomWaypoints()
			-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
			-- TomTom.waydb:ResetProfile()
			RQE._currentTomTomUID = nil
		end

		-- Pending restoration retries after combat using the currently active profile.
		RQE:RequestProfileApply()
	end


	-- Handling PLAYER_ENTERING_WORLD Event
	-- Fires when the player logs in, /reloads the UI or zones between map instances. Basically whenever the loading screen appears
	function RQE.handlePlayerEnterWorld(...)
		local event = select(2, ...)
		local isLogin = select(3, ...)
		local isReload = select(4, ...)
		if isLogin or isReload then
			-- PLAYER_CONTROL_LOST has already happened when reloading during a flight.
			RQE.TaxiFlightInProgress = RQE.API.Client.UnitOnTaxi("player") and true or false
			RQE.PendingFlightMasterLoginCleanup = true
			-- Reconciles saved flight-master waypoint ownership after login.
			RQE.API.Client.C_Timer.After(0, function() RQE:ReconcileFlightMasterWaypointAfterLogin() end)
		end
		-- Updates the recipe tracking frame.
		RQE.API.Client.C_Timer.After(0.2, function() RQE:UpdateRecipeTrackingFrame() end)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Checks if player logged in, but also accounts for zone transitions via portals or hearthstone
		if isLogin then
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
				DEFAULT_CHAT_FRAME:AddMessage("PEW 03 Debug: Loaded the UI from Login.", 0.93, 0.51, 0.93)	-- Violet
			end

			if RQE.AddonLoadedonPlayerEnteringWorldFirstTime then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("RQE.AddonLoadedonPlayerEnteringWorldFirstTime is true from ADDON_LOADED")
				end
				RQE.HasPortaledOrHearthed = false
				RQE.HasLoggedIn = true
				RQE.HasReloaded = false
				RQE.AddonLoadedonPlayerEnteringWorldFirstTime = false
				RQE.QuestLogIndexButtonPressed = true
				RQE.OkaytoUpdateCreateSteps = true
			else
				RQE.HasPortaledOrHearthed = true
				RQE.HasLoggedIn = false
				RQE.HasReloaded = false
			end

			RQE.RequestAndCacheQuestLines()
			RQE:ClickSuperTrackedQuestButton()
		elseif isReload then
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
				DEFAULT_CHAT_FRAME:AddMessage("PEW 04 Debug: Loaded the UI after Reload.", 0.93, 0.51, 0.93)	-- Violet
			end

			RQE.QuestLogIndexButtonPressed = true
			RQE.OkaytoUpdateCreateSteps = true
			RQE.HasPortaledOrHearthed = false
			RQE.HasLoggedIn = false
			RQE.HasReloaded = true

			RQE.RequestAndCacheQuestLines()
			RQE:ClickSuperTrackedQuestButton()
		else
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
				DEFAULT_CHAT_FRAME:AddMessage("PEW 05 Debug: Zoned between map instances.", 0.93, 0.51, 0.93)	-- Violet
			end

			RQE.HasPortaledOrHearthed = true
			RQE.HasLoggedIn = false
			RQE.HasReloaded = false
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3.3, function()
		-- Checks the frame visibility.
		RQE.API.Client.C_Timer.After(3.3, function()
			RQE:CheckFrameVisibility()
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(10, function()
		-- Clears the button pressed.
		RQE.API.Client.C_Timer.After(10, function()
			if RQE.db.profile.debugLevel == "INFO+" then
				print("RQE.HasLoggedIn is: " .. tostring(RQE.HasLoggedIn) .. " & RQE.HasReloaded is: " .. tostring(RQE.HasReloaded) .. " & RQE.HasPortaledOrHearthed is: " .. tostring(RQE.HasPortaledOrHearthed))
			end

			-- Updates appropriate frames of SeparateFocusFrame, RQEFrame and StepsText if PLAYER_ENTERING_WORLD is fired from isReload or isLogin, but not portal or hearthing
			if RQE.HasLoggedIn or RQE.HasReloaded then
				-- Refreshing the display is not a user-requested tracking reset.
				-- Protect the saved focus/watch state until the paired restore finishes.
				RQE.PendingTrackerStateRestore = true
				RQE.Buttons.ClearButtonPressed()

				-- Code to clear waypoints for refreshing on reload and login
				-- Previous Blizzard call changed 2026.09.25: C_Map.ClearUserWaypoint()
				RQE.API.Client.C_Map.ClearUserWaypoint()
				-- Check if TomTom is loaded and compatibility is enabled
				-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
				local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
				if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility then
					RQE:ClearRQETomTomWaypoints()
					-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
					-- TomTom.waydb:ResetProfile()
					RQE._currentTomTomUID = nil
				end

				RQE.AllFramesShouldUpdate = true

				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.05, function()
				-- Updates the frame.
				RQE.API.Client.C_Timer.After(0.05, function()
					UpdateFrame()
					RQE:UpdateSeparateFocusFrame()
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
					-- Clears the flag requesting a refresh of all frames.
					RQE.API.Client.C_Timer.After(1, function()
						RQE.AllFramesShouldUpdate = false
					end)

					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.05, function()
					-- Restores the tracked quests for character.
					RQE.API.Client.C_Timer.After(0.05, function()
						RQE:RestoreTrackedQuestsForCharacter()
						RQE:RestoreSuperTrackedQuestForCharacter()
					end)
				end)
			end
		end)

		-- Clear hotspot choice so next read re-evaluates on the new map
		if RQE.API.IsSuperTrackingQuest() then
			local qid = RQE.API.GetSuperTrackedQuestID()
			-- Clear just the current step (safe + light)
			local sidx = RQE.AddonSetStepIndex or 1
			if RQE.WPUtil and RQE.WPUtil.ClearHotspotState then
				RQE.WPUtil.ClearHotspotState(qid, sidx, true)
			end
		end

		-- Optional: auto-refresh stash so tooltips/arrow update without /reload
		if RQE and RQE.GetStepCoordinates and RQE.API.IsSuperTrackingQuest() then
			local sidx = RQE.AddonSetStepIndex or 1
			local x, y, mid = RQE:GetStepCoordinates(sidx)
			if x and y and mid then
				RQE.WPxPos, RQE.WPyPos, RQE.WPmapID = x, y, mid
			end
		end

		-- If no quest is currently super-tracked and enableNearestSuperTrack is activated, find and set the closest tracked quest
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
		RQE.API.Client.C_Timer.After(3, function()
			if RQE.API.IsAutomaticQuestSelectionBlocked() then return end
			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not RQE.isSuperTracking or not isSuperTracking then
				if not RQEFrame:IsShown() then return end
				if not isSuperTracking then
					local closestQuestID = RQE:GetClosestTrackedQuest()  -- Get the closest tracked quest
					if closestQuestID then
						RQE:AutoSetSuperTrackedQuestID(closestQuestID, true)
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
							DEFAULT_CHAT_FRAME:AddMessage("PEW 01 Debug: Super-tracked quest set to closest quest ID: " .. tostring(closestQuestID), 1, 0.75, 0.79)		-- Pink
						end
					else
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
							DEFAULT_CHAT_FRAME:AddMessage("PEW 02 Debug: No closest quest found to super-track.", 1, 0.75, 0.79)		-- Pink
						end
					end
					RQE.TrackClosestQuest()
				end

				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
				-- Updates the frame.
				RQE.API.Client.C_Timer.After(1, function()
					UpdateFrame()
				end)

				-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when PLAYER_ENTERING_WORLD event fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
				if RQEFrame and not RQEFrame:IsMouseOver() then
					RQE.ScrollFrameToTop()
				end
				RQE.FocusScrollFrameToTop()
			else
				RQE:UpdateContentSize()
			end
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(5, function()
		-- Creates the unknown quest waypoint with direction text.
		RQE.API.Client.C_Timer.After(5, function()
			local superTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
			-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
			local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
			RQE:CreateUnknownQuestWaypointWithDirectionText(superTrackedQuestID, playerMapID)
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
		-- Refreshes the cached mount, flight, taxi, and dragonriding state.
		RQE.API.Client.C_Timer.After(2, function()
			-- Check for Dragonriding & Capture and print the current states for debugging purposes
			if RQE.CheckForDragonMounts() then
				RQE.isDragonRiding = true
			else
				RQE.isDragonRiding = false
			end

			-- Previous Blizzard call changed 2026.09.25: local isFlying = IsFlying("player")
			local isFlying = RQE.API.Client.IsFlying("player")
			-- Previous Blizzard call changed 2026.09.25: local isMounted = IsMounted()
			local isMounted = RQE.API.Client.IsMounted()
			-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
			local OnTaxi = RQE.API.Client.UnitOnTaxi("player")

			-- Update RQE.PlayerMountStatus based on conditions
			if not RQE.isDragonRiding and isFlying and isMounted then
				RQE.PlayerMountStatus = "Flying"
			elseif RQE.isDragonRiding then
				RQE.PlayerMountStatus = "Dragonriding"
			elseif OnTaxi then
				RQE.PlayerMountStatus = "Taxi"
			elseif isMounted then
				RQE.PlayerMountStatus = "Mounted"
			else
				RQE.PlayerMountStatus = "None"
			end
		end)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 06 Debug: Entering handlePlayerEnterWorld function.", 0.93, 0.51, 0.93)	-- Violet
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()  -- Delay of 1 second
		-- Clears the saved world-quest watch snapshot after the loading delay.
		RQE.API.Client.C_Timer.After(1, function()  -- Delay of 1 second
			wipe(RQE.savedWorldQuestWatches)
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
				DEFAULT_CHAT_FRAME:AddMessage("PEW 07 Debug: Cleared saved World Quest watches.", 0.93, 0.51, 0.93)	-- Violet
			end
		end)

		-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map.GetBestMapForUnit("player")
		local mapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 08 Debug: Current map ID: " .. tostring(mapID), 0.93, 0.51, 0.93)	-- Violet
		end

		-- RQE.Timer_CheckTimers(GetWorldElapsedTimers())	-- Fires needlessly as the data is nil
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 09 Debug: Checked timers.", 0.93, 0.51, 0.93)	-- Violet
		end

		if isReload or isLogin then
			-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then
			if RQE.API.Client.C_Scenario.IsInScenario() then
				RQE.ScenarioChildFrame:Show()
				RQE.SetScenarioChildFrameHeight()	-- Updates the height of the scenario child frame based on the number of criteria called
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
					DEFAULT_CHAT_FRAME:AddMessage("PEW 10 Debug: In a scenario, showing ScenarioChildFrame.", 0.93, 0.51, 0.93)	-- Violet
				end
			else
				if not (RQE.IsScenarioCardTestEnabled and RQE:IsScenarioCardTestEnabled()) then
					RQE.ScenarioChildFrame:Hide()
				end
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
					DEFAULT_CHAT_FRAME:AddMessage("PEW 11 Debug: Not in a scenario, hiding ScenarioChildFrame.", 0.93, 0.51, 0.93)	-- Violet
				end
			end

			local extractedQuestID
			if RQE.QuestIDText and RQE.QuestIDText:GetText() then
				extractedQuestID = RQE.DisplayedQuestID
			end

			-- Determine questID, questInfo, StepsText, CoordsText and MapIDs based on various fallbacks
			local questID = RQE.searchedQuestID or extractedQuestID or RQE.API.GetSuperTrackedQuestID()
			local questInfo = RQE.getQuestData(questID)
			local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)

			if questID then
				-- Only run periodic checks if objectives actually changed
				if RQE.db.profile.autoClickWaypointButton then
					local questID = RQE.API.GetSuperTrackedQuestID()

					if questID then
						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.35, function()
						-- Queues the periodic checks.
						RQE.API.Client.C_Timer.After(0.35, function()

							local questData = RQE.getQuestData(questID)
							local stepIndex = RQE.AddonSetStepIndex or 1
							local step = questData and questData[stepIndex]
							local zoneCheck = step and RQE:StepUsesZoneChange(step)

							-- determine if periodic checks should run
							local objChanged = RQE:DidObjectivesChange(questID)

							if objChanged or zoneCheck then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("PLAYER_ENTERING_WORLD → StartPeriodicChecks() (" ..
										(objChanged and "objective-change" or "zone-change") .. ")")
								end

								RQE.StartPerioFromPlayerEnteringWorld = true
								RQE:QueuePeriodicChecks("PLAYER_ENTERING_WORLD", 0.1, questID)

								-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
								-- Releases the login-triggered periodic-check guard.
								RQE.API.Client.C_Timer.After(3, function()
									RQE.StartPerioFromPlayerEnteringWorld = false
								end)

							elseif RQE.db.profile.debugLevel == "INFO+" then
								print("PLAYER_ENTERING_WORLD → no objective/zone change → skipping StartPeriodicChecks()")
							end
						end)
					end
				end

				UpdateFrame()
			end

			-- Checks to see if in scenario and if no, will reset the scenario timer
			-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
			if not RQE.API.Client.C_Scenario.IsInScenario() then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.7, function()
				-- Stops the scenario timer.
				RQE.API.Client.C_Timer.After(0.7, function()
					RQE.StopScenarioTimer()
				end)
			end

			-- Handle scenario regardless of the condition
			RQE.updateScenarioUI()
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
		-- Rechecks the selected quest's type after the delayed quest update.
		RQE.API.Client.C_Timer.After(2, function()
			RQE:QuestType()

			local questID = RQE.API.GetSuperTrackedQuestID()
			if questID then
				if RQE.API.IsWorldQuest(questID) then
					-- This is a World Quest that is currently super tracked
					RQE.infoLog("Super tracked quest is a World Quest:", questID)
					RQE:ClickWorldQuestButton(questID)
				else
					-- This is a regular quest or other content that is super tracked
					RQE.infoLog("Super tracked content is not a World Quest:", questID)
				end
			end
		end)

		-- Check if still in a scenario (useful for relogs or loading screens)
		-- Previous Blizzard call changed 2026.09.25: RQE.isInScenario = C_Scenario.IsInScenario()
		RQE.isInScenario = RQE.API.Client.C_Scenario.IsInScenario()
		RQE.UpdateCampaignFrameAnchor()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 12 Debug: isInScenario status updated.", 0.93, 0.51, 0.93)	-- Violet
		end

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 13 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		RQE:UpdateRQEQuestFrameVisibility()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
			DEFAULT_CHAT_FRAME:AddMessage("PEW 14 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.PlayerEnteringWorld then
				DEFAULT_CHAT_FRAME:AddMessage("PEW 15 Debug: Checked memory usage.", 0.93, 0.51, 0.93)	-- Violet
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		-- Clicks Waypoint Button if autoClickWaypointButton is true
		RQE:AutoClickQuestLogIndexWaypointButton()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(5.5, function()
		-- Checks the current macro contents.
		RQE.API.Client.C_Timer.After(5.5, function()
			RQE.isCheckingMacroContents = true
			local isMacroCorrect = RQE.CheckCurrentMacroContents()

			if isMacroCorrect then
				return
			end

			RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if PLAYER_ENTERING_WORLD event fires
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Releases the macro-content inspection guard.
			RQE.API.Client.C_Timer.After(0.2, function()
				RQE.isCheckingMacroContents = false
			end)
		end)
	end


	-------------------------------------------------------
	-- #5k. Super-Tracking, Quest Acceptance, Vehicle & Zone Events
	-------------------------------------------------------

	-- Restores focus upkeep without selecting a step; returns any quest chosen to replace empty focus.
	function RQE:RefreshHybridFocusMaintenance(questID, previousQuestID)
		if not self.IsHybridStepNavigation or not self:IsHybridStepNavigation()
			or self.API.Client.InCombatLockdown() then return false end
		questID, previousQuestID = tonumber(questID) or 0, tonumber(previousQuestID)
		if (tonumber(self.API.GetSuperTrackedQuestID()) or 0) ~= questID then return false end
		if self.CanNavigateSearchedQuestSteps and self:CanNavigateSearchedQuestSteps(self.searchedQuestID) then
			return false
		end

		local wasManual = self.ManualSuperTrack
		self.ManualSuperTrack = nil
		self.QuestTrackerHiddenSuperTrackedPressed = false
		if questID > 0 and previousQuestID == questID then return true end

		local stepIndex = tonumber(self.AddonSetStepIndex) or tonumber(self.StoredStepIndex) or 1
		local active = self.ActiveCoordblock
		if active and (tonumber(active.questID) ~= questID
			or (active.stepIndex and tonumber(active.stepIndex) ~= stepIndex)) then
			self:ReleaseActiveCoordblockWaypoint()
		end
		local ownsCoordblock = self.ActiveCoordblock ~= nil
		local ownsFlightMaster = self.IsManualFlightMasterWaypointProtected
			and self:IsManualFlightMasterWaypointProtected()
		self.SuperTrackChangeToDifferentQuestOccurred = questID > 0
		self.lastClickedObjectiveIndex = 0
		self.OkayCheckBonusQuests = false

		if questID > 0 then
			if not ownsCoordblock and self.WPUtil and self.WPUtil.ClearHotspotState then
				self.WPUtil.ClearHotspotState(questID, stepIndex, false)
			end
			if self.GetStepCoordinates then
				local x, y, mapID = self:GetStepCoordinates(stepIndex)
				self.WPxPos, self.WPyPos, self.WPmapID = x, y, mapID
			end
			if self.SaveSuperTrackData then self.SaveSuperTrackData() end
			-- The common Hybrid renderer performs the redraw after this helper prepares its flags.
			if self.RQEQuestFrame and not self.RQEQuestFrame:IsShown() then self.AllFramesShouldUpdate = true end
		else
			if self.ClearWaypointButtonData then self:ClearWaypointButtonData() end
			-- The existing cleanup excludes flight-master pins; an active coordinate block keeps its owned pin.
			if not ownsCoordblock and self.ClearRQETomTomWaypoints then self:ClearRQETomTomWaypoints() end
			if not ownsCoordblock and not ownsFlightMaster then self._lastWP = nil end
			self.superQuestID, self.superQuestTitle, self.superMapID = nil, nil, nil
			self.superX, self.superY, self.WPxPos, self.WPyPos, self.WPmapID = nil, nil, nil, nil, nil
		end
		if self.SaveSuperTrackedQuestToCharacter then self:SaveSuperTrackedQuestToCharacter() end

		if self.UpdateStepDistance then
			local previousOverride = self.StepDistanceOverride
			self.StepDistanceOverride = true
			-- Restore the caller's distance-refresh flag even if the display provider is unavailable.
			local ok, err = pcall(function() self:UpdateStepDistance() end)
			self.StepDistanceOverride = previousOverride
			if not ok then error(err) end
		end
		if RQEFrame and not RQEFrame:IsMouseOver() and self.ScrollFrameToTop then self.ScrollFrameToTop() end
		if self.FocusScrollFrameToTop then self.FocusScrollFrameToTop() end
		if wasManual and questID > 0 and self.QuestType then self:QuestType() end

		if questID == 0 then
			local explicitlyCleared = self.ClearButtonPressed
			if explicitlyCleared then self.ClearButtonPressed = false end
			if self.db.profile.enableNearestSuperTrack and not explicitlyCleared
				and not self.API.IsAutomaticQuestSelectionBlocked()
				and RQEFrame and RQEFrame:IsShown() then
				local closestQuestID = self:GetClosestTrackedQuest()
				if closestQuestID and self:AutoSetSuperTrackedQuestID(closestQuestID, true) then
					if self.SaveTrackedQuestsToCharacter then self:SaveTrackedQuestsToCharacter() end
					if self.SaveSuperTrackedQuestToCharacter then self:SaveSuperTrackedQuestToCharacter() end
					return true, closestQuestID
				end
			end
		end
		return true
	end

	-- Handling SUPER_TRACKING_CHANGED Event
	-- Fired when the actively tracked location is changed
	function RQE.handleSuperTracking()
		-- Also observe client-driven focus changes that do not pass through a Lua quest setter.
		if RQE.IsRetail and (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) > 0
			and RQE.PendingUnfocusedQuestSelection then
			RQE:CancelUnfocusedQuestSelection()
		end
		-- Search -> Track owns the helper until it is cleared, accepted, or a
		-- tracker row deliberately selects a quest and clears searchedQuestID.
		-- Blizzard can still change the old log quest or temporarily report 0;
		-- neither event may reset this independent search preview or its step.
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then
			return
		end
		if RQE.IsHybridStepNavigation and RQE:IsHybridStepNavigation()
			and RQE:HandleHybridSuperTracking() then return end
		local newQID = RQE.API.GetSuperTrackedQuestID()
		RQE.LastSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
		local oldQID = RQE.previousSuperTrackedQuestID
		local reselect = RQE._coordOrderReselect
		if reselect and reselect.sameQuest and tonumber(newQID)
			and tonumber(newQID) > 0
			and tonumber(newQID) ~= tonumber(reselect.questID) then
			reselect.sameQuest = false
		end
		local reselectPending = reselect and reselect.sameQuest
			and tonumber(reselect.questID) and tonumber(reselect.questID) > 0
			-- Previous Blizzard call changed 2026.09.25: and (not reselect.expiresAt or GetTime() < reselect.expiresAt)
			and (not reselect.expiresAt or RQE.API.Client.GetTime() < reselect.expiresAt)
			and (tonumber(newQID) == tonumber(reselect.questID)
				or ((not tonumber(newQID) or tonumber(newQID) == 0)
					and not reselect.armed))
		local preserveReselectedStep = reselectPending
			and tonumber(newQID) == tonumber(reselect.questID)

		-- The row action briefly untracks this same quest before selecting it again.
		-- Do not run the full Clear-button path or queue checks against quest ID 0.
		if reselectPending and (not tonumber(newQID) or tonumber(newQID) == 0) then
			return
		end

		if tonumber(newQID) and tonumber(newQID) > 0
			and tonumber(newQID) ~= tonumber(RQE.FrameState.lastQuestID) then
			-- Reset FrameState, force full redraw
			RQE.FrameState.lastQuestID = nil
			RQE.FrameState.lastObjectives = nil
			RQE.FrameState.lastNumObjectives = 0
			RQE.FrameState.lastStepIndex = nil

			-- A same-quest row reselect can clear FrameState before this event arrives.
			-- Redraw it, but do not mistake the temporary clear for a new quest.
			if not preserveReselectedStep then
				RQE.StoredStepIndex = 1
				RQE.AddonSetStepIndex = 1
			end

			RQE.StepDistanceOverride = true
			RQE:UpdateStepDistance()
			RQE.StepDistanceOverride = false
		end

		-- Set for situations where the RQEQuestFrame isn't being shown (mythicMode with Blizzard Tracker) and event fires
		if RQE.RQEQuestFrame and not RQE.RQEQuestFrame:IsShown() then
			local superQuestID

			if not RQE.API.IsSuperTrackingQuest() and not reselectPending then
				RQE.Buttons.ClearButtonPressed()
			else
				superQuestID = RQE.API.GetSuperTrackedQuestID()
			end

			local questID = superQuestID or newQID or RQE.DisplayedQuestID

			UpdateFrame()	-- Necessary for updating RQEFrame when in mythicMode
			RQE:ClearStepsTextInFrame()

			-- Preserve the selected step through the same quest's transient clear.
			if not reselectPending then
				RQE.LastClickedIdentifier = nil
				RQE.CurrentStepIndex = 1
				RQE.AddonSetStepIndex = 1
				RQE.LastClickedButtonRef = nil
			end
			RQE.previousSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()

			-- Check if TomTom is loaded and compatibility is enabled and if so to clear the waypoint
			-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
			local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
			if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility
				and not reselectPending
				and not RQE:IsCoordblockWaypointProtected() then
				RQE:ClearRQETomTomWaypoints()
				-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
				-- TomTom.waydb:ResetProfile()
				RQE._currentTomTomUID = nil
			end

			if RQE.UpdateSeparateFocusFrame then RQE:UpdateSeparateFocusFrame() end
			RQE.QuestTrackerHiddenSuperTrackedPressed = true

			if questID then
				if RQE.db.profile.autoClickWaypointButton
					and tonumber(newQID) and tonumber(newQID) > 0
					and tonumber(newQID) ~= tonumber(oldQID) then
					-- Starts the periodic checks.
					RQE.API.Client.C_Timer.After(1, function()
						if RQE.db.profile.autoClickWaypointButton
							and tonumber(RQE.API.GetSuperTrackedQuestID()) == tonumber(newQID) then
							RQE:StartPeriodicChecks(newQID)
						end
					end)
				end
			else
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(0.1, function()
					RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after SUPER_TRACKING_CHANGED fires
				end)
			end

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
			-- Clears the hidden-tracker supertrack-button state.
			RQE.API.Client.C_Timer.After(0.15, function()
				RQE.QuestTrackerHiddenSuperTrackedPressed = false
			end)

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Checks the current macro contents.
			RQE.API.Client.C_Timer.After(0.1, function()
				RQE.isCheckingMacroContents = true
				local isMacroCorrect = RQE.CheckCurrentMacroContents()

				if isMacroCorrect then
					return
				end

				RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if SUPER_TRACKING_CHANGED event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Releases the macro-content inspection guard.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE.isCheckingMacroContents = false
				end)
			end)
			return
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 1.0, 0.84, 0)		-- Gold
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		RQE.OkayCheckBonusQuests = true

		-- Clear hotspot choice so next read re-evaluates on the new map
		if RQE.API.IsSuperTrackingQuest() then
			local qid = RQE.API.GetSuperTrackedQuestID()
			-- Clear just the current step (safe + light)
			local sidx = RQE.AddonSetStepIndex or 1
			if RQE.WPUtil and RQE.WPUtil.ClearHotspotState then
				RQE.WPUtil.ClearHotspotState(qid, sidx, false)
			end
		end

		-- Optional: auto-refresh stash so tooltips/arrow update without /reload
		if RQE and RQE.GetStepCoordinates and RQE.API.IsSuperTrackingQuest() then
			local sidx = RQE.AddonSetStepIndex or 1
			local x, y, mid = RQE:GetStepCoordinates(sidx)
			if x and y and mid then
				RQE.WPxPos, RQE.WPyPos, RQE.WPmapID = x, y, mid
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.5, function()
		-- Updates the content size.
		RQE.API.Client.C_Timer.After(1.5, function()
			RQE:UpdateContentSize()
		end)

		RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded = true

		-- Making sure that the variables are cleared
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if not isSuperTracking then
			RQE.currentSuperTrackedQuestID = nil
		else
			RQE.currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
		end

		if RQE.currentSuperTrackedQuestID == nil and not reselectPending then
			RQE:ClearWaypointButtonData()
		elseif RQE.currentSuperTrackedQuestID ~= nil then
			RQE.SaveSuperTrackData()
		end

		-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when SUPER_TRACKING_CHANGED event fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
		if RQEFrame and not RQEFrame:IsMouseOver() then
			RQE.ScrollFrameToTop()
		end
		RQE.FocusScrollFrameToTop()

		-- Optimize by updating the separate frame only if needed
		RQE:UpdateSeparateFocusFrame()	-- Updates the Focus Frame within the RQE when SUPER_TRACKING_CHANGED event fires

		RQE.FocusScrollFrameToTop()

		local extractedQuestID
		RQE.currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()

		-- Extract questID from RQE's custom UI if available
		if RQE.QuestIDText and RQE.QuestIDText:GetText() then
			extractedQuestID = RQE.DisplayedQuestID
		end

		-- Check if the super-tracked quest ID has changed
		if RQE.currentSuperTrackedQuestID ~= RQE.previousSuperTrackedQuestID then
			RQE.CheckClickWButtonPossible = not reselectPending
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
				print("Super-tracked quest changed from", tostring(RQE.previousSuperTrackedQuestID), "to", tostring(RQE.currentSuperTrackedQuestID))
			end

			RQE.SuperTrackChangeToDifferentQuestOccurred = not reselectPending

			-- If autoClickWaypointButton is enabled, then clear the macro, create a new macro and click the appropriate waypoint button
			if RQE.db.profile.autoClickWaypointButton and not preserveReselectedStep then

				-- Ensure that the quest ID is valid and that the necessary data is available
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				RQE.API.Client.C_Timer.After(0.2, function()
					-- Ensure that WaypointButtons and LastClickedButtonRef are valid before using them
					if RQE.WaypointButtons and RQE.WaypointButtons[RQE.AddonSetStepIndex] then
						if RQE.LastClickedButtonRef and RQE.LastClickedButtonRef.stepIndex and RQE.WaypointButtons[RQE.LastClickedButtonRef.stepIndex] then
							RQE.WaypointButtons[RQE.LastClickedButtonRef.stepIndex]:Click()
						end
					else
						if RQE.db.profile.debugLevel == "INFO+" then
							print("Error: Waypoint button or AddonSetStepIndex is nil during SUPER_TRACKING_CHANGED for quest ID:", RQE.currentSuperTrackedQuestID)
						end
					end
				end)
			end

			-- An explicitly reselected current quest keeps its actual DB step.
			if not reselectPending then
				RQE.LastClickedIdentifier = nil
				RQE.CurrentStepIndex = 1
				RQE.AddonSetStepIndex = 1
				RQE.LastClickedButtonRef = nil
			end

			-- Store the current quest ID for future reference
			RQE.previousSuperTrackedQuestID = RQE.currentSuperTrackedQuestID
		else
			RQE.CheckClickWButtonPossible = false
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
				print("Super-tracked quest is the same between", tostring(RQE.previousSuperTrackedQuestID), "and", tostring(RQE.currentSuperTrackedQuestID))
			end
		end

		-- If player is no longer super tracking, they will instead super-track the nearest quest. If there continues to be no quest super tracked it will clear the Separate Focus Frame
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()

		if RQE.db.profile.enableNearestSuperTrack and not RQE.API.IsAutomaticQuestSelectionBlocked() then
			if not RQE.ClearButtonPressed then
				if not isSuperTracking then
					if not RQE.isSuperTracking or not isSuperTracking then
						if not RQEFrame:IsShown() then return end
						local closestQuestID = RQE:GetClosestTrackedQuest()  -- Get the closest tracked quest
						if closestQuestID then
							RQE:AutoSetSuperTrackedQuestID(closestQuestID, true)
							RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when SUPER_TRACKING_CHANGED event fires
							if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
								DEFAULT_CHAT_FRAME:AddMessage("SUPER_TRACKING_CHANGED Debug: Super-tracked quest set to closest quest ID: " .. tostring(closestQuestID), 1, 0.75, 0.79)		-- Pink
							end
						else
							if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
								DEFAULT_CHAT_FRAME:AddMessage("SUPER_TRACKING_CHANGED Debug: No closest quest found to super-track.", 1, 0.75, 0.79)		-- Pink
							end
						end
					end
					RQE.TrackClosestQuest()
				end
			elseif RQE.ClearButtonPressed then
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
					print("Clear Button has been pressed, no changes made to Super Track")
				end
				RQE.ClearButtonPressed = false
			end
		end

		-- Check if the objective is a progress bar
		local stepIndex = RQE.AddonSetStepIndex or 1
		if RQE.currentSuperTrackedQuestID then
			-- Previous Blizzard call changed 2026.09.25: local _, objectiveType, _, fulfilled, required = GetQuestObjectiveInfo(RQE.currentSuperTrackedQuestID, stepIndex, false)
			local _, objectiveType, _, fulfilled, required = RQE.API.Client.GetQuestObjectiveInfo(RQE.currentSuperTrackedQuestID, stepIndex, false)
			if objectiveType == "progressbar" then
				-- Previous Blizzard call changed 2026.09.25: local progress = GetQuestProgressBarPercent(RQE.currentSuperTrackedQuestID)
				local progress = RQE.API.Client.GetQuestProgressBarPercent(RQE.currentSuperTrackedQuestID)
				if RQE.db.profile.debugLevel == "INFO+" then
					print(string.format(">> Checking progress bar for quest %s at step %s", RQE.currentSuperTrackedQuestID, stepIndex))
				end

				if progress == 100 then
					RQE:StartPeriodicChecks()
				end
			end
		end

		-- Reconcile the guidance step only when the focused quest changes.
		if RQE.db.profile.autoClickWaypointButton then
			local questID = RQE.API.GetSuperTrackedQuestID()

			if questID then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(0.25, function()

					-- Only fire if the quest itself actually changed
					if tonumber(newQID) and tonumber(newQID) > 0
						and tonumber(newQID) ~= tonumber(oldQID) then
						if RQE.db.profile.debugLevel == "INFO+" then
							print("SUPER_TRACKING_CHANGED → Actual change of super-tracked quest → StartPeriodicChecks()")
						end

						RQE.StartPerioFromSuperTrackChange = true

						-- Check once after the newly focused quest's objectives and step
						-- buttons settle, independently of other queued event checks.
						RQE.API.Client.C_Timer.After(0.75, function()
							if RQE.db.profile.autoClickWaypointButton
								and tonumber(RQE.API.GetSuperTrackedQuestID()) == tonumber(questID) then
								RQE:StartPeriodicChecks(questID)
							end
						end)

						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
						-- Releases the supertrack-change periodic-check guard.
						RQE.API.Client.C_Timer.After(3, function()
							RQE.StartPerioFromSuperTrackChange = false
						end)

					else
						-- Otherwise, ignore SUPER_TRACKING_CHANGED for objective progress
						if RQE.db.profile.debugLevel == "INFO+" then
							print("SUPER_TRACKING_CHANGED → Ignoring (quest did not change)")
						end
					end
				end)
			end
		end

		-- Early return if manual super tracking wasn't performed
		if not RQE.ManualSuperTrack then
			return
		end

		-- Early return if manual super tracking wasn't performed
		if RQE.ManualSuperTrack then
			if RQE.ManualSuperTrack ~= "BQ" then
				RQE:ClearFrameData()
			end

			RQE.lastClickedObjectiveIndex = 0
		end

		-- Reset the manual super tracking flag now that we're handling it
		RQE.ManualSuperTrack = nil

		RQE:QuestType()
		RQE.superTrackingChanged = true

		local questID = RQE.API.GetSuperTrackedQuestID()
		-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map.GetBestMapForUnit("player")
		local mapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")

		-- Runs check to make sure still super tracking as this doesn't need to run if SUPER_TRACKING_CHANGED fires as it goes from a supertracked quest to nil
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if isSuperTracking then
			if questID then
				local questName
				questName = RQE.API.GetTitleForQuestID(questID)
				-- Previous Blizzard call changed 2026.09.25: local questLink = GetQuestLink(questID)  -- Generate the quest link
				local questLink = RQE.API.Client.GetQuestLink(questID)  -- Generate the quest link

				RQE.debugLog("Quest Name and Quest Link: ", questName, questLink)

				-- Attempt to fetch quest info from RQEDatabase, use fallback if not present
				local questName = RQE.API.GetTitleForQuestID(questID) or "Unknown Quest"
				local questInfo = RQE.getQuestData(questID) or { questID = questID, name = questName }
				if questInfo then
					local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)

					if StepsText and CoordsText and MapIDs then
						RQE.SuperTrackUpdatingFrameWithStepTextInfo = true
						UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs)
					end
				end
			else
				RQE.debugLog("questID is nil in SUPER_TRACKING_CHANGED event.")
			end

			-- Handles width adjustment of RQEFrame if Super Track Change occurred following actual change from one quest to another or from nil to a quest
			if RQE.SuperTrackChangeToDifferentQuestOccurred then
				AdjustRQEFrameWidths()
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.05, function()
		-- Refreshes the supertracked quest's waypoint once its map state settles.
		RQE.API.Client.C_Timer.After(0.05, function()
			local qid = RQE.API.GetSuperTrackedQuestID()
			-- Previous Blizzard call changed 2026.09.25: local pid = C_Map.GetBestMapForUnit("player")
			local pid = RQE.API.Client.C_Map.GetBestMapForUnit("player")
			RQE:ForceWaypointForSupertracked(qid, pid)
		end)

		-- Checks to make sure if UpdateFrame occurred as a result of more information in the code above with StepsText, CoordsText and MapIDs. If so, this doesn't need to also run
		if not RQE.SuperTrackUpdatingFrameWithStepTextInfo then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
			-- Updates the frame.
			RQE.API.Client.C_Timer.After(0.5, function()
				UpdateFrame()
			end)
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.showEventSuperTrackingChanged then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 1.0, 0.84, 0)		-- Gold
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
		-- Updates the magic button visibility.
		RQE.API.Client.C_Timer.After(1, function()
			RQE.Buttons.UpdateMagicButtonVisibility()
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.5, function()
		-- Updates the frame.
		RQE.API.Client.C_Timer.After(1.5, function()
			UpdateFrame()
		end)

		RQE.OkayCheckBonusQuests = false
		RQE.LastSuperTrackedQuestID = questID
	end


	-- Function that handles the SUPER_TRACKING_PATH_UPDATED event
	function RQE.handleSuperTrackingPathUpdate()
		-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then return end
		if RQE.API.Client.C_Scenario.IsInScenario() then return end

		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()
		-- Previous Blizzard call changed 2026.09.25: local isFlyable = IsFlyableArea()
		local isFlyable = RQE.API.Client.IsFlyableArea()

		if not isResting then return end
		if isFlyable then return end

		UpdateFrame()
		RQE:StartPeriodicChecks() 
	end


	-- Handling QUEST_ACCEPTED Event
	-- Fires whenever the player accepts a quest
	function RQE.handleQuestAccepted(...)
		local event = select(2, ...)
		local firstQuestPayload = tonumber((select(3, ...)))
		local secondQuestPayload = tonumber((select(4, ...)))

		-- Retail 12.1 supplies questID as the first payload. Prefer an optional
		-- second ID for compatibility with variants that also provide a log index.
		local questID = secondQuestPayload or firstQuestPayload
		local focusedQuestAtAcceptance = tonumber(RQE.API.GetSuperTrackedQuestID()) or 0
		-- Reserve empty focus before this handler adds watches or schedules other automatic selectors.
		if RQE.IsRetail or RQE:IsNewestQuestSelectionEnabled() then
			RQE:QueueUnfocusedQuestSelection(questID, "accepted")
		end
		RQE:AuditQuestPickupNPCID(questID, "accepted")

		if questID and RQE.ClearQuestDependencyCompletions then
			RQE:ClearQuestDependencyCompletions(questID)
		end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Cache accepted IDs, then let GetActiveTrackedTaskQuests apply the task-only
		-- predicate after Blizzard has finished updating its quest state.
		-- This does not change any Bonus Quest behavior.
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
		RQE.API.Client.C_Timer.After(0.25, function()
			if questID then
				RQE.ActiveTaskQuests[questID] = true

				if UpdateRQETaskQuestFrame then
					UpdateRQETaskQuestFrame()
				end
			end
		end)

		-- Register the acceptance before its delayed collection.  This lets quests
		-- accepted together share one Debug Log session, while Clear/OnHide still
		-- invalidates their delayed callbacks.
		local debugLogCaptureGeneration
		if questID
			and (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+")
			-- Previous Blizzard call changed 2026.09.25: and C_AddOns.IsAddOnLoaded("RQE_Contribution")
			and RQE.API.Client.C_AddOns.IsAddOnLoaded("RQE_Contribution")
			and RQE.PrepareDebugLogQuestCapture then
			debugLogCaptureGeneration = RQE:PrepareDebugLogQuestCapture(questID)
		elseif RQE.GetDebugLogCaptureGeneration then
			debugLogCaptureGeneration = RQE:GetDebugLogCaptureGeneration()
		end
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
		-- Returns the missing quest data.
		RQE.API.Client.C_Timer.After(2.5, function()
			RQE.GetMissingQuestData(questID, debugLogCaptureGeneration)	-- This will run a function in a sister add-on to obtain information for the DB file, but will only call that function if user is on the correct bnet account
		end)

		if questID == RQE.searchedQuestID then
			RQE.searchedQuestID = nil
			RQE.DontUpdateFrame = false
			RQE.Buttons.ClearButtonPressed()
			RQE.AllFramesShouldUpdate = true
			RQE.OkaytoUpdateCreateSteps = true
			RQE.QuestLogIndexButtonPressed = true
			RQE:ShouldClearFrame()
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
			-- Selects the appropriate quest for automatic supertracking.
			RQE.API.Client.C_Timer.After(1, function()
				RQE:AutoSetSuperTrackedQuestID(questID)
				UpdateFrame(questID)
			end)
		else
			if RQE.searchedQuestID then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
				-- Resumes frame updates and rebuilds the searched quest's NPC macro.
				RQE.API.Client.C_Timer.After(2, function()
					RQE.DontUpdateFrame = false
					RQE:GenerateNpcMacroIfNeeded(RQE.searchedQuestID)
				end)
			end
		end

		-- Print in locations array format
		-- Previous Blizzard call changed 2026.09.25: if C_AddOns.IsAddOnLoaded("RQE_Contribution") then
		if RQE.API.Client.C_AddOns.IsAddOnLoaded("RQE_Contribution") then
			RQE.MapAndContinentFromQuestAccepted = true
			RQE.DebugPrintPlayerContinentPosition(questID)
		end

		if questID and not RQE.API.IsWorldQuest(questID) then
			table.insert(RQE.DelayedQuestWatchCheck, questID)

			-- Delay processing of all quest watches after multiple acceptances
			if not RQE.DelayedQuestWatchScheduled then
				RQE.DelayedQuestWatchScheduled = true
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(4, function()
				-- Verifies watches and clears the pending delayed-watch check state.
				RQE.API.Client.C_Timer.After(4, function()
					RQE:VerifyWatchedQuests()
					RQE.DelayedQuestWatchCheck = {}
					RQE.DelayedQuestWatchScheduled = false
				end)
			end
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		-- Previous Blizzard call changed 2026.09.25: local questLink = questID and GetQuestLink(questID) or nil
		local questLink = questID and RQE.API.Client.GetQuestLink(questID) or nil

		RQE.QuestStepsBlocked(questID)	-- Function call that checks to see if quest is in the DB already, but nothing is printed unless debug mode is set to 'Info'
		RQE.QuestAcceptedToSuperTrackOkay = true
		RQE.SetInitialFromAccept = true

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
		-- Focuses the closest eligible quest when automatic selection is allowed.
		RQE.API.Client.C_Timer.After(1.3, function()
			-- Retail acceptance uses the guarded batch; pickup must not invoke the movement-swap setting.
			if not RQE.IsRetail and not RQE:IsNewestQuestSelectionEnabled() then RQE:AutoSuperTrackClosestQuest() end
		end)

		if RQE.db.profile.debugLevel == "INFO" then
			RQE:CheckCoordHotspotsInSteps(questID)
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
		-- Classifies the focused quest and updates its quest-type state.
		RQE.API.Client.C_Timer.After(1, function()
			RQE:QuestType()	-- Fail safe to run function to check for new WQ/Bonus Quests when event fires to accept a quest (fires during QUEST_ACCEPTED event) - possible duplicate
		end)

		-- Clear the raid marker from the current target
		-- if UnitExists("target") then
			-- SetRaidTarget("target", 0)	-- possible complications in 12.0
			-- RemoveRaidTargets()
		-- end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
			DEFAULT_CHAT_FRAME:AddMessage("QA 01 Debug: QUEST_ACCEPTED event triggered for questID: " .. tostring(questID), 0.46, 0.62, 1)	-- Cornflower Blue
		end

		-- Reset Flag for printing schematics when quest accepted
		RQE.alreadyPrintedSchematics = false

		if questID then
			RQE.LastAcceptedQuest = questID
			local isWorldQuest = RQE.API.IsWorldQuest(questID)
			-- Previous Blizzard call changed 2026.09.25: local isTaskQuest = C_QuestLog.IsQuestTask(questID)
			local isTaskQuest = RQE.API.Client.C_QuestLog.IsQuestTask(questID)
			-- Previous Blizzard call changed 2026.09.25: local isMetaQuest = C_QuestLog.IsMetaQuest(questID)
			local isMetaQuest = RQE.API.Client.C_QuestLog.IsMetaQuest(questID)
			-- Previous Blizzard call changed 2026.09.25: local watchType = C_QuestLog.GetQuestWatchType(questID)
			local watchType = RQE.API.Client.C_QuestLog.GetQuestWatchType(questID)
			local isManuallyTracked = (watchType == Enum.QuestWatchType.Manual)  -- Applies when world quest is manually watched and then accepted when player travels to world quest spot
			-- Previous Blizzard call changed 2026.09.25: local questMapID = C_TaskQuest.GetQuestZoneID(questID) or GetQuestUiMapID(questID)
			local questMapID = RQE.API.Client.C_TaskQuest.GetQuestZoneID(questID) or RQE.API.Client.GetQuestUiMapID(questID)
			-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
			local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")

			local questName = RQE.API.GetTitleForQuestID(questID) or "Unknown Quest"
			local messagePrefix = "QuestID (accepted): " .. tostring(questID) .. " - " .. questName

			if RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+" then
				local questData = RQE.getQuestData(questID)

				if not questData then
					-- Quest is NOT in the DB at all
					DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. " |cFFFFFFFF--|r |cFFFF0001[Not in DB]|r", 0.9, 0.7, 0.9)	-- French Lilac
				else
					local totalSteps = #questData

					if totalSteps == 0 then
						-- Quest is in the DB but has no steps
						DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. " |cFFFFFFFF--|r |cFFFFFF00[In DB, but has no steps (need to update DB entry)]|r", 0.9, 0.7, 0.9)	-- French Lilac
					else
						-- Quest is in the DB and has steps
						DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. string.format(" |cFFFFFFFF--|r |cFF00FF00[In DB: %d step(s)]|r", totalSteps), 0.9, 0.7, 0.9)	-- French Lilac
					end
				end
			end

			-- Debug Messages
			-- if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
				-- DEFAULT_CHAT_FRAME:AddMessage("QA 02 Debug: isWorldQuest: " .. tostring(isWorldQuest) .. " (" .. type(isWorldQuest) .. ")", 0.46, 0.62, 1)	-- Cornflower Blue
				-- DEFAULT_CHAT_FRAME:AddMessage("QA 03 Debug: watchType: " .. tostring(watchType) .. " (" .. type(watchType) .. ")", 0.46, 0.62, 1)	-- Cornflower Blue
				-- DEFAULT_CHAT_FRAME:AddMessage("QA 04 Debug: isManuallyTracked: " .. tostring(isManuallyTracked) .. " (" .. type(isManuallyTracked) .. ")", 0.46, 0.62, 1)	-- Cornflower Blue
				-- DEFAULT_CHAT_FRAME:AddMessage("QA 05 Debug: questMapID: " .. tostring(questMapID) .. " (" .. type(questMapID) .. ")", 0.46, 0.62, 1)	-- Cornflower Blue
				-- DEFAULT_CHAT_FRAME:AddMessage("QA 06 Debug: playerMapID: " .. tostring(playerMapID) .. " (" .. type(playerMapID) .. ")", 0.46, 0.62, 1)	-- Cornflower Blue
			-- end

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
			-- Adds the world quest watch.
			RQE.API.Client.C_Timer.After(0.25, function()
				-- Previous Blizzard call changed 2026.09.25: if C_QuestLog.GetLogIndexForQuestID(questID) then  -- Confirm it's in the log
				if RQE.API.Client.C_QuestLog.GetLogIndexForQuestID(questID) then  -- Confirm it's in the log
					if isWorldQuest and not isManuallyTracked then
						-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddWorldQuestWatch(questID, Enum.QuestWatchType.Automatic)
						RQE.API.Client.C_QuestLog.AddWorldQuestWatch(questID, Enum.QuestWatchType.Automatic)
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
							DEFAULT_CHAT_FRAME:AddMessage("QA 07 Debug: Automatically added World Quest watch for questID: " .. tostring(questID), 0.46, 0.62, 1)	-- Cornflower Blue
						end
					elseif isWorldQuest and isManuallyTracked then
						-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddWorldQuestWatch(questID, Enum.QuestWatchType.Manual)
						RQE.API.Client.C_QuestLog.AddWorldQuestWatch(questID, Enum.QuestWatchType.Manual)
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
							DEFAULT_CHAT_FRAME:AddMessage("QA 08 Debug: Manually added World Quest watch for questID: " .. tostring(questID), 0.46, 0.62, 1)	-- Cornflower Blue
						end
					else
						-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddQuestWatch(questID)	-- Designed to be called in the event that the quest accepted is something like a meta quest
						RQE.API.Client.C_QuestLog.AddQuestWatch(questID)	-- Designed to be called in the event that the quest accepted is something like a meta quest
					end
				end
			end)

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
			-- Selects the appropriate quest for automatic supertracking.
			RQE.API.Client.C_Timer.After(0.5, function()
				-- Reapply the manual super-tracked quest ID if it's set and different from the current one
				if RQE.ManualSuperTrack then
					local superTrackIDToApply = RQE.ManualSuperTrackedQuestID
					if superTrackIDToApply and superTrackIDToApply ~= RQE.API.GetSuperTrackedQuestID() then
						RQE:AutoSetSuperTrackedQuestID(superTrackIDToApply)
						RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_ACCEPTED event fires
						RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_ACCEPTED event fires
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
							DEFAULT_CHAT_FRAME:AddMessage("QA 09 Debug: Reapplied manual super-tracked QuestID: " .. tostring(superTrackIDToApply), 0.46, 0.62, 1)	-- Cornflower Blue
						end
					end
				end
			end)

			if playerMapID and questMapID and playerMapID == questMapID then
				RQE.infoLog("questMapID is " .. questMapID .. " and playerMapID is " .. playerMapID)
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
					DEFAULT_CHAT_FRAME:AddMessage("QA 10 Debug: questMapID is " .. tostring(questMapID) .. " and playerMapID is " .. tostring(playerMapID), 0.46, 0.62, 1)	-- Cornflower Blue
				end
				UpdateWorldQuestTrackingForMap(playerMapID)
			end
		end

		RQE:QuestType()
		RQE:UpdateRQEQuestFrameVisibility()

		RQE.CheckClickWButtonPossible = true

		-- Non-Retail root-file clients retain their existing helper fallback; Retail uses live quest state above.
		if not RQE.IsRetail and not RQE:IsNewestQuestSelectionEnabled() then
			if not RQE.QuestIDText or not RQE.QuestIDText:GetText() or RQE.QuestIDText:GetText() == "" then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
				-- Selects the accepted quest only if no quest has gained focus in the meantime.
				RQE.API.Client.C_Timer.After(2, function()
					if RQE:IsNewestQuestSelectionEnabled() or focusedQuestAtAcceptance > 0
						or (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) > 0 then return end
					RQE.infoLog("RQEFrame appears blank, attempting to click QuestLogIndexButton for questID:", questID)
					RQE.ClickQuestLogIndexButton(questID)	-- May need to remove if issues
				end)
			else
				RQE.infoLog("RQEFrame is not blank, skipping QuestLogIndexButton click.")
			end
		end

		-- Update Frame with the newly accepted quest if nothing is super tracked
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
			DEFAULT_CHAT_FRAME:AddMessage("QA 11 Debug: Updating Frame.", 0.46, 0.62, 1)	-- Cornflower Blue
		end

		-- Only runs an update of the RQEFrame if the QUEST_ACCEPTED questID matches the quest that is currently supertracked
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if isSuperTracking then
			local superTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
			if questID == superTrackedQuestID then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()  -- Delay of 1 second
				-- Updates the frame.
				RQE.API.Client.C_Timer.After(1, function()  -- Delay of 1 second
					UpdateFrame()
				end)
				RQE.SetInitialWaypointToOne()	-- May need to remove if issues
				RQE:UpdateSeparateFocusFrame()	-- Updates the Focus Frame within the RQE when QUEST_ACCEPTED event fires
			end
			RQE:UpdateRQEFrameVisibility()
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAccepted then
				DEFAULT_CHAT_FRAME:AddMessage("QA 14 Debug: Checked memory usage.", 0.46, 0.62, 1)	-- Cornflower Blue
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end
	end


	-- Handles UNIT_ENTERING_VEHICLE vent
	function RQE.handleUnitEnterVehicle(...)
		local event = select(2, ...)
		local unitTarget = select(3, ...)
		local showVehicleFrame = select(4, ...)
		local isControlSeat = select(5, ...)
		local vehicleUIIndicatorID = select(6, ...)
		local vehicleGUID = select(7, ...)
		local mayChooseExit = select(8, ...)
		local hasPitch = select(9, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Flag to make sure that it is only handling for circumstances when the player goes into vehicle/multi-person mount
		if unitTarget ~= "player" then
			return
		end

		-- Performs check of step and macro
		if RQE.db.profile.autoClickWaypointButton then
			RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after UNIT_ENTERING_VEHICLE fires
		end
	end


	-- Handling of UNIT_EXITING_VEHICLE, ZONE_CHANGED and ZONE_CHANGED_INDOORS
	-- Fired as a unit is about to exit a vehicle, as compared to UNIT_EXITED_VEHICLE which happens afterward
	-- Fires when the player enters an outdoors/indoors subzone
	function RQE.handleZoneChange(...)
		local event = select(2, ...)

		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()

		RQE:UpdateTrackerVisibility()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Updates the scenario frame.
		RQE.API.Client.C_Timer.After(2.1, function()
			RQE.UpdateScenarioFrame()
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Updates the scenario UI.
			RQE.API.Client.C_Timer.After(0.2, function()
				RQE.updateScenarioUI()
			end)
		end)

		local questID = RQE.DisplayedQuestID

		if event == "UNIT_EXITING_VEHICLE" then
			if questID then
				RQE:QueuePeriodicChecks("UNIT_EXITING_VEHICLE", 1.8, questID)
			else
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.8, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(1.8, function()
					RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after UNIT_EXITING_VEHICLE fires
				end)
			end
		end

		if event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
			-- Clear hotspot choice so next read re-evaluates on the new map
			if RQE.API.IsSuperTrackingQuest() then
				local qid = RQE.API.GetSuperTrackedQuestID()
				if not qid then return end

				if RQE:DidDirectionTextChange(qid) then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Zone change → direction text changed → UpdateFrame()")
					end
					
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.05, function()
					-- Updates the frame.
					RQE.API.Client.C_Timer.After(0.05, function()
						RQE.DirectionChangedUpdateRQEFrame = true
						UpdateFrame()
					end)
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("ZONE_CHANGED → no direction change → skipping UpdateFrame()")
					end
					RQE.DirectionChangedUpdateRQEFrame = false
				end

				-- Clear just the current step (safe + light)
				local sidx = RQE.AddonSetStepIndex or 1
				if RQE.WPUtil and RQE.WPUtil.ClearHotspotState then
					RQE.WPUtil.ClearHotspotState(qid, sidx, false)
				end
			else
				RQE:RestoreSuperTrackedQuestForCharacter()
			end

			-- Optional: auto-refresh stash so tooltips/arrow update without /reload
			if RQE and RQE.GetStepCoordinates and RQE.API.IsSuperTrackingQuest() then
				local sidx = RQE.AddonSetStepIndex or 1
				local x, y, mid = RQE:GetStepCoordinates(sidx)
				if x and y and mid then
					RQE.WPxPos, RQE.WPyPos, RQE.WPmapID = x, y, mid
				end
			end

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Checks the watched quests sync.
			RQE.API.Client.C_Timer.After(0.1, function()
				-- Previous Blizzard call changed 2026.09.25: if not InCombatLockdown() then
				if not RQE.API.Client.InCombatLockdown() then
					RQE:CheckWatchedQuestsSync()	-- Fires when ZONE_CHANGED or ZONE_CHANGED_INDOORS event is called
				end

				if not OnTaxi and not isResting then
					if not RQE.hoveringOnFrame then
						RQE.SortOnly = true
						-- Collapse indoor/outdoor subzone bursts into one tracker rebuild
						RQE:RequestQuestTrackerRefresh()	-- Updates RQEQuestFrame when ZONE_CHANGED or ZONE_CHANGED_INDOORS events fire
						-- Previous code (commented out 2026.10.30): rebuilt the tracker on every ZONE_CHANGED event
						-- UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when ZONE_CHANGED or ZONE_CHANGED_INDOORS events fire
						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
						RQE.API.Client.C_Timer.After(0.5, function()
							RQE.SortOnly = false
						end)
					end

					RQE:AutoSuperTrackClosestQuest()	-- Fires, after a brief delay, following the ZONE_CHANGED and ZONE_CHANGED_INDOORS event
				end
			end)
			UpdateFrame()
			RQE.CheckAndClickSeparateWaypointButtonButton()
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Clears the macro content by name.
		RQE.API.Client.C_Timer.After(0.5, function()
			if RQE.QuestIDText and RQE.QuestIDText:GetText() then  -- Check if QuestIDText exists and has text
				local extractedQuestID = RQE.DisplayedQuestID
				if not extractedQuestID or extractedQuestID == 0 then
					RQEMacro:ClearMacroContentByName("RQE Macro")
					RQE:ClearSeparateFocusFrame()
				end
			end
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
		-- Refreshes the cached mount, flight, taxi, and dragonriding state.
		RQE.API.Client.C_Timer.After(2, function()
			-- Check for Dragonriding & Capture and print the current states for debugging purposes
			if RQE.CheckForDragonMounts() then
				RQE.isDragonRiding = true
			else
				RQE.isDragonRiding = false
			end

			-- Previous Blizzard call changed 2026.09.25: local isFlying = IsFlying("player")
			local isFlying = RQE.API.Client.IsFlying("player")
			-- Previous Blizzard call changed 2026.09.25: local isMounted = IsMounted()
			local isMounted = RQE.API.Client.IsMounted()
			-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
			local OnTaxi = RQE.API.Client.UnitOnTaxi("player")

			-- Update RQE.PlayerMountStatus based on conditions
			if not RQE.isDragonRiding and isFlying and isMounted then
				RQE.PlayerMountStatus = "Flying"
			elseif RQE.isDragonRiding then
				RQE.PlayerMountStatus = "Dragonriding"
			elseif OnTaxi then
				RQE.PlayerMountStatus = "Taxi"
			elseif isMounted then
				RQE.PlayerMountStatus = "Mounted"
			else
				RQE.PlayerMountStatus = "None"
			end
		end)

		if RQE.PlayerMountStatus == "None" or RQE.PlayerMountStatus == "Mounted" then
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
				-- Previous Blizzard call changed 2026.09.25: DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: " .. tostring(event) .. " triggered. SubZone Text: " .. tostring(GetSubZoneText()), 0, 1, 1)  -- Cyan
				DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: " .. tostring(event) .. " triggered. SubZone Text: " .. tostring(RQE.API.Client.GetSubZoneText()), 0, 1, 1)  -- Cyan
			end

			-- Get the current map ID
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.0, function()  -- Delay of 1 second
				-- Prints the player's current map ID after the map update settles.
				RQE.API.Client.C_Timer.After(1.0, function()  -- Delay of 1 second
					-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map.GetBestMapForUnit("player")
					local mapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
					DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: Current Map ID: " .. tostring(mapID), 0, 1, 1)  -- Cyan
				end)
			end
		end

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			-- Previous Blizzard call changed 2026.09.25: if RQE.PlayerMountStatus ~= "Flying" and not InCombatLockdown() then
			if RQE.PlayerMountStatus ~= "Flying" and not RQE.API.Client.InCombatLockdown() then
				RQE.debugLog("Player not flying or dragonriding")
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
					RQE:CheckMemoryUsage()
					DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 0, 1, 1)
				end
			else
				RQE.debugLog("Player is flying or dragonriding")
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super-tracked quest ID found, skipping zone checks.")
			end
			return
		end

		-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when UNIT_EXITING_VEHICLE, ZONE_CHANGED or ZONE_CHANGED_INDOORS events fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
		if RQEFrame and not RQEFrame:IsMouseOver() then
			RQE.ScrollFrameToTop()
		end
		RQE.FocusScrollFrameToTop()

		-- Check to see if actively doing a Dragonriding Race and if so will skip rest of this event function
		if RQE.HasDragonraceAura() then
			return
		end

		RQE.canSortQuests = true

		-- -- Check if autoClickWaypointButton is selected in the configuration
		-- if RQE.db.profile.autoClickWaypointButton then
			-- -- Click the "W" Button is autoclick is selected and no steps or questData exist
			-- RQE.CheckAndClickWButton()
		-- end

		if event == "UNIT_EXITING_VEHICLE" then
			local unitTarget = select(3, ...)
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
				DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: UNIT_EXITING_VEHICLE triggered for " .. tostring(...) .. ".", 0, 1, 1)  -- Cyan
			end
		end

		-- Scrolls frame to top when changing to a new area
		RQE.QuestScrollFrameToTop()

		-- Clears World Quest that are Automatically Tracked when switching to a new area
		-- Previous Blizzard call changed 2026.09.25: local isFlying = IsFlying("player")
		local isFlying = RQE.API.Client.IsFlying("player")
		-- Previous Blizzard call changed 2026.09.25: local isMounted = IsMounted()
		local isMounted = RQE.API.Client.IsMounted()
		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Determine the current stepIndex
		local stepIndex = RQE.AddonSetStepIndex or 1
		local stepData = questData[stepIndex]
		if not stepData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No step data available for quest ID:", questID, "stepIndex:", stepIndex)
			end
			return
		end

		-- State tracking to prevent frequent firing
		local lastCheckedZone = ""
		local lastCheckedStepIndex = nil

		-- Check if the current step relies on CheckDBZoneChange
		local isZoneChangeCheck = false
		local isFailedZoneCheck = false

		if stepData.funct and stepData.funct == "CheckDBZoneChange" then
			isZoneChangeCheck = true
		elseif stepData.checks then
			-- Evaluate `checks` for CheckDBZoneChange
			for _, checkData in ipairs(stepData.checks) do
				if checkData.funct and checkData.funct == "CheckDBZoneChange" then
					isZoneChangeCheck = true

					-- Get the current minimap zone text
					-- Previous Blizzard call changed 2026.09.25: local currentMinimapZone = GetMinimapZoneText() or "" -- Minimap zone text
					local currentMinimapZone = RQE.API.Client.GetMinimapZoneText() or "" -- Minimap zone text
					-- Previous Blizzard call changed 2026.09.25: local currentRealZone = GetRealZoneText() or ""
					local currentRealZone = RQE.API.Client.GetRealZoneText() or ""
					currentMinimapZone = currentMinimapZone:lower() -- Normalize casing
					currentRealZone = currentRealZone:lower()

					-- Ensure `checkData.check` is a table for consistency
					local requiredZones = type(checkData.check) == "table" and checkData.check or { checkData.check }

					for _, requiredZone in ipairs(requiredZones) do
						requiredZone = requiredZone:lower() -- Normalize casing

						if checkData.logic == "NOT" then
							-- Handle NOT logic: Trigger failure if in the forbidden minimap zone
							if currentMinimapZone == requiredZone or currentRealZone == requiredZone then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("Failed zone check triggered. Current MinimapZone matches:", requiredZone)
								end
								isFailedZoneCheck = true
								break
							end
						else
							-- Handle positive logic: Match required minimap zones
							if currentMinimapZone == requiredZone or currentRealZone == requiredZone then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("Successful zone match for required MinimapZone:", requiredZone)
								end
								isFailedZoneCheck = false -- Reset failed state for positive match
								break
							end
						end
					end

					-- Stop checking further if a failed zone check has already been triggered
					if isFailedZoneCheck then
						break
					end
				end
			end
		end

		-- Zone retries also depend on subzone and minimap text changes.
		if stepData.failedfunc == "CheckDBZoneChange" and stepData.failedcheck then
			isZoneChangeCheck = true
		end
		for _, failedData in ipairs(stepData.failedchecks or {}) do
			if failedData.funct == "CheckDBZoneChange" then
				isZoneChangeCheck = true
				break
			end
		end

		-- Avoid frequent firing by checking state
		-- Previous Blizzard call changed 2026.09.25: local currentMinimapZone = GetMinimapZoneText() or ""
		local currentMinimapZone = RQE.API.Client.GetMinimapZoneText() or ""
		-- Previous Blizzard call changed 2026.09.25: local currentRealZone = GetRealZoneText() or ""
		local currentRealZone = RQE.API.Client.GetRealZoneText() or ""
		local currentZoneKey = currentMinimapZone .. "||" .. currentRealZone

		if lastCheckedZone ~= currentZoneKey or lastCheckedStepIndex ~= stepIndex then
			lastCheckedZone = currentZoneKey
			lastCheckedStepIndex = stepIndex

			-- Trigger the button click only if the failed zone matches and we are on the correct stepIndex
			if isFailedZoneCheck and stepIndex == RQE.AddonSetStepIndex then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Restores the supertracked quest's helper view after a failed zone check.
				RQE.API.Client.C_Timer.After(0.2, function()
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Failed zone check. Clicking supertracked quest button.")
					end
					RQE.ClickQuestLogIndexButton(RQE.API.GetSuperTrackedQuestID())
				end)
			end

			-- If the current step relies on CheckDBZoneChange, re-run periodic checks
			if isZoneChangeCheck then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("ZONE_CHANGED related to current stepIndex:", stepIndex, "for questID:", questID)
				end
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(1.3, function()
					if RQE.db.profile.debugLevel == "INFO+" then
						print("~~ Running RQE:StartPeriodicChecks() from ZONE_CHANGED ~~")
					end
					RQE:StartPeriodicChecks() -- Checks 'funct' for current quest in DB after ZONE_CHANGED or ZONE_CHANGED_INDOORS fires
				end)
			else
				if RQE.db.profile.debugLevel == "INFO+" then
					print("ZONE_CHANGED not related to current stepIndex:", stepIndex, "for questID:", questID)
				end
			end
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("Zone or stepIndex already checked. No further actions.")
			end
		end


		-- Previous Blizzard call changed 2026.09.25: if not IsFlying and not isMounted and not OnTaxi then
		if not RQE.API.ResolveClientAPI("IsFlying") and not isMounted and not OnTaxi then
			RQE.UntrackAutomaticWorldQuests()
		end
	end


	-- Handles the event ZONE_CHANGED_NEW_AREA
	-- Fires when the player enters a new zone
	function RQE.handleZoneNewAreaChange()
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		RQE.OkayCheckBonusQuests = true

		RQE:UpdateMapIDDisplay()
		RQE:UpdateCoordinates()
		RQE:RemoveWorldQuestsIfOutOfSubzone()	-- Removes WQ that are auto watched that are not in the current player's area

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Finds the quest zone transition.
		RQE.API.Client.C_Timer.After(0.5, function()
			if isSuperTracking then
			local questID = RQE.API.GetSuperTrackedQuestID()
				RQE.DontPrintTransitionBits = true
				RQE:FindQuestZoneTransition(questID)
				RQE.DontPrintTransitionBits = false
			end
		end)

		-- Clear hotspot choice so next read re-evaluates on the new map
		if RQE.API.IsSuperTrackingQuest() then
			local qid = RQE.API.GetSuperTrackedQuestID()
			local sidx = RQE.AddonSetStepIndex or 1

			-- Guard against missing questID
			if not qid or qid == 0 then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("Skipped ClearHotspotState: questID=0 at zone change")
				end
			else
				if RQE:DidDirectionTextChange(qid) then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Zone change → direction text changed → UpdateFrame()")
					end
					
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.05, function()
					-- Updates the frame.
					RQE.API.Client.C_Timer.After(0.05, function()
						RQE.DirectionChangedUpdateRQEFrame = true
						UpdateFrame()
					end)

					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.10, function()
					-- Queues the periodic checks.
					RQE.API.Client.C_Timer.After(0.10, function()
						local questID = RQE.API.GetSuperTrackedQuestID()
						if questID then
							RQE:QueuePeriodicChecks("ZONE_CHANGED_NEW_AREA", 0.05, questID)
						else
							RQE:StartPeriodicChecks()
						end
					end)
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("ZONE_CHANGED_NEW_AREA → no direction change → skipping UpdateFrame()")
					end
					RQE.DirectionChangedUpdateRQEFrame = false
				end

				-- Delay slightly to allow supertrack data to settle
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.3, function()
				RQE.API.Client.C_Timer.After(0.3, function()
					local questData = RQE.getQuestData(qid)
					local step = questData and questData[sidx]

					if step and step.coordinateHotspots then
						local uniqueMaps = {}
						for _, hs in ipairs(step.coordinateHotspots) do
							if hs.mapID then
								uniqueMaps[hs.mapID] = true
							elseif hs.continentID then
								--print("continentID is true at ID: " .. tostring(hs.continentID))
								uniqueMaps[hs.continentID] = true
							else
								if RQE.db.profile.debugLevel == "INFO" then
									print(string.format(
										"Warning: hotspot missing both mapID and continentID for questID=%d step=%d",
										qid or -1, sidx or -1
									))
								end
							end
						end
						local multiZone = (next(uniqueMaps, next(uniqueMaps)) ~= nil)

						if RQE.db.profile.debugLevel == "INFO+" then
							local mapsList = {}
							for mid in pairs(uniqueMaps) do
								table.insert(mapsList, tostring(mid))
							end
							print(string.format(
								"ClearHotspotState decision: questID=%d step=%d multiZone=%s maps={%s}",
								qid, sidx, tostring(multiZone), table.concat(mapsList, ",")
							))
						end

						-- true = full reset, false = light reset
						RQE.WPUtil.ClearHotspotState(qid, sidx, not multiZone)
					else
						if RQE.db.profile.debugLevel == "INFO+" then
							print(string.format(
								"ClearHotspotState fallback: questID=%d step=%d (no hotspots) -> full reset",
								qid, sidx
							))
						end
						RQE.WPUtil.ClearHotspotState(qid, sidx, true)
					end
				end)
			end
		end

		-- Optional: auto-refresh stash so tooltips/arrow update without /reload
		if RQE and RQE.GetStepCoordinates and RQE.API.IsSuperTrackingQuest() then
			local sidx = RQE.AddonSetStepIndex or 1
			local x, y, mid = RQE:GetStepCoordinates(sidx)
			if x and y and mid then
				RQE.WPxPos, RQE.WPyPos, RQE.WPmapID = x, y, mid
			end
		end

		RQE:UpdateSeparateFocusFrame()	-- Updates the Focus Frame within the RQE when ZONE_CHANGED_NEW_AREA event fires

		-- Previous Blizzard call changed 2026.09.25: local OnTaxi = UnitOnTaxi("player")
		local OnTaxi = RQE.API.Client.UnitOnTaxi("player")
		-- Previous Blizzard call changed 2026.09.25: local isResting = IsResting()
		local isResting = RQE.API.Client.IsResting()

		if not OnTaxi and not isResting then
			if not RQE.hoveringOnFrame then
				RQE.SortOnly = true
				UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when ZONE_CHANGED_NEW_AREA event fires
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
				-- Clears the temporary sort-only refresh mode.
				RQE.API.Client.C_Timer.After(0.5, function()
					RQE.SortOnly = false
				end)
			end
		end

		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super-tracked quest ID found, skipping zone checks.")
			end
			return
		end

		-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when ZONE_CHANGED_NEW_AREA event fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
		if RQEFrame and not RQEFrame:IsMouseOver() then
			RQE.ScrollFrameToTop()
		end
		RQE.FocusScrollFrameToTop()

		RQE.StopScenarioTimer()
		RQE.StartScenarioTimer()
		RQE.CheckScenarioStartTime()

		-- Check to see if actively doing a Dragonriding Race and if so will skip rest of this event function
		if RQE.HasDragonraceAura() then
			return
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.15, function()
		-- Updates the scenario frame.
		RQE.API.Client.C_Timer.After(1.15, function()
			RQE.UpdateScenarioFrame()
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
			-- Updates the scenario UI.
			RQE.API.Client.C_Timer.After(0.15, function()
				RQE.updateScenarioUI()
				UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when ZONE_CHANGED_NEW_AREA event fires
			end)
		end)

		RQE:AutoSuperTrackClosestQuest()	-- Fires with the ZONE_CHANGED_NEW_AREA event

		-- Recheck configured zone retries through StartPeriodicChecks, which evaluates
		-- the normal step condition before considering a return step.
		if RQE.db.profile.autoClickWaypointButton then
			RQE.CheckAndClickWButton()
		end
		local zoneQuestID = RQE.API.GetSuperTrackedQuestID()
		local zoneQuestData = zoneQuestID and RQE.getQuestData(zoneQuestID)
		local zoneStepIndex = tonumber(RQE.AddonSetStepIndex)
			or (RQE.LastClickedButtonRef and tonumber(RQE.LastClickedButtonRef.stepIndex))
			or 1
		local zoneStep = zoneQuestData and zoneQuestData[zoneStepIndex]
		if zoneStep then
			local hasZoneRetry = zoneStep.failedfunc == "CheckDBZoneChange" and zoneStep.failedcheck
			for _, failedData in ipairs(zoneStep.failedchecks or {}) do
				if failedData.funct == "CheckDBZoneChange" then
					hasZoneRetry = true
					break
				end
			end
			if hasZoneRetry then
				RQE:QueuePeriodicChecks("ZONE_CHANGED_NEW_AREA_FAILED_CHECK", 0.5, zoneQuestID)
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.5, function()
		-- Reports the current map and zone after a delayed zone transition.
		RQE.API.Client.C_Timer.After(1.5, function()

			-- Get the current map ID
			-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map.GetBestMapForUnit("player")
			local mapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
				-- Previous Blizzard call changed 2026.09.25: DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: Current Map ID: " .. tostring(mapID) .. " - " .. tostring(C_Map.GetMapInfo(mapID).name), 0, 1, 1)  -- Cyan
				DEFAULT_CHAT_FRAME:AddMessage("|cff00FFFFDebug: Current Map ID: " .. tostring(mapID) .. " - " .. tostring(RQE.API.Client.C_Map.GetMapInfo(mapID).name), 0, 1, 1)  -- Cyan
			end

			if RQE.db.profile.autoTrackZoneQuests then
				RQE.DisplayCurrentZoneQuests()
			end

			SortQuestsByProximity()

			AdjustRQEFrameWidths()
			AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())
		end)

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			-- Previous Blizzard call changed 2026.09.25: if not RQE.PlayerMountStatus == "Flying" and not InCombatLockdown() then
			if not RQE.PlayerMountStatus == "Flying" and not RQE.API.Client.InCombatLockdown() then
				RQE.debugLog("Player not flying or dragonriding")
				RQE:CheckMemoryUsage()
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ZoneChange then
					DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 0, 1, 1)
				end
			else
				RQE.debugLog("Player is flying or dragonriding")
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		if RQE.db and RQE.db.profile.autoTrackZoneQuests then
			-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map.GetBestMapForUnit("player")
			local mapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
			RQE.filterByZone(mapID)
		end

		-- Scrolls frame to top when changing to a new area
		RQE.QuestScrollFrameToTop()

		-- Clears World Quest that are Automatically Tracked when switching to a new area
		RQE.UntrackAutomaticWorldQuests()
	end


	-------------------------------------------------------
	-- #5l. Recipe, UI Message, Aura, Model & Spell Events
	-------------------------------------------------------

	-- Handles TRACKED_RECIPE_UPDATE event
	function RQE.handleTrackedRecipeUpdate(...)
		RQE:UpdateRecipeTrackingFrame()
	end

	-- Refresh Retail step counts on bank access or slot changes and keep existing recipe updates.
	function RQE.handleBankInventoryUpdate(frame, event, ...)
		if RQE.API.GameVersion.apiProfile == "retail" then
			RQE:QueueInventoryCountDisplayRefresh()
		end
		if event ~= "BANKFRAME_CLOSED" then
			RQE.handleRecipeMaterialUpdate(frame, event, ...)
		end
	end

	-- Function that handles when able to request another crafting order (after pressing 'Complete'?)
	function RQE.handleCraftingOrdersCanRequest()
		UpdateFrame()
		UpdateRQEQuestFrame()
	end

	-- Refresh reagent names and material counts after currency, item, or bank updates.
	function RQE.handleRecipeMaterialUpdate(_, event, itemID, success)
		if event == "GET_ITEM_INFO_RECEIVED"
			and (success == false or not RQE.recipeItemLoadRequested or not RQE.recipeItemLoadRequested[itemID]) then
			return
		end
		if RQE.recipeTrackingFrame and RQE.recipeTrackingFrame:IsShown() then
			RQE:UpdateRecipeTrackingFrame()
		end
	end


	-- Handles UI_INFO_MESSAGE event
	function RQE.handleUIInfoMessage(...)
		local event = select(2, ...)
		local messageType = select(3, ...)
		local message = select(4, ...)
		
		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" then
			print("UI_INFO_MESSAGE fired with idx " .. messageType .. ": " .. tostring(message))
		end

		if messageType ~= 308 and messageType ~= 309 and messageType ~= 310 and messageType ~= 311 and messageType ~= 312 and messageType ~= 313 and messageType ~= 314 then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("(Invalid) messageType is: " .. messageType)
				print("(Invalid) message is: " .. tostring(message))
				return
			end
		else
			if RQE.db.profile.debugLevel == "INFO+" then
				print("(Valid) messageType is: " .. messageType)
				print("(Valid) message is: " .. tostring(message))
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.3, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(0.3, function()
			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not isSuperTracking then return end

			local questID = RQE.API.GetSuperTrackedQuestID()

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.6, function()
			-- Checks the separate focus has text but RQE frame missing quest.
			RQE.API.Client.C_Timer.After(2.6, function()
				RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
			end)

			if messageType == 310 then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.5, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(1.5, function()
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Running RQE:StartPeriodicChecks() due to UI_INFO_MESSAGE idx 310: " .. tostring(message))
					end
					RQE:StartPeriodicChecks()
				end)
			end

			if messageType == 310 or messageType == 311 then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
				-- Checks the current macro contents.
				RQE.API.Client.C_Timer.After(2.5, function()
					-- print("Checking contents")

					RQE.isCheckingMacroContents = true
					local isMacroCorrect = RQE.CheckCurrentMacroContents()

					if isMacroCorrect then
						return
					end

					RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if UI_INFO_MESSAGE event fires with idx 311 or 312
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
					-- Releases the macro-content inspection guard.
					RQE.API.Client.C_Timer.After(0.2, function()
						RQE.isCheckingMacroContents = false
					end)
				end)
			end
		end)
	end


	-- Handles UNIT_AURA event
	-- Fires when a buff, debuff, status, or item bonus was gained by or faded from an entity (player, pet, NPC, or mob.)
	function RQE.handleUnitAura(_, _, unitTarget)

		if unitTarget ~= "player" then  -- Only process changes for the player
			return
		end

		-- Retail 12.1 marks UNIT_AURA's incremental payload as secret while it is
		-- delivered through an addon-tainted execution path.  Reading any of its
		-- fields, including in a debug branch, causes a secret-value error.  Decide
		-- from the local quest data instead and queue a normal re-evaluation.
		local questID = RQE.API.GetSuperTrackedQuestID()
		-- Retail's C_SuperTrack returns 0, not nil, when nothing is supertracked;
		-- return before looking up quest 0 on every player aura change.
		if not questID or questID == 0 then
			return
		end
		-- Previous code (commented out 2026.10.30): did not exit for questID 0
		-- if not questID then
		-- 	return
		-- end

		local questData = RQE.getQuestData(questID)
		if not questData then
			return
		end

		local stepIndex = tonumber(RQE.AddonSetStepIndex)
			or (RQE.LastClickedButtonRef and tonumber(RQE.LastClickedButtonRef.stepIndex))
			or tonumber(RQE.StoredStepIndex)
			or 1
		local stepData = questData[stepIndex]
		if not stepData then
			return
		end

-- Return whether a step contains a direct or grouped buff/debuff condition.
local function StepUsesAuraCheck(step)
			if step.funct == "CheckDBBuff" or step.funct == "CheckDBDebuff" then
				return true
			end

			if type(step.checks) == "table" then
				for _, checkData in ipairs(step.checks) do
					if checkData.funct == "CheckDBBuff" or checkData.funct == "CheckDBDebuff" then
						return true
					end
				end
			end

			return false
		end

		-- Detect combined amount expressions that add the live quest-objective count.
		local function AmountUsesObjective(neededAmounts)
			if type(neededAmounts) ~= "table" then
				return false
			end

			for _, rawAmount in ipairs(neededAmounts) do
				if type(rawAmount) == "string" and rawAmount:match("%+%s*objective%s*$") then
					return true
				end
			end

			return false
		end

		-- A combined buff/objective quest can briefly be on a non-aura step while
		-- Blizzard finishes removing a consumed stack.  Keep that recheck active
		-- for the whole quest, without reading the secret update payload.
		local function QuestUsesCombinedBuffObjective()
			for _, questStep in ipairs(questData) do
				if questStep.funct == "CheckDBBuff" and AmountUsesObjective(questStep.neededAmt) then
					return true
				end

				if type(questStep.checks) == "table" then
					for _, checkData in ipairs(questStep.checks) do
						if checkData.funct == "CheckDBBuff" and AmountUsesObjective(checkData.neededAmt) then
							return true
						end
					end
				end
			end

			return false
		end

		if StepUsesAuraCheck(stepData) or QuestUsesCombinedBuffObjective() then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("UNIT_AURA - Queuing aura-dependent quest check:", "questID:", questID, "stepIndex:", stepIndex)
			end

			-- QueuePeriodicChecks coalesces high-frequency raid aura events and lets
			-- Blizzard finish updating the authoritative aura data first.
			RQE:QueuePeriodicChecks("UNIT_AURA", 0.20, questID)
		end

		return
	end


	-- Function to handle the UNIT_MODEL_CHANGED event
	function RQE.handleUnitModelChange(...)
		local event = select(2, ...)
		local unitTarget = select(3, ...)

		if unitTarget ~= "player" then return end
		
		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Get the currently super-tracked quest
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No super tracked quest ID found, skipping aura checks.")
			end
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No quest data available for quest ID:", questID)
			end
			return
		end

		-- Determine the current stepIndex
		local stepIndex = RQE.AddonSetStepIndex or 1
		local stepData = questData[stepIndex]
		if not stepData then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("No step data available for quest ID:", questID, "stepIndex:", stepIndex)
			end
			return
		end

		-- Check if CheckDBBuff or CheckDBDebuff exists anywhere in the supertracked quest's data
		local function hasCheckDBBuffDebuff(data)
			for _, step in ipairs(data) do
				-- Check `check` field
				if stepData.funct and (stepData.funct == "CheckDBBuff" or stepData.funct == "CheckDBDebuff") then
					return true
				end

				-- Check `checks` field
				if step.checks then
					for _, checkData in ipairs(step.checks) do
						if checkData.funct and (checkData.funct == "CheckDBBuff" or checkData.funct == "CheckDBDebuff") then
							return true
						end
					end
				end
			end
			return false
		end

		local isBuffOrDebuffCheck = hasCheckDBBuffDebuff(questData)

		-- If the current step is tied to buff or debuff checks, re-run periodic checks
		if isBuffOrDebuffCheck then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("UNIT_MODEL_CHANGED related to current stepIndex:", stepIndex, "for questID:", questID)
			end
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Selects the matching quest-log row in the RQE helper.
			RQE.API.Client.C_Timer.After(0.2, function()
				if RQE.db.profile.debugLevel == "INFO+" then
					print("~~ Running RQE:StartPeriodicChecks() from UNIT_MODEL_CHANGED ~~")
				end
				RQE.ClickQuestLogIndexButton(RQE.API.GetSuperTrackedQuestID())
				if questID then
					RQE:QueuePeriodicChecks("UNIT_MODEL_CHANGED", 0.5, questID)
				else
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
					-- Starts the periodic checks.
					RQE.API.Client.C_Timer.After(0.5, function()
						RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after UNIT_MODEL_CHANGED fires
					end)
				end
			end)
		end
	end


	-- Handles UNIT_SPELLCAST_SUCCEEDED event
	function RQE.handleUnitSpellCastSucceeded(...)
		local event = select(2, ...)
		local unitTarget = select(3, ...)
		local castGUID = select(4, ...)
		local spellID = select(5, ...)
		local castBarID = select(6, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Only process successful spells cast by the player.
		if unitTarget ~= "player" then
			return
		end

		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID or questID <= 0 then
			return
		end

		local questData = RQE.getQuestData(questID)
		if not questData then
			return
		end

		local stepIndex =
			tonumber(RQE.AddonSetStepIndex)
			or (RQE.LastClickedButtonRef and tonumber(RQE.LastClickedButtonRef.stepIndex))
			or tonumber(RQE.StoredStepIndex)
			or 1

		local stepData = questData[stepIndex]
		if not stepData then
			return
		end

		local usesAuraCheck =
			stepData.funct == "CheckDBBuff"
			or stepData.funct == "CheckDBDebuff"

		if not usesAuraCheck and type(stepData.checks) == "table" then
			for _, checkData in ipairs(stepData.checks) do
				if checkData.funct == "CheckDBBuff"
					or checkData.funct == "CheckDBDebuff"
				then
					usesAuraCheck = true
					break
				end
			end
		end

		-- The current step does not depend on a player buff or debuff.
		if not usesAuraCheck then
			return
		end

		if RQE.db.profile.debugLevel == "INFO+" then
			print(
				"UNIT_SPELLCAST_SUCCEEDED - Queuing aura checks:",
				"questID:", questID,
				"stepIndex:", stepIndex,
				"spellID:", spellID
			)
		end

		-- Allow the aura stack data time to update after the successful cast.
		-- QueuePeriodicChecks also combines duplicate spellcast events.
		RQE:QueuePeriodicChecks("UNIT_SPELLCAST_SUCCEEDED", 0.4, questID)
	end


	-------------------------------------------------------
	-- #5m. Unit Quest Log, Scenario UI & Quest Status Events
	-------------------------------------------------------

	-- Handles UNIT_QUEST_LOG_CHANGED event
	-- Fired whenever the quest log changes and also seems to fire with progress quests. (Frequently, but not as frequently as QUEST_LOG_UPDATE) 
	function RQE.handleUnitQuestLogChange(...)
		local event = select(2, ...)
		local unitTarget = select(3, ...)

		RQE.UnitQuestLogChangedFired = true

		-- Task quests can change state without firing PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED.
		-- Coalesce the frequent log-change events into one Task Quests refresh.
		if unitTarget == "player" and not RQE.TaskQuestRefreshScheduled then
			RQE.TaskQuestRefreshScheduled = true
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
			-- Updates the RQE task quest frame.
			RQE.API.Client.C_Timer.After(0.15, function()
				RQE.TaskQuestRefreshScheduled = false
				if UpdateRQETaskQuestFrame then
					UpdateRQETaskQuestFrame()
				end
			end)
		end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- A cached task row remains visible only while IsOnQuest is true.
		if unitTarget == "player" then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Updates the RQE world quest frame.
			RQE.API.Client.C_Timer.After(0.1, function()
				if UpdateRQEWorldQuestFrame then
					UpdateRQEWorldQuestFrame()
				end
			end)
		end

		-----------------------------------------
		-- CONDITIONAL BLOCK: Only if player + quest
		-----------------------------------------
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then return end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.5, function()
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		-- Previous Blizzard call changed 2026.09.25: if unitTarget == "player" and questID and not UnitOnTaxi("player") and RQE.db.profile.autoClickWaypointButton then
		if unitTarget == "player" and questID and not RQE.API.Client.UnitOnTaxi("player") and RQE.db.profile.autoClickWaypointButton then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
			-- Activates the current quest step's waypoint button when available.
			RQE.API.Client.C_Timer.After(0.25, function()

				-- Auto-click W button if needed
				RQE.CheckAndClickWButton()

				-- Prevent redundant handling
				if RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded then return end
				if RQE.QuestRemoved then return end

				-- -----------------------------------------
				-- -- NEW: Only run StartPeriodicChecks if objectives changed
				-- -----------------------------------------

				if RQE:DidObjectivesChange(questID) then
					RQE.StartPerioFromUnitQuestLogChanged = true

					if questID then
						if RQE.db.profile.debugLevel == "INFO+" then
							print("Running RQE:StartPeriodicChecks() due to changes detected")
						end

						RQE:QueuePeriodicChecks("UNIT_QUEST_LOG_CHANGED", 0.25, questID)
						RQE.PeriodicIsFiring = true
					else
						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
						-- Starts the periodic checks.
						RQE.API.Client.C_Timer.After(0.25, function()
							if RQE.db.profile.debugLevel == "INFO+" then
								print("Running RQE:StartPeriodicChecks() due to changes detected")
							end

							RQE:StartPeriodicChecks()
							RQE.PeriodicIsFiring = true
						end)
					end

					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
					-- Releases the quest-log-change periodic-check guard.
					RQE.API.Client.C_Timer.After(3, function()
						RQE.StartPerioFromUnitQuestLogChanged = false
					end)
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("UQLC: No objective progress change → NOT running StartPeriodicChecks()")
					end
				end

				-- Delayed retry for objective-based steps, such as profession crafting objectives
				if CurrentStepUsesObjectiveStatus(questID) then
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.75, function()
					-- Queues the periodic checks.
					RQE.API.Client.C_Timer.After(0.75, function()
						if RQE.API.GetSuperTrackedQuestID() == questID then	
							if RQE.db.profile.debugLevel == "INFO+" then
								print("Running delayed objective-status recheck for questID:", questID)
							end

							RQE:QueuePeriodicChecks("DELAYED_OBJECTIVE_STATUS_RECHECK",	0.05, questID)
						end
					end)
				end

				-----------------------------------------
				-- Maintain existing waypoint button refresh logic
				-----------------------------------------
				RQE.currentSuperTrackedQuestID = questID

				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Clicks the current step's waypoint button after periodic checks finish.
				RQE.API.Client.C_Timer.After(0.2, function()
					if RQE.WaypointButtons and RQE.AddonSetStepIndex then
						if RQE.PeriodicIsFiring then
							local btn = RQE.WaypointButtons[RQE.AddonSetStepIndex]
							if btn then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("Clicking RQE.WaypointButtons[RQE.AddonSetStepIndex] due to changes detected")
								end
								btn:Click()
							else
								if RQE.db.profile.debugLevel == "INFO+" then
									print("UQLC: Missing button for AddonSetStepIndex")
								end
							end
							RQE.PeriodicIsFiring = false
						end
					end
				end)
			end)
		end

		-----------------------------------------
		-- ALWAYS RUN: Achievements frame refresh
		-----------------------------------------
		if RQE.AchievementsFrame:IsShown() then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function()
			-- Reclassifies the selected quest unless the quest-log handler already did so.
			RQE.API.Client.C_Timer.After(2, function()
				if not RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Running RQE:QuestType()")
					end
					RQE:QuestType()
				end
			end)
		end

		-----------------------------------------
		-- ALWAYS RUN: UpdateQuestFrame refresh
		-----------------------------------------
		-- One shared, debounced rebuild runs after the last event in the burst
		if RQE.db.profile.debugLevel == "INFO+" then
			print("Requesting UpdateRQEQuestFrame")
		end
		RQE:RequestQuestTrackerRefresh()
		-- Previous code (commented out 2026.10.30): scheduled its own rebuild 0.45 seconds after every event
		-- -- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.45, function()
		-- RQE.API.Client.C_Timer.After(0.45, function()
		-- 	if RQE.db.profile.debugLevel == "INFO+" then
		-- 		print("Running UpdateRQEQuestFrame")
		-- 	end
		-- 	UpdateRQEQuestFrame()
		-- end)
	end


	-- Function that handles the Scenario UI Updates coming from SCENARIO_CRITERA_UPDATE
	function RQE.updateScenarioCriteriaUI()
		-- If we're in combat, defer the update
		-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
		if RQE.API.Client.InCombatLockdown() then
			RQE.deferredScenarioCriteriaUpdate = true
			return
		end
		if RQE.IsScenarioCardTestEnabled and RQE:IsScenarioCardTestEnabled() then
			RQE.UpdateScenarioFrame()
			return
		end

		-- Check to see if player in scenario, if not it will end
		-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
		if not RQE.API.Client.C_Scenario.IsInScenario() then
			if RQE.ScenarioChildFrame:IsVisible() then
				RQE.ScenarioChildFrame:Hide()
			end

			if RQE.ScenarioChildFrame.timerFrame and RQE.ScenarioChildFrame.timerFrame:IsVisible() then
				-- RQE.StopTimer()
			end

			RQE.UpdateCampaignFrameAnchor()
			return
		end

		-- Get the current scenario information
		-- Previous Blizzard call changed 2026.09.25: local scenarioName, currentStage, numStages, flags, hasBonusStep, isBonusStepComplete, completed = C_Scenario.GetInfo()
		local scenarioName, currentStage, numStages, flags, hasBonusStep, isBonusStepComplete, completed = RQE.API.Client.C_Scenario.GetInfo()

		-- Check if the scenario has been marked as completed
		if completed then
			-- If the scenario is complete, avoid further updates or handle differently
			if RQE.ScenarioChildFrame:IsVisible() then
				RQE.ScenarioChildFrame:Hide()
			end

			if RQE.ScenarioChildFrame.timerFrame and RQE.ScenarioChildFrame.timerFrame:IsVisible() then
				-- RQE.StopTimer()
			end

			RQE.UpdateCampaignFrameAnchor()
			return
		end

		-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then
		if RQE.API.Client.C_Scenario.IsInScenario() then
			if not RQE.ScenarioChildFrame:IsVisible() then
				RQE.ScenarioChildFrame:Show()
			end
			RQE.InitializeScenarioFrame()
			RQE.UpdateScenarioFrame()
			RQE.QuestScrollFrameToTop()  -- Moves ScrollFrame of RQEQuestFrame to top
		else
			RQE.ScenarioChildFrame:Hide()
		end

		UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when SCENARIO_CRITERA_UPDATE event fires
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ScenarioCriteriaUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("updateScenarioCriteriaUI: Called UpdateRQEQuestFrame (1431).", 1, 0.75, 0.79)		-- Pink
		end
		RQE.UpdateCampaignFrameAnchor()

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()
		RQE:UpdateRQEQuestFrameVisibility()

		RQE.scenarioCriteriaUpdate = false	-- Flag that denotes if the event that was run prior to this was SCENARIO_CRITERIA_UPDATE
	end


	-- Function that handles the Scenario UI Updates
	function RQE.updateScenarioUI()
		local mythicMode = RQE.db.profile.mythicScenarioMode
		if RQE.IsScenarioCardTestEnabled and RQE:IsScenarioCardTestEnabled() then
			if RQE.API.Client.InCombatLockdown() then return end
			RQE.UpdateScenarioFrame()
			UpdateRQEQuestFrame()
			RQE.UpdateCampaignFrameAnchor()
			RQE:UpdateRQEQuestFrameVisibility()
			return
		end

		if not mythicMode then
			-- If we're in combat, defer the update
			-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then
			if RQE.API.Client.InCombatLockdown() then
				RQE.deferredScenarioUpdate = true  -- Set a flag to update after combat
				return
			end

			-- RQE.SetScenarioChildFrameHeight()	-- Updates the height of the scenario child frame based on the number of criteria called (called separately but might localize here)

			-- Check to see if player in scenario, if not it will end
			-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
			if not RQE.API.Client.C_Scenario.IsInScenario() then
				if RQE.ScenarioChildFrame:IsVisible() then
					RQE.ScenarioChildFrame:Hide()
				end

				if RQE.ScenarioChildFrame.timerFrame and RQE.ScenarioChildFrame.timerFrame:IsVisible() then
					-- RQE.StopTimer()
				end

				return
			end

			-- Get the current scenario information
			-- Previous Blizzard call changed 2026.09.25: local scenarioName, currentStage, numStages, flags, hasBonusStep, isBonusStepComplete, completed = C_Scenario.GetInfo()
			local scenarioName, currentStage, numStages, flags, hasBonusStep, isBonusStepComplete, completed = RQE.API.Client.C_Scenario.GetInfo()

			-- Check if the scenario has been marked as completed
			if completed then
				-- If the scenario is complete, avoid further updates or handle differently
				if RQE.ScenarioChildFrame:IsVisible() then
					RQE.ScenarioChildFrame:Hide()
				end

				if RQE.ScenarioChildFrame.timerFrame and RQE.ScenarioChildFrame.timerFrame:IsVisible() then
					--print("Hiding Timer that is visible")
					-- RQE.StopTimer()
				end

				RQE.UpdateCampaignFrameAnchor()
				UpdateRQEQuestFrame()
				return
			end

			-- Previous Blizzard call changed 2026.09.25: if C_Scenario.IsInScenario() then
			if RQE.API.Client.C_Scenario.IsInScenario() then
				if not RQE.ScenarioChildFrame:IsVisible() then
					RQE.ScenarioChildFrame:Show()
				end
				RQE.InitializeScenarioFrame()
				RQE.UpdateScenarioFrame()
				RQE.StartScenarioTimer()
				RQE.CheckScenarioStartTime()
				RQE.QuestScrollFrameToTop()  -- Moves ScrollFrame of RQEQuestFrame to top
			else
				RQE.ScenarioChildFrame:Hide()
			end

			UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when Scenario Frame update fires (possible duplicate)

			if RQE.db.profile.debugLevel == "INFO+" or (RQE.db.profile.ScenarioCriteriaUpdate or RQE.db.profile.ScenarioCompleted or RQE.db.profile.ScenarioUpdate) then
				DEFAULT_CHAT_FRAME:AddMessage("updateScenarioUI: Called UpdateRQEQuestFrame (1521).", 1, 0.75, 0.79)		-- Pink
			end

			RQE.UpdateCampaignFrameAnchor()

			AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

			-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
			RQE:UpdateRQEQuestFrameVisibility()
		end

		AdjustRQEFrameWidths()
		RQE:UpdateRQEFrameVisibility()
	end


	-- Handles UPDATE_INSTANCE_INFO Event
	-- Fired when data from RequestRaidInfo is available and also when player uses portals
	function RQE.handleInstanceInfoUpdate()
		-- Clicks the button to trigger a waypoint creation shortly after login of the current supertracked quest
		-- Previous Blizzard call changed 2026.09.25: if not C_Scenario.IsInScenario() then
		if not RQE.API.Client.C_Scenario.IsInScenario() then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.15, function()
			-- Activates the current quest step's waypoint button when available.
			RQE.API.Client.C_Timer.After(1.15, function()
				RQE.CheckAndClickWButton()
			end)
		end

		RQE:UpdateMapIDDisplay()
		RQE:UpdateCoordinates()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Updates the tracker visibility.
		RQE.API.Client.C_Timer.After(0.5, function()
			RQE:UpdateTrackerVisibility()
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.2, function()
		-- Updates the scenario frame.
		RQE.API.Client.C_Timer.After(1.2, function()
			RQE.UpdateScenarioFrame()
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
			-- Updates the scenario UI.
			RQE.API.Client.C_Timer.After(0.15, function()
				RQE.updateScenarioUI()
				UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when UPDATE_INSTANCE_INFO event fires
			end)
		end)

		RQE.UpdateCampaignFrameAnchor()

		if not RQE.UpdateInstanceInfoOkay then
			return
		end

		-- Updates the achievement list for criteria of tracked achievements
		RQE.UpdateTrackedAchievementList()

		-- Tier Three Importance: UPDATE_INSTANCE_INFO event
		if RQE.db.profile.autoClickWaypointButton then
			local questID = RQE.API.GetSuperTrackedQuestID()

			-- Only run if we HAVE a supertracked quest
			if questID then

				-- Only run periodic checks if objectives actually changed
				if RQE:DidObjectivesChange(questID) then

					RQE.StartPerioFromInstanceInfoUpdate = true

					RQE:QueuePeriodicChecks("UPDATE_INSTANCE_INFO", 0.15, questID)
					if RQE.db.profile.debugLevel == "INFO+" then
						print("UPDATE_INSTANCE_INFO: Objective change → StartPeriodicChecks()")
					end
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
					-- Releases the instance-update periodic-check guard.
					RQE.API.Client.C_Timer.After(3, function()
						RQE.StartPerioFromInstanceInfoUpdate = false
					end)

				elseif RQE.db.profile.debugLevel == "INFO+" then
					print("UPDATE_INSTANCE_INFO: No objective change → skipping StartPeriodicChecks()")
				end
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
		-- Checks the current macro contents.
		RQE.API.Client.C_Timer.After(0.1, function()
			RQE.isCheckingMacroContents = true
			local isMacroCorrect = RQE.CheckCurrentMacroContents()

			if isMacroCorrect then
				return
			end

			RQEMacro:CreateMacroForCurrentStep()	-- Checks for macro status if UPDATE_INSTANCE_INFO event fires
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
			-- Releases the macro-content inspection guard.
			RQE.API.Client.C_Timer.After(0.2, function()
				RQE.isCheckingMacroContents = false
			end)
		end)

		-- Update RQEFrame and Refresh Quest Tracker
		UpdateFrame()
		RQE:QuestType()

		RQE.UpdateInstanceInfoOkay = false
	end


	-- Handles QUEST_LOG_UPDATE, QUEST_POI_UPDATE and TASK_PROGRESS_UPDATE events
	-- Fires when the quest log updates, or whenever Quest POIs change (For example after accepting an quest)
	function RQE.handleQuestStatusUpdate()
		-- Re-evaluate Auto-Track Zone Quests after quest progress settles.  The
		-- helper coalesces this high-frequency event and ignores no-op memberships.
		if RQE.QueueAutoTrackZoneQuestRefresh then
			RQE:QueueAutoTrackZoneQuestRefresh()
		end

		RQE:QueueSeparateFocusRefresh() -- Combine quest-log/POI/progress bursts into one focus rebuild.

		-- Resets the flag that prevents UNIT_QUEST_LOG_CHANGED from firing immediately following QUEST_WATCH_UPDATE
		if RQE.QuestWatchFiringNoUnitQuestLogUpdateNeeded then
			RQE.QuestWatchFiringNoUnitQuestLogUpdateNeeded = false
		end

		-- Resets the flag that prevents UNIT_QUEST_LOG_CHANGED from firing immediately following SUPER_TRACKING_CHANGED
		if RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded then
			RQE.SuperTrackingHandlingUnitQuestLogUpdateNotNeeded = false
		end

		-- Restore Automatic World Quests that have been saved to their table
		if RQE.ReadyToRestoreAutoWorldQuests then
			RQE:RestoreSavedAutomaticWorldQuestWatches()
			RQE.ReadyToRestoreAutoWorldQuests = false
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		RQE.currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestStatusUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest Status Update Triggered. SuperTracking: " .. tostring(isSuperTracking) .. ", Super Tracked QuestID: " .. tostring(RQE.currentSuperTrackedQuestID), 0, 1, 0)  -- Bright Green
		end

		local extractedQuestID
		if RQE.QuestIDText and RQE.QuestIDText:GetText() then
			extractedQuestID = RQE.DisplayedQuestID
		end

		-- Determine questID, questInfo, StepsText, CoordsText and MapIDs based on various fallbacks
		local questID = RQE.searchedQuestID or extractedQuestID or RQE.API.GetSuperTrackedQuestID()
		local questInfo = RQE.getQuestData(questID)
		local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)

		-- Skip the delayed main-frame refresh only while on a taxi. The previous
		-- condition was always true because the mount states are mutually exclusive.
		-- Read the live state: PlayerMountStatus can remain "Taxi" after landing.
		if not RQE.API.Client.UnitOnTaxi("player") then
		-- Previous code (commented out 2026.10.30): always true, so the refresh never skipped a taxi ride
		-- if RQE.PlayerMountStatus == "Flying" or RQE.PlayerMountStatus ~= "Taxi" or RQE.PlayerMountStatus ~= "Dragonriding" then
			-- Each QUEST_LOG_UPDATE restarts one shared timer, so the main-frame refresh
			-- runs once, 0.7 seconds after the last event, using that event's quest data.
			-- A burst that never pauses still refreshes within 2 seconds.
			local now = RQE.API.Client.GetTime()
			RQE.QuestStatusUpdateFirstAt = RQE.QuestStatusUpdateFirstAt or now
			if RQE.QuestStatusUpdateTimer then RQE.QuestStatusUpdateTimer:Cancel() end
			local refreshDelay = math.min(0.7, math.max(0, RQE.QuestStatusUpdateFirstAt + 2 - now))
			-- Selects the appropriate quest for automatic supertracking.
			RQE.QuestStatusUpdateTimer = RQE.API.Client.C_Timer.NewTimer(refreshDelay, function()
				RQE.QuestStatusUpdateTimer, RQE.QuestStatusUpdateFirstAt = nil, nil
			-- Previous code (commented out 2026.10.30): every event scheduled its own refresh 0.7 seconds later
			-- -- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.7, function()
			-- RQE.API.Client.C_Timer.After(0.7, function()
				if questID then
					if RQE.ManualSuperTrack and questID ~= RQE.ManualSuperTrackedQuestID then
						RQE:AutoSetSuperTrackedQuestID(RQE.ManualSuperTrackedQuestID)
						RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_LOG_UPDATE, QUEST_POI_UPDATE and TASK_PROGRESS_UPDATE event fires
						RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_LOG_UPDATE, QUEST_POI_UPDATE and TASK_PROGRESS_UPDATE events fire
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestStatusUpdate then
							DEFAULT_CHAT_FRAME:AddMessage("Debug: Manual Super Tracking set for QuestID: " .. tostring(RQE.ManualSuperTrackedQuestID), 0, 1, 0)  -- Bright Green
						end
					end

					-- -- Debug messages for the above variables
					-- if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestStatusUpdate then
						-- DEFAULT_CHAT_FRAME:AddMessage("Debug: QuestInfo: " .. (questInfo and "Found" or "Not Found"), 0, 1, 0)  -- Bright Green
						-- DEFAULT_CHAT_FRAME:AddMessage("Debug: StepsText: " .. tostring(StepsText), 0, 1, 0)  -- Bright Green, assuming StepsText is properly defined
						-- DEFAULT_CHAT_FRAME:AddMessage("Debug: CoordsText: " .. tostring(CoordsText), 0, 1, 0)  -- Bright Green, assuming CoordsText is properly defined
						-- DEFAULT_CHAT_FRAME:AddMessage("Debug: MapIDs: " .. tostring(MapIDs), 0, 1, 0)  -- Bright Green, assuming MapIDs is properly defined
					-- end

					-- Check if the current super-tracked quest is one we're interested in
					if RQE.searchedQuestID and questID == RQE.searchedQuestID then
						-- The super-tracked quest is the one we've set via search; proceed normally
						questInfo = RQE.getQuestData(questID)
						StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)  -- Adjust based on actual implementation
					elseif not RQE.searchedQuestID then
						-- No specific searched quest; proceed with default logic
						questInfo = RQE.getQuestData(questID)
						StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)  -- Adjust based on actual implementation
					else
						-- The super-tracked quest is not what we set; avoid changing focus
						RQE:CheckAndRefreshSeparateFocusFrame()

						-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.7, function()
						-- Checks the separate focus has text but RQE frame missing quest.
						RQE.API.Client.C_Timer.After(1.7, function()
							if RQE.db.profile.debugLevel == "INFO+" then
								print("~~ RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest() fired within QUEST_LOG_UPDATE #1 event function")
							end
							RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
						end)
						return  -- Optionally, you could revert the super-tracked quest here
					end

					if not RQE.QuestLinesCached then
						RQE.RequestAndCacheQuestLines()
						RQE.QuestLinesCached = true -- Set a flag so we don't re-cache unnecessarily
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestStatusUpdate then
							DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest Lines Cached", 0, 1, 0)  -- Bright Green
						end
					end
				end

				-- Absolutely essential that this be listed exactly this way!
				UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs)
			end)
		end

		-- Checks to make sure that the SeparateFocusFrame contains information when it should
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.35, function()
		RQE.API.Client.C_Timer.After(1.35, function()
			RQE:CheckAndRefreshSeparateFocusFrame()
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.7, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(1.7, function()
			if RQE.db.profile.debugLevel == "INFO+" then
				print("~~ RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest() fired within QUEST_LOG_UPDATE #2 event function")
			end
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestStatusUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("handleQuestStatusUpdate: Called UpdateRQEQuestFrame (1686).", 1, 0.75, 0.79)		-- Pink
		end
	end


	-------------------------------------------------------
	-- #5n. Quest Reward, Criteria, Loot & Quest-Line Events
	-------------------------------------------------------

	-- Handling QUEST_CURRENCY_LOOT_RECEIVED event
	function RQE.handleQuestCurrencyLootReceived(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local currencyId = select(4, ...)
		local quantity = select(5, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Clear the raid marker from the current target
		-- Previous Blizzard call changed 2026.09.25: if UnitExists("target") then
		if RQE.API.Client.UnitExists("target") then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
			-- Clears the target when the currency-loot quest is no longer relevant.
			RQE.API.Client.C_Timer.After(1, function()
				if questID and not RQE:IsQuestRelevant(questID) then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Clearing target following QUEST_CURRENCY_LOOT_RECEIVED event")
					end
					-- SetRaidTarget("target", 0)	-- REMOVED AS A RESULT OF PROTECTED CODE FOLLOWING PATCH 12.0
					-- RemoveRaidTargets()	-- BEING REMOVED ENTIRELY in PATCH 12.0
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("NOT Clearing target following QUEST_CURRENCY_LOOT_RECEIVED event")
					end
				end
			end)
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestCurrencyLootReceived then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: QUEST_CURRENCY_LOOT_RECEIVED for questID: " .. tostring(questID) .. ", CurrencyID: " .. tostring(currencyId) .. ", Quantity: " .. tostring(quantity), 0, 1, 0)  -- Bright Green
		end

		RQE.QuestScrollFrameToTop()
	end


	-- Handling QUEST_LOG_CRITERIA_UPDATE event
	function RQE.handleQuestLogCriteriaUpdate(...)
		local questID = select(4, ...)
		local specificTreeID = select(5, ...)
		local description = select(6, ...)
		local numFulfilled = select(7, ...)
		local numRequired = select(8, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if isSuperTracking or RQE.isSuperTracking then
			local superQuestID = RQE.API.GetSuperTrackedQuestID()
			if superQuestID == questID then
				if numFulfilled ~= 0 or 1 then
					print("RQE.GreaterThanOneProgress is true")
					RQE.GreaterThanOneProgress = true
				else
					print("RQE.GreaterThanOneProgress is false")
					RQE.GreaterThanOneProgress = false
				end
			end
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.1, function()
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestLogCriteriaUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: QUEST_LOG_CRITERIA_UPDATE for questID: " .. tostring(questID) .. ", SpecificTreeID: " .. tostring(specificTreeID) .. ", Description: " .. description .. ", Fulfilled: " .. tostring(numFulfilled) .. ", Required: " .. tostring(numRequired), 0, 1, 0)  -- Bright Green
		end

		-- Saving event specific information before calling the status update function
		RQE.latestEventInfo = {
			eventType = "QUEST_LOG_CRITERIA_UPDATE",
			questID = questID,
			specificTreeID = specificTreeID,
			description = description,
			numFulfilled = numFulfilled,
			numRequired = numRequired
		}
	end


	-- Handling QUEST_LOOT_RECEIVED event
	-- Fires when player receives loot from quest turn in (Runs once per quest loot received)
	function RQE.handleQuestLootReceived(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local itemLink = select(4, ...)
		local quantity = select(5, ...)

		-- Clear the raid marker from the current target
		-- Previous Blizzard call changed 2026.09.25: if UnitExists("target") then
		if RQE.API.Client.UnitExists("target") then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
			-- Clears the target when the currency-loot quest is no longer relevant.
			RQE.API.Client.C_Timer.After(1, function()
				if questID and not RQE:IsQuestRelevant(questID) then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Clearing target following QUEST_CURRENCY_LOOT_RECEIVED event")
					end
					-- SetRaidTarget("target", 0)	-- possible complications in 12.0
					-- RemoveRaidTargets()	-- BEING REMOVED ENTIRELY in PATCH 12.0
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("NOT Clearing target following QUEST_CURRENCY_LOOT_RECEIVED event")
					end
				end
			end)
		end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end
	end


	-- Handling QUESTLINE_UPDATE event
	function RQE.handleQuestlineUpdate(...)
		-- Extracting the third argument as 'requestRequired'
		local event = select(2, ...)
		local requestRequired = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestlineUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: QUESTLINE_UPDATE, Request Required: " .. tostring(requestRequired), 0, 1, 0)  -- Bright Green
		end

		-- Saving event specific information before calling the status update function
		RQE.latestEventInfo = {
			eventType = "QUESTLINE_UPDATE",
			requestRequired = requestRequired
		}
	end

	-------------------------------------------------------
	-- #5o. Quest Completion, Scene & Removal Events
	-------------------------------------------------------

	-- Handling QUEST_COMPLETE event
	-- Fired after the player hits the "Continue" button in the quest-information page, before the "Complete Quest" button. In other words, it fires when you are given the option to complete a quest, but just before you actually complete the quest. 
	function RQE.handleQuestComplete()
		-- print("~~~ Running Event Function: RQE.handleQuestComplete() ~~~")

		-- Reset Flag for printing schematics when quest accepted
		RQE.alreadyPrintedSchematics = false

		if RQE.ReEnableRQEFrames then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
			-- Toggles the both framesfrom LDB.
			RQE.API.Client.C_Timer.After(2.5, function()
				RQE.ToggleBothFramesfromLDB()
			end)
			RQE.ReEnableRQEFrames = false
		end

		RQE.API.AutoComplete(true)

		local extractedQuestID

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()

		if RQE.QuestIDText and RQE.QuestIDText:GetText() then
			extractedQuestID = RQE.DisplayedQuestID
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestComplete then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest completion process concluded for Extracted QuestID: " .. tostring(extractedQuestID), 0, 0.75, 0.75)
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest completion process concluded for SuperTracked QuestID: " .. tostring(RQE.currentSuperTrackedQuestID), 0, 0.75, 0.75)
			end
		end

		-- Determine questID based on various fallbacks
		local questID = RQE.searchedQuestID or extractedQuestID or RQE.API.GetSuperTrackedQuestID()
		local questInfo = RQE.getQuestData(questID)
		local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestComplete then
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest completion process started for questID: " .. tostring(questID), 0, 0.75, 0.75)  -- Blue-green color
		end

		-- Reset manually tracked quests
		if RQE.ManuallyTrackedQuests then
			for questID in pairs(RQE.ManuallyTrackedQuests) do
				RQE.ManuallyTrackedQuests[questID] = nil
			end
		end

		RQE:QuestComplete(questID)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.1, function()
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		-- Update RQEFrame and Refresh Quest Tracker
		UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs) -- was commented out for unknown reason
		RQE:QuestType()

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestComplete then
			DEFAULT_CHAT_FRAME:AddMessage("QAC 04 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		RQE:UpdateRQEQuestFrameVisibility()
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestComplete then
			DEFAULT_CHAT_FRAME:AddMessage("QAC 05 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
			DEFAULT_CHAT_FRAME:AddMessage("Debug: Quest completion process concluded for questID: " .. tostring(questID), 0, 0.75, 0.75)
		end

		RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_COMPLETE event fires
		RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_COMPLETE event fires

		-- Tier Four Importance: QUEST_COMPLETE event
		if RQE.db.profile.autoClickWaypointButton then
			RQE.StartPerioFromQuestComplete = true
			if questID then
				RQE:QueuePeriodicChecks("QUEST_COMPLETE", 1.3, questID)
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
				-- Releases the quest-completion periodic-check guard.
				RQE.API.Client.C_Timer.After(3, function()
					RQE.StartPerioFromQuestComplete = false
				end)
			else
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.3, function()
				-- Starts the periodic checks.
				RQE.API.Client.C_Timer.After(1.3, function()
					RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after QUEST_COMPLETE fires
					-- Previous Blizzard call changed 2026.09.25: C_Timer.After(3, function()
					-- Releases the quest-completion periodic-check guard.
					RQE.API.Client.C_Timer.After(3, function()
						RQE.StartPerioFromQuestComplete = false
					end)
				end)
			end
		end
	end


	-- Handling QUEST_AUTOCOMPLETE events
	-- Fires when a quest that can be auto-completed is completed
	function RQE.handleQuestAutoComplete(...)
			-- Extracting elements
		local event = select(2, ...)
		local questID = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Pop the dialog immediately if eligible
		if questID and RQE:ShowAutoCompleteDialog(questID) then
			if RQE.db.profile.debugLevel == "INFO" then --and RQE.db.profile.QuestAutocomplete then
				print(("QAC: ShowQuestComplete -> %d"):format(questID))
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAutocomplete then
			DEFAULT_CHAT_FRAME:AddMessage("QAC 03 Debug: Quest completion process started for questID: " .. tostring(questID), 0, 0.75, 0.75)  -- Blue-green color
		end

		-- Reset manually tracked quests
		if RQE.ManuallyTrackedQuests then
			for questID in pairs(RQE.ManuallyTrackedQuests) do
				RQE.ManuallyTrackedQuests[questID] = nil
			end
		end

		RQE:QuestComplete(questID)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.1, function()
			if RQE.db.profile.debugLevel == "INFO" then
			end
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		-- Update RQEFrame and Refresh Quest Tracker
		UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs)
		RQE:QuestType()

		SortQuestsByProximity()

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAutocomplete then
			DEFAULT_CHAT_FRAME:AddMessage("QAC 04 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		RQE:UpdateRQEQuestFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestAutocomplete then
			DEFAULT_CHAT_FRAME:AddMessage("QAC 05 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
			DEFAULT_CHAT_FRAME:AddMessage("QAC 06 Debug: Quest completion process concluded for questID: " .. tostring(questID), 0, 0.75, 0.75)
		end
	end


	-- Handling CLIENT_SCENE_OPENED event (saving of World Quests when event fires):
	function RQE.HandleClientSceneOpened(...)
		local event = select(2, ...)
		local sceneType = select(3, ...)

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Debug message indicating the type of scene opened
		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.ClientSceneOpened then
			DEFAULT_CHAT_FRAME:AddMessage("CSO 01 Debug: CLIENT_SCENE_OPENED event triggered. Scene Type: " .. tostring(sceneType), 0.95, 0.95, 0.7)  -- Faded Yellow Color
		end

		RQE:SaveWorldQuestWatches()  -- Save the watch list when a scene is opened
	end


	-- Handling CLIENT_SCENE_CLOSED event (restoring of World Quests when event fires):
	function RQE.HandleClientSceneClosed()
		RQE.isRestoringWorldQuests = true
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1, function()
		-- Restores the saved world quest watches.
		RQE.API.Client.C_Timer.After(1, function()
			RQE:RestoreSavedWorldQuestWatches()
			-- Set isRestoringWorldQuests back to false after all quests are restored
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2, function() -- adjust the delay as needed
			RQE.API.Client.C_Timer.After(2, function() -- adjust the delay as needed
				RQE.isRestoringWorldQuests = false
			end)
		end)
	end


	-- Handling QUEST_PROGRESS event
	function RQE.handleQuestProgress()
		RQE.API.AutoComplete(true)
	end


	-- Handling QUEST_REMOVED event
	function RQE.handleQuestRemoved(...)
		-- Extract questID and wasReplayQuest from the correct argument positions
		local event = select(2, ...)
		local questID = select(3, ...)
		local wasReplayQuest = select(4, ...)

		if questID and RQE.ClearQuestDependencyCompletions then
			RQE:ClearQuestDependencyCompletions(questID)
		end

		if RQE.ClearTrackedQuestStepIndex then
			RQE:ClearTrackedQuestStepIndex(questID)
		end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		UpdateRQEWorldQuestFrame()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
		-- Saves the tracked quests to character.
		RQE.API.Client.C_Timer.After(0.15, function()
			RQE:SaveTrackedQuestsToCharacter()
		end)
	end


	-------------------------------------------------------
	-- #5p. Quest Watch Synchronization Events
	-------------------------------------------------------

	-- Handling QUEST_WATCH_UPDATE event
	-- Fires each time the objectives of the quest with the supplied questID update, i.e. whenever a partial objective has been accomplished: killing a mob, looting a quest item etc
	-- UNIT_QUEST_LOG_CHANGED and QUEST_LOG_UPDATE both also seem to fire consistently – in that order – after each QUEST_WATCH_UPDATE.
	function RQE.handleQuestWatchUpdate(...)
		local event = select(2, ...)
		local questID = select(3, ...)

		-- This handler can automatically change quest watches and super-tracking
		-- after boss/world-quest progress. Defer that work until the World Map is
		-- closed so it cannot run inside an Area POI tooltip refresh.
		if WorldMapFrame and WorldMapFrame:IsShown() then
			return
		end

		-- Store the questID for tracking
		RQE.LastQuestWatchQuestID = questID

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		RQE.QuestWatchUpdateFired = true

		-- Update Display of Memory Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEmemUsage then
			RQE:CheckMemoryUsage()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: Checked memory usage.", 1.0, 0.84, 0)		-- Gold
			end
		end

		-- Update Display of CPU Usage of Addon
		if RQE.db and RQE.db.profile.displayRQEcpuUsage then
			RQE:CheckCPUUsage()
		end

		-- Checks to see if the quest and stepIndex are blacklisted from RQEFrame updates due to heavy load on the add-on and lag
		RQE:CheckSuperTrackedQuestAndStep()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("Received questID: " .. tostring(questID), 0.56, 0.93, 0.56)	-- Light Green
		end

		if type(questID) ~= "number" then
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
				DEFAULT_CHAT_FRAME:AddMessage("QWU 01 Error: questID is not a number.", 0.56, 0.93, 0.56)	-- Light Green
			end
			return
		end

		RQE.QuestWatchFiringNoUnitQuestLogUpdateNeeded = true

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("QWU 02 Debug: QUEST_WATCH_UPDATE event triggered for questID: " .. tostring(questID), 0.56, 0.93, 0.56)	-- Light Green
		end

		-- Initialize variables
		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		RQE.currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()

		if isSuperTracking and RQE.currentSuperTrackedQuestID and RQE.currentSuperTrackedQuestID ~= questID then
			-- One shared, debounced rebuild runs after the last event in the burst
			RQE:RequestQuestTrackerRefresh()
			-- Previous code (commented out 2026.10.30): scheduled its own rebuild 0.7 seconds after every event
			-- -- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.7, function()
			-- RQE.API.Client.C_Timer.After(0.7, function()
			-- 	UpdateRQEQuestFrame()
			-- end)
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.1, function()
			RQE.API.Client.C_Timer.After(1.1, function()
				AdjustRQEFrameWidths()
				AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

				RQE:UpdateRQEFrameVisibility()
				RQE:UpdateRQEQuestFrameVisibility()
			end)
			return
		end

		if isSuperTracking and RQE.currentSuperTrackedQuestID == questID then
			RQE.currentSuperTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
			local superTrackedQuestName = "Unknown Quest" -- Default if ID is nil or no title found

			if RQE.currentSuperTrackedQuestID then
				superTrackedQuestName = RQE.API.GetTitleForQuestID(RQE.currentSuperTrackedQuestID) or "Unknown Quest"
			end

			if RQE.currentSuperTrackedQuestID == questID then
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
					DEFAULT_CHAT_FRAME:AddMessage("Quest is already super tracked: " .. superTrackedQuestName, 0.56, 0.93, 0.56)	-- Light Green
				end
			end

			if RQE.currentSuperTrackedQuestID then
				-- Ensure that RQE.WaypointButtons and the index are valid before attempting to click
				if RQE.WaypointButtons and RQE.AddonSetStepIndex and RQE.WaypointButtons[RQE.AddonSetStepIndex] then
					RQE.WaypointButtons[RQE.AddonSetStepIndex]:Click()
				else
					if RQE.db.profile.debugLevel == "INFO+" then
						print("Error: RQE.WaypointButtons or RQE.AddonSetStepIndex is nil or invalid.")
					end
				end
			end
		elseif RQE.db.profile.enableNearestSuperTrack and not RQE.API.IsAutomaticQuestSelectionBlocked() and not isSuperTracking
			and (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) == 0 then
			RQE:AutoSetSuperTrackedQuestID(questID, true) -- Supertracks quest with progress if nothing is being supertracked
			RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_WATCH_UPDATE event fires
			RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_WATCH_UPDATE event fires

			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
				local superTrackedQuestName = RQE.API.GetTitleForQuestID(RQE.currentSuperTrackedQuestID) or "Unknown Quest"
				DEFAULT_CHAT_FRAME:AddMessage("Now super tracking quest: " .. superTrackedQuestName, 0.56, 0.93, 0.56)	-- Light Green
			end
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			local superTrackedQuestName = RQE.API.GetTitleForQuestID(RQE.currentSuperTrackedQuestID) or "Unknown Quest"
			DEFAULT_CHAT_FRAME:AddMessage("QWU 03 Debug: Current super tracked quest ID/Name: " .. tostring(RQE.currentSuperTrackedQuestID) .. " / " .. tostring(superTrackedQuestName), 0.56, 0.93, 0.56)	-- Light Green
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.1, function()
			if RQE.db.profile.debugLevel == "INFO" then
				-- print("~~ RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest() fired within QUEST_WATCH_UPDATE event function")
			end
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		AdjustRQEFrameWidths()
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("QWU 04 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		RQE:UpdateRQEQuestFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("QWU 05 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		-- Add a newly progressing quest to the watch list only when it is neither
		-- already watched nor complete. Re-adding a watched World Quest retriggers
		-- Retail's quest-map refresh, which can reach protected map-pin setup during
		-- a world-boss encounter without changing the watch list at all.
		local isWorldQuest = RQE.API.IsWorldQuest(questID)
		-- Previous Blizzard call changed 2026.09.25: local isTaskQuest = C_QuestLog.IsQuestTask(questID) or C_QuestLog.IsThreatQuest(questID)
		local isTaskQuest = RQE.API.Client.C_QuestLog.IsQuestTask(questID) or RQE.API.Client.C_QuestLog.IsThreatQuest(questID)
		-- Previous Blizzard call changed 2026.09.25: local isQuestCompleted = C_QuestLog.IsQuestFlaggedCompleted(questID) or false
		local isQuestCompleted = RQE.API.Client.C_QuestLog.IsQuestFlaggedCompleted(questID) or false
		-- Previous Blizzard call changed 2026.09.25: local watchType = C_QuestLog.GetQuestWatchType(questID)
		local watchType = RQE.API.Client.C_QuestLog.GetQuestWatchType(questID)

		if not isQuestCompleted and not watchType and isWorldQuest then
			-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddWorldQuestWatch(questID)
			RQE.API.Client.C_QuestLog.AddWorldQuestWatch(questID)
		elseif not isQuestCompleted and not watchType and isTaskQuest then
			-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddQuestWatch(questID)
			RQE.API.Client.C_QuestLog.AddQuestWatch(questID)
		elseif not isQuestCompleted and not watchType then
			-- Previous Blizzard call changed 2026.09.25: C_QuestLog.AddQuestWatch(questID)
			RQE.API.Client.C_QuestLog.AddQuestWatch(questID)
		end

		-- Retrieve the current watched quest ID if needed
		local questName = RQE.API.GetTitleForQuestID(questID) or "Unknown Quest"
		local questInfo = RQE.getQuestData(questID) or { questID = questID, name = questName }
		-- Previous Blizzard call changed 2026.09.25: local questLink = questID and GetQuestLink(questID) or nil
		local questLink = questID and RQE.API.Client.GetQuestLink(questID) or nil
		local StepsText, CoordsText, MapIDs, questHeader = {}, {}, {}, {}

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
			DEFAULT_CHAT_FRAME:AddMessage("QWU 06 Debug: Quest info - QuestID: " .. tostring(questID) .. ", Name: " .. questName, 0.56, 0.93, 0.56)	-- Light Green
			DEFAULT_CHAT_FRAME:AddMessage("QWU 07 Debug: Is quest completed: " .. tostring(isQuestCompleted), 0.56, 0.93, 0.56)	-- Light Green
		end

		if questInfo then
			for i, step in ipairs(questInfo) do
				local desc = step and step.description or ""
				StepsText[i] = desc

				-- Prefer hotspots; else legacy single
				local cText, mID
				if step and step.coordinateHotspots then
					local smap, sx, sy = RQE.WPUtil.SelectBestHotspot(questID, i, step)
					if smap and sx and sy then
						cText = string.format("%.1f, %.1f", sx * 100, sy * 100)
						mID = smap
					end
				elseif step and step.coordinates
					and step.coordinates.x and step.coordinates.y and step.coordinates.mapID
				then
					cText = string.format("%.1f, %.1f", step.coordinates.x, step.coordinates.y)
					mID = step.coordinates.mapID
				end

				CoordsText[i] = cText or "--"
				MapIDs[i] = mID
				questHeader[i] = desc:match("^(.-)\n") or desc
			end
		end

		local extractedQuestID
		if RQE.QuestIDText and RQE.QuestIDText:GetText() then
			extractedQuestID = RQE.DisplayedQuestID
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
				DEFAULT_CHAT_FRAME:AddMessage("QWU 12 Debug: Extracted quest ID from QuestIDText: " .. tostring(extractedQuestID), 0.56, 0.93, 0.56)	-- Light Green
			end
		end

		-- Determine questID, questInfo, StepsText, CoordsText and MapIDs based on various fallbacks
		local advanceQuestID =	RQE.searchedQuestID	or extractedQuestID	or (isSuperTracking and RQE.currentSuperTrackedQuestID)	or questID or RQE.API.GetSuperTrackedQuestID()

		local questInfo = RQE.getQuestData(advanceQuestID)
		if questInfo then
			local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(advanceQuestID)

			-- Checks to see if any changes were made to the objectives and if so will call the RQE:StartPeriodicChecks(), if it exists in the DB
			if RQE.db.profile.autoClickWaypointButton then
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.25, function()
				-- Activates the current quest step's waypoint button when available.
				RQE.API.Client.C_Timer.After(0.25, function()
					-- Click the "W" Button is autoclick is selected and no steps or questData exist
					RQE.CheckAndClickWButton()

					-- Only run periodic checks if objectives actually changed
					if RQE:DidObjectivesChange(advanceQuestID) then
						if advanceQuestID then
							RQE:QueuePeriodicChecks("QUEST_WATCH_UPDATE", 0.1, advanceQuestID)
							if RQE.db.profile.debugLevel == "INFO+" then
								print("Objective change → continuing StartPeriodicChecks()")
							end
						else
							-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
							-- Starts the periodic checks.
							RQE.API.Client.C_Timer.After(0.1, function()
								RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after QUEST_WATCH_UPDATE fires
								if RQE.db.profile.debugLevel == "INFO+" then
									print("Objective change → continuing StartPeriodicChecks()")
								end
							end)
						end
					else
						if RQE.db.profile.debugLevel == "INFO+" then
							print("QWU: No objective change → skipping StartPeriodicChecks()")
						end
					end

					if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestWatchUpdate then
						DEFAULT_CHAT_FRAME:AddMessage("QWU 13 Debug: Checking and advancing step for questID: " .. tostring(questID), 0.56, 0.93, 0.56)	-- Light Green
					end
				end)
			end

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
			-- Updates the frame.
			RQE.API.Client.C_Timer.After(0.5, function()
				if RQE.QuestWatchUpdateFired then
					RQE.QuestWatchUpdateFired = false	-- Reset the flag to false if it is currently marked as true
				end
				-- Late progress must not repaint another quest after the newest pickup has taken focus.
				if RQE:IsNewestQuestSelectionEnabled() then
					local displayedFocus = tonumber(RQE.searchedQuestID) or 0
					if displayedFocus <= 0 then displayedFocus = tonumber(RQE.API.GetSuperTrackedQuestID()) or 0 end
					if tonumber(questID) ~= displayedFocus then return end
				end
				UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs)
			end)
		end

		-- One shared, debounced rebuild runs after the last event in the burst
		RQE:RequestQuestTrackerRefresh()
		-- Previous code (commented out 2026.10.30): scheduled its own rebuild 0.7 seconds after every event
		-- -- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.7, function()
		-- RQE.API.Client.C_Timer.After(0.7, function()
		-- 	UpdateRQEQuestFrame()
		-- end)
	end


	-- Handling QUEST_WATCH_LIST_CHANGED event
	function RQE.handleQuestWatchListChanged(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local added = select(4, ...)
		-- Reserve a watch fallback before the event-order flag; an acceptance in the same burst takes priority.
		if RQE.IsRetail and added == true then RQE:QueueUnfocusedQuestSelection(questID, "watch-list") end

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if not questID then
			return
		end

		-- A newly watched non-world quest receives its own resolved cache entry.
		-- Removing a watch removes only that quest's entry.
		if added == true then
			if not RQE.API.IsWorldQuest(questID) and RQE.GetNextIncompleteTrackerStepIndex then
				RQE:GetNextIncompleteTrackerStepIndex(questID, true)
			end
		elseif RQE.ClearTrackedQuestStepIndex then
			RQE:ClearTrackedQuestStepIndex(questID)
		end

		-- Checks to see if a quest was added or removed (true/false) in order to call this event
		-- Auto-tracking adds or removes several watches at once; one shared,
		-- debounced tracker rebuild runs after the last change in the burst
		if added == true then
			RQE.QuestAddedForWatchListChanged = true
			-- print("Frame updating with questID " .. questID)
			RQE:RequestQuestTrackerRefresh()
			-- Previous code (commented out 2026.10.30): rebuilt the tracker immediately on every watch change
			-- UpdateRQEQuestFrame()
			UpdateRQEWorldQuestFrame()
		else
			RQE.QuestAddedForWatchListChanged = false
			-- print("Frame updating with removal of questID " .. questID)
			RQE:RequestQuestTrackerRefresh()
			-- Previous code (commented out 2026.10.30): rebuilt the tracker immediately on every watch change
			-- UpdateRQEQuestFrame()
			UpdateRQEWorldQuestFrame()
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
		-- Saves the tracked quests to character.
		RQE.API.Client.C_Timer.After(0.15, function()
			RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_WATCH_LIST_CHANGED event fires
			RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_WATCH_LIST_CHANGED event fires
			RQE.UnitQuestLogChangedFired = false
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.5, function()
		-- Checks whether to clear frame.
		RQE.API.Client.C_Timer.After(2.5, function()
			RQE:ShouldClearFrame()
		end)

		UpdateFrame()

		-- Clear hotspot choice so next read re-evaluates on the new map
		if RQE.API.IsSuperTrackingQuest() then
			local qid = RQE.API.GetSuperTrackedQuestID()
			-- Clear just the current step (safe + light)
			local sidx = RQE.AddonSetStepIndex or 1
			if RQE.WPUtil and RQE.WPUtil.ClearHotspotState then
				RQE.WPUtil.ClearHotspotState(qid, sidx, false)
			end
		end

		-- Optional: auto-refresh stash so tooltips/arrow update without /reload
		if RQE and RQE.GetStepCoordinates and RQE.API.IsSuperTrackingQuest() then
			local sidx = RQE.AddonSetStepIndex or 1
			local x, y, mid = RQE:GetStepCoordinates(sidx)
			if x and y and mid then
				RQE.WPxPos, RQE.WPyPos, RQE.WPmapID = x, y, mid
			end
		end

		if RQE.UnitQuestLogChangedFired then	-- may need to place this flag in other locations too to ensure that RQEQuestFrame updates, but keep lag low
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			-- Updates the tracker visibility.
			RQE.API.Client.C_Timer.After(0.1, function()
				RQE:UpdateTrackerVisibility()
			end)

			-- Local variables for the event
			local isWorldQuest = RQE.API.IsWorldQuest(questID)
			local isSuperTracking = RQE.API.IsSuperTrackingQuest()

			RQE.UpdateInstanceInfoOkay = true	-- Flag to allow UPDATE_INSTANCE_INFO to run next time it is called

			if isWorldQuest then
				UpdateRQEWorldQuestFrame()
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
					DEFAULT_CHAT_FRAME:AddMessage("QUEST_WATCH_LIST_CHANGED: Called UpdateRQEWorldQuestFrame (2206).", 1, 0.75, 0.79)		-- Pink
				end
			else
				RQE:RequestQuestTrackerRefresh()	-- Updates RQEQuestFrame when QUEST_WATCH_LIST_CHANGED event fires, collapsed with the request above
				-- Previous code (commented out 2026.10.30): a second immediate rebuild for the same event
				-- UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when QUEST_WATCH_LIST_CHANGED event fires (possible duplicate)
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
					DEFAULT_CHAT_FRAME:AddMessage("QUEST_WATCH_LIST_CHANGED: Called UpdateRQEQuestFrame (2209).", 1, 0.75, 0.79)		-- Pink
				end
			end

			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
				DEFAULT_CHAT_FRAME:AddMessage("Debug: QUEST_WATCH_LIST_CHANGED event triggered for questID: " .. tostring(questID) .. ", added: " .. tostring(added), 0.4, 0.6, 1.0)
			end

			if isSuperTracking then
				local superTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
				if superTrackedQuestID == questID then
					AdjustRQEFrameWidths()

					-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
					RQE:UpdateRQEFrameVisibility()

					if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
						DEFAULT_CHAT_FRAME:AddMessage("QWLC 03 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
					end

					RQE:UpdateRQEQuestFrameVisibility()

					if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
						DEFAULT_CHAT_FRAME:AddMessage("QWLC 04 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
					end

					-- -- Debug messages for the above variables
					-- for i, step in ipairs(questInfo) do
						-- StepsText[i] = step.description
						-- CoordsText[i] = string.format("%.1f, %.1f", step.coordinates.x, step.coordinates.y)
						-- MapIDs[i] = step.coordinates.mapID
						-- questHeader[i] = step.description:match("^(.-)\n") or step.description

						-- if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
							-- DEFAULT_CHAT_FRAME:AddMessage("QWLC 05 Debug: Step " .. i .. ": " .. StepsText[i], 0.56, 0.93, 0.56)	-- Light Green
							-- DEFAULT_CHAT_FRAME:AddMessage("QWLC 06 Debug: Coordinates " .. i .. ": " .. CoordsText[i], 0.56, 0.93, 0.56)	-- Light Green
							-- DEFAULT_CHAT_FRAME:AddMessage("QWLC 07 Debug: MapID " .. i .. ": " .. tostring(MapIDs[i]), 0.56, 0.93, 0.56)	-- Light Green
							-- DEFAULT_CHAT_FRAME:AddMessage("QWLC 08 Debug: Header " .. i .. ": " .. questHeader[i], 0.56, 0.93, 0.56)	-- Light Green
						-- end
					-- end

					-- Check to advance to next step in quest
					if RQE.db.profile.autoClickWaypointButton then
						if superTrackedQuestID then
							RQE:QueuePeriodicChecks("QUEST_WATCH_LIST_CHANGED", 0.5, superTrackedQuestID)
						else
							-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
							-- Starts the periodic checks.
							RQE.API.Client.C_Timer.After(0.5, function()
								RQE:StartPeriodicChecks()	-- Checks 'funct' for current quest in DB after QUEST_WATCH_LIST_CHANGED fires
							end)
						end
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
							DEFAULT_CHAT_FRAME:AddMessage("QWLC 09 Debug: Called CheckAndAdvanceStep for QuestID: " .. tostring(questID), 1, 0.75, 0.79)		-- Pink
						end
					end
				end
			end

			-- If no quest is currently super-tracked and enableNearestSuperTrack is activated, find and set the closest tracked quest
			if RQE.db.profile.enableNearestSuperTrack and not RQE.API.IsAutomaticQuestSelectionBlocked()
				and not (RQE.IsRetail and added == true) then
				if not isSuperTracking and (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) == 0 then
					if not RQEFrame:IsShown() then return end
					local closestQuestID = RQE:GetClosestTrackedQuest()  -- Get the closest tracked quest
					if closestQuestID then
						RQE:AutoSetSuperTrackedQuestID(closestQuestID, true)
						RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_WATCH_LIST_CHANGED event fires
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
							DEFAULT_CHAT_FRAME:AddMessage("QF 01 Debug: Super-tracked quest set to closest quest ID: " .. tostring(closestQuestID), 1, 0.75, 0.79)		-- Pink
						end
					else
						if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestListWatchListChanged then
							DEFAULT_CHAT_FRAME:AddMessage("QF 02 Debug: No closest quest found to super-track.", 1, 0.75, 0.79)		-- Pink
						end
					end
					RQE.TrackClosestQuest()
				end

				-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when QUEST_WATCH_LIST_CHANGED event fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
				if RQEFrame and not RQEFrame:IsMouseOver() then
					RQE.ScrollFrameToTop()
				end
				RQE.FocusScrollFrameToTop()
			end

			-- If nothing is still being supertracked, a quest will be super tracked if it is added to the RQEQuestFrame
			if RQE.db.profile.enableNearestSuperTrack and not RQE.API.IsAutomaticQuestSelectionBlocked() and RQE.QuestAddedForWatchListChanged
				and not RQE.IsRetail
				and not isSuperTracking and (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) == 0 then
				local isWorldQuest = RQE.API.IsWorldQuest(questID)
				if not isWorldQuest then
					RQE:AutoSetSuperTrackedQuestID(questID, true)	-- If still nothing is being supertracked the addon will opt to super track the quest that fired the event
					RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_WATCH_LIST_CHANGED event fires
					UpdateFrame()
				end
			end

			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(1.2, function()
			-- Updates the scenario frame.
			RQE.API.Client.C_Timer.After(1.2, function()
				RQE.UpdateScenarioFrame()
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.15, function()
				-- Updates the scenario UI.
				RQE.API.Client.C_Timer.After(0.15, function()
					RQE.updateScenarioUI()
					RQE:RequestQuestTrackerRefresh()	-- Updates RQEQuestFrame when QUEST_WATCH_LIST_CHANGED event fires
					-- Previous code (commented out 2026.10.30): a third rebuild 1.35 seconds after every watch change
					-- UpdateRQEQuestFrame()	-- Updates RQEQuestFrame when QUEST_WATCH_LIST_CHANGED event fires
				end)
			end)
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Clears the macro content by name.
		RQE.API.Client.C_Timer.After(0.5, function()
			if RQE.QuestIDText and RQE.QuestIDText:GetText() then  -- Check if QuestIDText exists and has text
				local extractedQuestID = RQE.DisplayedQuestID
				-- local extractedQuestID = tonumber(RQE.QuestIDText:GetText():match("%d+"))
				if not extractedQuestID or extractedQuestID == 0 then
					RQEMacro:ClearMacroContentByName("RQE Macro")
					RQE:ClearSeparateFocusFrame()
				end
			else
				-- If QuestIDText is nil or has no text, ensure the macro and frame are cleared
				RQEMacro:ClearMacroContentByName("RQE Macro")
				RQE:ClearSeparateFocusFrame()
			end
		end)

		-- Updates RQEQuestFrame widths when progress is made whether progress quest is super tracked or not
		AdjustQuestItemWidths(RQE.RQEQuestFrame:GetWidth())
	end


	-------------------------------------------------------
	-- #5q. Turn-In, Detail, Finish & Logout Events
	-------------------------------------------------------

	-- Handling QUEST_TURNED_IN event
	-- This event fires whenever the player turns in a quest, whether automatically with a Task-type quest (Bonus Objectives/World Quests), or by pressing the Complete button 
	-- in a quest dialog window. 
	function RQE.handleQuestTurnIn(...)
		local event = select(2, ...)
		local questID = select(3, ...)
		local xpReward = select(4, ...)
		local moneyReward = select(5, ...)

		if questID and RQE.RecordQuestDependencyCompletion then
			RQE:RecordQuestDependencyCompletion(questID)
		end
		if questID and RQE.ClearQuestDependencyCompletions then
			RQE:ClearQuestDependencyCompletions(questID)
		end

		if RQE.ClearTrackedQuestStepIndex then
			RQE:ClearTrackedQuestStepIndex(questID)
		end

		if RQE.LastSuperTrackedQuestID == questID then
			-- SetRaidTarget("target", 0)	-- possible complications in 12.0
			-- RemoveRaidTargets()	-- BEING REMOVED ENTIRELY in PATCH 12.0
		end

		-- Print in coordinateHotspots format and should show use the coordinates that are reflected in the DB file for that last step
		-- Previous Blizzard call changed 2026.09.25: if C_AddOns.IsAddOnLoaded("RQE_Contribution") then
		if RQE.API.Client.C_AddOns.IsAddOnLoaded("RQE_Contribution") then
			RQE.MapAndContinentFromQuestTurnIn = true
			RQE.TurnInQuestID = questID
			RQE.DebugPrintPlayerContinentPosition(RQE.TurnInQuestID)
		end

		-- print("~~~ Running Event Function: RQE.handleQuestTurnIn(...) ~~~")

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		if RQE.db.profile.enableAutoSuperTrackSwap then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.7, function()
			-- Focuses the closest eligible quest when automatic selection is allowed.
			RQE.API.Client.C_Timer.After(0.7, function()
				RQE:AutoSuperTrackClosestQuest()	-- Fires, after a brief delay, following the QUEST_TURNED_IN event
			end)
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Clears the button pressed.
		RQE.API.Client.C_Timer.After(0.5, function()
			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not RQE.previousSuperTrackedQuestID then
				RQE.previousSuperTrackedQuestID = nil
			end

			if not isSuperTracking or (questID == RQE.previousSuperTrackedQuestID) then
				RQE.Buttons.ClearButtonPressed()	-- Simulate pressing the "C" ClearButton
				-- Clear user waypoint and reset TomTom if loaded
				if not RQE:IsCoordblockWaypointProtected() then
					-- Previous Blizzard call changed 2026.09.25: C_Map.ClearUserWaypoint()
					RQE.API.Client.C_Map.ClearUserWaypoint()
				end

				-- Reset the "Clicked" WaypointButton to nil
				RQE.LastClickedIdentifier = nil

				-- Reset the Last Clicked WaypointButton to be "1"
				RQE.LastClickedButtonRef = RQE.WaypointButtons[1]

				-- Check if TomTom is loaded and compatibility is enabled
				-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
				local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
				if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility
					and not RQE:IsCoordblockWaypointProtected() then
					RQE:ClearRQETomTomWaypoints()
					-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
					-- TomTom.waydb:ResetProfile()
					RQE._currentTomTomUID = nil
				end

				-- Update the visibility or content of RQEFrame as needed
				RQE:UpdateRQEFrameVisibility()
			end
		end)

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestTurnedIn then
			DEFAULT_CHAT_FRAME:AddMessage("QTI 01 Debug: QUEST_TURNED_IN event triggered for questID: " .. tostring(questID) .. ", XP Reward: " .. tostring(xpReward) .. ", Money Reward: " .. tostring(moneyReward) .. " copper", 1.0, 0.08, 0.58)  -- Bright Pink
		end

		-- Reset Flag for printing schematics when quest accepted
		RQE.alreadyPrintedSchematics = false

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestTurnedIn then
			DEFAULT_CHAT_FRAME:AddMessage("QTI 02 Debug: SuperTrackedQuestID: " .. tostring(RQE.API.GetSuperTrackedQuestID()), 1.0, 0.08, 0.58)
		end

		-- Update the visibility or content of RQEQuestFrame as needed
		RQE:UpdateRQEQuestFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestTurnedIn then
			DEFAULT_CHAT_FRAME:AddMessage("QTI 03 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestTurnedIn then
			DEFAULT_CHAT_FRAME:AddMessage("QTI 04 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestTurnedIn then
			DEFAULT_CHAT_FRAME:AddMessage("QTI 05 Debug: QuestID: " .. tostring(questID), 1.0, 0.08, 0.58)
		end
	end


	-- Function that handles the QUEST_DETAIL event
	-- Fired when the player is given a more detailed view of his quest.
	function RQE.handleQuestDetail(...)
		local event = select(2, ...)
		local questStartItemID = select(3, ...)

		-- print("~~~ Running Event Function: RQE.handleQuestDetail(...) ~~~")

		-- Print Event-specific Args
		if (RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+") and RQE.db.profile.showArgPayloadInfo then
			local args = {...}  -- Capture all arguments into a table
			for i, arg in ipairs(args) do
				if type(arg) == "table" then
					print("Arg " .. i .. ": (table)")
					for k, v in pairs(arg) do
						print("  " .. tostring(k) .. ": " .. tostring(v))
					end
				else
					print("Arg " .. i .. ": " .. tostring(arg))
				end
			end
		end

		-- Previous Blizzard call changed 2026.09.25: if not InCombatLockdown() then
		if not RQE.API.Client.InCombatLockdown() then
			RQE:CheckWatchedQuestsSync()	-- Fires when QUEST_DETAIL event is called
		end

		-- Previous Blizzard call changed 2026.09.25: local questID = GetQuestID()
		local questID = RQE.API.Client.GetQuestID()
		local questName = RQE.API.GetTitleForQuestID(questID) or "Unknown Quest"
		local messagePrefix = "QuestID (displayed): " .. tostring(questID) .. " - " .. questName

		if RQE.db.profile.debugLevel == "NONE" then
			if questName then
				DEFAULT_CHAT_FRAME:AddMessage("QuestID (displayed): " .. tostring(questID) .. " - " .. questName, 0.46, 0.82, 0.95)	-- Sky Blue
			else
				DEFAULT_CHAT_FRAME:AddMessage("QuestID (displayed): " .. tostring(questID), 0.46, 0.82, 0.95)	-- Sky Blue
			end
		end

		if RQE.db.profile.debugLevel == "INFO" or RQE.db.profile.debugLevel == "INFO+" then
			local questData = RQE.getQuestData(questID, true)
			RQE:AuditQuestPickupNPCID(questID, "detail", questData)

			-- Return whether a diagnostic text array contains at least one printable entry.
			local function HasNonEmptyTextArray(value)
				if type(value) ~= "table" then
					return false
				end

				for _, entry in ipairs(value) do
					if type(entry) == "string" and entry:match("%S") then
						return true
					end
				end

				return false
			end

			if not questData then
				-- Quest is NOT in the DB at all
				DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. " |cFFFFFFFF--|r |cFFFF0001[Not in DB]|r", 0.46, 0.82, 0.95)
			else
				local totalSteps = #questData
				local locationTypeText = ""

				if type(questData.location) == "table" then
					locationTypeText = " |cFF87CEEB[location]|r"
					RQE.PrintCoordsForQuestStep(questID)
					-- locationTypeText = " |cFF87CEEB[location]|r"
				elseif type(questData.locations) == "table" then
					locationTypeText = " |cFF00FF00[locations array]|r"
					-- locationTypeText = " |cFF87CEEB[locations]|r"
				else
					locationTypeText = " |cFFFFA500[no location/locations]|r"
					-- locationTypeText = " |cFFFFA500[no location/locations]|r"
				end

				if totalSteps == 0 then
					-- Quest is in the DB but has no steps
					DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. " |cFFFFFFFF--|r |cFFFFFF00[In DB, but has no steps (need to update DB entry)]|r" .. locationTypeText, 0.46, 0.82, 0.95)
				else
					-- Quest is in the DB and has steps
					DEFAULT_CHAT_FRAME:AddMessage(messagePrefix .. string.format(" |cFFFFFFFF--|r |cFF00FF00[In DB: %d step(s)]|r", totalSteps) .. locationTypeText, 0.46, 0.82, 0.95)
				end

				local objectivesOK = HasNonEmptyTextArray(questData.objectivesQuestText)
				local descriptionOK = HasNonEmptyTextArray(questData.descriptionQuestText)
				local npcOK = HasNonEmptyTextArray(questData.npc)
				for _, source in ipairs(type(questData.npcs) == "table" and questData.npcs or {}) do
					if type(source) == "table" then
						local name = source.npc or source.object or source.name
						if type(name) == "string" and name:match("%S") then npcOK = true; break end
					end
				end

				DEFAULT_CHAT_FRAME:AddMessage("  objectivesQuestText: " .. (objectivesOK and "|cFF00FF00[has data]|r" or "|cFFFF0000[blank/missing]|r"), 0.46, 0.82, 0.95)
				DEFAULT_CHAT_FRAME:AddMessage("  descriptionQuestText: " .. (descriptionOK and "|cFF00FF00[has data]|r" or "|cFFFF0000[blank/missing]|r"), 0.46, 0.82, 0.95)
				DEFAULT_CHAT_FRAME:AddMessage("  npc/npcs: "	.. (npcOK and "|cFF00FF00[has data]|r" or "|cFFFF0000[blank/missing]|r"), 0.46, 0.82, 0.95)
				if RQE_Contribution and RQE_Contribution.GetQuestPickupSuggestion then
					local giver = RQE_Contribution.ResolveQuestPickupNPC(questID, RQE_Contribution.ReadQuestPickupNPC(), true)
					local sources, improved = RQE_Contribution.GetQuestPickupSuggestion(questID, questData, giver)
					-- print("giver:", tostring(giver.npc), tostring(giver.id), "sources:", tostring(#sources), "improved:", tostring(improved))
					if improved then RQE_Contribution.PrintPickupSources({ npcs = sources }) end
				end
			end
		end
		RQE.API.AutoAcceptQuestDetail()
	end


	-- Handling QUEST_FINISHED event
	-- Fired whenever the quest frame changes (from Detail to Progress to Reward, etc.) or is closed
	function RQE.handleQuestFinished()
		-- If no quest is currently super-tracked and enableNearestSuperTrack is activated, find and set the closest tracked quest
		if RQE.db.profile.enableNearestSuperTrack and not RQE.API.IsAutomaticQuestSelectionBlocked() then
			local isSuperTracking = RQE.API.IsSuperTrackingQuest()
			if not isSuperTracking and (tonumber(RQE.API.GetSuperTrackedQuestID()) or 0) == 0 then
				if not RQEFrame:IsShown() then return end
				local closestQuestID = RQE:GetClosestTrackedQuest()  -- Get the closest tracked quest
				if closestQuestID then
					RQE:AutoSetSuperTrackedQuestID(closestQuestID, true)
					RQE:SaveTrackedQuestsToCharacter()	-- Saves the character's watched quest list when QUEST_FINISHED event fires
					RQE:SaveSuperTrackedQuestToCharacter()	-- Saves the character's currently supertracked quest when QUEST_FINISHED event fires
					if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
						DEFAULT_CHAT_FRAME:AddMessage("QF 01 Debug: Super-tracked quest set to closest quest ID: " .. tostring(closestQuestID), 1, 0.75, 0.79)		-- Pink
					end
				else
					if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
						DEFAULT_CHAT_FRAME:AddMessage("QF 02 Debug: No closest quest found to super-track.", 1, 0.75, 0.79)		-- Pink
					end
				end
				RQE.TrackClosestQuest()
			end

			-- Sets the scroll frames of the RQEFrame and the FocusFrame within RQEFrame to top when QUEST_FINISHED event fires and player doesn't have mouse over the RQEFrame ("Super Track Frame")
			if RQEFrame and not RQEFrame:IsMouseOver() then
				RQE.ScrollFrameToTop()
			end
			RQE.FocusScrollFrameToTop()
		end

		local extractedQuestID
		if RQE.QuestIDText and RQE.QuestIDText:GetText() then
			extractedQuestID = RQE.DisplayedQuestID
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
			DEFAULT_CHAT_FRAME:AddMessage("QF 01 Debug: ExtractedQuestID: " .. tostring(extractedQuestID), 1, 0.75, 0.79)		-- Pink
		end

		local isSuperTracking = RQE.API.IsSuperTrackingQuest()
		if isSuperTracking then
			local superTrackedQuestID = RQE.API.GetSuperTrackedQuestID()
			if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
				DEFAULT_CHAT_FRAME:AddMessage("QF 03 Debug: SuperTrackedQuestID: " .. tostring(superTrackedQuestID), 1, 0.75, 0.79)		-- Pink
			end
		else
			return	-- returns if nothing is being supertracked
		end

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(2.1, function()
		-- Checks the separate focus has text but RQE frame missing quest.
		RQE.API.Client.C_Timer.After(2.1, function()
			RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest()
		end)

		-- Determine questID based on various fallbacks
		local questID = RQE.searchedQuestID or extractedQuestID or RQE.API.GetSuperTrackedQuestID()
		local questInfo = RQE.getQuestData(questID)
		if questInfo then
			local StepsText, CoordsText, MapIDs = PrintQuestStepsToChat(questID)
			UpdateFrame(questID, questInfo, StepsText, CoordsText, MapIDs)
		else
			UpdateFrame()
		end

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
			DEFAULT_CHAT_FRAME:AddMessage("QF 02 Debug: Final QuestID for advancing step: " .. tostring(questID), 1, 0.75, 0.79)		-- Pink
			DEFAULT_CHAT_FRAME:AddMessage("QF 04 Debug: DisplayedQuestID: " .. tostring(extractedQuestID), 1, 0.75, 0.79)		-- Pink
		end

		-- Refresh Quest Tracker
		RQE:QuestType()

		-- Update the visibility or content of RQEFrame and RQEQuestFrame as needed
		RQE:UpdateRQEFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
			DEFAULT_CHAT_FRAME:AddMessage("QF 05 Debug: Updated RQEFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		RQE:UpdateRQEQuestFrameVisibility()

		if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
			DEFAULT_CHAT_FRAME:AddMessage("QF 06 Debug: Updated RQEQuestFrame Visibility.", 1, 0.75, 0.79)		-- Pink
		end

		-- Check to advance to next step in quest
		if RQE.db.profile.autoClickWaypointButton then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
			-- Logs the delayed step-advance diagnostic for the finished quest.
			RQE.API.Client.C_Timer.After(0.5, function()
				if RQE.db.profile.debugLevel == "INFO+" and RQE.db.profile.QuestFinished then
					DEFAULT_CHAT_FRAME:AddMessage("QF 07 Debug: Called CheckAndAdvanceStep for QuestID: " .. tostring(questID), 1, 0.75, 0.79)		-- Pink
				end
			end)
		end
	end


	-- Handling PLAYER_LOGOUT event
	-- Sent when the player logs out or the UI is reloaded, just before SavedVariables are saved. The event fires after PLAYER_LEAVING_WORLD
	function RQE.handlePlayerLogout()
		if RQE.SyncLiveTrackedQuestStepIndex then
			RQE:SyncLiveTrackedQuestStepIndex()
		end
		RQE:SaveFramePosition()  -- Custom function that saves frame's position
	end


	-------------------------------------------------------
	-- #5r. Dispatcher Binding & Event Registration Loop
	-------------------------------------------------------

	-- Set the event handler
	Frame:SetScript("OnEvent", HandleEvents)


	-- Unit events registered with RegisterEvent fire for every unit the client
	-- tracks (target, focus, nameplates, party and raid members). RQE only acts on
	-- the player for these, so the client delivers only the player's events.
	local playerOnlyUnitEvents = {
		UNIT_AURA = true,
		UNIT_ENTERING_VEHICLE = true,
		UNIT_EXITING_VEHICLE = true,
		UNIT_INVENTORY_CHANGED = true,
		UNIT_MODEL_CHANGED = true,
		UNIT_QUEST_LOG_CHANGED = true,
		UNIT_SPELLCAST_SUCCEEDED = true,
	}

	-- Loop through the list and register each event
	for _, eventName in ipairs(eventsToRegister) do
		if playerOnlyUnitEvents[eventName] then
			Frame:RegisterUnitEvent(eventName, "player")
		else
			Frame:RegisterEvent(eventName)
		end
	end

	-- Previous code (commented out 2026.10.30): registered unit events for every unit
	-- for _, eventName in ipairs(eventsToRegister) do
	-- 	Frame:RegisterEvent(eventName)
	-- end


--------------------------------------------------
-- #6. 🖱️ Search Callbacks & Blizzard Tracker Hooks
--------------------------------------------------

	-------------------------------------------------------
	-- #6a. Search Button & EditBox Callbacks
	-------------------------------------------------------

	-- Add a click event to SearchButton
	if RQE.SearchButton then
		-- Creates the search frame.
		RQE.SearchButton:SetScript("OnClick", function(self, button)
			RQE.isSearchFrameShown = not RQE.isSearchFrameShown  -- Toggle the variable
			CreateSearchFrame(RQE.isSearchFrameShown)  -- Pass the updated variable
		end)
	else
		RQE.debugLog("RQE.SearchButton is not initialized.")  -- Debug statement
	end


	-- Register "Enter" key event for SearchEditBox
	SearchEditBox:SetScript("OnEnterPressed", function(self)
		self:ClearFocus()  -- remove focus from the edit box
		-- Implement search logic here, likely the same as the click event
	end)


	-------------------------------------------------------
	-- #6b. Retail Objective Tracker Visibility Hook
	-------------------------------------------------------

	-- Hooking the Objective Tracker's OnShow and OnHide events
	ObjectiveTrackerFrame:HookScript("OnShow", function()
		-- The RQE Quest Tracker, not the main RQE window, determines whether the
		-- Blizzard Objective Tracker should be hidden.
		if RQE.EnforceObjectiveTrackerVisibility then
			RQE:EnforceObjectiveTrackerVisibility()
		end
	end)


--------------------------------------------------
-- #7. 🖥️ Objective Tracker Visibility & Frame Coordination
--------------------------------------------------

	-------------------------------------------------------
	-- #7a. Objective Tracker Show, Hide & Toggle Controls
	-------------------------------------------------------

	-- Function to Show the Objective Tracker
	function ShowObjectiveTracker()
		ObjectiveTrackerFrame:Show()
	end


	-- Reapply automatic objective tracker visibility after Blizzard UI updates.
	function HideObjectiveTracker()
		if RQE.EnforceObjectiveTrackerVisibility then RQE:EnforceObjectiveTrackerVisibility() end
		-- Enforces the objective tracker visibility.
		RQE.API.Client.C_Timer.After(0.1, function()
			if RQE.EnforceObjectiveTrackerVisibility then RQE:EnforceObjectiveTrackerVisibility() end
		end)
	end


	-- Function to Hide the RQE Tracker and display the Blizzard Objective Tracker for quests that require Blizzard's Tracker to complete or accept quest
	function RQE:BlizzObjectiveTracker()
		RQE.ToggleBothFramesfromLDB()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Toggles the objective tracker.
		RQE.API.Client.C_Timer.After(0.5, function()
			RQE:ToggleObjectiveTracker()
		end)

		RQE.ReEnableRQEFrames = true
	end


	-- Function to Hide the RQE Tracker and display the Blizzard Objective Tracker for quests that require Blizzard's Tracker to complete or accept quest
	function RQE:TempBlizzObjectiveTracker()
		RQE.ToggleBothFramesfromLDB()

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
		-- Toggles the objective tracker.
		RQE.API.Client.C_Timer.After(0.5, function()
			RQE:ToggleObjectiveTracker()
		end)

		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(10, function()
		-- Toggles the both framesfrom LDB.
		RQE.API.Client.C_Timer.After(10, function()
			RQE.ToggleBothFramesfromLDB()
		end)
	end

	-- Function to Display or Hide the Objective Tracker
	function RQE:ToggleObjectiveTracker()
		-- Previous Blizzard call changed 2026.09.25: if InCombatLockdown() then return end
		if RQE.API.Client.InCombatLockdown() then return end

		-- Scenario mode hands off only while a scenario is active.
		if self.db.profile.mythicScenarioMode and RQE.API.Client.C_Scenario.IsInScenario() then
			if self.RQEQuestFrame and self.RQEQuestFrame:IsShown() then
				self.RQEQuestFrame:Hide()
			end
			ObjectiveTrackerFrame:Show()
			return -- Exit early
		end

		if RQE.db.profile.toggleBlizzObjectiveTracker then
			-- Hide RQE frames and show Blizzard Tracker
			RQE.manualBlizzardTrackerOverride = true
			if RQEFrame and RQEFrame:IsShown() then
				RQEFrame:Hide()
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
				-- Toggles the objective tracker.
				RQE.API.Client.C_Timer.After(0.5, function()
					RQE:ToggleObjectiveTracker()
				end)
			end
			if RQE.RQEQuestFrame and RQE.RQEQuestFrame:IsShown() then
				RQE.RQEQuestFrame:Hide()
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.5, function()
				-- Toggles the objective tracker.
				RQE.API.Client.C_Timer.After(0.5, function()
					RQE:ToggleObjectiveTracker()
				end)
			end
			-- Ensure the Blizzard Objective Tracker is shown
			ObjectiveTrackerFrame:Show()
		else
			print("Showing RQE frames and hiding Blizzard Tracker")
			RQE.manualBlizzardTrackerOverride = nil
			-- Show RQE frames and hide Blizzard Tracker
			if RQEFrame and not RQEFrame:IsShown() then
				RQEFrame:Show()
			end
			if RQE.RQEQuestFrame and not RQE.RQEQuestFrame:IsShown() then
				RQE.RQEQuestFrame:Show()
			end
			-- Ensure the Blizzard Objective Tracker is hidden
			HideObjectiveTracker()
		end
	end


	-- Function to Toggle RQE Frames and Blizzard Objective Tracker
	function RQE:ToggleFramesAndTracker()
		if RQEFrame:IsShown() then
			-- Hide RQE frames
			RQEFrame:Hide()

			-- Previous Blizzard call changed 2026.09.25: C_Map.ClearUserWaypoint()
			RQE.API.Client.C_Map.ClearUserWaypoint()

			-- Check if TomTom is loaded and compatibility is enabled
			-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
			local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
			if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility then
				RQE:ClearRQETomTomWaypoints()
				-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
				-- TomTom.waydb:ResetProfile()
				RQE._currentTomTomUID = nil
			end

			if RQE.MagicButton then
				RQE.MagicButton:Hide()
			end
			RQE.RQEQuestFrame:Hide()
			RQE.isRQEFrameManuallyClosed = true
			RQE.isRQEQuestFrameManuallyClosed = true

			-- Deliberately closing RQE may temporarily show Blizzard's tracker.
			if RQE.db.profile.toggleBlizzObjectiveTracker or not RQE.RQEQuestFrame:IsShown() then
				RQE.manualBlizzardTrackerOverride = true
				ObjectiveTrackerFrame:Show()
			else
				RQE.manualBlizzardTrackerOverride = nil
				ObjectiveTrackerFrame:Hide()
			end
		else
			-- Show RQE frames
			RQE.manualBlizzardTrackerOverride = nil
			RQE:ClearFrameData()
			RQE:ClearWaypointButtonData()
			RQE:ClearSeparateFocusFrame()
			RQEFrame:Show()
			UpdateFrame()

			if RQE.MagicButton then
				RQE.MagicButton:Show()
			end

			if RQE.db.profile.enableQuestFrame then
				RQE.RQEQuestFrame:Show()
			end

			RQE.isRQEFrameManuallyClosed = false
			RQE.isRQEQuestFrameManuallyClosed = false

			RQE:EnforceObjectiveTrackerVisibility()

			-- Check if MagicButton should be visible based on macro body
			RQE.Buttons.UpdateMagicButtonVisibility()
		end
	end


	-- -- Optionally, use OnUpdate for continuous checking
	-- local hideObjectiveTrackerFrame = CreateFrame("Frame")
	-- hideObjectiveTrackerFrame:SetScript("OnUpdate", HideObjectiveTracker)


	-------------------------------------------------------
	-- #7b. Map Hover Visibility Watchdog
	-------------------------------------------------------

	-- OnUpdate function that checks if the map (quest details) are open and if so, it will resist closing the map when hovering over the "W" Button in RQEFrame
	mapRqeFrame:HookScript("OnUpdate", function(self, elapsed)
		-- Previous Blizzard call changed 2026.09.25: local isInInstance, _ = IsInInstance()
		local isInInstance, _ = RQE.API.Client.IsInInstance()
		-- Previous Blizzard call changed 2026.09.25: local isInScenario = C_Scenario.IsInScenario()
		local isInScenario = RQE.API.Client.C_Scenario.IsInScenario()

		if isInInstance or isInScenario then return end

		if not RQE.RQEFrameHover then return end

		timeElapsedRQEMap = timeElapsedRQEMap + elapsed
		if timeElapsedRQEMap > 0.05 then -- Do something every 0.05 seconds
			local isMapOpen = WorldMapFrame:IsShown()
			timeElapsedRQEMap = 0
			if isMapOpen then
				RQE.DontCloseMap = true
			else
				RQE.DontCloseMap = false
			end
		end
	end)
