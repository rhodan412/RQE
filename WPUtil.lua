--[[ 

WPUtil.lua
Waypoint coordinate utilities, hotspot selection, ordered routes, and distance tracking

]]


--------------------------------------------------
-- #1. 🌐 Namespace, State & Dependencies
--------------------------------------------------

	-------------------------------------------------------
	-- #1a. Addon Namespaces & Waypoint State
	-------------------------------------------------------

	RQE = RQE or {}
	RQE.Frame = RQE.Frame or {}
	RQE.Waypoints = RQE.Waypoints or {}

	RQE.WPUtil = RQE.WPUtil or {}
	RQE.WPUtil._hotspotState = RQE.WPUtil._hotspotState or {}
	RQE._snapState = RQE._snapState or { lastX=nil, lastY=nil, lastMap=nil, lastIdx=nil, acc=0 }

	RQE.posX = nil
	RQE.posY = nil

	-------------------------------------------------------
	-- #1b. Distance Library & Forward Declarations
	-------------------------------------------------------

	local HBD = LibStub and LibStub("HereBeDragons-2.0", true)

	-- Forward declarations for locals referenced before their definitions
	local _playerDistanceSqFlexible
	local _dbgEligibleBands
	local _dbgMarkVisited


--------------------------------------------------
-- #2. ⚙️ Hotspot Defaults & Diagnostic Bootstrap
--------------------------------------------------

	-------------------------------------------------------
	-- #2a. Hotspot Selection Defaults
	-------------------------------------------------------

	-- Soft defaults; can be overridden per step or hotspot
	RQE.WPUtil.defaults = RQE.WPUtil.defaults or {
		yardMode = true,		-- prefer yard deltas if helpers exist
		minSwitchYards = 20,	 -- how much closer (yards) to switch targets
		visitedRadius = 80,	 	-- within this many yards => mark band visited
		movementDeltaYards = 8,		-- re-evaluate only if moved at least this much
		evalThrottleSec	= 0.25,		-- evaluate at most 4x/sec
	}


	-------------------------------------------------------
	-- #2b. Bootstrap Diagnostics
	-------------------------------------------------------

	if RQE and RQE.debugLog then
		RQE.debugLog("Message here")
	else
		RQE.debugLog("RQE or RQE.debugLog is not initialized.")
	end


--------------------------------------------------
-- #3. 📍 Manual Waypoint & Step Coordinates
--------------------------------------------------

	-------------------------------------------------------
	-- #3a. Waypoint Button Click Handling
	-------------------------------------------------------

	-- Function to attach the waypoint button handler used to track searched or displayed quest coordinates
	-- Assumes IsWorldMapOpen() reports map visibility and CloseWorldMap() closes it
	RQE.UnknownQuestButtonCalcNTrack = function()
		-- Creates the searched quest waypoint.
		RQE.UnknownQuestButton:SetScript("OnClick", function()
			if not RQEFrame:IsShown() then return end
			if RQE.searchedQuestID
				and tonumber(RQE.searchedQuestID)
					~= tonumber(RQE.API.GetSuperTrackedQuestID()) then
				local questID = RQE.searchedQuestID
				if questID then
					local dbEntry = RQE.getQuestData(questID)
					if dbEntry and dbEntry.location then
						local mapID = tonumber(dbEntry.location.mapID)
						if mapID then
							if RQE.db.profile.debugLevel == "INFO+" then
								print("Calling CreateSearchedQuestWaypoint with:", questID, mapID)
							end
							RQE:CreateSearchedQuestWaypoint(questID, mapID)
							return
						end
					end
				end			
			end

			if RQE.CanRunHybridNavigation and RQE:CanRunHybridNavigation() then
				local manual = RQE.UnknownQuestButton.hybridPlayerPress
				RQE.UnknownQuestButton.hybridPlayerPress = nil
				RQE:ActivateHybridWaypoint(manual)
				return
			end

			if RQE.hoveringOnRQEFrameAndButton then
				if not RQE.db.profile.enableStepControls then
					RQE:StartPeriodicChecks()		-- keeping this in place means that if player is manually tracking a step that differs from what is part of the "automatic" or true step the "W" button won't generate the waypoint for the manually set stepIndex
				end
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Clears the shared helper-and-button hover state after the pointer leaves.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE.hoveringOnRQEFrameAndButton = false
				end)
			end

			local superQuest = RQE.API.GetSuperTrackedQuestID()
			local extractedQuestID
			if RQE.QuestIDText and RQE.QuestIDText:GetText() then
				extractedQuestID = RQE.DisplayedQuestID
			end

			-- Determine questID based on various fallbacks
			local questID = RQE.searchedQuestID or extractedQuestID or superQuest
			local questData = RQE.getQuestData(questID)

			if not questID then
				RQE.debugLog("No QuestID found. Cannot proceed.")
				return
			end

			-- Update the macro if the WaypointButton is physically clicked by the player
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.1, function()
			RQE.API.Client.C_Timer.After(0.1, function()
				RQE.isCheckingMacroContents = true
				local isMacroCorrect = RQE.CheckCurrentMacroContents()

				if isMacroCorrect then
					return
				end

				RQEMacro:CreateMacroForCurrentStep()
				-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0.2, function()
				-- Releases the macro-content inspection guard.
				RQE.API.Client.C_Timer.After(0.2, function()
					RQE.isCheckingMacroContents = false
				end)
			end)

			-- Check if World Map is open
			local isMapOpen = WorldMapFrame:IsShown()

			if not RQE.posX or not RQE.posY then
				if not isMapOpen and RQE.superTrackingChanged then	end
			end

			-- Reset the superTrackingChanged flag
			RQE.superTrackingChanged = false

			-- Call function to create a waypoint using stored coordinates and mapID
			RQE:CreateUnknownQuestWaypoint(questID, RQE.mapID)
		end)
	end


	-------------------------------------------------------
	-- #3b. Current Step Coordinate Resolution
	-------------------------------------------------------

	-- Function to get coordinates for the current stepIndex
	function RQE:GetStepCoordinates(stepIndex)
		local stepIndex
		stepIndex = stepIndex or RQE.AddonSetStepIndex or 1

		local x, y, mapID
		local questID = RQE.API.GetSuperTrackedQuestID()

		if not RQE.API.IsSuperTrackingQuest() or not questID then
			return nil, nil, nil
		end

		-- NEW: prefer multi-hotspot selection if present on the step
		local questData = RQE.getQuestData(questID)
		local step = questData and questData[stepIndex]
		if step and (step.coordinateHotspots or (step.coordinates and step.coordinates[1] and type(step.coordinates[1])=="table")) then
			local smap, sx, sy = RQE.WPUtil.SelectBestHotspot(questID, stepIndex, step)
			if smap and sx and sy then
				x, y, mapID = sx, sy, smap
				if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
					print(("Hotspots selected for step %d: map=%s x=%.4f y=%.4f"):format(stepIndex, tostring(mapID), x, y))
				end
			end
		end

		-- Legacy single-point path (your original behavior), only if no hotspot was used
		if not x then
			if step and step.coordinates and step.coordinates.x and step.coordinates.y and step.coordinates.mapID then
				x = step.coordinates.x / 100
				y = step.coordinates.y / 100
				mapID = step.coordinates.mapID
				if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
					print("Using coordinates from RQEDatabase for stepIndex:", stepIndex)
				end
			else
				-- (everything below is exactly your existing fallback chain)
				if RQE.WPxPos and RQE.API.IsOnQuest(questID) then
					x = RQE.WPxPos; y = RQE.WPyPos; mapID = RQE.WPmapID
					if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
						print("Using coordinates from RQE.WPxyPos for questID:", questID)
					end
				elseif RQE.DatabaseSuperX and not RQE.API.IsOnQuest(questID) then
					x = RQE.DatabaseSuperX; y = RQE.DatabaseSuperY; mapID = RQE.DatabaseSuperMapID
					if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
						print("Using coordinates from DatabaseSuper for questID:", questID)
					end
				elseif (not RQE.DatabaseSuperX and RQE.DatabaseSuperY) or (not RQE.superX or not RQE.superY and RQE.superMapID) then
					x, y, mapID = RQE.GetQuestCoordinates(questID)
					if not (x and y and mapID) then
						-- Previous Blizzard call changed 2026.09.25: mapID, x, y = C_QuestLog.GetNextWaypoint(questID)
						mapID, x, y = RQE.API.Client.C_QuestLog.GetNextWaypoint(questID)
						if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
							print("Fallback to GetNextWaypoint for coordinates for questID:", questID)
						end
					else
						if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
							print("Using coordinates from GetQuestCoordinates for questID:", questID)
						end
					end
				else
					x = RQE.superX; y = RQE.superY; mapID = RQE.superMapID
					if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
						print("Using coordinates from super tracking for questID:", questID)
					end
				end
			end
		end

		-- Save for waypoint
		RQE.WPxPos = x; RQE.WPyPos = y; RQE.WPmapID = mapID

		if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
			print("Final waypoint coordinates - X:", RQE.WPxPos, "Y:", RQE.WPyPos, "MapID:", RQE.WPmapID)
		end

		return x, y, mapID
	end


--------------------------------------------------
-- #4. 🧭 Hotspot Diagnostics & Provider Integration
--------------------------------------------------

	-------------------------------------------------------
	-- #4a. Configuration, Player Position & Distance Helpers
	-------------------------------------------------------

	-- If you expose user options somewhere (RQE.db / RQE.Config), lookup here
	local function _getDefault(k)
		-- Example: prefer config if present (safe-guarded)
		local cfg = RQE.Config and RQE.Config.Hotspots
		if cfg and cfg[k] ~= nil then return cfg[k] end
		return (RQE.WPUtil.defaults and RQE.WPUtil.defaults[k]) or nil
	end


	-- Optional helpers: we try to use your yard math if available, else fall back
	local function _playerMapAndXY()
		if RQE.WPUtil.GetPlayerMapAndXY then
			return RQE.WPUtil.GetPlayerMapAndXY()
		end
		-- Fallback: use retail API if available; returns mapID, x, y (normalized)
		-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
		local mapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit") and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if not mapID then return nil end
		-- Previous Blizzard call changed 2026.09.25: local pos = C_Map.GetPlayerMapPosition(mapID, "player")
		local pos = RQE.API.Client.C_Map.GetPlayerMapPosition(mapID, "player")
		if not pos then return mapID, nil, nil end
		return mapID, pos.x, pos.y
	end


	-- Return squared delta in yards if RQE.WPUtil.DeltaYards exists and map matches.
	-- Else return nil (we'll gracefully handle cross-map / no-yard scenarios).
	local function _playerDistanceSqYards(mapID, x, y)
		local pmid, px, py = _playerMapAndXY()
		if not pmid or pmid ~= mapID or not px or not py then return nil, pmid, px, py end
		if RQE.WPUtil.DeltaYards then
			local dx, dy = RQE.WPUtil.DeltaYards(mapID, px, py, x, y)
			if dx and dy then return (dx*dx + dy*dy), pmid, px, py end
		end
		-- No yard helper available → we can’t produce yards here
		return nil, pmid, px, py
	end


	-------------------------------------------------------
	-- #4b. Hotspot Band Diagnostics
	-------------------------------------------------------

	-- Pretty line for a hotspot (idx + key fields)
	local function _fmtHotspot(idx, h)
		return string.format(
			"#%d p=%d map=%s (%.2f, %.2f) minSwitch=%s visitR=%s",
			idx,
			tonumber(h.priority) or -1,
			tostring(h.mapID),
			(h.x or 0) * 100, (h.y or 0) * 100,
			tostring(h.minSwitchYards or "nil"),
			tostring(h.visitedRadius or "nil")
		)
	end


	-- Debug print tool to show where in band ladder player is (with distances)
	-- /run RQE.WPUtil.DebugDumpBands(C_SuperTrack.GetSuperTrackedQuestID(), RQE.AddonSetStepIndex or 1)
	function RQE.WPUtil.DebugDumpBands(questID, stepIndex)
		local st = RQE.WPUtil._hotspotState[questID] and RQE.WPUtil._hotspotState[questID][stepIndex]
		local step = RQE.getQuestData(questID) and RQE.getQuestData(questID)[stepIndex]
		local norm = step and RQE.WPUtil.NormalizeCoordinates(step)
		if not norm or not norm.hotspots or #norm.hotspots == 0 then print("No hotspots.") return end

		-- Build band → { minD2, unit } and figure target band with current visited set
		local byBand = {}
		for _,h in ipairs(norm.hotspots) do
			local d2, unit = _playerDistanceSqFlexible(h.mapID, h.x, h.y)
			if d2 then
				local b = byBand[h.priority]
				if not b or d2 < b.minD2 then byBand[h.priority] = { minD2 = d2, unit = unit } end
			end
		end

		local visited = (st and st.visited) or {}
		local target
		for _,p in ipairs(norm.priorityBands) do
			if not visited[p] then target = p; break end
		end
		if not target then target = norm.priorityBands[#norm.priorityBands] end

		-- Compose line
		local parts = {}
		for _,p in ipairs(norm.priorityBands) do
			local tag = (p == target) and "[TARGET]" or (visited[p] and "[VISITED]" or "[LOCKED]")
			local b = byBand[p]
			local dist = b and (b.unit == "yards" and string.format(" d=%.0fyd", math.sqrt(b.minD2))
				or string.format(" d~=%.1f%%", math.sqrt(b.minD2)*100)) or ""
			table.insert(parts, string.format("p=%d%s%s", p, tag, dist))
		end
		print(string.format("|cff00ffffRQE(INFO)|r Q%d S%d bands => %s",
			tonumber(questID) or -1, tonumber(stepIndex) or -1, table.concat(parts, "  ")))
	end


	-- Emit once when a band becomes visited
	function _dbgMarkVisited(questID, stepIndex, p, idx, h)
		if not (RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+") then return end
		print(string.format(
			"|cff00ffffRQE(INFO)|r Q%d S%d visited band p=%d via hotspot %s",
			tonumber(questID) or -1, tonumber(stepIndex) or -1, tonumber(p) or -1, _fmtHotspot(idx, h)
		))
	end


	-- Dump current eligible/locked bands (called only when target band changes)
	function _dbgEligibleBands(questID, stepIndex, priorityBands, visitedSet, targetBand)
		if not (RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+") then return end
		local parts = {}
		for p,_ in pairs(priorityBands) do
			local v = visitedSet and visitedSet[p]
			local tag = (p == targetBand) and "[TARGET]" or (v and "[VISITED]" or "[LOCKED]")
			table.insert(parts, string.format("p=%d%s", p, tag))
		end
		table.sort(parts) -- stable-ish print
		print(string.format(
			"|cff00ffffRQE(INFO)|r Q%d S%d bands => %s",
			tonumber(questID) or -1, tonumber(stepIndex) or -1, table.concat(parts, "  ")
		))
	end


	-------------------------------------------------------
	-- #4c. Live Pin Verification & Provider Replacement
	-------------------------------------------------------

	-- A cached coordinate is not proof that its Blizzard map pin still exists.
	-- The same check is shared by hotspots and ordered routes.
	local function BlizzardPinMatches(point)
		-- Previous Blizzard call changed 2026.09.25: if not (point and C_Map and C_Map.GetUserWaypoint) then return false end
		if not (point and C_Map and RQE.API.ResolveClientAPI("C_Map.GetUserWaypoint")) then return false end
		-- Previous Blizzard call changed 2026.09.25: local pin = C_Map.GetUserWaypoint()
		local pin = RQE.API.Client.C_Map.GetUserWaypoint()
		local pos = pin and pin.position
		if not (pin and pin.uiMapID == point.mapID and pos) then return false end
		local x, y
		if pos.GetXY then x, y = pos:GetXY()
		else x, y = pos.x, pos.y end
		return x and y and math.abs(x - point.x) < 1e-4
			and math.abs(y - point.y) < 1e-4 or false
	end

	-- Removes only the TomTom waypoints that RQE created, replacing the previous
	-- TomTom.waydb:ResetProfile() calls that deleted every TomTom waypoint (the
	-- player's own and other addons'). RQE marks its waypoints with from = "RQE";
	-- TomTom keeps that in a separate field from the title, so the arrow text is
	-- unchanged and the tag shows only as "From: RQE" in TomTom's map pin tooltip.
	function RQE:ClearRQETomTomWaypoints()
		if not (TomTom and TomTom.RemoveWaypoint) then return end

		-- Collect first: RemoveWaypoint edits TomTom.waypoints while it is iterated
		local owned = {}
		if type(TomTom.waypoints) == "table" then
			for _, entries in pairs(TomTom.waypoints) do
				if type(entries) == "table" then
					for _, waypoint in pairs(entries) do
						if type(waypoint) == "table" and waypoint.from == "RQE" then
							owned[#owned + 1] = waypoint
						end
					end
				end
			end
		end

		-- The last RQE waypoint is also removed by its UID, in case this TomTom
		-- version does not expose TomTom.waypoints. A nearest-flight-master
		-- waypoint is skipped: it stays until the player lands after the taxi ride.
		local current = RQE._currentTomTomUID
		local removeCurrent = type(current) == "table" and current.from ~= RQE.TomTomFlightMasterTag
		if removeCurrent then
			owned[#owned + 1] = current
		end
		-- Previous code (commented out 2026.10.30): also removed the flight master waypoint when it was the current UID
		-- if type(RQE._currentTomTomUID) == "table" then
		-- 	owned[#owned + 1] = RQE._currentTomTomUID
		-- end

		for _, uid in ipairs(owned) do
			pcall(TomTom.RemoveWaypoint, TomTom, uid)
		end
		if removeCurrent then RQE._currentTomTomUID = nil end
		-- Previous code (commented out 2026.10.30): cleared the current UID even when it was the flight master waypoint
		-- RQE._currentTomTomUID = nil
	end

	-- Tag for the "Set Waypoint to Closest Flight Master" waypoint. It is kept apart
	-- from "RQE" so quest waypoint clears leave it alone; only
	-- ReleaseManualFlightMasterWaypoint removes it.
	RQE.TomTomFlightMasterTag = "RQE_FlightMaster"

	-- Removes the nearest-flight-master waypoint and ends its protection, so quest
	-- waypoints can be created again. PLAYER_CONTROL_LOST clears it immediately;
	-- landing/login cleanup remains a fallback. Explicitly choosing another
	-- destination also releases it. Quest pins tagged "RQE" and user pins are preserved.
	-- Previous comment (updated 2026.10.31): cleanup waited for landing after a taxi ride.
	function RQE:ReleaseManualFlightMasterWaypoint()
		local hadFlightMaster = self.ManualFlightMasterWaypointMapID ~= nil
			or self.ManualFlightMasterWaypointUID ~= nil

		if TomTom and TomTom.RemoveWaypoint then
			-- Collect first: RemoveWaypoint edits TomTom.waypoints while it is iterated
			local owned = {}
			if type(TomTom.waypoints) == "table" then
				for _, entries in pairs(TomTom.waypoints) do
					if type(entries) == "table" then
						for _, waypoint in pairs(entries) do
							if type(waypoint) == "table" and waypoint.from == self.TomTomFlightMasterTag then
								owned[#owned + 1] = waypoint
							end
						end
					end
				end
			end
			-- TomTom can return an existing pin for matching coordinates/title. Its tag,
			-- not a cached reference or visible name, decides whether RQE owns this pin.
			if type(self.ManualFlightMasterWaypointUID) == "table"
				and self.ManualFlightMasterWaypointUID.from == self.TomTomFlightMasterTag then
				owned[#owned + 1] = self.ManualFlightMasterWaypointUID
			end
			-- Previous code (commented out 2026.10.31): trusted the cached UID even when its tag belonged to another waypoint
			-- if type(self.ManualFlightMasterWaypointUID) == "table" then
				-- owned[#owned + 1] = self.ManualFlightMasterWaypointUID
			-- end
			for _, uid in ipairs(owned) do
				pcall(TomTom.RemoveWaypoint, TomTom, uid)
				if self._currentTomTomUID == uid then self._currentTomTomUID = nil end
			end
		end

		-- Without TomTom the flight master used Blizzard's user waypoint; clear it
		-- only when it is still the flight master pin
		if self.ManualFlightMasterWaypointUsesBlizzard and self.ManualFlightMasterWaypointMapID then
			local pin = C_Map and RQE.API.ResolveClientAPI("C_Map.GetUserWaypoint")
				and RQE.API.Client.C_Map.GetUserWaypoint()
			local pos = pin and pin.position
			local x, y
			if pos then
				if pos.GetXY then x, y = pos:GetXY() else x, y = pos.x, pos.y end
			end
			if pin and pin.uiMapID == self.ManualFlightMasterWaypointMapID and x and y
				and self.ManualFlightMasterWaypointX and self.ManualFlightMasterWaypointY
				and math.abs(x - self.ManualFlightMasterWaypointX) < 1e-4
				and math.abs(y - self.ManualFlightMasterWaypointY) < 1e-4 then
				RQE.API.Client.C_Map.ClearUserWaypoint()
			end
		end

		self.ManualFlightMasterWaypointMapID = nil
		self.ManualFlightMasterWaypointQuestID = nil
		self.ManualFlightMasterWaypointStepIndex = nil
		self.ManualFlightMasterWaypointUID = nil
		self.ManualFlightMasterWaypointUsesBlizzard = nil
		self.ManualFlightMasterWaypointX = nil
		self.ManualFlightMasterWaypointY = nil
		self.ManualFlightMasterWaypointTitle = nil
		self.NearestFlightMasterSet = false
		if hadFlightMaster then self._lastWP = nil end
	end

	-- Centralized replace helper for TomTom/Blizzard pins
	function RQE.Waypoints:Replace(mapID, xNorm, yNorm, title, options)
		-- A manually clicked coordblock owns the current quest waypoint until
		-- quest, map, or step context changes; automatic replacements must not
		-- clear its TomTom arrow or Blizzard pin.
		if not RQE._settingCoordOrderWaypoint and not RQE._settingManualFlightMasterWaypoint
			and RQE:IsCoordblockWaypointProtected() then return end
		if not RQEFrame:IsShown() then return end

		-- Normalize safety: require valid waypoint data
		if not RQE:IsValidWaypointCoord(xNorm, yNorm, mapID) then
			if RQE.db.profile.debugLevel == "INFO+" then
				print("|cffffff00[RQE]|r Blocked invalid waypoint replacement:", tostring(xNorm), tostring(yNorm), tostring(mapID))
			end
			return
		end

		if xNorm > 1 or yNorm > 1 then
			-- If percent slipped through, normalize
			xNorm, yNorm = xNorm / 100, yNorm / 100
		end

		-- Remove previous TomTom waypoint (if any)
		-- Previous Blizzard call changed 2026.09.25: local _, isTomTomLoaded = C_AddOns.IsAddOnLoaded("TomTom")
		local _, isTomTomLoaded = RQE.API.Client.C_AddOns.IsAddOnLoaded("TomTom")
		local hybrid = RQE.CanRunHybridNavigation and RQE:CanRunHybridNavigation()
		local previous = RQE._lastWP
		-- Hybrid upkeep may resolve the same portal repeatedly. Keep its live pin instead of clearing it first.
		if hybrid and not options and not RQE._settingManualFlightMasterWaypoint
			and isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility
			and TomTom and TomTom.WaypointExists and RQE._currentTomTomUID
			and previous and previous.mapID == mapID and previous.title == title
			and math.abs(previous.x - xNorm) < 1e-4 and math.abs(previous.y - yNorm) < 1e-4
			and TomTom:WaypointExists(mapID, xNorm, yNorm, title) then
			return RQE._currentTomTomUID, false
		end
		if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility then
			if RQE._currentTomTomUID and TomTom and TomTom.RemoveWaypoint then
				TomTom:RemoveWaypoint(RQE._currentTomTomUID)
				RQE._currentTomTomUID = nil
			elseif RQE._currentTomTomUID and TomTom and TomTom.ClearWaypoint then
				-- older TomTom fallback
				TomTom:ClearWaypoint(nil, RQE._currentTomTomUID)
				RQE._currentTomTomUID = nil
			end
		end

		-- Clear Blizzard user pin (keeps the in-game map nice & tidy)
		-- Previous Blizzard call changed 2026.09.25: if C_Map and C_Map.ClearUserWaypoint then
		if C_Map and RQE.API.ResolveClientAPI("C_Map.ClearUserWaypoint") then
			-- Previous Blizzard call changed 2026.09.25: C_Map.ClearUserWaypoint()
			RQE.API.Client.C_Map.ClearUserWaypoint()
		end

		local uid
		local usedBlizzardPin = false

		-- Add TomTom waypoint
		if isTomTomLoaded and RQE.db.profile.enableTomTomCompatibility and TomTom then
			if TomTom.waydb and TomTom.waydb.ResetProfile then
				RQE:ClearRQETomTomWaypoints()
				-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
				-- TomTom.waydb:ResetProfile()
			end

			if TomTom.AddWaypoint then
				-- The nearest-flight-master waypoint gets its own tag so quest waypoint
				-- clears leave it alone; PLAYER_CONTROL_LOST releases it by its hidden tag
				local waypointTag = RQE._settingManualFlightMasterWaypoint and RQE.TomTomFlightMasterTag or "RQE"
				local waypointOptions = { title = title, from = waypointTag, minimap = true, world = true }
				-- Previous code (commented out 2026.10.30): tagged every waypoint from = "RQE"
				-- local waypointOptions = { title = title, from = "RQE", minimap = true, world = true }
				if options then
					-- Ordered routes are advanced by RQE at their own visitedRadius;
					-- TomTom must not clear the current point at its larger default radius.
					waypointOptions.cleardistance = options.cleardistance
					waypointOptions.arrivaldistance = options.arrivaldistance
					waypointOptions.persistent = options.persistent
				end
				uid = TomTom:AddWaypoint(mapID, xNorm, yNorm, waypointOptions)
				RQE._currentTomTomUID = uid
			end
		end

		-- Ordered chains also need a map waypoint when TomTom is disabled. Do
		-- not supertrack this user pin, which would hide the owning quest ID.
		if options and RQE._settingCoordOrderWaypoint and not uid
			-- Previous Blizzard call changed 2026.09.25: and C_Map and C_Map.SetUserWaypoint then
			and C_Map and RQE.API.ResolveClientAPI("C_Map.SetUserWaypoint") then
			local pin = UiMapPoint and UiMapPoint.CreateFromCoordinates
				and UiMapPoint.CreateFromCoordinates(mapID, xNorm, yNorm)
			if not pin and CreateVector2D then
				pin = { uiMapID = mapID, position = CreateVector2D(xNorm, yNorm), name = title }
			end
			if pin then
				-- Previous Blizzard call changed 2026.09.25: C_Map.SetUserWaypoint(pin)
				RQE.API.Client.C_Map.SetUserWaypoint(pin)
				-- Previous Blizzard call changed 2026.09.25: usedBlizzardPin = not C_Map.GetUserWaypoint
				usedBlizzardPin = not RQE.API.ResolveClientAPI("C_Map.GetUserWaypoint")
					or BlizzardPinMatches({ mapID = mapID, x = xNorm, y = yNorm })
			end
		end
		if hybrid and uid then
			RQE._lastWP = { mapID = mapID, x = xNorm, y = yNorm, title = title }
		end
		return uid, usedBlizzardPin
	end


	-------------------------------------------------------
	-- #4d. Super-Tracked Hotspot Installation
	-------------------------------------------------------

	-- Ensures the arrow points at the *current* chosen hotspot; switches only if the chosen index changed
	function RQE:EnsureWaypointForSupertracked()
		-- The displayed search owns navigation while the old log quest remains supertracked.
		-- Previous code (commented out 2026.11.09): limited preview ownership to Retail.
		-- if RQE.IsRetail and RQE.CanNavigateSearchedQuestSteps
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then return true end
		if self:IsCoordblockWaypointProtected() then return end
		if not RQEFrame:IsShown() then return end

		if not RQE.API.IsSuperTrackingQuest() then return end
		local questID = RQE.API.GetSuperTrackedQuestID()
		if not questID then return end

		local stepIndex = tonumber(RQE.AddonSetStepIndex or RQE.CurrentDisplayedStepIndex) or 1
		local questData = RQE.getQuestData and RQE.getQuestData(questID)
		local step = questData and questData[stepIndex]
		if not step then return end

		-- Ask selector which hotspot is “best” *right now*
		local mapID, xNorm, yNorm, idx = RQE.WPUtil.SelectBestHotspot(questID, stepIndex, step)
		-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit
		local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit")
			-- Previous Blizzard call changed 2026.09.25: and C_Map.GetBestMapForUnit("player")
			and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if playerMapID and mapID ~= playerMapID then
			local localMap, localX, localY = RQE.WPUtil.GetSameMapHotspot
				and RQE.WPUtil.GetSameMapHotspot(questID, stepIndex, playerMapID)
			if localMap then
				mapID, xNorm, yNorm, idx = localMap, localX, localY, 0
			else
				-- Previous Blizzard call changed 2026.09.25: local direction = C_QuestLog and C_QuestLog.GetNextWaypointText
				local direction = C_QuestLog and RQE.API.ResolveClientAPI("C_QuestLog.GetNextWaypointText")
					-- Previous Blizzard call changed 2026.09.25: and C_QuestLog.GetNextWaypointText(questID)
					and RQE.API.Client.C_QuestLog.GetNextWaypointText(questID)
				if direction and direction ~= "" then return end
			end
		end
		if not (mapID and xNorm and yNorm and idx) then
			-- fallback to legacy single coords
			if step.coordinates and step.coordinates.x and step.coordinates.y and step.coordinates.mapID then
				mapID = step.coordinates.mapID
				xNorm, yNorm = step.coordinates.x / 100, step.coordinates.y / 100
				idx = 0
			else
				return
			end
		end
		local localHotspotMap = RQE.WPUtil.GetSameMapHotspot
			and RQE.WPUtil.GetSameMapHotspot(questID, stepIndex, playerMapID)
		local sameMapHotspot = localHotspotMap and localHotspotMap == mapID
			and mapID == playerMapID
		local hybrid = self.CanRunHybridNavigation and self:CanRunHybridNavigation()
		local ttl
		if hybrid then
			RQE._currentHotspotIdx = idx
			ttl = RQE:GetWaypointTitle(questID, mapID, xNorm, yNorm)
		end

		-- Don’t touch the waypoint if we’re still targeting the same hotspot
		if (RQE._currentHotspotIdx == idx or hybrid) and RQE._lastWP and
		   RQE._lastWP.mapID == mapID and
		   math.abs(RQE._lastWP.x - xNorm) < 1e-4 and
		   math.abs(RQE._lastWP.y - yNorm) < 1e-4 then
			-- Hybrid must verify all coordinate formats after arrival can remove a provider's pin.
			if not sameMapHotspot and not hybrid then
				return true
			elseif not hybrid or RQE._lastWP.title == ttl then
				if TomTom and TomTom.AddWaypoint then
					if (TomTom.WaypointExists
						and TomTom:WaypointExists(mapID, xNorm, yNorm, RQE._lastWP.title))
						or (not TomTom.WaypointExists and self._currentTomTomUID) then
						return true
					end
				elseif Nx and Nx.WaypointAdd then
					return true
				elseif BlizzardPinMatches({ mapID = mapID, x = xNorm, y = yNorm }) then
					return true
				end
			end
			-- The low-level creator also skips cached duplicate coordinates. Forget
			-- a vanished point or changed Hybrid label so the creator can reinstall it.
			RQE._lastWP = nil
			if TomTom and TomTom.AddWaypoint then self._currentTomTomUID = nil end
		end

		-- Switch: replace the live waypoint
		RQE._currentHotspotIdx = idx
		ttl = ttl or RQE:GetWaypointTitle(RQE.API.GetSuperTrackedQuestID(), mapID, xNorm, yNorm)
		local created = RQE:CreateWaypoint(xNorm, yNorm, mapID, ttl)
		if created then
			if TomTom and TomTom.AddWaypoint then self._currentTomTomUID = created end
			return true
		end
		-- When neither direct TomTom nor Carbonite creator is available, a
		-- current-map DB hotspot still needs a real waypoint. A normal Blizzard
		-- pin keeps the quest itself supertracked for later routing decisions.
		if sameMapHotspot and not (TomTom and TomTom.AddWaypoint)
			and not (Nx and Nx.WaypointAdd)
			-- Previous Blizzard call changed 2026.09.25: and C_Map and C_Map.SetUserWaypoint then
			and C_Map and RQE.API.ResolveClientAPI("C_Map.SetUserWaypoint") then
			local pin = UiMapPoint and UiMapPoint.CreateFromCoordinates
				and UiMapPoint.CreateFromCoordinates(mapID, xNorm, yNorm)
			if not pin and CreateVector2D then
				pin = { uiMapID = mapID, position = CreateVector2D(xNorm, yNorm), name = ttl }
			end
			if pin then
				-- Previous Blizzard call changed 2026.09.25: C_Map.SetUserWaypoint(pin)
				RQE.API.Client.C_Map.SetUserWaypoint(pin)
				self._lastWP = { mapID = mapID, x = xNorm, y = yNorm, title = ttl }
				-- Previous Blizzard call changed 2026.09.25: return not C_Map.GetUserWaypoint
				return not RQE.API.ResolveClientAPI("C_Map.GetUserWaypoint")
					or BlizzardPinMatches({ mapID = mapID, x = xNorm, y = yNorm })
			end
		end
		return false
	end


--------------------------------------------------
-- #5. 🎯 Hotspot Normalization, State & Selection
--------------------------------------------------

	-------------------------------------------------------
	-- #5a. Coordinate Normalization & Priority Bands
	-------------------------------------------------------

	-- Normalize either:
	-- step.coordinates = { x=.., y=.., mapID=.. } (legacy)
	-- step.coordinates = { {..}, {..}, ... } 		(multi, if you ever store it here)
	-- step.coordinateHotspots = { {..}, {..}, ... } 	(preferred multi key)
	function RQE.WPUtil.NormalizeCoordinates(step)
		if not step then return nil end
		local raw = step.coordinateHotspots or step.coordinates
		if not raw then return nil end

		-- Resolve step-level defaults
		local yardMode = (step.yardMode ~= nil) and step.yardMode or _getDefault("yardMode")
		local stepMinSwitchYards = tonumber(step.minSwitchYards) or _getDefault("minSwitchYards") or 20
		local stepVisitedRadius	= tonumber(step.visitedRadius) or _getDefault("visitedRadius") or 80

		local hotspots = {}
		local isArray = (type(raw) == "table" and raw[1] ~= nil and type(raw[1]) == "table")

		if (not isArray) and type(raw) == "table" and raw.x then
			-- Legacy: one point; DB x/y are likely 0-100 style → normalize to 0-1 here
			table.insert(hotspots, {
				x = tonumber(raw.x) and (tonumber(raw.x) / 100) or nil,
				y = tonumber(raw.y) and (tonumber(raw.y) / 100) or nil,
				mapID = raw.mapID,
				continentID = raw.continentID,
				wayText = raw.wayText,
				priority = tonumber(raw.priorityBias) or 1,
				minSwitchYards = tonumber(raw.minSwitchYards) or stepMinSwitchYards,
				visitedRadius = tonumber(raw.visitedRadius) or stepVisitedRadius,
				__authorIndex = 1,
			})
		else
			-- Multi: accept values as in DB; convert x/y from 0-100 to 0-1 for waypoints
			for i,pt in ipairs(raw) do
				table.insert(hotspots, {
					x = tonumber(pt.x) and (tonumber(pt.x) / 100) or nil,
					y = tonumber(pt.y) and (tonumber(pt.y) / 100) or nil,
					mapID = pt.mapID,
					continentID = pt.continentID,
					wayText = pt.wayText,
					priority = tonumber(pt.priorityBias) or 1,
					minSwitchYards = tonumber(pt.minSwitchYards) or stepMinSwitchYards,
					visitedRadius = tonumber(pt.visitedRadius) or stepVisitedRadius,
					oI = pt.oI, -- carry through if present
					__authorIndex = i,
				})
			end
		end

		-- Sort by (priority asc, authoring order)
		table.sort(hotspots, function(a,b)
			if a.priority ~= b.priority then return a.priority < b.priority end
			return a.__authorIndex < b.__authorIndex
		end)

		-- Collect bands (priorities)
		local bandSet, bands, maps = {}, {}, {}
		for _,h in ipairs(hotspots) do
			if h.priority then bandSet[h.priority] = true end
			if h.mapID then maps[h.mapID] = true end
		end
		for p,_ in pairs(bandSet) do table.insert(bands, p) end
		table.sort(bands)

		return {
			hotspots = hotspots,
			defaults = {
				yardMode = yardMode and true or false,
				minSwitchYards = stepMinSwitchYards,
				visitedRadius = stepVisitedRadius,
				movementDeltaYards = _getDefault("movementDeltaYards") or 8,
				evalThrottleSec = _getDefault("evalThrottleSec") or 0.25,
			},
			priorityBands = bands,
			maps = maps,
		}
	end


	-------------------------------------------------------
	-- #5b. Per-Step State & Distance Provider
	-------------------------------------------------------

	-- Internal per-step state
	local function _stateFor(questID, stepIndex)
		RQE.WPUtil._hotspotState[questID] = RQE.WPUtil._hotspotState[questID] or {}
		local st = RQE.WPUtil._hotspotState[questID][stepIndex]
		if not st then
			st = {
				-- visitedBands = {},	-- [priority] = true once visited
				-- currentIdx = nil, -- index into normalized hotspot list
				-- lastEval = { t=0, mapID=nil, px=nil, py=nil },
				visited = {},			 -- p=>true after visit (your new table name)
				currentIdx = nil,
				lastEval = { t=0, mapID=nil, px=nil, py=nil },
				questID = questID,		-- << add
				stepIndex = stepIndex,	-- << add
				_lastTargetBand = nil,	-- << for debug change detection
			}
			RQE.WPUtil._hotspotState[questID][stepIndex] = st
		end
		return st
	end


	-- Yard math via HereBeDragons (if present)
	-- Tries to resolve HBD once and cache it.
	local function _getHBD()
		if RQE._HBD ~= nil then return RQE._HBD end
		local HBD = nil
		if LibStub then
			HBD = LibStub("HereBeDragons-2.0", true)
		end
		-- TomTom ships HBD too; some builds expose it directly
		if not HBD and TomTom and TomTom.HBD then
			HBD = TomTom.HBD
		end
		RQE._HBD = HBD or false
		return RQE._HBD or nil
	end


	-------------------------------------------------------
	-- #5c. Objective-Based Hotspot Eligibility
	-------------------------------------------------------

	-- Check if an objective is complete
	local function IsObjectiveComplete(questID, objectiveIndex)
		if not questID or not objectiveIndex then return false end
		local objectives = RQE.API.GetQuestObjectives(questID)
		if not objectives or not objectives[objectiveIndex] then return false end
		return objectives[objectiveIndex].finished
	end


	-- Filter hotspots so completed objectives are excluded
	local function FilterEligibleHotspots(questID, hotspots)
		local results = {}
		for _, hs in ipairs(hotspots) do
			if hs.oI then
				if not IsObjectiveComplete(questID, hs.oI) then
					table.insert(results, hs)
				end
			else
				table.insert(results, hs) -- always include if no objectiveIndex
			end
		end
		return results
	end


	-------------------------------------------------------
	-- #5d. Yard-Distance Translation
	-------------------------------------------------------

	-- Returns dx, dy in YARDS between two points on the SAME map.
	-- Args are normalized 0–1 coordinates.
	-- World distance in yards^2 between two zone points.
	-- Returns dx, dy in yards (not normalized), or nil if we can't translate.
	local function _zoneDeltaYards(zm, zx, zy, zm2, zx2, zy2)
		if not (HBD and zm and zx and zy and zm2 and zx2 and zy2) then return nil end
		-- Translate both points into the same world space and measure
		local wx1, wy1 = HBD:GetWorldCoordinatesFromZone(zx, zy, zm)
		local wx2, wy2 = HBD:GetWorldCoordinatesFromZone(zx2, zy2, zm2)
		if not (wx1 and wy1 and wx2 and wy2) then return nil end
		return (wx2 - wx1), (wy2 - wy1)
	end

	-- Public adapter used by the rest of the file (kept for readability elsewhere)
	function RQE.WPUtil.DeltaYards(zm, x1, y1, x2, y2)
		return _zoneDeltaYards(zm, x1, y1, zm, x2, y2)
	end

	-------------------------------------------------------
	-- #5e. Visited Bands & Selection Frontier
	-------------------------------------------------------

	-- Mark current target band as visited if player is within its visitedRadius
	local function _updateVisitedBands(st, norm)
		-- st.currentIdx is the hotspot we’re currently targeting
		local idx = st.currentIdx
		if not idx then return end
		local h = norm.hotspots[idx]
		if not h then return end

		local d2, unit = _playerDistanceSqFlexible(h.mapID, h.x, h.y)
		if not d2 then return end

		-- threshold in yards if we have them; otherwise use a conservative normalized fallback
		local thresholdYards = h.visitedRadius or norm.defaults.visitedRadius or 80

		if unit == "yards" then
			if d2 <= (thresholdYards * thresholdYards) then
				st.visited = st.visited or {}
				if not st.visited[h.priority] then
					st.visited[h.priority] = true
					_dbgMarkVisited(st.questID, st.stepIndex, h.priority, idx, h)
				end
			end
		else
			-- Normalized fallback: only mark if extremely close (about 0.25% of the map)
			-- This avoids premature unlocks when we don’t have yard math.
			local normThresh = 0.0025
			if d2 <= (normThresh * normThresh) then
				st.visited = st.visited or {}
				if not st.visited[h.priority] then
					st.visited[h.priority] = true
					_dbgMarkVisited(st.questID, st.stepIndex, h.priority, idx, h)
				end
			end
		end

		if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
			if unit == "yards" then
				print(string.format("|cff00ffffRQE(INFO)|r visitCheck unit=yards d=%.1f (radius=%.1f)",
					math.sqrt(d2), thresholdYards))
			else
				print(string.format("|cff00ffffRQE(INFO)|r visitCheck unit=norm d~=%.2f%% (norm fallback)",
					math.sqrt(d2) * 100))
			end
		end

		if RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
			print(string.format("|cff00ffffRQE(INFO)|r visitCheck unit=%s d=%.1f",
				unit or "nil", (unit=="yards" and math.sqrt(d2) or math.sqrt(d2)*100)))
		end
	end


	-- Return a set of bands eligible for selection:
	--   • all already-visited bands stay eligible
	--   • plus the next not-yet-visited band (the “frontier”)
	local function _eligibleBands(st, priorityBands)
		-- priorityBands is a sorted array (NormalizeCoordinates guarantees this)
		if not priorityBands or #priorityBands == 0 then return {} end

		local visited = st.visited or {}

		-- 1) Find the next frontier band (lowest p that is NOT visited)
		local frontier
		for _, p in ipairs(priorityBands) do
			if not visited[p] then
				frontier = p
				break
			end
		end
		-- If all are visited, keep the highest band as the "frontier"
		if not frontier then frontier = priorityBands[#priorityBands] end

		-- 2) Allow all visited bands + the frontier band
		local allowed = {}
		for _, p in ipairs(priorityBands) do
			if visited[p] then
				allowed[p] = true
			end
		end
		allowed[frontier] = true

		-- Optional debug (prints once per change)
		if st._lastTargetBand ~= frontier and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
			_dbgEligibleBands(st.questID, st.stepIndex, priorityBands, visited, frontier)
		end
		st._lastTargetBand = frontier

		return allowed
	end


	-------------------------------------------------------
	-- #5f. Flexible Distance & Best-Hotspot Selection
	-------------------------------------------------------

	-- Returns squared distance and unit tag: "yards" or "norm"
	function _playerDistanceSqFlexible(hmap, hx, hy)
		local pmid, px, py = _playerMapAndXY()
		if not pmid or not px or not py then return nil end

		-- Same-map first choice = yards via HBD
		if pmid == hmap and HBD then
			local dx, dy = RQE.WPUtil.DeltaYards(hmap, px, py, hx, hy)
			if dx and dy then return dx*dx + dy*dy, "yards" end
		end

		-- Fallbacks
		if pmid == hmap then
			local dx, dy = px - hx, py - hy
			return dx*dx + dy*dy, "norm"
		else
			-- cross-map: only yards makes sense
			if HBD then
				local dx, dy = _zoneDeltaYards(pmid, px, py, hmap, hx, hy)
				if dx and dy then return dx*dx + dy*dy, "yards" end
			end
		end
		return nil
	end


	-- Decide the best hotspot for a quest/step, honoring bands + yard delta switching
	-- Returns: mapID, x (0-1), y (0-1), chosenIndex
	function RQE.WPUtil.SelectBestHotspot(questID, stepIndex, step)
		local norm = RQE.WPUtil.NormalizeCoordinates(step)
		if not norm or not norm.hotspots or #norm.hotspots == 0 then return nil end
		local st = _stateFor(questID, stepIndex)
		local hybrid = RQE.CanRunHybridNavigation and RQE:CanRunHybridNavigation()

		-- Filter out completed-objective hotspots if oI is present
		norm.hotspots = FilterEligibleHotspots(questID, norm.hotspots)
		if not norm.hotspots or #norm.hotspots == 0 then return nil end

		-- Ensure st.currentIdx is still valid after filtering
		if st.currentIdx then
			local cur = norm.hotspots[st.currentIdx]
			if not cur then
				if RQE.db.profile.debugLevel == "INFO+" then
					print("DEBUG: st.currentIdx was invalid, resetting it")
				end
				st.currentIdx = nil
			else
				-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
				local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
				if playerMapID and cur.mapID and cur.mapID ~= playerMapID then
					if RQE.db.profile.debugLevel == "INFO+" then
						print("DEBUG: st.currentIdx mapID", cur.mapID, "does not match player map", playerMapID, "- resetting it")
					end
					st.currentIdx = nil
				end
			end
		end

		-- Rebuild priorityBands from filtered hotspots
		local bandSet, bands = {}, {}
		for _,h in ipairs(norm.hotspots) do
			if h.priority then bandSet[h.priority] = true end
		end
		for p,_ in pairs(bandSet) do table.insert(bands, p) end
		table.sort(bands)
		norm.priorityBands = bands

		-- Throttle by time + movement (only if we can measure movement in yards)
		-- Previous Blizzard call changed 2026.09.25: local now = GetTime and GetTime() or 0
		local now = RQE.API.ResolveClientAPI("GetTime") and RQE.API.Client.GetTime() or 0
		local throttled = (now - (st.lastEval.t or 0)) < norm.defaults.evalThrottleSec
		local movedFar = true
		do
			local pmid, px, py = _playerMapAndXY()
			local last = st.lastEval
			if throttled and pmid and last.mapID == pmid and last.px and last.py and px and py and RQE.WPUtil.DeltaYards then
				local dx, dy = RQE.WPUtil.DeltaYards(pmid, last.px, last.py, px, py)
				if dx and dy then
					local moved = math.sqrt(dx*dx + dy*dy)
					movedFar = moved >= norm.defaults.movementDeltaYards
				end
			end
		end
		if throttled and not movedFar and st.currentIdx then
			local c = norm.hotspots[st.currentIdx]
			-- Preserve the selected continent's identity during repeated Hybrid upkeep.
			return c.mapID or (hybrid and c.continentID or nil), c.x, c.y, st.currentIdx
		end

		-- Update visited bands based on proximity to current target
		_updateVisitedBands(st, norm)

		local eligibleBands = _eligibleBands(st, norm.priorityBands)
		local curIdx = st.currentIdx
		local curD2 = nil
		if curIdx then
			local cur = norm.hotspots[curIdx]
			curD2 = cur and _playerDistanceSqYards(cur.mapID, cur.x, cur.y) or nil
		end

		-- If we don't currently have a target, strongly prefer a same-map hotspot.
		-- This avoids cross-map ambiguity when yard math isn't available.
		if not st.currentIdx then
			local pmid, px, py = _playerMapAndXY()
			if pmid and px and py then
				local bestIdx, bestD2
				for idx, h in ipairs(norm.hotspots) do
					if h.mapID == pmid and eligibleBands[h.priority] then
						local d2 = _playerDistanceSqFlexible(h.mapID, h.x, h.y)
						if d2 then
							if not bestD2 or d2 < bestD2 then
								bestIdx, bestD2 = idx, d2
							end
						elseif not bestIdx then
							bestIdx = idx
						end
					end
				end
				if bestIdx then
					st.currentIdx = bestIdx
					-- Previous Blizzard call changed 2026.09.25: local now = GetTime and GetTime() or 0
					local now = RQE.API.ResolveClientAPI("GetTime") and RQE.API.Client.GetTime() or 0
					st.lastEval.t, st.lastEval.mapID, st.lastEval.px, st.lastEval.py = now, pmid, px, py

					-- DEBUG (INFO): first selection
					if RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
						local h = norm.hotspots[bestIdx]
						print(string.format(
							"|cff00ffffRQE(INFO)|r Q%d S%d select initial target %s",
							st.questID or -1, st.stepIndex or -1, _fmtHotspot(bestIdx, h)
						))
					end

					local c = norm.hotspots[bestIdx]
					return c.mapID, c.x, c.y, bestIdx
				end

				-- 🔽 ContinentID fallback if no same-map hotspot matched
				-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
				local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
				if playerMapID then
					-- climb to continent
					local continentID, continentName
					local m = playerMapID
					while m do
						-- Previous Blizzard call changed 2026.09.25: local info = C_Map.GetMapInfo(m)
						local info = RQE.API.Client.C_Map.GetMapInfo(m)
						if not info then break end
						if info.mapType == 2 then
							continentID, continentName = info.mapID, info.name
							break
						end
						m = info.parentMapID
					end

					if continentID then
						if RQE.db.profile.debugLevel == "INFO+" then
							print("DEBUG: Player is on continent", continentName, continentID)
						end
						for idx, h in ipairs(norm.hotspots) do
							if h.continentID and h.continentID == continentID and (not h.priority or eligibleBands[h.priority]) then
								if RQE.db.profile.debugLevel == "INFO+" then
									print("DEBUG: Using continent hotspot idx", idx, "x", h.x, "y", h.y)
								end
								st.currentIdx = idx
								st.lastEval.t, st.lastEval.mapID, st.lastEval.px, st.lastEval.py = now, playerMapID, nil, nil
								return h.continentID, h.x, h.y, idx
							end
						end
					end
				end
			end
		end

		-- Scan for best candidate
		local bestIdx, bestD2, bestBand, bestUnit
		for idx, h in ipairs(norm.hotspots) do
			if eligibleBands[h.priority] then
				local d2, unit = _playerDistanceSqFlexible(h.mapID, h.x, h.y)
				if d2 then
					if not bestD2 or d2 < bestD2 or (d2 == bestD2 and (h.priority < bestBand or (h.priority == bestBand and h.__authorIndex < norm.hotspots[bestIdx].__authorIndex))) then
						bestIdx, bestD2, bestBand, bestUnit = idx, d2, h.priority, unit
					end
				else
					-- Cross-map/unknown distance: keep author-order fallback only if nothing else measured yet
					if not curIdx and not bestIdx then
						bestIdx, bestBand = idx, h.priority
					end
				end
			end
		end

		-- Decide whether to switch
		local chosenIdx = curIdx
		if not chosenIdx then
			chosenIdx = bestIdx
		else
			local switch = false
			local reason = nil
			if bestIdx then
				local cur = norm.hotspots[curIdx]
				local curD2, curUnit = _playerDistanceSqFlexible(cur.mapID, cur.x, cur.y)

				if bestD2 and curD2 then
					if bestUnit == "yards" and curUnit == "yards" then
						local yardDelta = math.sqrt(curD2) - math.sqrt(bestD2)
						local need = (norm.hotspots[bestIdx].minSwitchYards or norm.defaults.minSwitchYards or 0)
						if yardDelta >= need then
							switch = true
							reason = string.format("closer by %.1f yards (need %.1f)", yardDelta, need)
						end
					else
						-- normalized fallback (same-map or no yard math): switch if clearly closer
						-- factor 0.85 ~= 15% closer; tweak if you want more/less hysteresis
						if bestD2 < (curD2 * 0.85) then
							switch = true
							reason = "normalized distance much lower (>15%)"
						end
					end
				elseif bestD2 and not curD2 then
					-- current is cross-map/unknown; candidate is measurable => switch
					switch = true
					reason = "candidate measurable; current not"
				elseif not bestD2 and not curD2 then
					-- both unknown: prefer lower band, then author order
					if norm.hotspots[bestIdx].priority < norm.hotspots[curIdx].priority then
						switch = true
						reason = "lower priority band"
					end
				end
			end

			if switch then
				-- Previous Blizzard call changed 2026.09.25: local waypointText = C_QuestLog.GetNextWaypointText(questID)
				local waypointText = RQE.API.Client.C_QuestLog.GetNextWaypointText(questID)
				-- Checks to see if waypointText (or DirectionText) exists and will run if it is not 'No Direction Available' in the RQEFrame
				if waypointText then
					-- Prevent switching from continent hotspot → zone hotspot unless player is actually in that zone
					if cur and cur.continentID and bestIdx then
						local newH = norm.hotspots[bestIdx]
						-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
						local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
						if newH and newH.mapID and newH.mapID ~= playerMapID then
							if RQE.db.profile.debugLevel == "INFO+" then
								print("DEBUG: Staying on continent hotspot until player enters zone", newH.mapID)
							end
							switch = false
						else
							-- propagate wayText forward so title doesn't fall back
							if newH and not newH.wayText then
								newH.wayText = cur.wayText
								st._lastWayText = cur.wayText
							end
						end
					end

					if switch then
						-- DEBUG (INFO): switching target
						if RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
							local oldH = norm.hotspots[curIdx]
							local newH = norm.hotspots[bestIdx]
							print(string.format(
								"|cff00ffffRQE(INFO)|r Q%d S%d switch %s  →  %s  (%s)",
								st.questID or -1, st.stepIndex or -1, _fmtHotspot(curIdx, oldH), _fmtHotspot(bestIdx, newH), reason or "reason n/a"
							))
						end
						chosenIdx = bestIdx
					end
				else
					local oldH = norm.hotspots[curIdx]
					local newH = norm.hotspots[bestIdx]

					-- If we’re moving from a continent hotspot to a zone hotspot (or vice versa),
					-- make sure wayText is carried forward so the title doesn’t fall back to quest title.
					if oldH and oldH.wayText and (not newH.wayText or newH.continentID) then
						newH.wayText = oldH.wayText
						st._lastWayText = oldH.wayText
						if RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
							print(string.format("DEBUG: Propagated wayText '%s' from old hotspot to new", oldH.wayText))
						end
					end

					-- DEBUG (INFO): switching target
					if RQE and RQE.db and RQE.db.profile and RQE.db.profile.debugLevel == "INFO+" then
						print(string.format(
							"|cff00ffffRQE(INFO)|r Q%d S%d switch %s  →  %s  (%s)",
							st.questID or -1, st.stepIndex or -1, _fmtHotspot(curIdx, oldH), _fmtHotspot(bestIdx, newH), reason or "reason n/a"
						))
					end
					chosenIdx = bestIdx
				end
			end
		end

		-- Persist & return
		if chosenIdx then
			local pmid, px, py = _playerMapAndXY()
			st.currentIdx = chosenIdx
			st.lastEval.t, st.lastEval.mapID, st.lastEval.px, st.lastEval.py = now, pmid, px, py
			local c = norm.hotspots[chosenIdx]

			-- store wayText into state so EnsureWaypointForSupertracked can pick it up
			st._lastWayText = c.wayText

			return c.mapID or (hybrid and c.continentID or nil), c.x, c.y, chosenIdx
		end

		return nil
	end


	-------------------------------------------------------
	-- #5g. Hotspot State Reset
	-------------------------------------------------------

	-- Helper function to clear sticky state on zone/login change
	function RQE.WPUtil.ClearHotspotState(questID, stepIndex, hard)
		if not RQEFrame:IsShown() then return end

		-- hard = true  -> wipe everything (use on login/reload/new area)
		-- hard = false -> keep visited ladder; only forget current choice + eval cache
		if not (questID and stepIndex) then
			if hard then RQE.WPUtil._hotspotState = {} end
			return
		end

		local bucket = RQE.WPUtil._hotspotState[questID]
		if not bucket then return end
		local st = bucket[stepIndex]
		if not st then return end

		if hard then
			bucket[stepIndex] = nil
		else
			st.currentIdx = nil
			st.lastEval = { t=0, mapID=nil, px=nil, py=nil }
			-- keep st.visited intact
		end
	end


	-------------------------------------------------------
	-- #5h. Hotspot Debug Slash Command
	-------------------------------------------------------

	-- Slash command to easier access the dump
	SLASH_RQEDUMP1 = "/rqedump"
	-- Prints waypoint-band diagnostics for the currently focused quest and step.
	SlashCmdList.RQEDUMP = function()
		local qid = RQE.API.GetSuperTrackedQuestID()
		local sidx = RQE.AddonSetStepIndex or 1
		if RQE.WPUtil and RQE.WPUtil.DebugDumpBands then
			RQE.WPUtil.DebugDumpBands(qid, sidx)
		end
	end


--------------------------------------------------
-- #6. 🏁 Quest Start Location Resolution
--------------------------------------------------

	-------------------------------------------------------
	-- #6a. Primary Database Location Selection
	-------------------------------------------------------

	-- Utility to fetch location data from dbEntry
	function RQE.GetPrimaryLocation(dbEntry, targetMapID)
		if not dbEntry then return nil end

		-- Function to extract normalized location fields from one database location record
		local function extract(loc)
			if loc and loc.x and loc.y then
				return loc.x, loc.y, loc.mapID, loc.continentID
			end
		end

		-- Single location first
		if dbEntry.location then
			return extract(dbEntry.location)
		end

		-- Multiple locations
		if dbEntry.locations then
			-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map.GetBestMapForUnit("player")
			local playerMapID = RQE.API.Client.C_Map.GetBestMapForUnit("player")
			-- Previous Blizzard call changed 2026.09.25: local mapInfo = playerMapID and C_Map.GetMapInfo(playerMapID)
			local mapInfo = playerMapID and RQE.API.Client.C_Map.GetMapInfo(playerMapID)
			local topMostContinent = mapInfo
			while topMostContinent and topMostContinent.parentMapID and topMostContinent.mapType and topMostContinent.mapType ~= 2 do
				-- Previous Blizzard call changed 2026.09.25: topMostContinent = C_Map.GetMapInfo(topMostContinent.parentMapID)
				topMostContinent = RQE.API.Client.C_Map.GetMapInfo(topMostContinent.parentMapID)
			end
			local trueContinentID = topMostContinent and topMostContinent.mapID
			local parentContinentID = mapInfo and mapInfo.parentMapID

			local bestSameMap, bestSameMapDistance, bestTarget, bestMap, bestContinent, firstContinent, firstValid

			for _, loc in ipairs(dbEntry.locations) do
				local x, y, mapID, continentID = extract(loc)
				if x and y then
					-- Prefer the nearest pickup on the player's map; keep the first
					-- matching point when player position is unavailable.
					if mapID and playerMapID == mapID then
						local distance
						if RQE.WPUtil and RQE.WPUtil.PlayerDistanceTo then
							local xNorm = tonumber(x)
							local yNorm = tonumber(y)
							if xNorm and yNorm then
								distance = RQE.WPUtil.PlayerDistanceTo(mapID,
									xNorm > 1 and xNorm / 100 or xNorm,
									yNorm > 1 and yNorm / 100 or yNorm)
							end
						end
						if not bestSameMap or (distance and (not bestSameMapDistance or distance < bestSameMapDistance)) then
							bestSameMap = { x, y, mapID }
							bestSameMapDistance = distance
						end
					end

					-- Honor an explicit target only when the player's map has no pickup.
					if not bestTarget and targetMapID and (mapID == targetMapID or continentID == targetMapID) then
						bestTarget = { x, y, mapID, continentID }
					end

					-- Store continent, map, and first-valid fallbacks.
					if mapID and not bestMap then
						bestMap = { x, y, mapID }
					end

					if continentID and (continentID == parentContinentID or continentID == trueContinentID) then
						bestContinent = { x, y, continentID }
					end
					if continentID and not firstContinent then
						firstContinent = { x, y, continentID }
					end

					if not firstValid then
						firstValid = { x, y, mapID or continentID }
					end
				end
			end

			if bestSameMap then
				return bestSameMap[1], bestSameMap[2], bestSameMap[3], nil
			end

			if bestTarget then
				return bestTarget[1], bestTarget[2], bestTarget[3], bestTarget[4]
			end

			-- Prefer the player's continent, then a listed continent if the
			-- player is in neither pickup map.
			if bestContinent then
				return bestContinent[1], bestContinent[2], nil, bestContinent[3]
			end
			if firstContinent then
				return firstContinent[1], firstContinent[2], nil, firstContinent[3]
			end

			-- Otherwise use map fallback
			if bestMap then
				return bestMap[1], bestMap[2], bestMap[3], nil
			end

			-- Last resort
			if firstValid then
				return firstValid[1], firstValid[2], firstValid[3], nil
			end
		end

		return nil
	end


--------------------------------------------------
-- #7. 📏 Player-to-Waypoint Distance
--------------------------------------------------

	-------------------------------------------------------
	-- #7a. Public Distance Adapter
	-------------------------------------------------------

	-- Public wrapper: distance from player to a (mapID, xNorm, yNorm)
	-- Returns: distance, unit  (unit is "yards" when available; otherwise something like "norm"/fallback)
	function RQE.WPUtil.PlayerDistanceTo(mapID, xNorm, yNorm)
		if not (mapID and xNorm and yNorm) then return nil end

		-- safety normalize if percent slipped in
		if xNorm > 1 or yNorm > 1 then
			xNorm, yNorm = xNorm / 100, yNorm / 100
		end

		local d2, unit = _playerDistanceSqFlexible(mapID, xNorm, yNorm)
		if not d2 then return nil end

		return math.sqrt(d2), unit
	end


--------------------------------------------------
-- #8. 🗺️ Same-Map Hotspot Priority
--------------------------------------------------

	-------------------------------------------------------
	-- #8a. Current-Map Hotspot Lookup & Preference
	-------------------------------------------------------

	-- Only real mapID hotspots on the current numbered step may outrank
	-- directionText. continentID points are deliberately excluded here.
	function RQE.WPUtil.GetSameMapHotspot(questID, stepIndex, playerMapID)
		local questData = RQE.getQuestData and RQE.getQuestData(tonumber(questID))
		local step = questData and questData[tonumber(stepIndex)]
		local hotspots = step and step.coordinateHotspots
		if type(hotspots) ~= "table" or not playerMapID then return nil end
		local bestMap, bestX, bestY, bestPoint, bestDistance
		for _, point in ipairs(hotspots) do
			if type(point) == "table" and tonumber(point.mapID) == tonumber(playerMapID) then
				local x, y = tonumber(point.x), tonumber(point.y)
				if x and y and x > 0 and y > 0 and x <= 100 and y <= 100 then
					x, y = x > 1 and x / 100 or x, y > 1 and y / 100 or y
					local distance = RQE.WPUtil.PlayerDistanceTo(playerMapID, x, y)
					if not bestPoint or (distance and
						(not bestDistance or distance < bestDistance)) then
						bestMap, bestX, bestY, bestPoint, bestDistance =
							playerMapID, x, y, point, distance
					end
				end
			end
		end
		return bestMap, bestX, bestY, bestPoint
	end

	-- Function to prefer an authored hotspot when the supertracked quest has one on the player's map
	function RQE:PreferSameMapHotspotWaypoint(questID)
		local tracked = self.API and self.API.GetSuperTrackedQuestID
			and tonumber(self.API.GetSuperTrackedQuestID())
		if not tracked or tonumber(questID) ~= tracked then return false end
		local stepIndex = tonumber(self.AddonSetStepIndex or self.CurrentDisplayedStepIndex)
		-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit
		local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit")
			-- Previous Blizzard call changed 2026.09.25: and C_Map.GetBestMapForUnit("player")
			and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if not (stepIndex and playerMapID) then return false end
		local mapID = RQE.WPUtil.GetSameMapHotspot(
			questID, stepIndex, playerMapID)
		if not mapID then return false end
		return self:EnsureWaypointForSupertracked() == true
	end

--------------------------------------------------
-- #9. 🔢 Ordered Route Model & Manual Selection
--------------------------------------------------

	-------------------------------------------------------
	-- #9a. Route Normalization & Current-Step Lookup
	-------------------------------------------------------

	-- coordOrder belongs to ONE numbered quest step, not to the quest as a whole.
	-- entryNo is an explicit route-point number (never a stepIndex); when omitted,
	-- the Lua array index supplies that number. Invalid points are ignored so the
	-- existing coordinateHotspots/Blizzard routing can remain the fallback.
	local function NormalizeCoordOrder(route)
		if type(route) ~= "table" then return nil end
		local points = {}
		for authorIndex, point in ipairs(route) do
			if type(point) == "table" then
				local x, y = tonumber(point.x), tonumber(point.y)
				local mapID = tonumber(point.mapID)
				local entryNo = tonumber(point.entryNo) or authorIndex
				local radius = tonumber(point.visitedRadius) or 5
				if x and y and x > 0 and y > 0 and x <= 100 and y <= 100
					and mapID and mapID > 0 and entryNo >= 1 and entryNo % 1 == 0
					and radius > 0 then
					points[#points + 1] = {
						x = x / 100, y = y / 100, mapID = mapID,
						entryNo = entryNo, authorIndex = authorIndex,
						visitedRadius = radius, wayText = point.wayText,
					}
				end
			end
		end
		if #points == 0 then return nil end
		-- Orders route points by entry number and then by author-defined position.
		table.sort(points, function(a, b)
			if a.entryNo ~= b.entryNo then return a.entryNo < b.entryNo end
			return a.authorIndex < b.authorIndex
		end)
		return points
	end

	-- The active database/Sandbox step is the sole source for route UI and
	-- interruption protection. entryNo is a point number, never a stepIndex.
	function RQE:GetCurrentCoordOrderStep()
		local questID = self.API and self.API.GetSuperTrackedQuestID
			and tonumber(self.API.GetSuperTrackedQuestID())
		local stepIndex = tonumber(self.AddonSetStepIndex or self.CurrentDisplayedStepIndex)
		local questData = questID and self.getQuestData and self.getQuestData(questID)
		local step = questData and stepIndex and questData[stepIndex]
		local route = step and step.coordOrder
		if type(route) ~= "table" or not route[1] then return nil end
		local points = NormalizeCoordOrder(route)
		if not points then return nil end
		return questID, stepIndex, questData, step, route, points
	end

	-------------------------------------------------------
	-- #9b. Manual Coordinate-Block Selection
	-------------------------------------------------------

	-- Installs a coordblock through the same state and refresh path used by its
	-- clickable StepsText/Separate Focus label.
	function RQE:SelectCoordblockWaypoint(data)
		if type(data) ~= "string" then return false end
		local x, y, mapID, title =
			data:match("(%d+%.?%d*),(%d+%.?%d*),(%d+)%s*;%s*waypointTitle:%s*\"([^\"]+)\"")
		if not x then
			x, y, mapID = data:match("(%d+%.?%d*),(%d+%.?%d*),(%d+)")
		end
		if not (x and y and mapID) then return false end

		if TomTom and TomTom.waydb and TomTom.waydb.ResetProfile then
			RQE:ClearRQETomTomWaypoints()
			-- Previous code (commented out 2026.10.30): reset TomTom's whole waypoint profile, deleting the player's own and other addons' waypoints
			-- TomTom.waydb:ResetProfile()
			self._currentTomTomUID = nil
		end
		self.LastClickedCoords = { tonumber(x), tonumber(y), tonumber(mapID) }
		local markedActive = self:SetActiveCoordblock(data)
		self:CreateWaypoint(tonumber(x), tonumber(y), tonumber(mapID),
			title or "Custom Waypoint")
		if markedActive then
			-- Previous Blizzard call changed 2026.09.25: C_Timer.After(0, function()
			-- Refreshes the active coordblock links.
			RQE.API.Client.C_Timer.After(0, function()
				if not RQE.ActiveCoordblock or RQE.ActiveCoordblock.data ~= data then return end
				RQE:RefreshActiveCoordblockLinks()
				if RQE.Buttons and RQE.Buttons.UpdateHeaderNavigation then
					RQE.Buttons.UpdateHeaderNavigation()
				end
			end)
		end
		return markedActive
	end


	-------------------------------------------------------
	-- #9c. Header Waypoint Selection & Navigation
	-------------------------------------------------------

	-- Returns the selectable waypoint entries for the current displayed step.
	-- coordOrder remains limited to the player's current map, matching its Focus
	-- links; authored coordblocks retain their description order on every map.
	function RQE:GetCurrentHeaderWaypointSelection()
		-- The displayed search owns navigation while the old log quest remains supertracked.
		-- Previous code (commented out 2026.11.09): exposed the previous log quest's route controls in Classic.
		-- if RQE.IsRetail and RQE.CanNavigateSearchedQuestSteps
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then return nil end
		local questID = self.API and self.API.GetSuperTrackedQuestID
			and tonumber(self.API.GetSuperTrackedQuestID())
		local stepIndex = tonumber(self.AddonSetStepIndex or self.CurrentDisplayedStepIndex)
		local questData = questID and self.getQuestData and self.getQuestData(questID)
		local step = questData and stepIndex and questData[stepIndex]
		if not (questID and stepIndex and step) then return nil end

		local coordblocks = {}
		if type(step.description) == "string" then
			for data in step.description:gmatch("{coordblock:([^}]+)}") do
				local x, y, mapID = data:match("(%d+%.?%d*),(%d+%.?%d*),(%d+)")
				if x and y and mapID then
					coordblocks[#coordblocks + 1] = { data = data }
				end
			end
		end

		local activeCoordblockPosition = 0
		local active = self.ActiveCoordblock
		if active and active.questID == questID
			and (not active.stepIndex or active.stepIndex == stepIndex) then
			for index, entry in ipairs(coordblocks) do
				if entry.data == active.data then
					activeCoordblockPosition = index
					break
				end
			end
		end
		if activeCoordblockPosition > 0 then
			return {
				source = "coordblock", questID = questID, stepIndex = stepIndex,
				entries = coordblocks, total = #coordblocks,
				currentPosition = activeCoordblockPosition,
			}
		end

		local routeQuest, routeStep, _, _, route, points = self:GetCurrentCoordOrderStep()
		-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit
		local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit")
			-- Previous Blizzard call changed 2026.09.25: and C_Map.GetBestMapForUnit("player")
			and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if routeQuest == questID and routeStep == stepIndex and playerMapID then
			local entries = {}
			local currentPosition = 0
			local state = self._coordOrderState
			for pointIndex, point in ipairs(points) do
				if point.mapID == playerMapID then
					entries[#entries + 1] = { index = pointIndex, point = point, route = route }
					if state and state.questID == questID and state.stepIndex == stepIndex
						and state.route == route and state.currentIdx == pointIndex then
						currentPosition = #entries
					end
				end
			end
			if #entries > 0 then
				if state and state.questID == questID and state.stepIndex == stepIndex
					and state.route == route and state.visitedUntil >= #state.points then
					currentPosition = #entries
				end
				return {
					source = "coordOrder", questID = questID, stepIndex = stepIndex,
					entries = entries, total = #entries, currentPosition = currentPosition,
				}
			end
		end

		if #coordblocks > 0 then
			return {
				source = "coordblock", questID = questID, stepIndex = stepIndex,
				entries = coordblocks, total = #coordblocks, currentPosition = 0,
			}
		end
		return nil
	end


	-- Moves backward or forward without wrapping. With no manual coordblock/route
	-- selection yet, Forward starts at one and Back starts at the final entry.
	function RQE:SelectHeaderWaypointByOffset(offset)
		offset = tonumber(offset)
		if offset ~= -1 and offset ~= 1 then return false end
		local selection = self:GetCurrentHeaderWaypointSelection()
		if not selection or selection.total < 1 then return false end
		local current = selection.currentPosition or 0
		local target = current == 0 and (offset > 0 and 1 or selection.total)
			or current + offset
		if target < 1 or target > selection.total then return false end

		local entry = selection.entries[target]
		local selected
		if selection.source == "coordOrder" then
			selected = self:SelectCoordOrderFocusPoint(selection.questID,
				selection.stepIndex, entry.index)
		else
			selected = self:SelectCoordblockWaypoint(entry.data)
		end
		if self.Buttons and self.Buttons.UpdateHeaderNavigation then
			self.Buttons.UpdateHeaderNavigation()
		end
		return selected == true
	end


	-- Function to report whether the displayed quest step contains an ordered coordinate route
	function RQE:HasCurrentCoordOrderStep()
		return self:GetCurrentCoordOrderStep() ~= nil
	end

	-------------------------------------------------------
	-- #9d. Route Interruption Confirmation
	-------------------------------------------------------

	-- A physical quest-row press or C click is deferred until Yes. Five seconds,
	-- No, Escape, and changing the guarded quest/step all leave tracking intact.
	function RQE:RequestCoordOrderTrackingConfirmation(action, targetQuestID, onYes)
		local questID, stepIndex, questData, _, route = self:GetCurrentCoordOrderStep()
		if not questID or (action == "switch" and tonumber(targetQuestID) == questID)
			then return false end
		local questLink = self.API and self.API.GetQuestLink
			and self.API.GetQuestLink(questID)
		local name = questData.title or (self.API and self.API.GetTitleForQuestID
			and self.API.GetTitleForQuestID(questID)) or ("Quest " .. questID)
		local label = questLink or name
		local popupKey = action == "clear" and "RQE_COORDORDER_CLEAR_CONFIRM"
			or "RQE_COORDORDER_SWITCH_CONFIRM"
		if not StaticPopupDialogs[popupKey] then
			StaticPopupDialogs[popupKey] = {
				text = action == "clear"
					and "|cffffcc66%s|r is following an ordered route. Clearing restarts it if you return. Clear the window?"
					or "|cffffcc66%s|r is following an ordered route. Changing quests restarts it if you return. Switch quests?",
				button1 = YES, button2 = NO, timeout = 5,
				whileDead = 1, hideOnEscape = 1,
				-- Confirms the request only while the guarded route and timeout still match
				OnAccept = function()
					local pending = RQE._coordOrderPendingConfirmation
					RQE._coordOrderPendingConfirmation = nil
					-- Previous Blizzard call changed 2026.09.25: if not pending or GetTime() > pending.expiresAt then return end
					if not pending or RQE.API.Client.GetTime() > pending.expiresAt then return end
					local currentQuest, currentStep, _, _, currentRoute =
						RQE:GetCurrentCoordOrderStep()
					if currentQuest == pending.questID and currentStep == pending.stepIndex
						and currentRoute == pending.route then
						pending.onYes()
					end
				end,
				-- Clears the guarded request when the player declines or dismisses the popup
				OnCancel = function() RQE._coordOrderPendingConfirmation = nil end,
			}
		end
		if self._coordOrderPendingConfirmation then
			StaticPopup_Hide(self._coordOrderPendingConfirmation.popupKey)
		end
		local pending = {
			questID = questID, stepIndex = stepIndex, route = route,
			-- Previous Blizzard call changed 2026.09.25: popupKey = popupKey, expiresAt = GetTime() + 5, onYes = onYes,
			popupKey = popupKey, expiresAt = RQE.API.Client.GetTime() + 5, onYes = onYes,
		}
		self._coordOrderPendingConfirmation = pending
		StaticPopup_Show(popupKey, label)
		-- Clears the guarded request if the confirmation window reaches its timeout
		-- Previous Blizzard call changed 2026.09.25: C_Timer.After(5, function()
		RQE.API.Client.C_Timer.After(5, function()
			if RQE._coordOrderPendingConfirmation == pending then
				RQE._coordOrderPendingConfirmation = nil
				StaticPopup_Hide(popupKey)
			end
		end)
		return true
	end

--------------------------------------------------
-- #10. 🔗 Ordered Route Focus UI
--------------------------------------------------

	-------------------------------------------------------
	-- #10a. Active Focus-Link Refresh
	-------------------------------------------------------

	-- Function to refresh route-link labels so the waypoint currently being followed is marked active
	function RQE:RefreshCoordOrderFocusLinks()
		local buttons = self.SeparateCoordOrderButtons or {}
		local state = self._coordOrderState
		for _, button in ipairs(buttons) do
			local active = state and state.questID == button.questID
				and state.stepIndex == button.stepIndex
				and state.route == button.route
				and state.currentIdx == button.index
				and state.visitedUntil < #state.points
				and not self.ActiveCoordblock
				and not self.ManualFlightMasterWaypointMapID
			local label = active and "[Active]."
				or string.format("[%.2f, %.2f].", button.point.x * 100,
					button.point.y * 100)
			if button.label:GetText() ~= label then
				button.label:SetText(label)
				button:SetWidth(button.label:GetStringWidth() + 10)
			end
		end
		if self.Buttons and self.Buttons.UpdateHeaderNavigation then
			self.Buttons.UpdateHeaderNavigation()
		end
	end

	-------------------------------------------------------
	-- #10b. Native Focus Buttons
	-------------------------------------------------------

	-- Native route rows do not depend on the SimpleHTML client's supported tag
	-- subset and keep a real hit rectangle through Separate Focus scrolling.
	function RQE:RenderCoordOrderFocusButtons(routeLinks, questID, stepIndex,
		yOffset, wheelHandler)
		local parent = self.SeparateContentFrame
		if not parent or type(routeLinks) ~= "table" then return end
		RQE.API.ReleaseRenderGroup(parent, "focusRoutes")
		self.SeparateCoordOrderButtons = {}
		for row, link in ipairs(routeLinks) do
			local button = RQE.API.AcquireRenderObject(parent, "focusRoutes", "Button", nil, row)
			button:SetPoint("TOPLEFT", parent, "TOPLEFT", 45,
				yOffset - (row - 1) * 20)
			button:SetSize(130, 18)
			button:SetFrameLevel(parent:GetFrameLevel() + 3)
			button:EnableMouseWheel(true)
			button:SetScript("OnMouseWheel", wheelHandler)
			button.questID, button.stepIndex = questID, stepIndex
			button.index, button.point, button.route = link.index,
				link.point, link.route
			local label = button.label or button:CreateFontString(nil, "OVERLAY", "GameFontNormal")
			label:SetPoint("LEFT", button, "LEFT", 0, 0)
			label:SetFont("Fonts\\FRIZQT__.TTF", 12)
			label:SetTextColor(202/255, 168/255, 1) -- pale lilac #CAA8FF
			button.label = label
			-- Selects the coord order focus point.
			button:SetScript("OnClick", function(self)
				RQE:SelectCoordOrderFocusPoint(self.questID, self.stepIndex,
					self.index)
			end)
			-- Shows this control's tooltip while the pointer is over it.
			button:SetScript("OnEnter", function(self)
				GameTooltip:SetOwner(UIParent, "ANCHOR_NONE")
				GameTooltip:SetText("Click to follow this route waypoint", 1, 1, 1)
				GameTooltip:Show()
				RQE._coordblockTooltipOwner = self
				RQE:AnchorCoordblockTooltip(self)
				-- Anchors the coordblock tooltip.
				self:SetScript("OnUpdate", function(frame)
					if RQE._coordblockTooltipOwner ~= frame
						or not GameTooltip:IsShown() then
						frame:SetScript("OnUpdate", nil)
						return
					end
					RQE:AnchorCoordblockTooltip(frame)
				end)
			end)
			-- Hides the tooltip when the pointer leaves this control.
			button:SetScript("OnLeave", function(self)
				if RQE._coordblockTooltipOwner == self then
					RQE._coordblockTooltipOwner = nil
				end
				self:SetScript("OnUpdate", nil)
				GameTooltip:Hide()
			end)
			button:Show()
			self.SeparateCoordOrderButtons[#self.SeparateCoordOrderButtons + 1] = button
		end
		self:SyncCoordOrderWaypoint()
		self:RefreshCoordOrderFocusLinks()
	end

	-------------------------------------------------------
	-- #10c. Focus Button Layout Below Text
	-------------------------------------------------------

	-- Function to position ordered-route focus buttons beneath the lowest visible text or child region
	function RQE:RenderCoordOrderFocusBelowText(routeLinks, questID, stepIndex,
		wheelHandler, explicitOffset)
		local parent = self.SeparateContentFrame
		if not parent then return end
		if explicitOffset then
			self:RenderCoordOrderFocusButtons(routeLinks, questID, stepIndex,
				explicitOffset, wheelHandler)
			return
		end
		if not parent:GetTop() then return end
		local lowestBottom
		-- Function to retain the lowest visible boundary encountered during layout
		local function consider(region)
			if region and region.IsShown and region:IsShown()
				and region.GetBottom then
				local bottom = region:GetBottom()
				if bottom and (not lowestBottom or bottom < lowestBottom) then
					lowestBottom = bottom
				end
			end
		end
		for _, child in ipairs({ parent:GetChildren() }) do consider(child) end
		for _, region in ipairs({ parent:GetRegions() }) do consider(region) end
		local offset = lowestBottom and -(parent:GetTop() - lowestBottom) - 12
			or -50
		self:RenderCoordOrderFocusButtons(routeLinks, questID, stepIndex,
			offset, wheelHandler)
	end

	-------------------------------------------------------
	-- #10d. Manual Focus-Point Selection
	-------------------------------------------------------

	-- Explicitly choosing any visible route entry rebases that one session-only
	-- chain, then the normal arrival poll resumes using each point's own radius.
	function RQE:SelectCoordOrderFocusPoint(questID, stepIndex, pointIndex)
		local currentQuest, currentStep, _, _, route, points =
			self:GetCurrentCoordOrderStep()
		questID, stepIndex, pointIndex = tonumber(questID), tonumber(stepIndex),
			tonumber(pointIndex)
		if currentQuest ~= questID or currentStep ~= stepIndex
			or not pointIndex or not points[pointIndex] then return false end
		-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit
		local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit")
			-- Previous Blizzard call changed 2026.09.25: and C_Map.GetBestMapForUnit("player")
			and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if points[pointIndex].mapID ~= playerMapID then return false end
		local state = self._coordOrderState
		if not state or state.questID ~= questID or state.stepIndex ~= stepIndex
			or state.route ~= route then
			state = { questID = questID, stepIndex = stepIndex, route = route,
				points = points, visitedUntil = 0, currentIdx = nil,
				playerMapID = playerMapID }
			self._coordOrderState = state
		end
		state.visitedUntil = pointIndex - 1
		state.currentIdx, state.uid, state.completedNow = nil, nil, nil
		if self._coordOrderReselect and self._coordOrderReselect.questID == questID then
			self._coordOrderReselect.rebased = true
		end
		self._lastWP = nil
		local hadActiveCoordblock = self.ActiveCoordblock ~= nil
		self.ActiveCoordblock = nil
		-- Quest waypoint clears no longer remove the flight master arrow, so this
		-- explicit route-point choice removes it here
		self:ReleaseManualFlightMasterWaypoint()
		self.ManualFlightMasterWaypointMapID = nil
		self.ManualFlightMasterWaypointQuestID = nil
		self.ManualFlightMasterWaypointStepIndex = nil
		self.ManualFlightMasterWaypointUID = nil
		self.ManualFlightMasterWaypointUsesBlizzard = nil
		self.NearestFlightMasterSet = false
		local installed = self:SyncCoordOrderWaypoint()
		if hadActiveCoordblock and self.RefreshActiveCoordblockLinks then
			self:RefreshActiveCoordblockLinks()
		end
		self:RefreshCoordOrderFocusLinks()
		return installed
	end

--------------------------------------------------
-- #11. 🔄 Ordered Route Synchronization
--------------------------------------------------

	-------------------------------------------------------
	-- #11a. Route Progression & Waypoint Ownership
	-------------------------------------------------------

	-- State is intentionally session-only. The current route point is sticky until
	-- its own arrival radius is reached, or the player reaches a LATER route point
	-- first; in the latter case all earlier entries become visited and cannot be
	-- selected again. A map transition suspends points on other maps but keeps the
	-- completed prefix for this quest/step.
	function RQE:SyncCoordOrderWaypoint()
		-- The displayed search owns navigation while the old log quest remains supertracked.
		-- Previous code (commented out 2026.11.09): allowed old Classic log routes to replace a search waypoint.
		-- if RQE.IsRetail and RQE.CanNavigateSearchedQuestSteps
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then return false end
		if self._settingCoordOrderWaypoint or self._settingManualFlightMasterWaypoint
			or not (RQEFrame and RQEFrame:IsShown()) then return false end
		if not (self.API and self.API.GetSuperTrackedQuestID) then return false end
		local reselect = self._coordOrderReselect
		-- Previous Blizzard call changed 2026.09.25: if reselect and GetTime() > reselect.expiresAt then
		if reselect and RQE.API.Client.GetTime() > reselect.expiresAt then
			self._coordOrderReselect = nil
			reselect = nil
		end
		local questID = tonumber(self.API.GetSuperTrackedQuestID())
		local stepIndex = tonumber(self.AddonSetStepIndex or self.CurrentDisplayedStepIndex)
		-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
		local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit") and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		if not (questID and questID > 0 and stepIndex and playerMapID) then
			-- A physical quest-row reselect briefly removes supertracking before
			-- reinstating the same quest. Keep its route prefix through that gap.
			if not reselect then self._coordOrderState = nil end
			return false
		end

		local questData = self.getQuestData and self.getQuestData(questID)
		local step = questData and questData[stepIndex]
		local route = step and step.coordOrder
		if type(route) ~= "table" or route[1] == nil then
			-- The row handler also previews step 1 before periodic checks restore
			-- the actual step; this is not a genuine route-step transition.
			if not (reselect and reselect.questID == questID) then
				self._coordOrderState = nil
			end
			return false
		end

		local state = self._coordOrderState
		if not state or state.questID ~= questID or state.stepIndex ~= stepIndex
			or state.route ~= route then
			local points = NormalizeCoordOrder(route)
			if not points then
				self._coordOrderState = nil
				return false
			end
			state = {
				questID = questID, stepIndex = stepIndex, route = route,
				points = points, visitedUntil = 0, currentIdx = nil,
				playerMapID = playerMapID,
			}
			self._coordOrderState = state
		end

		if state.playerMapID ~= playerMapID then
			state.playerMapID = playerMapID
			state.currentIdx = nil
		end
		if reselect and reselect.armed and not reselect.rebased
			-- Previous Blizzard call changed 2026.09.25: and GetTime() >= reselect.readyAt
			and RQE.API.Client.GetTime() >= reselect.readyAt
			and reselect.questID == questID then
			-- A deliberate row press may start beside a later cave waypoint. Rebase
			-- once to the closest same-map point, never on every poll.
			-- An explicit row press can also restart or move back within a
			-- completed chain; ordinary automatic checks never do this.
			local closestIndex, closestDistance
			for index = 1, #state.points do
				local point = state.points[index]
				if point.mapID == playerMapID then
					local distance, unit = RQE.WPUtil.PlayerDistanceTo(point.mapID, point.x, point.y)
					if (unit == "yards" or unit == "norm") and distance
						and (not closestDistance or distance < closestDistance) then
						closestIndex, closestDistance = index, distance
					end
				end
			end
			if closestIndex then
				state.visitedUntil = closestIndex - 1
				state.currentIdx = nil
			elseif state.visitedUntil >= #state.points then
				state.visitedUntil = 0
				state.currentIdx = nil
			end
			-- Keep the row-selection token through deferred supertrack events.
			-- They must not reset the displayed step after this one-shot rebase.
			reselect.rebased = true
		end
		if state.visitedUntil >= #state.points then return false end

		-- Explicit compact links and flight-master selections outrank the
		-- automatic chain; their existing release rules restore route handling.
		if self.ActiveCoordblock then
			local active = self.ActiveCoordblock
			local stillClickable = type(step.description) == "string"
				and step.description:find("{coordblock:", 1, true)
			if active.questID ~= questID or not stillClickable
				or (active.stepIndex and active.stepIndex ~= stepIndex)
				or (active.playerMapID and active.playerMapID ~= playerMapID) then
				self.ActiveCoordblock = nil
			else
				return false
			end
		end
		if self:IsManualFlightMasterWaypointProtected() then return false end

		-- Visiting ANY later point advances past every earlier entry. Use only
		-- real yard distances for a five-yard threshold: normalized map percentages
		-- cannot safely represent a cave-scale arrival radius.
		local reached = state.visitedUntil
		for index = state.visitedUntil + 1, #state.points do
			local point = state.points[index]
			if point.mapID == playerMapID then
				local distance, unit = RQE.WPUtil.PlayerDistanceTo(point.mapID, point.x, point.y)
				if unit == "yards" and distance and distance <= point.visitedRadius then
					reached = index
				end
			end
		end
		if reached > state.visitedUntil then
			state.visitedUntil = reached
			state.currentIdx = nil
		end
		if state.visitedUntil >= #state.points then
			state.completedNow = true
			return false
		end

		local targetIndex = state.currentIdx
		if not targetIndex or targetIndex <= state.visitedUntil
			or state.points[targetIndex].mapID ~= playerMapID then
			targetIndex = nil
			for index = state.visitedUntil + 1, #state.points do
				if state.points[index].mapID == playerMapID then
					targetIndex = index
					break
				end
			end
		end
		if not targetIndex then return false end -- Other-map route: normal fallback.

		local target = state.points[targetIndex]
		local tomTomStillPresent = state.uid and state.uid == self._currentTomTomUID
			and (not (TomTom and TomTom.WaypointExists)
				or TomTom:WaypointExists(target.mapID, target.x, target.y, state.title))
		local sameWaypoint = state.currentIdx == targetIndex
			and (tomTomStillPresent
				or (state.usesBlizzard and BlizzardPinMatches(target)))
			and self._lastWP
			and self._lastWP.mapID == target.mapID
			and math.abs(self._lastWP.x - target.x) < 1e-4
			and math.abs(self._lastWP.y - target.y) < 1e-4
		if not sameWaypoint then
			local title = (target.wayText and target.wayText ~= "" and target.wayText)
				or string.format("%s - Waypoint %d/%d",
					tostring(questData.title or ("Quest " .. questID)),
					target.entryNo, state.points[#state.points].entryNo)
			self._settingCoordOrderWaypoint = true
			self._lastWP = nil
			local uid, usesBlizzard = self.Waypoints:Replace(target.mapID, target.x,
				target.y, title, {
					cleardistance = 0, arrivaldistance = target.visitedRadius,
					persistent = false,
				})
			self._currentTomTomUID = uid
			self._lastWP = { mapID = target.mapID, x = target.x, y = target.y, title = title }
			state.title = title
			state.uid, state.usesBlizzard = uid, usesBlizzard
			self._settingCoordOrderWaypoint = false
			if not uid and not usesBlizzard then
				state.currentIdx = nil
				return false
			end
			state.currentIdx = targetIndex
		end
		return true
	end

	-------------------------------------------------------
	-- #11b. Direction Bridge & Movement Poll
	-------------------------------------------------------

	-- Probe the currently supertracked route without manufacturing directionText:
	-- only Blizzard's next-waypoint text may populate the Quest Helper instruction.
	function RQE:GetCoordOrderDirection(questID)
		questID = tonumber(questID)
		local trackedQuestID = self.API and self.API.GetSuperTrackedQuestID
			and tonumber(self.API.GetSuperTrackedQuestID())
		if not questID or questID ~= trackedQuestID then return nil end
		if not self:SyncCoordOrderWaypoint() then return nil end
		-- Previous Blizzard call changed 2026.09.25: return C_QuestLog and C_QuestLog.GetNextWaypointText
		return C_QuestLog and RQE.API.ResolveClientAPI("C_QuestLog.GetNextWaypointText")
			-- Previous Blizzard call changed 2026.09.25: and C_QuestLog.GetNextWaypointText(questID) or nil
			and RQE.API.Client.C_QuestLog.GetNextWaypointText(questID) or nil
	end

	-- A lightweight movement poll advances an active chain without waiting for a
	-- quest-log event. No coordinate math or waypoint work occurs when the current
	-- supertracked step has no coordOrder.
	local coordOrderPoll = CreateFrame("Frame")
	coordOrderPoll.elapsed = 0
	-- Function to restore Blizzard's ordinary direction text after an ordered route releases control
	local function RestoreOrdinaryQuestDirection(questID)
		if RQE.DisplayedQuestID ~= questID or not RQE.DirectionTextFrame then return end
		-- Previous Blizzard call changed 2026.09.25: local text = C_QuestLog and C_QuestLog.GetNextWaypointText
		local text = C_QuestLog and RQE.API.ResolveClientAPI("C_QuestLog.GetNextWaypointText")
			-- Previous Blizzard call changed 2026.09.25: and C_QuestLog.GetNextWaypointText(questID)
			and RQE.API.Client.C_QuestLog.GetNextWaypointText(questID)
		if text == "" then text = nil end
		RQE.DirectionTextFrame:SetText(text or "No direction available.")
		if RQEFrame then RQEFrame.DirectionText = text end
	end
	-- Polls ordered-route progress and advances its active waypoint when appropriate.
	coordOrderPoll:SetScript("OnUpdate", function(self, elapsed)
		-- Previous code (commented out 2026.11.09): paused automatic route movement only for Retail previews.
		-- if RQE.IsRetail and RQE.CanNavigateSearchedQuestSteps
		if RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then return end
		self.elapsed = self.elapsed + elapsed
		if self.elapsed < 0.35 then return end
		self.elapsed = 0
		-- A new supertracked quest, displayed step, or map is enough to probe for
		-- coordOrder once. Ordinary steps then cost only this small context check.
		local questID = RQE.API and RQE.API.GetSuperTrackedQuestID
			and tonumber(RQE.API.GetSuperTrackedQuestID())
		local stepIndex = tonumber(RQE.AddonSetStepIndex or RQE.CurrentDisplayedStepIndex)
		-- Previous Blizzard call changed 2026.09.25: local mapID = C_Map and C_Map.GetBestMapForUnit and C_Map.GetBestMapForUnit("player")
		local mapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit") and RQE.API.Client.C_Map.GetBestMapForUnit("player")
		local frameShown = RQEFrame and RQEFrame:IsShown() or false
		local sandboxEntry = questID and RQE_Sandbox and RQE_Sandbox.GetRuntimeEntry
			and RQE_Sandbox.GetRuntimeEntry(questID)
		local contextChanged = self.questID ~= questID or self.stepIndex ~= stepIndex
			or self.mapID ~= mapID or self.frameShown ~= frameShown
			or self.sandboxEntry ~= sandboxEntry
		self.questID, self.stepIndex, self.mapID = questID, stepIndex, mapID
		self.frameShown, self.sandboxEntry = frameShown, sandboxEntry
		if contextChanged and RQE.Buttons and RQE.Buttons.UpdateHeaderNavigation then
			RQE.Buttons.UpdateHeaderNavigation()
		end
		if not frameShown then return end
		if contextChanged and questID then RestoreOrdinaryQuestDirection(questID) end
		local pendingReselect = RQE._coordOrderReselect
			and RQE._coordOrderReselect.questID == questID
		if not contextChanged and not RQE._coordOrderState
			and not pendingReselect then return end
		local state = RQE._coordOrderState
		if state and state.visitedUntil >= #state.points
			and not contextChanged and not pendingReselect then return end
		local previousRouteWasActive = state and state.currentIdx
			and state.visitedUntil < #state.points
		local routeOwnsWaypoint = RQE:SyncCoordOrderWaypoint()
		state = RQE._coordOrderState
		if state and state.completedNow then
			state.completedNow = nil
			RQE._currentHotspotIdx = nil
			RQE._lastWP = nil
			RestoreOrdinaryQuestDirection(questID)
			RQE:EnsureWaypointForSupertracked()
		elseif contextChanged and previousRouteWasActive and not routeOwnsWaypoint
			and not RQE.ActiveCoordblock and not RQE:IsManualFlightMasterWaypointProtected()
			and questID and mapID and RQE.CreateUnknownQuestWaypoint then
			-- The new quest/step/map has no usable point in this chain. Explicitly
			-- resume the ordinary waypoint resolver instead of leaving the old
			-- cave-route arrow in place until another quest-log event arrives.
			RQE._currentHotspotIdx = nil
			RQE._lastWP = nil
			RestoreOrdinaryQuestDirection(questID)
			RQE:CreateUnknownQuestWaypoint(questID, mapID)
		end
		RQE:RefreshCoordOrderFocusLinks()
	end)


--------------------------------------------------
-- #12. 📍 Step Distance & Database Coordinates
--------------------------------------------------

	-------------------------------------------------------
	-- #12a. Step Distance Display
	-------------------------------------------------------

	-- Function to update distance to waypoint display
	function RQE:UpdateStepDistance()
		-- Previous code (commented out 2026.11.09): Classic measured the unrelated supertracked quest.
		-- local isSearchedPreview = RQE.IsRetail and RQE.CanNavigateSearchedQuestSteps
		local isSearchedPreview = RQE.CanNavigateSearchedQuestSteps
			and RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID)
		if not RQE.StepDistanceOverride and not isSearchedPreview then
			-- Previous Blizzard call changed 2026.09.25: if not IsPlayerMoving() then return end
			if not RQE.API.Client.IsPlayerMoving() then return end
		end

		if not (RQEFrame and RQEFrame.StepDistanceText) then return end

		if not (RQE.db and RQE.db.profile and RQE.db.profile.showCoordinates) then
			RQEFrame.StepDistanceText:SetText("")
			return
		end

		local questID = isSearchedPreview and tonumber(RQE.searchedQuestID)
			or RQE.API.GetSuperTrackedQuestID()
		if not questID then
			RQEFrame.StepDistanceText:SetText("—")
			return
		end

		local stepIndex = RQE.AddonSetStepIndex
		local x, y, mapID
		if isSearchedPreview then
			-- This location was resolved for the selected search step, including
			-- pickup. Never measure the previous Blizzard-supertracked quest.
			local point = RQE._searchedStepWaypoint
			if point and point.questID == questID and point.stepIndex == tonumber(stepIndex) then
				x, y, mapID = point.x, point.y, point.mapID
			end
		else
			x, y, mapID = RQE:GetDBStepCoordinates(questID, stepIndex)
		end
		if not (x and y and mapID) then
			RQEFrame.StepDistanceText:SetText("—")
			return
		end

		local dist, unit = RQE.WPUtil.PlayerDistanceTo(mapID, x, y)
		if not dist then
			RQEFrame.StepDistanceText:SetText("—")
			return
		end

		if unit == "yards" then
			RQEFrame.StepDistanceText:SetText(string.format("%.1f yd", dist))
		else
			RQEFrame.StepDistanceText:SetText(string.format("%.1f%%", dist * 100))
		end
	end


	-------------------------------------------------------
	-- #12b. Database Step Coordinate Source
	-------------------------------------------------------

	-- DB-only: returns normalized x,y (0-1) + mapID for the current quest step
	function RQE:GetDBStepCoordinates(questID, stepIndex)
		if not questID then return nil end
		stepIndex = stepIndex or RQE.AddonSetStepIndex or 1
		-- Tracker distance calculations may run before a normal waypoint refresh.
		-- Probe the chain for the actually supertracked, current step so its
		-- same-map point becomes the distance source immediately.
		local trackedQuestID = RQE.API and RQE.API.GetSuperTrackedQuestID
			and tonumber(RQE.API.GetSuperTrackedQuestID())
		local currentStep = tonumber(RQE.AddonSetStepIndex or RQE.CurrentDisplayedStepIndex)
		if tonumber(questID) == trackedQuestID and tonumber(stepIndex) == currentStep
			and RQE.SyncCoordOrderWaypoint then
			RQE:SyncCoordOrderWaypoint()
		end

		-- Keep the distance readout aligned with the owned chain waypoint instead
		-- of reporting a coordinateHotspot behind a cave route.
		local routeState = RQE._coordOrderState
		if routeState and routeState.questID == tonumber(questID)
			and routeState.stepIndex == tonumber(stepIndex)
			and routeState.currentIdx and routeState.visitedUntil < #routeState.points then
			local point = routeState.points[routeState.currentIdx]
			if point then return point.x, point.y, point.mapID end
		end

		local questData = RQE.getQuestData and RQE.getQuestData(questID)
		local step = questData and questData[stepIndex]
		if not step then return nil end

		-- Prefer coordinateHotspots if present
		if step.coordinateHotspots then
			-- This returns mapID,x,y (normalized) in your system
			local smap, sx, sy = RQE.WPUtil.SelectBestHotspot(questID, stepIndex, step)
			-- Previous Blizzard call changed 2026.09.25: local playerMapID = C_Map and C_Map.GetBestMapForUnit
			local playerMapID = C_Map and RQE.API.ResolveClientAPI("C_Map.GetBestMapForUnit")
				-- Previous Blizzard call changed 2026.09.25: and C_Map.GetBestMapForUnit("player")
				and RQE.API.Client.C_Map.GetBestMapForUnit("player")
			if playerMapID and smap ~= playerMapID then
				local localMap, localX, localY = RQE.WPUtil.GetSameMapHotspot(
					questID, stepIndex, playerMapID)
				if localMap then smap, sx, sy = localMap, localX, localY end
				if not localMap then
					-- Previous Blizzard call changed 2026.09.25: local direction = C_QuestLog and C_QuestLog.GetNextWaypointText
					local direction = C_QuestLog and RQE.API.ResolveClientAPI("C_QuestLog.GetNextWaypointText")
						-- Previous Blizzard call changed 2026.09.25: and C_QuestLog.GetNextWaypointText(questID)
						and RQE.API.Client.C_QuestLog.GetNextWaypointText(questID)
					if direction and direction ~= "" then return nil end
				end
			end
			if smap and sx and sy then
				return sx, sy, smap
			end
		end

		-- Single-point coordinates
		if step.coordinates and step.coordinates.x and step.coordinates.y and step.coordinates.mapID then
			return (step.coordinates.x / 100), (step.coordinates.y / 100), step.coordinates.mapID
		end

		return nil
	end
