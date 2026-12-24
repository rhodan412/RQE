-- Optional quest coverage. Remove this file's TOC entry to omit its labels, settings and focus listeners.
local Guidance = {}
RQE.QuestGuidance = Guidance

local api = RQE.API
local client = api.Client
local profileName = api.GameVersion.apiProfile
local supportsLive = profileName == "retail" or profileName == "forever"
local labels = {}
local lastFocus = 0

-- Reuse the shared palette, including on clients without a theme pack.
for status, color in pairs({
	Guided = "Cyan", Partial = "Golden Yellow", Live = "Maya Blue", Unknown = "Silver",
}) do
	local hex = RQE.FontColorOptions[color].hex
	-- A tinted round texture works even when the selected font has no symbol glyphs.
	local dot = ("|TInterface\\COMMON\\Indicator-Gray:12:12:0:0:32:32:0:32:0:32:%d:%d:%d|t"):format(
		tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
	labels[status] = dot .. " |cff" .. hex .. status .. "|r"
end

-- Distinguish usable authored coordinates from empty placeholders in a step.
local function HasDestination(point)
	if type(point) ~= "table" then return false end
	local x, y = tonumber(point.x), tonumber(point.y)
	local mapID = tonumber(point.mapID or point.continentID)
	return mapID and mapID > 0 and x and x > 0 and x <= 100 and y and y > 0 and y <= 100
end

-- A route can contain placeholders before its first valid destination.
local function HasRoute(points)
	if type(points) ~= "table" then return false end
	for _, point in ipairs(points) do
		if HasDestination(point) then return true end
	end
	return false
end

-- A quest can start at a later numbered step. Pickup metadata and empty step tables don't count.
local function HasGuidance(data)
	for index, step in pairs(data) do
		if type(index) == "number" and index > 0 and index % 1 == 0 and type(step) == "table" then
			if type(step.description) == "string" and step.description:find("%S") then return true end
			if HasDestination(step.coordinates) or HasRoute(step.coordinateHotspots)
				or HasRoute(step.coordOrder) then return true end
		end
	end
	return false
end

-- Keep unavailable or restricted waypoint data out of comparisons and tooltip text.
local function Readable(value)
	if issecretvalue and issecretvalue(value) then return nil end
	return value
end

-- Accept a real normalized waypoint, including points on a map edge.
local function ValidPoint(x, y)
	x, y = Readable(x), Readable(y)
	return type(x) == "number" and type(y) == "number" and x >= 0 and x <= 1 and y >= 0 and y <= 1
		and (x > 0 or y > 0)
end

-- Only an active quest with usable Blizzard directions qualifies for Live.
local function HasLiveGuidance(questID)
	if not api.IsOnQuest(questID) then return false end
	local log = client.C_QuestLog
	local text = Readable(log.GetNextWaypointText(questID))
	if type(text) == "string" and text:find("%S") then return true end

	local mapID, x, y = log.GetNextWaypoint(questID)
	mapID, x, y = Readable(mapID), Readable(x), Readable(y)
	if type(mapID) == "number" and mapID > 0 then
		if type(x) == "number" and y == nil then
			x = Readable(client.C_AreaPoiInfo.GetAreaPOIInfo(mapID, x))
		end
		if type(x) == "table" then
			local point = Readable(x.position) or x
			x, y = point.x, point.y
		end
		if ValidPoint(x, y) then return true end
	end

	local questMap = Readable(client.GetQuestUiMapID(questID))
	if type(questMap) == "number" and questMap > 0 and ValidPoint(log.GetNextWaypointForMap(questID, questMap)) then
		return true
	end
	local playerMap = Readable(client.C_Map.GetBestMapForUnit("player"))
	return type(playerMap) == "number" and playerMap > 0 and playerMap ~= questMap
		and ValidPoint(log.GetNextWaypointForMap(questID, playerMap))
end

-- Follow DatabaseMain's effective entry, including sandbox overrides, on each render or hover.
local function CoverageText(questID, data)
	questID = tonumber(Readable(questID))
	if not questID or questID <= 0 then return nil end
	data = data or RQE.getQuestData(questID)
	if type(data) ~= "table" then return labels.Unknown end
	if HasGuidance(data) then return labels.Guided end
	if supportsLive then
		local ok, live = pcall(HasLiveGuidance, questID)
		if ok and live then return labels.Live end
	end
	return labels.Partial
end

-- Fill the left side of the existing Quest ID footer only when tooltip coverage is enabled.
function Guidance.TooltipText(questID, data)
	if RQE.db.profile.showGuidanceTooltips ~= false then return CoverageText(questID, data) end
end

-- Insert one reusable line between the row's last metadata line and its objectives.
function Guidance.Attach(row, questID, objectives, focused)
	local profile = RQE.db.profile
	local label = row.rqeGuidanceLabel
	if row.QuestTypeLabel then row.QuestTypeLabel:SetShown(profile.enableQuestTypeDisplay == true) end
	local eligible = profile.showGuidanceTracker ~= false
	if eligible and profile.guidanceFocusedOnly == true then
		if focused == nil then focused = api.GetSuperTrackedQuestID() == questID end
		if focused then lastFocus = questID end
		eligible = focused
	end
	local text = eligible and CoverageText(questID)
	if not text then
		if label then label:Hide() end
		return
	end
	if not label then
		label = row:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		label:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", 11, "OUTLINE")
		label:SetJustifyH("LEFT")
		row.rqeGuidanceLabel = label
	end
	-- The renderer has just anchored the objectives below distance, zone, type or title.
	label:ClearAllPoints()
	label:SetPoint(objectives:GetPoint(1))
	label:SetText(text)
	label:Show()
	objectives:ClearAllPoints()
	objectives:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -3)
end

-- Use the tracker's existing coalesced redraw for layout and profile changes.
local function RefreshTracker()
	if RQE.RequestQuestTrackerRefresh then RQE:RequestQuestTrackerRefresh() end
end

-- Selection can change without a watch-list update, especially with virtual Classic tracking.
local function FocusChanged()
	local profile = RQE.db.profile
	if profile.showGuidanceTracker == false or profile.guidanceFocusedOnly ~= true then return end
	local focus = api.GetSuperTrackedQuestID() or 0
	if focus == lastFocus then return end
	lastFocus = focus
	RefreshTracker()
end

-- Apply the default only when the player has not chosen a value for this profile.
local function Toggle(key, name, description, order, default)
	return {
		type = "toggle", name = name, desc = description, order = order, width = "full",
		-- Read the current profile after a profile switch.
		get = function()
			local value = RQE.db.profile[key]
			if value == nil then return default ~= false end
			return value
		end,
		-- Update the dependent toggle and only redraw for settings that affect tracker layout.
		set = function(_, enabled)
			RQE.db.profile[key] = enabled
			if key ~= "showGuidanceTooltips" then RefreshTracker() end
			LibStub("AceConfigRegistry-3.0"):NotifyChange("RQE_Main")
		end,
	}
end

-- Add the shared Smart Tracking controls when RQE composes its two settings interfaces.
function Guidance.AddOptions(options)
	local badge = options.enableQuestTypeDisplay
	if badge and badge.set then
		local setBadge = badge.set
		-- Re-anchor the coverage line when the player shows or hides the quest type.
		badge.set = function(info, enabled)
			setBadge(info, enabled)
			RefreshTracker()
		end
	end
	options.showGuidanceTooltips = Toggle("showGuidanceTooltips", "Show guidance coverage in tooltips",
		"Guided has RQE steps. Partial has a quest entry only. Live uses Blizzard directions. Unknown has no entry.", 6)
	options.showGuidanceTracker = Toggle("showGuidanceTracker", "Show guidance coverage in Quest Tracker",
		"Show the available guidance above each eligible quest's objectives.", 7)
	options.guidanceFocusedOnly = Toggle("guidanceFocusedOnly", "Only show tracker coverage for the supertracked quest",
		"Turn this on to hide coverage on other tracked quests.", 8, false)
	-- Keep the focus preference while tracker coverage is turned off.
	options.guidanceFocusedOnly.disabled = function() return RQE.db.profile.showGuidanceTracker == false end
	for _, event in ipairs({ "OnProfileChanged", "OnProfileCopied", "OnProfileReset" }) do
		RQE.db.RegisterCallback(Guidance, event, RefreshTracker)
	end
end

local events = CreateFrame("Frame")
pcall(events.RegisterEvent, events, supportsLive and "SUPER_TRACKING_CHANGED" or "SUPER_TRACKED_QUEST_CHANGED")
events:SetScript("OnEvent", FocusChanged)
if api.GameVersion.usesLegacyQuestLog then
	hooksecurefunc(api, "SetSuperTrackedQuestID", FocusChanged)
	hooksecurefunc(api, "RetireLegacyQuestFocus", FocusChanged)
end
