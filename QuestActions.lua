-- Optional personal notes and previous-quest navigation. Omit this file from a client's TOC to disable both.
local Actions = {}
RQE.QuestActions = Actions

local api, client = RQE.API, RQE.API.Client
local legacy = api.GameVersion.usesLegacyQuestLog
local editor, lastFocus

-- Ignore placeholders and protected IDs before comparing them or using them as saved keys.
local function QuestID(value)
	if issecretvalue and issecretvalue(value) then return nil end
	local id = tonumber(value)
	if id and id > 0 and id <= 2147483647 and id % 1 == 0 then return id end
end

-- Resolve titles for active quests and database searches without changing selection.
local function QuestLabel(id)
	local title = RQE:GetQuestReferenceTitle(id)
	if not title or title == "" then return "Quest #" .. id end
	return title .. "  (#" .. id .. ")"
end

-- Read a note across characters and profiles without creating an entry on hover.
local function Note(id)
	local notes = RQE.db.global.personalQuestNotes
	return notes and notes[id]
end

-- Keep long multiline notes compact in tooltips without cutting a UTF-8 character or rendering escape codes.
local function AddNote(tooltip, questID)
	local id = QuestID(questID)
	local text = id and Note(id)
	if not text then return end
	text = text:gsub("%s+", " ")
	if #text > 180 then
		local cut = 181
		while text:byte(cut) >= 128 and text:byte(cut) < 192 do cut = cut - 1 end
		text = text:sub(1, cut - 1) .. "..."
	end
	tooltip:AddLine(" ")
	tooltip:AddLine("Personal Note", 1, 0.82, 0)
	tooltip:AddLine(text:gsub("|", "||"), 0.72, 0.87, 1, true)
end

-- Give the note editor the same controls as RQE's other themed dialogs.
local function EditorButton(frame, label, anchor, x)
	local button = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
	button:SetSize(98, 28)
	button:SetPoint(anchor, frame, anchor, x, 18)
	button:SetText(label)
	RQE.UI:StyleTextButton(button)
	return button
end

-- Require a second click to delete a saved note and cancel that confirmation when typing resumes.
local function ArmDelete(armed)
	editor.confirmDelete = armed
	editor.delete:SetText(armed and "Confirm" or "Delete")
	editor.hint:SetText(armed and "Delete this note for all characters?" or "Shared by all characters")
end

-- Save only the editor's original quest, even if automatic tracking changed while the player typed.
local function SaveNote()
	local text = editor.box:GetText()
	if not text:find("%S") then
		editor.hint:SetText("Enter a note or cancel your changes.")
		return
	end
	local account = RQE.db.global
	account.personalQuestNotes = account.personalQuestNotes or {}
	account.personalQuestNotes[editor.questID] = text
	editor:Hide()
end

-- Remove only the note for the quest identified in the open dialog.
local function DeleteNote()
	if not editor.confirmDelete then ArmDelete(true) return end
	local notes = RQE.db.global.personalQuestNotes
	if notes then notes[editor.questID] = nil end
	editor:Hide()
end

-- Build one reusable dialog on the first request, using the active theme and native multiline scrolling.
local function CreateEditor()
	local frame = CreateFrame("Frame", "RQEPersonalNoteFrame", UIParent, "BackdropTemplate")
	frame:Hide()
	frame:SetSize(math.min(520, UIParent:GetWidth() - 40), 324)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", frame.StartMoving)
	frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
	frame:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		edgeSize = 14, insets = { left = 4, right = 4, top = 4, bottom = 4 } })
	frame:SetBackdropColor(0.025, 0.035, 0.055, 0.98)
	RQE.UI:StylePanel(frame, 0.98, "menu")

	local heading = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	heading:SetPoint("TOP", 0, -14)
	heading:SetText("Personal Note")
	local title = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	title:SetPoint("TOPLEFT", 22, -42)
	title:SetPoint("TOPRIGHT", -22, -42)
	title:SetJustifyH("LEFT")
	title:SetWordWrap(true)
	frame.title = title
	local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
	close:SetSize(22, 22)
	close:SetPoint("TOPRIGHT", -7, -6)
	-- Discard the draft without altering the saved note.
	local function Cancel() frame:Hide() end
	close:SetScript("OnClick", Cancel)
	RQE.UI:StyleIconButton(close, "Close", { size = 22 })

	local panel = CreateFrame("Frame", nil, frame, "BackdropTemplate")
	panel:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -10)
	panel:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -22, 82)
	panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
		edgeSize = 10 })
	panel:SetBackdropColor(0.04, 0.04, 0.05, 0.92)
	RQE.UI:StyleSearchBox(panel)
	local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 10, -9)
	scroll:SetPoint("BOTTOMRIGHT", -28, 9)
	local box = CreateFrame("EditBox", nil, scroll)
	box:SetFontObject("GameFontHighlight")
	box:SetMultiLine(true)
	box:SetHyperlinksEnabled(false)
	box:SetAutoFocus(false)
	box:SetMaxLetters(0)
	box:SetJustifyV("TOP")
	box:SetWidth(frame:GetWidth() - 82)
	scroll:SetScrollChild(box)
	frame.box, frame.scroll = box, scroll
	-- Let the player click the empty part of a short note to resume editing.
	scroll:SetScript("OnMouseDown", function() box:SetFocus() end)
	-- Follow the caret when a wrapped line or a new paragraph scrolls out of view.
	box:SetScript("OnCursorChanged", function(_, _, y, _, height)
		local top, offset = -y, scroll:GetVerticalScroll()
		if top < offset then
			scroll:SetVerticalScroll(top)
		elseif top + height > offset + scroll:GetHeight() then
			scroll:SetVerticalScroll(top + height - scroll:GetHeight())
		end
	end)
	box:SetScript("OnEscapePressed", Cancel)
	-- An edited draft needs a fresh deletion confirmation.
	box:SetScript("OnTextChanged", function(_, userInput)
		if userInput and (editor.confirmDelete or editor.hint:GetText() ~= "Shared by all characters") then
			ArmDelete(false)
		end
	end)
	-- Always release keyboard focus when dismissed by Esc, Cancel, Save or the close button.
	frame:SetScript("OnHide", function() box:ClearFocus() end)

	frame.hint = frame:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
	frame.hint:SetPoint("BOTTOMLEFT", 22, 60)
	frame.delete = EditorButton(frame, "Delete", "BOTTOMLEFT", 22)
	frame.delete:SetScript("OnClick", DeleteNote)
	frame.cancel = EditorButton(frame, "Cancel", "BOTTOMRIGHT", -128)
	frame.cancel:SetScript("OnClick", Cancel)
	frame.save = EditorButton(frame, "Save", "BOTTOMRIGHT", -22)
	frame.save:SetScript("OnClick", SaveNote)
	UISpecialFrames = UISpecialFrames or {}
	UISpecialFrames[#UISpecialFrames + 1] = frame:GetName()
	return frame
end

-- Reopen a saved note for editing and protect any unsaved draft when switching quests.
local function OpenNote(id)
	RQE:CloseQuestFilterMenus()
	editor = editor or CreateEditor()
	if editor:IsShown() and editor.box:GetText() ~= editor.original then
		if editor.questID ~= id then
			ArmDelete(false)
			editor.hint:SetText("Save or cancel this draft before opening another note.")
		end
		editor.box:SetFocus()
		return
	end
	editor.questID, editor.original = id, Note(id) or ""
	editor.title:SetText(QuestLabel(id))
	editor.delete:SetShown(editor.original ~= "")
	ArmDelete(false)
	editor:Show()
	editor.box:SetText(editor.original)
	editor.box:SetCursorPosition(0)
	editor.scroll:SetVerticalScroll(0)
	editor.box:SetFocus()
end

-- Capture the clicked quest rather than resolving a possibly different focus when the menu closes.
local function NoteAction(questID)
	local id = QuestID(questID)
	if not id then return end
	local label = Note(id) and "Edit Personal Note" or "Create Personal Note"
	-- Open the editor for this specific helper or tracker entry.
	return label, function() OpenNote(id) end
end

-- Read native or virtual supertracking through the same API as the helper.
local function Focus()
	return QuestID(api.GetSuperTrackedQuestID())
end

-- Only active quests are candidates. A repeatable quest can be ready now and completed on a prior run.
local function Available(id)
	if not id or api.IsQuestFailed(id) then return false end
	local world = api.IsWorldQuest(id)
	if world or client.C_QuestLog.IsQuestTask(id) or client.C_QuestLog.IsThreatQuest(id) then
		return api.IsTaskQuestActive(id) and not client.C_QuestLog.IsComplete(id), world and "world" or "task"
	end
	return api.IsOnQuest(id)
end

-- Keep one previous selection per character. Ignore intermediate clears and same-quest refreshes.
local function RememberFocus()
	local id = Focus()
	if not id or id == lastFocus or not Available(id) then return end
	if RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID) then return end
	if lastFocus and not RQE.PendingTrackerStateRestore and Available(lastFocus) then
		RQECharacterDB.previousQuestID = lastFocus
	end
	lastFocus = id
end

-- A search preview can temporarily obscure the last real quest but never becomes a history entry.
local function PreviousID()
	local current = Focus()
	if (not current or RQE:CanNavigateSearchedQuestSteps(RQE.searchedQuestID)) and Available(lastFocus) then
		return lastFocus
	end
	local previous = QuestID(RQECharacterDB.previousQuestID)
	if previous ~= current then return previous end
end

-- Explain a blocked switch or identify a map quest that uses a separate tracking path.
local function Blocked(id)
	if client.InCombatLockdown() then return "Try again after combat." end
	if RQE.PendingTrackerStateRestore then return "Waiting for quest tracking to finish loading." end
	if not id then return "No previous quest yet." end
	local active, kind = Available(id)
	if not active then return "The previous quest is no longer available." end
	if kind then return nil, kind end

	-- Recheck the actual log row after a turn-in, abandonment or log reordering.
	local index = QuestID(api.GetLogIndexForQuestID(id))
	local info = index and api.GetQuestLogInfo(index)
	if not info or info.isHeader or info.isHidden or tonumber(info.isComplete) == -1 or QuestID(info.questID) ~= id then
		return "The previous quest is no longer available."
	end
end

-- Check the same watch list the helper uses when deciding whether to clear its contents.
local function HasNativeWatch(id, world)
	local log = client.C_QuestLog
	local count = world and log.GetNumWorldQuestWatches or log.GetNumQuestWatches
	local at = world and log.GetQuestIDForWorldQuestWatchIndex or log.GetQuestIDForQuestWatchIndex
	for index = 1, count() or 0 do
		if at(index) == id then return true end
	end
	return false
end

-- Restore only the destination watch, after confirmation and before either navigation mode changes focus.
local function EnsureWatch(id, kind)
	-- Area tasks use the tracker's manual selection instead of a native watch.
	if kind == "task" then return true end
	if legacy then
		local manual = RQE.ClassicManualVirtualQuestWatches
		if not RQE:IsQuestWatched(id) or (RQE.HiddenQuestLogQuests and RQE.HiddenQuestLogQuests[id])
			or (RQE.QuestMenuSelection and not RQE.QuestMenuSelection[id])
			or (RQE.ZoneQuestFilterMapID and not (manual and manual[id]))
			or (RQE.AutoQuestProgressVirtualWatches and RQE.AutoQuestProgressVirtualWatches[id]) then
			RQE:AddClassicManualVirtualQuestWatch(id)
			return RQE.ClassicVirtualQuestWatches and RQE.ClassicVirtualQuestWatches[id]
		end
		return true
	end

	local world = kind == "world"
	if HasNativeWatch(id, world) then return true end
	local log = client.C_QuestLog
	if world then
		local manual = Enum and Enum.QuestWatchType and Enum.QuestWatchType.Manual
		if not pcall(log.AddWorldQuestWatch, id, manual) then return false end
	elseif not pcall(log.AddQuestWatch, id) then
		return false
	end
	-- A full watch list can reject the request without reporting an error.
	return HasNativeWatch(id, world)
end

-- Rebuild the helper only after the client accepts a regular or virtual selection.
local function SelectQuest(id, kind)
	local hybrid = RQE.IsHybridStepNavigation and RQE:IsHybridStepNavigation() and RQE:SelectHybridTrackedQuest(id)
	if not hybrid then
		if legacy then
			api.SetSuperTrackedQuestID(id)
		else
			client.C_SuperTrack.SetSuperTrackedQuestID(id)
		end
	end
	if Focus() ~= id then return false end
	if kind then
		RQE.ManuallyTrackedQuests = RQE.ManuallyTrackedQuests or {}
		RQE.ManuallyTrackedQuests[id] = true
	end
	if hybrid then return true end

	RQE:CancelUnfocusedQuestSelection()
	RQE:ClearManualStepPreview(false)
	if RQE.ResetHybridNavigation then RQE:ResetHybridNavigation() end
	RQE:ReleaseActiveCoordblockWaypoint()
	if RQE.ManualFlightMasterWaypointMapID or RQE.ManualFlightMasterWaypointUID then
		RQE:ReleaseManualFlightMasterWaypoint()
	end
	RQE.searchedQuestID, RQE.ManualStepOverrideQLIB = nil, nil
	RQE.ManualSuperTrack, RQE.ManualSuperTrackedQuestID = true, id
	RQE.LastClickedButtonRef, RQE.LastClickedWaypointButton = nil, nil
	RQE.DontUpdateFrame, RQE.ClearButtonPressed = false, false
	RQE.OkaytoUpdateCreateSteps, RQE.AllFramesShouldUpdate, RQE.QuestLogIndexButtonPressed = true, true, true
	local step = RQE.GetCurrentDBStepIndexForQuest(id) or 1
	RQE.DisplayedQuestID, RQE.CurrentDisplayedQuestID = id, id
	RQE.AddonSetStepIndex, RQE.CurrentStepIndex, RQE.StoredStepIndex = step, step, step
	RQE.CurrentDisplayedStepIndex, RQE.LastClickedIdentifier = step, step
	if legacy and RQE.SyncCarboniteQuestTracking then RQE:SyncCarboniteQuestTracking(id, false) end
	-- UpdateFrame already saves this character's new selection on every client.
	UpdateFrame(id)
	if RQE.UpdateSeparateFocusFrame then RQE:UpdateSeparateFocusFrame() end
	RQE:OnCoordinateClicked()
	RQE:UpdateStepDistance()
	RQE:StartPeriodicChecks()
	if legacy and RQE.DisplayClassicQuestLogDetails then RQE:DisplayClassicQuestLogDetails(id) end
	RQE:RequestQuestTrackerRefresh()
	return true
end

-- Revalidate after the existing route confirmation, including changes to focus while the prompt was open.
local function RestorePrevious()
	local id = PreviousID()
	local reason = Blocked(id)
	if reason then UIErrorsFrame:AddMessage(reason, 1, 0.72, 0.25) return end
	local origin, search = Focus(), RQE.searchedQuestID
	-- Never restore a different quest if the saved target or current selection changed while waiting.
	local function Confirmed()
		if origin ~= Focus() or search ~= RQE.searchedQuestID or PreviousID() ~= id then return end
		local message, kind = Blocked(id)
		if message then UIErrorsFrame:AddMessage(message, 1, 0.72, 0.25) return end
		if not EnsureWatch(id, kind) then
			UIErrorsFrame:AddMessage("Could not track the previous quest.", 1, 0.72, 0.25)
			return
		end
		if not SelectQuest(id, kind) then
			UIErrorsFrame:AddMessage("Could not select the previous quest.", 1, 0.72, 0.25)
			return
		end
		RememberFocus()
	end
	if not RQE:RequestCoordOrderTrackingConfirmation("switch", id, Confirmed) then Confirmed() end
end

-- Display the actual destination and any reason the player cannot return to it right now.
local function ShowPrevious(button)
	local id = PreviousID()
	local reason = Blocked(id)
	GameTooltip:SetOwner(button, "ANCHOR_TOP")
	GameTooltip:SetText("Return to Previous Quest")
	if id then GameTooltip:AddLine(QuestLabel(id), 1, 1, 1, true) end
	if reason then GameTooltip:AddLine(reason, 1, 0.72, 0.25, true) end
	GameTooltip:Show()
end

-- Register the return control with the existing icon, border and header layout systems.
function Actions.CreatePreviousButton(parent, createBorder)
	if RQE.PreviousQuestButton then return end
	local button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
	RQE.PreviousQuestButton = button
	button:SetSize(18, 18)
	button:SetFrameStrata("MEDIUM")
	button:SetFrameLevel(3)
	button.RQEControlTooltip, button.RQEThemeBorderOpacityTarget = true, true
	-- Capture the native button before applying the active theme so Basic always restores its own icon.
	local icon = RQE.UI:GetIconTexture("PreviousQuest", "Basic")
	button:SetNormalTexture(icon)
	button:SetHighlightTexture(icon, "ADD")
	button:SetPushedTexture(icon)
	button:SetScript("OnEnter", ShowPrevious)
	-- Release the header tooltip when the pointer leaves the button.
	button:SetScript("OnLeave", function() GameTooltip:Hide() end)
	-- Refresh the destination on hover after a successful swap.
	button:SetScript("OnClick", function(self)
		RestorePrevious()
		if self:IsMouseOver() then ShowPrevious(self) end
	end)
	createBorder(button)
	RQE.UI:StyleIconButton(button, "PreviousQuest")
end

-- Wait for saved variables and optional menu providers before attaching this module's UI and history.
local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
-- Observe only quest selection changes, with no quest-log scan, polling or tracker redraw on focus capture.
events:SetScript("OnEvent", function(self)
	self:UnregisterEvent("PLAYER_LOGIN")
	RQE:RegisterQuestContextAction("RQE.PersonalNote", NoteAction)
	hooksecurefunc(api, "AddFrameQuestTooltipWarbandStatus", AddNote)
	if legacy then
		hooksecurefunc(api, "SetSuperTrackedQuestID", RememberFocus)
	else
		self:RegisterEvent("SUPER_TRACKING_CHANGED")
	end
	self:SetScript("OnEvent", RememberFocus)
	-- The quest log can still be loading. Validate this seed before using it as a destination.
	lastFocus = Focus() or QuestID(RQECharacterDB.superTrackedQuestID)
end)
