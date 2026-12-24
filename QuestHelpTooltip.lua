-- Optional hover details. Omit this file from the TOC to keep the original quest tooltips.
local Help = {}
RQE.QuestHelpTooltip = Help

local api, client = RQE.API, RQE.API.Client
local maxLines = 4

-- Treat protected client data as unavailable, never as a count of zero.
local function Readable(value)
	if issecretvalue and issecretvalue(value) then return nil end
	return value
end

-- Use the step visible for this quest, or the hovered row's own step when another quest has focus.
local function StepIndex(id, rowIndex)
	if tonumber(RQE.ManualPreviewQuestID) == id then
		return tonumber(RQE.ManualPreviewStepIndex)
	end
	local displayed = tonumber(RQE.CurrentDisplayedQuestID)
	if displayed == id and RQE.CurrentDisplayedStepIndex then
		return tonumber(RQE.CurrentDisplayedStepIndex)
	end
	if (not displayed or displayed == id) and not RQE.searchedQuestID
		and tonumber(Readable(api.GetSuperTrackedQuestID())) == id and RQE.AddonSetStepIndex then
		return tonumber(RQE.AddonSetStepIndex)
	end
	return tonumber(rowIndex)
end

-- Read turn-in readiness without running a step check, updating macros or changing focus.
local function Ready(id)
	if RQE.IsQuestReadyForTurnIn then return RQE:IsQuestReadyForTurnIn(id) end
	return Readable(client.C_QuestLog.ReadyForTurnIn(id)) or Readable(client.C_QuestLog.IsComplete(id))
end

-- Store only the visible details and count any overflow for the final line.
local function AddRow(result, label, detail)
	result.count = result.count + 1
	if result.count <= maxLines then
		result[result.count] = { label = label, detail = detail }
	end
end

-- Prefer the localized item name, then an exact item tag from the selected step.
local function ItemName(step, itemID)
	local name = Readable(client.C_Item.GetItemNameByID(itemID))
	if name and name ~= "" then return name end
	return (step.description or ""):match("{item:" .. itemID .. ":([^}]+)}") or ("Item #" .. itemID)
end

-- Count carried items and add credit only for an explicit N+objective amount.
local function Inventory(result, check, negative)
	local count = api.ResolveClientAPI("C_Item.GetItemCount") or api.ResolveClientAPI("GetItemCount")
	if not count or not check.check or #check.check == 0 or not check.neededAmt then return nil end
	if #check.check > 1 and check.logic == "OR" then return nil end
	local satisfied = true
	for i, value in ipairs(check.check) do
		local itemID, raw = tonumber(value), check.neededAmt[i]
		local combined = type(raw) == "string" and raw:match("^%s*(%d+)%s*%+%s*objective%s*$")
		local needed = tonumber(combined or raw)
		if not itemID or itemID <= 0 or not needed or needed < 0 then return nil end
		local carried = tonumber(Readable(count(itemID, false)))
		if not carried then return nil end
		local credit = 0
		if combined then
			local objective = result.objectives[result.index]
			credit = objective and tonumber(Readable(objective.numFulfilled))
			if not credit then return nil end
		end
		local remaining = needed - carried - credit
		if remaining > 0 then
			-- A negated inventory check can satisfy an alternative. Never advise discarding an item.
			if negative then return true end
			local progress = carried .. "/" .. needed
			if combined then progress = carried .. " carried + " .. credit .. " credited" end
			AddRow(result, ItemName(result.step, itemID), progress .. "  |cffffcc66" .. remaining .. " short|r")
			satisfied = false
		end
	end
	if negative then return nil end
	return satisfied
end

-- Show progress toward this step's threshold, which can be smaller than the full quest objective.
local function Objective(result, index, amount)
	local objective = result.objectives[index]
	if not objective then return nil end
	local text = Readable(objective.text)
	local finished = Readable(objective.finished)
	if finished == true or finished == 1 then return true end
	if text and RQE.IsUIInfoMessageObjectiveComplete and RQE:IsUIInfoMessageObjectiveComplete(result.id, text) then
		return true
	end

	local current = tonumber(Readable(objective.numFulfilled))
	local total = tonumber(Readable(objective.numRequired))
	local goal = amount or total
	local percent = Readable(objective.type) == "progressbar"
	if percent then
		local progress = api.ResolveClientAPI("GetQuestProgressBarPercent")
		if not progress then return nil end
		current, total = tonumber(Readable(progress(result.id))), 100
		goal = (not amount or amount == 1) and 100 or (amount == 0.01 and 1 or amount)
	end
	if not current or not goal or goal <= 0 or current < 0 then return nil end
	if current >= goal then
		if finished == false and total and current >= total then return nil end
		return true
	end

	-- A step may advance early. Match the guide's {objectiveRemaining} display after evaluating its check.
	if not percent and total and goal < total then
		local description = result.step and result.step.description
		if type(description) == "string" and description:find("{objectiveRemaining}", 1, true) then
			goal = total
		end
	end

	local label = text and text ~= "" and text or ("Objective " .. index)
	local detail
	if percent then
		detail = ("%g%% left"):format(goal - current)
	elseif total and total > 0 and goal == total then
		detail = (goal - current) .. " left"
		if not label:find("%d+%s*/%s*%d+") then label = current .. "/" .. goal .. " " .. label end
	else
		detail = (goal - current) .. " left for this step"
	end
	AddRow(result, label, "|cffffcc66" .. detail .. "|r")
	-- Replace the normal objectives block only if this line carries its entire content.
	if result.count <= maxLines and #result.objectives == 1 and goal == total and text and text ~= "" then
		result.covered = true
	end
	return false
end

-- Match the case and whitespace handling of CheckDBZoneChange.
local function Normalize(value)
	return (Readable(value) or ""):lower():match("^%s*(.-)%s*$")
end

-- A zone check accepts any listed map or area name. A negated check requires leaving all of them.
local function Zone(result, check, leaving)
	local map = tonumber(Readable(client.C_Map.GetBestMapForUnit("player")))
	local zone, subzone = Normalize(client.GetZoneText()), Normalize(client.GetSubZoneText())
	local realZone = Normalize(client.GetRealZoneText())
	local names, seen = {}, {}
	local matched, unknown = false, false
	for _, value in ipairs(check.check or {}) do
		local id, name = tonumber(value), value
		if id then
			if not map then unknown = true end
			if id == map then matched = true end
			local info = Readable(client.C_Map.GetMapInfo(id))
			name = info and Readable(info.name) or ("Map #" .. id)
		else
			local key = Normalize(value)
			if key == "" then return nil end
			if zone == "" and subzone == "" and realZone == "" then unknown = true end
			if key == zone or key == subzone or key == realZone then matched = true end
		end
		local key = Normalize(name)
		if not seen[key] then names[#names + 1], seen[key] = name, true end
	end
	if #names == 0 or (unknown and not matched) then return nil end
	if matched ~= leaving then return true end
	AddRow(result, (leaving and "Leave " or "Go to ") .. table.concat(names, " or "))
	return false
end

-- Use current quest-log quantities when the step has no specific check or is waiting for turn-in.
local function RemainingObjectives(result)
	for index in ipairs(result.objectives) do
		Objective(result, index)
	end
end

-- Interpret only declarative checks with known semantics. Never run authored conditions from a tooltip.
local function Check(result, check)
	if check.cond then return nil end
	local negative = check.mod == "NOT" or check.logic == "NOT"
	if check.funct == "CheckDBZoneChange" then return Zone(result, check, negative) end
	if check.funct == "CheckDBInventory" then return Inventory(result, check, negative) end
	if negative then return nil end
	if check.funct == "CheckDBObjectiveStatus" then
		return Objective(result, result.index, tonumber(check.neededAmt and check.neededAmt[1]))
	end
	if check.funct == "CheckDBComplete" then
		local target = tonumber(check.check and check.check[1]) or result.id
		if target ~= result.id then
			if not api.IsOnQuest(target) then return nil end
			if Ready(target) then return true end
			AddRow(result, "Complete " .. (api.GetTitleForQuestID(target) or ("quest #" .. target)))
		elseif result.single then
			RemainingObjectives(result)
			if result.count == 0 then AddRow(result, "Not yet ready for turn-in") end
		else
			AddRow(result, "Quest ready for turn-in", "Pending")
		end
		return false
	end
end

-- Distinguish alternatives from required checks. Never present a partial expression as a shopping list.
local function Evaluate(result, checks)
	result.single = #checks == 1
	local join, mixed, partial, met, grouped
	for i, check in ipairs(checks) do
		local mod = check.mod or ""
		if i > 1 then
			if (mod ~= "AND" and mod ~= "OR") or (join and join ~= mod) then mixed = true end
			join = mod
		elseif mod ~= "" and mod ~= "AND" and mod ~= "NOT" then
			mixed = true
		end
		local before = result.count
		local done = Check(result, check)
		if result.count - before > 1 then grouped = true end
		for line = before + 1, #result do result[line].option = i end
		if done == nil then partial = true end
		if done then met = true end
	end
	if not mixed and join == "OR" and met then return false end
	if mixed or partial then
		result.note = "Some step conditions could not be checked."
	elseif join == "OR" and grouped then
		-- A single alternative can require several items together, as in Darkmoon quest 29506.
		result.note = "Complete one numbered option."
		for i, row in ipairs(result) do
			local continuation = i > 1 and result[i - 1].option == row.option
			local prefix = continuation and "    + " or (row.option .. ". ")
			row.label = prefix .. row.label
		end
	elseif join == "OR" then
		result.note = "Any one of these will do."
	end
	return result.count > 0
end

-- Build a fresh, quest-specific snapshot only on hover. Never scan other steps for missing items.
local function Snapshot(id, rowIndex, data, objectives)
	if not id or id <= 0 or not Readable(api.IsOnQuest(id)) then return end
	if api.IsQuestFailed and api.IsQuestFailed(id) then return end
	local result = { id = id, count = 0 }
	if Ready(id) then
		AddRow(result, "|cff66ff99Ready for turn-in|r")
		return result
	end

	local index = StepIndex(id, rowIndex)
	if index == 0 then return end
	if index then
		data = data or RQE.getQuestData(id)
		result.step = data and data[index]
	end
	local step = result.step
	result.index = tonumber(step and step.objectiveIndex) or 1
	result.objectives = objectives or Readable(api.GetQuestObjectives(id)) or {}
	if step and step.checks and #step.checks > 0 then
		if not Evaluate(result, step.checks) then return end
	elseif step and step.funct then
		if not Evaluate(result, { step }) then return end
	else
		RemainingObjectives(result)
	end
	if result.count == 0 then return end
	if result.covered and RQE.IsQuestAutoComplete and RQE:IsQuestAutoComplete(id) then result.covered = false end
	return result
end

-- Add the section below the title and Warband status. Return true only when the objectives would repeat it.
function Help.Add(tooltip, questID, rowIndex, data, objectives)
	local ok, result = pcall(Snapshot, tonumber(Readable(questID)), rowIndex, data, objectives)
	if not ok or not result then return false end
	tooltip:AddLine(" ")
	tooltip:AddLine("What am I missing?", 1, 0.82, 0)
	if result.note then tooltip:AddLine(result.note, 0.72, 0.8, 0.95, true) end
	for _, row in ipairs(result) do
		if row.detail and #row.label + #row.detail <= 53 then
			tooltip:AddDoubleLine(row.label, row.detail, 1, 1, 1, 0.65, 0.87, 1)
		else
			local line = row.detail and (row.label .. "  " .. row.detail) or row.label
			tooltip:AddLine(line, 1, 1, 1, true)
		end
	end
	if result.count > maxLines then
		tooltip:AddLine("+" .. (result.count - maxLines) .. " more", 0.72, 0.8, 0.95)
	end
	return result.covered == true
end
