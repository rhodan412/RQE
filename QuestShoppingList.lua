-- Optional quest shopping list. Comment out this file in a TOC to remove the menu entry and window.
local api, ui = RQE.API, RQE.UI
RQE.QuestShoppingList = {}
local window

-- Never turn a protected client value into a zero quantity or a lookup key.
local function Read(value)
	if issecretvalue and issecretvalue(value) then return nil end
	return value
end

-- Only whole positive IDs and quantities are suitable for item searches.
local function Positive(value)
	local n = tonumber(Read(value))
	if n and n > 0 and n <= 2147483647 and n % 1 == 0 then return n end
end

-- Follow manual previews and the native or virtual focus without advancing or saving any steps.
local function SelectedStep(id)
	if Positive(RQE.ManualPreviewQuestID) == id then return Positive(RQE.ManualPreviewStepIndex) end
	local displayed = Positive(RQE.CurrentDisplayedQuestID)
	if displayed == id and RQE.CurrentDisplayedStepIndex then
		return Positive(RQE.CurrentDisplayedStepIndex)
	end
	if (not displayed or displayed == id) and not RQE.searchedQuestID
		and Positive(api.GetSuperTrackedQuestID()) == id and RQE.AddonSetStepIndex then
		return Positive(RQE.AddonSetStepIndex)
	end
	return Positive(RQE.trackerQuestStepCache and RQE.trackerQuestStepCache[id])
end

-- Read each carried count once per snapshot. Bank and account storage are deliberately excluded.
local function Carried(list, id)
	if list.bags[id] == nil then
		local count = list.getCount and tonumber(Read(list.getCount(id, false)))
		list.bags[id] = count and count >= 0 and count or false
	end
	return list.bags[id]
end

-- Read only literal RQE purchase instructions. Never execute a macro or infer an ID from a quest check.
local function Purchase(step, total)
	if type(step.macro) ~= "table" then return end
	for _, body in ipairs(step.macro) do
		if type(body) == "string" then
			for line in body:gmatch("[^\r\n]+") do
				local method, args = line:match("^%s*/run%s+RQE:(%w+)%s*%(([^()]*)%)%s*;?%s*$")
				if method == "SearchPreparePurchaseConfirmAH" or method == "BuyItemByItemID" then
					local id, amount = args:match("^%s*(%d+)%s*,%s*(%d+)%s*$")
					-- Older fishing steps use x for the remaining objective quantity.
					if not id and total and method == "SearchPreparePurchaseConfirmAH" then
						id = args:match("^%s*(%d+)%s*,%s*x%s*$")
					end
					id = Positive(id or args:match("^%s*(%d+)%s*$"))
					if id then return id, Positive(amount), method == "BuyItemByItemID" end
				end
			end
		end
	end
end

-- Repeated instructions for one item (for example, a vendor in each faction) describe the same supply.
local function Require(quest, id, amount, optional, vendor, index, progress, consumed)
	if not id or not amount or amount <= 0 then return end
	optional = optional == true
	local previous = quest.items[id]
	if not previous or previous.amount < amount then
		quest.items[id] = { amount = amount, optional = optional, vendor = vendor, index = index,
			progress = progress or 0, consumed = consumed or 0 }
	elseif previous.amount == amount then
		-- Repeated steps can describe the same objective through both a bag check and a log check.
		previous.progress = math.max(previous.progress, progress or 0)
		previous.consumed = math.max(previous.consumed, consumed or 0)
		if (previous.optional and not optional) or (previous.optional == optional and index < previous.index) then
			previous.index = index
		end
		previous.optional = previous.optional and optional
		previous.vendor = previous.vendor and vendor
	end
end

-- Only explicit N+objective checks count credit in addition to the carried stack.
local function InventoryAmount(raw, credit, quantity)
	local combined = type(raw) == "string" and raw:match("^%s*(%d+)%s*%+%s*objective%s*$")
	if combined then
		if not credit or credit < 0 then return nil, true end
		return tonumber(combined) - credit, false, credit
	end
	local amount = Positive(raw)
	if amount then return math.max(amount, quantity or 0) end
end

-- Keep the full quest goal and progress together even when the client credits another item quality.
local function Objective(quest, index, id, total, credit, vendor)
	if not id then return end
	if not total or not credit or credit < 0 then
		quest.list.unknown = "Quest objective progress is unavailable."
		return
	end
	if credit >= total then return end
	Require(quest, id, total, false, vendor, index, credit)
end

-- Resolve a positive inventory choice already satisfied by carried items or explicit objective credit.
local function InventoryMet(list, check, credit, purchase, quantity)
	if type(check.check) ~= "table" or not check.check[1] or type(check.neededAmt) ~= "table" then return false end
	local any = check.logic == "OR"
	for i, value in ipairs(check.check) do
		local id = Positive(value)
		local amount = InventoryAmount(check.neededAmt[i], credit, id == purchase and quantity)
		local carried = id and Carried(list, id)
		local met = amount and carried and carried >= amount
		if any and met then return true end
		if not any and not met then return false end
	end
	return not any
end

-- Treat OR within an item group separately from OR between checks, such as a choice of zones.
local function Inventory(quest, index, check, alternative, credit, purchase, quantity, vendor)
	if type(check.check) ~= "table" or type(check.neededAmt) ~= "table" then return end
	local choice = check.logic == "OR" and #check.check > 1
	if choice and InventoryMet(quest.list, check, credit, purchase, quantity) then return end
	for i, value in ipairs(check.check) do
		local id, raw = Positive(value), check.neededAmt[i]
		local amount, unknown, consumed = InventoryAmount(raw, credit, id == purchase and quantity)
		if id and amount then
			Require(quest, id, amount, alternative or choice, id == purchase and vendor, index, nil, consumed)
		elseif id and unknown then
			quest.list.unknown = "Quest objective progress is unavailable."
		end
	end
end

-- Exclude scripted and negated checks without invoking their conditions.
local function PositiveCheck(check)
	return not check.cond and check.auction ~= false and check.mod ~= "NOT" and check.logic ~= "NOT"
end

-- Match a tagged collection item to the actual log label, including localized and singular item names.
local function CollectionItem(list, objective, description)
	if not objective or Read(objective.type) ~= "item" or type(description) ~= "string" then return end
	local text = Read(objective.text)
	if type(text) ~= "string" then return end
	local label = text:gsub("%d+%s*/%s*%d+", ""):match("^%s*(.-)%s*:?%s*$")
	local tag = api.GetGroundCollectionReference(description)
	if not tag or label == "" or not Positive(tag.itemID) then return end
	if tag.itemName == label then return tag.itemID end
	if list.getInfo and Read(list.getInfo(tag.itemID)) == label then return tag.itemID end
end

-- Read the indexed objective and authored checks. Offer alternatives separately from mandatory supplies.
local function Step(quest, step, index)
	if not PositiveCheck(step) then return end
	if not step.checks and step.funct ~= "CheckDBInventory" and step.funct ~= "CheckDBObjectiveStatus" then return end
	local number = Positive(step.objectiveIndex) or 1
	local objective = quest.objectives[number]
	local credit = objective and tonumber(Read(objective.numFulfilled))
	local total = objective and Positive(objective.numRequired)
	local finished = objective and Read(objective.finished)
	if finished == true or finished == 1 then return end
	local checks = step.checks and step.checks[1] and step.checks or { step }
	local purchase, quantity, vendor = Purchase(step, total)
	local alternative, mixed, inventory
	for _, check in ipairs(checks) do
		if check.mod == "OR" then alternative = true end
		if check.mod == "AND" then mixed = true end
		if check.funct == "CheckDBInventory" and PositiveCheck(check) then inventory = true end
	end
	if alternative then
		-- Mixed expressions can identify a vendor supply, but cannot establish a mandatory purchase.
		if mixed and not purchase then return end
		for _, check in ipairs(checks) do
			if PositiveCheck(check) then
				if check.funct == "CheckDBInventory" and InventoryMet(quest.list, check, credit, purchase, quantity) then
					return
				end
				if check.funct == "CheckDBObjectiveStatus" then
					local goal = Positive(check.neededAmt and check.neededAmt[1]) or total
					if credit and goal and credit >= goal then return end
				end
			end
		end
	end
	if inventory then
		for _, check in ipairs(checks) do
			if check.funct == "CheckDBInventory" and PositiveCheck(check) then
				Inventory(quest, index, check, alternative, credit, purchase, quantity, vendor)
			end
		end
	elseif #checks == 1 and checks[1].funct == "CheckDBObjectiveStatus" and PositiveCheck(checks[1]) then
		-- Objective checks contain quest IDs. A matching item tag ties a purchase macro to this objective.
		local id = objective and Positive(objective.itemID)
		if not id then
			if purchase and api.RichTextContainsItem(step.description, purchase) then
				id = purchase
			elseif not purchase then
				id = CollectionItem(quest.list, objective, step.description)
			end
		end
		if id and (not objective or Read(objective.type) ~= "progressbar") then
			local target = total or quantity or Positive(checks[1].neededAmt and checks[1].neededAmt[1])
			Objective(quest, index, id, target, credit, vendor)
		end
	end
end

-- Allow active area objectives even when they have no ordinary quest-log row.
local function ActiveQuest(id)
	return id and (Read(api.IsOnQuest(id)) or (api.IsTaskQuestActive and Read(api.IsTaskQuestActive(id))))
end

-- Combine requirements across distinct quests, then subtract the player's shared bag stack once.
local function AddQuest(list, id, stepIndex)
	if not id or list.seen[id] then return end
	list.seen[id] = true
	if not ActiveQuest(id) then return end
	if api.IsQuestFailed(id) then return end
	list.active = list.active + 1
	if RQE.IsQuestReadyForTurnIn and RQE:IsQuestReadyForTurnIn(id) then return end
	local log = api.Client.C_QuestLog
	if Read(log.ReadyForTurnIn(id)) or Read(log.IsComplete(id)) then return end
	local data = RQE.getQuestData(id) or {}
	local quest = { list = list, items = {}, objectives = Read(api.GetQuestObjectives(id)) or {} }
	if stepIndex then
		if data[stepIndex] then Step(quest, data[stepIndex], stepIndex) end
	else
		for index, step in pairs(data) do
			if type(index) == "number" and index > 0 and type(step) == "table" then Step(quest, step, index) end
		end
		-- A client may report a concrete item ID even for a quest without authored steps.
		for _, obj in ipairs(quest.objectives) do
			local itemID = Positive(obj.itemID)
			local finished = Read(obj.finished)
			if itemID and not quest.items[itemID] and finished ~= true and finished ~= 1 and Read(obj.type) == "item" then
				Objective(quest, nil, itemID, Positive(obj.numRequired), tonumber(Read(obj.numFulfilled)))
			end
		end
	end
	for itemID, need in pairs(quest.items) do
		local item = list.items[itemID] or { id = itemID, need = 0, progress = 0, consumed = 0, sources = {} }
		list.items[itemID] = item
		local total = need.amount + need.consumed
		item.need = item.need + total
		item.progress = math.max(item.progress, need.progress)
		item.consumed = item.consumed + need.consumed
		item.optional = item.optional or need.optional
		item.vendor = item.vendor or need.vendor
		item.sources[#item.sources + 1] = { id = id, step = need.index, amount = total }
	end
end

-- Resolve localized names, links and binding rules only for items that are still missing.
local function Describe(list, item)
	local info = list.getInfo and { list.getInfo(item.id) } or {}
	item.name, item.link, item.icon = Read(info[1]), Read(info[2]), Read(info[10])
	local binding = Read(info[14])
	if not item.name or item.name == "" or binding == nil then
		list.waiting[item.id] = true
		if not item.name or item.name == "" then item.name = "Item #" .. item.id end
		item.note = "Item details unavailable"
		return
	end
	local accountBound = C_Item and C_Item.IsItemBindToAccountUntilEquip
	item.tradeable = (binding == 0 or binding == 2 or binding == 3)
		and not (accountBound and accountBound(item.link or item.id))
	if not item.tradeable then item.note = "Collect only"
	elseif item.optional then item.note = "Alternative"
	elseif item.vendor then item.note = "Vendor" end
end

-- Keep the row order stable as bag quantities change and item names finish loading.
local function ByName(a, b)
	if a.name == b.name then return a.id < b.id end
	return a.name < b.name
end

-- Use the tracker's cross-client watch APIs. Keep a separate copy of Classic's mutable virtual watch set.
local function TrackedIDs()
	local log = api.Client.C_QuestLog
	local ids, virtual = {}
	for i = 1, log.GetNumQuestWatches() do
		ids[#ids + 1] = Positive(log.GetQuestIDForQuestWatchIndex(i))
	end
	for i = 1, log.GetNumWorldQuestWatches() do
		ids[#ids + 1] = Positive(log.GetQuestIDForWorldQuestWatchIndex(i))
	end
	if RQE.ClassicVirtualQuestWatches then
		virtual = {}
		for id in pairs(RQE.ClassicVirtualQuestWatches) do
			virtual[id] = true
			ids[#ids + 1] = Positive(id)
		end
	end
	return ids, virtual
end

-- Build only the requested view, never scanning expansion tables or selecting another quest.
local function Snapshot()
	local list = { seen = {}, items = {}, bags = {}, waiting = {}, active = 0 }
	list.getCount = api.ResolveClientAPI("C_Item.GetItemCount") or api.ResolveClientAPI("GetItemCount")
	list.getInfo = api.ResolveClientAPI("C_Item.GetItemInfo") or api.ResolveClientAPI("GetItemInfo")
	if window.mode == "tracked" then
		local ok, ids, virtual = pcall(TrackedIDs)
		if not ok then return { unknown = "Could not read tracked quests.", waiting = {} } end
		list.virtual = virtual
		for _, id in ipairs(ids) do AddQuest(list, id) end
	elseif window.mode == "step" then
		list.step = SelectedStep(window.questID)
		if list.step then AddQuest(list, window.questID, list.step) end
	else
		AddQuest(list, window.questID)
	end
	for id, item in pairs(list.items) do
		-- Watched quests can credit the same stack. Only N+objective adds credit beyond the shared stock.
		local carried = Carried(list, id)
		item.have = carried and math.max(carried, item.progress) + item.consumed
		if not item.have then
			list.unknown = "Bag counts are unavailable."
		elseif item.need > item.have then
			item.short = item.need - item.have
			Describe(list, item)
			list[#list + 1] = item
		end
	end
	table.sort(list, ByName)
	return list
end

-- Enable the handoff only when Auctionator supports temporary searches with quantities.
local function AuctionAPI()
	local v1 = Auctionator and Auctionator.API and Auctionator.API.v1
	if v1 and type(v1.MultiSearchAdvanced) == "function" then return v1 end
end

-- Supply the focused chat edit box first, then the visible modern or legacy Auction House search field.
local function InsertItem(item)
	local active = ChatFrameUtil and ChatFrameUtil.GetActiveWindow or ChatEdit_GetActiveWindow
	local chat = active and active()
	if chat then
		if C_ChatInfo and C_ChatInfo.InChatMessagingLockdown and C_ChatInfo.InChatMessagingLockdown() then
			return "Chat is currently restricted."
		end
		local insert = ChatFrameUtil and ChatFrameUtil.InsertLink or ChatEdit_InsertLink
		if insert and insert(item.link or item.name) ~= false then return end
		return "Unable to insert the item into chat."
	end
	local auction = AuctionHouseFrame
	if auction and auction:IsShown() then
		if auction.SetSearchText then auction:SetSearchText(item.name) return end
		local bar = auction.SearchBar
		if bar and bar.SetSearchText then bar:SetSearchText(item.name) return end
		if bar and bar.SearchBox then bar.SearchBox:SetText(item.name) return end
	end
	if AuctionFrame and AuctionFrame:IsShown() and BrowseName and BrowseName:IsVisible() then
		BrowseName:SetText(item.name)
		return
	end
	if item.link and HandleModifiedItemClick and HandleModifiedItemClick(item.link) then return end
	return "Open chat or the Auction House search field first."
end

-- Track explicit choices by item ID, independent of row order or refreshed quantities.
local function Chosen(item)
	if not item.tradeable then return false end
	local choice = window.choices[item.id]
	if choice ~= nil then return choice end
	return not item.optional and not item.vendor
end

-- Reflect the current selection without recounting bags or rebuilding the window.
local function UpdateSelection()
	local selected = 0
	for _, item in ipairs(window.list) do
		if Chosen(item) then selected = selected + 1 end
	end
	local available = AuctionAPI() ~= nil
	window.export:SetShown(available)
	window.export:SetEnabled(available and selected > 0 and not window.list.unknown and not next(window.list.waiting))
	window.status:SetText(available and (selected .. " selected for a temporary Auctionator search") or "Auctionator unavailable")
	if window.list.unknown then
		window.status:SetText(#window.list == 0 and "Refresh to retry." or (window.list.unknown .. " Refresh to retry."))
	elseif next(window.list.waiting) then
		window.status:SetText("Waiting for item details. Refresh to retry.")
	elseif #window.list == 0 then
		window.status:SetText("")
	end
end

-- Explain which quests contributed to this quantity without adding permanent rows for every source.
local function ShowSources(row)
	local item = row.item
	GameTooltip:SetOwner(row, "ANCHOR_LEFT")
	GameTooltip:SetText(item.name)
	for _, source in ipairs(item.sources) do
		local title = RQE:GetQuestReferenceTitle(source.id) or ("Quest #" .. source.id)
		if source.step then title = title .. "  ·  Step " .. source.step end
		GameTooltip:AddDoubleLine(title, tostring(source.amount), 1, 1, 1, 1, 0.82, 0)
	end
	GameTooltip:AddLine("Shift-click to link in chat or fill the auction search.", 0.7, 0.85, 1, true)
	GameTooltip:Show()
end

-- Shift-click transfers an item without toggling its inclusion in the list.
local function ClickRow(row)
	local item = row.item
	if api.Client.IsShiftKeyDown() then
		if window.list.waiting[item.id] and not item.link then
			window.status:SetText("Item details are not available yet.")
			return
		end
		local ok, message = pcall(InsertItem, item)
		UpdateSelection()
		if not ok or message then window.status:SetText(ok and message or "This field cannot accept the item.") end
	elseif item.tradeable and AuctionAPI() then
		window.choices[item.id] = not Chosen(item)
		row.check:SetChecked(Chosen(item))
		UpdateSelection()
	end
end

-- Align one line of text within the title, item list or footer.
local function Label(parent, font, point, x, y, width, justify)
	local text = parent:CreateFontString(nil, "OVERLAY", font)
	text:SetPoint(point, parent, point, x, y)
	text:SetWidth(width)
	text:SetJustifyH(justify or "LEFT")
	text:SetWordWrap(false)
	return text
end

-- Pool rows so repeating a refresh or changing scope doesn't allocate another set of controls.
local function CreateRow(index)
	local row = CreateFrame("Button", nil, window.content)
	row:SetSize(window.content:GetWidth(), 44)
	row:SetPoint("TOPLEFT", 0, -44 * (index - 1))
	row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
	row.check = CreateFrame("CheckButton", nil, row, "UICheckButtonTemplate")
	row.check:SetSize(24, 24)
	row.check:SetPoint("LEFT", 0, 0)
	row.check:EnableMouse(false)
	row.icon = row:CreateTexture(nil, "ARTWORK")
	row.icon:SetSize(30, 30)
	row.icon:SetPoint("LEFT", 28, 0)
	local nameWidth = row:GetWidth() - 246
	row.name = Label(row, "GameFontHighlight", "LEFT", 66, 8, nameWidth)
	row.note = Label(row, "GameFontDisableSmall", "LEFT", 66, -9, nameWidth)
	row.have = Label(row, "GameFontHighlight", "RIGHT", -124, 0, 54, "RIGHT")
	row.need = Label(row, "GameFontHighlight", "RIGHT", -64, 0, 54, "RIGHT")
	row.short = Label(row, "GameFontNormal", "RIGHT", -4, 0, 54, "RIGHT")
	row:SetScript("OnClick", ClickRow)
	row:SetScript("OnEnter", ShowSources)
	-- Release this row's tooltip when the cursor moves away.
	row:SetScript("OnLeave", function() GameTooltip:Hide() end)
	window.rows[index] = row
	return row
end

-- Reuse the same visible list on bag changes, explicit refresh and item data arrival.
local function Refresh()
	window.pending = nil
	local ok, list = pcall(Snapshot)
	if not ok then list = { unknown = "Could not build the shopping list.", waiting = {} } end
	window.list = list
	local title
	if window.mode == "tracked" then
		title = list.active and (list.active .. (list.active == 1 and " tracked quest" or " tracked quests"))
			or "Tracked quests"
	else
		title = RQE:GetQuestReferenceTitle(window.questID) or ("Quest #" .. window.questID)
		if list.step then title = title .. "  ·  Step " .. list.step end
	end
	window.title:SetText(title)
	for i, item in ipairs(list) do
		local row = window.rows[i] or CreateRow(i)
		if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
		row.item = item
		row.icon:SetTexture(item.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
		row.name:SetText(item.name)
		local source = item.sources[1]
		local note = #item.sources > 1 and (#item.sources .. " quests") or
			(window.mode == "tracked" and RQE:GetQuestReferenceTitle(source.id)) or
			(source.step and ("Step " .. source.step)) or "Quest objective"
		row.note:SetText(item.note and (item.note .. "  ·  " .. note) or note)
		row.have:SetText(tostring(item.have))
		row.need:SetText(tostring(item.need))
		row.short:SetText(tostring(item.short))
		row.check:SetShown(item.tradeable == true and AuctionAPI() ~= nil)
		row.check:SetChecked(Chosen(item))
		row:Show()
	end
	for i = #list + 1, #window.rows do
		if GameTooltip:IsOwned(window.rows[i]) then GameTooltip:Hide() end
		window.rows[i].item = nil
		window.rows[i]:Hide()
	end
	window.content:SetHeight(math.max(1, #list * 44))
	window.empty:SetShown(#list == 0)
	if #list == 0 then
		local reason = "No missing supplies identified for this view."
		if list.unknown then reason = list.unknown
		elseif window.mode == "step" and not list.step then reason = "Select a step in the Quest Helper first."
		elseif list.active == 0 then
			reason = window.mode == "tracked" and "No active tracked quests." or "This quest is not active."
		end
		window.empty:SetText(reason)
	end
	UpdateSelection()
	window:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
	if next(list.waiting) then
		window:RegisterEvent("GET_ITEM_INFO_RECEIVED")
		local request = api.ResolveClientAPI("C_Item.RequestLoadItemDataByID")
		for id in pairs(list.waiting) do
			if request and not window.requested[id] then
				window.requested[id] = true
				pcall(request, id)
			end
		end
	end
end

-- Capture the selected items so the search can be checked against the quantities the player saw.
local function Selection(list)
	local selected, count = {}, 0
	for _, item in ipairs(list) do
		if Chosen(item) then
			selected[item.id] = item
			count = count + 1
		end
	end
	return selected, count
end

-- Use the profession search API, which opens Shopping, expands the temporary list and starts the search.
local function StartTemporarySearch(auction, searches)
	-- Auctionator replaces any list with this exact localized name, even one a player saved manually.
	local manager = Auctionator.Shopping and Auctionator.Shopping.ListManager
	if manager and manager.GetIndexForName and AUCTIONATOR_L_TEMPORARY_LOWER_CASE then
		local name = "RQE (" .. AUCTIONATOR_L_TEMPORARY_LOWER_CASE .. ")"
		if manager:GetIndexForName(name) and not manager:GetByName(name):IsTemporary() then
			return false, "Rename your saved " .. name .. " list in Auctionator first."
		end
	end
	return auction.MultiSearchAdvanced("RQE", searches)
end

-- Recheck the selected shortages before sending exact item names and quantities to Auctionator.
local function Export()
	local auction = AuctionAPI()
	local previous, count = Selection(window.list)
	Refresh()
	if not auction or window.list.unknown or next(window.list.waiting) then return end
	local selected, current = Selection(window.list)
	local changed = count ~= current
	for id, item in pairs(selected) do
		local old = previous[id]
		if not old or item.short ~= old.short or item.name ~= old.name then changed = true end
	end
	if changed then
		window.status:SetText("Supplies changed. Review the updated list first.")
		return
	end
	if current == 0 then return end
	if not ((AuctionHouseFrame and AuctionHouseFrame:IsShown()) or (AuctionFrame and AuctionFrame:IsShown())) then
		window.status:SetText("Open the Auction House to start a temporary search.")
		return
	end
	local tab = AuctionatorTabs_Shopping
	if tab and tab.IsEnabled and not tab:IsEnabled() then
		window.status:SetText("Auctionator's Shopping tab is unavailable.")
		return
	end
	local searches, names = {}, {}
	for _, item in ipairs(window.list) do
		if selected[item.id] then
			if names[item.name] then
				window.status:SetText("Two items share a name. Select one at a time.")
				return
			end
			names[item.name] = true
			searches[#searches + 1] = { searchString = item.name, isExact = true, quantity = item.short }
		end
	end
	local ok, result, reason = pcall(StartTemporarySearch, auction, searches)
	if not ok or result == false then
		window.status:SetText(reason or "Auctionator could not start the temporary search.")
	else
		window.status:SetText("Started a temporary Auctionator search for " .. current .. (current == 1 and " item." or " items."))
	end
end

-- Batch watch, bag and objective changes. A manual refresh or tab change supersedes the queued work.
local function QueueRefresh(frame)
	if frame.pending then return end
	frame.pending = true
	local snapshot = frame.list
	-- Refresh only if the original view is still open and has not already been rebuilt.
	C_Timer.After(0.15, function()
		if frame:IsShown() and frame.list == snapshot then Refresh() end
	end)
end

-- Classic can change virtual watches in place or replace them during a tracker search or restore.
local function CheckVirtualWatches()
	if not window:IsShown() or window.mode ~= "tracked" or window.pending then return end
	local previous, current = window.list.virtual, RQE.ClassicVirtualQuestWatches
	if not previous or not current then
		if previous ~= current then QueueRefresh(window) end
		return
	end
	for id in pairs(current) do
		if not previous[id] then return QueueRefresh(window) end
	end
	for id in pairs(previous) do
		if not current[id] then return QueueRefresh(window) end
	end
end

-- Start each view at the top and keep its selection separate from the previous scope.
local function SetMode(button)
	window.mode = button.mode
	if window.mode == "tracked" then
		window:RegisterEvent("QUEST_WATCH_LIST_CHANGED")
		-- The legacy tracker saves both individual virtual watches and bulk selections through this method.
		if not window.virtualHooked and RQE.AddClassicVirtualQuestWatch and RQE.SaveTrackedQuestsToCharacter then
			hooksecurefunc(RQE, "SaveTrackedQuestsToCharacter", CheckVirtualWatches)
			window.virtualHooked = true
		end
	else
		window:UnregisterEvent("QUEST_WATCH_LIST_CHANGED")
	end
	window.choices, window.requested, window.received = {}, {}, {}
	for _, tab in ipairs(window.tabs) do
		tab:SetEnabled(tab ~= button and window.questID ~= nil)
		tab.marker:SetShown(tab == button)
	end
	window.scroll:SetVerticalScroll(0)
	Refresh()
end

-- Filter objective and cache updates only. A changed watch list can include previously unseen quests.
local function OnChange(frame, event, id, success)
	if event == "QUEST_WATCH_UPDATE" then
		local questID = Positive(id)
		if questID and frame.list.seen and not frame.list.seen[questID] then return end
	elseif event == "GET_ITEM_INFO_RECEIVED" then
		if not frame.list.waiting[id] or success == false or frame.received[id] then return end
		frame.received[id] = true
	end
	QueueRefresh(frame)
end

-- Use the same themed buttons as the quest notes and contribution dialogs.
local function Button(label, point, x, y, width, action, options)
	local button = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
	button:SetSize(width, 28)
	button:SetPoint(point, window, point, x, y)
	button:SetText(label)
	button:SetScript("OnClick", action)
	ui:StyleTextButton(button, options)
	return button
end

-- Build a single movable window on first use and register its controls for live theme changes.
local function CreateWindow()
	local frame = CreateFrame("Frame", "RQEQuestShoppingListFrame", UIParent, "BackdropTemplate")
	window = frame
	frame:Hide()
	local width = math.min(590, UIParent:GetWidth() - 32)
	frame:SetSize(width, math.min(446, UIParent:GetHeight() - 32))
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	local backdrop = { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		edgeSize = 14, insets = { left = 4, right = 4, top = 4, bottom = 4 } }
	frame:SetBackdrop(backdrop)
	frame:SetBackdropColor(0.025, 0.035, 0.055, 0.98)
	ui:StylePanel(frame, 0.98, "menu")
	Label(frame, "GameFontNormal", "TOP", 0, -14, width - 72, "CENTER"):SetText("Quest Shopping List")
	frame.title = Label(frame, "GameFontHighlight", "TOP", 0, -39, width - 44, "CENTER")
	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetSize(22, 22)
	close:SetPoint("TOPRIGHT", -7, -6)
	-- Dismiss this dialog without altering tracking, focus or Auctionator.
	close:SetScript("OnClick", function() frame:Hide() end)
	ui:StyleIconButton(close, "Close", { size = 22 })
	frame.tabs, frame.rows = {}, {}
	local tabWidth = (width - 52) / 3
	for i, spec in ipairs({ {"quest", "This quest"}, {"step", "Current step"}, {"tracked", "Tracked quests"} }) do
		local tab = Button(spec[2], "TOPLEFT", 20 + (i - 1) * (tabWidth + 6), -62, tabWidth, SetMode)
		tab.mode = spec[1]
		tab.marker = tab:CreateTexture(nil, "OVERLAY")
		tab.marker:SetTexture("Interface\\Buttons\\UI-CheckBox-Check")
		tab.marker:SetSize(20, 20)
		tab.marker:SetPoint("LEFT", 6, 0)
		frame.tabs[i] = tab
	end
	Label(frame, "GameFontNormalSmall", "TOPLEFT", 32, -102, width - 260):SetText("Item")
	Label(frame, "GameFontNormalSmall", "TOPRIGHT", -172, -102, 54, "RIGHT"):SetText("Have")
	Label(frame, "GameFontNormalSmall", "TOPRIGHT", -112, -102, 54, "RIGHT"):SetText("Need")
	Label(frame, "GameFontNormalSmall", "TOPRIGHT", -52, -102, 54, "RIGHT"):SetText("Missing")
	local panel = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	panel:SetPoint("TOPLEFT", 20, -120)
	panel:SetPoint("BOTTOMRIGHT", -20, 104)
	panel:SetBackdrop(backdrop)
	panel:SetBackdropColor(0.04, 0.04, 0.05, 0.92)
	ui:StyleSearchBox(panel)
	local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 10, -8)
	scroll:SetPoint("BOTTOMRIGHT", -28, 8)
	local content = CreateFrame("Frame", nil, scroll)
	content:SetSize(width - 78, 1)
	scroll:SetScrollChild(content)
	frame.scroll, frame.content = scroll, content
	frame.empty = Label(panel, "GameFontHighlight", "CENTER", 0, 0, width - 90, "CENTER")
	Label(frame, "GameFontHighlightSmall", "BOTTOMLEFT", 22, 81, width - 44)
		:SetText("Shift-click an item to link it in chat or fill the Auction House search.")
	frame.status = Label(frame, "GameFontNormalSmall", "BOTTOMLEFT", 22, 60, width - 44)
	-- Allow an explicit retry for uncached items and changes to the tracked quest set.
	frame.refresh = Button("Refresh", "BOTTOMLEFT", 20, 18, 100, function()
		frame.requested, frame.received = {}, {}
		Refresh()
	end)
	-- Crop the wide theme texture's transparent margins so the border surrounds the full label.
	frame.export = Button("Create RQE Shopping List in Auctionator", "BOTTOMRIGHT", -20, 18,
		math.min(352, width - 152), Export, { trackerAction = true })
	frame:SetScript("OnEvent", OnChange)
	-- Release event subscriptions and temporary item data between uses.
	frame:SetScript("OnHide", function()
		frame:UnregisterEvent("BAG_UPDATE_DELAYED")
		frame:UnregisterEvent("QUEST_WATCH_UPDATE")
		frame:UnregisterEvent("QUEST_WATCH_LIST_CHANGED")
		frame:UnregisterEvent("GET_ITEM_INFO_RECEIVED")
		frame.pending = nil
		frame.list, frame.choices, frame.requested, frame.received = nil, nil, nil, nil
		for _, row in ipairs(frame.rows) do
			if GameTooltip:IsOwned(row) then GameTooltip:Hide() end
			row.item = nil
		end
	end)
	UISpecialFrames = UISpecialFrames or {}
	UISpecialFrames[#UISpecialFrames + 1] = frame:GetName()
end

-- Both launchers share one dialog. An empty helper can still open the combined list.
local function OpenShoppingList(id)
	RQE:CloseQuestFilterMenus()
	if not window then CreateWindow() end
	window.questID = id
	SetMode(id and window.tabs[1] or window.tabs[3])
	window:Show()
	window:RegisterEvent("BAG_UPDATE_DELAYED")
	window:RegisterEvent("QUEST_WATCH_UPDATE")
end

-- Read the displayed quest at click time without selecting a quest or advancing its step.
local function OpenFromHeader()
	local id = Positive(RQE.DisplayedQuestID) or Positive(RQE.CurrentDisplayedQuestID)
		or Positive(api.GetSuperTrackedQuestID())
	OpenShoppingList(ActiveQuest(id) and id or nil)
end

-- Register the existing coin-purse artwork for each theme and keep a bag icon for Basic.
function RQE.QuestShoppingList.CreateButton(parent, createBorder, createTooltip)
	if RQE.ShoppingListButton then return end
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	RQE.ShoppingListButton = button
	button:SetSize(18, 18)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel(3)
	button:SetPoint("TOPLEFT", RQE.SearchButton, "TOPRIGHT", 3, 0)
	local icon = "Interface\\Icons\\INV_Misc_Bag_10"
	button:SetNormalTexture(icon)
	button:SetHighlightTexture(icon, "ADD")
	button:SetPushedTexture(icon)
	button:SetScript("OnClick", OpenFromHeader)
	createTooltip(button, "Quest Shopping List")
	createBorder(button)
	-- Trim the empty margins of each 64px purse only on this shortcut. The Magic Button uses the full art.
	local purse = { 10, 13, 56, 61 }
	local heraldic = { 7, 0, 63, 63 }
	ui:StyleIconButton(button, "Purchase", { iconInset = 1, iconCrops = {
		AzureGold_ = purse, RoundTable_ = heraldic, AstralCartographer_ = { 10, 0, 60, 64 },
		BurningLegion_ = heraldic, EmeraldDream_ = purse, GoblinWorkshop_ = purse,
		PandarenScroll_ = purse, TitanArchive_ = purse, Voidbound_ = purse,
	} })
end

-- Capture the clicked quest independently of subsequent automatic quest changes.
local function ShoppingAction(questID)
	local id = Positive(questID)
	if not id then return end
	-- Open the same dialog from either the helper or tracker context menu.
	return "Quest Shopping List", function() OpenShoppingList(id) end
end

-- Register after the other optional quest actions without depending on their presence or menu positions.
local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
-- Install the menu provider once. The list has no idle events or polling.
loader:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	RQE:RegisterQuestContextAction("RQE.QuestShoppingList", ShoppingAction)
end)
