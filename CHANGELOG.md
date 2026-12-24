12.1.7.0 (2026.12.24)

	**HIGHLIGHTS**
		- Use Object Hyperlink in the Contribution menu to look up an object by ID and copy its 3D model or 2D picture link. New lookups start in 3D.
		- Both Contribution pickup editors now follow your NPC target by default and can also copy 2D or 3D objects with catalog names, custom names, or the x99 placeholder.
		- Contribution's Descriptions menu previews and copied descriptions now start directly with the instruction.
		- Contribution descriptions now show a wrapped preview and simpler count and ground-item controls. Defeat & Loot groups the three loot presets and can add a separate item to use near the body.
		- Description templates can capture a waypoint and add notes. Speak with NPC accepts dialogue text, Purchase offers Merchant or Auction House, and Weaken NPC accepts a health threshold and warning.
		- Notes and warnings now appear in red in every Contribution description preview and copied description.
		- Text buttons in Contribution description dialogs now fit their labels inside the themed borders.
		- Defeat & Loot now opens with Collect a quantity and Objective remaining selected.
		- Weaken NPC now offers Interact, Use Item, and Cast Spell as the next action, with Use Item selected by default.
		- All three Weaken NPC actions now accept an objective remaining or fixed target count.
		- Weaken NPC descriptions omit the number when the fixed target count is one.
		- Merchant and Auction House descriptions omit the number when the fixed purchase count is one.
		- Use Item on Object/NPC descriptions omit the number when the fixed target count is one.
		- Contribution's Macros flyout now puts related templates in one dialog with mode choices. Retail shares a Look and Object Interact entry, while Classic and TBC keep their separate icons and entries.
		- Simple Use and Use on Target now show the entered item's tooltip. The regular Turn In Quest macro remains in the flyout, and Multi Window is available in the Step Editor.
		- Every Contribution macro dialog now shows a live, multiline preview above its copy field.
		- Speak to Object can fill its name from a catalog Object ID, accept a manual name, or use a blank name. The flyout's NPC-then-object mode was removed.
		- Interact or Speak (NPC/Object) now names both target types in the Macros flyout and dialog title.
		- Merchant purchase descriptions use a fixed quantity. The standalone Auction House macro offers Fixed count and Objective remaining.
		- Purchase descriptions can show a matching macro to copy using the item, source, target, and count already entered.
		- Every Contribution description now offers one matching macro to copy. Defeat & Loot uses the selected NPC and can include the follow-up item, and Speak with NPC accepts optional gossip choices.
		- Ground collection and travel descriptions now offer description text only. Turn In Quest offers a matching macro for NPC turn-ins.
		- Weaken NPC follow-ups can run on each press by default. Enable Require Shift for follow-up to add that instruction to both the description and the macro.
		- Weaken NPC now opens with Interact selected.
		- Cast Spell on Object/NPC can copy an indented macroArray for a player spell, main action bar button, or extra action button. Open it from Descriptions or Macros.
		- Matching macros in description popups now show a live command preview above the copy field.
		- Player Spell/Ability descriptions now start with Cast or Use in sentence case.
		- Click a Contribution macro preview and press Ctrl+C to copy its commands for in-game testing.
		- Use the parchment button to enable copying from a Contribution macro preview. The lower database field grows to fit wrapped Lua.
		- Turn In Quest now offers NPC or RQE addon and RQE addon in the Contribution Descriptions flyout.
		- Step Editor and Sandbox exports now put a comma after every pickup source, so you can paste the list and append another entry.
		- Contribution macros preserve quoted NPC nicknames in the command preview and database copy. Choose Speak, then target another NPC to queue dialogue before switching targets.
		- Look up NPC or object coordinates in the Contribution menu and copy the pickup or step snippet. Use Previous and Next to browse multiple saved positions.
		- Target an NPC with saved coordinates to fill its ID automatically, or type an ID yourself. Both copy fields now include every saved map and continent point for the selected NPC or object.
		- The NPC and object coordinates window grows or shrinks to fit both copy fields. Long lists scroll when the window reaches the available screen height.
		- NPC and object coordinate lookups open on Current game version. Choose All versions to copy every saved position for the same ID.
		- Quest steps can recognize the same location by map ID or area name and keep exit directions visible until both have changed.
		- Hybrid navigation on Retail, Season of Discovery, and TBC Anniversary restores missing TomTom waypoints and avoids repeatedly replacing an unchanged destination. Automatic and Manual retain their existing behavior.
		- Quest Helper and Quest Tracker tooltips now show Guided, Partial, Live or Unknown beside the quest ID. Smart Tracking lets you show coverage above the objectives of the focused quest or all tracked quests.
		- Quest coverage now appears on all tracked quests by default. Round markers work with fonts that previously showed a square. Smart Tracking still offers a focused-only option.
		- Hover a quest ID, name or tracked objective to see "What am I missing?" with current step progress, item shortfalls, location checks or turn-in readiness.
		- When a step offers several ways forward, numbered options keep items needed together in the same group.
		- Right-click a quest ID or name to create or edit a personal note shared across characters. Hover the quest to see a short preview.
		- Return to Previous Quest in the Quest Helper header switches back to your character's last available quest. You can see its name and ID before switching.
		- Return to Previous Quest now shows a gold scroll with a curved blue arrow, making it easier to distinguish from step and waypoint controls in every theme.
		- "What am I missing?" now matches the remaining count in your guide when a step advances before you collect the last item.
		- Return to Previous Quest now pairs a curved arrow with a quest exclamation mark in the colors of each of the ten non-Basic themes, including RQE_Themes.
		- Scarlet Crusade uses the Round Table return arrow when RQE runs alone. Enable RQE_Themes to see its red-and-gold version.
		- Right-click a quest to open the Quest Shopping List. Compare missing supplies for that quest, its current step or your tracked quests, then Shift-click an item to link it in chat or fill the Auction House search.
		- With Auctionator installed, choose which supplies to send and replace the same RQE list with the missing quantities.
		- Return to Previous Quest now restores an active quest's watch before switching. If the quest is gone or cannot be tracked, the current helper stays in place.
		- The shopping list now shows your quest progress under Have and the full goal under Need. It updates as you collect items.
		- Create RQE Shopping List in Auctionator now opens Shopping and selects RQE when the Auction House is open.
		- Open the Quest Shopping List from the coin-purse button beside the Step Editor or Search. Contribution still includes waypoint comments in generated descriptions.
		- Search for missing supplies at the Auction House with RQE (temporary). Auctionator reuses the temporary list and keeps your saved lists intact.
		- Tracked Quests now shows combined shopping needs on Retail and Forever and updates as you track or untrack quests on all four clients. No bank visit is needed.
		- Shopping list messages now distinguish problems reading tracked quests, objective progress and bag counts.

	Buttons.lua
		- Added an optional header control beside Contribution when visible or Settings otherwise. Included its width in the title and navigation layout so the step and waypoint controls can move to the second row without overlapping the return button. (2026.12.22.1752)
		- Check the return button's current anchor when laying out the header. Switching back to Basic can clear that anchor, so restore it beside Contribution or Settings even when the neighboring button has not changed. (2026.12.22.1806)
		- Replaced the manual waypoint capture shortcut with the optional shopping launcher on all clients. Include it in the header width and anchor it beside the visible Contribution Step Editor or Search, including after a theme change. (2026.12.23.0942)

	Client_Classic/Core.lua
		- Updated CheckDBZoneChange to match each listed map ID or area name independently, so Classic exit steps can wait for both identifiers to clear when a zone transition updates them at different times. (2026.11.25.1120)

	Client_Classic/QuestingModule.lua
		- Placed optional coverage below the combined map, zone and distance line or the quest type on Season of Discovery. Reset reused objective anchors when virtual focus changes, and added coverage to the tracker quest tooltips and additional quest sections. (2026.12.22.1100)
		- Added optional step help to Season of Discovery tracker title and objective hovers, including bonus and world quest titles. Pass the hovered quest's own step and keep other objectives visible when only part of the quest is summarized. (2026.12.22.1730)

	Client_Classic/RQEFrame.lua
		- Used the left side of the existing quest ID footer for guidance on both helper hover targets, including searched quests and virtual selections on Season of Discovery. (2026.12.22.1100)
		- Shared the resolved quest and objective list with the optional hover section for Classic quest IDs and names. Virtual selection and search results retain their own quest context. (2026.12.22.1730)

	Client_Classic/WaypointManager.lua
		- Routed automatic Hybrid requests through MaintainHybridWaypoint before the delayed resolver, so repeated checks reuse or repair the displayed step's DB destination. Preserved manual previews, ordered-route ownership, and Blizzard direction routing; Automatic and Manual bypass the new path. (2026.11.26.1955)

	Client_TBC/Core.lua
		- Updated CheckDBZoneChange to match each listed map ID or area name independently, so TBC exit steps can wait for both identifiers to clear when a zone transition updates them at different times. (2026.11.25.1120)

	Client_TBC/QuestingModule.lua
		- Inserted optional coverage after the last visible location or type line in the TBC tracker. Rebuilt objective anchors when virtual focus moves, and connected quest tooltips and additional quest sections to the shared labels. (2026.12.22.1100)
		- Connected TBC Anniversary tracker titles and objectives to the optional hover summary. Use the tracked row's step when another quest has virtual focus and retain the standard objective text for incomplete summaries. (2026.12.22.1730)

	Client_TBC/RQEFrame.lua
		- Passed the TBC helper's resolved quest and database entry to the optional coverage footer so quest ID and name hovers follow the current search or virtual selection. (2026.12.22.1100)
		- Passed the TBC helper's quest data and objective list to the optional section for both quest ID and name. Keep the searched description and objective fallback when live data is unavailable. (2026.12.22.1730)

	Client_TBC/WaypointManager.lua
		- Routed automatic Hybrid requests through MaintainHybridWaypoint before the delayed resolver, so repeated checks reuse or repair the displayed step's DB destination. Preserved manual previews, ordered-route ownership, and Blizzard direction routing; Automatic and Manual bypass the new path. (2026.11.26.1955)

	ConfigTheme.lua
		- Let the optional guidance module register tooltip, tracker and focused-only controls under General > Smart Tracking in both settings interfaces. Omitting the module removes the controls. (2026.12.22.1100)

	Core.lua
		- Updated CheckDBZoneChange to match each listed map ID or area name independently, so Retail exit steps can wait for both identifiers to clear when a zone transition updates them at different times. (2026.11.25.1120)

	EventManager.lua
		- Added the CRAFTINGORDERS_CAN_REQUEST event function to update the RQEFrame and RQEQuestFrames when part of a crafting order is fulfilled for the profession weekly quests (2026.12.24.1358)

	HybridNavigation.lua
		- Added MaintainHybridWaypoint to keep automatic Hybrid upkeep on the displayed DB destination without entering the legacy clear-and-delay replacement path. Checks combat, frame visibility, coordblock and flight-master ownership, and ordered routes; preserves current-map hotspot priority and delegates Blizzard direction routes to the existing resolver. (2026.11.26.1955)

	QuestActions.lua
		- Registered Create Personal Note and Edit Personal Note through the shared quest menu provider after login. The selected quest ID stays with the editor even when tracking changes, and optional Contribution links keep their own ordering. (2026.12.22.1752)
		- Added a reusable themed, scrollable editor backed by RQEDB.global.personalQuestNotes. Reopen saved text across characters and profiles, protect unsaved drafts during quest changes and require confirmation for deletion. Show a short plain-text preview in helper and tracker tooltips. (2026.12.22.1752)
		- Recorded one previous quest ID in RQECharacterDB using native focus changes or the virtual Classic setter. Ignore searches, repeats and intermediate clears, and use existing theme artwork for the return button and destination tooltip. (2026.12.22.1752)
		- Checked the character's active quests and task status before switching and again after ordered route confirmation. Block combat, failed or unavailable quests and stale confirmations, and preserve the existing Hybrid selection path where supported. (2026.12.22.1752)
		- Switched the return button's native textures and themed icon from PreviousWaypoint to PreviousQuest. The new scroll stays centered and uses the same border opacity, hover and pressed states as the other header buttons. (2026.12.22.1806)
		- Capture the Basic return icon explicitly for the button's normal, hover and pressed textures before applying the selected theme. Switching back to Basic restores the original scroll even if the button was created under another theme. (2026.12.22.1822)
		- Recheck the destination's live log entry when the player clicks Return to Previous Quest and again after route confirmation. Reject abandoned, turned-in, failed, hidden or reassigned log entries before changing the current selection. (2026.12.22.1859)
		- Restore and verify the destination's regular, world or Classic manual virtual watch before either normal or Hybrid navigation redraws the helper. Keep active area tasks on their manual tracking path and report refused watches without leaving only the focus pane visible. (2026.12.22.1859)

	QuestGuidance.lua
		- Classified the effective DatabaseMain entry by its usable numbered steps, including sparse steps. Kept entries without steps Partial unless an active Retail or Forever quest has usable Blizzard waypoint text or coordinates. Missing entries show Unknown. (2026.12.22.1100)
		- Reused shared palette colors and one label per eligible tracker row. Inserted the label at the existing objective anchor, preserving the tooltip footer and the space available for Quest Helper instructions. (2026.12.22.1100)
		- Added three profile toggles enabled by default and used the existing coalesced tracker refresh for changes in focus, profile or row settings. Covered virtual Classic selection and clearing without a polling loop. (2026.12.22.1100)
		- Replaced the font symbol in all four coverage labels with a round texture tinted from the shared palette. The tracker and tooltip footer use the same marker regardless of font support. (2026.12.22.1730)
		- Changed the focused-only default to off and preserved explicit profile settings. Newly watched quests receive labels in the existing row layout pass, with no extra refresh on focus changes in all-quests mode. (2026.12.22.1730)

	QuestHelpTooltip.lua
		- Added an on-demand snapshot for the hovered quest using its manual preview, displayed step or tracker step. Use the existing database lookup and native or virtual quest selection without advancing steps, invoking authored conditions or starting timers. (2026.12.22.1730)
		- Read carried item counts and explicit objective credit, objective thresholds and percentages, zone entry and exit checks, and current turn-in status. Distinguish alternatives from required checks and flag incomplete combinations without summing unrelated targets. (2026.12.22.1730)
		- Limited the summary to four detail lines with an overflow count. Retain other objectives, completion prompts and search previews, and use quest-log progress when no step check is available. (2026.12.22.1730)
		- Grouped multiple items within a single alternative and kept overflow from hiding an unshown objective. A satisfied alternative, including a negated inventory check, now suppresses unnecessary shortfalls without suggesting that the player discard an item. (2026.12.22.1733)
		- For steps that display {objectiveRemaining}, calculate the visible quantity from the live objective total after evaluating the step check. Test Your Strength now shows 152 left at 98/250 while the first step still advances at 249. Preserve intermediate targets for steps without that token, progress bars and satisfied alternatives. (2026.12.22.1822)

	QuestingModule.lua
		- Connected normal, campaign, world, bonus and task rows to optional coverage on Retail and Forever. Reset world objective anchors on reuse and kept progress bars below the objectives. Added coverage opposite the ID in existing tracker tooltips. (2026.12.22.1100)
		- Added hover details for watched quest titles and objectives, bonus titles and world quest titles on Retail and Forever. Read the current row step on hover, omit fully repeated objectives and reuse the world quest log index for fallback text. (2026.12.22.1730)

	QuestShoppingList.lua
		- Registered a separate quest menu action and built a reusable themed window for the clicked quest, current step and combined tracked quests. Read native and virtual watches without changing focus and listen for bag and item data changes only while the window is open. (2026.12.22.1859)
		- Read positive inventory checks, objective quantities, matching item tags and literal purchase instructions without executing macros or conditions. Count repeated directions once per quest, combine distinct quests and deduct carried stock once. Show item sources and leave alternatives and vendor supplies unchecked by default. (2026.12.22.1859)
		- Added Shift-click support for active chat and both Auction House search layouts. When Auctionator provides its shopping API, prepare exact searches with missing quantities and replace only the RQE list on request. Recheck selection and availability first to prevent stale, incomplete or empty exports. (2026.12.22.1859)
		- Preserve full objective totals and count overlapping quest progress and bag stock once. Add separate credit for explicit N+objective checks and coalesce relevant quest updates with bag refreshes while the window is visible. (2026.12.23.0942)
		- Widened the Create RQE Shopping List in Auctionator button and open the Shopping Lists pane before importing so Auctionator can expand the RQE list. Keep saving the list when the Auction House is closed or tab controls are unavailable. (2026.12.23.0942)
		- Added a header shortcut that opens the shared window for the displayed quest or the combined tracked list when no active quest is displayed. Frame the existing themed purses tightly for small screens and use a native bag icon in Basic. (2026.12.23.0942)
		- Switched from saved list imports to Auctionator's MultiSearchAdvanced profession search. Send the selected exact item names and missing quantities so Auctionator opens Shopping, expands its localized RQE temporary list and starts the search. (2026.12.23.1026)
		- Require an open Auction House and temporary search support. Preserve existing saved lists, warn if a saved list already uses the localized temporary name, and avoid permanent exports when a search is unavailable. (2026.12.23.1026)
		- Read ordinary and world watches through RQE.API.Client.C_QuestLog so Retail and Forever can build the combined list. Merge Classic virtual watches and count each quest once, even when multiple sources report it. (2026.12.24.0942)
		- Listen for watch list changes only in the open Tracked Quests view. Compare Classic virtual watch IDs after tracker saves and combine changes with the existing 0.15-second refresh. Discard queued work when the view changes or closes. (2026.12.24.0942)
		- Report watch lookup failures separately from unavailable objective progress and bag counts. Avoid showing a misleading zero quest count on failure and keep Auctionator searches disabled until the list is complete. (2026.12.24.0942)

	QuestTools.lua
		- Added a standalone Object Hyperlink dialog to the shared Contribution menu. It looks up the catalog name as the player types, starts with 3D selected, and highlights the generated tag on Enter, Update, or a viewer change. Invalid or unknown IDs clear the result and show an explanation. (2026.11.21.2348)
		- Shared object ID validation, catalog tag formatting, and the two viewer controls with the existing Object viewer and interaction GUID panel so both Contribution tools use the same link syntax. (2026.11.21.2348)
		- Renamed the standalone pickup table action and added the same editor to the middle Quest contribution snippets field. Both reset to NPC mode on open and follow target changes while NPC mode is selected. The middle Update and Update All buttons apply the current pickup choice. (2026.11.22.0027)
		- Added 2D and 3D object choices that resolve the entered ID through the client catalog and allow a manual name to be applied with Update. Blank IDs and the Use x99 checkbox generate a placeholder without a viewer. Only numeric 3D objects emit show3D = true. (2026.11.22.0027)
		- Removed the leading exclamation marker from the Contribution description preview and copy text at the dropdown boundary. Both use the same cleanup before inserting fields, preserving counts, links, color codes, and punctuation within the instruction. The Step Editor continues to receive its original shared templates. (2026.11.22.1238)
		- Added a scrollable wrapped preview and a layout for the Descriptions flyout that shows the fixed-count field only in Fixed count mode. Ground collection uses one Item only, 2D picture, or 3D model choice and retains the object draft when the preview is hidden. (2026.11.22.1307)
		- Grouped the single drop, quantity, and until-drop templates under Defeat & Loot. Preset changes preserve the NPC, item, and fixed count drafts. The optional follow-up item uses its own name lookup and reference, and the standalone near-body action labels its item separately. (2026.11.22.1307)
		- Added optional dialogue, merchant and auction wording, capture and clear controls for a titled current-position waypoint, and a second paragraph for notes or warnings. Weaken NPC accepts an optional health percentage. The renderer keeps generated links and authored quotes intact in copied Lua. (2026.11.22.1307)
		- Applied the red warning color to the optional note paragraph in every Descriptions flyout template. The separate follow-up item keeps its usual item link styling. (2026.11.22.1319)
		- Sized description action buttons from their labels and the visible width of the themed artwork. The waypoint title field ends before the resized position button, and other tools restore the shared buttons to their regular widths. (2026.11.22.1339)
		- Selected the quantity preset for Defeat & Loot on open and used its wording in the flyout tooltip so it matches the initial copy text. (2026.11.22.1339)
		- Added mutually exclusive Weaken NPC follow-up choices. Item and spell modes reuse the existing name lookups, keep separate ID drafts, and generate links for the same target and optional health threshold. Leaving item mode invalidates pending item lookups. (2026.11.22.1339)
		- Reused the Descriptions count control for Weaken NPC and inserted the gold count directly before the target in every action. Objective remaining is the default, and a fixed count carries across Interact, Use Item, and Cast Spell. (2026.11.22.1350)
		- Omitted the count and its trailing space from Weaken NPC instructions when Fixed count is one. Interact, Use Item, and Cast Spell still show larger fixed counts and the Objective remaining token. (2026.11.22.1403)
		- Removed the fixed count and its trailing space before the item link when purchasing one item from a merchant or the Auction House. Both the preview and copied description still show larger fixed counts and the Objective remaining token in gold. (2026.11.22.1516)
		- Applied single-count omission to Use Item on Object/NPC for NPC, 2D object, and 3D object targets. The preview and copied description keep the gold count for larger fixed quantities and Objective remaining. (2026.11.22.1518)
		- Grouped the Kill, Kill and Use Item, Kill or Interact/Speak, Interact or Speak, Look At/Near NPC, Purchase Item, and Use Item presets in the shared Macros flyout. Each group requires matching tooltip item IDs. This keeps Look and Object Interact separate when their client icons differ and preserves the selected recipe's targeting and marker commands. (2026.11.22.2113)
		- Added mode choices to the copy dialog and show only the fields used by the active recipe. Switching modes retains shared item, quantity, object, and gossip drafts and keeps captured dual targets in their matching slots. A blank optional object name selects unnamed-object behavior. (2026.11.22.2113)
		- Linked the Simple Use and Use on Target tooltip to the entered Item ID while retaining localized item names in their use commands. Removed the Multi Window row from the Contribution flyout while retaining the underlying Step Editor recipe. (2026.11.22.2113)
		- Added a scrollable command preview to the shared macro copy dialog. The preview and the copy field use the same resolved macro body, keeping command breaks, quotes, and marker syntax in sync through mode changes and input updates. (2026.11.22.2221)
		- Added live Catalog lookup to macro dialogs that accept an object name. Changing the ID clears stale names, and a lookup miss waits for a manual name or a cleared ID before restoring the preview and copy text. Speak to Object can still use an intentional blank name. (2026.11.22.2221)
		- Removed Target NPC, then Speak to Object from the Interact or Speak group and from the fallback flyout rows, so the flyout no longer offers the mode that can use the nearby NPC as the object gossip target. (2026.11.22.2221)
		- Renamed the shared macro group to Interact or Speak (NPC/Object) so the flyout row, hover title, and copy dialog identify both target types. (2026.11.22.2231)
		- Added Fixed count and Objective remaining choices to the standalone Auction House recipe. Objective remaining omits the quantity argument from the preview and copied macro. The fixed quantity draft is available when switching back. (2026.11.23.1503)
		- Made the Merchant purchase description default to Fixed count and hide Objective remaining. Auction House keeps its selected count mode, and switching sources retains an entered fixed quantity. (2026.11.23.1503)
		- Added a collapsed Show matching macro option to purchase descriptions. Its read-only copy field uses the existing merchant or Auction House recipe and waits for required fields before showing the generated Lua. (2026.11.23.1503)
		- Expanded Show matching macro to every description popup. Selects a single recipe from the active description, target type, and authored fields, and refreshes the read-only copy line or missing-input message when those fields change. (2026.11.23.1543)
		- Matched all Defeat & Loot presets to the single-target Kill recipe or Kill and Use Item when a follow-up resolves. Gave Speak with NPC an optional numeric gossip list that defaults to 0 and applies only to the generated macro. (2026.11.23.1543)
		- Generates waypoint macros for Travel and Collect Items from Ground from the captured map position. Uses the extra action button for Cast Spell and shows when an object or weakened NPC needs a manual follow-up. (2026.11.23.1543)
		- Hid matching macro controls and removed their recipes for Travel, Collect Items from Ground, and object turn-ins. Switching a turn-in to either object mode releases focus from the macro field. Returning to NPC restores the current dialog's toggle selection. (2026.11.23.1658)
		- Made Shift optional for Weaken NPC item and spell follow-ups and kept the living-target check in both modes. The checkbox adds the Shift modifier and the Holding Shift description text together, while preserving existing count and health wording. (2026.11.23.1658)
		- Set the same Interact default for the Weaken NPC dialog and its flyout tooltip. The initial description instructs the player to interact, and its matching macro targets and marks the NPC. Item and spell controls appear when their respective follow-up is selected. (2026.11.23.1708)
		- Added three exclusive Cast Spell on Object/NPC ability sources, with Extra Action Button selected initially. The description uses Cast or Use for player abilities, accepts a main action bar button number, and includes the linked target and count when supplied. The Macros flyout opens the same controls directly for macro authoring. (2026.11.23.1732)
		- Generates one macroArray entry for Cast Spell with the entered tooltip spell ID and its resolved icon file ID. Uses the selected source's targeting commands for NPCs and leaves object aiming to the player. Literal tabs and line breaks align the copy block with quest step fields. (2026.11.23.1732)
		- Added a wrapped matching macro preview between the toggle and copy field in description popups. The preview displays raw resolved commands, expands to fit them, and scrolls when it reaches its maximum height. The Cast Spell copy field expands to hold the multiline macroArray block. (2026.11.23.1732)
		- Used sentence case for the Player Spell/Ability verb in the shared description renderer, so the preview and copied Lua start with Cast or Use. (2026.11.23.1740)
		- Exposed the description macro resolver to the Contribution Step Editor. It returns standard macro commands or a structured macroArray, so the flyout and Step Editor share the same matching rules and spell metadata. (2026.11.23.1812)
		- Made the resolved macro preview a scrollable, read-only copy field in Descriptions and Macros. Clicking selects the raw commands, including line breaks and literal punctuation. The lower field continues to supply the database snippet. (2026.11.23.1824)
		- Added a larger parchment toggle to the left of the narrower macro preview. New popups start with plain commands. Enabling copying shows the border and selects the raw commands, and collapsing or closing the preview resets copy mode. (2026.11.23.1908)
		- Sized the lower macro and macroArray copy fields from the available width and wrapped text. Reflowed the controls below them and kept the serialized tabs, line breaks, and punctuation for pasting into the database. (2026.11.23.1908)
		- Added two Turn In Quest target choices between NPC and the object choices. NPC or RQE addon keeps the live NPC fields and the existing turn-in macro while adding the addon instruction. RQE addon generates the location-free instruction and hides target fields and matching macro controls. (2026.11.23.1930)
		- Updated the Contribution button's macro and matching-description previews to use the shared gossip argument reader and formatter. The speak-then-target recipe keeps the speaker and second target independent when either name or the gossip choices change. (2026.11.24.1715)
		- Added an NPC and object ID lookup with separate pickup and step copy fields. Changing the type, ID, or selected position refreshes both fields from the same Contribution record. Unknown IDs clear both fields. (2026.11.24.1943)
		- Replaced position paging with two scrollable fields that copy the complete pickup or step block with database indentation. NPC mode reads the current target on open and follows target changes. Object mode keeps the typed ID when targeting changes. (2026.11.24.2131)
		- Restricted target auto-fill to NPCs with usable coordinate records. Switching to an unknown target clears the previous automatic result and leaves the field available for manual entry. (2026.11.24.2134)
		- Sized the lookup window and its two panels from the wrapped pickup and hotspot snippets. The second heading follows the first panel, and shorter fields leave room for longer ones. The lookup refits on target, ID, display size, and UI scale changes while preserving full copy text. (2026.11.24.2145)
		- Added Current game version and All versions choices to the coordinate window. Switching views refreshes both pickup and step snippets for the selected NPC or object, and targeting an NPC uses the same selection. (2026.11.24.2229)

	RQE-Camelot.TOC
		- Loaded QuestGuidance.lua after the shared configuration so Forever can display authored and live coverage independently of Retail's TOC. (2026.12.22.1100)
		- Loaded QuestHelpTooltip.lua for Forever so step details can be disabled independently of the coverage indicators. (2026.12.22.1730)
		- Loaded the optional QuestActions.lua after QuestTools.lua on Forever so notes and previous quest selection work without Hybrid Navigation. (2026.12.22.1752)
		- Loaded the optional QuestShoppingList.lua on Forever after the shared menu tools to support step and watched quest shopping without requiring Auctionator. (2026.12.22.1859)

	RQE-Classic.toc
		- Loaded the optional guidance module after the Season of Discovery palette for shared tooltip and virtual tracker coverage. (2026.12.22.1100)
		- Loaded the shared QuestHelpTooltip.lua for Season of Discovery to support current-step help with virtual supertracking. (2026.12.22.1730)
		- Enabled QuestActions.lua for Season of Discovery so account-wide notes and character-specific previous quest selection work with virtual supertracking. (2026.12.22.1752)
		- Enabled QuestShoppingList.lua as a separate entry on Season of Discovery so the list can include virtual watches and use the Classic auction search field. (2026.12.22.1859)

	RQE-Tbc.toc
		- Loaded the optional guidance module after TBC configuration so virtual tracking uses the same coverage controls and colors. (2026.12.22.1100)
		- Loaded the optional QuestHelpTooltip.lua on TBC Anniversary so the helper and tracker can use the same hover calculations. (2026.12.22.1730)
		- Loaded QuestActions.lua after the TBC Anniversary quest menu provider and before helper creation to support notes and the virtual return button. (2026.12.22.1752)
		- Added QuestShoppingList.lua to TBC Anniversary for virtual quest selections, carried counts and optional Auctionator exports. (2026.12.22.1859)

	RQE.toc
		- Updated interface/version# (2026.12.01.2106)
		- Loaded QuestGuidance.lua after Retail configuration. Commenting out this entry omits the feature while retaining the existing helper and tracker. (2026.12.22.1100)
		- Loaded QuestHelpTooltip.lua as a separate Retail entry so distribution builds can omit the hover section without disabling coverage. (2026.12.22.1730)
		- Added QuestActions.lua as a separate Retail entry so notes and previous quest selection can be omitted independently of the guidance and requirement tooltips. (2026.12.22.1752)
		- Loaded QuestShoppingList.lua on Retail after the quest menu tools so the shopping window and modern Auction House integration can be omitted independently. (2026.12.22.1859)

	RQEDatabase.lua
		- Updated several quests for Retail WoW. (2026.12.24.1358)

	RQEFrame.lua
		- Added optional coverage beside the existing quest ID for both ID and name hovers on Retail and Forever. Reused the displayed quest entry so previews stay independent of an unrelated active quest. (2026.12.22.1100)
		- Added the optional step summary below the quest title and Warband status on ID and name hovers. Reuse the current objective list on Retail and Forever and skip the original block only when its information is already visible. (2026.12.22.1730)
		- Removed the Retail and Forever header's manual waypoint launcher creation. Contribution continues to capture waypoints automatically and generate commented coordinates independently. (2026.12.23.0942)

	RQEMacro.lua
		- Updated PrintQuestPickupSources to end every row in the exported npcs array with a comma, including the last row and the blank pickup placeholder. Step Editor, Sandbox, and printed quest output share this format. (2026.11.24.1520)
		- Added shared helpers to quote NPC names in gossip commands, read either Lua quote style, validate ordered option indices, and escape a completed macro for database export. Argument positions let authoring tools update a name or option list without rebuilding unrelated commands. (2026.11.24.1715)

	UITheme.lua
		- Reused the search-box border renderer to apply the bundled Azure & Gold corners and accents to enabled macro previews independently of the active theme. (2026.11.23.1908)
		- Resolve PreviousQuest from RQE's shared artwork before applying theme-specific icon paths. Basic, bundled themes and RQE_Themes can use the same scroll while retaining their own button surrounds. (2026.12.22.1806)
		- Resolve PreviousQuest by the selected theme key so all four bundled styles and six RQE_Themes styles use their own return artwork, including themes that share an icon prefix. Keep the textures in RQE for compatibility with existing theme packs and retain the native fallback for Basic and unknown themes. (2026.12.22.1822)
		- Read the return icon from each theme's registered textures. Azure & Gold, Astral Cartographer and Round Table supply their own icons. Scarlet Crusade shares the Round Table icon until the theme pack supplies its dedicated artwork. Basic and themes without a return icon keep the original scroll. (2026.12.22.1831)
		- Registered the shopping shortcut for header border opacity and applied per-button texture coordinates on theme changes so the small purse fills its frame while the Magic Button retains its full purchase artwork. (2026.12.23.0942)

	WaypointManager.lua
		- Routed Retail automatic Hybrid requests through MaintainHybridWaypoint before coordinate resets and delayed routing. Repeated evaluations reuse a live DB destination or restore a missing pin while preserving preview behavior and Blizzard portal directions; Automatic and Manual retain the original dispatcher path. (2026.11.26.1955)

	WPUtil.lua
		- Made EnsureWaypointForSupertracked validate cached Hybrid waypoints against the provider for legacy coordinates and continent-only hotspots as well as current-map hotspots. Clears stale creation caches to permit recovery after arrival, retains matching live destinations, and refreshes changed step labels at the same coordinates. Existing Automatic and Manual cache behavior is unchanged. (2026.11.26.1955)
		- Made Waypoints:Replace reuse an identical live TomTom destination and title during Hybrid upkeep before clearing any pin. Changed coordinates or labels and missing waypoints still install normally; explicit waypoint options and manual flight-master placement keep their original replacement behavior, and arrival distances are unchanged. (2026.11.26.1955)
		- Preserved the selected continentID in both cached and completed SelectBestHotspot returns during Hybrid navigation, allowing repeated continent-only waypoint requests to keep resolving the same destination. Automatic and Manual retain their existing selector returns. (2026.11.26.1955)


12.1.5.5 (2026.11.22)

	**HIGHLIGHTS**
		- Added one Contribution copy window for current locations, pickup NPC, and turn-in description with coordinates. Each snippet has its own copy field; a checkbox comments out the turn-in lines, and clients without continent coordinates use single-location forms.
		- The combined Contribution window can now use a quest's saved pickup location and a chosen step's saved coordinates while keeping the player's current continent position. Quest entries without authored steps disable the existing-coordinate controls with an explanation on hover.
		- Refresh any quest contribution snippet with its own Update button, or refresh all three at once with Update All while keeping the panel open.
		- The Contribution menu now offers a copyable objective quantity. Use the default remaining-objective token or enter a fixed count.
		- Escape now closes the Quest Log opened from RQE on Burning Crusade and Classic 1.0 through 1.49, using the same window handling as Blizzard's Quest Log button.
		- Quest steps can show a live item count in the step list and Separate Focus. Retail counts carried items and the personal bank. Forever, TBC Anniversary, and Season of Discovery count carried bags.
		- Use Copy inventory count in the Contribution menu to turn an item ID into a pale-mint count and its localized item link. Pale Mint is also available in the font-color picker on every client.
		- Quest steps can now show a rotatable 3D model for a supported object. Item links can display the source model alongside the item tooltip, and existing picture links still show your images.
		- Use the right-side up and down arrows to see the top or underside of a 3D object. Drag to move it, scroll to zoom, or use the bottom controls to turn it and restore its front view.
		- Picture and 3D links can sit side by side in quest steps. A Periwinkle 3D shortcut opens the named object, and Periwinkle is available in the font-color picker on every client.
		- 3D objects now open higher in the preview with larger rotation arrows and a lower underside button. Shift-drag an NPC or 3D object to rotate it, drag normally to move it, and use the wheel to zoom.
		- Hover a quest link for 0.30 seconds to open its NPC, picture, or 3D preview. Passing over another link keeps the current preview open. Clicking [3D] and hovering for an item tooltip still respond immediately.
		- The 3D object viewer now has a single restore button. Shift-drag to turn or tilt an object and click restore to return to its front view.
		- Hovering an NPC, picture, or 3D link opens the first preview immediately, including after you close the viewer. While a preview is visible, hovering another link for 0.30 seconds replaces it.
		- Contribution can now copy item links with either an object picture or a 3D model. Both show the item name in warm orange and open its tooltip on hover.
		- Cast Spell, Use Item, and Turn In Quest now let you choose an NPC, a 2D object, or a 3D object. Look/Interact can link either kind of object beside a nearby NPC. Target changes update the NPC without overwriting a chosen object.
		- Collect Items from Ground starts with an item-only link and uses a 3D model when you enable its object preview. Look/Interact with Object near NPC now starts in 3D. Both dialogs also offer 2D pictures.
		- Contribution fills item names as you type an ID. Ground collection and Object+Item Hyperlink also use the item name as the editable object title. If the current client lacks the item, you can supply its name as ID:Item Name.
		- Pickup objects in the same quest can open different viewers. Add show3D = true to an object in the npcs list to open its model. Other objects still open their pictures.
		- The Contribution Step Editor can now switch an unfinished ground-item description between an item link, a 3D model, and a picture before you enter the object ID.
		- Quest links can now open 3D previews for over 109,000 Retail objects and thousands of Classic objects, including Fei Fei's Cache. Each client uses the model selected for its edition.
		- More quest objects have 3D previews across all four editions. Retail objects such as Jeb's Backup Supply Pack and Replica Atiesh now use their item appearances.
		- Enter an object ID in the Contribution dropdown to fill its name from your game edition's catalog. Combined item links use the item name when the object is unknown, and you can type your own object name.
		- The Contribution Step Editor can now keep the original punctuation in pickup names suggested by RQE's object catalog.
		- The Contribution dropdown lists its flyouts alphabetically above a divider. Under Scripts and Run Cmds, open an object by ID in 3D or 2D, or read an open interaction's GUID to copy the object reference and preview it.

	Client_Classic/Config.lua
		- Registered Pale Mint (#A8F0CE) and placed it between Fel Green and Cyan in the shared picker so Season of Discovery can use the inventory snippet color with or without a theme pack. (2026.11.20.2058)
		- Added Periwinkle (#B5BCFF) to the Season of Discovery font palette and picker so players can select the same color used by model links. (2026.11.20.2337)

	Client_Classic/Core.lua
		- Routed quest-detail clicks through the shared legacy Quest Log toggle so Classic 1.0 through 1.49 opens the selected quest in a panel that Escape can dismiss. Clicking an RQE quest again still closes the open log. (2026.11.20.1955)
		- Shared one inventory snapshot across the Classic quest's step descriptions so multiple count tokens require only one scan of the carried bags per list build. (2026.11.20.2030)
		- Season of Discovery now renders standalone 3D object names and combined item labels in quest descriptions. Wrapped links open the model by object ID, and coordinate hotspots use the visible label width. (2026.11.20.2306)
		- Rendered compact model links with their two-character labels in Classic quest text and HTML. Kept the adjacent picture, model, and coordinate hotspots aligned with their visible text when they wrap. (2026.11.20.2337)
		- Queued Season of Discovery NPC, picture, and model hovers by link occurrence. Moving between wrapped fragments of one quest link counts toward the same delay, and its item tooltip appears on entry. (2026.11.20.2345)

	Client_Classic/EventManager.lua
		- Queued a display refresh when Classic bag updates settle and resumed pending refreshes after combat, so looting or using an item updates the count even on steps that use quest objective progress for completion. (2026.11.20.2027)

	Client_Classic/RQEFrame.lua
		- Registered rendered step rows and the selected Separate Focus description for inventory count updates. Refreshed rows use their existing rich-text styling and coordinate-block sizing, preserving links and step selection. (2026.11.20.2027)
		- Recognized both 3D tags in Season of Discovery step rows and routed Separate Focus hyperlink hover and left-click through the metadata for that label. The selected object stays distinct when several links share an item ID. (2026.11.20.2306)
		- Gave each Separate Focus NPC and picture link its own hover identity on Season of Discovery. Leaving a link cancels its queued preview, while clicking a 3D link opens the model immediately. (2026.11.20.2345)

	Client_TBC/Config.lua
		- Added Pale Mint (#A8F0CE) to the TBC font-color registry and picker order so the Contribution snippet and player-selected fonts share the same color. (2026.11.20.2058)
		- Added Periwinkle (#B5BCFF) to TBC Anniversary's font palette and picker independently of the optional theme pack. (2026.11.20.2337)

	Client_TBC/Core.lua
		- Routed Burning Crusade quest-detail clicks through the shared legacy Quest Log toggle, allowing Escape to close the selected quest's panel while retaining the combat and auto-complete checks. (2026.11.20.1955)
		- Passed the same inventory snapshot to each TBC quest step during list formatting so repeated items reuse their totals and several steps share one carried-bag scan. (2026.11.20.2030)
		- Added model and item labels to TBC rich text and wired wrapped hover regions and HTML links to the 3D preview. Coordinate markers are measured after the tags expand to their visible labels. (2026.11.20.2306)
		- Used the visible 3D label to measure TBC quest text and create its hover region. Separate model titles and picture links continue to open the correct preview when their labels share a line. (2026.11.20.2337)
		- Applied the hover delay to TBC Anniversary rich-text links in HTML and wrapped quest descriptions. Fragments of a single label share a deadline, while crossing into a different label starts a fresh delay. (2026.11.20.2345)

	Client_TBC/EventManager.lua
		- Connected settled TBC bag changes to the count display independently of inventory-based step completion and replayed a pending text refresh when combat ends. (2026.11.20.2027)

	Client_TBC/RQEFrame.lua
		- Registered item-count descriptions in both TBC step rows and Separate Focus, including searched steps. Updated counts retain their item links, text layout, and selected waypoint. (2026.11.20.2027)
		- Enabled both model tags in TBC quest rows and Separate Focus. Hovering a combined tag shows its item tooltip alongside the source model, and left-click reopens the model. (2026.11.20.2306)
		- Connected TBC Anniversary Separate Focus links to the delayed preview handlers. Distinct occurrences of the same NPC or object get independent hover times, and item tooltips and model clicks are immediate. (2026.11.20.2345)

	Config.lua
		- Added Pale Mint (#A8F0CE) to the base font-color registry and picker order used by Retail and Forever, making the Contribution count color available independently of RQE_Themes. (2026.11.20.2058)
		- Registered Periwinkle (#B5BCFF) in the Retail and Forever font palette and picker order so the new model-link color is available in both settings interfaces. (2026.11.20.2337)

	Core.lua
		- Shared one inventory snapshot while building the Retail and Forever step lists. Descriptions with multiple item IDs reuse carried stack totals, and repeated IDs reuse their computed count for that build. (2026.11.20.2030)
		- Added standalone and combined 3D object links to the Retail and Forever rich-text renderers. Wrapped labels and HTML links open the mapped model, and coordinate hit regions account for the displayed object or item name. (2026.11.20.2306)
		- Updated the Retail and Forever step renderers to show compact model labels in Periwinkle. Adjacent pictures retain their titles and separate hit regions, including wrapped lines and text preceding coordinates. (2026.11.20.2337)
		- Routed Retail and Forever HTML and wrapped-text preview hovers through the shared timer. Each authored link has a separate identity so crossing links preserves the open preview, even when neighboring links refer to the same object. (2026.11.20.2345)

	EventManager.lua
		- Queued count updates after bag changes on Retail and Forever and resumed pending work after combat. Retail also refreshes at personal bank open, close, and slot updates while preserving the existing recipe tracker updates. (2026.11.20.2027)

	QuestTools.lua
		- Added a Contribution menu action and a shared three-region copy frame loaded by the Retail, Classic, and TBC manifests. The locations region is selected on open; clicking or tabbing between regions selects only that snippet for copying, and reopening refreshes the current position, NPC target, and zone. (2026.11.19.1329)
		- Built pickup NPC text from the existing target-table formatter and paired the turn-in description with current map and available continent hotspots. The default-off checkbox comments every description and coordinate line without changing the other regions; absent continent coordinates use location/coordinates singular fields. (2026.11.19.1329)
		- Added optional Quest ID and Step index inputs with a Use existing DB coordinates checkbox to the combined copy frame. The client-selected quest lookup supplies the saved location (including the first valid map row in a locations array) and the explicitly selected step's coordinates; the player position continues to supply the continent row, and changing the step does not select a different description template. Missing quests, authored steps, locations, or step coordinates keep the current-position output and show a status message. (2026.11.19.1358)
		- Disabled and dimmed the existing-coordinate checkbox and step field until the entered quest has authored steps and a valid location. Hover overlays explain why disabled controls cannot be used, and new selections regenerate only the two coordinate snippets while preserving the separate NPC and comment controls. (2026.11.19.1358)
		- Shortened all three copy fields to make room for a themed Update button beside each field and aligned Update All with the Quest ID and Step index row. Each button selects the refreshed text for copying. (2026.11.20.1513)
		- Made each snippet refresh independently using the current position, NPC target, or turn-in target and zone as appropriate. Update All refreshes all three in one click, and coordinate refreshes honor the selected saved quest location and step while keeping the turn-in comment option applied. (2026.11.20.1513)
		- Added Copy objective quantity to the Quest Helper's Contribution menu using the shared copy dialog. Its checked-by-default option emits the literal colored objectiveRemaining token, and turning it off enables a positive whole-number field that updates the standalone snippet as the player types. The copy field preserves the color codes as literal text. (2026.11.20.1729)
		- Added Copy inventory count beside Copy objective quantity. Its item ID field looks up the localized name and generates a literal pale-mint {inventoryCount:itemID} followed by the matching {item:itemID:itemName} link. Enter or Update selects the resolved snippet for copying with its color codes intact. (2026.11.20.2058)
		- Clear the previous inventory snippet when the ID changes, wait for typing to settle before requesting a name, and discard results from older edits or closed dialogs. Lookup failures leave the field empty and allow the player to retry. (2026.11.20.2058)
		- Added a checked 3D choice to Object+Item Hyperlink and an optional model choice to Collect Items from Ground. Ground collection opens with an item-only tag and initially uses the existing 2D picture format when its preview is enabled. (2026.11.21.0030)
		- Added an object ID and picture/model choice to Look/Interact with Object near NPC. Its checked 2D option generates an object tag, while the nearby NPC still follows the player's target and the description uses the current subzone and zone. (2026.11.21.0030)
		- Added mutually exclusive NPC, 2D object, and 3D object choices to Cast Spell, Use Item, and Turn In Quest. The selected mode controls the editable ID and name and whether the target button appears, so an unrelated target change cannot replace an authored object. (2026.11.21.0030)
		- Preserved manual NPC fields when switching back to an unchanged target. Finishing an item lookup or changing the object format now refreshes the copy text while keeping focus in the field the author is editing. (2026.11.21.0033)
		- Preselected the disabled 3D checkbox and displayed the item-only status when Collect Items from Ground opens. Enabling the object preview now generates an object3ditem tag immediately. Authors can still select a 2D picture in the open dialog. (2026.11.21.0050)
		- Updated the Look/Interact menu example and initial description to use object3d with the 2D picture checkbox cleared. Both read the same object placeholder so the nearby NPC and location keep their own fields. (2026.11.21.0050)
		- Resolved typed item IDs for item-bearing descriptions, named /use macros, and inventory counts. Enter and Update submit immediately. Pending or failed lookups suppress unfinished copy text and keep their status when preview modes or targets change. Authors can enter an explicit ID:Item Name when their client lacks the item. (2026.11.21.0216)
		- Applied the item label as the editable default object title in ground collection and the standalone hyperlink builder. A custom title survives deferred lookups and 2D/3D switches. Clearing it restores the default, and colons in the item label are preserved in the final item-name field. (2026.11.21.0216)
		- Used the same item ID and optional name parser and object-title formatting as the Step Editor so the copy dialogs accept the same cross-client item references. (2026.11.21.0254)
		- Fill object names in Object+Item Hyperlink and the object fields of the five description templates when the ID changes. Ground collection and the hyperlink builder recheck the current ID when item data arrives. Manually entered names survive delayed results and switching between picture and model previews. (2026.11.21.0439)
		- Moved Descriptions, Macros, and Scripts and Run Cmds above the standalone Contribution actions, using the tracker's existing separator between the two groups. (2026.11.21.1454)
		- Added a shared object viewer and interaction GUID dialog. View opens the selected picture or model by ID without a quest. Read GUID copies the readable interaction result into its own field and fills the object ID from a GameObject GUID. The dialog supplies both chat commands and a copyable catalog-named reference for the selected format, with the numeric ID as its fallback. (2026.11.21.1454)

	RQE-Camelot.TOC
		- Loaded the shared object-to-model lookup before the Classic Forever preview window so 3D quest links can resolve object IDs at first use. (2026.11.20.2306)

	RQE-Classic.toc
		- Loaded the shared object-to-model lookup before the Season of Discovery preview window so 3D quest links can resolve object IDs at first use. (2026.11.20.2306)

	RQE-Tbc.toc
		- Loaded the shared object-to-model lookup before the TBC Anniversary preview window so 3D quest links can resolve object IDs at first use. (2026.11.20.2306)

	RQE.toc
		- Loaded the shared object-to-model lookup before the Retail preview window so 3D quest links can resolve object IDs at first use. (2026.11.20.2306)

	RQE_API.lua
		- Added ToggleLegacyQuestLog to select the requested log entry and call Blizzard's ShowUIPanel and HideUIPanel on 2.x and Classic 1.x below 1.50. This gives Blizzard control of Escape handling and retains the existing selection and missing-frame fallbacks. (2026.11.20.1955)
		- Added display-time expansion of explicit {inventoryCount:itemID} tokens independently of objective progress. Carried bag stacks supply all four clients' counts. Retail adds only the personal bank contribution, including reagents stored in its tabs. (2026.11.20.2027)
		- Tracked rendered regions containing inventory counts until their release. Batched updates share item totals, compare the displayed text, and redraw affected rows or Separate Focus while preserving step controls and authored formatting. (2026.11.20.2027)
		- Parsed numeric object3d and object3ditem references, preserved per-link model and item identities in HTML, and dispatched model and picture hovers to their respective loaders. Combined 3D references keep item tooltips, inventory counts, item matching, and their tag type during description edits. (2026.11.20.2306)
		- Separated the model link's visible label from its viewer title. Compact 3D or [3D] tags use catalog names, an explicit name followed by :3D supplies a title override, and combined model/item links display their item name in Periwinkle. HTML labels and plain-text measurements use the same formatting. (2026.11.20.2337)
		- Applied a height-relative vertical offset to object model framing on both model widget types, preserving any manual pan across model loads and viewport resizing. (2026.11.20.2337)
		- Preserved the author's choice of [3D] or 3D for compact model links. The label appears exactly once with the chosen punctuation in the step list and Separate Focus, and both forms open the same titled preview. (2026.11.20.2338)
		- Split object and item link handling so hovering queues the source picture or model while the item tooltip and count appear immediately. A left-click opens a 3D model directly. Releasing a pooled region cancels its pending preview before reuse. (2026.11.20.2345)
		- Applied the existing warm orange item-link color to both combined tags in quest text and HTML. Standalone model links keep Periwinkle, and the combined link keeps its separate item and source object IDs. (2026.11.21.0030)
		- Allowed ground-collection authors to select a picture or model when rewriting an item reference. Model drafts can explicitly request an OBJECTID placeholder. Finished models require numeric IDs, and pictures continue to accept custom keys and the blank-key x99 fallback. (2026.11.21.0030)
		- Added shared parsing for author-supplied item names and recognized OBJECTID in editable 3D ground-item drafts so the Step Editor can restore or change an unfinished link. Numeric IDs remain required to display the model. (2026.11.21.0254)
		- Let GetDefaultObjectTitle look up a numeric object key in the active edition's name table before using the supplied item name. Strip display markup from catalog labels and format reserved tag punctuation so the copied object and item names parse into their own fields. (2026.11.21.0439)
		- Added a pickup-name option to GetDefaultObjectTitle so the Step Editor can store catalog names such as Wanted: Gath'Ilzogg with their original colons. Hyperlink fields continue to use the delimiter-safe spelling. (2026.11.21.0451)

	RQE_ModelPreview.lua
		- Added the RQE.ObjectFormat(objectKey, extension) testing entry point, which opens a cataloged object image in the existing viewer from an explicit file extension (for example a DXT5 .blp copy stored beside the shipped .tga) without needing the related quest. It reuses RQE.ShowObjectImagePreview with an explicit texture path, so drag, zoom, and reset behave exactly as for quest previews; the title shows the format in brackets. Used to compare texture compression candidates in game. (2026.11.19.2157)
		- Object previews may now ship as .blp textures. The generated ObjectPreviewCatalog.lua already carries each file's extension, so cataloged .blp entries load unchanged; the unindexed fallbacks that guessed "<key> - <label>.tga" and "<key>.tga" now also try the matching .blp names. Quest-link previews keep their plain "Name (Object key)" title whatever the file format. (2026.11.19.2232)
		- Added a quest-bound object model preview and the standalone RQE.Object3D(objectID, name) command. The model widget loads the mapped FileDataID and verifies the completed model before enabling rotation, zoom, and pan. Missing mappings and unavailable files show an explanation. (2026.11.20.2306)
		- Added two object-only tilt buttons at the right edge of the viewport. A click tilts 45 degrees, and holding moves continuously up to the top or underside view. The bottom reset restores both axes while keeping the current position and zoom. Switching back to an NPC restores level pitch. (2026.11.20.2312)
		- Raised the default object view by one quarter of the viewport height. Enlarged the four rotation arrows, preserved the upper tilt button's center and reset size, and lowered the underside button by 42 UI units. (2026.11.20.2337)
		- Added Shift-left-drag rotation for NPCs and 3D objects. Horizontal movement turns the model and a downward pull exposes the top. Normal drag pans, the wheel zooms, and resetting the front keeps the player's pan and zoom. Direct object previews use the catalog name when no title is supplied. (2026.11.20.2337)
		- Added a shared 0.30-second timer for quest-link hovers. A completed hover can replace the open preview only while the source and quest context are still valid. Direct opens and closing the viewer cancel pending replacements. (2026.11.20.2345)
		- Removed the right-side tilt controls and made the horizontal rotation arrows exclusive to NPCs. The 3D object viewer keeps its centered restore button, drag-to-pan, wheel zoom, and Shift-drag rotation. (2026.11.20.2345)
		- Checked the shared preview window's visibility before starting the hover timer. A closed viewer opens on hover immediately across all clients. A visible viewer keeps its 0.30-second replacement delay even while its model is loading. (2026.11.20.2350)
		- Load a mapped object's creature display or item appearance through the native model widget when its skin depends on that appearance. Check the loaded file and, when available, the creature display before revealing it so another skin sharing the mesh cannot complete the wrong preview. (2026.11.21.0414)

	RQE_ObjectModelCatalog.lua
		- Added verified game-object ID to model FileDataID mappings for quest previews, including Anchorite Relic. The shared lookup supplies model assets independently of the custom picture catalog. (2026.11.20.2306)

	RQEDatabase.lua
		- Large DB update to include npcIDs and itemIDs in the description lines (2026.11.21.2314) 

	RQEFrame.lua
		- Connected the Retail and Forever step list and Separate Focus to live count updates, including searched steps. Coordinate blocks are remeasured as counts change so wrapped text clears the next row. (2026.11.20.2027)
		- Enabled both new tags in Retail and Forever quest rows and Separate Focus hyperlinks. Each model link opens on hover or left-click and uses its own source object even when another tag displays the same item. (2026.11.20.2306)
		- Assigned each Retail and Forever Separate Focus NPC and picture hyperlink its own hover identity and canceled pending previews on departure. Immediate model clicks and item tooltips use the same per-link metadata. (2026.11.20.2345)

	RQEMacro.lua
		- Carried each pickup object's show3D flag into its link and exported source row. The direction row and Separate Focus open numeric, flagged objects in the model viewer. Standard object links and custom picture keys use the picture viewer. (2026.11.21.0216)


12.1.5.4 (2026.11.18)

	**HIGHLIGHTS**
		- Separate Focus now defaults to a tighter 5-unit line gap, adjustable from 0 to 20 under Frame Settings > Quest Helper Layout in both Blizzard AddOn Settings and RQE's configuration window on every supported client.
		- Added a themed configuration cogwheel immediately beside the Quest Helper's Close button, between Contribution and Close when Contribution is available; future themes receive a working fallback icon.
		- Separate Focus now counts every authored line break: at the default gap of 5, two consecutive breaks add 10 units between text blocks, including descriptions with coordinate links.
		- Quest Helper navigation now moves into a second row when the title becomes crowded, keeping Contribution, Settings, and Close on top. The window keeps its saved size and position; the extra row reduces the visible quest area until navigation fits on one row again.
		- The expanded navigation row now centers Waypoints and Steps on either side of a fixed middle divider, shows the current quest step between its arrows, and raises all four arrow symbols for better alignment across themes.
		- An empty Quest Helper now hides navigation and collapses the extra row even when manual navigation is enabled; deliberately searched quest previews retain their controls.
		- Refined expanded navigation spacing to match the requested layout: equal outside margins, more room after the Steps label, and a divider centered between the two complete control groups.
		- Added an opt-in Hybrid step-navigation mode on Retail: preview steps with the arrows, then resume automatic following when the evaluated step changes or a new retry failure occurs. Frame Settings retains Automatic as the default and offers existing Manual behavior; Hybrid previews show an asterisk, and navigation requests made during combat wait until combat ends.
		- Corrected Retail Hybrid focus cleanup and guidance refreshes without disturbing previews. Step arrows now request waypoints even with automatic waypoints disabled, newly focused quests retain their initial evaluation through delays, and Contribution menus clearly offer a return to Automatic.
		- Added distinct warm-orange object/item links that display the item name and show both its item tooltip and source-object viewer, including custom object keys, across all supported clients.
		- Unknown-object x99 previews now keep their title with an empty image area instead of a missing-image notice; other missing images retain their notices.
		- Entity names containing ampersands or angle brackets now display literally in Separate Focus HTML links and their extracted tooltip text.
		- NPC previews now offer left/right rotation icons and a restore-front-view icon, letting you inspect an NPC's backside while every newly opened preview keeps the familiar front-facing default. Object previews are unchanged.
		- Hold either NPC rotation arrow to turn continuously, or click for a 45-degree turn. Releasing or leaving the arrow stops rotation, while the front-view reset and object previews retain their behavior.
		- Collect Items from Ground descriptions now offer an optional object-preview checkbox and Object ID/name fields in the Contribution copy dialog, retaining the normal item-only template by default.
		- Fixed a Lua error when hovering over the Object ID or Object name fields in the Contribution description copy dialog.
		- Quest metadata suggestions now skip temporary guide entries and include a blank createFlag line in chat and the RQE Debug Log.
		- The RQE Debug Log now keeps the final NPC or object row in copied quest metadata when that row omits its optional trailing comma.
		- NPC description templates now capture the current target even when only its name is available. The multi-mob loot template also offers a target-update button, and refreshing without a readable target restores the placeholder.
		- Single-NPC descriptions, macros, references, and tables in the Contribution menu now follow target changes while open. Multi-NPC macros keep their individual target buttons, and other entered fields retain their values and keyboard focus.
		- Added Object+Item Hyperlink below Copy target NPC reference in the Contribution menu. Enter an item ID to fill its name, customize the object ID and name, then press Update to copy the combined reference.
		- Fixed repeated Magic Button cooldown and tooltip Lua errors for named quest items such as Crystal Phial on Classic SoD and TBC Anniversary.
		- Timed quests now share live countdowns in the Quest Helper and each tracked quest row on Retail, Season of Discovery, TBC Anniversary, and Classic Forever, including completed objectives awaiting timed turn-in.
		- Quest Helper timers now follow the visible quest when its cached ID is missing; SoD and TBC timer placement matches Retail's existing presentation.
		- Separate Focus now checks for missing content one second after clearing and restores the current supertracked quest across all supported clients. Recovery stops when tracking ends and waits until combat finishes when necessary.
		- Extended opt-in Hybrid step navigation to Season of Discovery Classic and TBC Anniversary: preview steps, then follow automatic progress when the evaluated result changes. Both settings windows offer the mode, Automatic remains the default, and combat requests wait until combat ends.
		- Hybrid now preserves a newly selected Search preview when an older tracked-quest preview is cleared. Explicit W requests made during combat keep the current flight-master waypoint until the deferred quest waypoint can replace it.
		- Fixed a quest-focus Lua error on SoD and TBC when objective APIs are unavailable, including Hybrid fallback tracking for quests without DB steps.
		- Fixed a combat-blocked quest tracker visibility refresh during Classic SoD zone changes. Window visibility now refreshes after combat while existing virtual quest selection and combat update behavior are preserved.
		- Classic Hybrid quest selections now update the virtual tracked quest and Quest Helper text immediately while mounted in combat; the remaining navigation refresh finishes after combat, including after dismounting.
		- Party tooltips in the TBC Anniversary and SoD Quest Helper and tracker now show available objective progress from updated RQE party members or Questie's shared data, with quest-membership status when detailed progress is unavailable.
		- Fixed TBC auto-accept and restored automatic turn-in handling for direct reward dialogs on TBC and SoD. Both options remain opt-in; multiple reward choices and money payments remain manual.
		- Choose a quest when none is focused now selects newly accepted quests on TBC and SoD without enabling Nearest quest while moving, while preserving current focus, searches, deliberate clears, and combat deferral.
		- TBC and SoD now retry empty-focus selection briefly when an accepted quest's log data arrives late, and preserve that selection through background quest cleanup without requiring movement tracking.
		- Added Auto Supertrack Newest Quest on every client: an opt-in Smart Tracking preference that fills empty focus with your latest pickup regardless of distance, available in both settings windows and saved per profile.
		- Fixed a combat-blocked quest tracker visibility refresh during TBC Anniversary zone changes. Tracker visibility now catches up after combat while existing quest selection and Separate Focus behavior remain unchanged.
		- Restored Share Quest in the TBC Anniversary and SoD Quest Helper and tracker right-click menus for shareable quests while grouped.

	Buttons.lua
		- Added one shared Settings button during Quest Helper close-button creation, using the existing standalone configuration toggle, a configuration tooltip, native cogwheel textures, and registered theme styling. The Contribution menu anchors to its left, while manual-step and waypoint navigation use the cogwheel as their right-side boundary when Contribution is absent; the current single-row header design remains in place. (2026.11.11.1458)
		- Added a reusable 32-unit navigation toolbar shared by all clients. It measures the full header title with the active font and calculates hypothetical single-row space from visible utility, Contribution, settings, step, and waypoint controls. Crowded navigation moves below the title with inline Waypoints/Steps labels and active-theme colors; returning to one row requires extra clearance to prevent repeated toggling near the fit threshold. Existing button sizes, parent frames, enabled states, clicks, and top-row utility/control order remain intact. (2026.11.11.1525)
		- Rechecked the adaptive layout on header size changes, cleared it when navigation is absent, and kept profile changes deferred with existing geometry handling. Narrow toolbars omit descriptive labels while preserving button sizes, while very short frames retain one row to leave at least 20 units of quest viewport. Toolbar visibility changes refresh content anchors without writing main-frame dimensions, position, or saved geometry. (2026.11.11.1525)
		- Centered the waypoint and manual-step groups within equal halves of the expanded toolbar and anchored their divider to the row center. Added a current/total quest-step counter between the single arrows, using the same quest and displayed-step resolution as their enabled states, including searched pickup step zero; waypoint route counts remain independent. Labels give way first in narrow rows, and single-group placement, row height, and saved frame geometry are retained. Raised the four Basic arrow FontStrings by two UI units before native theme capture. (2026.11.11.1551)
		- Gated both header navigation groups on a positive supertracked quest ID or a valid searched preview, preventing enabled preferences, stale displayed IDs, and old route state from keeping an empty helper's extra row visible. Clearing the helper now refreshes navigation immediately after supertracking and searched-preview state are removed, returning the reserved space to the quest viewport. (2026.11.11.1551)
		- Replaced equal-half navigation placement with 12-unit outer margins for the complete waypoint and step groups, and increased the Steps label-to-arrow gap to 18 units. The divider now bisects the actual free space between the groups instead of the row's geometric center, balancing their different widths to match the visual reference. Label fitting uses the combined group widths and reserves central clearance; extremely tight layouts hide the divider when its clearance falls below eight units. Correct independent counters, empty-helper collapse, row height, and saved frame geometry are preserved across all clients and themes. (2026.11.11.1601)
		- Added Retail Hybrid eligibility to step display, arrow controls, and adaptive navigation without changing the existing Manual flag on other clients. Hybrid previews append an asterisk to the step counter and explain automatic takeover in arrow tooltips. The W button records physical presses and clears abandoned presses on mouse leave so automated clicks cannot masquerade as manual requests. (2026.11.11.2324)
		- Routed Retail Hybrid Previous/Next step clicks through an explicit displayed-step waypoint request, bypassing the automatic-waypoint preference only for the player's arrow selection. Combat still queues both selection and waypoint until it ends; legacy Automatic, Manual, and searched-preview handlers retain their existing paths. (2026.11.12.0026)
		- Enabled the existing Hybrid header-arrow selection, displayed-step lookup, preview counter marker, and tooltip paths on integrated SoD and TBC clients. Physical W presses now identify Hybrid intent on those clients; a combat press leaves the existing flight-master pin intact until the deferred explicit waypoint request runs. Automatic, Manual, searched previews, layout geometry, and button types retain their existing paths. (2026.11.14.1921)

	Client_Classic/Config.lua
		- Updated both automatic-completion setting descriptions to explain quest-giver progress/reward automation as well as the Contribution turn-in macro. Multiple reward choices and required money payments remain manual, matching the shared completion helper. (2026.11.16.1428)

	Client_Classic/Core.lua
		- Added the separateFocusLineGap profile default of 5 for Season of Discovery, including existing AceDB profiles without an explicit saved value, so spacing remains independent of the selected theme and follows profile copy/reset behavior. (2026.11.11.1458)
		- Added combined objectitem tags to Classic's item parsing, text rendering, wrapped hover layout, and generic HTML renderer. Object keys and names remain separate from the displayed item label, combined links use the shared warm-orange color, and both coordinate-overlay measurements reduce the new tag to its item label. Reused HTML frames receive fresh link metadata and handlers; plain or empty rerenders clear stale text and owned tooltips. Existing tag colors and object-viewer persistence are preserved, with HTML label escaping and one-pass decoding for text extraction. (2026.11.12.1112)
		- Updated SearchPreparePurchaseConfirmAH to recognize combined-tag item IDs in both the displayed step and candidate-step searches, retaining the authored objective and needed-amount threshold for dynamic auction quantities even when the item name is uncached. (2026.11.12.1112)
		- Updated npcViewer/objectViewer default frame size to be 80% (2026.11.14.2044)
		- Replaced the selective 0.10-second clear-reason retry with an unconditional shared one-second recovery request after every actual SoD focus clear. Existing consistency checks now use current virtual tracking and meaningful rendered text instead of depending on the main frame's quest labels; diagnostic widget counts no longer mistake hidden text or empty controls for content. (2026.11.14.1751)
		- Guarded the missing-main-ID branches in ShouldClearFrame and DelayedClearCheck so a rebuilding main frame cannot erase focus content or its macro while a live tracked quest or valid searched preview still owns the display. Empty tracked content requests delayed recovery, while explicit untracking retains normal cleanup. (2026.11.14.1751)
		- Ported the evaluation-only candidate context and Hybrid routing to SoD while retaining the client's existing Automatic/Manual checks, readiness APIs, objective fallbacks, combat paths, and manual-selection return behavior. Automatic movers, queues, faction/class/scenario checks, aura settling, objective/inventory flags, and dependency state respect the evaluation context; preview capture, supported controls, toggle exits, and profile refresh connect to the shared manager. (2026.11.14.1921)
		- Added a Hybrid-only saved-coordinate path that uses the selected step's authored hotspots or coordinates, then available compatibility location APIs. Missing coordinates clear stale saved values without opening quest UI, calling an unavailable GetQuestUiMapID, or scheduling indefinite retries; legacy save behavior remains intact for other modes. (2026.11.14.1921)
		- Guarded UpdateTrackerVisibility before any Show/Hide call, scenario Show override, or tracker anchoring change. Combat requests set one visibility-only pending flag; a safe refresh clears it and reads the current profile and scenario state. Replaced the late scenario-only guard to cover normal zone changes while leaving virtual quest selection, combat-safe helper text, and the rest of each calling event unchanged. (2026.11.15.1939)
		- Replaced idle nearest-quest lookup through the unusable legacy distance fallback with the existing proximity-sorted RQE tracker, including virtual watches. Added a debounced empty-focus selection queue that prefers a newly accepted quest, rechecks current settings and focus, preserves searches and deliberate clears, and resumes deferred combat work through the combat-end event without enabling movement-based switching. (2026.11.16.1428)
		- Initialized the selected quest's saved focus, step state, helper, waypoint, and tracker refresh through the normal client paths, clearing stale manual/Hybrid previews before automatic evaluation. Disabled helper preferences still block selection, while a helper hidden because no quest is focused can now acquire one. (2026.11.16.1428)
		- Retained pending empty-focus requests through up to fifteen 0.35-second readiness checks instead of discarding the accepted quest after the first check. Accepted IDs keep priority while their quest-log entry loads; the request can initialize its own virtual focus without releasing its ownership guard, and only falls back to another watched quest after the bounded wait. New acceptances restart the readiness allowance, event bursts share one timer chain, combat pauses until the existing resume event, and focus, search, clear, settings, or profile changes cancel obsolete work. (2026.11.16.1451)
		- Preserved the pending selection request and previous ClearButtonPressed state across synchronous automatic cleanup of orphaned quest content. Background removal of an old quest can no longer cancel a new acceptance or leave it blocked as though the player had explicitly cleared the helper; normal player-initiated cancellation remains unchanged. (2026.11.16.1451)
		- Added the default-off newest-quest profile preference and routed opt-in acceptances to the shared newest-pickup selector. Generic empty-focus requests and delayed nearest/first-watched selections yield while that mode owns empty focus; established-focus movement remains available. Profile refreshes and deliberate cancellation invalidate pending pickups, automatic orphan cleanup preserves them, and suppressed movement selection still completes its tracker redraw callback. (2026.11.16.1658)

	Client_Classic/EventManager.lua
		- Routed supported Hybrid focus changes through the shared manager and retained searched-preview ownership before the legacy step-reset handler. Added maintenance independent of step selection for saved focus, waypoint/button cleanup, hotspot and coordinate caches, distance/scroll refresh, hidden-tracker state, and untracking. (2026.11.14.1921)
		- Restored configured nearest-quest selection during Hybrid untracking using the existing visibility, explicit-clear, automatic-selection-block, and combat gates. Clients without the Retail AutoSetSuperTrackedQuestID helper use the compatibility setter and verify focus before reporting redirection. (2026.11.14.1921)
		- Replaced handleSuperTracking's direct GetQuestObjectiveInfo and GetQuestProgressBarPercent calls with the existing RQE.API.Client wrappers on SoD. The objective adapter preserves the expected tuple and the progress reader safely falls back when unavailable, preventing a nil-function error after Hybrid delegates an unsupported DB quest to the ordinary focus handler. Native API results, progression thresholds, and navigation-mode rules are retained. (2026.11.15.1216)
		- Added a conditional PLAYER_REGEN_ENABLED replay for the pending tracker-visibility refresh, clearing the flag before dispatch so a still-blocked request can queue again. The replay stores no quest ID and retains existing virtual quest selection, deferred quest-row clicks, Classic quest details, macro, and waypoint handling; repeated combat visibility requests produce one pending refresh. (2026.11.15.1939)
		- Connected QUEST_COMPLETE to the shared displayed-quest completion helper so quests opening directly at their reward panel can finish automatically when enabled. Existing QUEST_DETAIL acceptance and QUEST_PROGRESS handling remain in place, with the helper retaining reward-choice, payment, and Contribution restrictions. (2026.11.16.1428)
		- Queued empty-focus selection from quest acceptance, quest-log updates, watch-list changes, and quest-dialog closure, and replayed pending selection after combat. Removed redundant direct watch-list selection and the delayed mouse-dependent simulated quest-row click so automatic selection follows its own setting and cannot overwrite a newer focus. (2026.11.16.1428)
		- Routed empty-focus QUEST_WATCH_UPDATE handling through the same guarded selection queue rather than writing only the virtual supertracked ID and reporting premature success. Its delayed helper redraw now skips a competing quest while selection is pending, allowing a matching selected quest to refresh and preserving acceptance ordering and complete focus initialization. (2026.11.16.1451)
		- Suppressed the acceptance-triggered nearest-quest timer while newest-pickup selection is enabled, preventing a newly focused acceptance from immediately being replaced by a nearer quest. Delayed watch-progress redraws now respect newest-pickup ownership so unrelated quest updates cannot create a competing virtual focus before acceptance readiness completes. (2026.11.16.1658)
		- Extended the newest-mode watch-progress redraw guard past request completion: delayed callbacks now match the active searched preview, or the current virtual focus when no search is active. Progress from a different quest can no longer repaint the helper after the newest pickup has already been selected; matching progress and option-off behavior remain unchanged. (2026.11.16.1700)

	Client_Classic/QuestingModule.lua
		- Enabled per-quest countdowns in the existing status row between each tracked quest title and zone/distance text, using the shared deadline cache with orange-red last-minute urgency and red failure precedence. Completed objectives retain their deadline while turn-in remains timed. Visible rows keep checking for late timer data, queue a debounced section reflow only when status appears or disappears, reset callbacks/text/quest bindings on reuse, and resize the status text with the tracker. (2026.11.14.1712)
		- Routed physical tracked-quest row presses to Hybrid's step-1 automatic reset, including same-quest reselection, while retaining the legacy row path for other modes and unsupported quests. Captured selection context for delayed route, travel suggestion, periodic-check, and macro callbacks so obsolete work cannot replace a newer Hybrid quest or preview. (2026.11.14.1921)
		- Routed quest-name, objective/description, and world-quest hover party sections through the shared compatibility renderer. These tracker tooltips can now display Classic membership and available RQE/Questie objective progress instead of requiring Retail-only tooltip data. (2026.11.16.1428)
		- Connected the SoD quest tracker context menu to the shared quest-sharing eligibility check and guarded ShareQuest action instead of the legacy always-false namespace fallback. Share Quest remains available only while grouped and the clicked quest is shareable; the action rechecks the live quest before sharing rather than trusting a stale menu selection. (2026.11.16.1834)

	Client_Classic/RQEFrame.lua
		- Replaced the fixed 8-unit padding between Separate Focus text blocks with the saved line-gap value, clamped to 0-20 with a fallback of 5. Both the plain-text path and subsequent rows below coordinate HTML use the setting; normal word wrapping, empty-line parsing, initial coordinate clearance, and route padding are preserved. (2026.11.11.1458)
		- Preserved each paragraph's following newline count and multiplied it by the chosen gap in both rendering paths, fixing double breaks collapsing to one gap on SoD. Unified CRLF, CR, and literal escaped-newline handling; coordinate-following text now uses measured HTML height plus counted spacing, and the HTML hit area no longer extends into the next row at small gaps. Item hover anchors and independent route-button padding are retained. (2026.11.11.1507)
		- Added the shared navigation-layout refresh to the final main-frame size handler so SoD reevaluates the second row after both width and height changes, including the short-frame fallback, before the existing geometry-save path runs. (2026.11.11.1525)
		- Added warm-orange object/item hyperlinks to Classic's Separate Focus HTML path before standalone entity replacements. Each occurrence receives its own metadata entry so objects sharing an item ID retain independent titles; hover shows the item count tooltip and quest-bound object viewer, while leaving hides only the tooltip. Escaped entity labels consistently and decoded extracted HTML text once to preserve literal punctuation. (2026.11.12.1112)
		- Replaced the private selected-quest timer cache with the shared quest-ID deadline source, removed blanket recurring-quest suppression, and tied the status lookup to the positive displayed quest ID so stale searches cannot select another quest's timer. Reopening refreshes immediately; periodic updates retain existing layout, failure precedence, and urgency colors while completed objectives can continue counting down until timed turn-in. (2026.11.14.1712)
		- Corrected the SoD helper's timer identity lookup after live testing showed a visible quest header with no cached DisplayedQuestID. Reads the positive quest ID from the color-stripped header, treats blank/N/A headers as cleared, and uses the cached ID only when the header widget is unavailable. Matched Retail's timer-only Search Group inset and spacing beneath the quest name while preserving the existing no-status direction layout and shared font/colors. (2026.11.14.1733)
		- Connected numbered steps and the Separate Focus waypoint button to Hybrid physical-press handling, explicit displayed-step waypoint requests, combat deferral, and abandoned-press cleanup. Both Contribution menus now offer Exit Hybrid: Use Automatic Step Navigation through the shared mode setter without changing the automatic-waypoint preference; existing Automatic/Manual and searched-preview behavior is preserved. (2026.11.14.1921)
		- Replaced the main helper quest-ID/name tooltip's Retail-only party-progress block with the shared renderer, allowing SoD party membership and available synchronized objectives to appear beside the existing quest details. (2026.11.16.1428)
		- Connected the SoD Quest Helper context menu to the shared quest-sharing eligibility check and guarded ShareQuest action. Eligible grouped players can now share the helper quest, while quests absent from the log or disallowed by the client remain excluded; existing searched/focused quest routing and other menu actions are unchanged. (2026.11.16.1834)

	Client_Classic/WaypointManager.lua
		- Routed eligible Hybrid preview/no-direction/step waypoint requests to the displayed-step manager and retained automatic-waypoint, hidden-frame, travel, and coordblock guards. Context tokens reject stale delayed route work after mode, profile, quest, search, or step changes; automatic Hybrid dispatch rechecks combat before creating a hotspot or direction waypoint. Existing legacy waypoint paths remain in place outside supported Hybrid navigation. (2026.11.14.1921)

	Client_TBC/Config.lua
		- Updated both automatic-completion setting descriptions to explain quest-giver progress/reward automation as well as the Contribution turn-in macro. Multiple reward choices and required money payments remain manual, matching the shared completion helper. (2026.11.16.1428)

	Client_TBC/Core.lua
		- Added the separateFocusLineGap profile default of 5 for TBC Anniversary, allowing new and existing profiles to use the tighter default while retaining explicit player adjustments independently of themes. (2026.11.11.1458)
		- Added combined objectitem tags to TBC's item parsing, text rendering, wrapped hover layout, and generic HTML renderer. Object keys and names remain separate from the displayed item label, combined links use the shared warm-orange color, and both coordinate-overlay measurements reduce the new tag to its item label. Reused HTML frames receive fresh link metadata and handlers; plain or empty rerenders clear stale text and owned tooltips. Existing tag colors and object-viewer persistence are preserved, with HTML label escaping and one-pass decoding for text extraction. (2026.11.12.1112)
		- Updated SearchPreparePurchaseConfirmAH to recognize combined-tag item IDs in both the displayed step and candidate-step searches, retaining the authored objective and needed-amount threshold for dynamic auction quantities even when the item name is uncached. (2026.11.12.1112)
		- Updated npcViewer/objectViewer default frame size to be 80% (2026.11.14.2044)
		- Routed every actual TBC focus clear to the shared one-second recovery check, replacing the reason-string-dependent 0.10-second retry. Consistency checks now follow the current virtual supertrack, and focus diagnostics use shown quest text rather than arbitrary widget counts, allowing an empty focus to recover while main-frame data is temporarily missing. (2026.11.14.1751)
		- Preserved tracked quests and valid searched previews in the missing-main-ID branches of ShouldClearFrame and DelayedClearCheck. These branches request delayed recovery for missing focus content instead of clearing an active quest's focus or macro; intentional untracking still uses the existing cleanup path. (2026.11.14.1751)
		- Ported the evaluation-only candidate context and Hybrid routing to TBC Anniversary while retaining the client's existing Automatic/Manual checks, readiness APIs, objective fallbacks, combat paths, and manual-selection return behavior. Automatic movers, queues, faction/class/scenario checks, aura settling, objective/inventory flags, and dependency state respect the evaluation context; preview capture, supported controls, toggle exits, and profile refresh connect to the shared manager. (2026.11.14.1921)
		- Added a Hybrid-only saved-coordinate path that uses the selected step's authored hotspots or coordinates, then available compatibility location APIs. Missing coordinates clear stale saved values without opening quest UI, calling an unavailable GetQuestUiMapID, or scheduling indefinite retries; legacy save behavior remains intact for other modes. (2026.11.14.1921)
		- Added explicit false profile defaults for autoAcceptQuestDetail and autoCompleteNoRewardChoices so TBC exposes the same opt-in automation defaults as Retail and SoD while preserving saved player choices. (2026.11.16.1428)
		- Replaced idle nearest-quest lookup through the unusable legacy distance fallback with the existing proximity-sorted RQE tracker, including virtual watches. Added a debounced empty-focus selection queue that prefers a newly accepted quest, rechecks current settings and focus, preserves searches and deliberate clears, and resumes deferred combat work through the combat-end event without enabling movement-based switching. (2026.11.16.1428)
		- Initialized the selected quest's saved focus, step state, helper, waypoint, and tracker refresh through the normal client paths, clearing stale manual/Hybrid previews before automatic evaluation. Disabled helper preferences still block selection, while a helper hidden because no quest is focused can now acquire one. (2026.11.16.1428)
		- Retained pending empty-focus requests through up to fifteen 0.35-second readiness checks instead of discarding the accepted quest after the first check. Accepted IDs keep priority while their quest-log entry loads; the request can initialize its own virtual focus without releasing its ownership guard, and only falls back to another watched quest after the bounded wait. New acceptances restart the readiness allowance, event bursts share one timer chain, combat pauses until the existing resume event, and focus, search, clear, settings, or profile changes cancel obsolete work. (2026.11.16.1451)
		- Preserved the pending selection request and previous ClearButtonPressed state across synchronous automatic cleanup of orphaned quest content. Background removal of an old quest can no longer cancel a new acceptance or leave it blocked as though the player had explicitly cleared the helper; normal player-initiated cancellation remains unchanged. (2026.11.16.1451)
		- Added the default-off newest-quest profile preference and routed opt-in acceptances to the shared newest-pickup selector. Generic empty-focus requests and delayed nearest/first-watched selections yield while that mode owns empty focus; established-focus movement remains available. Profile refreshes and deliberate cancellation invalidate pending pickups, automatic orphan cleanup preserves them, and suppressed movement selection still completes its tracker redraw callback. (2026.11.16.1658)
		- Deferred all UpdateTrackerVisibility work at entry during combat, covering the normal-mode Show/Hide branch and scenario transitions before any visibility, layout, or Show override changes occur. Repeated requests share a pending flag that clears on a safe refresh; the former late scenario-only guard is removed. Virtual quest selection, navigation modes, mount handling, and Separate Focus rendering retain their existing paths. (2026.11.16.1748)

	Client_TBC/EventManager.lua
		- Routed supported Hybrid focus changes through the shared manager and retained searched-preview ownership before the legacy step-reset handler. Added maintenance independent of step selection for saved focus, waypoint/button cleanup, hotspot and coordinate caches, distance/scroll refresh, hidden-tracker state, and untracking. (2026.11.14.1921)
		- Restored configured nearest-quest selection during Hybrid untracking using the existing visibility, explicit-clear, automatic-selection-block, and combat gates. Clients without the Retail AutoSetSuperTrackedQuestID helper use the compatibility setter and verify focus before reporting redirection. (2026.11.14.1921)
		- Replaced handleSuperTracking's direct GetQuestObjectiveInfo and GetQuestProgressBarPercent calls with the existing RQE.API.Client wrappers on TBC Anniversary. The objective adapter preserves the expected tuple and the progress reader safely falls back when unavailable, preventing a nil-function error after Hybrid delegates an unsupported DB quest to the ordinary focus handler. Native API results, progression thresholds, and navigation-mode rules are retained. (2026.11.15.1216)
		- Registered and dispatched QUEST_PROGRESS to the shared displayed-quest completion helper, and connected QUEST_COMPLETE to the same helper for direct reward dialogs. Wired QUEST_DETAIL to shared auto-accept and removed the debug-NONE early return that would skip it; optional quest-start item payloads do not control acceptance. Existing reward-choice, payment, and Contribution restrictions remain enforced. (2026.11.16.1428)
		- Queued empty-focus selection from quest acceptance, quest-log updates, watch-list changes, and quest-dialog closure, and replayed pending selection after combat. Removed redundant direct watch-list selection and the delayed mouse-dependent simulated quest-row click so automatic selection follows its own setting and cannot overwrite a newer focus. (2026.11.16.1428)
		- Routed empty-focus QUEST_WATCH_UPDATE handling through the same guarded selection queue rather than writing only the virtual supertracked ID and reporting premature success. Its delayed helper redraw now skips a competing quest while selection is pending, allowing a matching selected quest to refresh and preserving acceptance ordering and complete focus initialization. (2026.11.16.1451)
		- Suppressed the acceptance-triggered nearest-quest timer while newest-pickup selection is enabled, preventing a newly focused acceptance from immediately being replaced by a nearer quest. Delayed watch-progress redraws now respect newest-pickup ownership so unrelated quest updates cannot create a competing virtual focus before acceptance readiness completes. (2026.11.16.1658)
		- Extended the newest-mode watch-progress redraw guard past request completion: delayed callbacks now match the active searched preview, or the current virtual focus when no search is active. Progress from a different quest can no longer repaint the helper after the newest pickup has already been selected; matching progress and option-off behavior remain unchanged. (2026.11.16.1700)
		- Replayed a pending tracker visibility refresh from PLAYER_REGEN_ENABLED after existing objective-tracker enforcement. The replay consumes the pending flag and reevaluates current profile preferences and scenario state through UpdateTrackerVisibility, without restoring an old quest selection or changing the existing focus and quest-selection recovery sequence. (2026.11.16.1748)

	Client_TBC/QuestingModule.lua
		- Added shared per-quest countdowns beneath TBC Anniversary tracker titles, retaining timed turn-in deadlines, orange-red last-minute urgency, and red failed status. Rows continue polling when timer data is initially absent, request section reflow only on status visibility changes, clear timer callbacks/text/quest bindings when reused, and resize status text with the tracker so concurrent timers remain attached to the correct quests. (2026.11.14.1712)
		- Routed physical tracked-quest row presses to Hybrid's step-1 automatic reset, including same-quest reselection, while retaining the legacy row path for other modes and unsupported quests. Captured selection context for delayed route, travel suggestion, periodic-check, and macro callbacks so obsolete work cannot replace a newer Hybrid quest or preview. (2026.11.14.1921)
		- Routed quest-name, objective/description, and world-quest hover party sections through the shared compatibility renderer. These tracker tooltips can now display Anniversary membership and available RQE/Questie objective progress instead of requiring Retail-only tooltip data. (2026.11.16.1428)
		- Connected the TBC Anniversary quest tracker context menu to the shared quest-sharing eligibility check and guarded ShareQuest action instead of the legacy always-false namespace fallback. Share Quest remains available only while grouped and the clicked quest is shareable; the action rechecks the live quest before sharing rather than trusting a stale menu selection. (2026.11.16.1834)

	Client_TBC/RQEFrame.lua
		- Applied the saved 0-20 Separate Focus line gap, defaulting to 5, to both plain-text block placement and additional rows below coordinate HTML. Block height remains measured from the rendered font, with existing word wrapping, blank-line handling, first coordinate-block clearance, and route offsets unchanged. (2026.11.11.1458)
		- Counted consecutive normalized newlines in the shared plain/coordinate split and applied one configured gap per break on TBC Anniversary, without blank FontStrings adding unwanted font height. Replaced initial coordinate clearance with the same counted-gap rule from the HTML top inset and limited its hit area to rendered content, preserving access to the following item rows and retaining separate route padding. (2026.11.11.1507)
		- Refreshed adaptive header navigation from TBC Anniversary's final size-change handler after content-width adjustment, allowing height-only resizes to restore or suppress the second row while preserving the existing size-saving behavior. (2026.11.11.1525)
		- Added warm-orange object/item hyperlinks to TBC's Separate Focus HTML path before standalone entity replacements. Each occurrence receives its own metadata entry so objects sharing an item ID retain independent titles; hover shows the item count tooltip and quest-bound object viewer, while leaving hides only the tooltip. Escaped entity labels consistently and decoded extracted HTML text once to preserve literal punctuation. (2026.11.12.1112)
		- Removed the private legacy timer cache and recurring-frequency filter in favor of the shared quest-specific deadline lookup. Only the positive displayed quest ID supplies timer/failure state, avoiding stale searched or supertracked IDs; immediate reopening refresh and existing periodic updates keep the helper aligned with the tracker while preserving timed turn-in countdowns, layout, and status colors. (2026.11.14.1712)
		- Resolved timer identity from the visible color-stripped quest header so a missing or stale cached DisplayedQuestID cannot hide or misassign TBC's countdown; blank/N/A headers clear it, with cached-ID fallback only when the header widget is unavailable. Aligned timer-only Search Group and quest-name offsets with Retail, retaining the existing no-status direction positioning, countdown font, and urgency/failure colors. (2026.11.14.1733)
		- Connected numbered steps and the Separate Focus waypoint button to Hybrid physical-press handling, explicit displayed-step waypoint requests, combat deferral, and abandoned-press cleanup. Both Contribution menus now offer Exit Hybrid: Use Automatic Step Navigation through the shared mode setter without changing the automatic-waypoint preference; existing Automatic/Manual and searched-preview behavior is preserved. (2026.11.14.1921)
		- Replaced the main helper quest-ID/name tooltip's Retail-only party-progress block with the shared renderer, allowing Anniversary party membership and available synchronized objectives to appear beside the existing quest details. (2026.11.16.1428)
		- Connected the TBC Anniversary Quest Helper context menu to the shared quest-sharing eligibility check and guarded ShareQuest action. Eligible grouped players can now share the helper quest, while quests absent from the log or disallowed by the client remain excluded; existing searched/focused quest routing and other menu actions are unchanged. (2026.11.16.1834)

	Client_TBC/WaypointManager.lua
		- Routed eligible Hybrid preview/no-direction/step waypoint requests to the displayed-step manager and retained automatic-waypoint, hidden-frame, travel, and coordblock guards. Context tokens reject stale delayed route work after mode, profile, quest, search, or step changes; automatic Hybrid dispatch rechecks combat before creating a hotspot or direction waypoint. Existing legacy waypoint paths remain in place outside supported Hybrid navigation. (2026.11.14.1921)

	ConfigTheme.lua
		- Added the Separate Focus line gap slider to Frame Settings > Quest Helper Layout in the shared option schema used by Blizzard AddOn Settings and RQE's standalone window. The control accepts whole values from 0 to 20, reads a fallback of 5, saves per profile across themes, and immediately rebuilds existing focus content; its tooltip distinguishes paragraph padding from wrapped-line spacing and coordinate clearance. (2026.11.11.1458)
		- Clarified that every explicit line break contributes the configured gap and two consecutive breaks contribute twice that value. Removed the coordinate-clearance exception because both focus rendering paths now use the same per-break spacing; wrapped text and StepsText retain their normal spacing. (2026.11.11.1507)
		- Replaced the Retail-only manual-navigation checkbox in the composed Frame Settings page with Automatic, Manual, and Hybrid choices. Both Blizzard settings and the standalone window use the same mode helpers; legacy profiles retain their existing flag interpretation, Hybrid is explicit opt-in, and the automatic waypoint preference remains independent. Other clients keep their original control. (2026.11.11.2324)
		- Exposed the shared Automatic/Manual/Hybrid selector wherever the supported Hybrid module is loaded, including the SoD and TBC composed Frame Settings pages used by Blizzard settings and the standalone window. Classic Forever retains its existing checkbox, and no default or saved profile is migrated to Hybrid. (2026.11.14.1921)
		- Added Auto Supertrack Newest Quest beneath Choose a quest when none is focused in the shared Smart Tracking schema used by both RQE configuration and Blizzard AddOn Settings on every client. The child checkbox is hidden when its parent is disabled, stores its value in the active account-wide AceDB profile, treats missing values as off, and refreshes both settings views when changed. Descriptions explain waiting for the latest pickup regardless of distance while preserving existing focus; disabling either option cancels pending newest-pickup work without erasing the saved child preference. (2026.11.16.1658)

	Core.lua
		- Added separateFocusLineGap = 5 to the shared Retail/Classic Forever profile defaults, supplying the tighter spacing to existing profiles that have not saved an override and retaining normal AceDB persistence and profile behavior. (2026.11.11.1458)
		- Added a context-based EvaluateStepCandidate path through the existing checker, separating speculative computation from live step indices, frame updates, waypoint clicks, macro operations, and timers. Nested check functions and faction/class skips use the same context; combined aura settling state is copied, retry probes report completion and failure independently, and vehicle aura recovery evaluates the automatic seed with completion precedence. Legacy Automatic and Manual continue through their existing application paths. (2026.11.11.2324)
		- Routed eligible Retail Hybrid checker queues and direct automatic movers through the new navigation manager. Manual selection captures Hybrid baselines before changing the display, honors combat deferral, and synchronizes the selected-step highlight. Profile refresh invalidates Hybrid work, while unsupported quests and non-Retail clients retain their existing fallback behavior. (2026.11.11.2324)
		- Added combined objectitem tags to Retail and Classic Forever item parsing, text rendering, wrapped hover layout, and generic HTML rendering. Combined links retain their item label in the shared warm-orange color while carrying separate object metadata; both coordinate-overlay measurements now account for the shorter visible label. Reused HTML frames receive refreshed handlers and metadata, and plain or empty rerenders clear stale text and owned tooltips. Existing tag colors remain intact, with consistent escaping of HTML entity labels. (2026.11.12.1112)
		- Updated SearchPreparePurchaseConfirmAH to recognize a combined tag's item ID when binding the displayed step to its objective and needed amount, preserving dynamic auction quantity resolution without relying on a cached item name. (2026.11.12.1112)
		- Updated npcViewer/objectViewer default frame size to be 80% (2026.11.14.2044)
		- Connected every actual Retail/Forever focus clear to the shared one-second recovery check and removed the selective 0.10-second retry whose quest-change reason did not match the clear guard. Existing consistency checks now use current native quest tracking, while diagnostic results require meaningful shown quest text rather than hidden text or empty widgets. (2026.11.14.1751)
		- Protected active tracked quests and valid searched previews when ShouldClearFrame or DelayedClearCheck temporarily cannot read the main-frame quest ID. Missing focus content queues recovery without clearing the active quest's macro, while a genuinely untracked frame retains normal cleanup. (2026.11.14.1751)
		- Added the default-off newest-quest profile preference for Retail and Classic Forever, with pending-pickup cancellation during profile refresh and explicit focus removal. Empty-focus nearest, distance, first-watched, forced, and delayed automatic selection paths defer to the opt-in newest-pickup policy. Forever movement replaces an established focus directly in this mode, avoiding the old temporary clear that would otherwise leave its replacement blocked by the empty-focus guard. (2026.11.16.1658)

	DebugLog.lua
		- Allowed createFlag lines through both missing-text and standalone NPC capture filters, resetting any open pickup-source block before the new field. Blank creation flags printed by Contribution now remain in the copyable popup between description and pickup metadata across all clients, while quest scoping, duplicate suppression, and unrelated-message filtering remain intact. (2026.11.12.1517)
		- Accepted pickup-source rows with or without a trailing comma so the shared formatter's final NPC or object row is retained in the popup. The parser still requires an allowed quest's open npcs block and a recognized source/id row, preserving rejection of unrelated messages and rows outside the block. (2026.11.12.1520)

	EventManager.lua
		- Routed Retail Hybrid focus changes through independent navigation state instead of the legacy direct index-reset sequence. Vehicle-action-bar updates queue the automatic-context aura check with its settling delay; legacy handlers remain intact for Automatic, Manual, and quests without supported DB steps. (2026.11.11.2324)
		- Added Hybrid-only focus maintenance independent of step selection: restore saved focus, coordinate caches, soft hotspot invalidation, forced distance refresh, scroll positioning, hidden-tracker redraw preparation, and transient focus-flag cleanup. Untracking clears quest waypoint/button data and stale coordinate ownership while preserving flight-master pins, and restores configured nearest-quest selection subject to existing visibility, blocking, and explicit-clear checks. Same-quest observations preserve previews and owned routes. (2026.11.12.0026)
		- Routed Retail and Classic Forever acceptance events into newest-pickup selection before watch and refresh side effects, while retiring generic empty-focus requests when the opt-in mode is enabled. Automatic nearest setters honor newest-pickup ownership, explicit cancellation covers both clients, and acceptance-triggered nearest timers or delayed Forever simulated clicks cannot replace the reserved newest selection. The existing option-off selection paths remain intact. (2026.11.16.1658)
		- Guarded delayed watch-progress helper redraws in newest-pickup mode against the active searched preview or current native focus. An unrelated quest update can no longer repaint the helper while a pickup is pending or after it has taken focus on Retail and Classic Forever; matching progress and option-off behavior retain their existing paths. (2026.11.16.1700)

	HybridNavigation.lua
		- Added the Retail-only opt-in mode policy, separate automatic and preview positions, automatic-result baselines, independent retry failure edges, and guarded event coalescing. Objective, inventory, aura, spell, scenario, zone, and authored distance triggers evaluate the automatic trajectory even while another step is previewed. Partial progress or unrelated events retain the preview; changed candidates or new retry failures return to automatic following without changing the chosen Hybrid mode. (2026.11.11.2324)
		- Added same-quest and different-quest physical row resets from automatic seed 1, quest/profile/selection generation guards, copied aura settlement state, vehicle settling deadlines, and protected cleanup around render application. Hybrid step application, manual selections, row resets, and explicit waypoint requests defer during combat. Explicit waypoint selection uses ordered routes and provider-aware DB coordinates, including Blizzard pins, while the independent automatic waypoint preference still governs automatic requests. (2026.11.11.2324)
		- Separated accepted-step commits from displayed-step upkeep, so each successful evaluation refreshes direction text, the focus frame, distance, navigation controls, enabled automatic waypoints, and incorrect macro contents even when the candidate stays unchanged. Refreshes use the previewed step when present and retain its automatic/retry baselines; pure macro-text comparison avoids the legacy inspection helper's step reset, and transition refreshes also rebuild macro metadata. (2026.11.12.0026)
		- Retained newly-focused quest identity in each Hybrid context through timer coalescing, vehicle settling, combat deferral, and evaluation failure; the first successful automatic evaluation consumes it once, including when capturing a new preview baseline. Focus maintenance runs after resolving the displayed indices, empty-focus cleanup survives combat, and nearest-quest redirection prevents an obsolete empty render. Mode/profile changes discard stale pending work. Full combat deferral and the existing aura and movement polling remain unchanged. (2026.11.12.0026)
		- Extended module eligibility to SoD Classic and TBC Anniversary while explicitly excluding Classic Forever, and exposed a capability method for shared options/profile consumers. Legacy event registration tolerates unsupported event names and includes the older quest-focus/removal notifications; cached focus changes are observed through the existing event/movement loop when the client emits no native supertracking event. Unknown cached-focus replacements use the existing client handler, while supported quests keep Hybrid evaluation and deferred maintenance. (2026.11.14.1921)
		- Preserved Classic/TBC Carbonite synchronization and quest-log details when physically selecting a quest, including deferred selections. The shared automatic-result baseline, independent retry transition, fresh-focus marker, displayed-step upkeep, and full combat deferral remain the navigation policy on every supported Hybrid client. (2026.11.14.1921)
		- Limited preview cleanup to the quest owned by the discarded Hybrid context so a newer Search preview and its waypoint survive. Explicit Hybrid waypoint activation releases a flight-master destination only after the combat guard; deferred W presses and arrows therefore replace that destination together with their requested displayed-step guidance. (2026.11.14.1921)
		- Added an immediate-selection branch only for eligible Classic Era Hybrid quest-row requests made while mounted and in combat. Clears old preview metadata without releasing its waypoint, selects and saves the virtual quest, resets internal step ownership, establishes the new Hybrid context, and reuses the existing Classic combat-safe text updater. Automatic, unmounted Hybrid, Retail, and TBC keep their existing selection paths; full rendering, route cleanup, macros, and waypoint actions remain deferred. (2026.11.15.2022)
		- Tagged mounted-combat selections for deferred finalization anchored to the already-selected quest and current profile, preventing observer reconciliation from losing the request. Preserved later manual-step and explicit waypoint requests through the finalization reset, allowed completion after dismounting, and retained cancellation when ownership changes; a newer valid search preview supersedes the tagged replay. (2026.11.15.2022)

	QuestingModule.lua
		- Intercepted physical quest-row selections only for supported Retail Hybrid DB quests, resetting automatic evaluation from step 1 even for the currently focused quest. Guarded delayed legacy row callbacks so changing into Hybrid or selecting a newer quest/preview cannot let an older callback reset its index, travel destination, or macro; unsupported quests retain their existing row-selection behavior. (2026.11.11.2324)
		- Kept Retail and Forever quest-status updaters active when initial timer data is absent, using slower idle checks and the shared deadline cache so late timers appear without another quest selection. Status appearance/disappearance requests one debounced section reflow; countdown ticks retain the existing rows, failure precedence, and urgency colors. Clearing or reassigning a row removes stale timer callbacks/text/bindings, and live tracker resizing now updates the status-line width. (2026.11.14.1712)

	QuestTools.lua
		- Added a ground-template-only Show object preview with item checkbox and separate Object ID/name rows to the shared Contribution description copy dialog. Enabling it generates the combined objectitem reference after existing item, quantity, and location substitutions; disabling it restores the item-only reference without losing those values. Fields accept numeric or custom alphanumeric keys, use x99/OBJECTNAME for blanks, retain the last valid output when a draft is malformed, and preserve current asynchronous item lookup guards. Themed fields, tab navigation, help text, dynamic height, and close/reuse cleanup keep the added controls isolated from other descriptions and executable macro templates. (2026.11.12.1137)
		- Supplied numeric alpha before the wrapping flag in the shared Object ID/name tooltip SetText call, preventing its boolean wrap argument from being interpreted as opacity. Both fields retain white, fully opaque, wrapped help text and their existing show/hide behavior across clients. (2026.11.12.1155)
		- Enabled the existing NPC target button for the multi-mob, multi-item loot description and allowed name-only target capture when opening or refreshing NPC descriptions. Known IDs produce complete NPC references; unreadable or missing IDs retain the readable name as plain text, while no readable NPC target clears stale identity and restores the template placeholder and generic title. Refreshes retain item, quantity, spell, and location selections, preserve player/non-NPC rejection and Lua-string escaping, and use the shared dialog loaded by Retail, Classic Forever, Season of Discovery, and TBC Anniversary. (2026.11.14.1149)
		- Routed PLAYER_TARGET_CHANGED through the shared quest-tool watcher to refresh only the visible single-NPC description, macro, reference, or table. Added reference/table mode state with close/reuse cleanup, name-only reference fallbacks, and NPC refresh buttons for single-target macros and reference tools; structured tables retain their existing x99/object defaults. Automatic updates reuse captured authoring state without moving keyboard focus or clearing item, quantity, spell, gossip, location, or unapplied object text. Multi-NPC macro slots remain button-only and retain independent assignments; readable names can be assigned without an NPC ID. Spell-on-object/NPC descriptions initially capture the target, while applying a manual object name pauses NPC following until its NPC button is pressed again. (2026.11.14.1156)
		- Added the standalone Object+Item Hyperlink menu action immediately after Copy target NPC reference, with the exact {objectitem:OBJECTID:ITEMID:OBJECTNAME:ITEMNAME} tooltip. Reused the shared themed copy dialog for itemID, objectID, and editable objectName fields plus one Update button, Enter-to-update, Tab navigation, Escape closing, and selected copy output. Current fields build the raw tag with placeholders for unfinished values; invalid IDs or reserved name separators retain the last valid copy and explain the issue. The shared implementation serves all supported clients without TOC changes. (2026.11.14.1231)
		- Debounced automatic item-name requests through the Contribution item loader and defaulted objectName to the resolved item name while preserving manual name edits made during loading or subsequent updates of the same item. Update can expedite pending lookups and retry failures; delayed results complete only the applied draft when no newer field edits exist, preserve keyboard focus, and are discarded after an item change, popup closure, or reuse by another tool. (2026.11.14.1231)

	RQE-Classic.toc
		- Loaded the shared HybridNavigation.lua module immediately after RQE_API.lua, after the client Core and profile initialization but before UI consumers. This enables the opt-in SoD integration without changing the TOC version or the Forever manifest. (2026.11.14.1921)

	RQE-Tbc.toc
		- Loaded the shared HybridNavigation.lua module immediately after RQE_API.lua, preserving TBC Core/profile initialization and making Hybrid helpers available before configuration and navigation controls load. The TOC version is unchanged. (2026.11.14.1921)

	RQE.toc
		- Loaded HybridNavigation.lua immediately after Core.lua without changing the TOC version. The module exits outside Retail, protecting Classic Forever's shared-root loading path; Classic and TBC manifests are unchanged. (2026.11.11.2324)

	RQE_API.lua
		- Added shared parsing, item-reference matching, label replacement, and per-occurrence HTML metadata for {objectitem:OBJECTID:ITEMID:OBJECTNAME:ITEMNAME}. Alphanumeric object keys stay strings; numeric item IDs drive the item tooltip and inventory count. The object-name field reserves colons as separators, while the final item-name field may contain them. Centralized the distinct FF9955 link color, HTML label escaping and one-pass decoding, and combined hover behavior that independently opens the quest-bound object viewer. Pooled frame release now clears combined-link metadata to prevent stale names after reuse. (2026.11.12.1112)
		- Centralized the existing -0.5236-radian creature-facing default and added SetCreaturePreviewFacing, which capability-checks SetFacing, applies it through pcall, and returns success without refreshing the camera or changing pan, zoom, or stored view options. Initial and completed model configuration use the same default and helper, preserving the established front view across the shared client model paths. (2026.11.12.1120)
		- Added shared ground-collection authoring helpers that locate the editable item or combined reference and switch between formats while preserving surrounding text, item identity, and unchanged object fields. Validation rejects malformed object keys, reserved object-name separators, invalid item IDs, and broken names before callers update their text; blank object inputs use x99 and OBJECTNAME. Both Contribution authoring interfaces use the same conversion rules, allowing saved combined descriptions to restore their object controls without additional database fields. (2026.11.12.1137)
		- Corrected the C_Item.GetItemCooldown compatibility adapter to resolve item names through the available namespaced or global GetItemInfoInstant API before calling the numeric-ID-only container or legacy cooldown API. Numeric IDs, numeric strings, item strings, and hyperlinks retain direct ID handling; unresolved names and IDs outside the positive signed-32-bit integer range return no cooldown result and can be retried on later refreshes. This fixes both shared Magic Button tooltip and OnUpdate callers on SoD and TBC Anniversary while preserving enabled-value normalization and native C_Item cooldown dispatch on Retail and Forever. (2026.11.14.1309)
		- Added one quest-ID deadline cache shared by both displays: SoD and TBC map GetQuestTimers multiple returns through GetQuestIndexForTimer, Forever reads native questID/questTimer records, and Retail retains GetTimeAllowed total-minus-elapsed timing. Timer snapshots and per-quest probes are reused between display updates, with selection-preserving legacy queries only when enumeration is unavailable. Removed task/world availability-window fallback and corrected the historical legacy duration wrapper to use the requested quest instead of assuming the first timer belongs to it. (2026.11.14.1712)
		- Invalidated timer readings on quest-log, acceptance, tracking, and world-entry events; removal and turn-in suppress stale native results until the quest is accepted again. Rejects expired or non-finite durations, preserves live deadlines when objectives are complete, and refreshes newly available timer data without requiring a UI reload or rebuilding the tracker on every countdown tick. (2026.11.14.1712)
		- Added a shared one-second focus recovery scheduler independent of normal refresh timers. Clear bursts share one pending check; it reads the current virtual/native quest focus when it runs, stops when no quest is supertracked, skips already populated content, and rebuilds through the normal renderer to preserve selected steps and searched-preview ownership. Recovery-triggered clears cannot create an endless retry loop, and error paths release the scheduler guards before propagating the error. (2026.11.14.1751)
		- Detected meaningful shown plain or coordinate-HTML text in the active focus pool, excluding hidden measurement text, empty controls, and released objects. Clearing a populated focus render group also queues recovery because normal rendering can release widgets before the Core clear guard returns early; released objects now discard their cached coordinate HTML to prevent stale content detection on reuse. (2026.11.14.1751)
		- Added a temporary combat-event subscription for deferred recovery, unregistering it when resolved and scheduling a fresh check after combat ends. Recovery needs no quest database entry, follows replacement or cleared tracking at execution time, and does not invoke unrelated periodic quest evaluation. (2026.11.14.1751)
		- Added one party-tooltip renderer for the Classic client displays. It prefers usable native party lines, excludes the local player's duplicate section, tolerates absent tooltip enums/colors, and falls back to legacy quest-log-index membership when native remote progress is unavailable. Existing Retail/Forever callers retain their current paths. (2026.11.16.1428)
		- Added bounded, on-demand RQE party progress sharing through the already bundled AceComm/AceSerializer libraries on legacy clients. Only the hovered quest is requested; current-party identity, realm, quest ID, payload size, objective shape, request freshness, and per-member reply throttles guard received data. Objective counts and complete/failed states come from the responding player's quest log, with cache expiry and offline status preventing stale counts from being presented as current. (2026.11.16.1428)
		- Read optional Questie objective data already received for current party members, replacing local counter text with remote counts and using generic objective labels when localized wording cannot be safely reused. Questie objective completion does not imply quest turn-in readiness. Reserved tooltip rows refresh only during an active hover; hiding, clearing, owner changes, and roster replacement cancel refresh work or hide obsolete details. (2026.11.16.1428)
		- Added a shared opt-in newest-pickup request service for native Retail/Forever supertracking and virtual SoD/TBC focus. The latest acceptance replaces pending work, settles for 0.5 seconds, and retries quest-log readiness up to fifteen times at 0.35-second intervals without falling back to another quest or scanning distance. Selection initializes saved focus, steps, helper content, navigation, and tracker refreshes; existing focus, searches, explicit clears, blocked contexts, changed profiles/settings, and removed quests cancel obsolete requests. Combat resumes through an event, native map interaction has a bounded wait, and native focus hooks prevent delayed pickups from overriding later choices. (2026.11.16.1658)
		- Replaced the always-false legacy IsPushableQuest shim with quest-ID and live-log-entry validation, genuine native shareability when available, and a selected-quest GetQuestLogPushable fallback that restores the prior quest-log selection. Added ShareQuest to recheck group membership, resolve the current selection, verify its quest ID and eligibility, and invoke QuestLogPushQuest from that validated context; the existing selected-query wrapper restores selection after success or errors. The client proxy now delegates legacy shareability to the same helper instead of assuming GetQuestLogPushable accepts a log index, restoring consistent eligibility across TBC and SoD menus. (2026.11.16.1834)

	RQE_ModelPreview.lua
		- Suppressed the missing-image status only for a case-insensitive exact x99 placeholder, leaving its title and empty image area visible. Image lookup and failed-load retries still run normally, and numeric or other custom keys retain their missing-image notices, catalog titles, ID-subtitle rules, and existing viewer lifecycle. (2026.11.12.1112)
		- Added native left/right rotation icons with 45-degree click steps and a restore-front-view icon, each with an owned tooltip. NPC windows reserve a 28-unit footer row by increasing their height while keeping the original model viewport dimensions; object windows retain their original height, image viewport, help text, and interactions. (2026.11.12.1120)
		- Persisted successful, bounded facing changes only in the current model's preview options, allowing model-load callbacks and repeated same-link hovers to retain the selected angle without resetting pan or zoom. New and reopened NPC requests keep the exact shared front-facing default. Rotation controls stay disabled during loading or failures, stop after a failed facing call, and hide with their tooltips on object transitions or preview closure. (2026.11.12.1120)
		- Added a 0.25-second hold threshold and smooth 90-degree-per-second arrow rotation driven by the client clock, including the final interval before release. Short clicks retain one 45-degree step; held or cancelled presses suppress the release click to prevent an extra jump. Per-button updates stop on release, pointer departure, hiding, disabled controls, model failure, or a changed preview request, and a fresh press is required after cancellation. Arrow tooltips now explain click and hold behavior; the reset icon, current default facing, pan/zoom, window layout, and object previews remain unchanged. (2026.11.12.1129)

	RQEDatabase.lua
		- Updated DB to include npc and objectID where available in the Turn in line of quests not commented out (2026.11.13.1612) 

	RQEFrame.lua
		- Replaced both fixed 8-unit Separate Focus row advances with the active profile's bounded line gap, falling back to 5. Retail and Classic Forever now apply player adjustments to plain text and subsequent coordinate-path paragraphs while retaining measured text heights, native wrapped-line spacing, empty-line parsing, first coordinate-block clearance, and route padding. (2026.11.11.1458)
		- Retained each text block's following newline count and advanced by measured text height plus count times the configured gap, so two breaks produce 10 units at the default 5 on Retail and Forever. Unified newline normalization in both paths, replaced the first HTML clearance with counted spacing from its existing top inset, and removed excess HTML hit-area height so tightly spaced item links remain accessible. Route-button padding remains separate from authored text breaks. (2026.11.11.1507)
		- Rechecked the shared adaptive navigation layout in the final Retail/Forever main-frame resize handler. Height-only changes now reevaluate whether the extra row leaves sufficient quest viewport, while existing width adjustments and geometry persistence continue unchanged. (2026.11.11.1525)
		- Added Hybrid-only physical-click handling to numbered step buttons and the Separate Focus waypoint button. Numbered presses create previews, automated clicks cannot select a preview, and abandoned presses clear on mouse leave. Focus waypoint presses use the current Hybrid selection and existing provider-aware navigation, with combat requests deferred by the manager. (2026.11.11.2324)
		- Made both Contribution context menus show "Exit Hybrid: Use Automatic Step Navigation" while Hybrid is active, using the mode setter instead of deriving the action from the lingering manual-controls flag. Exiting preserves the independent automatic-waypoint preference; existing Automatic/Manual menu entries and the separate waypoint toggle are unchanged. (2026.11.12.0026)
		- Added warm-orange object/item hyperlinks to Retail and Classic Forever's Separate Focus HTML path before standalone entity replacements. Each occurrence receives independent object/item metadata so links sharing an item ID open the correct object title; hover shows the item tooltip and quest-bound viewer, while leaving hides only the tooltip. Existing entity labels now use consistent HTML escaping, and extracted step text decodes that escaping once to retain literal punctuation. (2026.11.12.1112)
		- Routed Retail and Forever helper status through the shared deadline service using the positive displayed quest ID, preventing stale searched/supertracked IDs from supplying the wrong countdown. Removed blanket recurring-frequency suppression so genuine timed recurring quests can display their deadline, while availability windows are excluded by the shared source. Added immediate reopening refresh and retained existing timer/failure layout and urgency colors. (2026.11.14.1712)
		- Made helper timer identity follow the visible color-stripped Quest ID header, with positive cached-ID fallback only when the header widget is unavailable. Cleared and N/A headers suppress stale status. The ordinary matching-header path retains Retail/Forever's existing deadline source, font, colors, timer anchors, and updater behavior. (2026.11.14.1733)

	RQEMacro.lua
		- Rejected stale quest-step macro writes only while an eligible Retail Hybrid quest owns the display. Delayed callbacks for another quest or step can no longer replace the displayed preview's macro; existing macro combat queuing and other modes remain unchanged. (2026.11.11.2324)
		- Captured Hybrid context tokens on the existing Classic/TBC pending macro operations and validated them before replay. Deferred writes or clears from an older quest, step, profile, or mode cannot overwrite the current selection; nil-token Automatic/Manual work retains its existing behavior, and Retail macro replay is unchanged. (2026.11.14.1921)

	UITheme.lua
		- Extended semantic Settings icon resolution to reuse the nine existing RQE and RQE_Themes cogwheel asset sets, including Scarlet Crusade's RoundTable prefix. Themes may explicitly provide textures.settingsIcon; unrecognized sets receive RQE's bundled AzureGold cogwheel rather than an assumed missing asset, while normal theme button borders and state styling continue to apply. (2026.11.11.1458)
		- Included adaptive navigation height in the location-layout cache and shifted the location bar, quest scroll viewport, and scrollbar top anchors by the row's 32 units in both Basic and themed layouts. Bottom anchors and outer-frame dimensions stay fixed, and content/scroll ranges are recomputed after layout so the extra toolbar reduces visible quest space instead of growing the window. Header font refreshes now reevaluate title fit, and existing deferred-profile safeguards remain in force. (2026.11.11.1525)
		- Applied an additional two-unit upward optical offset to PreviousWaypoint, NextWaypoint, PreviousStep, and NextStep artwork after resolving each theme's own offsets. This raises the glyphs inside their unchanged button boxes for built-in, RQE_Themes, and future themes while preserving existing theme corrections, icon sizing, state textures, and click regions. (2026.11.11.1551)

	WaypointManager.lua
		- Routed eligible Hybrid preview waypoint requests through its displayed-step manager and respected the independent automatic waypoint preference. Delayed legacy/step waypoint callbacks now validate captured Hybrid mode, profile, quest, searched-preview, and selection identity before applying, preserving unsupported-quest guidance while preventing stale destinations from replacing newer previews. (2026.11.11.2324)

	WPUtil.lua
		- Routed the W button's eligible Hybrid clicks directly to the displayed-step waypoint request without invoking the checker or legacy macro timers. Physical presses remain explicit requests with waypoint automation disabled, while internal clicks honor that preference and leave the preview baseline intact. (2026.11.11.2324)


12.1.5.3 (2026.11.10)

	**HIGHLIGHTS**
		- Retail auction purchase macros now open the requested non-commodity item's auction list and offer a confirmed buyout for the exact requested quantity, including quest-starting items such as Fallen Adventurer's Journal.
		- Item-started quest pickups now show item-use instructions across supported clients, with tentative Auction House advice and a one-item purchase macro only for eligible bindings; bound items use the item directly, and mixed NPC/object/item alternatives keep their appropriate actions.
		- Retail non-commodity auction requests now share Blizzard's native item-list search instead of sending a duplicate query when the detailed list opens.
		- Buying one non-stackable item now works when the Auction House groups several identical single-item auctions into a row showing multiple available.
		- Pickup guidance that pairs a hostile NPC with an item now tells players to kill the NPC at the pickup location, loot, and interact with the item; friendly NPC/object and item sources remain alternatives.
		- The Auction House hint on item-started quest pickups now reads "may be available from Auction House" on Retail and "may be purchasable from Auction House" on TBC Anniversary, Season of Discovery, and Classic Forever. Kill-and-loot pickup sentences no longer show the hint, since that item comes from the kill.
		- Contribution description copy dialogs now default to yellow objective-remaining text, with a checkbox for switching to a manually entered yellow quantity on every supported client.
		- Contribution copy fields now show and copy literal color codes, preserving yellow objective-remaining tokens and manual quantities when pasted into quest descriptions.
		- Fixed LDB and minimap menus closing immediately on Classic Forever or closing from a pending hover timer while you are using them.
		- SoD Classic and TBC Anniversary clear leftover quest instructions after turn-in without clearing a newly selected or searched quest.
		- SoD Classic and TBC Anniversary also clear leftover helper text after turning in quests with no database entry or no available steps.
		- Contribution now starts with Copy target NPC table, opening a ready-to-paste npcs block on every supported client; no target gives an empty object template, and unknown NPC IDs use "x99".
		- Contribution can now copy a displayed quest's saved location or current step coordinates together with the player's current continent position, including searched quests and virtual tracking on Classic clients.
		- Temporary quest guides remain visible while Contribution collects replacements using the same client-specific database priority as the Quest Helper.
		- Standalone Sandbox exports now include a blank createFlag ready for permanent database entries.
		- Sandbox and supertracked-quest exports now always include structured pickup arrays, retaining known NPC/object/item sources and an editable placeholder when the giver is unknown.
		- Quest Helper guidance can now fall back to an optional companion database after all applicable main entries, while preserving Sandbox priority and using the same source for objective indices and waypoint decisions across supported clients.
		- SoD Classic and TBC Anniversary searches now show quest-giver instructions and a populated Pickup Quest panel, with guide-step navigation, matching waypoint coordinates and distance, and pickup macros.

	Buttons.lua
		- Enabled header step arrows for valid searched database quests on Classic and TBC without changing the manual-control preference for active log quests. Preview selection now owns its immediate waypoint on every client, and queued ordinary-step callbacks stop when a newer search is active instead of applying their captured step number to it. Existing client-specific normal-navigation branches remain intact. (2026.11.09.1309)
		- Routed Classic searched-quest header waypoint hovers through the focus coordinate resolver, so the tooltip describes the displayed pickup or authored step and does not run the old hover-triggered refreshes or overwrite coordinate state with quest-level pickup data. (2026.11.09.1309)

	Client_Classic/Core.lua
		- GetSearchedQuestPickupItem now uses the shared normalized source list so explicit auction = false exclusions survive item selection. GetSearchedQuestItemPickupText delegates to the common pickup formatter: item-only direction and SeparateFocusFrame text says to click the item, omits misleading travel to the turn-in location, and adds may be purchasable from Auction House only when binding permits it; mixed sources retain NPC/object pickup and item-use alternatives. (2026.11.02.1508)
		- Reworked legacy SeparateFocusFrame recovery to validate DisplayedQuestID using live quest membership, active tasks, deliberate searches, and independent RQE watches. The watchdog preserves pending search selections, repairs a valid focused quest, or resets invalid selection state and invokes ClearButtonPressed(true) to clear the helper, focus, waypoint controls, and macro without delayed retries or wiping unrelated manual watches. Explicit diagnostic calls with true report the decision; combat defers UI work. (2026.11.06.1923)
		- Added a coalesced 0.2-second recovery queue for lifecycle and postcombat events, and rejected delayed UpdateFrame calls for quests that no longer have a valid context so an old refresh cannot replace a new selection. These changes are gated to the legacy API profile; modern-profile behavior is retained. (2026.11.06.1923)
		- Extended only the legacy SeparateFocusFrame watchdog to recognize both no-database/no-step placeholders as content and detect retained main-frame quest ID, title, description, objectives, or direction text when focus has already been emptied. Live text takes precedence over stale rich-text caches, real hidden quest text remains detectable, and generic empty-window direction/description defaults plus map/coordinate/distance headers cannot trigger a clear. Existing quest/search/watch validation, immediate cleanup, combat deferral, turn-in retirement, and scheduling are unchanged; modern-profile placeholder handling is preserved. (2026.11.06.1939)
		- PrintSupertrackedQuest now uses the shared pickup-array exporter, retaining all known sources and IDs or an explicit blank NPC/x99 row instead of printing only the first legacy NPC name. (2026.11.07.1920)
		- CheckAndClickWButton now resolves the quest through getQuestData instead of scanning every database section with pairs. Waypoint decisions follow the same SoD section, Sandbox, and optional-provider priority as the Quest Helper, without reading unrelated client sections or treating a secondary-only quest as missing. (2026.11.08.1527)
		- Added a client-local RenderSearchedQuestPickupDirection that uses the existing shared source formatter for NPC, object, and item starters, preserving rich hover links. Valid database previews omit the redundant quest-not-in-log message while retaining green completed status and leaving story/objective data available to the quest tooltip. (2026.11.09.1309)
		- Kept searched previews selected during unrelated frame, combat, and periodic updates; synchronized numbered-step selection with focus, macro, and waypoint; and cleared preview ownership even when ordinary manual controls are disabled. Fresh and restored searches initialize all preview indices to pickup step zero, with deferred restore work rechecking quest/step ownership and waiting for combat to end. (2026.11.09.1309)

	Client_Classic/EventManager.lua
		- Quest turn-in and removal now retire only the matching legacy focus after virtual-watch cleanup and queue recovery after 0.2 seconds. Postcombat recovery runs independently of a positive supertracked ID or database entry. The legacy 0.5-second turn-in callback rechecks current state through the watchdog instead of scheduling repeated full clears, preserving replacement selections and searches; nonlegacy event paths retain their existing behavior. (2026.11.06.1923)

	Client_Classic/RQEFrame.lua
		- GetCurrentObjectiveIndex now reads the shared quest lookup rather than indexing the sectioned RQEDatabase as a flat table, so the displayed SoD, Sandbox, or optional-provider entry supplies its actual highest objective index. (2026.11.08.1527)
		- Expanded SeparateFocusFrame pickup previews beyond item starters, displaying the shared Pickup Quest instruction for structured or legacy NPCs, objects, items, and missing-source fallbacks. Preserved the existing scrollable guide list and tooltips, enabled listed-step selection independently of normal manual controls, and made the focus compass and coordinate tooltip follow the searched quest's selected pickup or step. Rich pickup hover regions are released when ordinary direction text replaces them. (2026.11.09.1309)

	Client_Classic/WaypointManager.lua
		- Added a normalized searched-step coordinate resolver shared by waypoint creation and UI tooltips: virtual step zero uses quest-level locations, while numbered steps use their own coordinateHotspots or legacy coordinates. Search refreshes retain the selected preview step, record its destination for the distance display, and reject stale ordinary-quest route updates. (2026.11.09.1309)
		- Added preview waypoint ownership and cleanup for RQE's TomTom target, matching native map pins, and a guarded Carbonite TomTom-compatible target. Missing coordinates clear the old preview destination; manual flight-master and coordinate-block protection remain respected, and cleanup preserves unrelated waypoints. (2026.11.09.1309)

	Client_TBC/Core.lua
		- Replaced the separate item-source parser and travel-and-use wording with shared pickup source normalization and text formatting. TBC direction and SeparateFocusFrame instructions now match the same binding-aware, tentative Auction House wording as the other clients, preserve auction = false, and retain mixed-source alternatives without changing the client's Auction House purchase routines. (2026.11.02.1508)
		- Reworked legacy SeparateFocusFrame recovery to validate DisplayedQuestID using live quest membership, active tasks, deliberate searches, and independent RQE watches. The watchdog preserves pending search selections, repairs a valid focused quest, or resets invalid selection state and invokes ClearButtonPressed(true) to clear the helper, focus, waypoint controls, and macro without delayed retries or wiping unrelated manual watches. Explicit diagnostic calls with true report the decision; combat defers UI work. (2026.11.06.1923)
		- Added a coalesced 0.2-second recovery queue for lifecycle and postcombat events, and rejected delayed UpdateFrame calls for quests that no longer have a valid context so an old refresh cannot replace a new selection. These changes are gated to the legacy API profile; modern-profile behavior is retained. (2026.11.06.1923)
		- Extended only the legacy SeparateFocusFrame watchdog to recognize both no-database/no-step placeholders as content and detect retained main-frame quest ID, title, description, objectives, or direction text when focus has already been emptied. Live text takes precedence over stale rich-text caches, real hidden quest text remains detectable, and generic empty-window direction/description defaults plus map/coordinate/distance headers cannot trigger a clear. Existing quest/search/watch validation, immediate cleanup, combat deferral, turn-in retirement, and scheduling are unchanged; modern-profile placeholder handling is preserved. (2026.11.06.1939)
		- PrintSupertrackedQuest now uses the shared pickup-array exporter, retaining all known sources and IDs or an explicit blank NPC/x99 row instead of printing only the first legacy NPC name. (2026.11.07.1920)
		- CheckAndClickWButton now resolves the quest through getQuestData instead of scanning every database section with pairs. Waypoint decisions honor Anniversary section order, Sandbox overrides, and optional-provider guidance without taking an arbitrary same-ID quest from another client. (2026.11.08.1527)
		- Added a TBC-local RenderSearchedQuestPickupDirection using the shared normalized source formatter so NPC and object starters receive the same complete pickup guidance already available to item starters. Valid previews hide redundant pickup status, retain green completion status, and preserve database story/objective text for existing quest tooltips. (2026.11.09.1309)
		- Protected the displayed search against unrelated frame, combat, and periodic updates and synchronized selected-step text, macros, and waypoints. Search and saved-search restoration initialize the virtual pickup state consistently at zero; deferred restore work cancels after a changed selection and waits out combat, while cleanup releases preview state with normal manual controls disabled. (2026.11.09.1309)

	Client_TBC/EventManager.lua
		- Quest turn-in and removal now retire only the matching legacy focus after virtual-watch cleanup and queue recovery after 0.2 seconds. Postcombat recovery runs independently of a positive supertracked ID or database entry. The legacy 0.5-second turn-in callback rechecks current state through the watchdog instead of scheduling repeated full clears, preserving replacement selections and searches; nonlegacy event paths retain their existing behavior. (2026.11.06.1923)

	Client_TBC/RQEFrame.lua
		- GetCurrentObjectiveIndex now uses the shared quest lookup instead of a flat RQEDatabase key, returning the objective index from the same Anniversary, Sandbox, or optional-provider quest that supplies the displayed instructions. (2026.11.08.1527)
		- Removed the item-only restriction from searched pickup focus rendering, using the common instruction and Pickup Quest label for all supported starter types. Existing authored steps and quest tooltips remain available; listed-step selection, focus compass clicks, and coordinate tooltips now use the displayed search context, and stale rich pickup hover regions are released when directions change. (2026.11.09.1309)

	Client_TBC/WaypointManager.lua
		- Added a common searched-step coordinate resolver for TBC waypoint creation and focus/header tooltips, keeping quest-level pickup locations separate from numbered-step hotspots or legacy coordinates. Selected preview destinations now supply distance state, and direct or delayed ordinary-quest route updates cannot replace the active search. (2026.11.09.1309)
		- Added targeted preview cleanup for the owned TomTom target, matching native pin, and guarded Carbonite TomTom-compatible target. Invalid or absent coordinates release stale preview destinations, while existing manual flight-master and coordinate-block protections and unrelated waypoints are preserved. (2026.11.09.1309)

	Core.lua
		- SearchPreparePurchaseConfirmAH now sends its resolved quantity to PrepareAuctionHousePurchase, which waits for GetItemKeyInfo metadata and routes commodities through their existing search, quantity, and CraftSim behavior. Non-commodities use buyout-sorted item searches, matching item-key result events, server-throttle readiness, and complete paginated results instead of commodity purchase APIs or fixed result-read delays. (2026.11.02.1423)
		- Added exact-lot non-commodity buyout selection using buyoutAmount and auctionID, excluding owner/account auctions and bid-only listings. A dedicated confirmation rechecks the same auction, quantity, approved price, and available gold before PlaceBid; larger lots never replace a one-item request. Repeated macros invalidate older confirmations, and cancellation, Auction House closure, blocked dialogs, and search timeouts release request handlers and timers. One reusable event frame handles successive requests. (2026.11.02.1423)
		- Non-commodity purchase requests now open Blizzard's detailed item-auction view and fill the cached item name in the search field before requesting fresh listings, so the confirmation appears alongside the requested item rather than unrelated favorites. Existing manual-review price diagnostics now read the native buyoutAmount field instead of the nonexistent buyoutPrice field. (2026.11.02.1423)
		- Moved pickup source normalization, source-link formatting, and searched pickup direction composition into the already-shared RQEMacro.lua module so Retail, Classic Forever, Season of Discovery, and TBC use one item eligibility and mixed-source rule. Existing Retail direction and focus renderers continue using the same public helpers. (2026.11.02.1508)
		- Coordinated non-commodity queries with the native item list: an actually visible list receives one native refresh, while opening a hidden parent lets its OnShow handler own the initial search. IsVisible distinguishes ancestor-hidden lists from explicitly shown controls; matching event listeners are armed before that native request. Custom auction interfaces without this refresh contract retain one direct item-key query. Complete-page checks, buyout confirmation validation, and commodity purchasing remain in place. (2026.11.02.1508)
		- Corrected the quantity filter for grouped non-stackable auction rows after remaining Journal listings showed availability counts of 3, 4, and 9. The non-commodity route reads the item's maximum stack size, waiting for item data when uncached; a maximum stack size of 1 permits one auction-ID buyout from a grouped row while the confirmation still specifies one item. Actual larger stackable lots remain excluded from a one-item request, and grouped availability cannot authorize a multi-item purchase through one non-stackable auction ID. (2026.11.02.1514)
		- PrintSupertrackedQuest now delegates pickup metadata to the shared serializer for Retail and Classic Forever, exporting structured NPC/object/item alternatives and an unknown-giver placeholder even when no legacy npc field exists. (2026.11.07.1920)
		- CheckAndClickWButton now uses getQuestData instead of an unordered scan of every main section. Retail and Forever waypoint decisions share the Quest Helper's client-specific main priority, Sandbox overrides, and optional-provider fallback; searches and main-database cleanup remain unchanged. (2026.11.08.1527)

	DatabaseMain.lua
		- Exposed GetQuestDatabaseOrder as a public accessor returning a copy of the cached client-specific section order. Contribution can now share the Quest Helper's exact first-match priority, including Forever/SoD and Anniversary overrides and garrison-dependent Retail ordering, without inspecting Sandbox entries or modifying the lookup cache; getQuestData still returns temporary entries and their authored help unchanged. (2026.11.07.1749)
		- Added the optional GetSecondaryQuestData callback only after every applicable main section misses, passing the internal cached section order without rebuilding or copying it per lookup. Sandbox and all main entries retain priority, including temporary entries without steps; missing/non-function providers and non-table results retain the existing missing-quest behavior, and the ignored extra argument to getQuestData keeps its existing meaning. (2026.11.08.1527)

	QuestTools.lua
		- Added a checked-by-default Use objective remaining option to every quantity-bearing Contribution description copy dialog. The renderer copies the literal |cFFffcc33{objectiveRemaining}|r token without evaluating quest progress, recognizes current and legacy count placeholders, and switches to |cFFffcc33##|r when unchecked; entered positive whole numbers replace only the template count while retaining its yellow formatting. (2026.11.05.1939)
		- Added immediate manual quantity updates that preserve typing focus, restore the yellow placeholder when the input is cleared, and reject invalid quantities. Switching modes clears the manual count, disables and dims its controls in objective-remaining mode, and reuses the dialog without carrying the checkbox or disabled controls into macro and reference-link copies. (2026.11.05.1939)
		- Added SetReferenceCopyValue to keep canonical source separate from EditBox display text and escape each display pipe. WoW now shows and copies literal |cFFffcc33{objectiveRemaining}|r, |cFFffcc33##|r, and colored numeric quantities instead of interpreting and omitting their color markers; opening the dialog, refreshing descriptions or macros, and restoring accidental edits all use the escaped display value without changing the generated source. (2026.11.05.1946)
		- Added Copy target NPC table as the first actionable Contribution menu row and ShowTargetNPCTableCopy to generate an indented, three-line npcs block with trailing commas. Known targets use an escaped NPC name and numeric ID, missing IDs use the quoted "x99" placeholder, and no usable NPC target produces an empty object entry. The shared multiline copy dialog supplies the existing theme, text selection, Ctrl+C copying, and Escape closure across Retail, Classic Forever, Season of Discovery, and TBC Anniversary. (2026.11.07.1424)
		- Extended TargetNPC with an opt-in unknown-ID mode so the table copier can retain a readable NPC name when the GUID is unavailable or the creature/vehicle ID is missing or invalid. Secret values remain guarded, known player/pet GUIDs are excluded, and a player check protects the name-only fallback; existing NPC reference, description, and macro callers still require a positive NPC ID. (2026.11.07.1424)
		- Added Copy player locations from existing directly after Copy player locations, and Copy player coordinate hotspots for existing entry directly after Copy player coordinate hotspots. Both use the shared copy dialog and coordinate formatter; CoordinateCopyQuest prioritizes searches, then the displayed quest, then the cross-client native/virtual supertrack API, and honors matching manual previews or displayed step indices before the active step fallback. Saved location/coordinates values remain the first row regardless of the player's zone, while the second row uses the player's current continent position; hotspot rows retain priorityBias = 1, minSwitchYards = 15, and visitedRadius = 35. Database entries are read without modification. (2026.11.07.1454)
		- Existing-coordinate copies now report "continentID is n/a for current player position." in chat and hide any stale copy popup when continent coordinates cannot be obtained. A hotspot request for a quest missing from the database or without steps instead copies current player map/continent coordinates, falling back to a single coordinates row when the continent is unavailable. Requests lacking a valid single location or step coordinates entry report the missing source rather than silently replacing an existing array. Map ancestry traversal detects cycles, numeric formatting rejects unreadable or non-finite values, and existing-entry copies can read the continent even when it is the player's current map. (2026.11.07.1454)

	RQE.toc
		- Updated version#. (2026.11.10.1915) 

	RQE_API.lua
		- Added shared client-bridge definitions for GetItemKeyInfo, HasFullItemSearchResults, IsThrottledMessageSystemReady, RequestMoreItemSearchResults, and PlaceBid. The new Retail buyout flow can resolve genuine native auction capabilities while unsupported clients retain safe defaults and unavailable operations remain detectable through ResolveClientAPI. (2026.11.02.1423)
		- Added legacy quest-context validation and matching-only focus retirement for SoD and TBC. Native and cached supertrack candidates must represent a live quest, active task, explicit search, or RQE watch; zero remains an explicit cleared selection. Turn-in/removal resets the matching manual ID and flag, stale display/current/deferred IDs, and matching native tracking without overwriting another selected quest or a deliberate search. The changes remain entirely inside the legacy-client block, leaving Retail and Forever API behavior unchanged. (2026.11.06.1923)

	RQE_Sandbox.lua
		- Added createFlag = { "" } immediately after descriptionQuestText and before NPC metadata in PrintSandboxExportQuest, so standalone Sandbox exports produce permanent replacement metadata without changing the saved Sandbox flag or runtime guide selection. (2026.11.07.1749)
		- PrintSandboxExportQuest now uses the shared pickup-array serializer with its existing string escaping. Standalone Sandbox output preserves structured sources and emits a blank NPC/x99 placeholder for unknown givers, without changing saved Sandbox data. (2026.11.07.1920)

	RQEDatabase.lua
		- Updated several quests in Classic DB and Retail DB (2026.11.10.1915) 

	RQEFrame.lua
		- GetCurrentObjectiveIndex now resolves the quest through getQuestData instead of looking for a quest ID at the top of the sectioned database. Retail and Forever use objective indices from the same main, Sandbox, or optional-provider entry shown in the frame. (2026.11.08.1527)

	RQEMacro.lua
		- Centralized pickup source normalization and text composition for every client, carrying explicit auction = false through item deduplication. Only cached bind types 0, 2, and 3 qualify for tentative Auction House advice; BoP, quest-bound, account-bound, unknown binding types, uncached items, and unknown IDs do not. Positive auction flags cannot force eligibility. Item-only pickup wording tells players to click the item, while mixed sources keep their existing pickup, hostile-NPC, and item-use actions with the suffix attached only to each eligible item. (2026.11.02.1508)
		- Added one pickup-item macro builder used by both step-0 generation and Magic Button recognition. Known eligible items receive an inventory-guarded SearchPreparePurchaseConfirmAH call with quantity 1 followed by /use item:ID; other known items receive /use item:ID only. Unknown IDs keep name-based use and the existing client-specific generic icon. Numeric item tooltips and the Use Item debug label recognize both generated variants without replacing authored quest-step macros. (2026.11.02.1508)
		- Added a shared, deduplicated item-data loader using the existing client API bridge and item-info/data-load events. Completed loads refresh direction text, SeparateFocusFrame, and the step-0 macro only for the still-selected pickup and the same database entry. Loads received in combat wait for combat to end and revalidate the quest and preview step before rebuilding through the normal macro setter; completed or failed requests release their event listeners. (2026.11.02.1508)
		- Refined only pickup arrays containing an item: friendly NPC/object entries offer pickup or item interaction, while hostile NPC/item entries form a Kill the NPC at the location, loot and interact with the item sequence rather than independent alternatives. Known source IDs retain their viewer/item tags and x99 remains a plain name. When the primary location resolves only to a continent, item-containing guidance uses a listed zone map when available; binding-aware AH suffixes still apply per item. NPC/object-only direction wording and target macro behavior are preserved. (2026.11.02.1524)
		- GetQuestPickupItemText now picks the Auction House suffix by client: RQE.IsRetail selects "may be available from Auction House", while the pre-Cataclysm clients keep "may be purchasable from Auction House". Added a noAuctionAdvice parameter, passed through GetQuestPickupSourceText, that returns the item text without any suffix; eligibility is still evaluated on that path so uncached item data continues to be requested for later refreshes. (2026.11.02.1550)
		- GetSearchedQuestPickupText now builds a suffix-free item text for the hostile kill-and-loot sentence and the kill-and-loot alternative in mixed lists, so "Kill the NPC at location, loot and interact with the item" never carries the Auction House hint. Item-only and friendly NPC/object-plus-item wording still attach the hint to each eligible item. (2026.11.02.1550)
		- Added PrintQuestPickupSources as the common export formatter for all four clients and Contribution. It reads structured sources before legacy NPC names and /tar lines, preserves numeric IDs, named object IDs, hostile NPCs and item auction flags, escapes names, and emits exactly one blank NPC/x99 row when no source is known; only intermediate array rows receive trailing commas, and printing never changes source data. (2026.11.07.1920)
		- Updated non-Retail pickup macros to normalize structured npcs and legacy npc entries after the existing item-first selection. NPC alternatives retain targeting and hostility-aware markers with the Classic tooltip item, unknown IDs remain usable by name, and object-only or missing-source pickups clear the previous action instead of retaining an unrelated macro. (2026.11.09.1309)
		- Extended searched-preview macro ownership checks and searched-quest tooltip lookup to Classic and TBC. Deferred pickup generation rechecks the active quest and step zero, and stale normal-step writes cannot overwrite the selected preview; existing item/Auction House behavior and Retail-only hostile tooltip headings remain unchanged. (2026.11.09.1309)

	RQEMinimap.lua
		- Replaced Retail-only mouse-method selection with capability detection: shown frames use IsMouseOver when available and resolve the legacy MouseIsOver API only as a fallback. Main-menu updates and both delayed leave handlers now share that detection and protect the launcher, main menu, and submenu regions, preventing Forever's modern API profile from triggering the outside-pointer dismissal path while retaining legacy-client support. Opening or explicitly hiding the menu resets its outside timer. (2026.11.05.2027)
		- Cancelled pending LDB hover timers on manual launcher clicks and made hover callbacks open only closed menus, clearing their completed timer handles. A right-clicked menu and a menu revisited by hovering can no longer be toggled closed by the three-second hover action; ordinary right-click toggling and dismissal after leaving the related regions remain available. (2026.11.05.2027)

	WPUtil.lua
		- Extended the existing searched-preview ownership guards to Classic and TBC for ordinary hotspot installation, route-header selection, ordered-route synchronization, and route polling. Step distance now reads the selected search waypoint record and updates while stationary, preventing the previous supertracked quest's route or distance from appearing beside searched pickup guidance. (2026.11.09.1309)


12.1.5.2 (2026.11.01)

	**HIGHLIGHTS**
		- World quests already shown in the Quest Tracker now update their objectives, progress bar, distance, and time left during combat, instead of waiting until combat ends.
		- A world quest completed during combat now disappears from the Quest Tracker right away instead of lingering with its objectives reset to 0 until combat ends.
		- Your tracked quests and focused quest are now saved every time the Quest Tracker or the main RQE frame updates, so a reload or relog restores the latest selection.
		- On Retail and Classic Forever, after combat ends, the RQE Macro now matches the RQE Quest Helper: a quest finished during combat no longer leaves its macro behind when the frame is empty.
		- World Quest Tracker redraws are no longer lost when combat restarts immediately after ending.
		- World quest percentage progress stays visible as objective types change during combat, without obsolete bars or cached bars overlapping the following row.
		- The RQE Macro now clears when the current quest step has no macro, while dungeon and raid behavior stays unchanged.
		- World quests first tracked during combat now appear in the Quest Tracker and continue updating during the fight.
		- Untracking or completing world quests during combat now removes their rows, closes gaps, and updates the World Quests count without waiting for combat to end.
		- Quest Helper updates resume normally after landing from a flight, even when the last recorded mount status still says Taxi.
		- Automatically skipped quests now keep their replacement quest focused and its macro intact.
		- World quest objectives that grow or wrap during combat now keep the following tracker sections and scroll range aligned.
		- Selecting a quest without RQE database guidance during combat now clears the previous quest's macro after combat ends.
		- Reloading during a flight now preserves flight-master cleanup on landing; stale saved flight-master pins are also removed when logging in on the ground.
		- The closest-flight-master waypoint now clears immediately on PLAYER_CONTROL_LOST, while RQE quest waypoints and regular TomTom /way pins remain intact.
		- The Contribution menu's multi-window turn-in macro fills the current NPC and supertracked quest ID while keeping placeholders when either is unavailable.
		- A new quest automation setting makes the Contribution turn-in macro complete the supertracked quest when no reward choice is needed, while leaving multiple-choice and paid turn-ins for the player.
		- The Contribution turn-in macro now copies the targeted NPC's full name, including names with quotes.
		- An optional Auto-Accept Quests setting accepts offered quests as soon as their detail view opens on Retail, TBC Anniversary, Season of Discovery, and Classic Forever, including QUEST_DETAIL events with a zero or missing item payload.
		- Quest progress now starts the optional automatic turn-in, while the Contribution companion can keep quests missing from RQEDatabase manual for its designated contributor account.
		- Automatic turn-in from a quest progress window now uses that displayed quest, even when a different quest is supertracked; Contribution macros keep their supertracked quest behavior.
		- Retail now focuses newly accepted quests, including active bonus objectives and tasks, when no quest is focused, while preserving existing focus and manual selections.
		- Retail movement tracking now takes priority, includes watched world quests but excludes tasks/bonus objectives, and applies campaign preferences only at the matching level and on the current objective map. Campaign options hide when movement tracking is off and retain their saved checkmarks.

	Buttons.lua
		- Added an explicit immediate-only mode to ClearButtonPressed that finishes macro cleanup before returning and skips delayed frame, focus, and macro clears. Automatic blacklist handoffs use it so queued clears cannot erase the replacement or a newer manual selection; ordinary Clear button calls retain their existing retries. (2026.10.31.1306)
		- Confirmed Clear-button actions now cancel pending Retail accept/watch selection even when the helper is already empty and no native supertracking setter runs. Cancellation happens after ordered-route confirmation, so an accepted quest cannot refill a window the player just cleared. (2026.11.01.1848)

	Client_Classic/Config.lua
		- Added Auto-Complete when No Reward Choices to both the AddOn Settings schema and the standalone configuration window for Classic clients, with guidance about manual reward choices and paid turn-ins. (2026.11.01.1328)
		- Added an Auto-Accept Quests toggle to Classic AddOn Settings and the standalone configuration window, with help text describing the QUEST_DETAIL trigger and optional item payload. (2026.11.01.1439)

	Client_Classic/Core.lua
		- UpdateFrame() now calls RQE:SaveSuperTrackedQuestToCharacter() as its first statement, before any early return, so every call saves the character's supertracked or searched quest. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)
		- CreateMacroForCurrentStep now distinguishes unavailable step data from a known step with neither macro nor macroArray. Known steps without macro content use ClearMacroContentByName and refresh MagicButton visibility, preventing the previous step's macro from remaining active. An explicit party/raid guard preserves instance behavior and combat queues; missing quest/step data still returns without clearing. Existing macro functions retain combat deferral, and the replaced return remains commented out. (2026.10.31.1213)
		- CheckSuperTrackedQuestAndStep now uses immediate-only ClearButtonPressed before choosing its replacement, preventing the previous quest's delayed cleanup from removing the new focus and macro while preserving the captured original quest re-watch. (2026.10.31.1306)
		- Defaulted the new quest turn-in automation setting to off for Classic and Classic Forever profiles, so existing players must opt in. (2026.11.01.1328)
		- Defaulted quest-detail auto-accept to off for Season of Discovery and Classic Forever profiles, preserving manual acceptance until enabled. (2026.11.01.1439)

	Client_Classic/EventManager.lua
		- Changed the quest-status refresh gate to query UnitOnTaxi directly, so a stale PlayerMountStatus value cannot suppress main-frame updates after landing. (2026.10.31.1306)
		- Restored taxi-flight state when entering the world and reconciled saved flight-master waypoints on initial loading and TomTom availability. Ground cleanup removes only stale flight-master ownership, and deferred cleanup preserves a newly chosen manual waypoint; a reload during flight still releases the saved pin after landing. (2026.10.31.1306)
		- handlePlayerControlLost now calls the existing ReleaseManualFlightMasterWaypoint helper immediately when the event fires, before the delayed taxi-state check. Cleanup targets the hidden RQE_FlightMaster ownership tag instead of the visible waypoint name, preserving RQE-tagged quest and ordinary TomTom waypoints. Existing taxi bookkeeping and landing/login recovery remain available. (2026.10.31.1333)
		- handleQuestDetail now invokes the shared auto-accept function after its existing quest diagnostics, regardless of whether QUEST_DETAIL supplied a zero or nil item payload; removed the early debug-level return so the enabled action runs in every mode. (2026.11.01.1439)
		- Registered QUEST_PROGRESS with RQE.handleQuestProgress and used that handler to call RQE.API.AutoComplete, so the enabled no-choice turn-in can advance from the quest progress window on Classic clients. (2026.11.01.1510)
		- Passed the displayed-quest mode from Classic QUEST_PROGRESS to AutoComplete, so the open quest can turn in without changing the player's supertracked quest. (2026.11.01.1524)

	Client_Classic/QuestingModule.lua
		- UpdateRQEQuestFrame() now calls RQE:SaveTrackedQuestsToCharacter() as its first statement, so every tracker update, whatever triggered it, saves the character's tracked quests and SC/ZQ tracker mode. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)

	Client_TBC/Config.lua
		- Added Auto-Complete when No Reward Choices to the TBC AddOn Settings schema and standalone configuration window, keeping the saved setting available in both interfaces. (2026.11.01.1328)
		- Added an Auto-Accept Quests toggle to TBC AddOn Settings and the standalone configuration window, with help text explaining event-driven quest acceptance. (2026.11.01.1439)

	Client_TBC/Core.lua
		- UpdateFrame() now calls RQE:SaveSuperTrackedQuestToCharacter() as its first statement, before any early return, so every call saves the character's supertracked or searched quest. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)
		- CreateMacroForCurrentStep now distinguishes unavailable step data from a known step with neither macro nor macroArray. Known steps without macro content use ClearMacroContentByName and refresh MagicButton visibility, preventing the previous step's macro from remaining active. An explicit party/raid guard preserves instance behavior and combat queues; missing quest/step data still returns without clearing. Existing macro functions retain combat deferral, and the replaced return remains commented out. (2026.10.31.1213)
		- CheckSuperTrackedQuestAndStep now uses immediate-only ClearButtonPressed before choosing its replacement, preventing the previous quest's delayed cleanup from removing the new focus and macro while preserving the captured original quest re-watch. (2026.10.31.1306)
		- Defaulted the TBC quest turn-in automation setting to off, preserving manual turn-in behavior until the player enables it. (2026.11.01.1328)
		- Defaulted TBC quest-detail auto-accept to off, so existing profiles keep manual acceptance until players opt in. (2026.11.01.1439)

	Client_TBC/EventManager.lua
		- Changed the quest-status refresh gate to query UnitOnTaxi directly, so a stale PlayerMountStatus value cannot suppress main-frame updates after landing. (2026.10.31.1306)
		- Restored taxi-flight state when entering the world and reconciled saved flight-master waypoints on initial loading and TomTom availability. Ground cleanup removes only stale flight-master ownership, and deferred cleanup preserves a newly chosen manual waypoint; a reload during flight still releases the saved pin after landing. (2026.10.31.1306)
		- handlePlayerControlLost now calls the existing ReleaseManualFlightMasterWaypoint helper immediately when the event fires, before the delayed taxi-state check. Cleanup targets the hidden RQE_FlightMaster ownership tag instead of the visible waypoint name, preserving RQE-tagged quest and ordinary TomTom waypoints. Existing taxi bookkeeping and landing/login recovery remain available. (2026.10.31.1333)
		- handleQuestDetail now calls the shared quest-detail auto-accept function after collecting quest diagnostics, ignoring the optional event payload; removed its early debug-level return so the opt-in action is available in every mode. (2026.11.01.1439)
		- Registered QUEST_PROGRESS with RQE.handleQuestProgress and used that handler to call RQE.API.AutoComplete, so the enabled no-choice turn-in can advance from the quest progress window on TBC Anniversary. (2026.11.01.1510)
		- Passed the displayed-quest mode from TBC QUEST_PROGRESS to AutoComplete, so the open quest can turn in without changing the player's supertracked quest. (2026.11.01.1524)

	Client_TBC/QuestingModule.lua
		- UpdateRQEQuestFrame() now calls RQE:SaveTrackedQuestsToCharacter() as its first statement, so every tracker update, whatever triggered it, saves the character's tracked quests and SC/ZQ tracker mode. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)

	Config.lua
		- Added the turn-in automation checkbox to Retail AddOn Settings and the standalone configuration window; its help text explains reward-choice, payment, and macro-copy behavior. (2026.11.01.1328)
		- Added Auto-Accept Quests to Retail AddOn Settings and the standalone configuration window, with help text that identifies QUEST_DETAIL as the trigger. (2026.11.01.1439)
		- Made Retail campaign-option visibility depend on Nearest quest while moving in the shared AceConfig schema used by Blizzard AddOn Settings and the standalone themed window. Hiding either option leaves its saved profile value untouched; movement changes notify RQE_Main to redraw both views and refresh movement monitoring immediately. Updated Retail help text for mode precedence, eligible quest types, level checks, and exact-map campaign priority; the legacy standalone entry point now uses the shared schema on Retail, while non-Retail visibility and widgets retain their behavior. (2026.11.01.1921)

	ConfigTheme.lua
		- Placed the turn-in automation checkbox in the shared Quest Automation settings group, so the themed AddOn Settings layout shows it with related options on every client. (2026.11.01.1328)
		- Placed Auto-Accept Quests beside the turn-in automation option in the shared themed Quest Automation group on all clients. (2026.11.01.1439)

	Core.lua
		- UpdateFrame() now calls RQE:SaveSuperTrackedQuestToCharacter() as its first statement, before any early return, so every call saves the character's supertracked or searched quest. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)
		- CreateMacroForCurrentStep now distinguishes unavailable step data from a known step with neither macro nor macroArray. Known steps without macro content use ClearMacroContentByName and refresh MagicButton visibility, preventing the previous step's macro from remaining active. An explicit party/raid guard preserves instance behavior and combat queues; missing quest/step data still returns without clearing. Existing macro functions retain combat deferral, and the replaced return remains commented out. (2026.10.31.1213)
		- CheckSuperTrackedQuestAndStep now uses immediate-only ClearButtonPressed before choosing its replacement, preventing the previous quest's delayed cleanup from removing the new focus and macro while preserving the captured original quest re-watch. (2026.10.31.1306)
		- Defaulted Retail's new turn-in automation profile option to off, requiring an explicit player choice before automated completion. (2026.11.01.1328)
		- Defaulted Retail quest-detail auto-accept to off, keeping manual acceptance until the setting is enabled. (2026.11.01.1439)
		- Retail nearest, first-in-zone, and forced-selection routines now yield while an accept/watch batch owns empty focus. Movement-swap and forced reapply callbacks compare the focus revision captured when scheduled, preventing an older callback from replacing a subsequently accepted quest or manual selection. (2026.11.01.1848)
		- Marked forced watch removal/restoration as internal work so its membership events do not enqueue a competing Retail watch-list fallback. Original watches are still restored, and the superTrackedQuestID CVar is written only after the guarded Retail setter succeeds, preventing that secondary write from bypassing deferred-selection safeguards. (2026.11.01.1848)
		- Added a Retail-only nearest selector that compares watched quest objective distances in yards using the existing per-quest tracker distance resolver. Movement includes ordinary, daily, meta, campaign and world watches, with world classification checked before excluding non-world task, bonus and threat objectives. With the applicable maximum-level or below-cap preference enabled, the nearest campaign having an eligible current-step coordinate on the exact player map wins; otherwise selection uses the nearest eligible quest without type bias. Campaign preferences have no effect with movement disabled and cannot independently enable empty-focus selection. (2026.11.01.1921)
		- Added a half-second Retail movement monitor independent of coordinate display and waypoint automation, with timer identity and focus-revision checks to discard stale ticks after manual input. Retail movement selection updates focus directly without clearing user waypoints, simulating a row click, or removing/restoring quest watches. Existing combat, taxi, map, instance/scenario, numbered-route and searched-preview safeguards remain; non-Retail selectors retain their prior paths. (2026.11.01.1921)

	EventManager.lua
		- handlePlayerRegenEnabled() now calls RQEMacro:SyncMacroWithFrameAfterCombat() 0.6 seconds after combat ends, after the deferred combat supertrack has applied. Macro edits made during combat were queued but never replayed on Retail or Forever, so a quest completed in combat could leave its macro behind while the RQEFrame was empty. (2026.10.31.0026)
		- Replaced the RQEMacro:SyncMacroWithFrameAfterCombat() call with existing functions inline. 0.6 seconds after combat ends, handlePlayerRegenEnabled() empties RQEMacro's pendingMacroSets, pendingMacroOperations, and pendingMacroClears queues. It then calls RQEMacro:ClearMacroContentByName("RQE Macro") when the RQEFrame is empty (no DisplayedQuestID and no searched preview). Otherwise it sets RQE.isCheckingMacroContents, calls RQEMacro:CreateMacroForCurrentStep(), and clears the flag 0.3 seconds later, matching the existing post-combat macro pattern. The previous call remains commented out. (2026.10.31.0032)
		- Moved the RunUpdateRQEWorldQuestFrame reset immediately before UpdateRQEWorldQuestFrame inside handlePlayerRegenEnabled's existing 0.2-second callback. A redraw blocked by renewed combat can now reassert its pending flag and retry at the next combat exit without requiring another quest-progress event; the previous order remains commented out. (2026.10.31.1200)
		- Changed the quest-status refresh gate to query the live client UnitOnTaxi API, so a stale PlayerMountStatus value cannot suppress main-frame updates after landing. (2026.10.31.1306)
		- Restored taxi-flight state when entering the world and reconciled saved flight-master waypoints on initial loading and TomTom availability. Ground cleanup removes only stale flight-master ownership, and deferred cleanup preserves a newly chosen manual waypoint; a reload during flight still releases the saved pin after landing. (2026.10.31.1306)
		- Post-combat macro reconciliation now remembers an explicitly queued RQE Macro clear and applies it when the current supertracked quest has no effective database entry or active focus, preventing the previous quest's command from surviving. Searched previews and known-step rebuilding take precedence over stale clears; missing data without a queued clear, renewed-combat deferral, and the existing instance clear guard retain their prior behavior. (2026.10.31.1306)
		- handlePlayerControlLost now calls the existing ReleaseManualFlightMasterWaypoint helper immediately when the event fires, before the delayed taxi-state check. Cleanup targets the hidden RQE_FlightMaster ownership tag instead of the visible waypoint name, preserving RQE-tagged quest and ordinary TomTom waypoints. Existing taxi bookkeeping and landing/login recovery remain available. (2026.10.31.1333)
		- handleQuestDetail now calls the shared auto-accept function after its existing quest diagnostics, independent of the optional QUEST_DETAIL payload; removed its early debug-level return so the opt-in behavior runs in every mode. (2026.11.01.1439)
		- Registered QUEST_PROGRESS with RQE.handleQuestProgress and used that handler to call RQE.API.AutoComplete, so the enabled no-choice turn-in can advance from the quest progress window on Retail. (2026.11.01.1510)
		- Passed the displayed-quest mode from Retail QUEST_PROGRESS to AutoComplete, so the open quest can turn in without changing the player's supertracked quest. (2026.11.01.1524)
		- Added Retail-only QueueUnfocusedQuestSelection and ProcessUnfocusedQuestSelection to combine acceptance and watch-list events into one selection. Accepted IDs are deduplicated in arrival order; the first still-eligible acceptance wins once, with nearest/watched fallback used only when no acceptance joined the batch. Selection uses live focus and quest membership rather than helper text, button visibility, or the broken simulated tracker-row click. (2026.11.01.1848)
		- Included regular and meta quests plus active bonus, threat, and task objectives. Area objectives must remain incomplete and in the player's current objective area, and may qualify without a standard quest-log row; world-quest acquisition is excluded. Every attempt rechecks the Choose-a-quest setting, instance/scenario restrictions, existing focus, and searched previews. A 1.5-second settle delay, half-second retries, short data-readiness grace, and 30-second expiry avoid stale requests after combat, map interaction, abandonment, or leaving an objective area. (2026.11.01.1848)
		- Retail watch additions now reserve their selection before the UnitQuestLogChangedFired gate and join the acceptance batch instead of immediately focusing an older nearby quest. Retail QUEST_ACCEPTED no longer runs the movement-swap pass or blank-helper click fallback; non-Retail root-file behavior is retained behind client checks. (2026.11.01.1848)
		- Added secure observation of native quest selection and ClearAllSuperTracked calls plus client-driven focus-change cancellation. Same-quest reselection and explicit clearing invalidate pending requests without relying on the temporary ManualSuperTrack flag. Deferred Retail automatic map/combat requests retain their originating focus ID and revision, so old queued work cannot replay over a newer choice; acceptance retries stay out of those generic queues and RQE user-waypoint pins do not count as quest focus. (2026.11.01.1848)
		- Retail accept/watch batches now honor movement mode before newly accepted quest order, including when Choose a quest when none is focused is disabled. Movement batches use the shared nearest/campaign selector and permit world-watch candidates; with movement off, acceptance retains FIFO selection of ordinary/meta quests and active bonus/tasks. Existing focus, manual cancellation, bounded combat/map retries, live eligibility and instance/scenario checks remain, and movement batches also wait while on a taxi. (2026.11.01.1921)
		- Connected Retail movement start/stop events to the independent selection monitor. Deferred automatic map/combat selections now retain the four originating tracking preferences and reject replay after any of them changes or both main modes are disabled, preventing obsolete settings from selecting a stale candidate. These changes are guarded by IsRetail so shared-root Classic behavior is unchanged. (2026.11.01.1921)

	QuestingModule.lua
		- Added RQE:RefreshShownWorldQuestRowsInCombat(). It rewrites the objective text (through BuildTrackerObjectiveDisplay, the same text ApplyTrackerObjectiveDisplay uses), an existing progress bar's value and percentage, the distance, and the time left on World Quest rows that are already shown. It creates no rows, re-sorts nothing, and moves no anchors, so it is safe during combat lockdown. Previously these rows kept their pre-combat progress until combat ended. (2026.10.30.2356)
		- UpdateRQEWorldQuestFrame() still defers the full render during combat through RunUpdateRQEWorldQuestFrame, but now queues one RQE:RefreshShownWorldQuestRowsInCombat() call 0.2 seconds later. The WorldQuestCombatRefreshQueued flag collapses the several requests one kill produces into one refresh. The previous combat early-return remains commented out. (2026.10.30.2356)
		- Stored each World Quest row's FormatTimeLeft function as row.RQEFormatTimeLeft, so the combat refresh formats time left exactly as the full render does. (2026.10.30.2356)
		- RQE:RefreshShownWorldQuestRowsInCombat() now walks the shown WQButton rows instead of the world quest watch list. A row whose quest is no longer watched or is flagged completed (C_QuestLog.IsQuestFlaggedCompleted) is hidden together with its section-parented progress bar, so a world quest finished mid-combat no longer lingers until combat ends. Objectives are rewritten only while the quest has a quest log index, because a world quest leaves the log as it completes and its objectives then read as 0 fulfilled; this stops the reset-to-0 display. The previous watch-list loop remains commented out. (2026.10.31.0004)
		- UpdateRQEQuestFrame() now calls RQE:SaveTrackedQuestsToCharacter() as its first statement, so every tracker update, whatever triggered it, saves the character's watched quests and their step indexes. The save function's PendingTrackerStateRestore guard still blocks saving before login restoration finishes. (2026.10.31.0009)
		- Recorded each world quest row's RQELayoutProgressBar from the bottom element returned by its latest full objective render, resetting it when the layout excludes the bar. RefreshShownWorldQuestRowsInCombat now hides obsolete bars and updates or re-shows only a matching bar whose space remains reserved for the current row, preventing retained bars from older layouts from overlapping later rows. Completion and untracking also clear this eligibility. (2026.10.31.1200)
		- Added an optional includeProgressPercentage argument to BuildTrackerObjectiveDisplay for the combat refresh's text fallback when no eligible bar can be shown. The percentage stays on its original objective line with existing colors and the same rounding as the bar, including 0%, while other objective lines and default full-render formatting remain unchanged. Combat updates create no frames or anchors; full redraws restore normal bar presentation. (2026.10.31.1200)
		- UpdateRQEWorldQuestFrame retains the shared 0.2-second combat refresh but checks the latest watch list for missing, hidden, mismatched, or wrongly parented World Quest rows. It reuses the existing plain-frame renderer only when a tracked row needs to appear, including the first world quest in a hidden section; ordinary progress events keep the lightweight refresh. Combat membership redraws update the section count/header, exclude completed quests still lingering in the watch list, and retain the post-combat reconciliation flag. Collapsed rows use IsShown rather than IsVisible to avoid repeated rebuilds. (2026.10.31.1213)
		- Before a combat membership redraw clears rows, it preserves objective text and any currently shown, correctly owned progress bar for existing rows temporarily missing from the quest log. Those rows keep their last displayed progress instead of resetting to zero; hidden obsolete bars stay hidden and are not reserved in the new layout. New rows use the normal objective formatter and bar layout, and replaced code remains commented out. (2026.10.31.1213)
		- Extended the batched combat membership check to detect shown rows absent from the current eligible watch set and an empty-but-shown section. Additions, removals, and completed quests now share one membership redraw; removed rows and their bars are hidden, remaining rows compact, and removing the final row hides the section and reanchors following sections. A queued combat refresh that runs after combat ends retains the lightweight path, leaving the existing post-combat callback to perform the full redraw once. (2026.10.31.1217)
		- Shared World Quest layout measurement between full renders and lightweight combat refreshes. Objective growth, wrapping, and progress-bar changes update row spacing, measured section height, collapsed-section height caches, following section anchors, and scroll range as needed without rebuilding unchanged quest membership. Full membership redraws also restore section anchors when a removed World Quests section returns at the same measured height. (2026.10.31.1306)
		- Added GetCampaignStepDistanceOnMap for Retail campaign ranking. It resolves the candidate quest's own saved/live/next-incomplete step, examines that step's coordinates or coordinateHotspots only, filters completed objective-index hotspots and invalid coordinates, and measures the closest remaining point on the exact player map in yards. It never borrows another focused quest's step index, treats a continent as a map match, or promotes unrelated steps; existing tracker distance helpers and Classic behavior remain unchanged. (2026.11.01.1921)

	QuestTools.lua
		- Filled both QUESTID placeholders in the new multi-window turn-in macro from the current supertracked quest, while preserving NPCNAME and QUESTID placeholders independently when no valid target or quest is available; the flyout preview keeps the raw template placeholders. (2026.11.01.1303)
		- Shortened only the multi-window turn-in template's copied NPC target to its first word, allowing the new compact API call to produce the requested /tar Stamp form without changing other target macros. (2026.11.01.1328)
		- Removed the single-word target override from Contribution macro copies, restoring the full NPC name in both the copyable macro and its dialog title; the existing Lua string escaping preserves embedded quotation marks. (2026.11.01.1343)

	RQE.toc
		- Updated version#. (2026.10.31.0106)

	RQE_API.lua
		- Added RQE.API.AutoComplete with client-resolved gossip, quest panel, timer, and reward APIs. It selects only the supertracked quest, advances its progress and reward panels, and stops for multiple reward choices, required payment, disabled settings, or unavailable quest APIs. (2026.11.01.1328)
		- Added RQE.API.AutoAcceptQuestDetail using the client API bridge for AcceptQuest and Blizzard's auto-accept acknowledgement when available. It checks the saved option at event time and never depends on the QUEST_DETAIL item payload. (2026.11.01.1439)
		- Consulted the optional Contribution companion before quest-detail acceptance or no-choice completion, passing the offered, supertracked, and displayed quest IDs so contributor-specific missing-database quests remain manual without putting account identity rules in RQE. (2026.11.01.1510)
		- Added a displayed-quest mode to AutoComplete for QUEST_PROGRESS. It reads GetQuestID for the quest at the giver and keeps the existing setting, Contribution database check, reward-choice, and payment guards; macro calls still use the supertracked quest, while the event mode never selects another gossip quest. (2026.11.01.1524)

	RQEDatabase.lua
		- Updated several profession quests and Darkmoon Faire quests in DB (2026.11.01.2343) 

	RQEMacro.lua
		- Added RQEMacro:SyncMacroWithFrameAfterCombat(). Outside combat it discards the pendingMacroSets, pendingMacroOperations, and pendingMacroClears queues, which Retail and Forever filled during combat but never replayed, so they no longer grow or hold stale work. It then sets the RQE Macro from what the RQEFrame shows: a searched quest preview rebuilds its preview macro; an empty frame (no DisplayedQuestID) clears the macro; a displayed supertracked quest gets its current step macro, or a cleared macro when that step has none; a displayed quest that is neither supertracked nor searched goes through RQE:ShouldClearFrame(), which clears the frame and macro together when the quest no longer belongs there. (2026.10.31.0026)
		- Commented out RQEMacro:SyncMacroWithFrameAfterCombat(); EventManager.lua now does the same post-combat reconciliation with the existing ClearMacroContentByName and CreateMacroForCurrentStep functions, so RQEMacro gains no new function. (2026.10.31.0032)

	WPUtil.lua
		- ReleaseManualFlightMasterWaypoint now requires its cached TomTom UID to carry the RQE_FlightMaster tag before adding it to the removal list, matching the tag filter used for stored waypoints. TomTom may reuse a same-coordinate/same-title pin owned by the player or another addon; a cached reference alone can no longer remove that pin. Updated the helper comments for immediate PLAYER_CONTROL_LOST cleanup and retained the previous UID condition commented out. (2026.10.31.1333)


12.1.5.1 (2026.10.31)

	**HIGHLIGHTS**
		- Burning Crusade Anniversary now includes Burning Crusade quest guidance with Anniversary map and continent coordinates.
		- Retail quest tracking now offers Meta and Meta / Daily / Weekly selections, including Meta quests that use a different reset frequency.
		- Quest Tracker can now automatically keep selected quest categories tracked as quests enter or leave the log; category tracking and current-zone tracking are mutually exclusive.
		- Fixed a Retail tooltip Lua error when its size becomes protected during combat after RQE's themed tooltip artwork was cleared.
		- The RQE Macro button tooltip now shows complete long commands across wrapped lines.
		- Dugi Guides compatibility now keeps Blizzard's objective tracker and attached guide visible when RQE's Quest Tracker is hidden, even without tracked quests.
		- With Dugi compatibility enabled, showing RQE's Quest Tracker hides Blizzard's tracker and the attached Dugi guide.
		- Fixed the main RQE frame no longer updating until a reload when an automatically skipped quest step had no other quest on the map to switch to; the skipped quest is also returned to the watch list correctly.
		- Fixed Classic Forever's Quest Tracker failing to draw with a Lua error because a tracker file was not loaded.
		- Multi-step NPC gossip automation now waits for each new dialogue page before choosing the next option, so steps are no longer skipped or selected on the wrong page.
		- Reduced RQE's CPU use while moving, and stopped bonus objective, task quest, and achievement rows in the Quest Tracker from building up in memory over a long play session.
		- Reduced RQE's CPU use in groups, raids, and combat by ignoring other units' aura, spell, vehicle, and quest-log events, and made quest data lookups faster.
		- With TomTom compatibility enabled, RQE now replaces only its own TomTom arrows, so waypoints you or other addons created in TomTom are no longer deleted when RQE updates its waypoint.
		- Fixed the World Quests section showing only the first world quest while in a raid; hovering a world quest in a party now shows party members' progress instead of adding it to an unrelated tooltip.
		- Quest Tracker updates from a kill, loot, or several watch changes at once are now combined into one refresh after the last update, reducing stutter.
		- "Set Waypoint to Closest Flight Master" now keeps its arrow at the flight master until you land from the flight. Landing removes only that arrow; pressing the W button, clicking a quest, or choosing a coordinate replaces it sooner.
		- SHIFT-clicking the Remove Waypoints button now removes all waypoints, including your own TomTom waypoints and the flight master arrow; a normal click removes only RQE's quest waypoints.

	Buttons.lua
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing or replacing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)
		- Made a physical left press of the "W" button (OnMouseDown) call ReleaseManualFlightMasterWaypoint before its OnClick runs, so a manual W press replaces the nearest-flight-master arrow with the quest waypoint, while automated :Click() calls leave the flight master waypoint in place. (2026.10.30.2203)
		- Made a SHIFT-click on the Remove Waypoints (RW) button release the flight master waypoint and reset TomTom's whole waypoint profile (falling back to TomTom:ClearAllWaypoints), removing every waypoint; a plain click still removes only RQE-tagged waypoints. Changed its tooltip to "Remove RQE Waypoints (SHIFT to remove all)"; the previous tooltip remains commented out. (2026.10.30.2203)

	Client_Classic/Config.lua
		- Added a Dugi-only, default-on compatibility checkbox to the Classic configuration frame and Blizzard AddOn Settings, with immediate tracker visibility refresh when changed. (2026.10.21.1230)
		- Clarified in both Classic settings descriptions that Dugi compatibility hides Blizzard's tracker when RQE's Quest Tracker is shown. (2026.10.21.1235)

	Client_Classic/Core.lua
		- Routed manual player-continent position requests to the Contribution copy dialog while keeping quest acceptance and turn-in coordinate diagnostics on their existing path for Classic/SoD and Forever. (2026.10.20.1138)
		- Defaulted the Dugi Guides compatibility preference on for Classic profiles so its guide can remain attached when RQE's Quest Tracker is hidden. (2026.10.21.1230)
		- Preserved the Blizzard Objective Tracker during Classic Forever's post-scenario visibility update when Dugi compatibility is active and RQE's Quest Tracker is hidden. (2026.10.21.1230)
		- Used the Dugi visibility rule during tracker initialization and post-scenario updates so Classic Forever does not show both trackers when RQE's Quest Tracker is visible. (2026.10.21.1232)
		- Made CheckSuperTrackedQuestAndStep look up the replacement quest before removing the blacklisted quest's watch and leave the quest untouched when none exists, so BlacklistUnderway can no longer stay set and stop every later UpdateFrame; the 2.5-second re-watch now restores a captured quest ID instead of the shared RQE.BlackListedQuestID, which each later call overwrote. (2026.10.30.2030)
		- Kept the previous CheckSuperTrackedQuestAndStep body as commented-out code beneath its replacement so the original blacklist logic stays available for reference. (2026.10.30.2107)
		- Limited OnPlayerMoving's UpdateMapIDDisplay and UpdateStepDistance calls to once every 0.1 seconds through the RQE.MovingDisplayElapsed accumulator instead of every rendered frame, reducing per-frame database and distance work while moving; the 0.25-second waypoint and coordinate-condition checks are unchanged. (2026.10.30.2107)
		- Made ProcessNextGossipOption wait for the next GOSSIP_SHOW through selectedGossipOption.awaitingPage instead of rescheduling itself every 0.5 seconds, so a queued gossip chain advances once per new page rather than also selecting the next orderIndex on a page that has not refreshed; the single-option handler now skips an NPC whose multiple-option queue is active so one page cannot receive two selections. (2026.10.30.2107)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous call remains commented out. (2026.10.30.2139)
		- Rewrote IsManualFlightMasterWaypointProtected so the nearest-flight-master waypoint stays until the player lands: quest step changes no longer release it, a map change releases it only when the player is not on a taxi, and a missing pin is detected with TomTom:WaypointExists instead of comparing RQE._currentTomTomUID; a release calls ReleaseManualFlightMasterWaypoint. The previous function remains commented out. (2026.10.30.2203)
		- Made SetTomTomWaypointToClosestFlightMaster release any previous flight master waypoint first and pass cleardistance = 0 to Waypoints:Replace so TomTom keeps the arrow at the flight master instead of clearing it on arrival; SetActiveCoordblock now also calls ReleaseManualFlightMasterWaypoint so a manual coordinate-block click removes the flight master arrow. (2026.10.30.2203)

	Client_Classic/EventManager.lua
		- Installed RQE quest-frame visibility hooks at login and reapplied Dugi tracker visibility after combat for Classic clients. (2026.10.21.1230)
		- Cached HandleEvents' event-to-handler table in RQE.EventHandlerMap on the first event instead of rebuilding it for every event, and passed the event payload straight through instead of copying it with unpack({...}). (2026.10.30.2126)
		- Registered UNIT_AURA, UNIT_ENTERING_VEHICLE, UNIT_EXITING_VEHICLE, UNIT_INVENTORY_CHANGED, UNIT_MODEL_CHANGED, UNIT_QUEST_LOG_CHANGED, and UNIT_SPELLCAST_SUCCEEDED with RegisterUnitEvent for "player" only, so the client no longer delivers these events for targets, nameplates, party members, or raid members that the handlers ignore or should not act on. (2026.10.30.2126)
		- Changed handleQuestStatusUpdate's always-true mount condition to RQE.PlayerMountStatus ~= "Taxi", so the delayed main-frame refresh after quest log updates is skipped only while on a taxi; the previous condition remains commented out. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)
		- Replaced the direct or timed UpdateRQEQuestFrame calls in ZONE_CHANGED/ZONE_CHANGED_INDOORS, UNIT_QUEST_LOG_CHANGED, QUEST_WATCH_UPDATE, and QUEST_WATCH_LIST_CHANGED with RQE:RequestQuestTrackerRefresh(), so a burst of these events rebuilds the Quest Tracker once after the last event instead of once per event; the previous calls remain commented out. (2026.10.30.2203)
		- Replaced handleQuestStatusUpdate's per-event 0.7-second C_Timer.After with one cancellable RQE.QuestStatusUpdateTimer that restarts on each QUEST_LOG_UPDATE, so UpdateFrame runs once with the last event's quest data, at most 2 seconds after a continuous burst begins. (2026.10.30.2203)
		- Set RQE.TaxiFlightInProgress when PLAYER_CONTROL_LOST finds the player on a taxi, and made handlePlayerControlGained call ReleaseManualFlightMasterWaypoint once the player has landed, removing only the nearest-flight-master waypoint and leaving RQE-tagged quest waypoints. (2026.10.30.2203)

	Client_Classic/QuestingModule.lua
		- Showed the Blizzard Objective Tracker outside combat when Dugi compatibility is active and RQE's Quest Tracker is hidden; checked the protected legacy frame on the existing timer without hooking its scripts, including when only virtual quests or no quests are tracked. (2026.10.21.1230)
		- Made Dugi mode hide Blizzard's tracker when RQE's Quest Tracker is shown, with the legacy timer enforcing both sides of the visibility rule outside combat. (2026.10.21.1232)
		- Hid Dugi's separate objective backdrop when RQE's Quest Tracker is shown so the attached guide artwork does not remain on screen after Blizzard's tracker hides. (2026.10.21.1236)
		- Used the shared backdrop synchronizer to restore Dugi's prior objective border when RQE's Quest Tracker hides again. (2026.10.21.1237)
		- Reused bonus objective rows (RQE.BonusQuestRowPool), task quest rows (RQE.TaskQuestRowPool), and achievement header and criteria font strings (RQE.AchievementHeaderPool, RQE.AchievementCriteriaPool) by position instead of creating new widgets on every tracker update; the clear functions now hide and unanchor rows without detaching them, so frames no longer accumulate for the rest of the session. (2026.10.30.2107)
		- Moved the world quest party-progress block into the WQuestLevelAndName OnEnter tooltip handler behind an IsInGroup and not IsInRaid check; it previously ran during UpdateRQEWorldQuestFrame's render, writing party lines into whatever tooltip was open and, in a raid, aborting the render after the first world quest. The previous block remains commented out. (2026.10.30.2139)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous call remains commented out. (2026.10.30.2139)
		- Made the physical quest-row press call ReleaseManualFlightMasterWaypoint, so choosing a quest removes a nearest-flight-master arrow that quest waypoint clears no longer remove. (2026.10.30.2203)

	Client_Classic/RQEFrame.lua
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)

	Client_Classic/WaypointManager.lua
		- Made CreateWaypoint call RQE:ClearRQETomTomWaypoints() before adding its TomTom waypoint and tag it from = "RQE", so a coordinate hotspot switch replaces the previous RQE arrow instead of leaving it, and later clears can find RQE's waypoints without changing the title shown under the arrow. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous calls remain commented out. (2026.10.30.2139)

	Client_TBC/Config.lua
		- Added a Dugi-only, default-on compatibility checkbox to the TBC configuration frame and Blizzard AddOn Settings, with immediate tracker visibility refresh when changed. (2026.10.21.1230)
		- Clarified in both TBC settings descriptions that Dugi compatibility hides Blizzard's tracker when RQE's Quest Tracker is shown. (2026.10.21.1235)

	Client_TBC/Core.lua
		- Routed manual player-continent position requests to the Contribution copy dialog while keeping quest acceptance and turn-in coordinate diagnostics on their existing path for TBC Anniversary. (2026.10.20.1138)
		- Defaulted the Dugi Guides compatibility preference on for TBC profiles so its guide can remain attached when RQE's Quest Tracker is hidden. (2026.10.21.1230)
		- Kept the post-scenario tracker handoff consistent with Dugi compatibility whenever Blizzard tracker management is available on the client. (2026.10.21.1230)
		- Applied the Dugi visibility rule during tracker initialization and post-scenario updates so TBC uses one tracker at a time when Blizzard frame management is available. (2026.10.21.1232)
		- Made CheckSuperTrackedQuestAndStep look up the replacement quest before removing the blacklisted quest's watch and leave the quest untouched when none exists, so BlacklistUnderway can no longer stay set and stop every later UpdateFrame; the 2.5-second re-watch now restores a captured quest ID instead of the shared RQE.BlackListedQuestID, which each later call overwrote. (2026.10.30.2030)
		- Kept the previous CheckSuperTrackedQuestAndStep body as commented-out code beneath its replacement so the original blacklist logic stays available for reference. (2026.10.30.2107)
		- Limited OnPlayerMoving's UpdateMapIDDisplay and UpdateStepDistance calls to once every 0.1 seconds through the RQE.MovingDisplayElapsed accumulator instead of every rendered frame, reducing per-frame database and distance work while moving; the 0.25-second waypoint and coordinate-condition checks are unchanged. (2026.10.30.2107)
		- Made ProcessNextGossipOption wait for the next GOSSIP_SHOW through selectedGossipOption.awaitingPage instead of rescheduling itself every 0.5 seconds, so a queued gossip chain advances once per new page rather than also selecting the next orderIndex on a page that has not refreshed; the single-option handler now skips an NPC whose multiple-option queue is active so one page cannot receive two selections. (2026.10.30.2107)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous call remains commented out. (2026.10.30.2139)
		- Rewrote IsManualFlightMasterWaypointProtected so the nearest-flight-master waypoint stays until the player lands: quest step changes no longer release it, a map change releases it only when the player is not on a taxi, and a missing pin is detected with TomTom:WaypointExists instead of comparing RQE._currentTomTomUID; a release calls ReleaseManualFlightMasterWaypoint. The previous function remains commented out. (2026.10.30.2203)
		- Made SetTomTomWaypointToClosestFlightMaster release any previous flight master waypoint first and pass cleardistance = 0 to Waypoints:Replace so TomTom keeps the arrow at the flight master instead of clearing it on arrival; SetActiveCoordblock now also calls ReleaseManualFlightMasterWaypoint so a manual coordinate-block click removes the flight master arrow. (2026.10.30.2203)

	Client_TBC/EventManager.lua
		- Installed RQE quest-frame visibility hooks at login and reapplied Dugi tracker visibility after combat for TBC Anniversary. (2026.10.21.1230)
		- Cached HandleEvents' event-to-handler table in RQE.EventHandlerMap on the first event instead of rebuilding it for every event, and passed the event payload straight through instead of copying it with unpack({...}). (2026.10.30.2126)
		- Registered UNIT_AURA, UNIT_ENTERING_VEHICLE, UNIT_EXITING_VEHICLE, UNIT_INVENTORY_CHANGED, UNIT_MODEL_CHANGED, UNIT_QUEST_LOG_CHANGED, and UNIT_SPELLCAST_SUCCEEDED with RegisterUnitEvent for "player" only, so the client no longer delivers these events for targets, nameplates, party members, or raid members that the handlers ignore or should not act on. (2026.10.30.2126)
		- Changed handleQuestStatusUpdate's always-true mount condition to RQE.PlayerMountStatus ~= "Taxi", so the delayed main-frame refresh after quest log updates is skipped only while on a taxi; the previous condition remains commented out. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)
		- Replaced the direct or timed UpdateRQEQuestFrame calls in ZONE_CHANGED/ZONE_CHANGED_INDOORS, UNIT_QUEST_LOG_CHANGED, QUEST_WATCH_UPDATE, and QUEST_WATCH_LIST_CHANGED with RQE:RequestQuestTrackerRefresh(), so a burst of these events rebuilds the Quest Tracker once after the last event instead of once per event; the previous calls remain commented out. (2026.10.30.2203)
		- Replaced handleQuestStatusUpdate's per-event 0.7-second C_Timer.After with one cancellable RQE.QuestStatusUpdateTimer that restarts on each QUEST_LOG_UPDATE, so UpdateFrame runs once with the last event's quest data, at most 2 seconds after a continuous burst begins. (2026.10.30.2203)
		- Set RQE.TaxiFlightInProgress when PLAYER_CONTROL_LOST finds the player on a taxi, and made handlePlayerControlGained call ReleaseManualFlightMasterWaypoint once the player has landed, removing only the nearest-flight-master waypoint and leaving RQE-tagged quest waypoints. (2026.10.30.2203)

	Client_TBC/QuestingModule.lua
		- Showed the Blizzard Objective Tracker outside combat when Dugi compatibility is active and RQE's Quest Tracker is hidden; checked the protected legacy frame on the existing timer without hooking its scripts, including when only virtual quests or no quests are tracked. (2026.10.21.1230)
		- Made Dugi mode hide Blizzard's tracker when RQE's Quest Tracker is shown, with the legacy timer enforcing both sides of the visibility rule outside combat. (2026.10.21.1232)
		- Hid Dugi's separate objective backdrop when RQE's Quest Tracker is shown so the attached guide artwork does not remain on screen after Blizzard's tracker hides. (2026.10.21.1236)
		- Used the shared backdrop synchronizer to restore Dugi's prior objective border when RQE's Quest Tracker hides again. (2026.10.21.1237)
		- Reused bonus objective rows (RQE.BonusQuestRowPool), task quest rows (RQE.TaskQuestRowPool), and achievement header and criteria font strings (RQE.AchievementHeaderPool, RQE.AchievementCriteriaPool) by position instead of creating new widgets on every tracker update; the clear functions now hide and unanchor rows without detaching them, so frames no longer accumulate for the rest of the session. (2026.10.30.2107)
		- Moved the world quest party-progress block into the WQuestLevelAndName OnEnter tooltip handler behind an IsInGroup and not IsInRaid check; it previously ran during UpdateRQEWorldQuestFrame's render, writing party lines into whatever tooltip was open and, in a raid, aborting the render after the first world quest. The previous block remains commented out. (2026.10.30.2139)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous call remains commented out. (2026.10.30.2139)
		- Made the physical quest-row press call ReleaseManualFlightMasterWaypoint, so choosing a quest removes a nearest-flight-master arrow that quest waypoint clears no longer remove. (2026.10.30.2203)

	Client_TBC/RQEFrame.lua
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)

	Client_TBC/WaypointManager.lua
		- Made CreateWaypoint call RQE:ClearRQETomTomWaypoints() before adding its TomTom waypoint and tag it from = "RQE", so a coordinate hotspot switch replaces the previous RQE arrow instead of leaving it, and later clears can find RQE's waypoints without changing the title shown under the arrow. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous calls remain commented out. (2026.10.30.2139)

	Config.lua
		- Routed both Retail Auto Track Zone Quests settings controls through the shared zone setter so toggling that mode clears automatic category choices. (2026.10.16.1105)
		- Added a Dugi-only, default-on compatibility checkbox to Retail's configuration frame and Blizzard AddOn Settings, applying visibility changes immediately. (2026.10.21.1230)
		- Clarified in both Retail settings descriptions that Dugi compatibility hides Blizzard's tracker when RQE's Quest Tracker is shown. (2026.10.21.1235)

	ConfigTheme.lua
		- Placed the conditional Dugi Guides compatibility option alongside Blizzard tracker behavior in the themed Retail AddOn Settings page. (2026.10.21.1230)

	Core.lua
		- Routed the Retail legacy filter dropdown's zone toggle through the shared zone setter so it follows the same mutually exclusive category behavior. (2026.10.16.1105)
		- Routed manual player-continent position requests to the Contribution copy dialog while preserving quest acceptance and turn-in coordinate diagnostics on Retail. (2026.10.20.1138)
		- Defaulted Dugi compatibility on and routed scenario tracker handoffs through the shared visibility rule so a hidden RQE Quest Tracker does not hide Dugi's parent tracker. (2026.10.21.1230)
		- Made CheckSuperTrackedQuestAndStep look up the replacement quest before removing the blacklisted quest's watch and leave the quest untouched when none exists, so BlacklistUnderway can no longer stay set and stop every later UpdateFrame; the 2.5-second re-watch now restores a captured quest ID instead of the shared RQE.BlackListedQuestID, which each later call overwrote. (2026.10.30.2030)
		- Kept the previous CheckSuperTrackedQuestAndStep body as commented-out code beneath its replacement so the original blacklist logic stays available for reference. (2026.10.30.2107)
		- Limited OnPlayerMoving's UpdateMapIDDisplay, UpdateStepDistance, and RefreshTrackedQuestDistances calls to once every 0.1 seconds through the RQE.MovingDisplayElapsed accumulator instead of every rendered frame, reducing per-frame database and distance work while moving; the 0.25-second waypoint and coordinate-condition checks are unchanged. (2026.10.30.2107)
		- Made ProcessNextGossipOption wait for the next GOSSIP_SHOW through selectedGossipOption.awaitingPage instead of rescheduling itself every 0.5 seconds, so a queued gossip chain advances once per new page rather than also selecting the next orderIndex on a page that has not refreshed; the single-option handler now skips an NPC whose multiple-option queue is active so one page cannot receive two selections. (2026.10.30.2107)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous call remains commented out. (2026.10.30.2139)
		- Rewrote IsManualFlightMasterWaypointProtected so the nearest-flight-master waypoint stays until the player lands: quest step changes no longer release it, a map change releases it only when the player is not on a taxi, and a missing pin is detected with TomTom:WaypointExists instead of comparing RQE._currentTomTomUID; a release calls ReleaseManualFlightMasterWaypoint. The previous function remains commented out. (2026.10.30.2203)
		- Made SetTomTomWaypointToClosestFlightMaster release any previous flight master waypoint first and pass cleardistance = 0 to Waypoints:Replace so TomTom keeps the arrow at the flight master instead of clearing it on arrival; SetActiveCoordblock now also calls ReleaseManualFlightMasterWaypoint so a manual coordinate-block click removes the flight master arrow. (2026.10.30.2203)

	DatabaseMain.lua
		- Added WrathAnniversaryPerm and BurningCrusadeAnniversaryPerm tables for purposes of preserving changes after data is pasted and map information updated from BurningCrusade to BurningCrusadeAnniversary (2026.10.13.1739)
		- Moved the database section order into BuildQuestDatabaseOrder and cached it through GetQuestDatabaseOrder, so getQuestData no longer reads GetBuildInfo, parses the version, rebuilds the order tables, and queries the Warlords of Draenor garrison on every lookup; PLAYER_ENTERING_WORLD and GARRISON_UPDATE clear the cache so a garrison level change still selects the matching section. (2026.10.30.2126)
		
	EventManager.lua
		- Installed the Retail quest-frame visibility hooks at login and respected the Dugi compatibility rule when reopening RQE frames, preventing a direct Blizzard tracker hide. (2026.10.21.1230)
		- Made handleUnitAura return when the supertracked quest ID is 0, which Retail's C_SuperTrack returns when nothing is supertracked, so player aura changes no longer look up quest 0. (2026.10.30.2126)
		- Cached HandleEvents' event-to-handler table in RQE.EventHandlerMap on the first event instead of rebuilding it for every event, and passed the event payload straight through instead of copying it with unpack({...}). (2026.10.30.2126)
		- Registered UNIT_AURA, UNIT_ENTERING_VEHICLE, UNIT_EXITING_VEHICLE, UNIT_INVENTORY_CHANGED, UNIT_MODEL_CHANGED, UNIT_QUEST_LOG_CHANGED, and UNIT_SPELLCAST_SUCCEEDED with RegisterUnitEvent for "player" only, so the client no longer delivers these events for targets, nameplates, party members, or raid members that the handlers ignore or should not act on. (2026.10.30.2126)
		- Changed handleQuestStatusUpdate's always-true mount condition to RQE.PlayerMountStatus ~= "Taxi", so the delayed main-frame refresh after quest log updates is skipped only while on a taxi; the previous condition remains commented out. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)
		- Replaced the direct or timed UpdateRQEQuestFrame calls in ZONE_CHANGED/ZONE_CHANGED_INDOORS, UNIT_QUEST_LOG_CHANGED, QUEST_WATCH_UPDATE, and QUEST_WATCH_LIST_CHANGED with RQE:RequestQuestTrackerRefresh(), so a burst of these events rebuilds the Quest Tracker once after the last event instead of once per event; the previous calls remain commented out. (2026.10.30.2203)
		- Replaced handleQuestStatusUpdate's per-event 0.7-second C_Timer.After with one cancellable RQE.QuestStatusUpdateTimer that restarts on each QUEST_LOG_UPDATE, so UpdateFrame runs once with the last event's quest data, at most 2 seconds after a continuous burst begins. (2026.10.30.2203)
		- Set RQE.TaxiFlightInProgress when PLAYER_CONTROL_LOST finds the player on a taxi, and made handlePlayerControlGained call ReleaseManualFlightMasterWaypoint once the player has landed, removing only the nearest-flight-master waypoint and leaving RQE-tagged quest waypoints. (2026.10.30.2203)

	QuestingModule.lua
		- Included Dugi compatibility in Retail's tracker and combat-alpha visibility decision, and restored the Blizzard tracker after unexpected hides while RQE's Quest Tracker is hidden. (2026.10.21.1230)
		- Prioritized Dugi mode's RQE Quest Tracker visibility over manual and scenario handoffs so showing RQE's tracker hides Blizzard's tracker and the attached guide. (2026.10.21.1232)
		- Hid Dugi's UIParent-backed objective backdrop when RQE's Quest Tracker is shown, preventing its border from lingering after the Blizzard Objective Tracker is hidden. (2026.10.21.1236)
		- Used the shared backdrop synchronizer to restore Dugi's prior objective border when RQE's Quest Tracker hides again. (2026.10.21.1237)
		- Reused bonus objective rows (RQE.BonusQuestRowPool), task quest rows (RQE.TaskQuestRowPool), and achievement header and criteria font strings (RQE.AchievementHeaderPool, RQE.AchievementCriteriaPool) by position instead of creating new widgets on every tracker update; the clear functions now hide and unanchor rows without detaching them, and each pooled button keeps its objective progress bar, so frames no longer accumulate for the rest of the session. (2026.10.30.2107)
		- Moved the world quest party-progress block into the WQuestLevelAndName OnEnter tooltip handler behind an IsInGroup and not IsInRaid check; it previously ran during UpdateRQEWorldQuestFrame's render, writing party lines into whatever tooltip was open and, in a raid, aborting the render after the first world quest. The previous block remains commented out. (2026.10.30.2139)
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous call remains commented out. (2026.10.30.2139)
		- Made the physical quest-row press call ReleaseManualFlightMasterWaypoint, so choosing a quest removes a nearest-flight-master arrow that quest waypoint clears no longer remove. (2026.10.30.2203)

	QuestTools.lua
		- Added Retail-only Meta and Meta / Daily / Weekly quest-log selections between Campaign and Daily / Weekly; used Blizzard's Meta flag alongside the existing frequency check so scheduler-reset Meta quests can be tracked and overlapping matches count once without changing the TBC or Classic menus. (2026.10.16.1048)
		- Added profile-saved automatic Campaign and Meta checkboxes for Retail plus Daily / Weekly and Instance checkboxes across supported clients; combined their quest-log matches, preserved one-time restoration, and made category choices mutually exclusive with current-zone automation. (2026.10.16.1105)
		- Reconciled category tracking after quest acceptance, removal, turn-in, and login with coalesced watch diffs and a post-accept repair check; avoided frequent quest-log and watch-list update events so ordinary quest tracking stays current without a refresh loop. (2026.10.16.1105)
		- Kept an explicit empty virtual selection on legacy clients and removed only previously category-selected Retail watches whose quests have left the log, preventing stale ordinary quest rows without clearing World Quests or bonus objectives. (2026.10.16.1107)
		- Added Contribution-only menu actions beneath Macros that sample the player's current map and usable continent position and format tab-indented locations or coordinate hotspots, falling back to singular location or coordinates when continent positioning is unavailable. (2026.10.20.1138)
		- Expanded the shared reference copy dialog for multiline coordinate snippets while retaining its selected, copy-ready single-line NPC and quest references. (2026.10.20.1138)
		- Added a Contribution-only subzone/zone copy action that combines the live minimap label with the current map's name in the shared copy dialog, with a zone-text fallback when map metadata is unavailable. (2026.10.20.1145)
		- Replaced the single Speak macro flyout row with alphabetically sorted Step Editor macro templates and a Cancel Aura entry, showing each template's multiline tooltip and client-specific icon while keeping all copy actions Contribution-gated. (2026.10.20.1203)
		- Generated each copied macro as an escaped Lua macro entry, substituting a readable current NPC target into the primary NPC placeholder and retaining secondary NPC, item, spell, and quantity placeholders when they need author input. (2026.10.20.1203)
		- Filled both primary and secondary NPC placeholders from the current target when copying a dual-NPC macro, including quoted gossip arguments, while retaining both placeholders when no NPC is targeted. (2026.10.20.1213)
		- Added an alphabetically sorted Descriptions flyout above Macros, with the Step Editor's template previews and copyable description lines gated on RQE Contribution loading. (2026.10.20.1223)
		- Shared minimap/map zone formatting between the zone copy action and description output; filled targeted NPC IDs and names, retained author placeholders when the target or zone is unavailable, and used the requested near-body ITEMNAME/ITEM labels in copied text. (2026.10.20.1223)
		- Added conditional item or spell ID input and an update button to the macro copy dialog when command lines contain matching placeholders; resolved item and spell names through existing client helpers and reselected updated text for copying. (2026.10.20.1242)
		- Kept both NPC placeholders in dual-target macros until their separate buttons capture the current target, while single-target macros continue to fill the initial target automatically. (2026.10.20.1242)
		- Added a quantity input and update button for macros with NUMBER, including auction house and both merchant purchase templates; each update preserves the selected item ID and NPC name. (2026.10.20.1255)
		- Added an object-name input and update button for object gossip templates, accepting names with or without surrounding quotes and escaping embedded quotes in the copyable Lua macro. (2026.10.20.1255)
		- Inset the shared copy edit box and macro item/spell ID, quantity, and object-name inputs so their text and carets no longer overlap themed borders. (2026.10.20.1322)
		- Reused the copy dialog's conditional input rows for description templates, adding labeled NPC capture buttons and item/spell ID, count, or object fields only when their placeholders occur. (2026.10.20.1335)
		- Rebuilt copied descriptions from their templates after each update, resolving item and spell names, replacing ## and highlighted numeric counts, preserving the sampled zone and other field values, and ignoring stale item callbacks. (2026.10.20.1335)
		- Added a gossip-options input only for speaking macros, validating comma-separated indices and updating their gossip call independently of item, quantity, object, and NPC substitutions. (2026.10.20.1408)
		- Hid the redundant NPC button for the multiple-mob loot description while keeping its initial target reference, and recognized the turn-in description's NPC placeholder for targeted and untargeted copies. (2026.10.20.1408)

	RQE-Camelot.TOC
		- Listed TrackerSync.lua above QuestingModule.lua so Classic Forever defines the TrackerSync render methods that the root QuestingModule.lua calls on every tracker update. (2026.10.30.2107)

	RQE.toc
		- Updated version#. (2026.10.13.1739)

	RQE_API.lua
		- Added shared loaded-Dugi detection and a setting plus RQE quest-frame visibility check for all clients, independent of native or virtual quest watch counts. (2026.10.21.1230)
		- Exposed the active Dugi compatibility state separately from the hidden-frame check so tracker enforcement can also hide Blizzard's tracker when RQE's Quest Tracker is visible. (2026.10.21.1232)
		- Saved and restored Dugi's separately parented objective border across RQE Quest Tracker visibility changes so hiding Blizzard's tracker does not leave the border behind or lose it on return. (2026.10.21.1237)

	RQEDatabase.lua
		- Removed duplicates from several DB tables (2026.10.13.1739) 
		- Copied Burning Crusade quest entries into Burning Crusade Anniversary while preserving its existing quests and remapping Outland zone and continent IDs for Anniversary coordinates. (2026.10.12.1739)
		- Added commented out lines following a questID in BurningCrusadeAnniversary to denote that it was associated with the Anniversary or Classic version of the game. (2026.10.13.1739)
		- Added additional quests for the 12.1 intro and campaign quests in Coiled Isle to the DB (2026.10.31.0105)

	RQEFrame.lua
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous calls remain commented out. (2026.10.30.2139)

	RQEMacro.lua
		- Split long macro hover-tooltip commands at readable boundaries before adding tooltip lines so function calls and arguments remain visible on the Magic button across supported clients. (2026.10.20.1408)

	RQEMinimap.lua
		- Replaced the TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE", so clearing RQE's arrow no longer deletes the player's own or other addons' TomTom waypoints; the previous call remains commented out. (2026.10.30.2139)

	TrackerSync.lua
		- Added RQE:RequestQuestTrackerRefresh(), a shared trailing debounce that restarts one C_Timer.NewTimer on each request and calls UpdateRQEQuestFrame 0.3 seconds after the last one (at most 1 second after the first), so event bursts rebuild the Quest Tracker once with the final quest-log state on every client. (2026.10.30.2203)

	UITheme.lua
		- Skipped tooltip artwork layout after its RQE tooltip kind was cleared, and used uncropped artwork when an active tooltip reports secret dimensions so combat size changes cannot enter aspect-ratio arithmetic. (2026.10.18.1107)

	WaypointManager.lua
		- Made CreateWaypoint call RQE:ClearRQETomTomWaypoints() before adding its TomTom waypoint and tag it from = "RQE", so a coordinate hotspot switch replaces the previous RQE arrow instead of leaving it, and later clears can find RQE's waypoints without changing the title shown under the arrow. (2026.10.30.2139)
		- Replaced each TomTom.waydb:ResetProfile() call with RQE:ClearRQETomTomWaypoints(), which removes only waypoints tagged from = "RQE"; the previous calls remain commented out. (2026.10.30.2139)

	WPUtil.lua
		- Added RQE:ClearRQETomTomWaypoints(), which collects TomTom waypoints whose separate from field is "RQE" (plus RQE._currentTomTomUID) and removes each with TomTom:RemoveWaypoint, so RQE can replace its own arrows without resetting TomTom's whole waypoint profile and deleting the player's or other addons' waypoints. (2026.10.30.2139)
		- Replaced the TomTom.waydb:ResetProfile() calls in Waypoints:Replace and SelectCoordblockWaypoint with RQE:ClearRQETomTomWaypoints(); the previous calls remain commented out. (2026.10.30.2139)
		- Added RQE.TomTomFlightMasterTag ("RQE_FlightMaster"); Waypoints:Replace now tags the waypoint with it while _settingManualFlightMasterWaypoint is set, so the nearest-flight-master arrow is kept apart from "RQE" quest waypoints. ClearRQETomTomWaypoints now skips RQE._currentTomTomUID when it is the flight master waypoint. The previous lines remain commented out. (2026.10.30.2203)
		- Added RQE:ReleaseManualFlightMasterWaypoint(), which removes TomTom waypoints tagged with the flight master tag (plus ManualFlightMasterWaypointUID), clears a matching Blizzard user pin, and resets the manual flight master state; landing after a taxi and explicit destination choices call it, including SelectCoordOrderFocusPoint when the player picks a route point. (2026.10.30.2203)


12.1.5.0 (2026.10.12)

	**HIGHLIGHTS**
		- Fixed unnecessary tracker rebuilds while standing still with the tracker or map open; quest-list recovery now respects filters, collapsed sections, and delayed quest data.
		- Quest pickup waypoints now choose the closest listed location in your current zone, then use listed continent coordinates when no pickup zone matches.

	Client_Classic/Core.lua
		- Resumed pending synchronization after saved tracking restoration completes so recovery does not require enabling the legacy periodic checker. (2026.10.08.1110)

	Client_Classic/QuestingModule.lua
		- Integrated shared completed-row records using existing filtered/sorted membership, clear invalidation, and explicit empty/aborted world-render handling; retained the legacy ticker gate and existing sorting, virtual watches, bonus objectives, and task rendering. (2026.10.08.1110)
		- Normalized reused world rows' identities and parents and tracked ownership before display, ensuring partial rows are cleaned without losing reusable frames or revisiting inactive historical rows. (2026.10.08.1110)

	Client_TBC/Core.lua
		- Resumed pending synchronization after saved tracking restoration completes so recovery does not require enabling the legacy periodic checker. (2026.10.08.1110)

	Client_TBC/QuestingModule.lua
		- Integrated shared completed-row records using existing filtered/sorted membership, clear invalidation, and explicit empty/aborted world-render handling; retained the legacy ticker gate and existing sorting, virtual watches, bonus objectives, and task rendering. (2026.10.08.1110)
		- Normalized reused world rows' identities and parents and tracked ownership before display, ensuring partial rows are cleaned without losing reusable frames or revisiting inactive historical rows. (2026.10.08.1110)

	Core.lua
		- Resumed pending synchronization after saved character tracking restoration completes, allowing deferred recovery without acting on partially restored watches. (2026.10.08.1110)

	QuestingModule.lua
		- Integrated intended and completed Retail quest-row records and clear invalidation, committed empty world lists, and replaced the obsolete local checker with shared synchronization while preserving the existing ticker and independent distance refresh. (2026.10.08.1110)
		- Normalized reused world buttons' quest IDs and parents, registered ownership before showing rows, and cleared activated rows before reuse so an interrupted raid render cannot leave orphaned rows or a repeated repair loop. (2026.10.08.1110)

	RQE-Classic.toc
		- Updated version#. (2026.10.08.1110)
		- Loaded the shared TrackerSync.lua before Classic tracker construction, preserving client-specific modules and version metadata. (2026.10.08.1110)

	RQE-Tbc.toc
		- Updated version#. (2026.10.08.1110)
		- Loaded the shared TrackerSync.lua before TBC tracker construction, preserving client-specific modules and version metadata. (2026.10.08.1110)

	RQE.toc
		- Loaded TrackerSync.lua before tracker frame construction without changing version metadata. (2026.10.08.1110)
		- Updated version# in preparation for 12.1.5. (2026.10.12.1835) 

	RQEDatabase.lua
		- Updated questDB with several expansions including adding in additional npcIDs (2026.10.12.1835) 

	TrackerSync.lua
		- Added shared source snapshots and completed normal/world row records to replace the unpopulated QuestBlocks comparison, including legacy search/menu/zone/virtual membership and readiness without suppressing objective or distance updates. (2026.10.08.1110)
		- Coalesced genuine mismatch recovery into one revalidated main render, including removals and empty lists; resumed pending combat, restoration, hidden-frame and data deferrals through events and OnShow while distinguishing aborted world renders from completed records. (2026.10.08.1110)
		- Tracked active world-row ownership independently of completed records and consumed it during cleanup, preserving reusable frame caches without revisiting every historical quest; added a coalesced next-frame guard to recover abandoned render scopes without swallowing Lua errors or starting a retry loop. (2026.10.08.1110)
		- Added session-only check, repair, and completed-render counters for controlled in-game diagnosis; used the established filename/purpose header and numbered section layout. (2026.10.08.1110)

	WPUtil.lua
		- Compared all quest pickup locations on the player's current map by the shared player-distance helper instead of returning the first match; retained the first matching point when position is unavailable, then preferred a matching or listed continent coordinate before a different-map fallback across clients. (2026.10.08.1250)


12.1.0.15 (2026.10.08)

	**HIGHLIGHTS**
		- Fixed a Lua error when Separate Focus displays a quest step with a coordinate link.
		- Added a Burning Legion Quest Helper and Tracker theme with fel-lit iron borders, matching controls and Magic Button icons, and three selectable Sargeras, Fel Reaver, and warship pictures.
		- Font Settings now offer Fel Green and Infernal Orange for a matching Legion text palette.
		- Burning Legion now starts with Fel Reaver, matching theme previews, 15% icon borders, 20% and 30% frame pictures, and 30%, 30%, and 20% tooltip pictures.
		- Burning Legion now starts its Helper and Tracker pictures at 25% and 20% and uses Veiled Souls for Torghast cards.
		- Burning Legion now offers the fifteen selected timed, dungeon, Delve, and Torghast card pictures in their matching style lists.
		- Burning Legion Steps & Separate Focus text now defaults to Fel Green while retaining other chosen text colors.
		- Themes now have a separate, profile-saved frame border opacity control for the Quest Helper, Tracker, child frames, and headers; every theme starts at 100%.
		- Burning Legion now starts with the selected Fel Hourglass, Legion Standard, Soul Engine, Warglaive Rally, Azure Archive, and Runebound Chains scenario cards.
		- Each themed scenario card type now has its own profile-saved picture opacity, starting at 100%, without fading card text or difficulty details.
		- Burning Legion frame borders now start at 45% opacity; other themes retain their 100% defaults.
		- Basic also offers separate 100% default picture opacity controls for its six native scenario card types.
		- Burning Legion now starts with 75% frame borders and the selected picture opacity for each of its six scenario card types.
		- Burning Legion's Themes tab now previews the supplied Quest Helper and Quest Tracker screenshots.
		- Burning Legion is now supplied by the optional RQE Themes addon; existing profiles keep their selected artwork, colors, opacities, and card styles.
		- Tracking an unaccepted quest from Search now shows its full description, objectives, pickup guidance, and selected step in Separate Focus; use the arrows or numbered steps without changing automatic questing settings.
		- Searched quest pickup guidance supports linked NPC names and multiple quest givers, with matching multi-target pickup macros and continued support for existing npc entries.
		- Searched steps without coordinates can be previewed without coordinate errors or stale routes, and the helper distance follows the selected searched location.
		- Searched pickup macros with multiple NPCs now try quest givers in database order, keeping the first living target found.
		- Unaccepted searched quests now omit the story description from the helper while keeping it available in the quest tooltip.
		- Searched quest pickup guidance in Separate Focus now begins with a light cyan "Pickup Quest:" label that stands out across the theme backgrounds.
		- Added "Restore frame settings from login" for all players: recover frame size, position, visibility, locks, background opacity, and preview layout repeatedly without changing themes or fonts; the login snapshot survives UI reloads.
		- Searched quest pickup guidance now supports linked objects alongside NPCs; object links use the existing preview viewer while pickup macros target only the listed NPCs.
		- Multiple-NPC searched pickup macros now finish with the marker command immediately after the NPC target attempts, without a final dead-target clear.
		- Pickup entries can use id = "x99" for an unknown NPC or object: names remain visible without viewer links, and unknown-ID NPCs still appear in pickup macros.
		- Searched pickup NPCs marked hostile now show kill-to-start guidance and use skull-marking macros, with the same NPC previews and target priority as other pickup sources.
		- Searched pickup previews now omit quest objectives from the helper while keeping the original description and objectives in the quest tooltip.
		- Hostile pickup macros with multiple NPCs now keep an existing living target, and their Magic Button tooltip says "Kill + Pickup the quest".
		- Restoring frame settings from login now keeps the Quest Helper and Quest Tracker locked or unlocked as currently selected.
		- Quest-detail pickup suggestions can now fill a blank legacy NPC field from the targeted NPC, including its ID when available.
		- Quest pickup now warns in chat at INFO or INFO+ when a targeted NPC's ID differs from its named database pickup entry.
		- With RQE Contribution loaded, the Quest Helper has a target-NPC menu that opens a focused, copy-ready {npc:ID:Name} reference with quotes safely escaped.
		- The Quest Helper Contribution menu now has the matching Speak/Interact icon and a Macros flyout that copies a target-specific Speak to NPC entry, including NPC names with quotes.
		- Searched quests started by an item now say to use that item, show its item tooltip, and provide a matching Use Item macro on Retail, TBC Anniversary, and Classic/SoD.
		- Smart Tracking now pauses automatic nearest-quest selection and campaign preferences inside instances, including dungeons, raids, and Delves, and resumes outdoors on all supported clients.

	Buttons.lua
		- Enabled the existing previous/next step controls automatically for Retail Search > Track previews, including return to pickup step 0, while preserving the profile's manual-control and auto-click options and existing non-Retail navigation. (2026.10.06.0954)
		- Added a Contribution-only target-NPC launcher immediately left of the Quest Helper close button, refreshed its visibility on addon load, and anchored header navigation and title around it to prevent overlap on all supported clients. (2026.10.07.1319)
		- Matched the Contribution launcher to the RQE Macro's Speak/Interact icon, using the active theme's Interact artwork and a native Basic icon while retaining its close-button anchoring and load gate. (2026.10.07.1339)

	Client_Classic/Config.lua
		- Added Fel Green and Infernal Orange to the ordered Classic/SoD font color choices so the Burning Legion palette can be selected for text roles. (2026.10.04.1138)
		- Clarified all four Smart Tracking automation descriptions and legacy tooltips to explain automatic instance suspension and outdoor resumption for Classic/SoD and Forever. (2026.10.08.0940)

	Client_Classic/Core.lua
		- Unified missing quest-text and pickup-source diagnostics through the Contribution suggestion helper, removed the legacy npc-only eligibility gate, and scoped delayed output to the accepted quest and capture generation; reused the client-aware print bridge so numeric ID upgrades and safely quoted npcs arrays reach the Debug Log. (2026.10.06.1834)
		- Read item pickup entries from the npcs array without changing stored data; rendered known IDs as hoverable item links and x99 as plain names in searched-quest direction guidance on Classic/SoD and Forever. (2026.10.07.1917)
		- Applied the shared live instance policy before nearest-quest scans, movement selection, empty-focus selection, first-watched fallback, and automatic blacklist replacement; rechecked pending selection callbacks after zoning while preserving existing focus, manual selection, and completion of watch-list restoration. (2026.10.08.0940)

	Client_Classic/EventManager.lua
		- Recognized structured NPC/object pickup sources in quest-detail completeness checks and printed escaped structured suggestions only when a captured giver can fill missing metadata, replacing the old raw legacy npc assignment. (2026.10.06.1834)
		- Bound delayed acceptance diagnostics to the accepted quest ID and Debug Log generation so rapid pickups remain separate and closing the log invalidates pending output. (2026.10.06.1834)
		- Compared QUEST_DETAIL completeness and pickup suggestions against the permanent database so Classic/SoD Sandbox test entries cannot mask missing pickup metadata before acceptance. (2026.10.06.1910)
		- Marked the pickup resolver call as quest-detail context so the shared blank-legacy-NPC fallback can print a captured target without enabling a later target lookup during acceptance or changing existing named-source suggestions. (2026.10.06.2135)
		- Audited the selected pickup NPC against the active quest's structured NPC ID during QUEST_DETAIL and QUEST_ACCEPTED, allowing the shared chat warning to identify incorrect known IDs without changing existing metadata suggestions or quest data. (2026.10.07.1032)
		- Gated movement, entering-world, supertracking, quest-progress, watch-list, and quest-finished automatic selection paths, including delayed and direct-set fallbacks; retained normal stopped-movement tracker rendering and manual clear handling inside instances. (2026.10.08.0940)

	Client_Classic/RQEFrame.lua
		- Added the login frame-settings restore action to both Classic helper context menus above the existing default reset, outside the debug-level gate so every player can restore the session's original layout. (2026.10.06.1112)
		- Displayed virtual step 0 in Separate Focus for searched item-started quests with the same use-item guidance and item hover tooltip, preserving the existing empty focus for other unaccepted pickups. (2026.10.07.1917)

	Client_TBC/Config.lua
		- Added Fel Green and Infernal Orange to the ordered TBC Anniversary font color choices so the Burning Legion palette can be selected for text roles. (2026.10.04.1138)
		- Clarified all four Smart Tracking automation descriptions and legacy tooltips to explain automatic instance suspension and outdoor resumption for TBC Anniversary. (2026.10.08.0940)

	Client_TBC/Core.lua
		- Unified missing quest-text and pickup-source diagnostics through the Contribution suggestion helper, removed the legacy npc-only eligibility gate, and scoped delayed output to the accepted quest and capture generation; reused the client-aware print bridge so numeric ID upgrades and safely quoted npcs arrays reach the Debug Log. (2026.10.06.1834)
		- Read item pickup entries from the npcs array without changing stored data; rendered known IDs as hoverable item links and x99 as plain names in searched-quest direction guidance on TBC Anniversary. (2026.10.07.1917)
		- Applied the shared live instance policy before nearest-quest scans, movement selection, empty-focus selection, first-watched fallback, and automatic blacklist replacement; rechecked pending selection callbacks after zoning while preserving existing focus, manual selection, and completion of watch-list restoration. (2026.10.08.0940)

	Client_TBC/EventManager.lua
		- Recognized structured NPC/object pickup sources in quest-detail completeness checks and printed escaped structured suggestions only when a captured giver can fill missing metadata, replacing the old raw legacy npc assignment. (2026.10.06.1834)
		- Bound delayed acceptance diagnostics to the accepted quest ID and Debug Log generation so rapid pickups remain separate and closing the log invalidates pending output. (2026.10.06.1834)
		- Compared QUEST_DETAIL completeness and pickup suggestions against the permanent database so TBC Anniversary Sandbox test entries cannot mask missing pickup metadata before acceptance. (2026.10.06.1910)
		- Marked the pickup resolver call as quest-detail context so the shared blank-legacy-NPC fallback can print a captured target without enabling a later target lookup during acceptance or changing existing named-source suggestions. (2026.10.06.2135)
		- Audited the selected pickup NPC against the active quest's structured NPC ID during QUEST_DETAIL and QUEST_ACCEPTED, allowing the shared chat warning to identify incorrect known IDs without changing existing metadata suggestions or quest data. (2026.10.07.1032)
		- Gated movement, entering-world, supertracking, quest-progress, watch-list, and quest-finished automatic selection paths, including delayed and direct-set fallbacks; retained normal stopped-movement tracker rendering and manual clear handling inside instances. (2026.10.08.0940)

	Client_TBC/RQEFrame.lua
		- Added the login frame-settings restore action to both TBC Anniversary helper context menus above the existing default reset, outside the debug-level gate so every player can restore the session's original layout. (2026.10.06.1112)
		- Displayed virtual step 0 in Separate Focus for searched item-started quests with the same use-item guidance and item hover tooltip, preserving the existing empty focus for other unaccepted pickups. (2026.10.07.1917)

	Config.lua
		- Added Fel Green and Infernal Orange to the ordered Retail font color registry for Burning Legion text customization. (2026.10.04.1138)
		- Added a font color registration method for companion themes, updating the existing picker tables in place so new named colors can appear without an RQE code edit. (2026.10.05.1139)
		- Removed companion-driven font color registration so future named colors are defined in RQE's shared picker and remain available without RQE Themes installed. (2026.10.05.1150)
		- Clarified all four Smart Tracking automation descriptions and legacy tooltips to explain automatic instance suspension and outdoor resumption; the modern settings layout inherits the same help text. (2026.10.08.0940)

	ConfigTheme.lua
		- Shortened Burning Legion picture labels to Legion in the Themes selector, keeping all three artwork choices readable in the dropdown and default caption. (2026.10.04.1138)
		- Added a Frame border opacity slider in Themes with a per-theme default shown on hover, separate from the existing icon button border control. (2026.10.04.1229)
		- Added a picture opacity slider to each of the six scenario card groups, showing the selected theme's default percentage on hover and fading only its artwork preview. (2026.10.04.1236)
		- Kept the six card picture opacity sliders available in Basic while hiding style selectors and themed artwork previews that do not apply there. (2026.10.04.1240)
		- Read optional theme-supplied short names for background picture labels, allowing companion themes to keep their picker and default captions readable. (2026.10.05.1139)

	Core.lua
		- Added searched-quest pickup and numbered-step preview state, full database description/objective display, and searched-quest save/restore priority; isolated it from old supertracked quest refreshes and automatic progression so both helper panels retain the selected quest and step. (2026.10.06.0954)
		- Normalized structured npcs entries and legacy npc names, including embedded /tar targets, into pickup guidance with optional NPC Viewer tags; rendered all pickup names and reflowed their hover targets without modifying database entries. (2026.10.06.0954)
		- Routed macro refreshes to the selected searched pickup or database step, cleared absent pickup macros, and kept deferred automatic step, faction, and class advancement from changing an unaccepted search preview. (2026.10.06.0954)
		- Cleared the helper description row for unaccepted Search > Track previews so pickup guidance, objectives, and steps remain compact; retained the full database description in the quest tooltip. (2026.10.06.1049)
		- Normalized mixed npc/object entries in the existing npcs pickup list, retaining source order and generating object preview tags for numeric or alphanumeric IDs; shared the resulting guidance between the direction row and Separate Focus through the existing rich-text viewer rules. (2026.10.06.1137)
		- Kept the pickup macro's NPC-only source list and legacy NPC text helper compatible, so objects never become /tar commands or affect multi-NPC fallback priority; distinguished equal-named NPC/object entries and prevented object-only structured lists from reviving obsolete legacy NPC targets. (2026.10.06.1137)
		- Reserved x99 as an unknown-ID placeholder while normalizing searched pickup sources, accepting surrounding whitespace and either letter case; retained source names and types so both pickup text panels omit viewer links while NPC targeting and valid NPC/object previews keep their existing behavior. (2026.10.06.1146)
		- Preserved explicit hostile = true flags on normalized NPC pickup sources and generated kill-to-start guidance for the main direction row and Separate Focus, including linked or unknown-ID NPCs and separate friendly/object alternatives without changing stored quest entries. (2026.10.06.1355)
		- Removed objective text from the searched pickup helper branch while retaining the completed-for-player notice, original database text for quest tooltips, and the normal objective display for accepted quests. (2026.10.06.1355)
		- Unified missing quest-text and pickup-source diagnostics through the Contribution suggestion helper, removed the legacy npc-only eligibility gate, and scoped delayed output to the accepted quest and capture generation; reused the client-aware print bridge so numeric ID upgrades and safely quoted npcs arrays reach the Debug Log. (2026.10.06.1834)
		- Normalized item entries alongside NPCs and objects for Retail searched pickups, using item links only for valid IDs, retaining x99 names without hover links, and adding use-item direction text while keeping items out of NPC targeting. (2026.10.07.1917)
		- Guarded nearest-quest scans, movement selection, empty-focus selection, first-watched fallback, and automatic blacklist replacement with the shared instance policy; rechecked delayed selections and refreshes after zoning, tagged nearest requests for deferred replay, and retained cleanup that restores previously watched quests. (2026.10.08.0940)

	DebugLog.lua
		- Captured complete multiline npcs blocks, including NPC/object rows and their closing brace, only inside an allowed quest payload; reset block state at capture boundaries while preserving legacy npc lines, duplicate suppression, quest filtering, and close-generation checks. (2026.10.06.1834)
		- Added an INFO/INFO+ pickup NPC ID chat audit that compares a readable Creature/Vehicle target with its same-named structured quest source, skips unknown or matching IDs, prints an escaped corrected NPC row with any hostile flag, and suppresses duplicate detail/acceptance warnings without opening the Debug Log. (2026.10.07.1032)

	EventManager.lua
		- Prevented Blizzard supertracking events from resetting an active searched preview to the old quest or step 1, and rebuilt the currently selected preview macro and focus content after combat. (2026.10.06.0954)
		- Recognized structured NPC/object pickup sources in quest-detail completeness checks and printed escaped structured suggestions only when a captured giver can fill missing metadata, replacing the old raw legacy npc assignment. (2026.10.06.1834)
		- Compared QUEST_DETAIL completeness and pickup suggestions against the permanent database so Sandbox test entries cannot mask missing pickup metadata before acceptance. (2026.10.06.1910)
		- Marked the pickup resolver call as quest-detail context so the shared blank-legacy-NPC fallback can print a captured target without enabling a later target lookup during acceptance or changing existing named-source suggestions; retained the user's temporary giver/sources/improved diagnostic. (2026.10.06.2135)
		- Audited the selected pickup NPC against the active quest's structured NPC ID during QUEST_DETAIL and QUEST_ACCEPTED on Retail and Forever, reporting incorrect known IDs through the shared chat warning without altering existing quest-text or NPC suggestions. (2026.10.07.1032)
		- Suppressed empty-focus and quest-progress/watch-added selection fallbacks inside instances, including paths that bypass the nearest selector; carried nearest-request ownership through map-safe and combat queues so outdoor requests cannot select or clear focus after instance entry, while saved/manual focus restoration remains available. (2026.10.08.0940)

	ProfileManager.lua
		- Captured detached login snapshots of helper/tracker geometry, visibility, locks, preview enablement and placement, and effective background opacity; kept a separate character-saved snapshot across UI reloads and refreshed it only at a new character login. (2026.10.06.1112)
		- Restored the snapshot into the active account-wide profile with fresh copies on every use, applying background opacity to the current theme without reverting theme selection, fonts, artwork, automation, bindings, or quest state; reused guarded profile application to refresh configuration and defer protected frame changes in combat. (2026.10.06.1112)
		- Excluded Helper and Tracker position/size lock flags from login snapshot capture and restoration, including older reload snapshots that contain them, so the existing profile application keeps each current lock state while restoring the same geometry, visibility, preview settings, and background opacity. (2026.10.06.1446)

	QuestingModule.lua
		- Applied each theme and content type's saved picture opacity only to live or test scenario card textures, leaving dungeon names, timer text, difficulty badges, Delve flags, and Torghast indicators at full strength. (2026.10.04.1236)
		- Applied Basic's saved card picture opacity to native scenario and dungeon artwork, restoring full region alpha before themed art is reapplied. (2026.10.04.1240)

	QuestTools.lua
		- Added a Contribution-gated, single-action target-NPC dropdown using the existing themed filter-menu renderer and mouse/escape dismissal, without changing quest filter choices. (2026.10.07.1319)
		- Generalized the existing movable, auto-selected quest-link copy dialog for target-NPC references; read a readable Creature/Vehicle target's name and GUID ID, escaped backslashes and quotes, and displayed {npc:ID:Name} ready for Ctrl+C while preserving Wowhead/Wiki link behavior. (2026.10.07.1319)
		- Labeled the launcher menu Contribution and added a Macros flyout with Speak to NPC; reused target validation and the copy dialog to produce a Lua macro entry with item:5830, /tar, gossip option 0, and both target markers, escaping the name separately inside the /run argument and the outer Lua string. (2026.10.07.1339)

	RQE.toc
		- Updated version#. (2026.10.05.0058)

	RQE_API.lua
		- Used an authored neededAmt for objectiveRemaining on an unaccepted Search > Track preview instead of unavailable or zeroed live progress, while preserving live objective counts for quests already in the log. (2026.10.06.0954)
		- Added a shared live automatic-selection policy using the client bridge instance and scenario APIs, covering dungeon, raid, Delve/scenario, and other instanced content without map guesses, polling, profile changes, or restrictions on manual quest setters; unsupported legacy scenario APIs retain their false fallback. (2026.10.08.0940)

	RQEDatabase.lua
		- Updated a few quests in Midnight and Forever Beta. (2026.10.05.0058)

	RQEFrame.lua
		- Replaced the unaccepted-search focus freeze with pickup guidance and the selected database step; enabled numbered-step selection for searched previews, retained full quest descriptions, and kept pickup NPC hover links aligned after resizing or text replacement. (2026.10.06.0954)
		- Routed the Separate Focus waypoint control and tooltip to the searched quest's selected step, allowing steps with placeholder coordinates to remain readable without referring to the previous quest in the log. (2026.10.06.0954)
		- Kept searched database objectives intact instead of replacing them with Blizzard objective metadata, and hid any previous live-objective progress bar during preview. (2026.10.06.0955)
		- Renamed the virtual searched pickup step prefix to "Pickup Quest:" and applied a light cyan inline color (#80E5FF) only to that label; reset the color before the guidance so theme-selected step text, NPC links, and numbered quest-step formatting retain their existing appearance. (2026.10.06.1056)
		- Added the login frame-settings restore action to both Retail helper context menus immediately above the existing default reset, making the restore available at every debug level while preserving the reset's INFO/INFO+ restriction. (2026.10.06.1112)

	RQEMacro.lua
		- Built Retail searched pickup macros from one or more structured or legacy NPC names using item:153541, one /tar command per name, and /tm 3; preserved the existing non-Retail macro path. (2026.10.06.0954)
		- Rejected delayed macro writes for a previous quest or preview step, kept automatic macro correction from resetting searched pickup step 0, and read the selected searched step for macro tooltip data. (2026.10.06.0954)
		- Added a fresh target clear and [noexists][dead] conditions to multi-NPC Retail searched pickup macros, preserving database priority and clearing dead fallback targets before marking; single-NPC pickup and authored step macros retain their previous commands. (2026.10.06.1049)
		- Removed the trailing /cleartarget [dead] from generated multiple-NPC pickup macros as requested, retaining the initial /cleartarget, ordered [noexists][dead] NPC target attempts, and final /tm 3; single-NPC pickup macros remain unchanged. (2026.10.06.1139)
		- Added a final dead-target clear and /tm ~8 to hostile searched pickup macros while preserving first-living-NPC priority and item:153541; mixed friendly/hostile NPC lists choose the marker using the target harm condition, and friendly-only, authored step, and non-Retail macro paths retain their existing behavior. (2026.10.06.1355)
		- Removed the initial unconditional target clear only from hostile-only multiple-NPC searched pickup macros, retaining conditional target attempts, final dead-target clearing, and /tm ~8; resolved the hostile pickup tooltip heading from the current searched quest and step on hover while preserving friendly, authored-step, debug, and non-Retail tooltip behavior. (2026.10.06.1407)
		- Generated a searched pickup /use macro with the item's known tooltip ID, or a generic icon for x99, on all supported clients; displayed the native item tooltip on normal hover and labeled Shift/debug macro text Use Item:, without changing NPC pickup macros. (2026.10.07.1917)

	UITheme.lua
		- Supplied the required empty font-flags argument when styling SimpleHTML step paragraphs and headings, allowing coordinate-linked Separate Focus steps to render with the selected theme font. (2026.10.03.1148)
		- Registered Burning Legion's fel, ember, and iron palette with matching header, button, action-icon, and preview textures; applied the existing heraldic optical corrections to Helper, Tracker, and quest badges. (2026.10.04.1138)
		- Added three profile-selectable Burning Legion background pictures, independent card-style choices, and theme-specific starting slider and font values while retaining saved player overrides. (2026.10.04.1138)
		- Set Fel Reaver as Burning Legion's default picture, lowered its icon border to 15%, kept Helper and Tracker pictures at 20% and 30%, and set Quest ID, Quest Name, and Magic Button tooltip pictures to 30%, 30%, and 20%; slider hover defaults now report those values from the same tables. (2026.10.04.1149)
		- Corrected Burning Legion's Helper and Tracker picture defaults to 25% and 20% from the updated reference; the slider tooltips use these same table values while saved player choices remain intact. (2026.10.04.1204)
		- Set Veiled Souls as Burning Legion's default Torghast card style without changing other themes' card choices or the profile's saved overrides. (2026.10.04.1204)
		- Registered the fifteen approved Burning Legion card pictures under their six matching activity types, using each group's native dimensions and retaining current per-theme defaults until the user selects replacements. (2026.10.04.1219)
		- Changed Burning Legion's Steps & Separate Focus font default to Fel Green and migrated only saved Cream Can values from the former default, leaving other saved font colors untouched. (2026.10.04.1219)
		- Added profile-saved frame border opacity defaults of 100% for all themes and applied the value to Helper, Tracker, child-frame, and header border artwork without fading backgrounds or icon button surrounds; Basic adjusts its native backdrop borders. (2026.10.04.1229)
		- Refreshed frame border opacity when themes or profiles change and after combat, and kept header dark fills visible as their shared trim artwork fades. (2026.10.04.1229)
		- Set Burning Legion's six scenario card defaults to the user-selected Fel Hourglass, Legion Standard, Soul Engine, Warglaive Rally, Azure Archive, and Runebound Chains without replacing saved style selections. (2026.10.04.1236)
		- Added independent 100% card picture opacity defaults for each theme and scenario type, profile-saved overrides, and live card refresh when a value changes. (2026.10.04.1236)
		- Set Burning Legion's default frame border opacity to 45% while leaving the other themes at 100% and honoring profile-saved values. (2026.10.04.1237)
		- Allowed Basic to store the same six independent scenario picture opacity values so every theme can retain profile choices. (2026.10.04.1240)
		- Updated Burning Legion's frame border default from 45% to 75%, and its Timed, Heroic, Normal, Follower, Delve, and Torghast card picture defaults to 65%, 80%, 100%, 70%, 100%, and 80%, respectively; other themes and saved profile choices remain unchanged. (2026.10.04.1244)
		- Updated Burning Legion's Quest Helper and Quest Tracker preview dimensions to match the supplied screenshots, preserving their aspect ratios in the Themes tab. (2026.10.04.1252)
		- Removed Burning Legion's bundled registry data and added a companion-theme registration method that installs pictures, card styles, defaults, and font settings while preserving the existing AceDB profile keys and refreshing a saved selection. (2026.10.05.1139)
		- Moved icon, Separate Focus waypoint, and campaign badge alignment values into theme definitions and allowed theme-owned font default migrations, so companion themes retain their intended placements and saved font choices. (2026.10.05.1139)
		- Added shared card-style registration for companion artwork that should appear in every themed scenario list, including themes registered later; theme-specific card choices remain isolated. (2026.10.05.1147)

	WaypointManager.lua
		- Resolved searched pickup locations and selected database-step coordinates directly from the searched quest; treated zero or missing coordinates as display-only steps, removed only RQE's stale route and matching map pin, and retained unrelated user waypoints. (2026.10.06.0954)
		- Reused the existing TomTom/Carbonite waypoint dispatcher for searched steps and removed only the previous RQE waypoint, preserving provider support without resetting unrelated TomTom waypoints. (2026.10.06.0958)

	WPUtil.lua
		- Kept Retail searched-preview distances tied to the selected pickup or step location, showing no distance for coordinate-free steps; prevented the old supertracked quest's automatic waypoint and ordered-route refreshes from replacing the searched preview route. (2026.10.06.0954)


12.1.0.14 (2026.10.03)

	**HIGHLIGHTS**
		- Quest Helper and Quest Tracker header hints, including the Contribution waypoint button and filter flyouts, now share the Contribution tooltip colors.
		- Magic Button action labels and displayed macro commands now use Azure and Golden Yellow, including Shift-hover macro text.
		- Magic Button action labels now use a lighter blue for better readability against the tooltip background, while macro commands stay Golden Yellow.
		- Magic Button macro tooltips now use brighter flag-inspired blue and yellow text that stands out against their dark background.
		- Added Knights of the Round Table and Astral Cartographer looks for the Quest Helper and Tracker, with matching icons, controls, and Themes tab previews.
		- Switching among the available themes updates frame accents and scenario cards live; each profile retains separate card choices for each theme.
		- Quest objective progress bars now adopt the selected theme's colors as soon as the theme changes.
		- Astral Cartographer's Quest Helper waypoint icons now sit more centrally within their button borders.
		- Fine-tuned the Astral Cartographer Quest Helper waypoint icons after in-game review.
		- Astral Cartographer's Quest Tracker shortcut and Filter icons are easier to recognize in the header.
		- Astral Cartographer's Quest Tracker header icons now have a dark margin between their artwork and button borders.
		- Astral Cartographer's Quest Tracker shortcuts now emphasize their action symbols instead of tiny decorative details.
		- Astral Cartographer's Show All and Campaign quest icons now sit more centrally within their borders.
		- Astral Cartographer now uses icy window and quest-section titles; all themes keep separate, profile-saved font choices that update without reloading.
		- Retail World Quest titles now share the purple used by other tracked quest titles.
		- Fixed a Font Settings syntax error that prevented RQE's configuration and dependent startup features from loading.
		- Fixed a login font-settings error after reloading with a theme selected; saved font choices now remain available across profiles and reloads.
		- Non-Basic themes now have a profile-saved icon button border opacity slider; marked surrounds can fade without dimming their action icons.
		- Font color choices and the Themes list are alphabetized, with Basic first and Azure & Gold remaining the default theme.
		- NPC and object preview windows now adopt the Astral Cartographer or Knights of the Round Table header palette as themes change.
		- Astral Cartographer now defaults Quest IDs and Quest Names to Astral Ice while retaining other saved player colors.
		- Steps and Separate Focus now share profile-saved font settings per theme; authored objective counts and linked names keep their own colors.
		- Astral Cartographer now starts with 20% icon button border opacity; supertracked quest badges and hovered buttons keep a full-strength glow.
		- At 0% border opacity, Quest Helper and Tracker header shortcuts show only their icons until hovered; their square surrounds return to the saved level when the pointer leaves.
		- Changing the Steps & Separate Focus font size now reflows visible Quest Helper steps immediately.
		- Astral Cartographer uses the selected icy scenario card defaults and updated Quest Helper and Quest Tracker screenshots in the Themes tab.
		- Knights of the Round Table button icons sit more centrally in the Helper, Tracker, and Campaign quest row without changing button borders.
		- Knights of the Round Table now defaults its window titles, step text, and quest descriptions to Dark Orange, Canary, and Cream Can while retaining player-selected colors.
		- Knights of the Round Table now has its own preferred timed, dungeon, Delve, and Torghast card artwork.
		- Knights of the Round Table now defaults Quest IDs and Quest Names to Carnation Pink while keeping player-selected colors.
		- Knights of the Round Table now starts with 45% icon button border opacity while keeping profile-saved slider choices.
		- The Knights Themes tab previews now show the chosen Quest Helper and Quest Tracker screenshots.
		- Knights of the Round Table Quest IDs and Quest Names now default to Cream Can, while other selected colors remain saved.
		- The Separate Focus waypoint button now shows the themed border glow on mouseover and returns to its saved opacity afterward.
		- Scarlet Crusade is available as a profile-saved Quest Helper and Tracker theme with scarlet-and-steel borders, matching previews, aligned heraldic icons, and its own scenario-card choices.
		- Font Settings now offer Parchment Ivory and Scarlet Red in the restored spectrum-style color order.
		- Steps and Separate Focus default to Canary in Basic, Azure & Gold, Knights of the Round Table, and Scarlet Crusade; Astral Cartographer keeps Astral Ice.
		- Scarlet Crusade now carries gold trim, scarlet enamel, and white metal highlights through its frames and controls.
		- Scarlet Crusade keeps its deeper scarlet base while brighter red enamel, yellow gold, and pure-white metal glints give the borders more contrast.
		- Scarlet Crusade now starts with the selected gold, cream, parchment, and canary font colors and 5% icon button border opacity.
		- Scarlet Crusade now defaults to the selected six scenario card styles and shows the supplied Quest Helper and Tracker screenshots in Themes.
		- Four themed looks now offer three selectable Quest Helper and Tracker background pictures each, with separate picture opacity controls for both frames and profile-saved choices.
		- Every new background picture can be tried with any non-Basic theme, while each theme remembers its own selection.
		- Astral Cartographer and Azure & Gold now start with their chosen pictures and separate Helper and Tracker picture and frame background opacities.
		- Knights of the Round Table now starts with Stone Hall and its chosen frame opacities; the Themes picture picker uses readable names, a compact preview, and visible full selection text.
		- Picture opacity controls now sit with the picture selector in Themes, while each theme saves its own frame background opacity in Frame Settings.
		- Scarlet Crusade now starts with Cathedral Glass, 15% and 30% picture opacity, and 65% and 60% frame background opacity for the Helper and Tracker.
		- Each non-Basic theme now has a default-on background picture checkbox; turning it off removes the picture and picture controls, and its picker shows only that theme's three images.
		- Fine-tuned the default Helper and Tracker picture strengths for Azure & Gold, Astral Cartographer, and Knights of the Round Table.
		- The Themes tab now shows the latest Quest Helper and Tracker screenshots for Scarlet Crusade, Knights of the Round Table, Azure & Gold, and Astral Cartographer without stretching them.
		- Hovering a Tracker theme choice now explains its look; Themes also names that theme's default background picture, and Azure & Gold starts with 55% icon button border opacity.
		- Quest ID, quest name, and literal Magic Button macro tooltips now use the selected theme picture with separate dark-background and picture opacity sliders; other tooltip types keep their existing appearance.
		- Tooltip picture opacity now starts at the chosen strength for each theme and tooltip type; its three sliders share one row above the preview pictures, while the ineffective dark-background controls are gone.
		- The three tooltip picture sliders now have readable labels and wider spacing, while their hover explanations retain the full wording.
		- Hovering any of the six Themes opacity sliders now shows the selected theme's default percentage beneath its existing explanation.
		- Themes slider tooltips now separate the default percentage from the explanation with a blank line and pale blue text.
		- The three tooltip picture sliders now match the blue-and-gold slider styling used by the other Themes controls in the configuration window.

	Buttons.lua
		- Styled only marked header-button and filter-row GameTooltip hints with the existing Contribution charcoal, blue border, and cyan text, restoring prior tooltip colors on hide; kept the Step Editor launcher under Contribution's existing tooltip styling and marked its companion waypoint button for the shared treatment. (2026.10.01.1807)

	Client_Classic/Config.lua
		- Routed both Classic/SoD Frame Settings background opacity sliders, including the standalone controls, through per-theme saved values so theme defaults apply without losing player choices. (2026.10.02.1755)

	Client_Classic/Core.lua
		- Applied the selected Quest Name tooltip artwork after building custom quest hover details, including quests outside the tracked list, on Classic/SoD. (2026.10.02.2145)

	Client_Classic/QuestingModule.lua
		- Applied Quest Name tooltip artwork to tracked quest title, objective, and world-quest detail hovers on Classic/SoD. (2026.10.02.2145)

	Client_Classic/RQEFrame.lua
		- Tinted Quest Helper and Separate Focus scrollbar thumbs from the selected theme palette during creation and range updates, so Classic clients repaint them on live theme changes. (2026.10.02.1158)
		- Styled rendered step descriptions, fallback text, coordinate paragraphs, and Separate Focus rows with the selected Steps & Separate Focus font role, keeping authored inline colors and rich links intact on Classic/SoD. (2026.10.02.1443)
		- Installed the Separate Focus waypoint button's themed hover hooks after its tooltip scripts so the button glows on mouseover while retaining the opacity slider at rest on Classic/SoD. (2026.10.02.1610)
		- Distinguished Quest ID and Quest Name hover origins when applying their separate themed tooltip backgrounds in the Classic/SoD Helper. (2026.10.02.2145)

	Client_TBC/Config.lua
		- Routed both TBC Frame Settings background opacity sliders, including the standalone controls, through per-theme saved values so theme defaults apply without losing player choices. (2026.10.02.1755)

	Client_TBC/Core.lua
		- Applied the selected Quest Name tooltip artwork after building custom quest hover details, including untracked quests, on TBC Anniversary. (2026.10.02.2145)

	Client_TBC/QuestingModule.lua
		- Applied Quest Name tooltip artwork to tracked quest title, objective, and world-quest detail hovers on TBC Anniversary. (2026.10.02.2145)

	Client_TBC/RQEFrame.lua
		- Tinted Quest Helper and Separate Focus scrollbar thumbs from the selected theme palette during creation and range updates, so TBC clients repaint them on live theme changes. (2026.10.02.1158)
		- Styled rendered step descriptions, fallback text, coordinate paragraphs, and Separate Focus rows with the selected Steps & Separate Focus font role, keeping authored inline colors and rich links intact on TBC. (2026.10.02.1443)
		- Installed the Separate Focus waypoint button's themed hover hooks after its tooltip scripts so the button glows on mouseover while retaining the opacity slider at rest on TBC. (2026.10.02.1610)
		- Distinguished Quest ID and Quest Name hover origins when applying their separate themed tooltip backgrounds in the TBC Helper. (2026.10.02.2145)

	Config.lua
		- Registered Parchment Ivory, Scarlet Red, and Astral Ice in the shared font-color lookup tables and restored a red-through-violet selection order with pale and neutral colors at the end. (2026.10.02.1635)
		- Added theme-picture opacity sliders to both Frame Settings layout groups, letting players fade Quest Helper and Tracker artwork separately from their frame background opacity. (2026.10.02.1742)
		- Routed Retail Frame Settings and standalone background opacity controls through per-theme saved values and removed the frame-page picture sliders after moving them to Themes. (2026.10.02.1755)

	ConfigTheme.lua
		- Reorganized the shared configuration presentation into numbered sections for custom AceGUI controls, widget skinning, option composition, standalone settings lifecycle, and Blizzard Settings integration, then documented each previously uncommented named helper and constructor without changing executable behavior or order. (2026.10.02.1039)
		- Resolved settings section icons and the standalone window header through the Azure & Gold theme's named texture paths so its fixed configuration styling continues to load after the theme assets are renamed. (2026.10.02.1107)
		- Added Astral Ice to the shared color registry and a Quest Section Headers font group; the existing Window Headers group now describes theme-specific defaults, and every visible font role reflects and saves the selected theme's size, typeface, and color in both settings surfaces. (2026.10.02.1331)
		- Corrected the Quest Section Headers option-table delimiters so ConfigTheme.lua parses and the configuration UI and dependent addon startup paths load again. (2026.10.02.1340)
		- Sorted shared font color choices by their visible labels, including Astral Ice, and rebuilt their matching hex order so both settings interfaces show an alphabetical color menu. (2026.10.02.1417)
		- Added a 0–100% icon button border opacity slider to the Themes page, disabled for Basic and saving the selected non-Basic theme's value to the active profile. (2026.10.02.1417)
		- Added a shared Steps & Separate Focus size, typeface, and color group to Font Settings with theme-specific defaults and live focus reflow for each player selection. (2026.10.02.1443)
		- Removed the late Astral color registration and alphabetical re-sort so both Font Settings menus retain the shared spectrum-style order, including the two new Scarlet colors. (2026.10.02.1635)
		- Added a theme-specific background-picture selector and live artwork preview to Themes, and placed the separate picture opacity controls beside each frame's existing background opacity slider. (2026.10.02.1742)
		- Expanded the Themes picture selector to list all twelve labeled artwork choices under any non-Basic theme, supporting cross-theme comparison without replacing another theme's saved selection. (2026.10.02.1742)
		- Moved Helper and Tracker picture opacity sliders beside the Themes picture selector, reduced the artwork preview to a thumbnail, and displayed the full selected picture name and shorter dropdown labels to prevent truncation. (2026.10.02.1755)
		- Added a default-on background-picture checkbox to Themes and hid the selector, both picture opacity sliders, thumbnail, and selected-name line when unchecked so the Helper/Tracker previews move up automatically; the dropdown now lists only three pictures for the selected theme. (2026.10.02.1808)
		- Added gold-name and white-description tooltips to individual Tracker theme dropdown choices in both configuration views, anchored beside the open menu so players can inspect themes before selecting them. (2026.10.02.1840)
		- Replaced the selected-picture caption with the active theme's fixed default picture name and sized Helper/Tracker preview images from their screenshot aspect ratios so the updated tall Tracker captures are not stretched. (2026.10.02.1840)
		- Added separate dark-background and picture-opacity sliders for Quest ID, Quest Name, and literal Magic Button macro tooltips to the shared Themes page, including Blizzard AddOn Settings. (2026.10.02.2145)
		- Removed the ineffective dark-background sliders, relabeled the three remaining controls as tooltip picture opacity, and placed them in one row between the background-picture picker and its default caption in both Themes views. (2026.10.02.2200)
		- Added a shared tooltip-picture heading and wider gaps for the three slider controls; a small slider widget shows shorter on-page labels while AceConfig keeps each full option name and existing description in the hover tooltip. (2026.10.02.2216)
		- Appended the active theme's default percentage to the existing Icon Border, Helper picture, Tracker picture, Quest ID, Quest Name, and Magic Button slider hover descriptions using the theme default tables. (2026.10.02.2220)
		- Spaced the six opacity-slider default hints below their existing explanations, colored the hints pale blue, and shortened their wording to "Default: N%" while retaining the active theme's default value. (2026.10.02.2228)
		- Identified the custom short-label tooltip picture controls as Slider widgets for shared standalone and AddOn Settings skinning, matching the other Themes sliders without changing their labels, tooltips, or values. (2026.10.02.2230)

	Core.lua
		- Applied the selected Quest Name tooltip artwork to custom Retail quest details, including untracked quest names shown through chat links. (2026.10.02.2145)

	ProfileManager.lua
		- Reorganized profile application and frame-geometry safeguards beneath descriptive headers and documented the remaining internal geometry-restoration helper, preserving the guarded profile lifecycle and executable order. (2026.10.02.1039)

	QuestingModule.lua
		- Applied the active theme's accent colors to the Quest Tracker scrollbar, Delve tier flag, Torghast currency inset, and test scenario flag, and enabled the Torghast inset for every non-Basic theme so live theme changes keep scenario widgets coordinated. (2026.10.02.1158)
		- Recolored existing Quest Helper and Tracker objective progress bars through a weak frame registry when themes change, while retaining Basic's original colors. (2026.10.02.1201)
		- Updated the test scenario timer fill and Torghast currency field from the active palette during theme switches so preview cards match their live themed counterparts. (2026.10.02.1202)
		- Matched Retail World Quest row-title markup to the Medium Purple used by ordinary tracked quest titles, replacing its fixed gold without changing Classic or TBC difficulty coloring. (2026.10.02.1331)
		- Applied Quest Name tooltip artwork to Retail bonus, tracked, objective, and world-quest detail hovers while leaving unrelated tooltips native. (2026.10.02.2145)

	QuestTools.lua
		- Marked reusable filter and flyout rows for the shared hint styling so their hover descriptions match the tracker header controls without changing menu layout or selection behavior. (2026.10.01.1807)
		- Reorganized shared quest selection, filter menus, context menus, and reference links beneath descriptive headers, then documented every previously uncommented named helper and method while preserving tracking behavior and executable order. (2026.10.02.1039)

	RQE.toc
		- Updated version#. (2026.10.03.1807)

	RQE_ModelPreview.lua
		- Reorganized model and object preview state, viewport interaction, quest-context checks, frame construction, loading, and public entry points beneath descriptive headers, then documented every previously uncommented named function without changing preview behavior or executable order. (2026.10.02.1039)
		- Applied the selected theme's background, border, header accent, and title colors to the shared NPC/object preview at creation, on show, and on live theme changes, while retaining the established Azure & Gold appearance for Basic and Azure & Gold. (2026.10.02.1417)

	RQEDatabase.lua
		- Updated a few quests in Midnight (2026.10.03.0233)

	RQEFrame.lua
		- Tinted Quest Helper and Separate Focus scrollbar thumbs from the selected theme palette during creation and range updates, so Retail clients repaint them on live theme changes. (2026.10.02.1158)
		- Styled Retail step descriptions, fallback text, coordinate paragraphs, and Separate Focus rows from the shared theme font role, retaining explicit objective-count and entity-link colors and adapting coordblock height to chosen text size. (2026.10.02.1443)
		- Installed the Separate Focus waypoint button's themed hover hooks after its tooltip scripts so the button glows on mouseover while retaining the opacity slider at rest on Retail. (2026.10.02.1610)
		- Passed separate Quest ID and Quest Name categories into Retail Helper rich tooltip styling so each hover uses its own opacity settings. (2026.10.02.2145)

	RQEMacro.lua
		- Colored displayed macro-action titles Azure (#0057B8) and macro command lines Golden Yellow (#FFD700), routing Shift/debug and unresolved-macro bodies through the same wrapped renderer; Shift-hover now exposes a spell-backed macro array's body while normal item and spell tooltips retain their native detail. (2026.10.01.1807)
		- Lightened Magic Button macro-action titles and Cancel Aura labels to blue #2D8BD4 so they read clearly on the dark tooltip, while retaining Golden Yellow #FFD700 for macro command lines. (2026.10.01.1819)
		- Brightened macro-action titles and Cancel Aura labels to blue #3399FF and displayed macro commands to yellow #FFE600. (2026.10.01.1821)
		- Applied the selected Macro Body tooltip artwork only to RQE's wrapped literal macro text, including Shift-hover text, while item and spell details retain Blizzard's tooltip. (2026.10.02.2145)

	TrackerOrder.lua
		- Reorganized profile-specific tracker ordering, collapsed presentation, managed reflow, and renderer hooks beneath descriptive headers, then documented every previously uncommented named helper and method without changing layout behavior or executable order. (2026.10.02.1039)
		- Applied the selected theme's Quest Section Headers font before measuring each child-frame label, so size, typeface, and color choices remain visible and centered after tracker redraws. (2026.10.02.1331)
		- Marked tracker section collapse controls as eligible for the theme-specific button-border opacity setting while keeping their icon and click behavior intact. (2026.10.02.1417)

	UITheme.lua
		- Reorganized tracker theme definitions, native-state restoration, themed controls, layout, and lifecycle handling beneath descriptive headers, then documented every previously uncommented named helper and method while preserving theme behavior and executable order. (2026.10.02.1039)
		- Pointed Azure & Gold button and panel textures at their theme-prefixed files, and added theme-aware icon path resolution for controls, quest badges, and Magic Button actions so future non-Basic themes can supply their own icon prefix without changing semantic icon names. (2026.10.02.1107)
		- Registered Knights of the Round Table and Astral Cartographer with their own palettes, named panel/button/icon textures, and Themes tab previews; added separate profile card-style groups that currently inherit Azure & Gold defaults and choices. (2026.10.02.1158)
		- Reapplied panel-border textures and palette-driven button, search-field, and location colors on theme selection so existing controls change appearance without a reload or geometry reset. (2026.10.02.1158)
		- Triggered immediate recoloring of existing objective progress bars during saved-theme application so helper and tracker content keeps pace with the selected palette. (2026.10.02.1201)
		- Added Astral Cartographer-specific optical offsets that move the header waypoint target icon right and the Separate Focus compass left and down, preserving the button borders and other themes' alignment. (2026.10.02.1212)
		- Moved the Astral Cartographer header waypoint target one pixel left and the Separate Focus compass one pixel right and one pixel down after in-game alignment review. (2026.10.02.1216)
		- Enlarged the Astral Cartographer Show All, Completed, Hide Completed, Zone, and Filter header glyphs and applied additive blending at tracker-button size, preserving the existing Minimize and Close treatment and resetting the blend on other themes. (2026.10.02.1222)
		- Reduced those five Astral Cartographer tracker glyphs to a consistent inner inset after in-game review, restoring dark separation from each button rim while retaining additive visibility and unchanged button dimensions. (2026.10.02.1229)
		- Cropped only the rendered Astral Cartographer Show All, Completed, Hide Completed, Zone, and Filter header icons toward their action symbols, keeping their existing source artwork, 19-pixel inset, and button dimensions while restoring full texture coordinates for other themes. (2026.10.02.1236)
		- Shifted only Astral Cartographer's Show All tracker glyph two pixels left and Campaign quest badge two pixels down, leaving button frames, other badges, and other themes' icon positions intact. (2026.10.02.1246)
		- Added per-profile, per-theme font banks with defaults for each font role, preserving prior global choices during migration while assigning Astral Ice to Astral Cartographer's window and quest-section headers; live theme and profile changes now update both frame titles and existing section labels without altering frame settings or alignment. (2026.10.02.1331)
		- Kept active textSettings separate from the theme font bank so AceDB's profile-default cleanup cannot erase saved role tables; rebuilt omitted font fields from the selected theme's defaults before the existing configuration refresh, preventing nil header settings on login and profile changes. (2026.10.02.1347)
		- Made the saved theme bank authoritative on fresh login/profile activation and synchronized the working textSettings copy only during the active session, preserving per-theme choices even when AceDB fills or removes values equal to its global defaults. (2026.10.02.1351)
		- Treated a newly recreated theme bank as a fresh activation even when a profile resets in place, retaining Astral Cartographer's icy default headers after profile reset. (2026.10.02.1352)
		- Ordered the theme picker as Basic, Astral Cartographer, Azure & Gold, and Knights of the Round Table, preserving Azure & Gold as the fallback for new profiles. (2026.10.02.1417)
		- Added per-profile, per-theme button-surround opacity with 100% defaults for non-Basic themes, applying it to marked Helper, Tracker, quest badge, and section controls without dimming their icon artwork or affecting Basic and excluded text/Magic buttons; refreshes live and after combat. (2026.10.02.1417)
		- Refreshed the shared NPC/object viewer palette during theme and profile changes so an open preview updates without a reload. (2026.10.02.1417)
		- Set Astral Ice as the Astral Cartographer default for Quest IDs and Quest Names in new theme font banks while preserving existing profile color choices. (2026.10.02.1417)
		- Added a profile-saved Steps & Separate Focus font role with existing cream text defaults for Basic, Azure & Gold, and Knights and Astral Ice for Astral Cartographer; live font refresh styles existing text and rich-link hit regions. (2026.10.02.1443)
		- Changed Astral Cartographer's button surround default to 20%, kept supertracked quest badge surrounds and glows at 100%, and made hover/pressed borders glow fully before returning to the slider value; normal blending reduces the baked rim brightness in the first two Astral tracker icons. (2026.10.02.1443)
		- Drove marked icon buttons' hover and pressed texture alpha from actual pointer state, hiding both state layers at rest so a 0% slider value fully removes their square surround while hover still shows the full border. (2026.10.02.1458)
		- Remeasured and resized visible Quest Helper step lines during font-role refresh so size changes update wrapping and spacing before the scroll extent is recalculated. (2026.10.02.1500)
		- Set Astral Cartographer's default cards to Frostwind Rush, Waystone, Crystal Seam, Soulglass, Moonlit Passage, and Azure Waygate for their respective scenario types, preserving each profile's explicit card selections. (2026.10.02.1520)
		- Shifted only Knights of the Round Table's Remove Waypoints, Contribution editor, Close, W, Separate Focus waypoint, Tracker filter, and Campaign badge glyphs within their existing button borders; both header Close buttons share the same adjustment. (2026.10.02.1552)
		- Assigned Dark Orange window headers, Canary step/focus text, and Cream Can quest descriptions as Knights of the Round Table font defaults; migrated matching old default colors in existing theme banks while preserving distinct player selections. (2026.10.02.1552)
		- Set Knights of the Round Table's six card defaults to Dawn Run, Champion's Forge, Battleworn Aegis, Companion's Banner, Ember Sprint, and Mawbound Chains without changing other themes or saved profile selections. (2026.10.02.1552)
		- Added Carnation Pink defaults for Knights of the Round Table Quest IDs and Quest Names, including a separate migration that updates only old yellow defaults in existing theme banks and preserves custom colors. (2026.10.02.1554)
		- Set Knights of the Round Table's button surround default to 45% without replacing per-profile opacity choices. (2026.10.02.1603)
		- Replaced the Knights Quest Helper and Tracker preview textures with the selected screenshots and updated their visible crop dimensions so both display at their original proportions in Themes. (2026.10.02.1603)
		- Changed Knights Quest ID and Quest Name defaults from Carnation Pink to Cream Can; migrated only the prior default colors in saved theme banks, leaving distinct player selections unchanged. (2026.10.02.1603)
		- Registered Scarlet Crusade with its own palette, panel and button textures, Themes previews, aligned heraldic glyphs, and profile-specific scenario card defaults; placed it alphabetically after Knights while keeping Basic first and Azure & Gold as the fallback. (2026.10.02.1643)
		- Set Scarlet's parchment font defaults and Canary step text, changed Basic and Azure & Gold step defaults to Canary, and migrated only their old default step colors in saved theme banks while preserving custom selections and Astral's icy default. (2026.10.02.1643)
		- Shifted Scarlet's live accent from parchment to gold and brightened its light control tint so frames, location lines, search controls, and progress borders read as scarlet, gold, and white together. (2026.10.02.1643)
		- Kept Scarlet Red as the primary live accent while brightening its highlight red and yellow-gold palette values; the revised Scarlet border and button textures preserve dark enamel with brighter red details and pure-white metal catches. (2026.10.02.1655)
		- Set Scarlet Crusade font defaults to Golden Yellow window headers and quest names, Cream Can section headers and descriptions, Parchment Ivory quest IDs and directions, and Canary step/focus text; migrated only matching prior default colors in existing Scarlet font banks. (2026.10.02.1706)
		- Changed Scarlet Crusade's default icon button border opacity from 100% to 5% while retaining each profile's explicitly saved slider choice. (2026.10.02.1706)
		- Set Scarlet Crusade's timed, heroic, normal, follower, Delve, and Torghast card defaults to Astral Clock, Azure Waygate, Battleworn Aegis, Battleworn Aegis, Gilded Slate, and Runic Relay while preserving explicit profile selections. (2026.10.02.1710)
		- Updated Scarlet Crusade's Quest Helper and Tracker preview crop dimensions to match the supplied screenshots, replacing the initial generated concepts in Themes without stretching them. (2026.10.02.1710)
		- Registered three background pictures for each non-Basic theme, saved each theme's selected picture and independent Helper/Tracker picture opacity per profile, and placed aspect-preserving artwork behind frame content while restoring Basic's native background. (2026.10.02.1742)
		- Allowed saved picture IDs to resolve from the full twelve-image catalog while retaining each theme's own first picture as its fallback default. (2026.10.02.1742)
		- Added theme-specific frame background opacity values with migration of an existing custom active-theme value, retained Basic's legacy opacity, and set the requested starting pictures and Helper/Tracker picture and background opacity defaults for Astral Cartographer, Azure & Gold, Knights of the Round Table, and Scarlet Crusade. (2026.10.02.1755)
		- Saved each theme's background-picture enabled state per profile with an enabled default, hid its live picture immediately when unchecked, and restricted selected picture IDs to the active theme's three choices while retaining the saved selection and opacity for later re-enabling. (2026.10.02.1808)
		- Migrated only legacy Helper or Tracker background opacity values that differ from the old 55% default, allowing the other frame to receive its new theme default independently. (2026.10.02.1811)
		- Updated default Helper/Tracker picture opacity to 20%/30% for Azure & Gold, 20%/35% for Astral Cartographer, and 15%/15% for Knights of the Round Table, preserving saved profile values and Scarlet Crusade's existing defaults. (2026.10.02.1820)
		- Updated the eight non-Basic Helper/Tracker preview crop dimensions to match the supplied replacement screenshots, including the newer Azure & Gold pair, for correct Themes display in both settings views. (2026.10.02.1840)
		- Changed Azure & Gold's default icon button border opacity to 55% while retaining any explicit profile-saved slider value. (2026.10.02.1840)
		- Added per-profile, per-theme Quest ID, Quest Name, and Macro Body tooltip opacity banks with 90% dark-background and 70% picture defaults, rendering the current theme picture over either NineSlice or legacy tooltip fills with aspect-preserving crop and restoring GameTooltip when cleared or hidden. (2026.10.02.2145)
		- Set picture-opacity defaults to 60%/60%/15% for Scarlet, 80%/80%/45% for Knights, 35%/35%/45% for Azure & Gold, and 45%/45%/55% for Astral across Quest ID, Quest Name, and Macro Body tooltips; retained saved picture strengths and stopped altering the native dark tooltip fill. (2026.10.02.2200)


12.1.0.13 (2026.10.01)

	**HIGHLIGHTS**
		- Quest steps can show the live number of objectives remaining in colored text, updating as Blizzard reports progress.
		- Azure & Gold now gives timed scenarios, Torghast, and untimed scenarios distinct stage artwork while preserving Blizzard's live widgets and tooltips; Torghast's skull sits clear of the border.
		- Azure & Gold gives the Delve tier flag a blue tint to match its new lapis stage artwork.
		- Azure & Gold Delve stages now keep their artwork after reloading inside a Delve and center the stage card within its header.
		- The Delve tier flag now has a visible gold edge around its blue center.
		- Azure & Gold untimed stage cards now fit between their gold side rails without crowding the scenario title, and Delve flags have a brighter gold outline.
		- Azure & Gold timed scenario cards now fill more of the header width and sit more evenly between its gold bars while keeping the live countdown and text at their original size.
		- Azure & Gold timed scenario cards now sit higher within their header to reduce the gray space above the timer.
		- Azure & Gold timed scenario cards now sit closer to the scenario title while keeping the countdown and progress bar unchanged.
		- Timed scenario artwork and positioning now follow the visible stage timer even when the widget-set countdown lookup misses it.
		- Azure & Gold Torghast stages now fill more of the header and show Phantasma on a distinct lighter field.
		- Mythic 0 and Mythic+ dungeons keep Blizzard's stage artwork, and the keystone countdown keeps its stock backdrop in Azure & Gold.
		- Follower, Normal, Heroic, Mythic, and Mythic+ dungeons now show a Blizzard-style dungeon name card instead of a duplicate stage label, while active keystone runs keep their countdown visible.
		- Dungeon name cards now sit higher within their headers, leaving more even space above and below the Blizzard artwork.
		- Azure & Gold now gives Follower, Normal, and Heroic dungeons separate name-card artwork while Mythic 0 and Mythic+ keep the Blizzard card and live key timer.
		- Follower, Normal, and Heroic dungeon cards now show matching difficulty badges; Normal and Heroic use Blizzard-style difficulty tooltips, and Follower shows a fixed Follower Dungeon tooltip.
		- Dungeon difficulty badges now sit closer to the card's gold top border and accept mouseover so their tooltips can appear in the tracker.
		- The tracker now switches between Basic and Azure & Gold from a Themes page with a preview, applying the chosen look without a reload or after combat ends.
		- Switching to Basic now restores its original frame backgrounds, simple section headers, and quest row borders without a reload.
		- Azure & Gold now shows the section border around tracked achievements, and Basic keeps its plain quest section borders after switching themes.
		- The Quest Tracker filter menu now offers "Track Quests not in DB" below Quest Line when RQE Contribution is loaded, on every supported WoW client.
		- Tracking quests missing from the DB now saves the selection; SoD and TBC show those quests through RQE's virtual tracker without using Blizzard's limited quest watches.
		- Choosing the missing-DB filter after a tracker search now replaces the search result and clears its stale Restore action.
		- With RQE Contribution loaded, "Track Quests Missing Both DBs" prints and tracks only visible quests missing from both databases, saving after the tracker repopulates and keeping current tracking when none are found.
		- The quest filter now uses compact flyouts with quest counts and one-click tracking choices, including Instance, Incomplete, and Ready for turn-in.
		- More filters groups zone, type, and quest-line choices; automatic zone tracking and Restore previous tracking are easy to reach while RQE keeps its existing proximity sorting.
		- Contribution filters now share one flyout that appears only when RQE Contribution is loaded.
		- Nested filter lists continue outward and offer Back navigation when another column would overlap the main menu.
		- Wowhead and Warcraft Wiki links open focused and fully selected for Ctrl+C, with quest-name headers, movable windows, an X button, and Escape closure.
		- NPC previews now center creatures horizontally and vertically in the existing window while preserving object previews and manual pan/zoom.
		- Toggling Auto-track current zone now keeps the filter menu open, updates its checkmark immediately, and retains the menu scroll position.
		- The Quest Helper Search Frame now closes with Escape whether or not its input is focused, and its search button reopens it on the next click.
		- Quest hovers in the Helper and Tracker now place available Warband completion beneath the title, omit redundant Status lines, keep clear section spacing, and show Quest ID at the lower right; chat-link tooltips keep their existing presentation.
		- Quest hovers now finish displaying their details and Quest ID while in a raid group.
		- Task and world quest hovers now show reputation reward choices, including Warband reputation, while preserving other rewards and chat-link tooltips.
		- Right-click menus in the Quest Helper and Quest Tracker now use compact flyouts that follow the selected tracker theme and keep their existing actions.
		- Contribution actions now sit in a right-click flyout, while Open Sandbox stays first whenever it is available.
		- Quest right-click menus can show optional companion-addon actions beside the built-in quest links.
		- Themes now show large, cropped Quest Helper and timed scenario Tracker examples for Basic and Azure & Gold in both settings windows.
		- Theme examples are smaller and evenly spaced, with each heading staying beside its screenshot as the settings window narrows.
		- The standalone Themes page can now scroll through both examples when they appear side by side.
		- Azure & Gold now offers separate, previewable card styles for Timed Scenarios, Heroic, Normal, and Follower Dungeons, Delves, and Torghast, with an individual default reset for each.
		- Card style choices stay with the current profile when switching between Basic and Azure & Gold; dungeon difficulty badges and their tooltips remain in place.
		- Gilded Slate is the default Azure & Gold Delves card style for new profiles and the Delves Reset button.
		- Delve stage cards now sit more evenly between the scenario header's left and right borders across all three styles.
		- The Delves card now uses the horizontal position confirmed in game after the first adjustment.
		- Scenario cards now keep their alignment when entering an activity or advancing stages, without requiring a reload.
		- Azure & Gold Delve cards now center on first entry as well as after stage changes, without a reload.
		- Void Strike and other scenarios without a native stage card now show readable stage text inside the Azure & Gold header, with long event names given room to stay on one line.
		- Azure & Gold untimed scenario event names now sit within the gold border, with clearer spacing between the event, stage number, and stage objective.
		- Azure & Gold offers more card artwork choices for timed scenarios, Follower, Normal, and Heroic dungeons, Delves, and Torghast while keeping the existing card layout and difficulty tooltips.
		- Azure & Gold adds Hourglass Sands, Frostwind Rush, and Eclipse Mantle for timed scenarios, Runic Relay for Torghast, and Ember Sprint for Delves.
		- Azure & Gold now starts with Gathered Camp for Follower dungeons, Moonlit Passage for Normal dungeons, Sunward Citadel for Heroic dungeons, and Veiled Souls for Torghast; card style menus list their choices alphabetically.
		- Torghast's full scenario name now stays on one readable line above its stage card in both Basic and Azure & Gold, including after tracker resizing.
		- With RQE Contribution loaded, the tracker right-click menu can preview Follower, Normal, Heroic, and Mythic-0 dungeon cards, Torghast, Timed Scenarios, and Delves while changing themes and card styles outside those activities.
		- The Superbloom test card starts a 10:33 countdown with a fixed brown bar; turning off Test Scenario Cards restores the live scenario card or hides the scenario child outside scenarios.
		- Hourglass Sands is now the default Azure & Gold Timed Scenario card style for new profiles and Reset.
		- Live Azure & Gold Delve artwork sits slightly higher and extends farther toward its lower gold border without shifting the tier flag, title, or story icon.
		- Leaving an outdoor scenario now moves the next visible tracker section into place as soon as the scenario card disappears.

	Buttons.lua
		- Kept native button borders available when Azure & Gold is active and refreshed their visibility on theme changes, so switching back to Basic restores the original controls. (2026.09.28.2251)
		- Added the Contribution-only "Track Quests not in DB" filter as the last main-menu item, checking addon load state each time the menu opens and reusing the existing cross-client quest-log tracking action. (2026.09.29.1050)
		- Added "Track Quests Missing Both DBs" directly beneath the existing missing-DB option when Contribution and its scan-and-track function are loaded, delegating to the printed scan and native/virtual watch replacement action shared by all client menus. (2026.09.29.1703)
		- Replaced the large framed filter panel and duplicate submenu mixins with the existing filter-button launcher for the shared compact flyouts, retaining the tracker header icon and tooltip. (2026.09.29.2233)

	Client_Classic/Config.lua
		- Replaced the Classic reload-only theme checkbox with a Themes tab and settings opener, using the shared picker and saved named theme. (2026.09.28.2300)

	Client_Classic/Core.lua
		- Formatted opt-in remaining-count tokens in the Classic/SoD step list when objective progress changes. (2026.09.28.1627)
		- Compared the actual fulfilled and required snapshot fields so progress changes refresh the step list even if Blizzard's objective wording stays the same. (2026.09.28.1633)
		- Registered the shared Themes page in Classic AddOn Settings so Classic profiles can use the same live tracker picker. (2026.09.28.2300)
		- Routed profile and slider opacity updates through the active tracker theme so Azure & Gold keeps its charcoal tint and Basic keeps its native black tint. (2026.09.28.2314)
		- Changed TrackQuestsNotInDB to rebuild the Classic/SoD tracker with persistent RQE virtual watches, reset prior filter views, refresh the frame, and save only after the missing quests have been selected, avoiding Blizzard's quest-watch limit. (2026.09.29.1057)
		- Cleared active tracker search results and disabled their stale Restore action when the missing-DB filter takes over the Classic/SoD virtual tracker. (2026.09.29.1100)
		- Removed the separate Classic/SoD Wowhead and Warcraft Wiki popups and unused chat-message clipboard listener; QuestTools now owns focus, full-text selection, moving, quest-name headers, X close, and Escape. (2026.09.29.2233)

	Client_Classic/QuestingModule.lua
		- Added the explicit quest-menu selection as a Classic/SoD virtual tracker source below search-result precedence, suppressing unrelated native and virtual sources even for an empty selection while retaining the existing proximity comparator and search matching. (2026.09.29.2233)
		- Removed the duplicate character Status section from Classic/SoD tracker quest-title and objective hovers and called the shared capability-aware Warband header; preserved level prefixes, description, Next Step, objectives, rewards and reward spells, and used right-column Quest ID footers for normal, world-quest and bonus-objective hovers without changing tooltip theme styling. (2026.09.30.0013)
		- Made raid groups skip only party-progress lines in the Classic/SoD tracker quest hover builders so the footer and tooltip display still complete. (2026.09.30.0013)
		- Added the frame-hover-only reputation-choice opt-in to the shared-shaped Classic/SoD reward builder and its task/world path, delegating reward identification to RQE.API; the native legacy reward branch and its quest-log selection/restoration remain unchanged, and default chat reward calls do not opt in. (2026.09.30.0035)
		- Routed the Classic/SoD tracker background and quest right-click menus through the shared themed flyout, marking Contribution-only tracking and diagnostics for the nested Contribution list while retaining each quest action, condition, and callback. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the Classic/SoD tracker quest menu, passing the clicked quest ID to registered companion actions without changing the built-in links. (2026.09.30.1044)

	Client_Classic/RQEFrame.lua
		- Resolved the remaining objective count in the Classic/SoD focus step so its colored description follows live progress. (2026.09.28.1627)
		- Added focused-input and global Escape closure for the Classic/SoD Search Frame through a live UISpecialFrames alias; restored the pooled AceGUI input handler, cleared the alias and frame reference on close, synchronized the search-button state, and released the visible widget when toggled off. (2026.09.29.2347)
		- Applied the shared Warband-capability check below the Classic/SoD helper hover title and removed the character and searched-quest Status rows; retained the level prefix, descriptions, DB fallbacks, objectives, rewards and current-step help, normalized section spacing, and right-aligned the Quest ID footer without adding unavailable Warband data. (2026.09.30.0013)
		- Skipped only party progress in raid groups instead of exiting the Classic/SoD helper tooltip, allowing its footer and display to complete. (2026.09.30.0013)
		- Opted the Classic/SoD helper quest hover into the capability-guarded reputation-choice reward call while keeping native legacy rewards unchanged. (2026.09.30.0035)
		- Routed both Classic/SoD Quest Helper right-click menus through the shared themed flyout, marking Contribution-only tools, controls, and tracking actions for the nested list while leaving the gated Open Sandbox action at the root. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the Classic/SoD Quest Helper quest menu, passing its displayed quest ID while leaving the other frame menu unchanged. (2026.09.30.1044)

	Client_Classic/WaypointManager.lua
		- Resolved remaining-count tokens in Classic/SoD waypoint descriptions and titles so raw tokens do not appear on the map. (2026.09.28.1627)

	Client_TBC/Config.lua
		- Replaced the TBC Anniversary reload-only theme checkbox with a Themes tab and settings opener, using the shared picker and saved named theme. (2026.09.28.2300)

	Client_TBC/Core.lua
		- Formatted opt-in remaining-count tokens in the TBC Anniversary step list when objective progress changes. (2026.09.28.1627)
		- Compared the actual fulfilled and required snapshot fields so progress changes refresh the step list even if Blizzard's objective wording stays the same. (2026.09.28.1633)
		- Registered the shared Themes page in TBC Anniversary AddOn Settings so TBC profiles can use the same live tracker picker. (2026.09.28.2300)
		- Routed profile and slider opacity updates through the active tracker theme so Azure & Gold keeps its charcoal tint and Basic keeps its native black tint. (2026.09.28.2314)
		- Changed TrackQuestsNotInDB to rebuild the TBC Anniversary tracker with persistent RQE virtual watches, reset prior filter views, refresh the frame, and save only after the missing quests have been selected, avoiding Blizzard's quest-watch limit. (2026.09.29.1057)
		- Cleared active tracker search results and disabled their stale Restore action when the missing-DB filter takes over the TBC Anniversary virtual tracker. (2026.09.29.1100)
		- Removed the separate TBC Anniversary Wowhead and Warcraft Wiki popups and unused chat-message clipboard listener; QuestTools now owns focus, full-text selection, moving, quest-name headers, X close, and Escape. (2026.09.29.2233)

	Client_TBC/QuestingModule.lua
		- Added the explicit quest-menu selection as a TBC Anniversary virtual tracker source below search-result precedence, suppressing unrelated native and virtual sources even for an empty selection while retaining the existing proximity comparator and search matching. (2026.09.29.2233)
		- Removed the duplicate character Status section from TBC Anniversary tracker quest-title and objective hovers and called the shared capability-aware Warband header; retained level prefixes, description, Next Step, objectives, rewards and reward spells, and used right-column Quest ID footers for normal, world-quest and bonus-objective hovers without changing tooltip theme styling. (2026.09.30.0013)
		- Made raid groups skip only party-progress lines in the TBC Anniversary tracker quest hover builders so the footer and tooltip display still complete. (2026.09.30.0013)
		- Added the frame-hover-only reputation-choice opt-in to the shared-shaped TBC Anniversary reward builder and its task/world path, delegating reward identification to RQE.API; the native legacy reward branch and its quest-log selection/restoration remain unchanged, and default chat reward calls do not opt in. (2026.09.30.0035)
		- Routed the TBC Anniversary tracker background and quest right-click menus through the shared themed flyout, marking Contribution-only tracking and diagnostics for the nested Contribution list while retaining each quest action, condition, and callback. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the TBC Anniversary tracker quest menu, passing the clicked quest ID to registered companion actions without changing the built-in links. (2026.09.30.1044)

	Client_TBC/RQEFrame.lua
		- Resolved the remaining objective count in the TBC Anniversary focus step so its colored description follows live progress. (2026.09.28.1627)
		- Added focused-input and global Escape closure for the TBC Anniversary Search Frame through a live UISpecialFrames alias; restored the pooled AceGUI input handler, cleared the alias and frame reference on close, synchronized the search-button state, and released the visible widget when toggled off. (2026.09.29.2347)
		- Applied the shared Warband-capability check below the TBC Anniversary helper hover title and removed the character and searched-quest Status rows; preserved the level prefix, descriptions, DB fallbacks, objectives, rewards and current-step help, normalized section spacing, and right-aligned the Quest ID footer without adding unavailable Warband data. (2026.09.30.0013)
		- Skipped only party progress in raid groups instead of exiting the TBC Anniversary helper tooltip, allowing its footer and display to complete. (2026.09.30.0013)
		- Opted the TBC Anniversary helper quest hover into the capability-guarded reputation-choice reward call while keeping native legacy rewards unchanged. (2026.09.30.0035)
		- Routed both TBC Anniversary Quest Helper right-click menus through the shared themed flyout, marking Contribution-only tools, controls, and tracking actions for the nested list while leaving the gated Open Sandbox action at the root. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the TBC Anniversary Quest Helper quest menu, passing its displayed quest ID while leaving the other frame menu unchanged. (2026.09.30.1044)

	Client_TBC/WaypointManager.lua
		- Resolved remaining-count tokens in TBC Anniversary waypoint descriptions and titles so raw tokens do not appear on the map. (2026.09.28.1627)

	Config.lua
		- Replaced the old reload-only theme checkbox with a Themes tab in the standalone window and a direct opener for the Blizzard settings page. (2026.09.28.2251)

	ConfigTheme.lua
		- Added a shared theme dropdown and adjacent changing preview while keeping both configuration surfaces on their established styling. (2026.09.28.2251)
		- Sized the picker previews for tracker header artwork so the two choices show recognizable theme chrome beside the dropdown. (2026.09.28.2300)
		- Replaced the small header sample with paired Quest Helper and timed scenario Tracker screenshot previews, placed the selected theme description below the dropdown, and shared the layout between the standalone and Blizzard settings pages. (2026.09.30.1132)
		- Grouped each theme preview heading, divider, and screenshot into a top-aligned AceGUI card that wraps as one unit; reduced both screenshot slots to 80% of their former sizes and centralized those dimensions so future themes display uniformly in both settings windows. (2026.09.30.1211)
		- Gave both preview cards a shared Flow alignment offset based on the taller screenshot, so AceGUI measures the full side-by-side row and the standalone Themes scroll frame includes the Tracker example. (2026.09.30.1227)
		- Added six ordered Azure & Gold card-style groups to the shared Themes options, each with only its activity's choices, an adjacent scaled artwork preview, and a reset button naming its own default; the compact preview widget reports its height for the standalone scroll layout. (2026.09.30.1402)
		- Sorted each activity's card-style dropdown by its displayed style name without changing the card registry, selected artwork, preview, or per-activity Reset action. (2026.09.30.1737)

	Core.lua
		- Formatted opt-in remaining-count tokens in the Retail/Forever step list when objective progress changes. (2026.09.28.1627)
		- Compared the actual fulfilled and required snapshot fields so progress changes refresh the step list even if Blizzard's objective wording stays the same. (2026.09.28.1633)
		- Registered the new Themes page under Blizzard AddOn Settings so it appears beside the existing RQE settings pages. (2026.09.28.2251)
		- Routed profile and slider opacity updates through the active tracker theme so changing opacity does not overwrite Azure & Gold's charcoal backdrop. (2026.09.28.2314)
		- Saved the Retail/Forever watched-quest selection after TrackQuestsNotInDB finishes its delayed quest-log scan and adds the matching Blizzard quest watches. (2026.09.29.1057)
		- Cleared active tracker search state when choosing the missing-DB filter on Retail/Forever so Restore cannot replace the newly saved watched-quest selection. (2026.09.29.1100)
		- Removed the separate Retail/Forever Wowhead and Warcraft Wiki popups and unused chat-message clipboard listener; QuestTools now owns the movable focused dialog instead of requiring the Highlight Text button. (2026.09.29.2233)
		- Kept the quest tracker visible for the Retail Contribution-only scenario-card preview even when the profile normally hides an empty tracker, while preserving the manual close rule and ordinary visibility behavior after preview ends. (2026.09.30.1815)

	EventManager.lua
		- Preserved an active scenario-card preview through scenario and zone UI refreshes and skipped live scenario content updates while preview is selected; ordinary scenario rendering resumes when the preview checkbox is cleared. (2026.09.30.1815)

	ProfileManager.lua
		- Applied each profile's tracker theme during profile restoration and refreshed the Themes page when profiles change, without requiring a UI reload. (2026.09.28.2251)

	QuestingModule.lua
		- Applied theme-specific timer, Torghast, or untimed artwork to RQE's native scenario stage widget after Blizzard updates it, preserving live countdowns, currencies, icons, and tooltip hit regions while leaving Blizzard artwork intact when the theme is off. (2026.09.28.1719)
		- Moved only the themed Torghast skull decoration inward from the stage widget border without repositioning the native widget or its other controls. (2026.09.28.1719)
		- Recolored the native Delve tier flag for Azure & Gold while retaining its tier text and tooltip frame. (2026.09.28.1725)
		- Styled live scenario widgets already present when the saved theme loads, then installed late-loaded Blizzard widget hooks so Delve artwork remains themed after reloading inside a scenario. (2026.09.28.1737)
		- Raised only untimed, non-Torghast stage widgets in Azure & Gold to center their artwork within the Scenario Child header without moving timed or Torghast stages or changing unthemed layouts. (2026.09.28.1737)
		- Tinted the native Delve flag gold and layered a smaller blue atlas copy beneath its tier text, making the border distinct from the lapis background while preserving the native tooltip frame and its layout. (2026.09.28.1737)
		- Lowered and shortened only the themed untimed stage artwork, widened it within the header rails, and compensated for the widget container's right alignment so the card is centered without changing timer or Torghast widgets. (2026.09.28.1752)
		- Added a shaped additive gold overlay and a small top-edge highlight to the Delve tier flag so its outline and lower V read clearly without enlarging the V or replacing Blizzard's tooltip frame. (2026.09.28.1752)
		- Widened only the themed timed stage backdrop symmetrically and raised its native widget slightly to reduce gray margins while leaving countdown text, progress fill, widget height, and Torghast styling unchanged. (2026.09.28.1805)
		- Raised the timed, non-Torghast stage widget a further six UI units to balance the gray margins above and below the artwork without changing its width or timer layout. (2026.09.28.1808)
		- Raised the themed timed, non-Torghast stage widget eight more UI units after in-game comparison showed excess gray space above the timer card. (2026.09.28.1811)
		- Used the visible stage widget's own timer state when choosing timed placement and suppressing RQE's duplicate clock, so a missed widget-set countdown cannot leave the card at the untimed/default offset. (2026.09.28.1814)
		- Widened and raised only the Azure & Gold Torghast backdrop inside the header rails while keeping Blizzard's floor label, currencies, skull, and tooltip hit regions at their native positions. (2026.09.28.1837)
		- Added a lighter slate inset behind the rightmost live Torghast currency, reanchoring it after Blizzard updates the currency frames so the icon and count stay readable without replacing their tooltip controls. (2026.09.28.1837)
		- Preserved Blizzard's scenario stage art and native placement in Mythic 0 or challenge dungeon instances by checking the party difficulty ID and live challenge state instead of the broader Mythic+ availability flag. (2026.09.28.1905)
		- Kept the existing Mythic+ clock and affix panel on Blizzard's stock tooltip backdrop in themed mode so its countdown remains visible without custom Azure & Gold panel artwork. (2026.09.28.1905)
		- Kept native Blizzard scenario widget artwork and placement for every party dungeon, including follower, Normal, Heroic, Mythic 0, and Mythic+; the party instance type distinguishes these from Delves, Torghast, and outdoor scenarios even when IsMythicPlusActive is true. (2026.09.28.1925)
		- Replaced the text-only dungeon stage fallback with a name card using Blizzard's texture-kit tracker header atlas and a default atlas fallback, while retaining the dungeon objectives below it. (2026.09.28.1925)
		- Placed the existing live keystone clock beneath the dungeon name card and expanded only dungeon header height so an active key timer and affix controls remain visible. (2026.09.28.1925)
		- Raised the Blizzard-style name card eight UI units in all party dungeons to balance the space inside the header without changing card size, objective text, or the keystone timer layout. (2026.09.28.1930)
		- Applied the selected Guided Expedition, Arcane Map, and Obsidian Crest card textures only at Follower (205), Normal (1), and Heroic (2) difficulties when Azure & Gold is enabled, leaving the shared card placement and live dungeon-name text unchanged. (2026.09.28.1957)
		- Kept the Blizzard dungeon atlas for Mythic 0, challenge difficulty, active challenge maps or timers, and disabled themes so the keystone countdown path stays visible and separate from the non-Mythic artwork. (2026.09.28.1957)
		- Added Blizzard atlas difficulty badges to the themed Follower, Normal, and Heroic dungeon name cards at a responsive upper-right position, preserving the approved card anchors and reserving text space beside each badge. (2026.09.28.2016)
		- Matched Blizzard's localized difficulty and player-count tooltip formatting for Normal and Heroic badge hover; gave Follower a Normal-style badge with a fixed Follower Dungeon and 5 Players tooltip, while hiding badges on Mythic cards. (2026.09.28.2016)
		- Raised the shared Follower, Normal, and Heroic badge position toward the card's upper gold border, and lifted its mouse target above the tracker scroll frame so the Follower tooltip and the other badge tooltips receive hover events. (2026.09.28.2024)
		- Preserved Blizzard scenario widget artwork and geometry before applying Azure & Gold, then restored native stage art, Delve flag colors, and Torghast decoration when Basic is selected. (2026.09.28.2251)
		- Updated Retail/Forever quest-title and objective hovers to show only the supported Warband row beneath the title, removing the standalone character Status section while retaining description, Next Step, objective colors and reward/spell details; applied the same header and right-column Quest ID footer to world-quest and bonus-objective hovers using the existing GameTooltip styling. (2026.09.30.0013)
		- Changed the normal quest hover party-progress guards to exclude raids without returning from the tooltip builder, so the right-aligned Quest ID and final Show call remain available in raid groups. (2026.09.30.0013)
		- Added only missing reputation currency choices to the Retail/Forever task/world reward path before its early return, using RQE.API.GetQuestReputationChoiceRewards and RQE's existing choice heading, icons, amount formatting and quality colors. Frame hovers pass an optional opt-in argument; two-argument chat calls, ordinary choice handling, XP, money, items, spells, major-faction rewards and selected-quest restoration keep their existing behavior. (2026.09.30.0035)
		- Routed the Retail/Forever tracker background and quest right-click menus through the shared themed flyout, marking Contribution-only tracking and diagnostics for the nested Contribution list while retaining each quest action, condition, and callback. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the Retail/Forever tracker quest menu, passing the clicked quest ID to registered companion actions without changing the built-in links. (2026.09.30.1044)
		- Resolved the selected profile artwork for Torghast, Delve, timed scenario, and Follower/Normal/Heroic dungeon cards through the card-style registry while retaining their existing placement, live widget content, difficulty badges, tooltip targets, and native Mythic artwork. (2026.09.30.1402)
		- Shifted only the themed Delve stage widget 20 UI units right to balance its visible margins; Follower, Normal, Heroic, Mythic, Torghast, and timed scenario anchors remain on their existing placement paths. (2026.09.30.1418)
		- Applied the in-game-tested Delve X correction by removing its extra negative 12-unit category offset; the card now uses only the existing half-width inset, leaving other scenario and dungeon anchors unchanged. (2026.09.30.1424)
		- Reconciled Blizzard stage-widget Setup captures against the last themed frame and widget dimensions, preserving the original native width, height, anchors, and art when a reused widget has not reset them; Delve, timed, and Torghast cards therefore keep their existing placement across entry and stage transitions without changing dungeon card anchors or difficulty controls. (2026.09.30.1441)
		- Queued a scenario layout pass after widget size changes during initial entry and when the header reaches its final width, preventing first-entry card placement from remaining at an earlier size until reload. (2026.09.30.1447)
		- Held the stage-widget anchor steady while Blizzard briefly has no visible stage widget between steps, then applied the same activity placement when the new widget appears. (2026.09.30.1451)
		- Limited the additional entry and header-width layout passes to Azure & Gold scenario widgets, preserving Basic and party-dungeon update timing while retaining the no-reload theme switch. (2026.09.30.1452)
		- Removed the extra horizontal offset from the shared scenario stage-widget anchor because Blizzard's resize layout already centers the themed widget width; this keeps Delve art in the same position on entry and later stages without changing the separate dungeon-card anchors. (2026.09.30.1510)
		- Marked the native scenario widget container for layout whenever Azure & Gold changes an untimed widget's width or Basic restores its native width, so live theme and header-size changes remeasure the card without requiring a reload. (2026.09.30.1510)
		- Widened the scenario name's usable text area only for Azure & Gold fallback stages, keeping names such as Arcane Construct Warfare on one line as progress updates resize the tracker; retained the original width for Basic and native widget cards. (2026.09.30.1546)
		- Positioned fallback stage and step text together within the themed header and switched those two lines to a plain outlined font, restoring their original anchors and fonts whenever the fallback is not themed so objectives no longer overlap its gold border. (2026.09.30.1546)
		- Moved the Azure & Gold fallback event name below the top gold rail, reduced the event and stage text sizes, and grouped the stage number closer to its objective; restored the original title size when another card or Basic is active so native scenario cards retain their established layout. (2026.09.30.1554)
		- Sized only Torghast's scenario-name FontString from the actual scenario child width during height updates and tracker resizing, disabled wrapping and reduced its font only when necessary; removed the initializer's forced newline so the full name stays above the card in Basic and Azure & Gold. (2026.09.30.1737)
		- Added a transient Retail Contribution-gated scenario-card preview that uses the existing dungeon card and selected artwork, plus sample Torghast, Timed Scenario, and Delve stage content in the scenario child; the Superbloom sample counts down from 10:33 without changing its brown bar. (2026.09.30.1815)
		- Reused the scenario child's height and Torghast title fitting for preview-only content, paused native widget registrations during testing, and restored their registration, badge hover, and live scenario rendering on exit without changing live card anchors. (2026.09.30.1815)
		- Cleared the preview-only height override for dungeon cards so Follower, Normal, Heroic, and Mythic-0 tests use the live 126-unit header; reduced the Timed Scenario, Torghast, and Delve sample artwork to the native widget height within a 148-unit header, keeping their text, timer, and objective rows inside the existing frame. (2026.09.30.1956)
		- Replaced the preview's Delve rectangle and Torghast placeholder icons with Blizzard's Delve flag atlas, Torghast decoration atlas, and Deaths/Phantasma currency icons; adjusted preview-only timer, currency field, and Anima Powers positions and sizes to resemble the live cards without changing live widget geometry. (2026.09.30.1956)
		- Matched the Delve test card to Blizzard's title font, native-size tier flag and Azure & Gold flag layers, and circular story spell icon placement; the preview remembers the most recently displayed live Delve icon without changing that widget's layout or tooltips. (2026.09.30.2037)
		- Raised only the live Delve stage artwork by four UI units and extended its texture height from native minus twelve to native plus four, keeping the widget and its child anchors unchanged while leaving non-Delve untimed, timed, Torghast, dungeon, and preview layout values as before. (2026.09.30.2059)
		- In the Delve-only test preview, inset the artwork two UI units on each side, raise its top five units, and extend its bottom three units to match the confirmed live Delve border; restored full-size artwork bounds for the other preview types while leaving all preview text, icon, and flag anchors and every live card untouched. (2026.09.30.2109)
		- Replaced the Delve test title's small-caps font with a mixed-case Friz Quadrata face at the live title's apparent size, moved it left and upward, and moved only the preview story icon left and downward beneath the title; retained the confirmed preview border and tier flag and all live Delve geometry. (2026.09.30.2116)
		- Shifted only the Timed Scenario test stage name and countdown left to the live Superbloom text anchors, lowered the countdown and fixed-width preview bar slightly, and replaced its flat brown fill with a gold-tinted status-bar texture closer to the live bar; left live timer and other preview card layouts unchanged. (2026.09.30.2207)
		- Refreshed the existing default or player-ordered tracker anchors and scroll range when the scenario child actually hides while the tracker content is visible, so outdoor scenario exits close the empty gap without changing any scenario card layout. (2026.09.30.2223)

	QuestTools.lua
		- Added pooled, scrollable compact filter menus with fresh quest-log counts and one-time All, Current zone, Campaign, Daily / Weekly, Instance, Incomplete, and Ready for turn-in selections; Instance uses instance-specific quest tags and excludes outdoor group quests. (2026.09.29.2233)
		- Grouped zone, quest-type, and quest-line choices under More filters and the two existing missing-database actions under a Contribution flyout shown only when RQE Contribution is loaded; retained its filter-frame refresh integration and preserved current tracking when its scan returns no matches. (2026.09.29.2233)
		- Applied native watch differences on Retail/Forever and saved explicit persistent virtual selections on Classic/SoD and TBC Anniversary, avoiding the legacy native watch limit and stale temporary-progress expiry; manual choices release active search views and automatic zone membership. (2026.09.29.2233)
		- Added Restore previous tracking snapshots for native watches, legacy display sources, search state, and automatic zone tracking; routed the zone checkbox through existing client behavior, guarded tracking changes in combat, and preserved the focused helper quest across membership refreshes. (2026.09.29.2233)
		- Kept the existing sorting implementation active and exposed its status without adding alternate sort modes; left quest and frame right-click menu layouts unchanged. (2026.09.29.2233)
		- Anchored flyouts outside their parent borders using scaled screen coordinates, continued nested menus in the same outward direction, and replaced an intermediate column with a Back row when another column would overlap an ancestor; retained mouse-leave dismissal, screen clamping, scrolling, and Escape closure. (2026.09.29.2233)
		- Added one reusable movable Wowhead/Warcraft Wiki copy dialog with provider and quest-name headers, an X button, and a Ctrl+C hint; focused and selected the full URL immediately and after context-menu dismissal or dragging, with edit-box and global Escape handlers and focus cleanup on hide. (2026.09.29.2233)
		- Encoded reserved characters and UTF-8 bytes in Warcraft Wiki quest-name searches, used API/log/database title fallbacks, and registered dialog controls and compact menu colors with the existing Basic and Azure & Gold theme system. (2026.09.29.2233)
		- Kept the Auto-track current zone checkbox open after checking or unchecking it, rebuilt its rows to show the current checkmark and Restore availability, and retained the prior scroll offset; other action clicks, flyout toggles, filter-button toggles, and mouse-away dismissal retain their existing behavior. (2026.09.29.2347)
		- Added a reusable cursor-anchored right-click menu adapter to the existing scrollable filter flyout renderer, preserving client menu callbacks, moving gated Contribution actions into a nested list, keeping Open Sandbox first, and converting dashed no-op rows into visual separators. Its menu palette now reads the active theme colors and gives Basic neutral styling, so current and future themes use the same menu structure. (2026.09.30.1017)
		- Added a keyed registry for optional quest-context actions and an inert insertion method when no companion action is registered, preserving the unconditional built-in menu rows and their order. (2026.09.30.1044)
		- Exposed generic quest-title and copyable-URL presentation methods and routed the existing reference actions through the shared dialog without changing their link formats, focus behavior, or theme styling. (2026.09.30.1044)
		- Added a Retail-only Test Scenario Cards checkbox to the loaded Contribution right-click flyout and a content-choice submenu for Follower, Normal, Heroic, Mythic-0, Torghast, Timed Scenario, and Delves previews. (2026.09.30.1815)
		- Refreshed open child flyouts after checkbox actions so the Contribution menu stays open, updates its checkmark, and reveals or removes the preview-choice row without affecting the filter menu's existing auto-track behavior. (2026.09.30.1815)

	README.md
		- Replaced the earlier scenario overview with current Torghast, Superbloom, and Delve artwork; documented all five dungeon difficulty cards, badge hover details, and the shared Blizzard background for Mythic 0 and Mythic+ so players can compare the new tracker presentation. (2026.09.28.2132)

	RQE-Camelot.TOC
		- Loaded QuestTools.lua after Buttons.lua for Classic Forever so the compact filter menu and focused copy dialog are available before tracker frames are created. (2026.09.29.2233)

	RQE-Classic.toc
		- Loaded QuestTools.lua after Buttons.lua for Classic/SoD so the compact filter menu, virtual-selection integration, and focused copy dialog share the supported client implementation. (2026.09.29.2233)

	RQE-Tbc.toc
		- Loaded QuestTools.lua after Buttons.lua for TBC Anniversary so the compact filter menu, virtual-selection integration, and focused copy dialog share the supported client implementation. (2026.09.29.2233)

	RQE.toc
		- Updated version# (2026.09.29.0115)
		- Loaded QuestTools.lua after Buttons.lua for Retail so the compact filter menu and focused copy dialog are available before tracker frames are created. (2026.09.29.2233)

	RQE_API.lua
		- Added a guarded, client-aware objective count reader that returns Blizzard's fulfilled and required counts without inventing a fallback total. (2026.09.28.1627)
		- Added display-time replacement for {objectiveRemaining} using required minus fulfilled while leaving authored descriptions and existing text unchanged. (2026.09.28.1627)
		- Replaced fixed NPC view offsets with the CinematicModel viewport midpoint on both axes while leaving PlayerModel at its native centered origin; retained manual pan relative to that midpoint if model loading changes viewport geometry, without changing model zoom, facing, frame dimensions, or object-image handling. (2026.09.29.2347)
		- Installed each NPC request's view options before SetCreature can invoke a cached-load callback, refreshed the creature camera before configuration, and applied translation after all camera setters so later camera setup cannot overwrite the requested framing. (2026.09.29.2347)
		- Added AddFrameQuestTooltipWarbandStatus for helper/tracker quest hovers, checking the client Warband capability and resolving a supported account-completion API before adding one wrapped completion row; unavailable clients omit the row, and chat-link tooltip presentation stays separate. (2026.09.30.0013)
		- Added the guarded GetQuestReputationChoiceRewards reader and currency-to-faction API dispatch. Kaliel's System/Utils.lua reads currency choices with GetQuestLogChoiceInfoLootType and C_QuestLog.GetQuestRewardCurrencyInfo; RQE independently uses those public reward APIs plus C_CurrencyInfo.GetFactionGrantedByCurrency to identify reputation, retaining native total amounts and context flags. For example, quest 93605's Amani choice can report currency 3354 and a total of 2,500, which is displayed once without adding its Warband bonus again; unsupported legacy clients and unavailable data return no fabricated rows. (2026.09.30.0035)

	RQE_ModelPreview.lua
		- Removed the old fixed NPC drag-start fallback and the camera refresh that followed OnModelLoaded framing; NPC dragging now reads the resolved view supplied by the shared API, while object loading, image layout, pan/zoom, and shared window handlers remain unchanged. (2026.09.29.2347)

	RQEDatabase.lua
		- Added additional end-game quests to Midnight DB (2026.10.01.0130)

	RQEFrame.lua
		- Resolved the remaining objective count in the Retail/Forever focus step so its colored description follows live progress. (2026.09.28.1627)
		- Registered the unnamed Retail/Forever Search Frame through a live UISpecialFrames alias and closed it from the focused input's Escape handler; restored the original AceGUI edit-box script and removed the alias before release, synchronized the search-button state, and hid/released the live widget on toggle-off to avoid orphaned pooled frames. (2026.09.29.2347)
		- Moved the Warband completion row directly below the quest name in the Retail/Forever helper hover tooltip and removed the redundant character and searched-quest Status rows; normalized description/objective section gaps, preserved DB descriptions, objectives, rewards and current-step help, and placed the aquamarine Quest ID in the footer's right column. (2026.09.30.0013)
		- Limited party-progress retrieval to non-raid groups instead of returning from the helper hover builder in raids, so the tooltip still reaches its Quest ID footer and Show call. (2026.09.30.0013)
		- Opted the Retail/Forever helper quest hover into the new reputation-choice reward reader through the existing reward tooltip call, leaving chat callers on the unchanged default contract. (2026.09.30.0035)
		- Routed both Retail/Forever Quest Helper right-click menus through the shared themed flyout, marking Contribution-only tools, controls, and tracking actions for the nested list while leaving the gated Open Sandbox action at the root. (2026.09.30.1017)
		- Added the generic quest-context extension slot after the built-in reference links in the Retail/Forever Quest Helper quest menu, passing its displayed quest ID while leaving the other frame menu unchanged. (2026.09.30.1044)

	TrackerOrder.lua
		- Kept Azure & Gold border slices hidden whenever Basic is selected during section refreshes, and read the live tracked achievement count so its themed section border stays visible after quest-list rebuilds. (2026.09.28.2326)

	UITheme.lua
		- Registered separate Azure & Gold artwork paths for timed, Torghast, and untimed scenario widgets so future themes can supply their own designs. (2026.09.28.1719)
		- Scheduled one scenario refresh after the saved theme is applied so active stage widgets created before profile initialization receive Azure & Gold artwork on reload. (2026.09.28.1737)
		- Registered separate Azure & Gold texture paths for Follower, Normal, and Heroic dungeon name cards, allowing difficulty-specific backgrounds without replacing Blizzard's Mythic art. (2026.09.28.1957)
		- Centralized Basic and Azure & Gold theme metadata, saved named choices while honoring existing useModernTheme profiles, and queued theme application during combat. (2026.09.28.2251)
		- Captured native tracker presentation before skinning controls and restored it on Basic selection, including headers, buttons, location bars, quest badges, layout, and current tracker content. (2026.09.28.2251)
		- Restored Blizzard button states from saved texture assets instead of passing texture objects to WoW's asset setter, fixing the Basic selection error seen in live testing. (2026.09.28.2300)
		- Switched the theme previews to representative native and Azure & Gold header artwork rather than a plain dark Basic sample. (2026.09.28.2300)
		- Copied native backdrop definitions before skinning and hid theme-only regions after restoring native regions, so Basic switches back to its original panel and header design without a reload. (2026.09.28.2314)
		- Applied current profile opacity in each theme's own panel color during theme and settings changes, retaining the selected background when profiles or opacity sliders change. (2026.09.28.2314)
		- Refreshed the compact quest-menu palette after applying a saved theme so open flyouts follow Basic or Azure & Gold without changing tracking or sorting. (2026.09.29.2233)
		- Registered cropped, power-of-two screenshot assets and their visible dimensions for each theme's Helper and Tracker preview, keeping preview selection alongside the existing theme metadata. (2026.09.30.1132)
		- Registered three named card styles and a default per Azure & Gold activity, stored non-default selections in the current AceDB profile, refreshed visible cards after selection and profile changes, and deferred protected refreshes until combat ends so Basic/theme switching preserves those choices. (2026.09.30.1402)
		- Set Gilded Slate as the Delves default after in-game comparison, so a new profile and the Delves-only Reset control select it without changing other activity styles. (2026.09.30.1406)
		- Added named Azure & Gold card styles for timed scenarios, Heroic, Normal, and Follower dungeons, Delves, and Torghast; shared Battleworn Aegis between Normal and Follower choices and kept the existing per-activity defaults and texture lookup intact. (2026.09.30.1649)
		- Registered three additional timed-scenario textures plus Torghast-only Runic Relay and Delves-only Ember Sprint in their existing Azure & Gold card groups, preserving per-activity defaults and shared frame layout. (2026.09.30.1659)
		- Set Azure & Gold defaults to Gathered Camp for Follower, Moonlit Passage for Normal, Sunward Citadel for Heroic, and Veiled Souls for Torghast so new profiles and each group's Reset action select the approved card while Delves and Timed Scenarios retain their defaults. (2026.09.30.1737)
		- Set Hourglass Sands as the Azure & Gold Timed Scenario group's default so new profiles and its Reset action select the approved artwork while saved explicit choices and the other activity groups remain independent. (2026.09.30.2007)

	WaypointManager.lua
		- Resolved remaining-count tokens in Retail/Forever waypoint descriptions so raw tokens do not appear in map guidance. (2026.09.28.1627)


12.1.0.12 (2026.09.28)

	**HIGHLIGHTS**
		- RQE's scenario section now shows Blizzard's stage displays for activities such as Delves and Torghast, plus Torghast Anima Powers and their flyout.
		- Mythic+ runs now show the Blizzard run countdown, keystone level, affixes with tooltips, and death penalty in RQE's scenario section.
		- Superbloom and other timed scenarios now show Blizzard's current stage countdown, including when joining after a stage has started.
		- New Mythic+ details match Azure & Gold when enabled and use the classic RQE look when it is off.
		- The scenario section no longer shows a second count-up clock, and its objective lines are more compact.
		- Scenario Mode now hides Blizzard's Objective Tracker when off or outside a scenario, and restores the RQE tracker when leaving one.
		- Scenario objective text sits inside its border, and Azure & Gold shows a progress bar only for stages with weighted progress.
		- Torghast's stage icons can show their Blizzard tooltips inside RQE's scenario section.
		- New profiles start with the RQE scenario tracker selected across Retail, Forever, SoD, and TBC Anniversary.
		- Blizzard's Objective Tracker now stays visually hidden through combat when Scenario Mode is unchecked.

	Client_Classic/Core.lua
		- Defaulted Scenario Mode to unchecked for new Classic/SoD profiles so RQE's tracker remains active until the player opts into Blizzard's scenario tracker. (2026.09.28.1239)

	Client_TBC/Core.lua
		- Defaulted Scenario Mode to unchecked for new TBC Anniversary profiles so RQE's tracker remains active until the player opts into Blizzard's scenario tracker. (2026.09.28.1239)

	Config.lua
		- Clarified both Scenario Mode tooltips so players know the unchecked state hides Blizzard's tracker during normal play and scenarios. (2026.09.28.1219)

	Core.lua
		- Made Scenario Mode the automatic Blizzard tracker handoff: unchecking or leaving a scenario restores RQE's tracker and hides Blizzard's, while entering a scenario with the option enabled suppresses the RQE quest frame. (2026.09.28.1219)
		- Cleared temporary manual Blizzard tracker requests on automatic visibility refreshes and refreshed scenario content when switching tracker modes. (2026.09.28.1219)
		- Defaulted Scenario Mode to unchecked for new Retail and Forever profiles so RQE's tracker remains active until the player opts into Blizzard's scenario tracker. (2026.09.28.1239)
		- Applied the combat-safe Blizzard tracker visibility rule even when a full tracker layout change must wait for combat to end. (2026.09.28.1256)

	EventManager.lua
		- Reapplied the scenario visibility rule after delayed Blizzard UI updates and kept explicit context-menu or frame-toggle requests as temporary Blizzard tracker overrides. (2026.09.28.1219)
		- Limited scenario-mode handoff in the manual tracker toggle to active scenarios and hid Blizzard's tracker when reopening RQE's frames. (2026.09.28.1219)
		- Registered combat entry to suppress Blizzard's Objective Tracker immediately, then restored its normal hidden state on combat exit. (2026.09.28.1256)

	QuestingModule.lua
		- Embedded Blizzard's live scenario widget set in the RQE scenario header and added the native Maw Buffs control with a screen-aware Anima Powers flyout, so floor, currency, deaths remaining, and power details appear while RQE's tracker is active. (2026.09.28.1133)
		- Added an RQE-styled Mythic+ panel using the active world timer, keystone and affix data, and death count; refreshed it on challenge and timer events and kept the existing elapsed timer for other scenarios. (2026.09.28.1133)
		- Sized the scenario section around native widgets, Anima Powers, and wrapped criteria, used the live step name instead of an unavailable-title placeholder, and kept timed criteria visible without overlapping the Mythic+ clock. (2026.09.28.1133)
		- Registered Blizzard's fixed scenario widget groups and suppressed RQE's local elapsed and criteria clocks while native widgets provide the live display, so Superbloom stage timers pick up the current countdown after a mid-stage arrival. (2026.09.28.1140)
		- Applied RQE's optional Azure & Gold panel style to the Mythic+ display and switched its countdown bar and classic backdrop colors by theme state, keeping Blizzard scenario widgets functional in either appearance. (2026.09.28.1143)
		- Refreshed timed-criteria countdowns from Blizzard's current duration and elapsed data while the scenario is active, so non-widget stage timers also keep counting down after the player arrives mid-stage. (2026.09.28.1145)
		- Refreshed the Retail scenario section when active Delve data changes, keeping its native floor and progress display synchronized without registering a Retail-only event on other clients. (2026.09.28.1147)
		- Inspected Blizzard widget visualization data to hide RQE's clocks only for visible native countdowns, preserving the elapsed clock beside Torghast and Delve widgets that have no timer. (2026.09.28.1149)
		- Removed the small local elapsed-time text from the scenario header while retaining invisible polling for Mythic+ and timed-criteria countdowns, so Blizzard's stage timer appears without a competing count-up clock. (2026.09.28.1203)
		- Reduced the Scenario Child Frame objective body font from 14 to 12 points, making progress lines such as 0/1 less prominent and improving fit beneath the stage widget. (2026.09.28.1203)
		- Enforced the scenario-only Blizzard tracker handoff in the visibility hook and limited the transition watchdog to actual state changes, so Blizzard's tracker does not linger when Scenario Mode is off. (2026.09.28.1219)
		- Moved scenario objective text 12 pixels inward and sized it to the child frame, preventing wrapped 0/1 lines from touching the Azure & Gold panel border. (2026.09.28.1219)
		- Added an Azure & Gold percentage bar for Blizzard weighted-progress criteria or stages and reserved space beneath the objective text; ordinary numeric goals such as 0/1 do not show a bar. (2026.09.28.1219)
		- Raised the native scenario stage widget container above the tracker scroll frame and enabled its Blizzard tooltip handling, allowing Torghast floor, death, and Phantasma icon hover regions to receive mouse events. (2026.09.28.1239)
		- Used temporary combat alpha suppression for Blizzard's protected Objective Tracker, reinforced by its show hook and existing watchdog, and restored its prior alpha before the normal post-combat hide. (2026.09.28.1256)

	RQE.toc
		- Updated version# (2026.09.28.1612)

	RQE_API.lua
		- Exposed Blizzard's world timer enumeration and challenge-mode keystone, affix, and death APIs through the client adapter so the Retail scenario panel can read live run data with unavailable-API fallbacks. (2026.09.28.1133)
		- Added client-adapter access to scenario widget sets and their timer, currency, Delve, and status-bar visualization data so RQE can identify a native countdown without assuming every scenario widget is a timer. (2026.09.28.1149)

	RQEDatabase.lua
		- Updated some Northrend Horde quests in DB (2026.09.28.1612)


12.1.0.11 (2026.09.28)

	**HIGHLIGHTS**
		- Scenario mode now switches to Blizzard's tracker even when it starts hidden, and turning the option off correctly restores RQE's tracker.
		- Retail and Forever quest authors can capture the supertracked quest's Blizzard waypoint from a new RQE header button when Contribution is loaded.
		- Captured Blizzard waypoints now include a continent coordinate suggestion when Blizzard provides one for the waypoint's continent.
		- Waypoint capture now succeeds when Blizzard supplies the quest's map-specific waypoint but no general next waypoint.
		- Quest authors can capture Blizzard's general waypoint and the player's continent waypoint independently, with clear results for each lookup.
		- Quest waypoint capture now uses the supertracked quest's map POI when Blizzard supplies no next waypoint, and identifies the fallback in the result.
		- Contribution capture now follows the W button's quest map coordinates, including quests with no next waypoint from Blizzard.

	Buttons.lua
		- Added a Retail/Forever-only waypoint capture button beside the Contribution Step Editor launcher, routed clicks to Contribution, and reserved header title space when the button is visible. (2026.09.27.1225)

	Client_Classic/Core.lua
		- Removed the obsolete Carbonite/current-visibility prerequisite from the scenario tracker handoff and restored the saved Show method when scenario mode is disabled, keeping the Classic copy consistent without changing its client capability checks. (2026.09.26.1905)

	Client_TBC/Core.lua
		- Removed the obsolete Carbonite/current-visibility prerequisite from the scenario tracker handoff and restored the saved Show method when scenario mode is disabled, keeping the TBC copy consistent without changing its client capability checks. (2026.09.26.1905)

	Core.lua
		- Removed the early return that required Blizzard's tracker to already be visible before scenario mode could show it; a hidden starting state now completes the handoff instead of leaving RQE active and printing an unrelated Carbonite warning. (2026.09.26.1905)
		- Released forceHideRQEQuestFrame and restored the original Show method before applying the disabled scenario-mode setting, so unchecking the option can display RQE's tracker immediately outside combat. (2026.09.26.1905)

	RQE.toc
		- Updated version# (2026.09.25.0038)

	RQE_API.lua
		- Added GetSpellPresentation to resolve a contribution author's spell ID to its name and icon through the client-aware spell-info adapter on Retail, Forever, SoD, and TBC. (2026.09.27.1013)
		- Added GetSupertrackedContributionWaypoint to read Blizzard's next waypoint for the supertracked quest on Retail/Forever, reject unavailable or protected values, and convert normalized map coordinates to authoring percentages. (2026.09.27.1225)
		- Extended contribution waypoint capture to find the waypoint map's continent and request its map-specific Blizzard waypoint, saving valid continent coordinates as an optional rounded suggestion. (2026.09.27.1238)
		- Fell back to the quest UI map's GetNextWaypointForMap result when GetNextWaypoint has no usable result, matching the W tooltip's available quest waypoint; identified the quest and map-specific lookup status in capture failures. (2026.09.27.1243)
		- Replaced the quest UI map fallback with independent GetNextWaypoint and GetNextWaypointForMap lookups on the player's current continent, reporting missing, protected, failed, and valid results without treating W tooltip cache or POI coordinates as Blizzard waypoints. (2026.09.27.1257)
		- Added a quest-ID-matched GetQuestsOnMap fallback for the player's map and continent when their respective waypoint APIs return no usable coordinates; rounded and labeled each POI result separately while keeping Retail/Forever lookup and Blizzard API calls in this adapter. (2026.09.27.1315)
		- Removed the contribution-specific coordinate selection workflow from RQE_API.lua so Contribution can use the W button's existing quest-coordinate function; corrected the client-aware GetNextWaypoint and GetNextWaypointForMap wrappers to return every Blizzard coordinate value. (2026.09.27.1327)

	RQEDatabase.lua
		- Updated some Northrend Horde quests in DB (2026.09.25.0038)

	RQEFrame.lua
		- Created the Contribution waypoint capture control in the Retail/Forever quest helper header, leaving the SoD and TBC frame construction unchanged. (2026.09.27.1225)


12.1.0.10 (2026.09.26)

	**HIGHLIGHTS**
		- Quest objective updates now keep the selected guidance step and waypoint instead of returning vehicle quests to their boarding step.
		- Restored automatic quest-step selection during combat progress updates when manual step controls are disabled, across Retail, Classic, and TBC.
		- Consuming a quest item now advances inventory-based guidance steps after bags update, without requiring a manual Quest Tracker click.
		- Quest steps can return to an earlier guidance step when an item or other configured condition is no longer met, keeping separate collect and use macros in sync.
		- Retry steps now recognize item and spell IDs, zone and minimap names, and give completed objectives priority over fallback guidance.
		- Inventory-based quest steps now respond to bag and player inventory changes without quest-specific zone lists.
		- Quests ready to turn in now stay on their final guidance step when Blizzard also supplies waypoint text.
		- Root and shared modules now use one client-aware API layer for Retail, Classic/SoD, TBC Anniversary, and Forever; unavailable optional APIs are handled centrally.
		- Corrected merchant purchase confirmation prices and scenario timer data reads for modern table-returning APIs.
		- Auction House quest macros now buy the remaining amount for the selected item objective, including partially collected materials.
		- Quest-objective Auction House macros no longer depend on a global quantity variable, preventing accidental one-item purchases.
		- Newly focused quests now reconcile their guidance step after quest data settles, including quests accepted with objectives already complete and intermediate steps before turn-in.
		- Accepting quests or filtering zone watches no longer replaces an existing focused quest when "Choose a quest when none is focused" is enabled.
		- Tracked achievements now scroll fully into view when criteria wrap or several achievements are tracked.
		- Profession recipes now have their own tracker section above Achievements, with every tracked recipe and its materials visible together.
		- Recipe titles and ingredients now show tooltips and open the profession recipe when clicked, including inspection of unlearned recipes.
		- Ingredient counts update as materials change and turn green when enough are held to craft one recipe.
		- Shift+left-clicking a recipe or ingredient now untracks that recipe.
		- Tracked recipes keep the Quest Tracker visible even when no quests or achievements are tracked.
		- Achievement tracking now shows numeric progress such as 98/100, and description-only achievements show their objective instead of a blank line.
		- Achievement tooltips now include the category, completed-criteria summary, and achievement icon.
		- Shift+left-clicking a tracked achievement now untracks it from RQE.
		- Numeric achievement objectives now show both progress and the objective text, as with Bridge Over Troubled Fire and Venomous Weapons of Conquest.
		- Profession ingredient totals now include every usable quality in bags, personal bank, reagent bank, and account bank, so completion colors reflect available crafting materials.
		- Tracked recipe titles now show how many crafts the currently counted materials support, such as W-47CH D0G [x5].
		- Quest Tracker sections can now be moved up or down in either settings interface; each profile keeps its own order, and the original layout can be restored at any time.
		- Fixed tracker-section reordering errors when moving a quest type above the current top section, including Normal above Campaign; the Azure & Gold order controls now remain aligned in the configuration window.
		- Quest Tracker sections other than Scenario can now be collapsed or expanded independently, with each profile remembering its choices and the remaining sections closing the gaps.
		- Fixed quest text showing through collapsed sections and Profession ingredients overlapping the following section after expand/collapse.
		- Corrected oversized Normal Quest panels when they follow a collapsed Campaign header, keeping the next sections close to the visible quest rows.
		- Moving tracker sections in the standalone settings window now keeps the order controls in view instead of jumping to the top of Frame Settings.
		- Child-section collapse buttons now sit within their header borders while the main Quest Tracker button keeps its existing size.
		- Search and Restore are larger and easier to read in both Quest Tracker styles, with clearer Azure & Gold borders around their labels.
		- Moving tracker sections no longer flashes the standalone settings page at the top before returning to the order controls.

	Buttons.lua
		- Routed shared button quest, map, item cooldown/range, macro binding, and addon checks through RQE.API.Client or ResolveClientAPI; preserved each replaced source line in a dated Previous Blizzard call comment so shared buttons use supported client implementations and remain easy to revert. (2026.09.25.0856)

	Client_Classic/Config.lua
		- Added the shared tracker-section ordering controls to Classic/SoD Frame Settings so the active profile can rearrange sections without changing their default layout. (2026.09.26.1207)

	Client_Classic/Core.lua
		- Preserved the selected step and waypoint as numeric indices before the Classic quest helper releases pooled step buttons, so quest-log redraws can rebind the current selection. (2026.09.24.1626)
		- Added opt-in failedcheck/failedchecks retry routing after normal progression, with per-condition failedIndex targets and validation, while preserving the existing zone-change failure path and leaving unconfigured steps unchanged. (2026.09.24.2152)
		- Resolved item IDs, spell IDs, and map names in Classic retry checks; evaluated scenario, conditional, and completion retries without invoking their step-changing normal handlers, and moved single-zone retries behind normal completion. (2026.09.24.2210)
		- Evaluated the selected Classic retry step's normal completion before earlier steps in a rescan, using the active numeric step index when a pooled button reference lags, so a completed objective cannot be overridden by a fallback. (2026.09.24.2215)
		- Skipped the normal Classic step scan after turn-in readiness selects a final CheckDBComplete step, so Blizzard waypoint text cannot move past the final DB step or run earlier checks again. (2026.09.24.2223)
		- Limited the initial ready-to-turn-in rescan to a newly focused quest, checking intermediate DB steps before selecting the final turn-in step while leaving ordinary ready checks on their fast path. (2026.09.25.1347)
		- Ignored queued step checks whose quest ID no longer matches focus, and preserved the resolved guidance index if step buttons have not rendered yet. (2026.09.25.1347)
		- Prevented closest-quest fallback from replacing an already focused quest during watch-list changes. (2026.09.25.1347)
		- Removed the displayed-quest fallback from Classic StartPeriodicChecks; full guidance progression now requires a positive current super-tracked quest ID, leaving tracker-only step reads for distance. (2026.09.25.1358)
		- Moved Classic tracked-recipe text below the new Profession header, counted its visible recipe, and sized the section for its ingredients so expanded content is not clipped after a section toggle. (2026.09.26.1331)
		- Remembered the Classic Profession section's measured ingredient height separately from its collapsed header height, so expanding restores room for the recipe before later sections reflow. (2026.09.26.1351)

	Client_Classic/EventManager.lua
		- Registered BAG_UPDATE_DELAYED and queued a coalesced step check only when the active Classic quest step uses CheckDBInventory, so consumed quest items can advance guidance without checking unrelated bag changes. (2026.09.24.2116)
		- Included inventory-based failure checks in the delayed bag-event filter so configured retry steps are reevaluated when a consumable disappears. (2026.09.24.2152)
		- Routed Classic zone retry reevaluations from area and subzone events through StartPeriodicChecks instead of clicking a failed-zone waypoint directly, so normal completion takes priority. (2026.09.24.2210)
		- Removed the Classic BAG_UPDATE and UNIT_INVENTORY_CHANGED quest-and-zone allowlists; settled bag updates retain the shared inventory-step filter, while player inventory events queue the same coalesced check for normal and failure inventory conditions. (2026.09.24.2221)
		- Reconciled guidance once after a new super-tracked quest settles instead of checking merely because a quest was accepted; the callback verifies that the same quest remains focused. (2026.09.25.1347)
		- Guarded blank-frame recovery and watched-quest auto-selection with the actual focused quest ID, so acceptance and zone-watch changes do not steal focus. (2026.09.25.1347)

	Client_Classic/QuestingModule.lua
		- Bypassed fixed Campaign-to-Normal, Task, and Achievement anchors while a custom tracker order is active, including quest redraws and child-frame repositioning, so reordering cannot form circular frame dependencies in Classic/SoD. (2026.09.26.1249)
		- Used the managed anchor path for collapsed Classic/SoD sections even at default order, retained the Achievement header and its control across redraws, and constrained changing section titles to leave room for the collapse button. (2026.09.26.1331)
		- Added a header to the Classic/SoD Profession section and kept it hidden until a recipe is tracked, allowing that section to participate in profile-saved collapsing and reordering. (2026.09.26.1331)
		- Parent tracked Classic/SoD quest buttons and their objective text to their Campaign or Normal section, reparenting reused buttons when a quest category changes, so collapsed and hidden sections cannot bleed into later headers. (2026.09.26.1351)
		- Remember the last measured Campaign and Normal content heights during Classic/SoD quest redraws, reusing them when a newly moved section's screen coordinates are not ready instead of retaining the oversized estimate. (2026.09.26.1402)
		- Enlarged the Classic/SoD tracker Search and Restore controls while preserving their input-field anchors; marked only these controls for the clearer themed button treatment. (2026.09.26.1441)

	Client_Classic/RQEFrame.lua
		- Restored selected Classic step and waypoint references after pooled redraws and assigned every rebuilt step button its index even with manual step controls disabled, preserving automatic progression. (2026.09.24.1626)

	Client_TBC/Config.lua
		- Added the shared tracker-section ordering controls to TBC Anniversary Frame Settings, storing custom section positions in the selected profile. (2026.09.26.1207)

	Client_TBC/Core.lua
		- Preserved the selected step and waypoint as numeric indices before the TBC quest helper releases pooled step buttons, so quest-log redraws can rebind the current selection. (2026.09.24.1626)
		- Added opt-in failedcheck/failedchecks retry routing after normal progression, with per-condition failedIndex targets and validation, while preserving the existing zone-change failure path and leaving unconfigured steps unchanged. (2026.09.24.2152)
		- Resolved item IDs, spell IDs, and map names in TBC retry checks; evaluated scenario, conditional, and completion retries without invoking their step-changing normal handlers, and moved single-zone retries behind normal completion. (2026.09.24.2210)
		- Evaluated the selected TBC retry step's normal completion before earlier steps in a rescan, using the active numeric step index when a pooled button reference lags, so a completed objective cannot be overridden by a fallback. (2026.09.24.2215)
		- Skipped the normal TBC step scan after turn-in readiness selects a final CheckDBComplete step, so Blizzard waypoint text cannot move past the final DB step or run earlier checks again. (2026.09.24.2223)
		- Limited the initial ready-to-turn-in rescan to a newly focused quest, checking intermediate DB steps before selecting the final turn-in step while leaving ordinary ready checks on their fast path. (2026.09.25.1347)
		- Ignored queued step checks whose quest ID no longer matches focus, and preserved the resolved guidance index if step buttons have not rendered yet. (2026.09.25.1347)
		- Prevented closest-quest fallback from replacing an already focused quest during watch-list changes. (2026.09.25.1347)
		- Removed the displayed-quest fallback from TBC StartPeriodicChecks; full guidance progression now requires a positive current super-tracked quest ID, leaving tracker-only step reads for distance. (2026.09.25.1358)
		- Moved TBC tracked-recipe text below the new Profession header, counted its visible recipe, and sized the section for its ingredients so expanded content is not clipped after a section toggle. (2026.09.26.1331)
		- Remembered the TBC Profession section's measured ingredient height separately from its collapsed header height, so expanding restores room for the recipe before later sections reflow. (2026.09.26.1351)

	Client_TBC/EventManager.lua
		- Registered BAG_UPDATE_DELAYED and queued a coalesced step check only when the active TBC quest step uses CheckDBInventory, so consumed quest items can advance guidance without checking unrelated bag changes. (2026.09.24.2116)
		- Included inventory-based failure checks in the delayed bag-event filter so configured retry steps are reevaluated when a consumable disappears. (2026.09.24.2152)
		- Routed TBC zone retry reevaluations from area and subzone events through StartPeriodicChecks instead of clicking a failed-zone waypoint directly, so normal completion takes priority. (2026.09.24.2210)
		- Removed the TBC BAG_UPDATE and UNIT_INVENTORY_CHANGED quest-and-zone allowlists; settled bag updates retain the shared inventory-step filter, while player inventory events queue the same coalesced check for normal and failure inventory conditions. (2026.09.24.2221)
		- Reconciled guidance once after a new super-tracked quest settles instead of checking merely because a quest was accepted; the callback verifies that the same quest remains focused. (2026.09.25.1347)
		- Guarded blank-frame recovery and watched-quest auto-selection with the actual focused quest ID, so acceptance and zone-watch changes do not steal focus. (2026.09.25.1347)

	Client_TBC/QuestingModule.lua
		- Bypassed fixed Campaign-to-Normal, Task, and Achievement anchors while a custom tracker order is active, including quest redraws and child-frame repositioning, so reordering cannot form circular frame dependencies in TBC Anniversary. (2026.09.26.1249)
		- Used the managed anchor path for collapsed TBC sections even at default order, retained the Achievement header and its control across redraws, and constrained changing section titles to leave room for the collapse button. (2026.09.26.1331)
		- Added a header to the TBC Profession section and kept it hidden until a recipe is tracked, allowing that section to participate in profile-saved collapsing and reordering. (2026.09.26.1331)
		- Parent tracked TBC quest buttons and their objective text to their Campaign or Normal section, reparenting reused buttons when a quest category changes, so collapsed and hidden sections cannot bleed into later headers. (2026.09.26.1351)
		- Remember the last measured Campaign and Normal content heights during TBC quest redraws, reusing them when a newly moved section's screen coordinates are not ready instead of retaining the oversized estimate. (2026.09.26.1402)
		- Enlarged the TBC Anniversary tracker Search and Restore controls while preserving their input-field anchors; marked only these controls for the clearer themed button treatment. (2026.09.26.1441)

	Client_TBC/RQEFrame.lua
		- Restored selected TBC step and waypoint references after pooled redraws and assigned every rebuilt step button its index even with manual step controls disabled, preserving automatic progression. (2026.09.24.1626)

	Config.lua
		- Routed CVar reads/writes and player/max-level queries through the unified client API, retaining the original expressions in dated comments so configuration behavior uses the active client implementation. (2026.09.25.0856)
		- Added the shared tracker-section ordering controls to Retail/Forever Frame Settings for profile-specific section placement. (2026.09.26.1207)

	ConfigTheme.lua
		- Routed deferred refresh timers and combat-lockdown checks through the shared API surface, retaining original-call comments so themed configuration updates keep the same scheduling and combat behavior. (2026.09.25.0856)
		- Built Current Order, Up/Down, Default, and restore controls from one AceConfig definition; kept Blizzard Settings native while presenting the controls inside the Azure & Gold Frame Settings page. (2026.09.26.1207)
		- Presented each tracker-order row as one aligned line in the standalone Azure & Gold window while retaining the native Blizzard AddOn Settings layout and the Restore default order control. (2026.09.26.1249)
		- Preserved the standalone settings page's scroll value when order actions trigger an AceConfig rebuild, restoring it after layout settles and ignoring stale page callbacks so repeated Up/Down clicks stay in view. (2026.09.26.1417)
		- Held the standalone scroll offset through AceConfig's synchronous order-control rebuild, refreshed existing page content in place, and skipped a duplicate standalone order notification refresh so Up/Down clicks no longer show the top of the page between frames. (2026.09.26.1441)

	Core.lua
		- Saved the selected step and waypoint indices before UpdateFrame clears its pooled step buttons, then passed them into the rebuild so QUEST_LOG_UPDATE does not lose automatic progression state. (2026.09.24.1604)
		- Preferred the active numeric AddonSetStepIndex when retaining the selected step through Retail redraws, avoiding a stale button reference overriding the current automatic step. (2026.09.24.1626)
		- Added opt-in failedcheck/failedchecks retry routing after normal progression, with per-condition failedIndex targets and validation, while preserving the existing zone-change failure path and leaving unconfigured steps unchanged. (2026.09.24.2152)
		- Resolved item IDs, spell IDs, and map names in Retail retry checks; evaluated scenario, conditional, and completion retries without invoking their step-changing normal handlers, and moved single-zone retries behind normal completion. (2026.09.24.2210)
		- Evaluated the selected Retail retry step's normal completion before earlier steps in a rescan, using the active numeric step index when a pooled button reference lags, so a completed objective cannot be overridden by a fallback. (2026.09.24.2215)
		- Skipped the normal Retail step scan after turn-in readiness selects a final CheckDBComplete step, so Blizzard waypoint text cannot move past the final DB step or run earlier checks again. (2026.09.24.2223)
		- Migrated root quest, map, scenario, gossip, item/spell/aura, merchant/auction, group, unit, timer, and diagnostic calls and feature references to RQE.API.Client/ResolveClientAPI, with a dated original-source comment for every changed line; Classic/TBC Core files remain unchanged. (2026.09.25.0856)
		- Made AceAddon adopt the RQE table initialized by RQE_API.lua so early API and rendering helpers survive addon construction after the Retail/Forever load-order change. (2026.09.25.0856)
		- Read merchant name/price from the MerchantItemInfo table and reused the fetched price for the purchase confirmation; read scenario duration/elapsed from ScenarioCriteriaInfo fields instead of unpacking nonexistent tuple positions. (2026.09.25.0856)
		- Read indexed quest-objective counts for dynamic Auction House purchases even when the objective list supplies numeric counts; use the selected step neededAmt and the greater of objective progress or bag stock, without double-counting, to request only the remaining materials. Retained explicit numeric quantities and canceled resolved zero amounts; missing objective lists no longer block known-step resolution. (2026.09.25.0920)
		- Scoped the initial ready-to-turn-in intermediate-step scan to the quest that just gained focus, while ordinary ready checks retain the final-step shortcut. (2026.09.25.1347)
		- Dropped stale queued checks for a different focused quest and kept the resolved step visible when its button has not rendered. (2026.09.25.1347)
		- Stopped closest-quest fallback and the zone-watch filter from replacing a valid quest that was already focused before the watch list changed. (2026.09.25.1347)
		- Removed the displayed-quest fallback from Retail/Forever StartPeriodicChecks; full guidance progression now uses only a positive current super-tracked quest ID. (2026.09.25.1358)
		- Replaced single-recipe text assembly with a fresh read of both tracked recipe lists, required reagent slots, and owned item/currency counts; request uncached item names so every tracked recipe, including unlearned recipes, can display its materials. (2026.09.26.0900)
		- Count the visible Profession section when deciding whether the Quest Tracker is empty, so tracked recipes remain accessible with no quest or achievement watches. (2026.09.26.0908)
		- Read tracked recipe IDs, schematics, required slots, reagent quantities, and currencies through RQE.API so profession data access is maintained in one client-aware layer. (2026.09.26.0934)
		- Use the shared API's aggregated reagent count for each required profession slot, so the tracker combines quality variants and banked materials while retaining its single-item tooltip. (2026.09.26.1007)

	DatabaseMain.lua
		- Routed GetBuildInfo and the optional garrison-info lookup through the central API while preserving database-selection rules and original-call comments; RQEDatabase.lua is not modified. (2026.09.25.0856)

	DebugLog.lua
		- Routed map, scenario, and instance context queries through the central API, preserving original-call comments so diagnostic snapshots use the same client compatibility paths as gameplay modules. (2026.09.25.0856)

	EventManager.lua
		- Registered BAG_UPDATE_DELAYED and queued a coalesced step check only when the active Retail quest step uses CheckDBInventory, allowing consumed keys such as quest 12069's to advance while avoiding redundant checks for other quests. (2026.09.24.2116)
		- Included inventory-based failure checks in the delayed bag-event filter so configured retry steps are reevaluated when a consumable disappears. (2026.09.24.2152)
		- Routed Retail zone retry reevaluations from area and subzone events through StartPeriodicChecks instead of clicking a failed-zone waypoint directly, so normal completion takes priority. (2026.09.24.2210)
		- Removed the Retail BAG_UPDATE and UNIT_INVENTORY_CHANGED quest-and-zone allowlists; settled bag updates retain the shared inventory-step filter, while player inventory events queue the same coalesced check for normal and failure inventory conditions. (2026.09.24.2221)
		- Migrated root event-handler quest/map/scenario state queries, addon/unit checks, deferred callbacks, and supertracking calls to the central API with dated original-call comments; event registration and the Classic/TBC handlers remain unchanged. (2026.09.25.0856)
		- Moved settled step reconciliation from acceptance to an actual super-tracking change, checking only while the same quest remains focused and avoiding a duplicate early focus pass. (2026.09.25.1347)
		- Prevented blank-frame recovery and watched-quest fallback from selecting a newly accepted or watched quest when another quest already has focus. (2026.09.25.1347)
		- Refresh the profession section on recipe tracking, settled bag changes, currency changes, item-name loads, and world entry; removing one tracked recipe now leaves the others visible and reload restores the tracked list. (2026.09.26.0900)
		- Keep the global type function available during CONTENT_TRACKING_UPDATE diagnostics and use the achievement content type constant; rely on the existing tracked-achievement updater for one refresh after a Shift+click untrack. (2026.09.26.0920)
		- Refresh tracked recipe counts when the bank opens or bank slots change, so stored reagent totals appear without waiting for a bag update. (2026.09.26.1007)

	ProfileManager.lua
		- Routed profile-apply timers, combat-lockdown checks, and error-handler lookup through the shared API, preserving original expressions so profile restoration retains its deferral and error-reporting behavior across clients. (2026.09.25.0856)
		- Reapplied the active profile's tracker-section layout when profiles change or reset, including restoration of the original layout when leaving a custom order. (2026.09.26.1207)

	QuestingModule.lua
		- Migrated root tracker quest/objective/reward, item/aura, map, scenario, party-progress, and timer calls plus optional API references to the central API, retaining dated source comments and preserving the UI widget/frame operations. (2026.09.25.0856)
		- Sized the achievement section from rendered headers and criteria, retained that height through quest redraws, and refreshed the tracker scroll range after wrapped text settles. Let the scroll child keep its measured height instead of constraining it to the viewport, so all achievements remain reachable below the fixed search row. (2026.09.25.1746)
		- Built a dedicated, dynamically sized Profession child frame above Achievements with clickable recipe and reagent rows, recipe/item tooltips, learned-recipe opening and unlearned-recipe inspection, and green completion counts; reanchor and measure the scroll area as sections change. (2026.09.26.0900)
		- Made Shift+left-click on a profession title or ingredient untrack that row's recipe, including its recraft state, while an ordinary left-click still opens the recipe. (2026.09.26.0905)
		- Reevaluate tracker visibility after the Profession child frame shows or hides, so tracking a recipe alone opens the Quest Tracker and removing the last recipe restores its empty-frame behavior. (2026.09.26.0908)
		- Format numeric achievement criteria from their quantity and total fields, using a compact current/required count for single progress criteria, and fall back to the achievement description when no usable criterion text exists; retain all individual criteria in the tracker. (2026.09.26.0919)
		- Populate achievement header tooltips from the game's achievement link so category, criteria completion, and icon match the underlying achievement data, while retaining an ID line and a basic fallback when no link is available. (2026.09.26.0919)
		- Make Shift+left-click on an achievement title stop manually tracking that achievement and dismiss its tooltip, while ordinary left-click still opens the achievement. (2026.09.26.0920)
		- Follow up the numeric criteria display by retaining its objective text after the current/required count, so single-criterion achievements show both progress and purpose rather than an isolated fraction. (2026.09.26.0921)
		- Routed new profession and achievement tooltip, tracking, recipe-opening, and modifier-key actions through RQE.API while retaining the existing tracker display and click behavior. (2026.09.26.0934)
		- Added a material-limited craft count to each tracked recipe title by taking the smallest whole-number count across its required reagent rows; recipes without a measurable required reagent retain their plain title. (2026.09.26.1146)
		- Routed fixed-order quest, Task, recipe, and child-frame anchor paths through the selected custom tracker layout when active, preventing reverse anchors from clearing the Quest Tracker or raising circular SetPoint errors in Retail and Forever. (2026.09.26.1249)
		- Routed Retail/Forever quest and Task redraws through the managed layout whenever a section is collapsed, kept the Achievement header and its button intact, and reserved title width for ellipsis before the button. (2026.09.26.1331)
		- Exposed the tracked-recipe count to section presentation so the Profession border appears only with tracked recipes while its collapsed header preserves the selected profile state. (2026.09.26.1331)
		- Parent tracked Retail/Forever quest rows to their actual Campaign or Normal section instead of the common scroll content, including reused rows that change category, so collapse clips the entire quest row. (2026.09.26.1351)
		- Saved Profession's full rendered recipe-and-ingredient height before section presentation can clamp it to a collapsed header, preventing Achievements from anchoring across visible ingredients after expansion. (2026.09.26.1351)
		- Retain Retail/Forever Campaign and Normal measured content heights across redraws when a collapsed predecessor temporarily leaves the next section's coordinates unresolved, avoiding its oversized count-based height. (2026.09.26.1402)
		- Enlarged Retail/Forever Quest Tracker Search and Restore in both visual modes, retaining their fixed row and input-field anchors and applying scoped themed styling only to these actions. (2026.09.26.1441)

	RQE-Camelot.TOC
		- Loaded RQE_API.lua before the root Core.lua and ProfileManager.lua so Forever has its unified client API available during root-module initialization; interface and version metadata are unchanged. (2026.09.25.0856)
		- Loaded the shared tracker-order module after Forever's tracker frames so profile-specific section ordering is available without changing version metadata. (2026.09.26.1207)

	RQE-Classic.toc
		- Loaded the shared tracker-order module after the Classic/SoD tracker frames so its section-order controls can reflow visible sections. (2026.09.26.1207)

	RQE-Tbc.toc
		- Loaded the shared tracker-order module after the TBC Anniversary tracker frames so its section-order controls can reflow visible sections. (2026.09.26.1207)

	RQE.toc
		- Updated version# (2026.09.24.0056)
		- Loaded RQE_API.lua before the root Core.lua and ProfileManager.lua so Retail metadata reads and hook registration can use the unified API during file loading; interface and version metadata are unchanged. (2026.09.25.0856)
		- Loaded the shared tracker-order module after Retail's tracker frames, retaining the existing TOC version metadata. (2026.09.26.1207)

	RQE_API.lua
		- Added the RQE.API.Client surface for all 298 audited game API names, including those still called directly in the untouched Classic/TBC files; native dispatch preserves multiple returns, nils, booleans, callback arguments, and timer handles, while ResolveClientAPI distinguishes real/native-or-adapted support from unsupported defaults. (2026.09.25.0856)
		- Separated the real game version from API-generation routing: Forever 1.60 selects the Midnight API generation, while Classic/SoD and Anniversary retain legacy quest-log adapters. Captured native namespaces before existing compatibility shims and kept all new dispatch inside RQE without replacing native Blizzard methods. (2026.09.25.0856)
		- Added explicit bidirectional item/container/spell/merchant conversions, spell-bank conversion, legacy aura/gossip and scenario adapters, quest-ID/log-index and watch helpers, and selected-quest reward lookups that restore selection after success or error. Unsupported APIs use explicit nil/false/count/list contracts without pretending unsupported transactions succeeded. (2026.09.25.0856)
		- Filled modern flat map/waypoint/watch/scenario helper gaps, unified quest-description access, retained Forever quest-ID validation, and reconciled both merchant helper contracts with the native MerchantItemInfo table. (2026.09.25.0856)
		- Added tracker-facing profession data and action helpers plus tooltip and achievement-untracking helpers, keeping their game API calls in the shared Retail/Forever API layer. (2026.09.26.0934)
		- Count each distinct reagent item across carried inventory, personal bank, reagent bank, and account bank, and combine the eligible quality variants for a recipe slot without double-counting IDs. (2026.09.26.1007)

	RQE_ModelPreview.lua
		- Routed preview-load timers and cursor-position queries through the shared API with original-call comments; model widget calls and preview layout remain unchanged. (2026.09.25.0856)

	RQEDatabase.lua
		- Set quest 11999 and 12000 step 2 to complete on the Plans objective and added an inventory failure target of step 1, so consuming an empty Personal Effects bag restores the collect instruction and macro. (2026.09.24.2157)
		- Updated dynamic Auction House macros in the database to omit the quantity variable, using RQE:SearchPreparePurchaseConfirmAH(itemID) so nil selects the remaining-objective calculation without global-variable collisions. Kept explicit numeric quantities for inventory-based purchases, including quest 29517 Shiny Bauble (10), Coarse Thread (5), and Blue Dye (5) macros. (2026.09.25.0939)

	RQEFrame.lua
		- Let step rendering rebind the prior selected step and waypoint buttons from numeric indices after pooled objects clear their old stepIndex fields. (2026.09.24.1604)
		- Assigned every rebuilt Retail step button its index with manual step controls disabled, so a quest progress redraw cannot leave automatic step evaluation reading a nil button index and falling back to step 1. (2026.09.24.1626)
		- Migrated root Quest Helper quest, item, map, party-progress, LFG, addon, and timer calls and availability checks to the central API with dated original-source comments; resolved the quest ID before reading quest text and treated a false listing result as a failure instead of logging success. (2026.09.25.0857)

	RQEMacro.lua
		- Routed macro creation/edit/deletion, item and spell lookups/cooldowns, quest checks, timing, and combat/input checks through the central API, preserving dated original-source comments and the existing protected-action call context. (2026.09.25.0856)

	RQEMinimap.lua
		- Routed launcher addon checks, waypoint clearing, timers, cursor/screen queries, and combat/modifier state through the unified API, retaining original-call comments and leaving minimap widget behavior intact. (2026.09.25.0856)

	TrackerOrder.lua
		- Normalized and saved section keys per AceDB profile, preserved each client's existing order as its default, and provided immediate move/reset operations without changing the default anchoring path. (2026.09.26.1207)
		- Reanchored visible Scenario, Campaign/Meta, Normal, World, Bonus, Task, Profession, and Achievement sections after legacy renderer updates and section visibility/size changes; coalesced scroll-range refreshes and measured Classic/TBC reordered content so bottom sections remain reachable. (2026.09.26.1207)
		- Detached every tracker section before applying a reordered anchor chain, restored the default chain before its next fixed-order render, and ignored stale custom-order scroll callbacks after reset to avoid circular dependencies and residual layout changes. (2026.09.26.1249)
		- Added profile-saved collapse buttons to every non-Scenario child header using the Quest Tracker chevrons, with title ellipsis, header-only collapsed height, and section borders shown only for expanded tracked content. (2026.09.26.1331)
		- Reflowed visible sections in profile order after toggles and independent redraws, anchoring below a collapsed header with a modest gap or below the final rendered item of an expanded section, while restoring default anchors when no managed layout remains. (2026.09.26.1331)
		- Restore and enforce Profession's separately recorded full content height on expansion before anchoring the following visible section, while preserving the collapsed header height and profile-specific section order. (2026.09.26.1351)
		- Recheck visible quest-section heights after the ordered anchor chain settles, then reflow and update the scroll range when an initial redraw retained a coarse height beneath a collapsed predecessor. (2026.09.26.1402)
		- Sized only child-section themed collapse/expand chevrons to 20 pixels, leaving a border gap without changing the main Quest Tracker header button. (2026.09.26.1417)

	UITheme.lua
		- Raised only the themed tracker Search and Restore button heights and cropped transparent margins from their shared wide-button art, making Azure & Gold borders and label padding more visible without changing other text buttons. (2026.09.26.1441)

	WaypointManager.lua
		- Migrated root waypoint/map/POI, quest-location, supertracking, addon, and timer calls to the central API with dated original expressions so the selected client implementation owns waypoint API differences. (2026.09.25.0856)

	WPUtil.lua
		- Routed shared waypoint map/player-position, movement/time, addon, and deferred-update calls and availability checks through the central API, preserving dated comments and existing coordinate/path calculations. (2026.09.25.0856)


12.1.0.9 (2026.09.24)

	**HIGHLIGHTS**
		- Refreshed RQE's in-game icons with a square AddOns/data-broker image and a matching round minimap image; the configuration header now shows the square icon too.
		- Fixed the data-broker shortcut menu appearing far from its launcher by anchoring it directly beneath the clicked icon.
		- Moved Quest Helper and Quest Tracker position-and-size lock controls into the bottom section of their right-click menus, directly above Hide Frames.
		- Open Sandbox now appears in Quest Helper and Quest Tracker right-click menus only when RQE Contribution is loaded.
		- Classic and TBC Quest Helper and Quest Tracker menus now also hide Open Sandbox unless RQE Contribution is loaded.
		- Reduced repeated Quest Helper rendering and background refresh work while preserving quest links, route controls, and NPC/object previews; fixed an unset-font error when clearing unused coordinate labels.
		- Repeatedly hovering the same NPC/object preview no longer reloads it or resets its pan and zoom, and closing it stops pending loading and interaction work.
		- Restored immediate Blizzard Objective Tracker visibility checks to prevent brief flashes when moving or tracking quests while RQE's tracker is active.
		- Restored INFO and INFO+ event, payload, and per-event chat diagnostics in both AddOn Settings and RQE's configuration window across supported clients.

	Client_Classic/Core.lua
		- Reused rich-text hover regions and one hidden measurement FontString per content owner, released old hover callbacks even for empty text, and returned Separate Focus paragraphs/routes to their pools on clear; quest clears now cancel queued focus refreshes and immediately close quest-bound previews without hiding direct-test previews. (2026.09.23.1647)
		- Corrected the saved default for Show Event Debug Info and added a disabled periodic-check trace default; the optional INFO+ periodic trace now prints its selected quest ID. (2026.09.23.2135)

	Client_Classic/EventManager.lua
		- Queued the shared quest-status Separate Focus refresh so quest-log, POI, and progress event bursts share one short delayed rebuild while explicit step selections remain immediate. (2026.09.23.1647)
		- Restored filtered event-name tracing at INFO+ and payload tracing at INFO/INFO+; added chat output for formerly inert ADDON_LOADED, CLIENT_SCENE_CLOSED, QUEST_LOOT_RECEIVED, QUEST_REMOVED, and UPDATE_INSTANCE_INFO switches. (2026.09.23.2135)

	Client_Classic/QuestingModule.lua
		- Moved the Quest Tracker lock/unlock action directly above Hide Frames in both quest-specific and frame-background menus, keeping the action available without leading the menu. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in the quest-specific Quest Tracker menu, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1045)

	Client_Classic/RQEFrame.lua
		- Moved the Quest Helper lock/unlock action below the final separator and above Hide Frames in both right-click menus; kept Reset Frames immediately after Hide Frames when debug options are shown. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in both Quest Helper right-click menus, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1045)
		- Reused step labels, coordinate labels, numbered buttons/decorations, and Separate Focus FontString/SimpleHTML paragraphs; rebuilt current-step lookup arrays, kept stable per-step button identities, released callbacks on clear, cancelled superseded queued focus refreshes, and coalesced delayed step-layout updates to prevent per-refresh UI accumulation. (2026.09.23.1647)

	Client_TBC/Core.lua
		- Reused rich-text hover regions and one hidden measurement FontString per content owner, released old hover callbacks even for empty text, and returned Separate Focus paragraphs/routes to their pools on clear; quest clears now cancel queued focus refreshes and immediately close quest-bound previews without hiding direct-test previews. (2026.09.23.1647)
		- Corrected the saved default for Show Event Debug Info and added a disabled periodic-check trace default; the optional INFO+ periodic trace now prints its selected quest ID. (2026.09.23.2135)

	Client_TBC/EventManager.lua
		- Queued the shared quest-status Separate Focus refresh so quest-log, POI, and progress event bursts share one short delayed rebuild while explicit step selections remain immediate. (2026.09.23.1647)
		- Restored filtered event-name tracing at INFO+ and payload tracing at INFO/INFO+; added chat output for formerly inert ADDON_LOADED, CLIENT_SCENE_CLOSED, QUEST_LOOT_RECEIVED, QUEST_REMOVED, and UPDATE_INSTANCE_INFO switches. (2026.09.23.2135)

	Client_TBC/QuestingModule.lua
		- Moved the Quest Tracker lock/unlock action directly above Hide Frames in both quest-specific and frame-background menus, keeping the action available without leading the menu. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in the quest-specific Quest Tracker menu, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1045)

	Client_TBC/RQEFrame.lua
		- Moved the Quest Helper lock/unlock action below the final separator and above Hide Frames in both right-click menus; kept Reset Frames immediately after Hide Frames when debug options are shown. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in both Quest Helper right-click menus, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1045)
		- Reused step labels, coordinate labels, numbered buttons/decorations, and Separate Focus FontString/SimpleHTML paragraphs; rebuilt current-step lookup arrays, kept stable per-step button identities, released callbacks on clear, cancelled superseded queued focus refreshes, and coalesced delayed step-layout updates to prevent per-refresh UI accumulation. (2026.09.23.1647)

	ConfigTheme.lua
		- Replaced the standalone configuration header's old portrait path with the square rhodan icon texture and showed its complete image without cropping, keeping the settings window aligned with the refreshed in-game branding. (2026.09.22.1348)
		- Composed the shared Debug Options page with INFO event/payload switches and grouped INFO+ system, quest, and encounter trace switches from the existing profile flags, so both settings surfaces expose the same controls on every client. (2026.09.23.2135)

	Core.lua
		- Reused rich-text hover regions and one hidden measurement FontString per content owner, released old hover callbacks even for empty text, and returned Separate Focus paragraphs/routes to their pools on clear; quest clears now cancel queued focus refreshes and immediately close quest-bound previews without hiding direct-test previews. (2026.09.23.1647)
		- Corrected the saved default for Show Event Debug Info and added a disabled periodic-check trace default; the optional INFO+ periodic trace now prints its selected quest ID. (2026.09.23.2135)

	EventManager.lua
		- Queued the shared quest-status Separate Focus refresh so quest-log, POI, and progress event bursts share one short delayed rebuild while explicit step selections remain immediate. (2026.09.23.1647)
		- Restored filtered event-name tracing at INFO+ and payload tracing at INFO/INFO+; added chat output for formerly inert ADDON_LOADED, CLIENT_SCENE_CLOSED, QUEST_LOOT_RECEIVED, QUEST_REMOVED, and UPDATE_INSTANCE_INFO switches. (2026.09.23.2135)

	QuestingModule.lua
		- Moved the Quest Tracker lock/unlock action directly above Hide Frames in both quest-specific and frame-background menus, keeping the action available without leading the menu. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in the quest-specific Quest Tracker menu, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1042)
		- Throttled the Retail objective-tracker visibility watchdog to half-second checks instead of checking every rendered frame, retaining its scenario and combat guards and matching the existing Classic/TBC cadence. (2026.09.23.1647)
		- Removed the newly introduced half-second throttle from the Retail objective-tracker visibility watchdog, restoring its original every-frame OnUpdate cadence to address Blizzard tracker flashes after movement or quest-tracking updates; retained scenario, combat, and profile guards and all other performance improvements. (2026.09.23.1659)

	RQE.toc
		- Updated version# (2026.09.22.1407)

	RQE_API.lua
		- Added shared render pools keyed by content owner, rendering group, widget type, and optional stable slot; recycling clears transient scripts, tooltip ownership, anchors, and quest references while retaining reusable UI objects and a single hidden text-measurement region per owner. (2026.09.23.1647)
		- Gave pooled FontStrings a default GameFontNormal font and guarded text clearing for legacy fontless regions; stopped cleanup from touching unconfigured Button text, preventing the reported FontString:SetText(): Font not set error on unused coordinate labels. (2026.09.23.1647)
		- Added a cancellable 50 ms Separate Focus refresh queue that combines event bursts without delaying direct step-selection refreshes. (2026.09.23.1647)

	RQE_ModelPreview.lua
		- Kept the singleton NPC/object viewer while deduplicating repeated hovers for the same ready/loading subject and quest context, preserving pan/zoom; failed loads remain retryable and changed explicit image paths still replace the preview. (2026.09.23.1647)
		- Replaced anonymous load timeouts with cancellable timers, cancels them on model readiness/replacement/hide, and disables context/drag updates while closed; hiding clears model options, the live model, and the image texture, while stale timeout/model callbacks cannot restore a closed preview. (2026.09.23.1647)

	RQEDatabase.lua
		- Added additional Horde quests to the DB for Borean Tundra and some in Dragonflight. (2026.09.24.0055)

	RQEFrame.lua
		- Moved the Quest Helper lock/unlock action below the final separator and above Hide Frames in both right-click menus; kept Reset Frames immediately after Hide Frames when debug options are shown. (2026.09.22.2146)
		- Moved Open Sandbox inside the RQE_Contribution loaded check in both Quest Helper right-click menus, so the editor shortcut appears only with the companion addon loaded. (2026.09.23.1042)
		- Reused step labels, coordinate labels, numbered buttons/decorations, and Separate Focus FontString/SimpleHTML paragraphs; rebuilt current-step lookup arrays, kept stable per-step button identities, released callbacks on clear, cancelled superseded queued focus refreshes, and coalesced delayed step-layout updates to prevent per-refresh UI accumulation. (2026.09.23.1647)

	RQEMacro.lua
		- Limited Magic Button macro parsing, item-count lookup, and cooldown-state polling to ten checks per second instead of the rendering frame rate; retained native cooldown animation, quantity display, no-macro cleanup, and existing combat restrictions. (2026.09.23.1647)

	RQEMinimap.lua
		- Anchored the main launcher menu beneath the actual clicked data-broker display instead of relying on a specific broker-frame name and detached fallback offset, while preserving the minimap button's placement behavior. (2026.09.22.1348)

	WPUtil.lua
		- Reused Separate Focus ordered-route buttons and their label regions by row, replacing current quest/step/point data and scripts on each rebuild and releasing obsolete route rows and tooltip updates on clear. (2026.09.23.1647)


12.1.0.8 (2026.09.22)

	**HIGHLIGHTS**
		- Added a reusable in-game 3D preview window for NPC creature IDs and mapped world-object models, including direct `/run` testing helpers.
		- Step-description NPC and object links now open persistent previews on mouseover, with object images supplied by RQE and per-profile placement, size, and enable controls.
		- Object previews now support numeric IDs and author-defined alphanumeric image keys such as F00483 without relying on unavailable Blizzard GameObject model lookup.
		- NPC previews now center creature models within the popup instead of leaving them crowded into its lower-left corner.
		- NPC and object previews now support drag-to-pan and mouse-wheel zoom, while a dedicated Azure & Gold title bar moves the popup independently.
		- Creature and object previews now close automatically when the active quest step or supertracked quest changes, while hovering another preview link replaces the current subject immediately.
		- Azure & Gold now adds draggable, proportional scroll indicators to the full Quest Helper and its Separate Focus panel, with mouse-wheel support and no stock arrow buttons.
		- Clearing the Quest Helper with its C button now closes any open NPC or object preview as part of the same reset.
		- Empty Quest Helper and Separate Focus panels no longer show scroll indicators when there is no quest or focused-step content to scroll.
		- Quest Helper and Quest Tracker positions and sizes can now be locked independently from their right-click menus, with each profile defaulting to unlocked.
		- Quest-linked NPC and object previews now close when the Quest Helper no longer contains searched or supertracked quest content, while direct testing previews remain available.
		- Custom object preview keys beginning with a letter now keep their internal key out of the popup title, while official numeric object IDs remain visible.
		- Quest Helper and Quest Tracker lock controls are now available in both Blizzard AddOn Settings and RQE's standalone configuration window and stay synchronized with the right-click menus.
		- Every standalone configuration tab now opens with a trackless Golden Yellow scrollbar already initialized, without stock scrollbar arrows or requiring a window resize.
		- Fixed reversed scrollbar dragging in the configuration window, Quest Helper, Separate Focus, and Quest Tracker, and made thin scrollbars easier to grab without changing mouse-wheel behavior.
		- Object preview links now resolve images by ID or custom key independently of link wording; preview titles use the descriptive filename and hide letter-prefixed custom IDs.

	Buttons.lua
		- Closed and reset the shared NPC/object preview from the centralized Quest Helper clear action, so a confirmed C-button clear cannot leave an unrelated preview window open. (2026.09.21.2321)
		- Kept the Quest Tracker resize grip hidden when a locked tracker is restored from its minimized state, preventing maximize from bypassing the saved lock. (2026.09.22.0001)

	Client_Classic/Config.lua
		- Added profile-backed NPC/object preview enable, anchor, RQEFrame-relative anchor, X/Y offset, and scale controls to both Season of Discovery/Forever configuration interfaces. (2026.09.21.2016)
		- Added live Quest Helper and Quest Tracker position-and-size lock toggles to both Classic/Season of Discovery configuration interfaces, backed by the active account-wide AceDB profile while leaving numeric geometry controls usable. (2026.09.22.0001)

	Client_Classic/Core.lua
		- Added default-enabled per-profile preview layout settings and rich {npc:ID:name}/{object:key:name} rendering with wrapped mouseover regions for Season of Discovery and Forever. (2026.09.21.2016)
		- Reset Classic/Season of Discovery Quest Helper and Separate Focus scroll positions, ranges, child height, and themed indicators when their content is cleared, preventing the fixed Compass control from creating false overflow. (2026.09.21.2327)
		- Added unlocked-by-default per-profile Quest Helper and Quest Tracker lock values, and marked mouseover description previews as quest-bound so Classic/Season of Discovery safety clears can dismiss them without affecting direct testing previews. (2026.09.21.2344)

	Client_Classic/QuestingModule.lua
		- Added a profile-backed right-click Lock/Unlock Quest Tracker Position & Size action for Classic/Season of Discovery; locking disables both dragging and the resize grip while preserving menu access, and unlocking restores both controls. (2026.09.21.2344)
		- Notified the shared Frame Settings page after Classic/Season of Discovery Quest Tracker lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied the shared cursor-to-scroll drag controller to the Classic/Season of Discovery Quest Tracker so dragging down increases its scroll offset while retaining existing wheel input. (2026.09.22.1022)

	Client_Classic/RQEFrame.lua
		- Recognized NPC and alphanumeric object image tags in Season of Discovery/Forever step descriptions, including SeparateFocusFrame hyperlink rendering and persistent preview activation. (2026.09.21.2016)
		- Replaced the Classic/Season of Discovery Quest Helper's fixed-height scroll estimate and stock arrow scrollbar with actual rendered-content measurement and a draggable proportional Golden Yellow thumb; added a separately draggable Azure thumb for overflowing Separate Focus content, synchronized both with mouse-wheel input, and kept both indicators hidden in legacy mode. (2026.09.21.2315)
		- Required a positive tracked/displayed quest or visible quest heading before showing the Classic/Season of Discovery Quest Helper thumb, eliminating its empty-frame indicator even when stale geometry still reports overflow. (2026.09.21.2327)
		- Added a profile-backed right-click Lock/Unlock Quest Helper Position & Size action for Classic/Season of Discovery, hiding its resize grip and disabling movement while locked; hyperlink-triggered previews now participate in quest-empty cleanup. (2026.09.21.2344)
		- Notified the shared Frame Settings page after Classic/Season of Discovery Quest Helper lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied explicit downward-positive dragging to the Classic/Season of Discovery Quest Helper and Separate Focus scrollbars, widened their invisible grab areas, and capped proportional thumbs at their track heights without changing wheel behavior or theme visibility. (2026.09.22.1022)

	Client_TBC/Config.lua
		- Added profile-backed NPC/object preview enable, anchor, RQEFrame-relative anchor, X/Y offset, and scale controls to both TBC Anniversary configuration interfaces. (2026.09.21.2016)
		- Added live Quest Helper and Quest Tracker position-and-size lock toggles to both TBC Anniversary configuration interfaces, backed by the active account-wide AceDB profile while leaving numeric geometry controls usable. (2026.09.22.0001)

	Client_TBC/Core.lua
		- Added default-enabled per-profile preview layout settings and rich {npc:ID:name}/{object:key:name} rendering with wrapped mouseover regions for TBC Anniversary. (2026.09.21.2016)
		- Reset TBC Anniversary Quest Helper and Separate Focus scroll positions, ranges, child height, and themed indicators when their content is cleared, preventing the fixed Compass control from creating false overflow. (2026.09.21.2327)
		- Added unlocked-by-default per-profile Quest Helper and Quest Tracker lock values, and marked mouseover description previews as quest-bound so TBC Anniversary safety clears can dismiss them without affecting direct testing previews. (2026.09.21.2344)

	Client_TBC/QuestingModule.lua
		- Added a profile-backed right-click Lock/Unlock Quest Tracker Position & Size action for TBC Anniversary; locking disables both dragging and the resize grip while preserving menu access, and unlocking restores both controls. (2026.09.21.2344)
		- Notified the shared Frame Settings page after TBC Anniversary Quest Tracker lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied the shared cursor-to-scroll drag controller to the TBC Anniversary Quest Tracker so dragging down increases its scroll offset while retaining existing wheel input. (2026.09.22.1022)

	Client_TBC/RQEFrame.lua
		- Recognized NPC and alphanumeric object image tags in TBC Anniversary step descriptions, including SeparateFocusFrame hyperlink rendering and persistent preview activation. (2026.09.21.2016)
		- Replaced the TBC Anniversary Quest Helper's fixed-height scroll estimate and stock arrow scrollbar with actual rendered-content measurement and a draggable proportional Golden Yellow thumb; added a separately draggable Azure thumb for overflowing Separate Focus content, synchronized both with mouse-wheel input, and kept both indicators hidden in legacy mode. (2026.09.21.2315)
		- Required a positive tracked/displayed quest or visible quest heading before showing the TBC Anniversary Quest Helper thumb, eliminating its empty-frame indicator even when stale geometry still reports overflow. (2026.09.21.2327)
		- Added a profile-backed right-click Lock/Unlock Quest Helper Position & Size action for TBC Anniversary, hiding its resize grip and disabling movement while locked; hyperlink-triggered previews now participate in quest-empty cleanup. (2026.09.21.2344)
		- Notified the shared Frame Settings page after TBC Anniversary Quest Helper lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied explicit downward-positive dragging to the TBC Anniversary Quest Helper and Separate Focus scrollbars, widened their invisible grab areas, and capped proportional thumbs at their track heights without changing wheel behavior or theme visibility. (2026.09.22.1022)

	Config.lua
		- Added profile-backed NPC/object preview enable, anchor, RQEFrame-relative anchor, X/Y offset, and scale controls to both Retail/Forever configuration interfaces. (2026.09.21.2016)
		- Added live Quest Helper and Quest Tracker position-and-size lock toggles to both Retail/Forever configuration interfaces, backed by the active account-wide AceDB profile while leaving numeric geometry controls usable. (2026.09.22.0001)

	ConfigTheme.lua
		- Placed the creature/object preview settings group on the composed Frame settings page so Blizzard AddOn Settings exposes the same controls as RQE's standalone window. (2026.09.21.2016)
		- Added the lock controls to each composed layout section and replaced the standalone window's pooled stock scrollbars with always-initialized proportional Golden Yellow thumbs; removed their tracks/arrows, forced a settled opening layout, retained mouse-wheel and thumb dragging, and restores native scrollbar presentation if a pooled widget is reused by Blizzard Settings. (2026.09.22.0001)
		- Replaced native proportional-thumb dragging with the shared downward-positive controller, forwarded wheel input to the existing AceGUI handler, preserved the wider transparent grab area during styling refreshes, and hid it when pooled widgets return to native Blizzard Settings styling. (2026.09.22.1022)

	Core.lua
		- Added default-enabled per-profile preview layout settings and rich {npc:ID:name}/{object:key:name} rendering with wrapped mouseover regions for Retail/Forever. (2026.09.21.2016)
		- Reset Retail/Forever Quest Helper and Separate Focus scroll positions, ranges, child height, and themed indicators when their content is cleared, preventing the fixed Compass control from creating false overflow. (2026.09.21.2327)
		- Added unlocked-by-default per-profile Quest Helper and Quest Tracker lock values, and marked mouseover description previews as quest-bound so Retail/Forever safety clears can dismiss them without affecting direct testing previews. (2026.09.21.2344)

	ProfileManager.lua
		- Reapplied the selected profile's preview layout during profile restoration and closes an open preview immediately when the newly selected profile disables mouseover previews. (2026.09.21.2016)
		- Reapplied the selected profile's independent Quest Helper and Quest Tracker lock states after profile changes without rewriting the saved choices. (2026.09.21.2344)

	QuestingModule.lua
		- Added a profile-backed right-click Lock/Unlock Quest Tracker Position & Size action for Retail/Forever; locking disables both dragging and the resize grip while preserving menu access, and unlocking restores both controls. (2026.09.21.2344)
		- Notified the shared Frame Settings page after Retail/Forever Quest Tracker lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied the shared downward-positive drag controller to the Retail/Forever Quest Tracker, retained its existing wheel handler, and capped the proportional thumb at its track height for small layouts. (2026.09.22.1022)

	RQE-Camelot.TOC
		- Loaded the shared creature/object model-preview module immediately after the centralized API layer for Classic Forever. (2026.09.21.1828)
		- Loaded the shared object-image catalog before the preview viewer for Classic Forever, enabling ID-based image lookup and filename-derived titles. (2026.09.22.1049)

	RQE-Classic.toc
		- Loaded the shared creature/object model-preview module immediately after the centralized API layer for Season of Discovery. (2026.09.21.1828)
		- Loaded the shared object-image catalog before the preview viewer for Season of Discovery, enabling ID-based image lookup and filename-derived titles. (2026.09.22.1049)

	RQE-Tbc.toc
		- Loaded the shared creature/object model-preview module immediately after the centralized API layer for TBC Anniversary. (2026.09.21.1828)
		- Loaded the shared object-image catalog before the preview viewer for TBC Anniversary, enabling ID-based image lookup and filename-derived titles. (2026.09.22.1049)

	RQE.toc
		- Updated version# (2026.09.21.1812)
		- Loaded the shared creature/object model-preview module immediately after the centralized API layer for Retail. (2026.09.21.1828)
		- Loaded the shared object-image catalog before the Retail preview viewer, enabling ID-based image lookup and filename-derived titles without changing the addon version. (2026.09.22.1049)

	RQE_API.lua
		- Added client-aware creation, clearing, positioning, creature-ID loading, and model-file loading wrappers for reusable preview widgets; Retail prefers CinematicModel while re-release clients prefer PlayerModel, with guarded fallback in both directions. (2026.09.21.1828)
		- Kept GameObject entry IDs distinct from model file IDs because Blizzard exposes direct SetCreature loading but no equivalent SetGameObject model lookup, preventing unrelated assets from being rendered accidentally. (2026.09.21.1828)
		- Removed the unsupported object model-file loading wrapper and reapplied NPC camera centering after SetCreature so object previews use bundled images while live NPC models remain correctly framed. (2026.09.21.2016)
		- Reset full-body portrait position and apply a compact-window screen-space camera offset after creature assignment, centering NPC models without changing their model scale. (2026.09.21.2210)
		- Retained a fresh camera-options table for each NPC load and always resets its camera-distance scale, allowing interactive pan/zoom changes without carrying the preceding NPC's zoom into a new preview. (2026.09.21.2227)
		- Added a shared scale-aware scrollbar drag controller with a 20-unit transparent hit area, explicit top-to-bottom cursor mapping, clamped values, track-click positioning, unchanged wheel callback forwarding, and drag cancellation on release or hide. (2026.09.22.1022)

	RQE_ModelPreview.lua
		- Added a movable, Escape-closeable model popup and public RQE.CreatureOrObject, RQE.NPC, RQE.Object, and RQE.Model testing helpers; invalid types, failed loads, and unmapped objects now produce explicit in-frame and chat feedback. (2026.09.21.1828)
		- Added a lightweight session object-model registry so future quest metadata can associate a GameObject entry ID with its Blizzard model file ID and optional camera settings without embedding screenshots. (2026.09.21.1828)
		- Replaced the experimental object-model registry and raw model helper with bundled TGA image previews keyed by numeric or alphanumeric names, retained Blizzard model loading for NPCs, and anchored the persistent closeable window to RQEFrame using per-profile point, offset, and scale values. (2026.09.21.2016)
		- Persisted drag-adjusted preview offsets back to the active profile while retaining the selected RQEFrame-relative anchor pair, so manually moved previews no longer snap back on the next mouseover. (2026.09.21.2027)
		- Resolved object tags to descriptive `<key> - <name>.tga` filenames first, with key-only TGA fallback and filename-safe label normalization, allowing authors to identify preview assets before inserting their tags into the quest database. (2026.09.21.2047)
		- Reapplied NPC camera framing from OnModelLoaded after Blizzard finishes installing the creature model, preventing late model loads from restoring the lower-left-biased default camera. (2026.09.21.2210)
		- Split the popup into a clipped interactive viewport and dedicated Azure & Gold title bar: dragging the viewport pans NPC models or zoomed object images, the mouse wheel zooms either preview with safe limits, dragging the header alone moves and saves the window, and every newly opened preview resets to its centered view. (2026.09.21.2227)
		- Captured the displayed quest, authoritative step index, supertracked quest, and preview identity for every opened NPC/object preview; the popup now closes after a real step or tracked-quest transition and clears the previous subject before another hover link replaces it, without reacting to partial objective progress. (2026.09.21.2315)
		- Distinguished quest-linked previews from direct `/run` testing previews, periodically closes only the former when no searched, supertracked, or visibly displayed Quest Helper content remains, and omits letter-prefixed custom object keys from popup titles while retaining numeric official object IDs. (2026.09.21.2344)
		- Stopped a stale internal displayed-quest ID from keeping a quest-linked preview open after the Quest Helper safety clear; an active search, supertrack, numeric visible quest heading, or visible quest name is now required. (2026.09.22.0005)
		- Resolved object texture paths and preview names from the shared key-indexed image catalog before legacy label/key-only fallbacks; kept hyperlink wording independent, retained explicit texture overrides and NPC behavior, and displayed official numeric IDs on a second title line while hiding letter-prefixed custom keys. (2026.09.22.1049)

	RQEDatabase.lua
		- Updated several quests (Alliance/Horde) in Borean Tundra within DB (2026.09.22.1407)

	RQEFrame.lua
		- Recognized NPC and alphanumeric object image tags in Retail/Forever step descriptions, including SeparateFocusFrame hyperlink rendering and persistent preview activation. (2026.09.21.2016)
		- Made the Retail/Forever Quest Helper scroll its complete measured document, including wrapped quest text, progress objectives, the Separate Focus panel as one unit, and every database step; added a theme-only proportional Golden Yellow thumb that supports direct dragging and mouse-wheel movement without a trough or arrow buttons. (2026.09.21.2315)
		- Added an independent proportional Azure #0057B8 thumb for overflowing Separate Focus content, with direct drag, targeted mouse-wheel movement, minimum thumb sizing, synchronized top resets, and hidden legacy/non-overflow states. (2026.09.21.2315)
		- Required a positive tracked/displayed quest or visible quest heading before showing the Retail/Forever Quest Helper thumb, eliminating its empty-frame indicator even when stale geometry still reports overflow. (2026.09.21.2327)
		- Added a profile-backed right-click Lock/Unlock Quest Helper Position & Size action for Retail/Forever, hiding its resize grip and disabling movement while locked; hyperlink-triggered previews now participate in quest-empty cleanup. (2026.09.21.2344)
		- Notified the shared Frame Settings page after Retail/Forever Quest Helper lock changes so right-click and configuration controls remain synchronized. (2026.09.22.0001)
		- Applied explicit downward-positive dragging to the Retail/Forever Quest Helper and Separate Focus scrollbars, widened their invisible grab areas, and capped proportional thumbs at their track heights without changing wheel behavior or theme visibility. (2026.09.22.1022)

	UITheme.lua
		- Reanchored and refreshed the Quest Helper and Separate Focus slider controllers whenever Azure & Gold reapplies responsive frame geometry, keeping each proportional thumb aligned with the current themed viewport and content range. (2026.09.21.2315)


12.1.0.7 (2026.09.21)

	**HIGHLIGHTS**
		- Standardized the default Quest Helper and Quest Tracker positions and sizes across Retail, Forever, Season of Discovery, and TBC Anniversary.
		- Centralized RQE frame geometry so profiles retain their custom layouts while Reset Position and Reset Size always restore the addon's compiled defaults.
		- RQE frame defaults can now be tuned independently for common game resolutions while preserving the existing layout for every resolution initially.
		- Profiles now consistently reapply both frame layouts and their related settings when switching, copying, resetting, or reloading.
		- Login/reload during combat now preserves saved frame geometry and restores it after combat instead of saving a temporary startup layout.
		- Data capture no longer changes saved logging preferences; timestamp toggles preserve the debug level, and clearing or switching macro bindings removes the previous override.
		- Protected saved quest tracking, searched-quest focus, and Retail step progress from early startup saves and delayed display refreshes.
		- Switching profiles now releases any Quest Tracker visibility suppression left by the previous profile's scenario mode.
		- Standalone settings now refresh their selected page after profile changes made through Blizzard AddOn Settings, including when reopened.
		- Broker and minimap AddOn Settings shortcuts now explain combat restrictions and open the requested page after combat instead of causing a protected-action error.
		- Coordinate text and location-bar layout no longer switch ahead of combat-deferred frame geometry when changing profiles.
		- Updated the compiled Quest Helper and Quest Tracker starting layouts across Retail, Forever, Season of Discovery, and TBC Anniversary, including every recognized screen-resolution preset.
		- Updated the Season of Discovery and TBC Anniversary default frame layouts while retaining their existing background opacity.
		- The Retail, Season of Discovery, and TBC Anniversary minimap and data-broker launcher now use a dedicated circular portrait icon.
		- Separated RQE's icon artwork so the physical minimap button is circular while the AddOns list and data-broker launcher retain the square portrait.
		- Retail and Forever font settings now include every bundled RQE typeface with live previews in the standalone configuration menu.
		- Azure & Gold now uses a clean draggable gold scroll indicator without stock scrollbar arrows; legacy mode keeps the indicator hidden while retaining mouse-wheel scrolling.
		- Retail and Forever percentage objectives now display a separate objective label and inset Azure progress bar, with the percentage centered inside and the existing text retained whenever Blizzard does not provide progress-bar data.
		- Font Color selectors now provide a unified expanded palette with live swatches in both configuration interfaces on every supported client.
		- Quest Description text now defaults to Sky Blue across Retail, Forever, Season of Discovery, and TBC Anniversary.
		- Font Color menus now use clearer reviewed names and follow a visual spectrum from warm colors through cool colors, purples, pinks, and neutrals.
		- Fixed Quest Tracker objectives changing line wraps during movement and refreshes across Retail, Forever, Season of Discovery, and TBC Anniversary, including Retail/Forever progress bars changing width.

	Buttons.lua
		- Routed the shared Quest Tracker maximize fallback through the centralized coded geometry instead of duplicating its default width and height, while retaining the active profile and live-frame precedence. (2026.09.20.1635)
		- Consolidated macro overrides on keyBindSetting, migrated legacy macroBindingKey only when no modern value exists, cleared previous bindings when unbinding or when the macro is missing, and deferred protected binding changes during combat on every client. (2026.09.20.1824)
		- Routed Retail/Forever Quest Tracker expansion through the custom scrollbar visibility refresh so Azure & Gold restores its thumb only for overflowing content and legacy mode never exposes it; other clients retain their existing slider restoration. (2026.09.21.1341)

	Client_Classic/Config.lua
		- Separated timestamp toggling from debugLevel and stored cleared macro keybindings as an explicit empty value so the saved selection reliably unbinds the previous override. (2026.09.20.1824)
		- Unified all five text-role color selectors on the shared 17-color palette, preserved the existing Lavender, Soft Rose, Silver, and Sky Blue choices, added ordered color-preview controls to Blizzard AddOn Settings and the standalone window, and corrected the Quest Description tooltip to identify its Sky Blue default. (2026.09.21.1443)
		- Renamed the #0057B8, #FF00FF, #FF7F00, #66CCFF, #B266FF, and #FF99CC dropdown displays to Cobalt, Fuchsia, Dark Orange, Maya Blue, Medium Purple, and Carnation Pink without changing their RGB values; reordered the complete palette by visible hue and updated the Quest Description default tooltip to Maya Blue. (2026.09.21.1501)

	Client_Classic/Core.lua
		- Changed the Classic/Season of Discovery Quest Tracker's missing-anchor fallback from CENTER to BOTTOMRIGHT, matching its saved defaults and reset behavior. (2026.09.20.1532)
		- Added the single Classic/Season of Discovery geometry source for both RQE-owned frames, wired AceDB defaults and all position/size application paths to prefer active-profile values, and made the INFO recovery resets explicitly bypass SavedVariables for the compiled TOPRIGHT -40/-285 at 420x335 and BOTTOMRIGHT -40/110 at 355x450 layouts. (2026.09.20.1635)
		- Added physical game-resolution detection and editable per-resolution Classic/Season of Discovery geometry presets, with the prior frame geometry repeated for each supplied resolution and as the fallback so existing behavior remains unchanged until individual rows are tuned. (2026.09.20.1647)
		- Removed repeated manual profile selection/fallback and delegated restoration, profile callbacks, and geometry updates to the shared guarded application path; explicit coded geometry resets still write the active profile before any combat-deferred application. (2026.09.20.1824)
		- Removed contribution capture writes and delayed timestamp resets from saved debug preferences; guarded tracking/focus restoration against event-driven saves and guaranteed temporary missing-data capture cleanup after producer errors. (2026.09.20.1824)
		- Deferred coordinate text updates while profile geometry is pending, allowing the shared application pass to restore text and layout together after combat. (2026.09.20.1942)
		- Updated the fallback and every recognized Classic/Season of Discovery resolution preset to Quest Helper TOPRIGHT -40/-235 at 420x345 and Quest Tracker BOTTOMRIGHT -40/130 at 355x465; AceDB profile defaults and INFO recovery resets inherit the same compiled geometry without changing opacity. (2026.09.20.2138)
		- Revised the fallback and every recognized Classic/Season of Discovery resolution preset to Quest Helper TOPRIGHT -40/-225 at 420x355 and Quest Tracker BOTTOMRIGHT -40/125 at 355x470, while preserving both existing 55% opacity defaults. (2026.09.20.2210)

	Client_Classic/EventManager.lua
		- Corrected the Classic/Season of Discovery login fallback for the Quest Tracker vertical offset from 150 to the shared default of 110. (2026.09.20.1530)
		- Added complete Classic/Season of Discovery login fallbacks for both frame anchors and Quest Helper offsets, ensuring partial profiles still resolve to TOPRIGHT at -40/-285 and BOTTOMRIGHT at -40/110. (2026.09.20.1532)
		- Replaced the Classic/Season of Discovery login-time position copies with the shared profile-aware geometry accessor for both RQEFrame and RQEQuestFrame. (2026.09.20.1635)
		- Removed independent startup frame anchors/sizes and repeated profile reselection, routed geometry to the shared combat retry path, and moved the initial quest restore schedule out of the gameplay login handler. (2026.09.20.1824)
		- Normalized searchedQuestID to a numeric ID or nil instead of an empty-table placeholder and guarded the delayed startup clear/restore refresh; preserved pending character state during early logout and included searched-only state in the login guard. (2026.09.20.1824)

	Client_Classic/QuestingModule.lua
		- Initialized the Classic/Season of Discovery Quest Tracker from its saved anchor with a BOTTOMRIGHT fallback instead of briefly placing BOTTOMRIGHT offsets relative to screen center. Default size remains 355 by 450. (2026.09.20.1530)
		- Initialized the Classic/Season of Discovery Quest Tracker's anchor, offsets, width, and height through the centralized profile-aware geometry source, eliminating its remaining duplicated startup defaults. (2026.09.20.1635)
		- Guarded Quest Tracker position and size persistence until the active profile has fully applied. (2026.09.20.1824)
		- Matched both normal-quest sizing passes and the world-quest sizing pass to the renderer's fixed 100-unit title and 110-unit objective/description margins, including the Classic/Season of Discovery zone/distance label; prevents movement and quest refreshes from alternating text widths while retaining actual frame resizing and other responsive element padding. (2026.09.21.1509)

	Client_Classic/RQEFrame.lua
		- Corrected the Classic/Season of Discovery Quest Helper's pre-profile horizontal fallback from 40 to -40 so its TOPRIGHT startup placement matches the shared default. Default size remains 420 by 335. (2026.09.20.1530)
		- Changed the Classic/Season of Discovery Quest Helper restore fallback from screen center to its TOPRIGHT -40/-285 default. (2026.09.20.1532)
		- Routed Classic/Season of Discovery Quest Helper creation and restoration through the centralized profile-aware geometry source, and normalized drag saves to the active profile's anchorPoint/xPos/yPos schema so later restores use the same values. (2026.09.20.1635)
		- Prevented drag/resize/logout callbacks from saving provisional, combat-delayed, or application-time geometry; routed ADDON_LOADED position restoration through the guarded shared path and restricted right-click coded-default recovery to INFO/INFO+. (2026.09.20.1824)

	Client_TBC/Config.lua
		- Separated timestamp toggling from debugLevel and stored cleared macro keybindings as an explicit empty value so the saved selection reliably unbinds the previous override. (2026.09.20.1824)
		- Unified all five text-role color selectors on the shared 17-color palette, preserved the existing Lavender, Soft Rose, Silver, and Sky Blue choices, added ordered color-preview controls to Blizzard AddOn Settings and the standalone window, and corrected the Quest Description tooltip to identify its Sky Blue default. (2026.09.21.1443)
		- Renamed the #0057B8, #FF00FF, #FF7F00, #66CCFF, #B266FF, and #FF99CC dropdown displays to Cobalt, Fuchsia, Dark Orange, Maya Blue, Medium Purple, and Carnation Pink without changing their RGB values; reordered the complete palette by visible hue and updated the Quest Description default tooltip to Maya Blue. (2026.09.21.1501)

	Client_TBC/Core.lua
		- Changed the TBC Anniversary Quest Tracker's missing-anchor fallback from CENTER to BOTTOMRIGHT, matching its saved defaults and reset behavior. (2026.09.20.1532)
		- Added the single TBC Anniversary geometry source for both RQE-owned frames, wired AceDB defaults and all position/size application paths to prefer active-profile values, and made the INFO recovery resets explicitly bypass SavedVariables for the compiled TOPRIGHT -40/-285 at 420x335 and BOTTOMRIGHT -40/110 at 355x450 layouts. (2026.09.20.1635)
		- Added physical game-resolution detection and editable per-resolution TBC Anniversary geometry presets, with the prior frame geometry repeated for each supplied resolution and as the fallback so existing behavior remains unchanged until individual rows are tuned. (2026.09.20.1647)
		- Removed repeated manual profile selection/fallback and delegated restoration, profile callbacks, and geometry updates to the shared guarded application path; explicit coded geometry resets still write the active profile before any combat-deferred application. (2026.09.20.1824)
		- Removed contribution capture writes and delayed timestamp resets from saved debug preferences; guarded tracking/focus restoration against event-driven saves and guaranteed temporary missing-data capture cleanup after producer errors. (2026.09.20.1824)
		- Deferred coordinate text updates while profile geometry is pending, allowing the shared application pass to restore text and layout together after combat. (2026.09.20.1942)
		- Updated the fallback and every recognized TBC Anniversary resolution preset to Quest Helper TOPRIGHT -40/-235 at 420x345 and Quest Tracker BOTTOMRIGHT -40/130 at 355x465; AceDB profile defaults and INFO recovery resets inherit the same compiled geometry without changing opacity. (2026.09.20.2138)
		- Revised the fallback and every recognized TBC Anniversary resolution preset to Quest Helper TOPRIGHT -40/-225 at 420x355 and Quest Tracker BOTTOMRIGHT -40/125 at 355x470, while preserving both existing 55% opacity defaults. (2026.09.20.2210)

	Client_TBC/EventManager.lua
		- Corrected the TBC Anniversary login fallback for the Quest Tracker vertical offset from 150 to the shared default of 110. (2026.09.20.1530)
		- Added complete TBC Anniversary login fallbacks for both frame anchors and Quest Helper offsets, ensuring partial profiles still resolve to TOPRIGHT at -40/-285 and BOTTOMRIGHT at -40/110. (2026.09.20.1532)
		- Replaced the TBC Anniversary login-time position copies with the shared profile-aware geometry accessor for both RQEFrame and RQEQuestFrame. (2026.09.20.1635)
		- Removed independent startup frame anchors/sizes and repeated profile reselection, routed geometry to the shared combat retry path, and moved the initial quest restore schedule out of the gameplay login handler. (2026.09.20.1824)
		- Normalized searchedQuestID to a numeric ID or nil instead of an empty-table placeholder and guarded the delayed startup clear/restore refresh; preserved pending character state during early logout and included searched-only state in the login guard. (2026.09.20.1824)

	Client_TBC/QuestingModule.lua
		- Initialized the TBC Anniversary Quest Tracker from its saved anchor with a BOTTOMRIGHT fallback instead of briefly placing BOTTOMRIGHT offsets relative to screen center. Default size remains 355 by 450. (2026.09.20.1530)
		- Initialized the TBC Anniversary Quest Tracker's anchor, offsets, width, and height through the centralized profile-aware geometry source, eliminating its remaining duplicated startup defaults. (2026.09.20.1635)
		- Guarded Quest Tracker position and size persistence until the active profile has fully applied. (2026.09.20.1824)
		- Matched both normal-quest sizing passes and the world-quest sizing pass to the renderer's fixed 100-unit title and 110-unit objective/description margins, including the TBC Anniversary zone/distance label; prevents movement and quest refreshes from alternating text widths while retaining actual frame resizing and other responsive element padding. (2026.09.21.1509)

	Client_TBC/RQEFrame.lua
		- Corrected the TBC Anniversary Quest Helper's pre-profile horizontal fallback from 40 to -40 so its TOPRIGHT startup placement matches the shared default. Default size remains 420 by 335. (2026.09.20.1530)
		- Changed the TBC Anniversary Quest Helper restore fallback from screen center to its TOPRIGHT -40/-285 default. (2026.09.20.1532)
		- Routed TBC Anniversary Quest Helper creation and restoration through the centralized profile-aware geometry source, and normalized drag saves to the active profile's anchorPoint/xPos/yPos schema so later restores use the same values. (2026.09.20.1635)
		- Prevented drag/resize/logout callbacks from saving provisional, combat-delayed, or application-time geometry; routed ADDON_LOADED position restoration through the guarded shared path and restricted right-click coded-default recovery to INFO/INFO+. (2026.09.20.1824)

	Config.lua
		- Separated timestamp toggling from debugLevel and stored cleared macro keybindings as an explicit empty value so the saved selection reliably unbinds the previous override. (2026.09.20.1824)
		- Added the shared bundled-font registry, resilient font-path lookup, preview-rendering dropdown widget, and reusable font selector to Retail/Forever; both AceConfig and standalone settings now expose all bundled typefaces for header, quest ID, quest name, direction, and quest-description text while preserving the existing SKURRI and FRIZQT__ defaults. (2026.09.20.2335)
		- Added the ordered 17-color font registry and shared RGB/hex conversion helpers, retained every prior choice, wired all five text roles in Blizzard AddOn Settings and the standalone window to color-preview dropdowns, and updated the Quest Description tooltip for its Sky Blue default. (2026.09.21.1443)
		- Renamed the #0057B8, #FF00FF, #FF7F00, #66CCFF, #B266FF, and #FF99CC dropdown displays to Cobalt, Fuchsia, Dark Orange, Maya Blue, Medium Purple, and Carnation Pink without changing their RGB values; reordered the complete palette by visible hue and updated the Quest Description default tooltip to Maya Blue. (2026.09.21.1501)

	ConfigTheme.lua
		- Tracked the standalone custom AceGUI page, subscribed it to AceConfig registry changes, and coalesced deferred page rebuilding after widget callbacks; refreshed the selected page on window show to eliminate stale profile names and lists after edits in Blizzard Settings. (2026.09.20.1942)
		- Guarded every registered-settings shortcut against combat, printed one explanatory message per pending request, and queued the latest category for a checked post-combat open without invoking protected Settings APIs during lockdown. (2026.09.20.1942)
		- Registered reusable AceGUI color-preview menu items and selected-value dropdown swatches, and made the custom color control inherit standard dropdown skinning in both native and ornate configuration presentations. (2026.09.21.1443)

	Core.lua
		- Changed the Retail/Forever Quest Tracker's missing-anchor fallback from CENTER to BOTTOMRIGHT, matching its saved defaults and reset behavior. (2026.09.20.1532)
		- Added the single Retail/Forever geometry source for both RQE-owned frames, wired AceDB defaults and all position/size application paths to prefer active-profile values, and made the INFO recovery resets explicitly bypass SavedVariables for the compiled TOPRIGHT -40/-285 at 420x335 and BOTTOMRIGHT -40/110 at 355x450 layouts. (2026.09.20.1635)
		- Added physical game-resolution detection and editable per-resolution Retail/Forever geometry presets, with the prior frame geometry repeated for each supplied resolution and as the fallback so existing behavior remains unchanged until individual rows are tuned. (2026.09.20.1647)
		- Removed repeated manual profile selection/fallback and delegated restoration, profile callbacks, and geometry updates to the shared guarded application path; explicit coded geometry resets still write the active profile before any combat-deferred application. (2026.09.20.1824)
		- Removed contribution capture writes and delayed timestamp resets from saved debug preferences; guarded tracking/focus restoration against event-driven saves, added the missing Retail early-save guards, and made restoredSomething local to each focus-restore attempt. (2026.09.20.1824)
		- Deferred Retail/Forever coordinate text updates while profile geometry is pending, allowing the shared application pass to restore text and layout together after combat. (2026.09.20.1942)
		- Updated the fallback and every recognized Retail/Forever resolution preset to Quest Helper TOPRIGHT -40/-235 at 420x345 and Quest Tracker BOTTOMRIGHT -40/130 at 355x465; AceDB profile defaults and INFO recovery resets inherit the same compiled geometry without changing opacity. (2026.09.20.2138)
		- Changed the Retail/Forever Quest Description profile default from Cyan to Sky Blue (RGB 102/204/255, #66CCFF), matching the existing Season of Discovery and TBC Anniversary default while preserving saved profile selections. (2026.09.21.1443)

	DebugLog.lua
		- Made export/quest capture logging and timestamp suppression session-local, allowing captures without changing saved logging or timestamp preferences in the current or subsequently selected profile. (2026.09.20.1824)

	EventManager.lua
		- Added complete Retail/Forever login fallbacks for both frame anchors and offsets, ensuring partial profiles resolve to the shared Quest Helper TOPRIGHT -40/-285 and Quest Tracker BOTTOMRIGHT -40/110 defaults. (2026.09.20.1532)
		- Replaced the Retail/Forever login-time position copies with the shared profile-aware geometry accessor for both RQEFrame and RQEQuestFrame. (2026.09.20.1635)
		- Removed independent startup frame anchors/sizes and repeated profile reselection, routed geometry to the shared combat retry path, and moved the initial quest restore schedule out of the gameplay login handler. (2026.09.20.1824)
		- Normalized searchedQuestID to a numeric ID or nil instead of an empty-table placeholder and guarded the delayed startup clear/restore refresh. (2026.09.20.1824)

	Media/ObjectPreviews/ObjectPreviewCatalog.lua
		- Added the runtime image-key catalog for existing bundled TGAs, separating each exact filename and descriptive title from quest-link labels; the local converter refreshes this shipped table after conversion and when only existing TGAs are present. (2026.09.22.1049)

	ProfileManager.lua
		- Added the shared world-ready, combat-deferred profile application path for both frames and their opacity, fonts, coordinates, minimap, visibility, header controls, and macro bindings; selected-profile values remain authoritative and theme selection retains its existing reload requirement. (2026.09.20.1824)
		- Added pending/applying/profile-identity save guards, independent world-entry/combat-end retry events, and guarded character-state restore scheduling after world entry so provisional geometry and unrelated gameplay-handler errors cannot overwrite saved layouts. (2026.09.20.1824)
		- Preserved the Quest Tracker full-size expansion cache when applying a different profile while minimized, cleared stale disabled diagnostic labels, and refreshed registered configuration pages only after actual profile changes. (2026.09.20.1824)
		- Retained all nine valid screen anchors with a coded fallback for malformed saved anchors, and released the previous profile's scenario Show suppression before reapplying the selected visibility settings. (2026.09.20.1826)

	QuestingModule.lua
		- Initialized the Retail/Forever Quest Tracker from its saved anchor with a BOTTOMRIGHT fallback instead of briefly placing BOTTOMRIGHT offsets relative to screen center. Default size remains 355 by 450. (2026.09.20.1530)
		- Initialized the Retail/Forever Quest Tracker's anchor, offsets, width, and height through the centralized profile-aware geometry source, eliminating its remaining duplicated startup defaults. (2026.09.20.1635)
		- Guarded Quest Tracker position and size persistence until the active profile has fully applied; also protected the SavedVariables-backed per-quest step cache from startup recalculation/pruning before tracking restoration completes. (2026.09.20.1824)
		- Replaced the Retail/Forever stock Quest Tracker scrollbar with a trackless controller whose proportional gold thumb is draggable only in Azure & Gold, remains synchronized with mouse-wheel movement, and stays hidden in legacy mode and when content fits or the tracker is collapsed. (2026.09.21.1341)
		- Added shared Retail/Forever percentage-objective rendering for Campaign/Meta, Normal, World, Bonus, and Task rows: verified progressbar objectives split into a label plus an inset Azure fill within a persistent gold outline, show their rounded percentage inside the bar, preserve the original one-line text when API data is unavailable, and participate in responsive row, child-frame, and scroll-range measurements. (2026.09.21.1341)
		- Kept percentage bars on the standard quest-text column, shortened them only at the right edge, and separated the Azure fill from the outer frame so completed progress cannot cover the gold outline or horizontally offset subsequent quests and category frames. (2026.09.21.1348)
		- Standardized tracker progress-bar right edges across horizontally offset quest categories while retaining each row's normal left text column, reapplies those widths after resizing and layout refreshes, and made the themed proportional scrollbar's Golden Yellow color explicit as RGB 255/215/0 (#FFD700). (2026.09.21.1410)
		- Replaced the themed child-section anchor's legacy 40-pixel correction with the live 46-pixel quest-label inset, keeping every category frame, quest text column, and percentage bar on the same horizontal origin whether the preceding row has a progress bar or ordinary objective text. (2026.09.21.1412)
		- Matched AdjustQuestItemWidths to the fixed 100-unit quest-title and 110-unit objective/description margins used when Campaign/Meta, Normal, and World quest rows render; removed the competing proportional row margins from both normal-quest passes and the world-quest pass so movement-stop, refresh, and resize updates preserve wrapping and attached Retail/Forever percentage-bar widths at an unchanged frame size. Actual frame resizing and other responsive element padding retain their existing behavior. (2026.09.21.1509)

	RQE-Camelot.TOC
		- Loaded ProfileManager immediately after Retail/Forever Core so Forever also receives startup save guards and combat-deferred profile restoration; version metadata is unchanged. (2026.09.20.1828)

	RQE-Classic.toc
		- Loaded the shared ProfileManager immediately after the client Core module so persistence guards exist before frames and gameplay handlers are constructed; version metadata is unchanged. (2026.09.20.1824)

	RQE-Tbc.toc
		- Loaded the shared ProfileManager immediately after the client Core module so persistence guards exist before frames and gameplay handlers are constructed; version metadata is unchanged. (2026.09.20.1824)

	RQE.toc
		- Updated version# (2026.09.20.1507)
		- Loaded the shared ProfileManager immediately after the client Core module so persistence guards exist before frames and gameplay handlers are constructed; version metadata is unchanged. (2026.09.20.1824)

	RQEFrame.lua
		- Corrected the Retail/Forever Quest Helper's pre-profile horizontal fallback from 40 to -40 so its TOPRIGHT startup placement matches the shared default. Default size remains 420 by 335. (2026.09.20.1530)
		- Changed the Retail/Forever Quest Helper restore fallback from screen center to its TOPRIGHT -40/-285 default. (2026.09.20.1532)
		- Routed Retail/Forever Quest Helper creation and restoration through the centralized profile-aware geometry source, and normalized drag saves to the active profile's anchorPoint/xPos/yPos schema so later restores use the same values. (2026.09.20.1635)
		- Prevented drag/resize/logout callbacks from saving provisional, combat-delayed, or application-time geometry; routed ADDON_LOADED position restoration through the guarded shared path and restricted right-click coded-default recovery to INFO/INFO+. (2026.09.20.1824)
		- Applied the shared Retail/Forever progressbar presentation to Quest Helper objectives, placed the bar beneath the complete objective block, and made Separate Focus use the bar as its vertical predecessor so additional objectives and responsive frame widths remain collision-free; empty and API-incomplete states retain their prior text and hide the bar. (2026.09.21.1348)
		- Reduced the Quest Helper objective bar to 78% of its responsive text width and reapplies that proportion whenever the frame is resized, keeping the bar comfortably inside the Quest Helper and Separate Focus right boundary. (2026.09.21.1410)

	RQEMinimap.lua
		- Changed the shared LibDataBroker launcher icon from rhodan.tga to the dedicated rhodan-minimap.tga asset, applying the circular minimap button artwork to Retail, Season of Discovery, and TBC Anniversary through their common launcher implementation. (2026.09.20.2239)
		- Separated the shared icon assignments: the LibDataBroker launcher again uses rhodan.tga, while the physical minimap button now explicitly uses the circular rhodan-minimap.tga asset across Retail, Forever, Season of Discovery, and TBC Anniversary. (2026.09.20.2318)

	Textures/rhodan-minimap.TGA
		- Converted the dedicated minimap portrait from a square presentation to a centered circular icon by making only the four outer corners transparent, preserving the original 256-by-256 portrait artwork inside the circle. (2026.09.20.2239)

	UITheme.lua
		- Deferred location-bar visibility and scroll-frame anchor changes while a profile layout is pending, preventing coordinate visibility from partially switching during combat before the selected geometry can apply. (2026.09.20.1942)
		- Anchored the Azure & Gold Quest Tracker's trackless scroll indicator inside the right frame border and refreshes its themed visibility after the saved layout applies. (2026.09.21.1341)


12.1.0.6 (2026.09.20)

	**HIGHLIGHTS**
		- Fixed Forever Beta nameplate taint caused by RQE rewriting existing Blizzard API tables during startup.
		- Azure & Gold gives the detached RQE action button a darker, more readable background behind transparent macro artwork.
		- Azure & Gold header-button icons are now visually centered within their button surrounds.
		- Azure & Gold quest-filter entries now share a consistent size with comfortable space around every label.
		- Azure & Gold filter menus now use centered, text-sized entries and shorten exceptionally long submenu labels cleanly.
		- Corrected themed filter-menu sizing and finished optical centering for the remaining Quest Helper and Quest Tracker controls.
		- The Quest Tracker filter toggle now closes every open menu tier, shortened-label tooltips no longer error, and the remaining themed header icons are precisely aligned.
		- Quest Tracker Minimize now uses the downward arrow and Maximize uses the upward arrow, matching the direction each action changes the frame.
		- The Quest Helper now presents MapID, player coordinates, and waypoint distance in a compact in-frame information rail for both Azure & Gold and legacy appearances.
		- Separate Focus fallback messages now keep the same clear icon-to-text spacing as ordinary step descriptions.
		- Quest Helper now hides unavailable direction and description placeholders and closes their empty vertical gaps automatically.
		- Quest Helper now reserves its countdown row for ordinary timed quests instead of world-quest or recurring-quest availability windows.
		- Legacy Quest Tracker section borders now end at the scroll viewport edge and resize with the tracker.
		- Quest Tracker distance labels now remain stable while the player is stationary and refresh when the displayed player coordinates or map change.
		- Legacy Separate Focus panels now retain a complete left border for quests that show the W/SG control stack.
		- Quest Tracker row buttons now share the World Quest badge's visual scale and one consistent title column across every quest section.
		- Azure & Gold Quest Helper quest names now sit slightly lower beside the W/SG controls; legacy placement is unchanged.
		- Azure & Gold Quest Tracker badges now line up consistently with the first line of their quest titles, including wrapped names.
		- Refined Azure & Gold Quest Tracker badge placement so each badge begins just above its quest title anchor.
		- Supertracked Azure & Gold Quest Tracker badges now use a strong additive glow that clearly distinguishes them from ordinary tracked quests.
		- Legacy Quest Helper Separate Focus panels now retain a clearly visible right border at every frame width.
		- RQE's Interface AddOns pages and standalone configuration window now use one permanent, polished charcoal, Azure, and Golden Yellow design with a custom character portrait, clearer sections, tabs, fields, and controls.
		- RQE settings now use concise icon-led cards and logical task groupings, while AddOn Settings opens RQE's own Blizzard Interface page directly.
		- Blizzard AddOns pages now retain their native border style while RQE's standalone window keeps its ornate frame; option labels remain fully readable, Escape closes the standalone window, and the broker menu dismisses when no longer in use.

	Ace3 Libraries
		- Updated for Forever/Camelot (2026.09.20.0646)

	Buttons.lua
		- Reworked themed quest-filter sizing around a shared button width instead of shrinking each measured menu width, reserved sufficient space for ornate end caps and inline checkbox textures, and increased row height slightly so every initial filter entry remains consistently framed without text touching its boundary. Legacy menu dimensions remain unchanged. (2026.09.20.0801)
		- Extended themed filter sizing to every submenu with per-entry widths between 150 and 310 pixels, UTF-8-safe ellipsis truncation and full-label tooltips at the upper limit, explicit center-center FontString anchoring, and retained full labels for duplicate detection and Auto-Track checkbox refreshes. Legacy menu layout remains unchanged. (2026.09.20.0803)
		- Replaced unreliable constrained-FontString width measurements with deterministic UTF-8 character sizing, 190-to-352-pixel themed buttons, 27-character labels, and the requested five-dot cutoff so primary and secondary filter entries no longer shrink beneath or draw through their text. Explicit center-center text boxes and full-label tooltips are retained. (2026.09.20.0806)
		- Increased the deterministic themed filter allowance to 210-to-448-pixel buttons using a conservative twelve-pixel character estimate, ensuring both full and five-dot-shortened labels remain visibly inside the ornate caps at the in-game font scale. (2026.09.20.0809)
		- Made the Quest Tracker Filter button close Campaign, Quest Type, Zone, and Quest Line submenus whenever it closes the primary menu, and changed truncated-label tooltips to the cross-client text-only GameTooltip:SetText overload to prevent the Retail 12.1 argument-range Lua error. (2026.09.20.0832)
		- Swapped the themed Quest Tracker Collapse/Expand artwork assignments so Minimize displays the downward arrow and Maximize displays the upward arrow while preserving the existing click behavior and mutually exclusive visibility. (2026.09.20.0841)

	Client_Classic/Config.lua
		- Enlarged the Classic/Season of Discovery standalone configuration window and applies the permanent shared configuration presentation before its tabbed option content is created. (2026.09.20.1055)
		- Replaced the standalone Classic/Season of Discovery window's duplicated manual control layout with the same composed AceConfig pages used by Blizzard Interface, and routed its page-opening helpers through the registered-category navigator. (2026.09.20.1123)
		- Removed the one-use UISpecialFrames proxy from the Classic/Season of Discovery standalone configuration window so the shared persistent Escape handler controls closure reliably across repeated openings. (2026.09.20.1140)
		- Changed the Classic/Season of Discovery configuration Close action to hide and retain its themed AceGUI frame instead of releasing it into the global widget pool, preserving reliable reopening and preventing addon-specific frame hooks from reaching unrelated AceGUI windows. (2026.09.20.1140)

	Client_Classic/Core.lua
		- Converted Classic/Season of Discovery MapID and coordinate output to the compact information-rail format, refreshes the rail even when the current map has not changed, and collapses or restores its reserved viewport space immediately when the existing display settings change. (2026.09.20.0854)
		- Registered every Classic/Season of Discovery Interface AddOns page with the permanent configuration presentation, uses a stable uncolored parent category, and retains the Profiles panel reference for direct opening. (2026.09.20.1055)
		- Composed the Classic/Season of Discovery settings into the new card layout before registration, retained every Blizzard category ID for exact navigation, registered the streamlined profile controls, and made `/rqe config` open RQE's own page directly. (2026.09.20.1123)

	Client_Classic/QuestingModule.lua
		- Sized every legacy and themed Classic/Season of Discovery tracker child section, header frame, and title to the live scroll viewport rather than the wider outer tracker; Bonus and Task sections now participate in the same resize pass, so legacy header and child borders terminate visibly and follow parent-width changes. (2026.09.20.0940)
		- Keyed Classic/Season of Discovery tracker distance refreshes to the player's MapID and two-decimal coordinate cell, preventing tiny stationary C_Map drift from oscillating rounded yard labels while retaining forced post-selection refreshes, unresolved-distance retries, and updates during movement or map transitions. (2026.09.20.0944)
		- Applied the corrected Classic/Season of Discovery child-section viewport width immediately when the tracker module creates its frames, then retained the existing OnSizeChanged path for saved-width restoration and live resizing so the legacy right border is correct without requiring a manual resize first. (2026.09.20.0951)
		- Restricted same-coordinate Classic/Season of Discovery fallback retries to only the quest rows still displaying an unavailable distance, so one unresolved POI cannot cause already-resolved stationary distances elsewhere in the tracker to recalculate. (2026.09.20.0952)
		- Standardized Classic/Season of Discovery Campaign, Normal, Daily, World, Bonus, and Task tracker rows on a 35-pixel quest button, a five-pixel title gap, and the same theme-aware title inset; reused row anchors are cleared before placement so every child section begins on the identical button and text columns. (2026.09.20.1000)
		- Corrected the Classic/Season of Discovery fallback daily-frequency value used to choose tracker badge artwork, preserving the Daily icon on clients where the modern frequency enum is unavailable. (2026.09.20.1002)
		- Top-aligned Azure & Gold Classic/Season of Discovery tracker buttons to the first line of each quest title with a two-pixel downward inset, preventing single-line and wrapped titles from centering their badges at different heights; legacy centered placement remains unchanged. (2026.09.20.1011)
		- Refined the Azure & Gold Classic/Season of Discovery tracker-button anchor from two pixels below to two pixels above the quest-title top edge, matching the reviewed Campaign, Normal, Daily, and World Quest alignment while retaining legacy centering. (2026.09.20.1018)

	Client_Classic/RQEFrame.lua
		- Replaced the two world-space location labels with an in-frame three-column information rail containing left-aligned MapID, centered player coordinates, and right-aligned waypoint distance; the responsive fields share the available width without overlapping quest content. (2026.09.20.0854)
		- Routed database-missing and empty-database Separate Focus fallback text through the same theme-aware left inset and responsive width used by ordinary step descriptions, preserving a clear gap beside the waypoint icon in both Azure & Gold and legacy Classic/Season of Discovery layouts. (2026.09.20.0903)
		- Added a visibility-aware Quest Helper text chain for Classic/Season of Discovery that retains fallback direction and description values internally while hiding their placeholder rows, anchors objectives to the nearest visible status/direction/description predecessor, and lets Separate Focus plus subsequent step text move upward with the compacted content in both themes. Map ID, map name, zone, and minimap-subzone changes now recompute direction visibility without requiring a newly supertracked quest. (2026.09.20.0920)
		- Suppressed daily/weekly availability-window countdowns from the Classic/Season of Discovery Quest Helper while retaining ordinary timed-quest countdowns such as quest 11690, and moved the themed no-Search-Group status/direction column five pixels right through one shared anchor offset without changing legacy placement. (2026.09.20.0940)
		- Extended the responsive Separate Focus geometry to the legacy Classic/Season of Discovery presentation, anchoring the panel inside fixed viewport gutters so its left backdrop edge is not clipped when the W/SG controls are present; also corrected recurring-frequency fallbacks so daily, weekly, and scheduler-reset availability windows all remain hidden from the Quest Helper status row. (2026.09.20.0947)
		- Derived the legacy Classic/Season of Discovery Separate Focus width from the clipped Quest Helper content viewport and its ten-pixel left inset, bringing the panel's right backdrop edge inside the visible area while preserving the existing Azure & Gold width. (2026.09.20.1031)

	Client_TBC/Config.lua
		- Enlarged the TBC Anniversary standalone configuration window and applies the permanent shared configuration presentation before its tabbed option content is created. (2026.09.20.1055)
		- Replaced the standalone TBC Anniversary window's duplicated manual control layout with the same composed AceConfig pages used by Blizzard Interface, and routed its page-opening helpers through the registered-category navigator. (2026.09.20.1123)
		- Removed the one-use UISpecialFrames proxy from the TBC Anniversary standalone configuration window so the shared persistent Escape handler controls closure reliably across repeated openings. (2026.09.20.1140)
		- Changed the TBC Anniversary configuration Close action to hide and retain its themed AceGUI frame instead of releasing it into the global widget pool, preserving reliable reopening and preventing addon-specific frame hooks from reaching unrelated AceGUI windows. (2026.09.20.1140)

	Client_TBC/Core.lua
		- Converted TBC Anniversary MapID and coordinate output to the compact information-rail format, refreshes the rail even when the current map has not changed, and collapses or restores its reserved viewport space immediately when the existing display settings change. (2026.09.20.0854)
		- Registered every TBC Anniversary Interface AddOns page with the permanent configuration presentation, uses a stable uncolored parent category, and retains the Profiles panel reference for direct opening. (2026.09.20.1055)
		- Composed the TBC Anniversary settings into the new card layout before registration, retained every Blizzard category ID for exact navigation, registered the streamlined profile controls, and made `/rqe config` open RQE's own page directly. (2026.09.20.1123)

	Client_TBC/QuestingModule.lua
		- Sized every legacy and themed TBC Anniversary tracker child section, header frame, and title to the live scroll viewport rather than the wider outer tracker; Bonus and Task sections now participate in the same resize pass, so legacy header and child borders terminate visibly and follow parent-width changes. (2026.09.20.0940)
		- Keyed TBC Anniversary tracker distance refreshes to the player's MapID and two-decimal coordinate cell, preventing tiny stationary C_Map drift from oscillating rounded yard labels while retaining forced post-selection refreshes, unresolved-distance retries, and updates during movement or map transitions. (2026.09.20.0944)
		- Applied the corrected TBC Anniversary child-section viewport width immediately when the tracker module creates its frames, then retained the existing OnSizeChanged path for saved-width restoration and live resizing so the legacy right border is correct without requiring a manual resize first. (2026.09.20.0951)
		- Restricted same-coordinate TBC Anniversary fallback retries to only the quest rows still displaying an unavailable distance, so one unresolved POI cannot cause already-resolved stationary distances elsewhere in the tracker to recalculate. (2026.09.20.0952)
		- Standardized TBC Anniversary Campaign, Normal, Daily, World, Bonus, and Task tracker rows on a 35-pixel quest button, a five-pixel title gap, and the same theme-aware title inset; reused row anchors are cleared before placement so every child section begins on the identical button and text columns. (2026.09.20.1000)
		- Corrected the TBC Anniversary fallback daily-frequency value used to choose tracker badge artwork, preserving the Daily icon on clients where the modern frequency enum is unavailable. (2026.09.20.1002)
		- Top-aligned Azure & Gold TBC Anniversary tracker buttons to the first line of each quest title with a two-pixel downward inset, preventing single-line and wrapped titles from centering their badges at different heights; legacy centered placement remains unchanged. (2026.09.20.1011)
		- Refined the Azure & Gold TBC Anniversary tracker-button anchor from two pixels below to two pixels above the quest-title top edge, matching the reviewed Campaign, Normal, Daily, and World Quest alignment while retaining legacy centering. (2026.09.20.1018)

	Client_TBC/RQEFrame.lua
		- Replaced the two world-space location labels with an in-frame three-column information rail containing left-aligned MapID, centered player coordinates, and right-aligned waypoint distance; the responsive fields share the available width without overlapping quest content. (2026.09.20.0854)
		- Routed database-missing and empty-database Separate Focus fallback text through the same theme-aware left inset and responsive width used by ordinary step descriptions, preserving a clear gap beside the waypoint icon in both Azure & Gold and legacy TBC Anniversary layouts. (2026.09.20.0903)
		- Added a visibility-aware Quest Helper text chain for TBC Anniversary that retains fallback direction and description values internally while hiding their placeholder rows, anchors objectives to the nearest visible status/direction/description predecessor, and lets Separate Focus plus subsequent step text move upward with the compacted content in both themes. Map ID, map name, zone, and minimap-subzone changes now recompute direction visibility without requiring a newly supertracked quest. (2026.09.20.0920)
		- Suppressed daily/weekly availability-window countdowns from the TBC Anniversary Quest Helper while retaining ordinary timed-quest countdowns such as quest 11690, and moved the themed no-Search-Group status/direction column five pixels right through one shared anchor offset without changing legacy placement. (2026.09.20.0940)
		- Extended the responsive Separate Focus geometry to the legacy TBC Anniversary presentation, anchoring the panel inside fixed viewport gutters so its left backdrop edge is not clipped when the W/SG controls are present; also corrected recurring-frequency fallbacks so daily, weekly, and scheduler-reset availability windows all remain hidden from the Quest Helper status row. (2026.09.20.0947)
		- Derived the legacy TBC Anniversary Separate Focus width from the clipped Quest Helper content viewport and its ten-pixel left inset, bringing the panel's right backdrop edge inside the visible area while preserving the existing Azure & Gold width. (2026.09.20.1031)

	Config.lua
		- Enlarged the Retail/Forever standalone configuration window and applies the permanent shared configuration presentation before its tabbed option content is created. (2026.09.20.1055)
		- Replaced the standalone Retail/Forever window's duplicated manual control layout with the same composed AceConfig pages used by Blizzard Interface, and routed its page-opening helpers through the registered-category navigator. (2026.09.20.1123)
		- Removed the one-use UISpecialFrames proxy from the Retail/Forever standalone configuration window so the shared persistent Escape handler controls closure reliably across repeated openings. (2026.09.20.1140)
		- Changed the Retail/Forever configuration Close action to hide and retain its themed AceGUI frame instead of releasing it into the global widget pool, preserving reliable reopening and preventing addon-specific frame hooks from reaching unrelated AceGUI windows. (2026.09.20.1140)

	ConfigTheme.lua
		- Added a theme-independent configuration presentation shared by all clients: charcoal surfaces, Azure borders, Golden Yellow keylines and headings, a portrait title treatment, styled tabs, groups, buttons, checkboxes, sliders, dropdowns, edit fields, and automatic styling for dynamically rebuilt AceGUI content. (2026.09.20.1055)
		- Styled both Blizzard Interface AddOns panels and RQE's standalone configuration frame without consulting the optional tracker-theme preference, so configuration has one permanent appearance while preserving every existing option and callback. (2026.09.20.1055)
		- Reorganized General, Frame, Font, Debug, and Profile settings into concise icon-titled cards with task-based flow, shorter labels, compact three-column controls, preset font-size selectors, and one shared renderer for Blizzard and standalone views; retained the portrait only in the standalone title bar so Blizzard pages no longer overlap it. (2026.09.20.1123)
		- Added registered-category navigation with Retail and legacy fallbacks, and corrected the composed Font and Profile tables to remove range-only fields and internal metadata before AceConfig validation. (2026.09.20.1123)
		- Separated configuration presentation by host: Blizzard AddOns pages now preserve their native canvas, controls, and essential Ace borders, while only RQE's standalone window receives the ornate Azure & Gold shell and portrait. Expanded every composed toggle to a measured multi-column width so full labels flow onto additional rows instead of being ellipsized, and added a persistent keyboard handler that hides the standalone window on Escape. (2026.09.20.1140)
		- Added mode-aware AceGUI container styling and native-widget restoration so widgets recycled after an ornate standalone tab cannot carry Azure surfaces or recolored controls into Blizzard's AddOns pages. Standalone content retains its framed cards while Blizzard content consistently returns to native Ace presentation. (2026.09.20.1140)

	Core.lua
		- Converted Retail/Forever MapID and coordinate output to compact `Map 2393` and `50.45, 68.70` values, updates the display before the unchanged-map early return, and refreshes rail visibility and viewport placement whenever either existing display option changes. (2026.09.20.0854)
		- Registered every Retail/Forever Interface AddOns page with the permanent configuration presentation, uses a stable uncolored parent category, and retains the Profiles panel reference for direct opening. (2026.09.20.1055)
		- Composed the Retail/Forever settings into the new card layout before registration, retained every Blizzard category ID for exact navigation, registered the streamlined profile controls, and made `/rqe config` open RQE's own page directly. (2026.09.20.1123)

	Media/UI/Config/RQEConfigPortrait.tga
		- Added the 256-pixel WoW-ready portrait used by the permanent configuration headers, centered on the supplied horned character with enough sunset background to remain dimensional at small display sizes. (2026.09.20.1055)

	Media/UI/Source/RQE-Config-Portrait.png
		- Retained the approved full-resolution square configuration portrait source for future lossless UI-asset rebuilds. (2026.09.20.1055)

	QuestingModule.lua
		- Sized every legacy and themed Retail/Forever tracker child section, header frame, and title to the live scroll viewport rather than the wider outer tracker; Bonus and Task sections now participate in the same resize pass, so legacy header and child borders terminate visibly and follow parent-width changes. (2026.09.20.0940)
		- Keyed Retail/Forever tracker distance refreshes to the player's MapID and two-decimal coordinate cell, preventing the one-second POI retry from turning tiny stationary C_Map drift into oscillating rounded yard labels while preserving unresolved-distance retries and updates during movement, transport travel, or map transitions. (2026.09.20.0944)
		- Applied the corrected Retail/Forever child-section viewport width immediately when the tracker module creates its frames, then retained the existing OnSizeChanged path for saved-width restoration and live resizing so the legacy right border is correct without requiring a manual resize first. (2026.09.20.0951)
		- Restricted same-coordinate Retail/Forever POI retries to only the quest rows still displaying `Distance: N/A`, so an unresolved quest cannot cause already-resolved stationary distance labels elsewhere in the tracker to recalculate. (2026.09.20.0952)
		- Standardized Retail/Forever Campaign, Normal, Daily, World, Bonus, and Task tracker rows on a 35-pixel quest button, a five-pixel title gap, and the same theme-aware title inset; reused row anchors are cleared before placement so every child section begins on the identical button and text columns. (2026.09.20.1000)
		- Corrected the Retail/Forever fallback daily-frequency value used to choose tracker badge artwork, preserving the Daily icon on clients where the modern frequency enum is unavailable. (2026.09.20.1002)
		- Top-aligned Azure & Gold Retail/Forever tracker buttons to the first line of each quest title with a two-pixel downward inset, preventing single-line and wrapped titles from centering their badges at different heights; legacy centered placement remains unchanged. (2026.09.20.1011)
		- Refined the Azure & Gold Retail/Forever tracker-button anchor from two pixels below to two pixels above the quest-title top edge, matching the reviewed Campaign, Normal, Daily, and World Quest alignment while retaining legacy centering. (2026.09.20.1018)

	RQE-Camelot.TOC
		- Loads the permanent shared configuration presentation before Retail/Forever configuration construction. (2026.09.20.1055)

	RQE-Classic.toc
		- Loads the permanent shared configuration presentation before Classic/Season of Discovery configuration construction. (2026.09.20.1055)

	RQE-Tbc.toc
		- Loads the permanent shared configuration presentation before TBC Anniversary configuration construction. (2026.09.20.1055)

	RQE.toc
		- Updated version# (2026.09.20.0646)
		- Loads the permanent shared configuration presentation before Retail/Forever configuration construction. (2026.09.20.1055)

	RQE_API.lua
		- Replaced unconditional compatibility namespace and method reassignments with missing-only guards for C_QuestLog, C_Map, C_TaskQuest, C_CampaignInfo, and C_Scenario. Existing Blizzard tables/functions are now left unwritten: Forever nameplate level coloring reads C_QuestLog.GetTrivialRange before restricted anchor measurements and health updates, so tainting that shared namespace contaminated the nameplate setup and could prevent its aura unit from being initialized. Missing legacy fallbacks are retained. (2026.09.20.0646)

	RQEDatabase.lua
		- Updated some Horde quests in DB for Borean Tundra (2026.09.20.1507)

	RQEFrame.lua
		- Replaced the Retail/Forever world-space MapID, coordinates, and distance labels with a mouse-transparent three-column information rail directly below the Quest Helper header; field widths respond to frame resizing and retain the existing display objects and update paths. (2026.09.20.0854)
		- Routed database-missing and empty-database Separate Focus fallback text through the same theme-aware left inset and responsive width used by ordinary step descriptions, preventing `No step description available` from touching the waypoint icon in both Azure & Gold and legacy Retail/Forever layouts. (2026.09.20.0903)
		- Added a visibility-aware Quest Helper text chain for Retail/Forever that retains fallback direction and description values internally while hiding their placeholder rows, anchors objectives to the nearest visible status/direction/description predecessor, and lets Separate Focus plus subsequent step text move upward with the compacted content in both themes. Map ID, map name, zone, and minimap-subzone changes now recompute direction visibility without requiring a newly supertracked quest. (2026.09.20.0920)
		- Suppressed world-quest and daily/weekly availability-window countdowns from the Retail/Forever Quest Helper while retaining ordinary timed-quest countdowns such as quest 11690, and moved the themed no-Search-Group status/direction column five pixels right through one shared anchor offset without changing legacy placement or Quest Tracker timers. (2026.09.20.0940)
		- Extended the responsive Separate Focus geometry to the legacy Retail/Forever presentation, anchoring the panel inside fixed viewport gutters so its left backdrop edge is not clipped when the W/SG controls are present; also corrected recurring-frequency fallbacks so daily, weekly, and scheduler-reset availability windows all remain hidden from the Quest Helper status row. (2026.09.20.0947)
		- Derived the legacy Retail/Forever Separate Focus width from the clipped Quest Helper content viewport and its ten-pixel left inset, bringing the panel's right backdrop edge inside the visible area while preserving the existing Azure & Gold width. (2026.09.20.1031)

	RQEMinimap.lua
		- Replaced display-name-based AddOn Settings navigation with the exact registered RQE category ID, so the LDB/minimap menu opens RQE's General Settings page instead of Blizzard's generic Controls page. (2026.09.20.1123)
		- Anchored LDB menus to the actual display instance, closes them immediately after an action, and added pointer-aware dismissal that monitors both the originating broker/minimap button and the complete child-button menu region, preventing the dropdown from lingering after the cursor moves to configuration controls. (2026.09.20.1140)

	UITheme.lua
		- Increased the themed Magic Button surround's charcoal opacity from 0.28 to 0.68 so transparent action artwork such as the crossed swords remains distinct against bright world backgrounds while retaining visible translucency. (2026.09.20.0755)
		- Reanchored themed button icons from opposing corners to an explicit center point and added small artwork-specific optical offsets where uneven transparent source margins previously left header symbols appearing low or sideways. Non-themed buttons remain unchanged. (2026.09.20.0759)
		- Refined optical offsets for Completed, Hide Completed, Filter, Collapse, Close, all four Quest Helper header actions, Waypoint Target, and Search Group so their visible artwork is centered inside themed button surrounds; retained the already-approved Show All and Zone placement. (2026.09.20.0806)
		- Applied the final reviewed optical adjustments: raised Remove Waypoint and Contribution one pixel, shifted both Collapse and Expand one pixel left, and shifted Close one pixel left without changing its approved vertical position; retained every icon placement the player already approved. (2026.09.20.0832)
		- Shifted the downward-arrow Expand artwork one pixel right after its reassignment to Minimize, while retaining the approved placement of the upward-arrow Collapse artwork now used by Maximize. (2026.09.20.0841)
		- Added shared location-rail presentation and layout management: Azure & Gold uses a 28-pixel charcoal strip with Azure and gold keylines, legacy mode uses a 24-pixel bordered strip, and both collapse when MapID and coordinates are disabled while restoring the original Quest Helper viewport anchor. (2026.09.20.0854)
		- Cached the location rail's theme and visibility layout state so the ten-times-per-second coordinate display updates only replace text instead of repeatedly clearing and rebuilding frame anchors. (2026.09.20.0855)
		- Preserved the approved World Quest badge footprint while enlarging Campaign, Daily, Normal, and Bonus badge texture boxes according to their differing transparent source margins; all remain centered for a later optical-alignment pass. Also lowered every Azure & Gold Quest Helper quest-name anchor four pixels and reflowed its Focus panel/content, without changing legacy placement. (2026.09.20.1000)
		- Changed themed quest-row selection rendering to keep the normal button base and composite the Hover artwork above it with full additive blending whenever that quest is supertracked, matching the strong visual pop of an actually hovered Separate Focus button while leaving non-supertracked rows and generic numbered waypoint buttons unchanged. (2026.09.20.1024)

	WPUtil.lua
		- Shortened waypoint-distance output for the information rail to `338.3 yd` or a compact percentage and displays an em dash when no usable step waypoint is available, while retaining the existing coordinate-setting and distance-calculation behavior. (2026.09.20.0854)


12.1.0.5 (2026.09.20)

	**HIGHLIGHTS**
		- Timed and failed quests now show their live status in RQE: Retail quest rows place it between the quest name and distance, while Classic/Season of Discovery and TBC Anniversary place the active countdown in the Quest Helper and show failed status in affected tracker rows.
		- The Retail Quest Helper now also previews the active quest countdown or failed state beneath its quest name, matching the new Classic/Season of Discovery and TBC Anniversary presentation.
		- Quest Helper countdown and failed lines now align with direction text on every client, while quests without either status retain their existing layout.
		- Quest timers turn orange-red at 59 seconds remaining, and Quest Helper status spacing is more evenly balanced across every supported client.
		- Retail timed quests now show their countdown in the RQE Quest Tracker even when Blizzard's display predicate reports false for the watched quest.
		- Quest Helper countdowns above 59 seconds now use a soft green color across Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Quest Helper countdowns above 59 seconds now use soft coral instead of green across Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Quest Helper coordinate steps now provide combat-usable header Back/Forward controls that select coordblock or ordered-route waypoints and keep their existing [Active] labels synchronized.
		- The Quest Helper header no longer shows the obsolete QF or minimize/maximize controls, and its manual step arrows now appear only while StepIndex controls are enabled.
		- The Quest Helper title now sits beside the left utility buttons, and waypoint navigation uses readable double arrows instead of unsupported triangle glyphs.
		- The Contribution Step Editor $ button is restored, and the Quest Helper title is centered in the space between the left tools and navigation controls.
		- Manual step navigation now greys out < on the first step and > on the final step, matching waypoint navigation endpoint feedback.
		- Turning off StepIndex controls now resumes automatic step and waypoint evaluation after the manual preview is released.
		- The RQE Quest Tracker now expands reliably, keeps the same header width in both states, and shows only the appropriate minimize or maximize button.
		- The RQE Quest Tracker title now remains evenly centered between the ZQ and F buttons in both expanded and collapsed views.
		- RQE now offers a unified Azure and Golden Yellow visual theme with custom frames, section headers, and pictorial controls across Retail, Season of Discovery, TBC Anniversary, and WoW Forever; the original presentation remains available in settings.
		- The RQE-owned Contribution Step Editor launcher is restored with its new scroll-and-seal icon, while older Contribution builds' duplicate launcher is hidden automatically.
		- Azure & Gold now fully replaces inherited Blizzard frame, header, button, filter, and search-window styling while the disabled setting restores the untouched original presentation after reload.
		- Quest, step, waypoint, group-search, and supported Magic Button actions now use clearer state-aware Azure & Gold artwork without changing their actions or tooltips.
		- Azure & Gold headers now fully contain their inset controls, tracker sections retain both decorated ends, filter labels fit their buttons, search fields use ornate framing, and supported Magic Button actions receive a larger high-contrast surround.
		- Azure & Gold now gives the Separate Focus waypoint control its proper compass artwork, centers tracker sections at every frame width, and presents supported Magic Button artwork in a lighter, more compact mount.
		- Azure & Gold now keeps the Separate Focus panel consistently edge-aligned and responsive for every quest type, gives tracker quest categories distinct pictorial badges, and fully contains unchanged header controls in taller title bars.
		- Azure & Gold icons now retain brighter source colors at in-game scale, and the Separate Focus control uses the supplied blue-and-gold compass inside the panel with a matching text gutter; the legacy * is larger in the same position.
		- Every Quest Tracker child section now leaves comfortable space between its final objective and lower border while preserving a clean gap before the following section header.
		- The legacy Separate Focus layout now keeps its * close to the left border and its step text close to that control without changing the approved Azure & Gold placement.
		- Legacy Separate Focus step descriptions now sit at the balanced spacing shown by the original presentation while retaining the corrected * position.

	Buttons.lua
		- Disabled creation of the obsolete QF and RQEFrame minimize/maximize buttons, reanchored manual step navigation directly beside Close, and added a compact conditional ◀ WP current/total ▶ navigator whose ordinary addon buttons remain usable in combat. (2026.09.19.1912)
		- Added shared header layout refresh logic that hides manual step arrows with enableStepControls, closes the waypoint-control gap when they are hidden, disables waypoint endpoints without wrapping, and shifts the title clear of coordinate controls. (2026.09.19.1912)
		- Left-aligned the Quest Helper title twelve pixels after the Search button and replaced unsupported waypoint triangle glyphs with ASCII << and >> labels, retaining single < and > glyphs for the separate step controls. (2026.09.19.1913)
		- Centered the Quest Helper title within the live space between the Contribution/Search button cluster and the current waypoint, step, or Close control, keeping the title balanced as conditional header controls appear or disappear. (2026.09.19.1924)
		- Added adjacent-step availability checks to the shared header refresh so < disables on the first navigable step and > disables when no following database step exists; retained the synthetic step 0 boundary used by searched Classic/TBC quests and refreshes button state immediately after manual navigation. (2026.09.19.1930)
		- Corrected RQE Quest Tracker collapse controls so Maximize keeps the frame enabled and restores its content, search row, resize handle, and prior scrollbar state; overlaid the mutually exclusive +/- buttons in one header slot, preserved the full-width header while collapsed, and hid all content below it. (2026.09.19.1945)
		- Added shared RQE Quest Tracker title layout that bounds and centers the text between the ZQ and F buttons, keeping its position independent of the frame's expanded or collapsed state. (2026.09.19.1951)
		- Replaced abbreviation-only Quest Helper and Quest Tracker controls with the shared theme's descriptive icon artwork while retaining every existing tooltip and click handler; styled menu and debug-log controls without changing their behavior. (2026.09.19.2101)
		- Restored an RQE-owned Contribution Step Editor launcher that appears when RQE Contribution is loaded, preserves the existing editor toggle and refresh actions, and safely hides the duplicate button created by transitional Contribution builds. (2026.09.19.2101)
		- Matched the collapsed Quest Tracker height to the Azure & Gold header's larger 34-pixel control row while retaining the original 30-pixel legacy collapse height. (2026.09.19.2210)
		- Raised the Azure & Gold collapsed Quest Tracker height to the final 44-pixel header size so its unchanged icon buttons remain completely inside the frame decoration. (2026.09.19.2251)
		- Made themed quest-filter menus measure their rendered labels, widen as needed, and use taller rows, preventing Auto-Track Zone Quests and submenu captions from escaping their button or menu bounds. (2026.09.19.2251)
		- Raised the Azure & Gold Quest Tracker collapsed height to 48 pixels so the taller title bar remains fully visible without resizing its controls. (2026.09.19.2347)

	Client_Classic/Config.lua
		- Refreshed Quest Helper header navigation immediately from both Classic/Season of Discovery StepIndex-control setting callbacks so the manual arrows match the saved option without a frame rebuild. (2026.09.19.1912)
		- Added the Azure & Gold RQE Theme setting to both Classic/Season of Discovery configuration interfaces, with reload guidance so every already-created frame changes consistently. (2026.09.19.2101)

	Client_Classic/Core.lua
		- Updated the Classic/Season of Discovery StepIndex toggle to refresh header visibility, routed coordblock clicks through the shared waypoint selector, refreshed header numbering with [Active] labels, and retired unused minimize/maximize placeholders. (2026.09.19.1912)
		- Changed the remaining full-frame restore helper to use the saved framePosition width and height before legacy original-size fallbacks, preserving the player's configured Classic/Season of Discovery Quest Helper size after retiring minimization. (2026.09.19.1913)
		- Delayed StartPeriodicChecks briefly when disabling Classic/Season of Discovery StepIndex controls so automatic step and waypoint selection resumes after manual-preview state is released. (2026.09.19.1945)
		- Recovered legacy RQE Quest Tracker profiles whose collapsed 30-pixel height had been saved as their normal height by restoring the standard full height during size application. (2026.09.19.1945)
		- Enabled the Azure & Gold presentation by default for Classic/Season of Discovery profiles without altering any quest-processing defaults. (2026.09.19.2101)
		- Applied the selected visual theme only after AceDB restores the Classic/Season of Discovery profile and normal frame settings, preventing an off profile from receiving early-load themed textures. (2026.09.19.2203)
		- Standardized the Classic/Season of Discovery Quest Tracker's initial, fallback, maximize, and minimized widths on the new 350-pixel default and used the themed 44-pixel collapsed height without changing legacy-mode height. (2026.09.19.2251)
		- Updated the Classic/Season of Discovery themed minimize fallback to the new 48-pixel header height while retaining the legacy 30-pixel behavior. (2026.09.19.2347)

	Client_Classic/EventManager.lua
		- Removed the obsolete saved minimize/maximize restoration branch and now restores the configured full Quest Helper with its scroll content visible, preventing an older minimized profile from leaving the frame collapsed without a + button. (2026.09.19.1912)

	Client_Classic/QuestingModule.lua
		- Added a red failed-quest line between the quest name and combined zone/distance line, reanchoring the distance content and reserving tracker height only for failed Classic/Season of Discovery quests; countdowns remain out of the multi-quest tracker because the legacy timer API reads only the selected quest. (2026.09.19.0931)
		- Prevented the temporary 30-pixel collapsed RQE Quest Tracker height from overwriting the saved full frame size in Classic/Season of Discovery. (2026.09.19.1945)
		- Registered the Classic/Season of Discovery Quest Tracker title with the shared ZQ-to-F centering layout after all header buttons are created. (2026.09.19.1951)
		- Applied the shared dark panel, generated section-header artwork, Azure outlines, Golden Yellow accents, styled search controls, and icon toolbar to the Classic/Season of Discovery Quest Tracker. (2026.09.19.2101)
		- Registered every scrolling quest section for complete resizable borders, retained its header frame for point-ended art, and gave tracked quest indexes distinct normal and supertracked button states in Classic/Season of Discovery. (2026.09.19.2203)
		- Used the active theme's header height when hiding the Classic/Season of Discovery collapsed tracker's search row, preventing the row from protruding beneath the larger Azure & Gold header. (2026.09.19.2210)
		- Inset themed quest-number buttons six pixels, sized every child section to the actual scroll viewport (including Bonus and Task sections), and raised the theme-aware collapse threshold to 44 pixels so rows and both point-ended header caps remain visible in Classic/Season of Discovery. (2026.09.19.2251)
		- Replaced themed Campaign, World, Daily, Bonus, and Normal quest row labels with semantic pictorial badges in Classic/Season of Discovery while retaining quest indexes, WQ, and BQ text in the legacy presentation. (2026.09.19.2347)
		- Raised the Classic/Season of Discovery themed search-row collapse threshold to 48 pixels to match the taller tracker header. (2026.09.19.2347)
		- Added theme-aware bottom clearance to Campaign, Normal, World, Bonus, and Task sections and increased their element-based stacking offset by the same amount, keeping wrapped final objectives clear of both the lower border and the next header in Classic/Season of Discovery. (2026.09.20.0023)

	Client_Classic/RQEFrame.lua
		- Added a live active-quest countdown beneath the Quest Helper quest name using the legacy selected-quest timer path, replaced it with red failed status when appropriate, and dynamically reanchored direction text and scroll height as the status appears or disappears in Classic/Season of Discovery. (2026.09.19.0931)
		- Cached the Classic/Season of Discovery active countdown against GetTime and resynchronized it from the selected-quest API every five seconds, keeping one-second display updates accurate without repeatedly changing and restoring the quest-log selection every frame. (2026.09.19.0934)
		- Shifted the 13-point countdown or failed line into the Quest Helper direction-text column and anchored direction text directly beneath it, preserving the existing no-status layout in Classic/Season of Discovery. (2026.09.19.0943)
		- Lowered the Quest Helper timer/failed line four pixels, raised its following direction text ten pixels, and changed countdowns displaying 59 seconds or less from gold to orange-red while retaining stronger red for failure in Classic/Season of Discovery. (2026.09.19.0951)
		- Changed the normal Quest Helper countdown color above 59 seconds from gold to soft green #66CC66, retaining orange-red urgency and red failure states in Classic/Season of Discovery. (2026.09.19.1009)
		- Replaced the normal Quest Helper countdown's green with soft coral #FFAA77 while preserving orange-red urgency and red failure states in Classic/Season of Discovery. (2026.09.19.1021)
		- Stopped creating QF and minimize/maximize header controls, initialized the conditional waypoint navigator and setting-aware step arrows, and removed the retired +/- visibility handler in Classic/Season of Discovery. (2026.09.19.1912)
		- Applied the unified themed panel, generated header, icon search control, Contribution launcher, and compass-style Separate Focus waypoint control to Classic/Season of Discovery without changing their existing actions. (2026.09.19.2101)
		- Replaced the themed W and SG labels with waypoint-target and group-search artwork, themed numbered step buttons by active state, and registered the AceGUI Search Frame for the complete Classic/Season of Discovery skin. (2026.09.19.2203)
		- Kept the timer/failed line vertically below SG while returning status, direction, description, objectives, and the Separate Focus panel to their original left content column in Classic/Season of Discovery. (2026.09.19.2251)
		- Registered the Separate Focus waypoint control for deferred Azure & Gold styling so frames created before profile theme application replace the legacy * with the Waypoint icon while disabled themes retain the original control. (2026.09.19.2317)
		- Anchored the themed Separate Focus panel at fixed 20-pixel Quest Helper gutters, derived its width directly from the live parent width, resized its scrolling text content with it, and restored the main StepsText to its prior left column for every quest type in Classic/Season of Discovery. (2026.09.19.2347)
		- Shifted the Separate Focus Waypoint control two pixels right and three pixels down inside the panel border and enlarged its icon area so the strengthened Azure compass field remains visible. (2026.09.19.2347)
		- Inset the themed SG-specific status and direction anchors fifteen pixels so timed World Quests align their status, direction, description, objectives, and Focus panel content with quests that do not show SG in Classic/Season of Discovery. (2026.09.19.2352)
		- Reduced the themed SG-specific status and direction inset from fifteen to eight pixels, retaining button clearance without pushing time, direction, description, and objective text too far right in Classic/Season of Discovery. (2026.09.20.0023)
		- Moved the Separate Focus control ten pixels inside and six pixels below the panel corner, shifted every focus-text renderer to a shared 66-pixel inset with matching responsive widths, and enlarged the legacy * glyph for consistent themed and unthemed transitions in Classic/Season of Discovery. (2026.09.20.0023)
		- Split Separate Focus positioning by presentation mode in Classic/Season of Discovery: legacy mode now anchors the * at 2/-4 and all focus text at 45 pixels, while Azure & Gold retains its existing 10/-6 control and 66-pixel text insets unchanged. (2026.09.20.0047)
		- Moved only the Classic/Season of Discovery legacy Separate Focus text inset from 45 to 52 pixels so numbered descriptions and the no-description fallback match the original visual spacing; button and Azure & Gold positions remain unchanged. (2026.09.20.0056)

	Client_TBC/Config.lua
		- Refreshed Quest Helper header navigation immediately from both TBC Anniversary StepIndex-control setting callbacks so the manual arrows match the saved option without a frame rebuild. (2026.09.19.1912)
		- Added the Azure & Gold RQE Theme setting to both TBC Anniversary configuration interfaces, with reload guidance so every already-created frame changes consistently. (2026.09.19.2101)

	Client_TBC/Core.lua
		- Updated the TBC Anniversary StepIndex toggle to refresh header visibility, routed coordblock clicks through the shared waypoint selector, refreshed header numbering with [Active] labels, and retired unused minimize/maximize placeholders. (2026.09.19.1912)
		- Changed the remaining full-frame restore helper to use the saved framePosition width and height before legacy original-size fallbacks, preserving the player's configured TBC Anniversary Quest Helper size after retiring minimization. (2026.09.19.1913)
		- Delayed StartPeriodicChecks briefly when disabling TBC Anniversary StepIndex controls so automatic step and waypoint selection resumes after manual-preview state is released. (2026.09.19.1945)
		- Recovered legacy RQE Quest Tracker profiles whose collapsed 30-pixel height had been saved as their normal height by restoring the standard full height during size application. (2026.09.19.1945)
		- Enabled the Azure & Gold presentation by default for TBC Anniversary profiles without altering any quest-processing defaults. (2026.09.19.2101)
		- Applied the selected visual theme only after AceDB restores the TBC Anniversary profile and normal frame settings, preventing an off profile from receiving early-load themed textures. (2026.09.19.2203)
		- Standardized the TBC Anniversary Quest Tracker's initial, fallback, maximize, and minimized widths on the new 350-pixel default and used the themed 44-pixel collapsed height without changing legacy-mode height. (2026.09.19.2251)
		- Updated the TBC Anniversary themed minimize fallback to the new 48-pixel header height while retaining the legacy 30-pixel behavior. (2026.09.19.2347)

	Client_TBC/EventManager.lua
		- Removed the obsolete saved minimize/maximize restoration branch and now restores the configured full Quest Helper with its scroll content visible, preventing an older minimized profile from leaving the frame collapsed without a + button. (2026.09.19.1912)

	Client_TBC/QuestingModule.lua
		- Added a red failed-quest line between the quest name and combined zone/distance line, reanchoring the distance content and reserving tracker height only for failed TBC Anniversary quests; countdowns remain out of the multi-quest tracker because the legacy timer API reads only the selected quest. (2026.09.19.0931)
		- Prevented the temporary 30-pixel collapsed RQE Quest Tracker height from overwriting the saved full frame size in TBC Anniversary. (2026.09.19.1945)
		- Registered the TBC Anniversary Quest Tracker title with the shared ZQ-to-F centering layout after all header buttons are created. (2026.09.19.1951)
		- Applied the shared dark panel, generated section-header artwork, Azure outlines, Golden Yellow accents, styled search controls, and icon toolbar to the TBC Anniversary Quest Tracker. (2026.09.19.2101)
		- Registered every scrolling quest section for complete resizable borders, retained its header frame for point-ended art, and gave tracked quest indexes distinct normal and supertracked button states in TBC Anniversary. (2026.09.19.2203)
		- Used the active theme's header height when hiding the TBC Anniversary collapsed tracker's search row, preventing the row from protruding beneath the larger Azure & Gold header. (2026.09.19.2210)
		- Inset themed quest-number buttons six pixels, sized every child section to the actual scroll viewport (including Bonus and Task sections), and raised the theme-aware collapse threshold to 44 pixels so rows and both point-ended header caps remain visible in TBC Anniversary. (2026.09.19.2251)
		- Replaced themed Campaign, World, Daily, Bonus, and Normal quest row labels with semantic pictorial badges in TBC Anniversary while retaining quest indexes, WQ, and BQ text in the legacy presentation. (2026.09.19.2347)
		- Raised the TBC Anniversary themed search-row collapse threshold to 48 pixels to match the taller tracker header. (2026.09.19.2347)
		- Added theme-aware bottom clearance to Campaign, Normal, World, Bonus, and Task sections and increased their element-based stacking offset by the same amount, keeping wrapped final objectives clear of both the lower border and the next header in TBC Anniversary. (2026.09.20.0023)

	Client_TBC/RQEFrame.lua
		- Added a live active-quest countdown beneath the Quest Helper quest name using the legacy selected-quest timer path, replaced it with red failed status when appropriate, and dynamically reanchored direction text and scroll height as the status appears or disappears in TBC Anniversary. (2026.09.19.0931)
		- Cached the TBC Anniversary active countdown against GetTime and resynchronized it from the selected-quest API every five seconds, keeping one-second display updates accurate without repeatedly changing and restoring the quest-log selection every frame. (2026.09.19.0934)
		- Shifted the 13-point countdown or failed line into the Quest Helper direction-text column and anchored direction text directly beneath it, preserving the existing no-status layout in TBC Anniversary. (2026.09.19.0943)
		- Lowered the Quest Helper timer/failed line four pixels, raised its following direction text ten pixels, and changed countdowns displaying 59 seconds or less from gold to orange-red while retaining stronger red for failure in TBC Anniversary. (2026.09.19.0951)
		- Changed the normal Quest Helper countdown color above 59 seconds from gold to soft green #66CC66, retaining orange-red urgency and red failure states in TBC Anniversary. (2026.09.19.1009)
		- Replaced the normal Quest Helper countdown's green with soft coral #FFAA77 while preserving orange-red urgency and red failure states in TBC Anniversary. (2026.09.19.1021)
		- Stopped creating QF and minimize/maximize header controls, initialized the conditional waypoint navigator and setting-aware step arrows, and removed the retired +/- visibility handler in TBC Anniversary. (2026.09.19.1912)
		- Applied the unified themed panel, generated header, icon search control, Contribution launcher, and compass-style Separate Focus waypoint control to TBC Anniversary without changing their existing actions. (2026.09.19.2101)
		- Replaced the themed W and SG labels with waypoint-target and group-search artwork, themed numbered step buttons by active state, and registered the AceGUI Search Frame for the complete TBC Anniversary skin. (2026.09.19.2203)
		- Kept the timer/failed line vertically below SG while returning status, direction, description, objectives, and the Separate Focus panel to their original left content column in TBC Anniversary. (2026.09.19.2251)
		- Registered the Separate Focus waypoint control for deferred Azure & Gold styling so frames created before profile theme application replace the legacy * with the Waypoint icon while disabled themes retain the original control. (2026.09.19.2317)
		- Anchored the themed Separate Focus panel at fixed 20-pixel Quest Helper gutters, derived its width directly from the live parent width, resized its scrolling text content with it, and restored the main StepsText to its prior left column for every quest type in TBC Anniversary. (2026.09.19.2347)
		- Shifted the Separate Focus Waypoint control two pixels right and three pixels down inside the panel border and enlarged its icon area so the strengthened Azure compass field remains visible. (2026.09.19.2347)
		- Inset the themed SG-specific status and direction anchors fifteen pixels so timed World Quests align their status, direction, description, objectives, and Focus panel content with quests that do not show SG in TBC Anniversary. (2026.09.19.2352)
		- Reduced the themed SG-specific status and direction inset from fifteen to eight pixels, retaining button clearance without pushing time, direction, description, and objective text too far right in TBC Anniversary. (2026.09.20.0023)
		- Moved the Separate Focus control ten pixels inside and six pixels below the panel corner, shifted every focus-text renderer to a shared 66-pixel inset with matching responsive widths, and enlarged the legacy * glyph for consistent themed and unthemed transitions in TBC Anniversary. (2026.09.20.0023)
		- Split Separate Focus positioning by presentation mode in TBC Anniversary: legacy mode now anchors the * at 2/-4 and all focus text at 45 pixels, while Azure & Gold retains its existing 10/-6 control and 66-pixel text insets unchanged. (2026.09.20.0047)
		- Moved only the TBC Anniversary legacy Separate Focus text inset from 45 to 52 pixels so numbered descriptions and the no-description fallback match the original visual spacing; button and Azure & Gold positions remain unchanged. (2026.09.20.0056)

	Config.lua
		- Refreshed Retail Quest Helper header navigation immediately from both StepIndex-control setting callbacks so the manual arrows match the saved option without a frame rebuild. (2026.09.19.1912)
		- Added the Azure & Gold RQE Theme setting to both Retail/WoW Forever configuration interfaces, with reload guidance so every already-created frame changes consistently. (2026.09.19.2101)

	Core.lua
		- Updated the Retail StepIndex toggle to refresh header visibility, routed coordblock clicks through the shared waypoint selector, refreshed header numbering with both visible [Active] renderers, and retired unused minimize/maximize placeholders. (2026.09.19.1912)
		- Changed the remaining full-frame restore helper to use the saved framePosition width and height before legacy original-size fallbacks, preserving the player's configured Retail Quest Helper size after retiring minimization. (2026.09.19.1913)
		- Preserved the delayed StartPeriodicChecks call when disabling Retail StepIndex controls so automatic step and waypoint selection resumes after manual-preview state is released. (2026.09.19.1945)
		- Recovered legacy RQE Quest Tracker profiles whose collapsed 30-pixel height had been saved as their normal height by restoring the standard full height during size application. (2026.09.19.1945)
		- Enabled the Azure & Gold presentation by default for Retail and WoW Forever profiles without altering any quest-processing defaults. (2026.09.19.2101)
		- Applied the selected visual theme only after AceDB restores the Retail/WoW Forever profile and normal frame settings, preventing an off profile from receiving early-load themed textures; also styled the Search Frame's AceGUI input and Track control. (2026.09.19.2203)
		- Matched the remaining Retail/WoW Forever minimize helper to the theme's 44-pixel header while retaining the original 30-pixel legacy height. (2026.09.19.2251)
		- Updated the Retail/WoW Forever themed minimize fallback to the new 48-pixel header height while preserving the user's 355-pixel default width and legacy 30-pixel height. (2026.09.19.2347)

	EventManager.lua
		- Removed the obsolete saved minimize/maximize restoration branch and now restores the configured full Quest Helper with its scroll content visible, preventing an older minimized profile from leaving the frame collapsed without a + button. (2026.09.19.1912)

	Media/UI/Buttons/*.tga
		- Added lossless normal, hover, pressed, disabled, and scalable wide-button textures with Azure metalwork, Golden Yellow trim, and charcoal centers for the shared RQE theme. (2026.09.19.2101)

	Media/UI/Icons/*.tga
		- Added transparent pictorial controls for clear, waypoint removal, search, contribution, step and waypoint navigation, close, filter, collapse/expand, Separate Focus waypoint creation, and tracker filters. (2026.09.19.2101)
		- Added twenty transparent action icons for waypoint targeting, group search, and every supported exception macro category; exports remain 32-bit uncompressed TGA for reliable WoW alpha rendering. (2026.09.19.2203)
		- Added stable Campaign, World, Daily, Bonus, and Normal tracker-badge exports and strengthened the Waypoint compass's Azure field for legibility at Separate Focus button scale. (2026.09.19.2347)
		- Regenerated the themed toolbar, quest-category, and action icons with restrained color, brightness, and contrast restoration after downscaling; replaced Waypoint with the supplied full-resolution blue-and-gold compass while retaining transparent 32-bit TGA output. (2026.09.20.0023)

	Media/UI/Panels/*.tga
		- Added generated full header and section-header art designed for three-slice resizing without distorting the decorated end caps. (2026.09.19.2101)

	Media/UI/Source/build_assets.py
		- Added a deterministic Pillow-based source builder that crops the approved image sheets and exports WoW-ready 32-bit TGA icons, controls, and panel textures. (2026.09.19.2101)
		- Added the documented 5x4 action-sheet export contract so waypoint, group-search, and semantic macro icons rebuild to stable names shared by every client. (2026.09.19.2203)
		- Added deterministic Azure emphasis for the small Waypoint compass and semantic quest-badge aliases for Campaign, World, Daily, Bonus, and Normal tracker rows. (2026.09.19.2347)
		- Added an alpha-preserving saturation, brightness, and contrast pass for downscaled theme icons and a dedicated Waypoint source path, preserving vivid source colors without changing WoW's uncompressed RGBA TGA compatibility. (2026.09.20.0023)

	Media/UI/Source/RQE-Action-Icon-Sheet.png
		- Added the retained lossless source sheet for waypoint, group-search, and semantic Magic Button action artwork. (2026.09.19.2203)

	Media/UI/Source/RQE-Assets-Preview.png
		- Added a visual inventory of the generated RQE controls and resizable header treatments for review and future iteration. (2026.09.19.2101)

	Media/UI/Source/RQE-Frame-Sheet.png
		- Retained the generated lossless source sheet for the themed header, section header, button states, and wide text-button treatment. (2026.09.19.2101)

	Media/UI/Source/RQE-Icon-Sheet.png
		- Retained the generated lossless source sheet for the Quest Helper, navigation, waypoint, and general toolbar icon family. (2026.09.19.2101)

	Media/UI/Source/RQE-Quest-Icon-Sheet.png
		- Retained the generated lossless source sheet for the RQE Quest Tracker filter icon family. (2026.09.19.2101)

	Media/UI/Source/RQE-Waypoint-Icon.png
		- Added the supplied transparent full-resolution blue-and-gold compass as the dedicated Separate Focus source, avoiding color and detail loss from shared-sheet extraction. (2026.09.20.0023)

	Media/UI/Source/THEMES.md
		- Documented the fixed action-icon cell order, exact Azure and Golden Yellow palette, rebuild process, and the registration step needed to add rather than replace a future theme. (2026.09.19.2203)
		- Documented the five semantic tracker-badge filenames that future theme packs must provide for drop-in quest-category artwork. (2026.09.19.2347)
		- Documented the dedicated Separate Focus compass source and clarified that alpha-preserving icon color restoration compensates for downscaling rather than a Blizzard TGA limitation. (2026.09.20.0023)

	QuestingModule.lua
		- Added a live gold countdown or red failed notification between each Retail tracked quest's name and distance, with failure taking precedence, automatic quarter-second countdown refreshes, conditional distance reanchoring, and extra content height only for rows that show status. (2026.09.19.0931)
		- Changed Retail tracked-quest countdowns from gold to orange-red when their displayed remaining time reaches 59 seconds, while failed status continues to take precedence in stronger red. (2026.09.19.0951)
		- Read valid remaining seconds directly when building Retail tracker status rows instead of requiring Blizzard's display predicate first, allowing timed watched quests to place their countdown in the same line used by failed status. (2026.09.19.0956)
		- Prevented the temporary 30-pixel collapsed RQE Quest Tracker height from overwriting the saved full frame size on Retail. (2026.09.19.1945)
		- Registered the Retail Quest Tracker title with the shared ZQ-to-F centering layout after all header buttons are created. (2026.09.19.1951)
		- Applied the shared dark panel, generated section-header artwork, Azure outlines, Golden Yellow accents, styled search controls, and icon toolbar to the Retail/WoW Forever Quest Tracker. (2026.09.19.2101)
		- Registered every scrolling quest section for complete resizable borders, retained its header frame for point-ended art, and gave tracked quest indexes distinct normal and supertracked button states on Retail/WoW Forever. (2026.09.19.2203)
		- Used the active theme's header height when hiding the Retail/WoW Forever collapsed tracker's search row, preventing the row from protruding beneath the larger Azure & Gold header. (2026.09.19.2210)
		- Inset themed quest-number buttons six pixels, sized every child section to the actual scroll viewport (including Bonus and Task sections), and raised the theme-aware collapse threshold to 44 pixels so rows and both point-ended header caps remain visible on Retail/WoW Forever. (2026.09.19.2251)
		- Replaced themed Campaign, World, Daily, Bonus, and Normal quest row labels with semantic pictorial badges on Retail/WoW Forever while retaining quest indexes, WQ, and BQ text in the legacy presentation. (2026.09.19.2347)
		- Raised the Retail/WoW Forever themed search-row collapse threshold to 48 pixels to match the taller tracker header. (2026.09.19.2347)
		- Added theme-aware bottom clearance to Campaign, Normal, World, Bonus, and Task sections and increased their element-based stacking offset by the same amount, keeping wrapped final objectives clear of both the lower border and the next header on Retail/WoW Forever. (2026.09.20.0023)

	RQE-Camelot.TOC
		- Loaded the presentation-only UITheme module for WoW Forever after the compatibility API and before frame construction. (2026.09.19.2101)

	RQE-Classic.toc
		- Loaded the presentation-only UITheme module for Classic/Season of Discovery after the compatibility API and before frame construction. (2026.09.19.2101)

	RQE-Tbc.toc
		- Loaded the presentation-only UITheme module for TBC Anniversary after the compatibility API and before frame construction. (2026.09.19.2101)

	RQE.toc
		- Updated version# (2026.09.19.1310)
		- Loaded the presentation-only UITheme module for Retail after the compatibility API and before frame construction. (2026.09.19.2101)

	RQE_API.lua
		- Added normalized failed-state, time-remaining visibility, and seconds-remaining wrappers using Retail's C_QuestLog IsFailed/GetTimeAllowed APIs, task-quest time as a fallback, and preserved-selection legacy GetQuestLogTimeLeft/IsCurrentQuestFailed support; captured optional timer results before numeric conversion so non-timed quests safely return nil instead of raising an argument error. (2026.09.19.0931)
		- Treated an available legacy quest-log entry's completion value as authoritative for failure detection, avoiding selected-quest fallback calls for ordinary incomplete quests while retaining IsCurrentQuestFailed when no log entry state is available. (2026.09.19.0934)
		- Compared legacy completion state directly against numeric or string -1 instead of coercing it, allowing clients that expose a boolean isComplete field to remain safely classified as not failed. (2026.09.19.0935)
		- Treated valid countdown data as authoritative when Blizzard's ShouldDisplayTimeRemaining predicate returns false, normalizing timed watched quests that still expose their remaining duration through GetTimeAllowed. (2026.09.19.0956)

	RQEDatabase.lua
		- Updated some Horde Borean Tundra quests in the DB (2026.09.20.0335)

	RQEFrame.lua
		- Mirrored the active quest's gold countdown or red failed notification beneath the Retail Quest Helper quest name using the modern normalized quest-ID APIs, with live refreshes and dynamic direction-text, width, and scroll-height adjustment matching the legacy-client preview. (2026.09.19.0935)
		- Shifted the 13-point countdown or failed line into the Retail Quest Helper direction-text column and anchored direction text directly beneath it, preserving the existing no-status layout. (2026.09.19.0943)
		- Lowered the Quest Helper timer/failed line four pixels, raised its following direction text ten pixels, and changed countdowns displaying 59 seconds or less from gold to orange-red while retaining stronger red for failure on Retail. (2026.09.19.0951)
		- Changed the normal Retail Quest Helper countdown color above 59 seconds from gold to soft green #66CC66, without changing the RQE Quest Tracker timer color or the urgent and failed states. (2026.09.19.1009)
		- Replaced the normal Retail Quest Helper countdown's green with soft coral #FFAA77 without changing the RQE Quest Tracker timer or the urgent and failed states. (2026.09.19.1021)
		- Stopped creating QF and minimize/maximize header controls, initialized the conditional waypoint navigator and setting-aware step arrows, and removed the retired +/- visibility handler on Retail. (2026.09.19.1912)
		- Applied the unified themed panel, generated header, icon search control, Contribution launcher, and compass-style Separate Focus waypoint control to Retail/WoW Forever without changing their existing actions. (2026.09.19.2101)
		- Replaced the themed W and SG labels with waypoint-target and group-search artwork, themed numbered step buttons by active state, and registered the AceGUI Search Frame for the complete Retail/WoW Forever skin. (2026.09.19.2203)
		- Kept the timer/failed line vertically below SG while returning status, direction, description, objectives, and the Separate Focus panel to their original left content column on Retail/WoW Forever. (2026.09.19.2251)
		- Registered the Separate Focus waypoint control for deferred Azure & Gold styling so frames created before profile theme application replace the legacy * with the Waypoint icon while disabled themes retain the original control. (2026.09.19.2317)
		- Anchored the themed Separate Focus panel at fixed 20-pixel Quest Helper gutters, derived its width directly from the live parent width, resized its scrolling text content with it, and restored the main StepsText to its prior left column for every quest type on Retail/WoW Forever. (2026.09.19.2347)
		- Shifted the Separate Focus Waypoint control two pixels right and three pixels down inside the panel border and enlarged its icon area so the strengthened Azure compass field remains visible. (2026.09.19.2347)
		- Inset the themed SG-specific status and direction anchors fifteen pixels so timed World Quests align their status, direction, description, objectives, and Focus panel content with quests that do not show SG on Retail/WoW Forever. (2026.09.19.2352)
		- Reduced the themed SG-specific status and direction inset from fifteen to eight pixels, retaining button clearance without pushing time, direction, description, and objective text too far right on Retail/WoW Forever. (2026.09.20.0023)
		- Moved the Separate Focus control ten pixels inside and six pixels below the panel corner, shifted every focus-text renderer to a shared 66-pixel inset with matching responsive widths, and enlarged the legacy * glyph for consistent themed and unthemed transitions on Retail/WoW Forever. (2026.09.20.0023)
		- Split Separate Focus positioning by presentation mode on Retail/WoW Forever: legacy mode now anchors the * at 2/-4 and all focus text at 45 pixels, while Azure & Gold retains its existing 10/-6 control and 66-pixel text insets unchanged. (2026.09.20.0047)
		- Moved only the Retail/WoW Forever legacy Separate Focus text inset from 45 to 52 pixels so numbered descriptions and the no-description fallback match the original visual spacing; button and Azure & Gold positions remain unchanged. (2026.09.20.0056)

	RQEMacro.lua
		- Added a presentation-only exception-item icon overlay for the Magic Button while preserving the secure macro, Blizzard icon fallback for every other action, cooldown/count layers, and all existing tooltip content. (2026.09.19.2203)

	UITheme.lua
		- Added the shared presentation layer for Azure and Golden Yellow panels, three-slice headers, scalable text buttons, pictorial controls, search fields, disabled states, and the optional classic-style fallback. (2026.09.19.2101)
		- Added late-load integration that reskins RQE's Contribution launcher after RQE Contribution creates its editor, without taking ownership of editor processing or data. (2026.09.19.2101)
		- Deferred all skin application until the saved profile is available, ensuring a disabled theme reload reconstructs the untouched original frames and buttons while an enabled reload strips inherited Blizzard layers. (2026.09.19.2203)
		- Added exact #0057B8/#FFD700 keylines, complete eight-slice resizable borders, rounded main headers, point-ended child headers, larger icon controls, disabled text-button states, Search Frame styling, W/SG art, state-aware index art, semantic Magic Button overlays, and a named theme asset registry for future packs. (2026.09.19.2203)
		- Increased main headers to 44 pixels, inset their unchanged-size button groups, moved tracker content beneath them, mirrored point-header end caps, replaced flat blue edit-box outlines with ornate eight-slice fields, and aligned the fixed search row with the new geometry. (2026.09.19.2251)
		- Replaced mapped Magic Button normal and highlight textures outright and gave the themed Magic Button a 42-pixel presentation over a 92%-opaque 50-pixel Azure & Gold surround; ordinary macro items retain their Blizzard icon inside the same readable themed mount. (2026.09.19.2251)
		- Reduced the themed Magic Button to 38 pixels inside a 44-pixel surround, lowered only the surround fill to 28% opacity, optically centered mapped action art three pixels upward in both normal and highlight states, and retained the secure macro and tooltip behavior unchanged. (2026.09.19.2317)
		- Added per-control options to deferred legacy-button styling for the 40-pixel Separate Focus Waypoint icon and centered the themed Quest Tracker viewport with equal 20-pixel side gutters that continue to resize with the parent frame. (2026.09.19.2317)
		- Raised both Azure & Gold main headers from 44 to 48 pixels and moved their content rows down four pixels without changing any header-button dimensions. (2026.09.19.2347)
		- Inset ordinary Blizzard Magic Button art by two pixels to visually match custom action artwork without replacing its icon, macro, click behavior, or tooltip. (2026.09.19.2347)
		- Added semantic Campaign, World, Daily, Bonus, and Normal quest-badge rendering that hides numeric labels only while the theme is enabled and retains active-row background states. (2026.09.19.2347)
		- Widened the Quest Helper viewport toward its scrollbar and added themed Separate Focus button positioning so the Focus panel maintains minimal equal gutters and keeps its compass clear of the panel border. (2026.09.19.2347)
		- Anchored the themed Separate Focus icon ten pixels inside and six pixels below the panel corner so its complete decorated border remains within the frame and aligns with the shared focus-text gutter. (2026.09.20.0023)

	WPUtil.lua
		- Added current-step coordblock and current-map coordOrder enumeration for the header navigator, including no-selection starts, non-wrapping Back/Forward targeting, endpoint state, and direct reuse of existing manual ordered-route selection. (2026.09.19.1912)
		- Centralized coordblock selection so header buttons and text links install the same protected waypoint, clear competing route ownership, and refresh [Active] in both StepsText and Separate Focus while ordered-route changes refresh their Focus-only labels and header count. (2026.09.19.1912)


12.1.0.4 (2026.09.18)

	**HIGHLIGHTS**
		- Auction-house quantity macros now request only the remaining quest items, even when an item name has not loaded, across Retail, Season of Discovery, and TBC Anniversary.
		- Holding Alt, Ctrl, or Shift now scrolls the Separate Focus Frame up or down from anywhere inside it; an unmodified wheel still scrolls the main Quest Helper across Retail, Season of Discovery, and TBC Anniversary.
		- The Separate Focus Frame now returns to its true top after a map, zone, or minimap-subzone change when the mouse is outside it, without interrupting a hovered frame.
		- The Separate Focus Frame's * button is easier to hover and now creates the current quest step's waypoint directly across Retail, Season of Discovery, and TBC Anniversary.
		- Current-step coordOrder points now appear as lilac, clickable route links with an [Active] marker in the Separate Focus Frame only; manually choosing a point resumes automatic progression at its own arrival radius.
		- Switching quests or pressing C while following an ordered route now asks for confirmation; No or five seconds without an answer keeps the current quest tracked.
		- Nearest-quest auto-tracking now leaves a supertracked quest's current ordered step in place across Retail, Season of Discovery, and TBC Anniversary.
		- Ordered-route rows in Separate Focus now display as clean clickable text, without raw HTML tags appearing in quest steps.
		- Step descriptions in the Separate Focus Frame now start closer to the top border across Retail, Season of Discovery, and TBC Anniversary.
		- Adjusted Separate Focus step spacing again so the text sits comfortably below the border.
		- Auction-house macros using x now buy the full remaining named quest objective, even when that objective advances through several steps.
		- WoW Forever now ignores invalid quest-title IDs and displays AceGUI checkboxes when its legacy UI helper is absent.
		- WoW Forever now uses Forever-specific quest guidance when available and Season of Discovery data for other Vanilla quests.
		- Retail vehicle quests now return to the preceding control step when its required aura disappears, keeping quest guidance aligned after leaving a vehicle.
		- Cancel-aura macros now show their full commands in the Magic Button tooltip on Retail, Season of Discovery, WoW Forever, and TBC Anniversary.
		- Cancel-aura macro arrays now show "Cancel Aura:" above the spell's native tooltip while keeping their chosen Magic Button icon on every supported client.
		- The Retail quest tracker now waits until combat ends before restoring its visibility, preventing protected-action errors during scenario visibility checks.

	Buttons.lua
		- Deferred the physical C button's existing clear actions behind the shared five-second ordered-route confirmation while leaving internal script-driven clear callers unchanged; declining or ignoring the prompt keeps the quest, frame, and waypoint intact. (2026.09.15.1630)

	Client_Classic/Core.lua
		- Resolved dynamic AH macro quantities from the active database or Sandbox step's item tag, neededAmt, and objectiveIndex before using native objective data; rejected empty item-name matches and zero or unknown deficits so Classic/Season of Discovery purchase preparation cannot choose another objective or re-buy a completed one. (2026.09.15.1506)
		- Prevented nearest-quest auto-tracking from swapping a current ordered-route step before or during its delayed selection; the stopped-movement callback still redraws the tracker when the swap is intentionally skipped. (2026.09.15.1630)
		- Kept generated Focus route labels synchronized when an authored coordblock's [Active] state is refreshed, avoiding replacement of lilac route links with their HTML placeholders in Classic/Season of Discovery. (2026.09.15.1630)
		- Removed the interim route-HTML refresh path after the Focus route moved to native buttons; authored coordblock [Active] refresh now retains its original renderer while nearest-quest route protection remains in place. (2026.09.15.1642)
		- Changed x-quantity AH macros to use the matched named objective's total requirement minus progress, rather than the current step's intermediate neededAmt; if Blizzard omits that total, use the highest threshold for the same item and objective so staged collection quests request their full remaining amount in Classic/Season of Discovery. (2026.09.17.0950)

	Client_Classic/QuestingModule.lua
		- Checked a physical new-quest QuestLogIndexButton press for a current ordered route before releasing waypoint ownership or clearing frame state; Yes resumes that same button's normal selection without requiring continued mouse hover, while No or timeout leaves tracking untouched. (2026.09.15.1630)

	Client_Classic/RQEFrame.lua
		- Sent modified mouse-wheel input to the Separate Focus scroll frame from its border, scroll frame, content, or SimpleHTML step text instead of requiring hover over only the first text region; plain-wheel input retains the main Quest Helper scroll path in Classic/Season of Discovery. (2026.09.15.1536)
		- Watched player map ID, map name, zone name, and minimap subzone while the Separate Focus Frame is visible, resetting its scroll to zero only when the location changes outside a hover; a hovered location change is consumed without a later mouse-leave reset. (2026.09.15.1536)
		- Enlarged the fixed Separate Focus * button's native hit rectangle around its unchanged 30x30 artwork, raised it above scrolled content, and forwarded modifier-wheel input so its visual glow remains reliably hoverable and the Focus scroll behavior stays consistent in Classic/Season of Discovery. (2026.09.15.1556)
		- Replaced the * button's StepsText click delegation with current-supertracked-step waypoint selection, matching its tooltip to the selected valid same-map hotspot or step coordinate and preserving step-one macro behavior; clicking now places the displayed destination without depending on unrelated StepsText hover flags. (2026.09.15.1556)
		- Generated current-map, numbered coordOrder links after the complete active step description only in Separate Focus SimpleHTML, colored them lilac rather than coordblock turquoise, and connected click/hover to shared route rebasing and [Active] refresh in Classic/Season of Discovery. (2026.09.15.1630)
		- Replaced the interim SimpleHTML route markup with native lilac Focus buttons below the existing description renderer; plain steps no longer expose raw HTML tags, authored item/spell/coordblock display remains unchanged, and StepsText receives no generated route rows. (2026.09.15.1642)
		- Reduced the Separate Focus scroll area's top inset and the fallback, SimpleHTML, and plain step-text insets from ten to two pixels, raising descriptions without placing them against the border in Classic/Season of Discovery. (2026.09.16.1850)
		- Increased the Focus scroll and step-text top insets from two to seven pixels after in-game feedback showed the first line too close to the border, retaining a modest upward shift from the original position in Classic/Season of Discovery. (2026.09.16.1903)

	Client_TBC/Core.lua
		- Resolved dynamic AH macro quantities from the active database or Sandbox step's item tag, neededAmt, and objectiveIndex before using native objective data; rejected empty item-name matches and zero or unknown deficits so TBC Anniversary purchase preparation cannot choose another objective or re-buy a completed one. (2026.09.15.1506)
		- Prevented nearest-quest auto-tracking from swapping a current ordered-route step before or during its delayed selection; the stopped-movement callback still redraws the tracker when the swap is intentionally skipped. (2026.09.15.1630)
		- Kept generated Focus route labels synchronized when an authored coordblock's [Active] state is refreshed, avoiding replacement of lilac route links with their HTML placeholders in TBC Anniversary. (2026.09.15.1630)
		- Removed the interim route-HTML refresh path after the Focus route moved to native buttons; authored coordblock [Active] refresh now retains its original renderer while nearest-quest route protection remains in place. (2026.09.15.1642)
		- Changed x-quantity AH macros to use the matched named objective's total requirement minus progress, rather than the current step's intermediate neededAmt; if Blizzard omits that total, use the highest threshold for the same item and objective so staged collection quests request their full remaining amount in TBC Anniversary. (2026.09.17.0950)

	Client_TBC/QuestingModule.lua
		- Checked a physical new-quest QuestLogIndexButton press for a current ordered route before releasing waypoint ownership or clearing frame state; Yes resumes that same button's normal selection without requiring continued mouse hover, while No or timeout leaves tracking untouched. (2026.09.15.1630)

	Client_TBC/RQEFrame.lua
		- Sent modified mouse-wheel input to the Separate Focus scroll frame from its border, scroll frame, content, or SimpleHTML step text instead of requiring hover over only the first text region; plain-wheel input retains the main Quest Helper scroll path in TBC Anniversary. (2026.09.15.1536)
		- Watched player map ID, map name, zone name, and minimap subzone while the Separate Focus Frame is visible, resetting its scroll to zero only when the location changes outside a hover; a hovered location change is consumed without a later mouse-leave reset. (2026.09.15.1536)
		- Enlarged the fixed Separate Focus * button's native hit rectangle around its unchanged 30x30 artwork, raised it above scrolled content, and forwarded modifier-wheel input so its visual glow remains reliably hoverable and the Focus scroll behavior stays consistent in TBC Anniversary. (2026.09.15.1556)
		- Replaced the * button's StepsText click delegation with current-supertracked-step waypoint selection, matching its tooltip to the selected valid same-map hotspot or step coordinate and preserving step-one macro behavior; clicking now places the displayed destination without depending on unrelated StepsText hover flags. (2026.09.15.1556)
		- Generated current-map, numbered coordOrder links after the complete active step description only in Separate Focus SimpleHTML, colored them lilac rather than coordblock turquoise, and connected click/hover to shared route rebasing and [Active] refresh in TBC Anniversary. (2026.09.15.1630)
		- Replaced the interim SimpleHTML route markup with native lilac Focus buttons below the existing description renderer; plain steps no longer expose raw HTML tags, authored item/spell/coordblock display remains unchanged, and StepsText receives no generated route rows. (2026.09.15.1642)
		- Reduced the Separate Focus scroll area's top inset and the fallback, SimpleHTML, and plain step-text insets from ten to two pixels, raising descriptions without placing them against the border in TBC Anniversary. (2026.09.16.1850)
		- Increased the Focus scroll and step-text top insets from two to seven pixels after in-game feedback showed the first line too close to the border, retaining a modest upward shift from the original position in TBC Anniversary. (2026.09.16.1903)

	Core.lua
		- Used the current supertracked database or Sandbox step's authored item tag, neededAmt, and objectiveIndex to calculate an AH macro's remaining quantity before a guarded native-objective fallback; an uncached item name no longer matches the first unrelated objective, and completed or indeterminate requests stop before the Retail purchase confirmation. (2026.09.15.1506)
		- Blocked Retail nearest-quest auto-tracking while the supertracked current step has coordOrder, including the delayed replacement phase, so a movement or zone refresh cannot silently abandon the route. (2026.09.15.1630)
		- Preserved generated Focus route [Active] labels while refreshing authored coordblock links, keeping both hyperlink types readable when they coexist in a step description. (2026.09.15.1630)
		- Removed the interim route-HTML refresh path after the Focus route moved to native buttons; authored coordblock [Active] refresh now retains its original renderer while Retail nearest-quest route protection remains in place. (2026.09.15.1642)
		- Changed x-quantity AH macros to use the matched named objective's total requirement minus progress, rather than the current step's intermediate neededAmt; if Blizzard omits that total, use the highest threshold for the same item and objective so staged collection quests request their full remaining amount in Retail. (2026.09.17.0950)
		- Deferred Retail UpdateTrackerVisibility changes to the RQE and Blizzard Objective Trackers during combat, including non-scenario updates, because RQEQuestFrame anchors secure quest-item buttons and Show can be protected during lockdown. (2026.09.18.0910)

	DatabaseMain.lua
		- Added a 1.60.x Forever database order that checks ForeverClassic before VanillaSoD, so Forever-specific quest entries take precedence while existing Season of Discovery guidance remains available as a fallback. (2026.09.17.1503)

	EventManager.lua
		- Limited Retail UPDATE_VEHICLE_ACTIONBAR quest checks to the active step and its predecessor, including single and grouped buff/debuff checks; coalesced rapid bar updates, reselected a failed preceding positive aura step before the queued periodic check, and corrected vehicle-specific debug messages so leaving a controlled vehicle restores the appropriate quest guidance without scanning unrelated steps. (2026.09.17.1835)
		- Reapplied the current Retail tracker visibility settings once on PLAYER_REGEN_ENABLED when a combat-time update was deferred, so configuration and scenario changes take effect after lockdown. (2026.09.18.0910)

	QuestingModule.lua
		- Deferred a physical new-quest QuestLogIndexButton press before any Retail route or frame mutation, asking for a five-second confirmation and resuming the original row selection on Yes even after the pointer moves onto the dialog. (2026.09.15.1630)
		- Stopped the Retail scenario visibility watchdog from retrying tracker Show during combat and deferred Objective Tracker enforcement from frame hooks until combat ends. (2026.09.18.0910)

	RQE.toc
		- Updated version# (2026.09.15.1905)

	RQE_API.lua
		- Identified the 1.60.x Forever client separately from Season of Discovery and supplied its missing SetDesaturation helper through the texture method, allowing bundled AceGUI checkboxes to update without changing other clients. (2026.09.17.1442)
		- Validated Forever quest IDs before calling the native GetTitleForQuestID method, returning no title for out-of-range sentinel values instead of raising an API argument error. (2026.09.17.1442)

	RQEDatabase.lua
		- Updated some Midnight quests in the DB (2026.09.15.1905)
		- Updated Horde Hellfire Peninsula and Zangarmarsh quests in the DB (2026.09.17.0200)
		- Updated some Horde Shadowmoon Valley quests in the DB (2026.09.18.1623)

	RQEFrame.lua
		- Sent modified mouse-wheel input to the Separate Focus scroll frame from its border, scroll frame, content, or SimpleHTML step text instead of requiring hover over only the first text region; plain-wheel input retains the main Quest Helper scroll path in Retail. (2026.09.15.1536)
		- Watched player map ID, map name, zone name, and minimap subzone while the Separate Focus Frame is visible, resetting its scroll to zero only when the location changes outside a hover; a hovered location change is consumed without a later mouse-leave reset. (2026.09.15.1536)
		- Enlarged the fixed Separate Focus * button's native hit rectangle around its unchanged 30x30 artwork, raised it above scrolled content, and forwarded modifier-wheel input so its visual glow remains reliably hoverable and the Focus scroll behavior stays consistent in Retail. (2026.09.15.1556)
		- Replaced the * button's StepsText click delegation with current-supertracked-step waypoint selection, matching its tooltip to the selected valid same-map hotspot or step coordinate and preserving step-one macro behavior; clicking now places the displayed destination without depending on unrelated StepsText hover flags. (2026.09.15.1556)
		- Appended current-map coordOrder points from the supertracked database or Sandbox step to Separate Focus only, using clickable lilac SimpleHTML links and shared [Active] route labels without changing StepsText or the authored description. (2026.09.15.1630)
		- Replaced the interim SimpleHTML route markup with native lilac Focus buttons below the existing description renderer; plain steps no longer expose raw HTML tags, authored item/spell/coordblock display remains unchanged, and StepsText receives no generated route rows. (2026.09.15.1642)
		- Reduced the Separate Focus scroll area's top inset and the fallback, SimpleHTML, and plain step-text insets from ten to two pixels, raising descriptions without placing them against the border in Retail. (2026.09.16.1850)
		- Increased the Focus scroll and step-text top insets from two to seven pixels after in-game feedback showed the first line too close to the border, retaining a modest upward shift from the original position in Retail. (2026.09.16.1903)

	RQEMacro.lua
		- Recognized #showtooltip item:67097 on Retail and item:54068 on legacy clients as cancel-aura macro markers, displaying a Cancel Aura heading with the complete macro body on the Magic Button; let these marked macros bypass macroArray spell-tooltip overrides so their /cancelaura command remains visible on every supported client. (2026.09.17.1855)
		- Gave macroArray entries with spellIDTooltip their spell tooltip even when their macro uses the cancel-aura item marker; detected /cancelaura in the active macro and prefixed the native spell details with "Cancel Aura:", using AddSpellByID where available and a first-line legacy fallback, while plain marked macros retain the full macro-text tooltip. (2026.09.17.1913)

	WPUtil.lua
		- Resolved the shared current-step waypoint helper's stepIndex from the active or displayed numbered step before its legacy fallback, keeping the Separate Focus * button's click and tooltip on the same database or Sandbox step across Retail and legacy clients. (2026.09.15.1556)
		- Added a validated current-step coordOrder lookup and short shared confirmation dialogs that retain the supertracked quest on No, Escape, timeout, or a changed quest context; Yes alone runs the saved physical switch or clear action. (2026.09.15.1630)
		- Added manual route-point rebasing, existing [Active] link re-click restoration, lilac Focus label refresh, and poll-driven transitions that continue using each authored visitedRadius before normal hotspot guidance resumes. (2026.09.15.1630)
		- Rendered ordered-point Focus labels through real clickable buttons with stable scroll-aware hover areas rather than unsupported HTML anchors, updating [Active] directly from route state and placing rows below the existing step text without altering authored descriptions. (2026.09.15.1642)


12.1.0.3 (2026.09.15)

	**HIGHLIGHTS**
		- Item and spell tooltips in the Separate Focus Frame now remain hoverable when names wrap beside punctuation in Retail, Classic, and TBC.
		- Compact coordinate blocks in the Separate Focus Frame can now be clicked to create waypoints in Retail, Classic, and TBC.
		- Retail quest data and generated contribution entries now use Retail coordinates instead of Anniversary or Season of Discovery equivalents for shared quest IDs.
		- Sandbox now offers a Legacy Runtime tab for testing raw Lua steps without exposing those temporary tests to RQE Contribution.
		- Saved Contribution Sandbox entries now take priority in the Step Editor; Save activates its mode, while Clear disables the applicable Sandbox override.
		- Automatically offered quests no longer cause a Lua error when their database entry has no NPC name and the player has no target in Retail, Classic, or TBC.
		- Quest steps now reevaluate whenever player control returns, allowing incomplete timed vehicle quests to direct players back to the NPC needed to resume them.
		- Preserved RQE Contribution cleanup results now show a clickable quest link when available, the quest name otherwise, and the quest level across Retail, Classic, and TBC.
		- The Sandbox now opens on the Legacy Runtime tab by default.
		- RQE Contribution cleanup now completes without a quest-level Lua error and continues preserving unmatched entries across Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Removed RQE Contribution cleanup results now show a clickable quest link or quest-name fallback and quest level, matching preserved entries.
		- Quest guidance can now use another quest's completion as a stable step requirement, including after that quest has been turned in.
		- Cross-quest completion checks no longer produce a missing-function Lua error on Retail 12.
		- Repeatable and scripted side-quest turn-ins can now advance dependent quest guidance reliably across reloads in Retail, Classic, and TBC.
		- Completing a dependent side quest now advances its supertracked parent immediately instead of waiting for another quest update.
		- Newly accepted Retail quests once again track automatically without producing a GetQuestLink Lua error.
		- Rerunning an RQE contribution or world-quest data action now closes an open Debug Log and opens a closed one across Retail, Classic/Season of Discovery, and TBC Anniversary; the frame's X button is clickable on legacy clients again.
		- Contribution, completed-contribution, Sandbox, and world-quest exports now populate the Debug Log correctly on Classic/Season of Discovery and TBC Anniversary.
		- A single contribution-export press now opens and populates the Debug Log on Classic/Season of Discovery and TBC Anniversary; Shift correctly selects completed quests, and the next press still closes and clears the log.
		- Contribution cleanup results now provide clickable database-backed quest tooltips whenever Blizzard cannot supply a native quest link across Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Database-backed quest links printed in chat can now be clicked to open their custom tooltip on Classic/Season of Discovery and TBC Anniversary.
		- Removed and preserved Contribution cleanup links now use the same cached questtip renderer as Retail's Print Questline on every supported client.
		- Contribution cleanup pseudo-links now remain isolated from Print Questline while displaying the same full custom quest tooltip for removed and preserved records.
		- Tracked quest items now appear as secure, reusable buttons beside the left edge of the RQE Quest Tracker with item counts, cooldowns, tooltips, and usability feedback across Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Quest-item buttons beside the tracker now use a secure item-ID click action intended to activate their quest items on Retail, Classic/Season of Discovery, and TBC Anniversary.
		- Quest-item buttons beside the tracker now register mouse-down as well as mouse-up, so clicking them activates the item with either action-button click setting.
		- Clicking a compact quest-step waypoint now marks that link [Active] in the Quest Helper and keeps it selected until the supertracked quest changes or the window is cleared, across Retail, Season of Discovery, and TBC Anniversary.
		- Quest Helper step links now stay aligned in both step views, and an [Active] coordblock keeps its waypoint until the player changes quest, step, or map.
		- Clicking an [Active] coordblock again restores its waypoint after TomTom removes a reached point; compact-link tooltips now appear outside the Quest Helper rather than covering nearby links.
		- Set Waypoint to Closest Flight Master now replaces the selected quest waypoint and remains the destination through automatic quest-tracking refreshes until the player chooses another waypoint or changes maps.
		- Compact waypoint tooltips now stay near the mouse with a clear offset above the link, rather than sitting on the Quest Helper edge or covering the other waypoint rows.
		- A manually chosen flight-master waypoint now yields to a real stepIndex change in the quest that selected it, while unrelated automatic supertrack switches leave it in place.
		- Manually clicking a quest-row button now switches from a flight-master waypoint back to that quest's guidance; automatic quest changes still preserve the manually chosen flight master.
		- Compact coordblock tooltips now consistently open below and slightly left of the mouse, matching the preferred Quest Helper view while avoiding the hovered waypoint text.
		- Compact waypoint tooltips now follow the mouse within a link and stay within a nearby left-offset limit instead of remaining at the pointer's entry position.
		- Compact waypoint tooltips now sit just below and to the left of their hovered link in both Quest Helper step views, without covering the coordblock text.
		- Optional coordOrder chains now keep the current supertracked step's route waypoint until its arrival radius, advance past later points reached early, and return to normal quest guidance when the route ends across Retail, Season of Discovery, and TBC Anniversary.
		- Legacy Runtime and Contribution Sandbox tests can now use numbered coordOrder points, and a manually selected flight master or [Active] coordblock still takes precedence over automatic route guidance.
		- Both Sandbox modes now recognize a pasted coordOrder { route field, explain that database entries require coordOrder = {, and show the underlying Lua error if a different Sandbox test fails.
		- A supertracked step's usable same-map coordOrder point now takes precedence over portal/travel direction text in the Quest Helper and step-distance readout; existing direction guidance remains the fallback when the chain is absent, finished, or on another map.
		- Re-selecting an RQE tracker quest now anchors its ordered route to the nearest waypoint without bouncing back to entry 1; selecting the same quest preserves its current step across the tracker refresh in Retail, Season of Discovery, and TBC Anniversary.
		- Current-map ordered routes and database hotspots now take priority over portal direction text and waypoint titles, while removed [Active] links and vanished flight-master pins no longer block local quest guidance.
		- Quest Helper directions now show only Blizzard's next-waypoint text, or "No direction available" when it has none; coordinates no longer create an extra instruction.
		- A current-map ordered route now blocks delayed portal waypoint creation, including after a same-quest tracking refresh, while the real portal guidance remains available when no route applies.
		- Ordered routes now use a Blizzard map pin when TomTom is unavailable and restore a removed point before its five-yard arrival threshold.
		- Current-map quest hotspots now retain waypoint priority even without TomTom or Carbonite; if no pin can be installed, normal portal guidance remains available.
		- When no current-map ordered point or hotspot applies, portal waypoints now accept Blizzard's direct mapID/x/y result on Retail and legacy clients.

	Buttons.lua
		- Added a pooled secure quest-item sidecar anchored to RQEQuestFrame, using Retail's native special-item data and an optional Questie source-item fallback on legacy clients; coalesced tracker, quest-log, bag, and login refreshes, deferred protected button changes until combat ends, and exposed item icons, counts, cooldowns, tooltips, range/usability coloring, and completion-aware visibility without consuming saved macro slots. (2026.09.14.2013)
		- Retried the optional Questie database lookup until the legacy quest data module is actually available, preventing Classic/Season of Discovery or TBC Anniversary startup order from permanently suppressing quest-item buttons for the session. (2026.09.14.2024)
		- Routed completion-aware quest-item visibility through RQE's normalized API before the native fallback so completed quests obey showItemWhenComplete consistently on every supported client. (2026.09.14.2026)
		- Documented the shared quest-item section's native and optional Questie data lookup, secure action lifecycle, sidecar ordering, cooldown and tooltip refreshes, combat deferral, and event hooks so future Retail and legacy-client action work can follow the existing Buttons.lua commentary style. (2026.09.14.2234)
		- Assigned wildcard secure item-click attributes using item:ID tokens, matching a /use item:ID action on both mouse buttons instead of relying only on a full item hyperlink; cleared those attributes when pooling buttons so subsequent tracked quests cannot inherit the prior item action. (2026.09.14.2234)
		- Removed duplicate native Retail and legacy quest-log-index lookups from the quest-item section and used RQE.API.GetLogIndexForQuestID exclusively, allowing RQE_API.lua to select its per-client native or scanned index path for Retail, Classic/Season of Discovery, and TBC Anniversary. (2026.09.14.2235)
		- Registered both AnyDown and AnyUp clicks on newly created and pooled secure quest-item buttons: ActionButtonUseKeyDown can make a mouse-up-only SecureActionButtonTemplate display its tooltip yet ignore its item action, so this lets the secure /use-equivalent run at the client's selected click phase. (2026.09.14.2242)
		- Cleared temporary coordblock [Active] state when the C button clears the Quest Helper, so reopening the same quest shows its original coordinate links until another waypoint is selected. (2026.09.14.2324)

	Client_Classic/Core.lua
		- Mirrored the SeparateFocusFrame rich-tag wrap correction so item and spell hover regions follow names that wrap beside adjacent punctuation. (2026.09.07.2359)
		- Guarded the optional TomTom reset in the coordblock fallback so a missing TomTom addon cannot stop waypoint creation. (2026.09.07.2359)
		- Mirrored the shared Sandbox resolver in Classic/Season of Discovery diagnostic output so printed quest data matches the active Contribution or Legacy Runtime test. (2026.09.08.1416)
		- Added CheckDBQuestCompleted support for cross-quest dependencies, accepting either ready-for-turn-in or already-flagged completion state so dependent steps remain advanced after the checked quest leaves the log. (2026.09.11.2310)
		- Added native and legacy completion-API fallbacks to CheckDBQuestCompleted so a missing compatibility wrapper cannot stop Classic/Season of Discovery step evaluation. (2026.09.11.2318)
		- Added per-character dependency-completion storage and generic database-reference discovery so repeatable or scripted side-quest turn-ins remain satisfied for the current parent quest attempt even when Blizzard exposes no persistent completion flag. (2026.09.11.2332)
		- Queued parent-step reevaluation after recording a dependency turn-in so Classic/Season of Discovery guidance advances immediately when the completed side quest has a different quest ID. (2026.09.11.2345)
		- Deferred throttled periodic checks for their remaining cooldown instead of discarding them, ensuring Classic/Season of Discovery dependency turn-ins cannot lose their requested parent-step update during a quest-event burst. (2026.09.11.2348)
		- Routed contribution, Sandbox, and expansion world-quest data actions through the explicit Debug Log toggle so rerunning an action closes an open log while preserving show-only behavior for passive refresh callers. (2026.09.14.0751)
		- Started an explicit all-message Debug Log capture before Classic/Season of Discovery contribution, completed-contribution, Sandbox, and expansion world-quest exports, allowing their output to be recorded while the frame is initially hidden instead of being discarded after a clear. (2026.09.14.0802)
		- Routed every explicit Classic/Season of Discovery export producer through the legacy print-capture bridge and restored GetDataForAddon's Shift dispatch to completed contributions, making one press both populate and open the log while retaining the next-press close-and-clear cycle. (2026.09.14.0848)
		- Updated custom chat quest tooltips to use the cleanup-selected RQE database entry and title when Blizzard has not cached one and to replace any currently shown tooltip immediately, allowing database-backed cleanup links to open reliably on Classic/Season of Discovery. (2026.09.14.0910)
		- Routed questtip hyperlinks through the legacy ChatFrame_OnHyperlinkShow callback, with SetItemRef retained as a capability fallback, so clicking database-backed cleanup links actually invokes the custom tooltip on Classic/Season of Discovery. (2026.09.14.1025)
		- Unified Classic/Season of Discovery cleanup tooltips with Retail's QuestLinePrintCache contract, reading the cached title and exact permanent database record before client API fallbacks so removed and preserved questtip links render the full database-backed tooltip. (2026.09.14.1038)
		- Isolated Contribution cleanup behind its own rqecontribquest link and cache payload, passing the saved title and quest record into ShowCustomQuestTooltip while leaving PrintQuestlineDetails and its cache behavior unchanged on Classic/Season of Discovery. (2026.09.14.1042)
		- Added in-memory, supertracked-quest-scoped coordblock selection and refreshed visible step labels and the focus panel after a waypoint click, showing [Active] immediately without changing item, spell, or full-coordinate links in Season of Discovery. (2026.09.14.2324)
		- Kept Season of Discovery [Active] selection tied to the current supertracked quest, step, and player map; refreshed only the existing coordblock-bearing text regions so the Separate Focus Frame no longer accumulates overlapping waypoint labels. (2026.09.15.0004)
		- Cleared the previous-coordinate cache on every explicit compact-link click so clicking [Active] restores a waypoint that TomTom removed at its arrival radius, and moved only compact-link tooltips outside the Quest Helper. (2026.09.15.0004)
		- Made the closest-flight-master menu choice release [Active] and own its waypoint until another explicit compact link or map transition, preventing automated quest refreshes from replacing the manually selected destination. (2026.09.15.0004)
		- Repositioned Season of Discovery compact coordblock hover help relative to the cursor with a horizontal and upward gap, flipping to the pointer's left when screen space is tight; full-coordinate hover help remains at its original cursor anchor. (2026.09.15.0009)
		- Stored the originating supertracked quest and step alongside the manual flight-master map so a true stepIndex change in that quest releases the flight-master destination without treating an unrelated automatic supertrack switch as a reason to erase it. (2026.09.15.0012)
		- Reworked Season of Discovery compact-link tooltip positioning to open below and slightly left of the mouse, switching sides or above only when screen edges require it so entry direction no longer changes the preferred placement. (2026.09.15.0022)
		- Repositioned the Season of Discovery compact coordblock tooltip only while its hover region remains active and capped the text-clearance shift to 160 UI pixels from the pointer; this keeps a moved cursor close to its tooltip without covering adjacent waypoint labels. (2026.09.15.0038)
		- Replaced Season of Discovery compact-tooltip cursor/UI-scale positioning with a direct anchor eight pixels left and six pixels below the hovered coordblock region, with screen-edge side and vertical fallbacks; the tooltip now stays beside that link in StepsText and SeparateFocusFrame instead of drifting far down the screen. (2026.09.15.0050)
		- Extended the existing manual-waypoint protection gate to include shared coordOrder chains after [Active] and flight-master checks, and bypassed that gate only while the explicit flight-master menu choice installs its own waypoint; ordered guidance now survives Classic/Season of Discovery automatic refreshes without stealing a manual destination. (2026.09.15.0142)
		- Cleared the chain's cached target when a compact link or flight master is chosen so releasing that manual waypoint reinstalls the correct ordered point rather than relying on a stale coordinate match. (2026.09.15.0142)
		- Preferred the shared current-map coordOrder direction over the native next-waypoint text only when the API-supertracked Season of Discovery quest has an active point, so local ordered steps no longer display unrelated portal advice while route-free steps keep their former guidance. (2026.09.15.0211)
		- Kept an authored, nonempty step.directionText ahead of the native next-waypoint text when no current-map ordered point is usable, preserving Season of Discovery database travel guidance after a route ends or moves to another map. (2026.09.15.0219)
		- Discarded [Active] ownership when the selected step no longer contains a coordblock, checked that a manually chosen TomTom or Blizzard flight-master pin still exists before protecting it, and let a searched-but-supertracked quest use current-map route or hotspot directions; this prevents stale manual state or portal advice from hiding Season of Discovery local guidance. (2026.09.15.0332)
		- Flagged the next waypoint creation as the player's explicit coordblock click, allowing the clicked [Active] link to restore its own point while unrelated direct waypoint calls remain subject to the manual-selection guard. (2026.09.15.0351)
		- Kept the Season of Discovery Quest Helper direction line sourced from C_QuestLog.GetNextWaypointText alone and stopped queuing Blizzard portal transitions while an ordered current-map route or manual waypoint owns the destination. (2026.09.15.1022)

	Client_Classic/EventManager.lua
		- Mirrored the nil-safe QUEST_DETAIL NPC diagnostic for Classic/Season of Discovery so automatic quests without a target print an empty NPC entry instead of raising a Lua error. (2026.09.10.1153)
		- Mirrored unconditional PLAYER_CONTROL_GAINED periodic-check queuing for Classic/Season of Discovery so timed vehicle quest steps are reevaluated after control returns even when objective text has not changed. (2026.09.10.1153)
		- Recorded QUEST_TURNED_IN dependency completions and cleared their per-parent state on parent acceptance, removal, or turn-in, providing lifecycle-safe repeatable side-quest progression in Classic/Season of Discovery. (2026.09.11.2332)
		- Preserved a manually selected flight-master or [Active] waypoint through the hidden-tracker supertrack refresh and unrelated turn-in cleanup instead of directly resetting TomTom or Blizzard's user pin. (2026.09.15.0004)
		- Distinguished a transient same-quest row reselection from a real supertracked quest change in Season of Discovery SUPER_TRACKING_CHANGED, preserving the selected DB step and ordered waypoint through redraw, hidden-tracker handling, and deferred TomTom cleanup instead of resetting to step 1. (2026.09.15.1037)

	Client_Classic/QuestingModule.lua
		- Kept Open Sandbox available from the Classic/Season of Discovery quest context menu when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Released a selected compact coordblock when its physical QuestLogIndexButton is clicked, allowing the player's explicit quest choice to resume normal waypoint selection. (2026.09.15.0004)
		- Also released a manually selected flight-master destination on a physical quest-row button press, letting that explicit Season of Discovery quest selection place its own waypoint without weakening automatic-refresh protection. (2026.09.15.0018)
		- Marked physical quest-row reselections for a delayed nearest-route re-anchor after supertracking is restored, and preserved the prior step and clicked button when the same quest is selected; Season of Discovery ordered waypoints no longer flash to a nearby point then reset to entry 1. (2026.09.15.0332)
		- Recorded whether a physical Season of Discovery quest-row selection is a same-quest reselect and its previous step so subsequent supertracking events can distinguish a transient redraw from a genuine new quest. (2026.09.15.1022)

	Client_Classic/RQEFrame.lua
		- Routed SeparateFocusFrame coordblocks through the existing native coordinate hyperlink path while preserving their compact [x, y] display and waypoint title. (2026.09.07.2359)
		- Kept Open Sandbox available from Classic/Season of Discovery frame menus when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Identified compact first-paragraph waypoint hyperlinks separately from full coordinate links and displayed [Active] for the selected coordblock after focus-panel rebuilds in Season of Discovery. (2026.09.14.2324)
		- Cleared a prior [Active] coordblock whenever the focus panel observes a different or removed supertracked quest, including quests with no coordblock links, in Season of Discovery. (2026.09.14.2327)
		- Removed stale StepsText and Separate Focus FontString regions before redraw and measured multiline coordblock descriptions within their own step row, preventing old labels from overlapping newer steps or focus links. (2026.09.15.0004)
		- Recreated the first-paragraph compact waypoint on an [Active] re-click and anchored only coordblock tooltips outside the Quest Helper; full-coordinate, item, and spell tooltip positioning remains unchanged. (2026.09.15.0004)
		- Followed up the frame-edge compact tooltip placement by using the shared cursor-offset helper for first-paragraph coordblocks, keeping nearby links readable while leaving full-coordinate, item, and spell tooltips unchanged. (2026.09.15.0009)
		- Added hover-only pointer-follow updates for the first-paragraph SimpleHTML coordblock tooltip and removed that update when its hyperlink is left or another link type is entered, preventing the tooltip from remaining at an old mouse-entry position. (2026.09.15.0038)

	Client_Classic/WaypointManager.lua
		- Guarded automatic database-hotspot, Blizzard next-waypoint, and delayed waypoint creation while an explicit [Active] coordblock or flight-master destination owns the current map waypoint, so periodic refreshes cannot replace that manual selection. (2026.09.15.0004)
		- Blocked direct automatic CreateWaypoint calls while the shared coordOrder chain owns the supertracked step, keeping Season of Discovery Blizzard or hotspot updates from overwriting the current route point. (2026.09.15.0142)
		- Preferred matching current-map database hotspots before direction-text and no-direction waypoint fallbacks, kept a live manually selected flight master protected even in the low-level creator, and titled local hotspot arrows from their coordinates or wayText rather than unrelated portal text. (2026.09.15.0332)
		- Applied the shared manual-waypoint ownership guard in direct waypoint creation, with a one-call exception for an explicit coordblock click; automatic Season of Discovery calls cannot steal [Active] or an ordered route point. (2026.09.15.0351)
		- Used the searched-quest waypoint path only for a searched quest that is not also API-supertracked, so a tracked Season of Discovery Sandbox route or current-map hotspot retains priority while genuinely searched quests keep their existing path. (2026.09.15.0355)
		- Rechecked route and manual ownership before the Season of Discovery event waypoint path clears a pin, before its delayed TomTom replacement, and before its Blizzard fallback, preventing asynchronous event work from stealing an ordered point. (2026.09.15.1022)
		- Accepted the three-value C_QuestLog.GetNextWaypoint mapID/x/y result in the Season of Discovery portal fallback before trying its older POI/table shapes, so legitimate direction waypoints remain creatable when no current-map route or hotspot applies. (2026.09.15.1104)
		- Corrected the Season of Discovery forced-waypoint fallback's C_QuestLog.GetNextWaypoint result order to mapID/x/y, preventing the map ID from being validated as an X coordinate when Blizzard supplies direct coordinates. (2026.09.15.1109)

	Client_TBC/Core.lua
		- Mirrored the SeparateFocusFrame rich-tag wrap correction so item and spell hover regions follow names that wrap beside adjacent punctuation. (2026.09.07.2359)
		- Guarded the optional TomTom reset in the coordblock fallback so a missing TomTom addon cannot stop waypoint creation. (2026.09.07.2359)
		- Mirrored the shared Sandbox resolver in TBC Anniversary diagnostic output so printed quest data matches the active Contribution or Legacy Runtime test. (2026.09.08.1416)
		- Added CheckDBQuestCompleted support for cross-quest dependencies, accepting either ready-for-turn-in or already-flagged completion state so dependent steps remain advanced after the checked quest leaves the log. (2026.09.11.2310)
		- Added native and legacy completion-API fallbacks to CheckDBQuestCompleted so a missing compatibility wrapper cannot stop TBC Anniversary step evaluation. (2026.09.11.2318)
		- Added per-character dependency-completion storage and generic database-reference discovery so repeatable or scripted side-quest turn-ins remain satisfied for the current parent quest attempt even when Blizzard exposes no persistent completion flag. (2026.09.11.2332)
		- Queued parent-step reevaluation after recording a dependency turn-in so TBC Anniversary guidance advances immediately when the completed side quest has a different quest ID. (2026.09.11.2345)
		- Deferred throttled periodic checks for their remaining cooldown instead of discarding them, ensuring TBC Anniversary dependency turn-ins cannot lose their requested parent-step update during a quest-event burst. (2026.09.11.2348)
		- Routed contribution, Sandbox, and expansion world-quest data actions through the explicit Debug Log toggle so rerunning an action closes an open log while preserving show-only behavior for passive refresh callers. (2026.09.14.0751)
		- Started an explicit all-message Debug Log capture before TBC Anniversary contribution, completed-contribution, Sandbox, and expansion world-quest exports, allowing their output to be recorded while the frame is initially hidden instead of being discarded after a clear. (2026.09.14.0802)
		- Routed every explicit TBC Anniversary export producer through the legacy print-capture bridge and restored GetDataForAddon's Shift dispatch to completed contributions, making one press both populate and open the log while retaining the next-press close-and-clear cycle. (2026.09.14.0848)
		- Updated custom chat quest tooltips to use the cleanup-selected RQE database entry and title when Blizzard has not cached one and to replace any currently shown tooltip immediately, allowing database-backed cleanup links to open reliably on TBC Anniversary. (2026.09.14.0910)
		- Routed questtip hyperlinks through the legacy ChatFrame_OnHyperlinkShow callback, with SetItemRef retained as a capability fallback, so clicking database-backed cleanup links actually invokes the custom tooltip on TBC Anniversary. (2026.09.14.1025)
		- Unified TBC Anniversary cleanup tooltips with Retail's QuestLinePrintCache contract, reading the cached title and exact permanent database record before client API fallbacks so removed and preserved questtip links render the full database-backed tooltip. (2026.09.14.1038)
		- Isolated Contribution cleanup behind its own rqecontribquest link and cache payload, passing the saved title and quest record into ShowCustomQuestTooltip while leaving PrintQuestlineDetails and its cache behavior unchanged on TBC Anniversary. (2026.09.14.1042)
		- Added in-memory, supertracked-quest-scoped coordblock selection and refreshed visible step labels and the focus panel after a waypoint click, showing [Active] immediately without changing item, spell, or full-coordinate links in TBC Anniversary. (2026.09.14.2324)
		- Kept TBC Anniversary [Active] selection tied to the current supertracked quest, step, and player map; refreshed only existing coordblock-bearing text regions so the Separate Focus Frame no longer accumulates overlapping waypoint labels. (2026.09.15.0004)
		- Cleared the previous-coordinate cache on every explicit compact-link click so clicking [Active] restores a waypoint that TomTom removed at its arrival radius, and moved only compact-link tooltips outside the Quest Helper. (2026.09.15.0004)
		- Made the closest-flight-master menu choice release [Active] and own its waypoint until another explicit compact link or map transition, preventing automated quest refreshes from replacing the manually selected destination. (2026.09.15.0004)
		- Repositioned TBC Anniversary compact coordblock hover help relative to the cursor with a horizontal and upward gap, flipping to the pointer's left when screen space is tight; full-coordinate hover help remains at its original cursor anchor. (2026.09.15.0009)
		- Stored the originating supertracked quest and step alongside the manual flight-master map so a true stepIndex change in that quest releases the flight-master destination without treating an unrelated automatic supertrack switch as a reason to erase it. (2026.09.15.0012)
		- Reworked TBC Anniversary compact-link tooltip positioning to open below and slightly left of the mouse, switching sides or above only when screen edges require it so entry direction no longer changes the preferred placement. (2026.09.15.0022)
		- Repositioned the TBC Anniversary compact coordblock tooltip only while its hover region remains active and capped the text-clearance shift to 160 UI pixels from the pointer; this keeps a moved cursor close to its tooltip without covering adjacent waypoint labels. (2026.09.15.0038)
		- Replaced TBC Anniversary compact-tooltip cursor/UI-scale positioning with a direct anchor eight pixels left and six pixels below the hovered coordblock region, with screen-edge side and vertical fallbacks; the tooltip now stays beside that link in StepsText and SeparateFocusFrame instead of drifting far down the screen. (2026.09.15.0050)
		- Extended the existing manual-waypoint protection gate to include shared coordOrder chains after [Active] and flight-master checks, and bypassed that gate only while the explicit flight-master menu choice installs its own waypoint; ordered guidance now survives TBC Anniversary automatic refreshes without stealing a manual destination. (2026.09.15.0142)
		- Cleared the chain's cached target when a compact link or flight master is chosen so releasing that manual waypoint reinstalls the correct ordered point rather than relying on a stale coordinate match. (2026.09.15.0142)
		- Preferred the shared current-map coordOrder direction over the native next-waypoint text only when the API-supertracked TBC Anniversary quest has an active point, so local ordered steps no longer display unrelated portal advice while route-free steps keep their former guidance. (2026.09.15.0211)
		- Kept an authored, nonempty step.directionText ahead of the native next-waypoint text when no current-map ordered point is usable, preserving TBC Anniversary database travel guidance after a route ends or moves to another map. (2026.09.15.0219)
		- Discarded [Active] ownership when the selected step no longer contains a coordblock, checked that a manually chosen TomTom or Blizzard flight-master pin still exists before protecting it, and let a searched-but-supertracked quest use current-map route or hotspot directions; this prevents stale manual state or portal advice from hiding TBC Anniversary local guidance. (2026.09.15.0332)
		- Flagged the next waypoint creation as the player's explicit coordblock click, allowing the clicked [Active] link to restore its own point while unrelated direct waypoint calls remain subject to the manual-selection guard. (2026.09.15.0351)
		- Kept the TBC Anniversary Quest Helper direction line sourced from C_QuestLog.GetNextWaypointText alone and stopped queuing Blizzard portal transitions while an ordered current-map route or manual waypoint owns the destination. (2026.09.15.1022)

	Client_TBC/EventManager.lua
		- Mirrored the nil-safe QUEST_DETAIL NPC diagnostic for TBC Anniversary so automatic quests without a target print an empty NPC entry instead of raising a Lua error. (2026.09.10.1153)
		- Mirrored unconditional PLAYER_CONTROL_GAINED periodic-check queuing for TBC Anniversary so an incomplete bombing run can return Mission: Gateways Murketh and Shaadraz to its Wing Commander Brack reboarding step after control returns. (2026.09.10.1153)
		- Recorded QUEST_TURNED_IN dependency completions and cleared their per-parent state on parent acceptance, removal, or turn-in, providing lifecycle-safe repeatable side-quest progression in TBC Anniversary. (2026.09.11.2332)
		- Preserved a manually selected flight-master or [Active] waypoint through the hidden-tracker supertrack refresh and unrelated turn-in cleanup instead of directly resetting TomTom or Blizzard's user pin. (2026.09.15.0004)
		- Distinguished a transient same-quest row reselection from a real supertracked quest change in TBC Anniversary SUPER_TRACKING_CHANGED, preserving the selected DB step and ordered waypoint through redraw, hidden-tracker handling, and deferred TomTom cleanup instead of resetting to step 1. (2026.09.15.1037)

	Client_TBC/QuestingModule.lua
		- Kept Open Sandbox available from the TBC Anniversary quest context menu when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Released a selected compact coordblock when its physical QuestLogIndexButton is clicked, allowing the player's explicit quest choice to resume normal waypoint selection. (2026.09.15.0004)
		- Also released a manually selected flight-master destination on a physical quest-row button press, letting that explicit TBC Anniversary quest selection place its own waypoint without weakening automatic-refresh protection. (2026.09.15.0018)
		- Marked physical quest-row reselections for a delayed nearest-route re-anchor after supertracking is restored, and preserved the prior step and clicked button when the same quest is selected; TBC Anniversary ordered waypoints no longer flash to a nearby point then reset to entry 1. (2026.09.15.0332)
		- Recorded whether a physical TBC Anniversary quest-row selection is a same-quest reselect and its previous step so subsequent supertracking events can distinguish a transient redraw from a genuine new quest. (2026.09.15.1022)

	Client_TBC/RQEFrame.lua
		- Routed SeparateFocusFrame coordblocks through the existing native coordinate hyperlink path while preserving their compact [x, y] display and waypoint title. (2026.09.07.2359)
		- Kept Open Sandbox available from TBC Anniversary frame menus when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Identified compact first-paragraph waypoint hyperlinks separately from full coordinate links and displayed [Active] for the selected coordblock after focus-panel rebuilds in TBC Anniversary. (2026.09.14.2324)
		- Cleared a prior [Active] coordblock whenever the focus panel observes a different or removed supertracked quest, including quests with no coordblock links, in TBC Anniversary. (2026.09.14.2327)
		- Removed stale StepsText and Separate Focus FontString regions before redraw and measured multiline coordblock descriptions within their own step row, preventing old labels from overlapping newer steps or focus links. (2026.09.15.0004)
		- Recreated the first-paragraph compact waypoint on an [Active] re-click and anchored only coordblock tooltips outside the Quest Helper; full-coordinate, item, and spell tooltip positioning remains unchanged. (2026.09.15.0004)
		- Followed up the frame-edge compact tooltip placement by using the shared cursor-offset helper for first-paragraph coordblocks, keeping nearby links readable while leaving full-coordinate, item, and spell tooltips unchanged. (2026.09.15.0009)
		- Added hover-only pointer-follow updates for the first-paragraph SimpleHTML coordblock tooltip and removed that update when its hyperlink is left or another link type is entered, preventing the tooltip from remaining at an old mouse-entry position. (2026.09.15.0038)

	Client_TBC/WaypointManager.lua
		- Guarded automatic database-hotspot, Blizzard next-waypoint, and delayed waypoint creation while an explicit [Active] coordblock or flight-master destination owns the current map waypoint, so periodic refreshes cannot replace that manual selection. (2026.09.15.0004)
		- Blocked direct automatic CreateWaypoint calls while the shared coordOrder chain owns the supertracked step, keeping TBC Anniversary Blizzard or hotspot updates from overwriting the current route point. (2026.09.15.0142)
		- Preferred matching current-map database hotspots before direction-text and no-direction waypoint fallbacks, kept a live manually selected flight master protected even in the low-level creator, and titled local hotspot arrows from their coordinates or wayText rather than unrelated portal text. (2026.09.15.0332)
		- Applied the shared manual-waypoint ownership guard in direct waypoint creation, with a one-call exception for an explicit coordblock click; automatic TBC Anniversary calls cannot steal [Active] or an ordered route point. (2026.09.15.0351)
		- Used the searched-quest waypoint path only for a searched quest that is not also API-supertracked, so a tracked TBC Anniversary Sandbox route or current-map hotspot retains priority while genuinely searched quests keep their existing path. (2026.09.15.0355)
		- Rechecked route and manual ownership before the TBC Anniversary event waypoint path clears a pin, before its delayed TomTom replacement, and before its Blizzard fallback, preventing asynchronous event work from stealing an ordered point. (2026.09.15.1022)
		- Accepted the three-value C_QuestLog.GetNextWaypoint mapID/x/y result in the TBC Anniversary portal fallback before trying its older POI/table shapes, so legitimate direction waypoints remain creatable when no current-map route or hotspot applies. (2026.09.15.1104)
		- Corrected the TBC Anniversary forced-waypoint fallback's C_QuestLog.GetNextWaypoint result order to mapID/x/y, preventing the map ID from being validated as an X coordinate when Blizzard supplies direct coordinates. (2026.09.15.1109)

	Core.lua
		- Adjusted SeparateFocusFrame item/spell hover layout to keep punctuation immediately following a rich tag in its final wrap unit, so wrapped multi-word names remain aligned without changing StepsText or coordinate/coordblock waypoint overlays. (2026.09.07.2359)
		- Guarded the optional TomTom reset in the coordblock fallback so a missing TomTom addon cannot stop waypoint creation. (2026.09.07.2359)
		- Updated Print Supertracked Quest to report the same Contribution or Legacy Runtime Sandbox entry that gameplay resolves. (2026.09.08.1416)
		- Added CheckDBQuestCompleted to periodic step evaluation for cross-quest dependencies, combining ready-for-turn-in state with Blizzard's completion flag so a turned-in dependency does not regress the tracked quest to an earlier step. (2026.09.11.2310)
		- Guarded CheckDBQuestCompleted against an unavailable API wrapper and fall back to Blizzard's native completion functions, preventing Retail 12 Sandbox checks from raising a nil-call error. (2026.09.11.2318)
		- Added a per-character CheckDBQuestCompleted event latch that discovers declared dependencies in active quest data and survives reloads until the parent quest lifecycle ends, covering repeatable or scripted side quests without queryable completion history. (2026.09.11.2332)
		- Scheduled periodic parent-quest checks after a dependency latch is written, allowing quest 9472 and other cross-quest guides to advance immediately when their differently identified side quest turns in. (2026.09.11.2345)
		- Changed periodic-check throttling to reschedule the latest request after its remaining cooldown rather than dropping it, guaranteeing event-burst dependency updates reach the supertracked parent. (2026.09.11.2348)
		- Routed contribution, Sandbox, and expansion world-quest data actions through the explicit Debug Log toggle so rerunning an action closes an open log while preserving show-only behavior for passive refresh callers. (2026.09.14.0751)
		- Allowed custom chat quest tooltips to consume the exact client-applicable RQE database entry selected by Contribution cleanup, ensuring the new fallback links render database details even when the normal runtime resolver uses a narrower source order. (2026.09.14.0913)
		- Applied client-aware questtip click dispatch to the shared Core implementation actually packaged for Retail, Classic/Season of Discovery, and TBC Anniversary, retaining Retail's SetItemRef route while using ChatFrame_OnHyperlinkShow on legacy clients; also moved cleanup database records into the existing QuestLinePrintCache flow used by Retail Print Questline. (2026.09.14.1038)
		- Added a separate rqecontribquest dispatch path to the shared Core handler and optional title/data overrides to the existing tooltip renderer, giving Contribution cleanup the same tooltip presentation without modifying PrintQuestlineDetails or sharing its cache. (2026.09.14.1042)
		- Added in-memory, supertracked-quest-scoped coordblock selection and refreshed visible step labels and the focus panel after a waypoint click, showing [Active] immediately without changing item, spell, or full-coordinate links in Retail. (2026.09.14.2324)
		- Kept Retail [Active] selection tied to the current supertracked quest, step, and player map; refreshed only existing coordblock-bearing text regions so the Separate Focus Frame no longer accumulates overlapping waypoint labels. (2026.09.15.0004)
		- Cleared the previous-coordinate cache on every explicit compact-link click so clicking [Active] restores a waypoint that TomTom removed at its arrival radius, and moved only compact-link tooltips outside the Quest Helper. (2026.09.15.0004)
		- Made the closest-flight-master menu choice release [Active] and own its waypoint until another explicit compact link or map transition, preventing automated quest refreshes from replacing the manually selected destination. (2026.09.15.0004)
		- Repositioned Retail compact coordblock hover help relative to the cursor with a horizontal and upward gap, flipping to the pointer's left when screen space is tight; full-coordinate hover help remains at its original cursor anchor. (2026.09.15.0009)
		- Stored the originating supertracked quest and step alongside the manual flight-master map so a true stepIndex change in that quest releases the flight-master destination without treating an unrelated automatic supertrack switch as a reason to erase it. (2026.09.15.0012)
		- Reworked Retail compact-link tooltip positioning to open below and slightly left of the mouse, switching sides or above only when screen edges require it so entry direction no longer changes the preferred placement. (2026.09.15.0022)
		- Repositioned the Retail compact coordblock tooltip only while its hover region remains active and capped the text-clearance shift to 160 UI pixels from the pointer; this keeps a moved cursor close to its tooltip without covering adjacent waypoint labels. (2026.09.15.0038)
		- Replaced Retail compact-tooltip cursor/UI-scale positioning with a direct anchor eight pixels left and six pixels below the hovered coordblock region, with screen-edge side and vertical fallbacks; the tooltip now stays beside that link in StepsText and SeparateFocusFrame instead of drifting far down the screen. (2026.09.15.0050)
		- Extended the existing manual-waypoint protection gate to include shared coordOrder chains after [Active] and flight-master checks, and bypassed that gate only while the explicit flight-master menu choice installs its own waypoint; ordered guidance now survives Retail automatic refreshes without stealing a manual destination. (2026.09.15.0142)
		- Cleared the chain's cached target when a compact link or flight master is chosen so releasing that manual waypoint reinstalls the correct ordered point rather than relying on a stale coordinate match. (2026.09.15.0142)
		- Preferred the shared current-map coordOrder direction over Blizzard's next-waypoint text only when the Retail API-supertracked quest has an active ordered point, so quest 93709 can show its Dornogal route instead of the Stormwind portal suggestion while route-free steps keep their former guidance. (2026.09.15.0211)
		- Kept an authored, nonempty step.directionText ahead of Blizzard's next-waypoint text when no current-map ordered point is usable, preserving Retail database travel guidance after a route ends or moves to another map. (2026.09.15.0219)
		- Discarded [Active] ownership when the selected step no longer contains a coordblock, checked that a manually chosen TomTom or Blizzard flight-master pin still exists before protecting it, and let a searched-but-supertracked quest use current-map route or hotspot directions; this prevents stale manual state or portal advice from hiding Retail local guidance. (2026.09.15.0332)
		- Flagged the next waypoint creation as the player's explicit coordblock click, allowing the clicked [Active] link to restore its own point while unrelated direct waypoint calls remain subject to the manual-selection guard. (2026.09.15.0351)
		- Kept the Retail Quest Helper direction line sourced from C_QuestLog.GetNextWaypointText alone and stopped queuing Blizzard portal transitions while an ordered current-map route or manual waypoint owns the destination. (2026.09.15.1022)

	DatabaseMain.lua
		- Restricted Retail quest-data selection to Retail-era database sections, excluding Wrath Anniversary, Burning Crusade Anniversary, and Season of Discovery fallbacks whose shared quest IDs can use different map IDs and coordinates. (2026.09.08.0024)
		- Routed quest lookup through the shared Contribution/Legacy Sandbox resolver, so an explicitly enabled Legacy Runtime test overrides the same quest safely while normal Contribution Sandbox priority and database fallback remain unchanged. (2026.09.08.1416)

	DebugLog.lua
		- Guarded early print-hook calls until RQE's profile database is available, preventing reload-time nil-profile errors from messages emitted during addon startup. (2026.09.08.1416)
		- Added a dedicated Debug Log visibility toggle used by explicit player actions, and raised the close button above the draggable header with an explicit legacy-compatible left-click registration so its X reliably closes the frame on every supported client. (2026.09.14.0751)
		- Added a scoped legacy print-capture bridge that preserves normal chat output, writes synchronous export lines directly to the Debug Log, restores the original global print function after success or failure, and bypasses itself on Retail so the working Retail path remains unchanged. (2026.09.14.0848)
		- Changed only the legacy Debug Log opening path to show its EditBox before refreshing its text and scroll state, preventing Classic/Season of Discovery and TBC Anniversary from deferring the populated display until a second button press while preserving Retail's existing update order. (2026.09.14.0849)

	EventManager.lua
		- Guarded missing target names in QUEST_DETAIL database diagnostics and print the established empty NPC entry for automatically offered quests, preventing string.format from receiving nil while preserving targeted-NPC output. (2026.09.10.1153)
		- Queued periodic quest checks whenever PLAYER_CONTROL_GAINED fires with waypoint automation enabled, rather than requiring a detected objective-text change, so incomplete vehicle quests such as Mission: Gateways Murketh and Shaadraz can return to their NPC reboarding step after a bombing run ends. (2026.09.10.1153)
		- Normalized Retail QUEST_ACCEPTED's quest-log-index and quest-ID payload, recorded declared dependency turn-ins before quest removal, and cleared their state when the parent is accepted again, removed, or turned in so each parent attempt receives isolated repeatable side-quest progress. (2026.09.11.2332)
		- Corrected Retail 12.1 QUEST_ACCEPTED parsing to use its first payload as the quest ID, with optional second-payload compatibility, and guarded quest-link creation against a missing ID so automatic tracking continues without a GetQuestLink usage error. (2026.09.11.2347)
		- Preserved a manually selected flight-master or [Active] waypoint through the hidden-tracker supertrack refresh and unrelated turn-in cleanup instead of directly resetting TomTom or Blizzard's user pin. (2026.09.15.0004)
		- Distinguished a transient same-quest row reselection from a real supertracked quest change in Retail SUPER_TRACKING_CHANGED, preserving the selected DB step and ordered waypoint through redraw, hidden-tracker handling, and deferred TomTom cleanup instead of resetting to step 1. (2026.09.15.1037)

	QuestingModule.lua
		- Kept Open Sandbox available from the Retail quest context menu when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Released a selected compact coordblock when its physical QuestLogIndexButton is clicked, allowing the player's explicit quest choice to resume normal waypoint selection. (2026.09.15.0004)
		- Also released a manually selected flight-master destination on a physical quest-row button press, letting that explicit Retail quest selection place its own waypoint without weakening automatic-refresh protection. (2026.09.15.0018)
		- Marked physical quest-row reselections for a delayed nearest-route re-anchor after supertracking is restored, and preserved the prior step and clicked button when the same quest is selected; Retail ordered waypoints no longer flash to a nearby point then reset to entry 1. (2026.09.15.0332)
		- Recorded whether a physical Retail quest-row selection is a same-quest reselect and its previous step so subsequent supertracking events can distinguish a transient redraw from a genuine new quest. (2026.09.15.1022)

	RQE.toc
		- Updated version# (2026.09.07.2359)

	RQE_API.lua
		- Added cross-client quest-link and quest-level helpers that prefer Blizzard's quest-ID APIs, fall back to normalized quest-log metadata, and extract a cached level from a quest link when necessary, allowing dependent addons to report consistent quest metadata in Retail, Classic/Season of Discovery, and TBC Anniversary. (2026.09.10.1744)
		- Hardened legacy quest-link lookup by validating the quest ID embedded in every returned hyperlink and retrying with the normalized quest-log index only on Classic/Season of Discovery and TBC Anniversary, preventing older index-style behavior from linking the wrong quest. (2026.09.10.1746)
		- Added a cumulative capability-checked GetLogIndexForQuestID wrapper and guarded quest-link/quest-level metadata fallbacks against missing optional wrappers, preventing Retail cleanup from stopping on preserved quests while retaining the exhaustive legacy lookup used by Classic/Season of Discovery and TBC Anniversary. (2026.09.11.2134)
		- Made IsQuestFlaggedCompleted a cumulative capability-checked wrapper outside the historical version-selection chain so Retail 12 always initializes the API used by cross-quest completion checks. (2026.09.11.2318)
		- Routed the cumulative completion wrapper through Retail's live C_QuestLog API while retaining the captured native API on legacy clients, ensuring the initialized wrapper returns the actual Retail completion flag without risking legacy alias recursion. (2026.09.11.2322)

	RQE_Sandbox.lua
		- Sequenced Sandbox actions so Save activates its selected Contribution or Legacy mode before parsing, Clear disables the selected mode, and Clear Both disables both modes before removing their entries. (2026.09.09.0320)
		- Added a separate Legacy Runtime tab and account-wide legacyEntries store alongside the existing contribution-aware entries store, so author tests can use raw Lua comment behavior without changing Step Editor source data. (2026.09.08.1416)
		- Made Legacy Runtime parsing intentionally skip comment promotion and contribution comment metadata; pasted -- lines are ignored by Lua and the remaining active fields become the runnable test entry. (2026.09.08.1416)
		- Kept RQE.GetSandBoxDataForAddon() and RQE_Sandbox.GetAllSandboxInfo() contribution-only by exporting RQE_SandboxDB.entries and excluding legacyEntries. (2026.09.08.1416)
		- Initialized the Sandbox independently of RQE_Contribution and added explicit Contribution/Legacy ON/OFF controls; both modes default to ON on login and a save automatically re-enables its selected mode. (2026.09.08.1416)
		- Made a Contribution save select and refresh the matching Sandbox entry in the Step Editor immediately, preventing an older same-ID contribution from masking it. (2026.09.08.1416)
		- Deferred standalone initialization until PLAYER_LOGIN so the Sandbox no longer reaches DebugLog before RQE's profile database exists, while remaining independent of RQE_Contribution. (2026.09.08.1416)
		- Normalized legacy-style active step headers with fully commented bodies before Contribution comment promotion, allowing those pasted snippets to load as editable Contribution steps instead of producing an unmatched-table Lua error. (2026.09.08.1416)
		- Reset the selected Sandbox tab to Legacy Runtime whenever the editor opens, making right-click Open Sandbox and the slash command start in the raw-Lua testing view while preserving manual tab switching during the session. (2026.09.11.0858)
		- Preserved coordOrder point coordinates, arrival radii, optional wayText, and explicit entryNo values in Contribution Sandbox chat exports while leaving Legacy Runtime's direct Lua parsing untouched, so either mode can test and retain authored ordered routes. (2026.09.15.0142)
		- Corrected standalone active coordOrder { field lines to coordOrder = { before either Sandbox mode evaluates pasted Lua, while retaining commented Legacy lines and correcting promoted Contribution lines; reported the correction and included the underlying runtime error in future parsing failures so typo-driven nil-call errors no longer produce only a generic failure. (2026.09.15.0202)

	RQEDatabase.lua
		- Added additional Midnight quests to DB for Season 2. (2026.09.07.2359)
		- Added additional quests to Classic Season of Discovery. (2026.09.09.0320)
		- Added quests to Burning Crusade and temporarily removed quests from DB for TBC Anniversary until Retail Outland is closer to completion (2026.09.10.1153)
		- Added more quests to Burning Crusade (2026.09.15.0352)

	RQEFrame.lua
		- Routed SeparateFocusFrame coordblocks through the existing native coordinate hyperlink path while preserving their compact [x, y] display and waypoint title. (2026.09.07.2359)
		- Kept Open Sandbox available from Retail frame menus when RQE_Contribution is not loaded, so Legacy Runtime testing remains accessible. (2026.09.08.1416)
		- Identified compact first-paragraph waypoint hyperlinks separately from full coordinate links and displayed [Active] for the selected coordblock after focus-panel rebuilds in Retail. (2026.09.14.2324)
		- Cleared a prior [Active] coordblock whenever the focus panel observes a different or removed supertracked quest, including quests with no coordblock links, in Retail. (2026.09.14.2327)
		- Removed stale StepsText and Separate Focus FontString regions before redraw and measured multiline coordblock descriptions within their own step row, preventing old labels from overlapping newer steps or focus links. (2026.09.15.0004)
		- Recreated the first-paragraph compact waypoint on an [Active] re-click and anchored only coordblock tooltips outside the Quest Helper; full-coordinate, item, and spell tooltip positioning remains unchanged. (2026.09.15.0004)
		- Followed up the frame-edge compact tooltip placement by using the shared cursor-offset helper for first-paragraph coordblocks, keeping nearby links readable while leaving full-coordinate, item, and spell tooltips unchanged. (2026.09.15.0009)
		- Added hover-only pointer-follow updates for the first-paragraph SimpleHTML coordblock tooltip and removed that update when its hyperlink is left or another link type is entered, preventing the tooltip from remaining at an old mouse-entry position. (2026.09.15.0038)

	WaypointManager.lua
		- Guarded automatic database-hotspot, Blizzard next-waypoint, and delayed waypoint creation while an explicit [Active] coordblock or flight-master destination owns the current map waypoint, so periodic refreshes cannot replace that manual selection. (2026.09.15.0004)
		- Blocked direct automatic CreateWaypoint calls while the shared coordOrder chain owns the supertracked step, keeping Retail Blizzard or hotspot updates from overwriting the current route point. (2026.09.15.0142)
		- Preferred matching current-map database hotspots before direction-text and no-direction waypoint fallbacks, kept a live manually selected flight master protected even in the low-level creator, and titled local hotspot arrows from their coordinates or wayText rather than unrelated portal text. (2026.09.15.0332)
		- Applied the shared manual-waypoint ownership guard in direct waypoint creation, with a one-call exception for an explicit coordblock click; automatic Retail calls cannot steal [Active] or an ordered route point. (2026.09.15.0351)
		- Used the searched-quest waypoint path only for a searched quest that is not also API-supertracked, so a tracked Retail Sandbox route or current-map hotspot retains priority while genuinely searched quests keep their existing path. (2026.09.15.0355)
		- Rechecked route and manual ownership before the Retail event waypoint path clears a pin, before its delayed TomTom or Carbonite replacement, and before its Blizzard fallback, preventing asynchronous event work from stealing an ordered point. (2026.09.15.1022)
		- Accepted the three-value C_QuestLog.GetNextWaypoint mapID/x/y result in the Retail portal fallback before trying its older POI/table shapes, so legitimate direction waypoints remain creatable when no current-map route or hotspot applies. (2026.09.15.1104)
		- Corrected the Retail forced-waypoint fallback's C_QuestLog.GetNextWaypoint result order to mapID/x/y, preventing the map ID from being validated as an X coordinate when Blizzard supplies direct coordinates. (2026.09.15.1109)

	WPUtil.lua
		- Blocked centralized TomTom/Blizzard replacement and hotspot assurance while a manual coordblock or flight-master destination owns the waypoint, keeping periodic selection from stealing the player's selected arrow. (2026.09.15.0004)
		- Normalized optional per-step coordOrder points by explicit entryNo or array order, scoped visited-prefix and active-point state to the API-supertracked quest and step, and polled movement for yard-accurate visitedRadius arrivals; reaching a later point skips earlier entries without regressing, while absent or unusable routes fall back to the existing hotspot/Blizzard paths. (2026.09.15.0142)
		- Installed chain points through the shared waypoint replacement helper with TomTom auto-clearing disabled until RQE reaches the authored radius, protected that point from routine replacements, and aligned the step-distance readout with it; manual flight-master installation bypasses only the route gate and a completed chain resumes ordinary quest guidance. (2026.09.15.0142)
		- Re-ran the ordinary waypoint resolver immediately when a quest, step, or map context change leaves a previously active chain without a usable point, preventing an obsolete route arrow from remaining until another quest-log update. (2026.09.15.0148)
		- Exposed the active current-map route point as a direction string, refreshed the Quest Helper text as movement polling advances it, and probed the route before calculating the supertracked step's tracker distance; this aligns visible guidance with the ordered waypoint even before a normal quest update. (2026.09.15.0211)
		- Compared the route's TomTom UID with the current waypoint UID before suppressing a duplicate installation, and restored ordinary direction text when the chain finishes or a map/step transition makes it unusable so a stale portal or route label cannot persist. (2026.09.15.0211)
		- Treated Quest Helper visibility and the active Sandbox entry as route-context changes in the lightweight poll, ensuring a route is probed when the frame opens or a Legacy/Contribution override changes even if the supertracked quest, step, and map stayed the same. (2026.09.15.0214)
		- Restored authored step.directionText before client next-waypoint text when an ordered route completes or becomes unavailable, keeping the route-first/directionText-second priority consistent for database and either Sandbox source. (2026.09.15.0219)
		- Added a one-shot physical quest-row nearest-point re-anchor that survives transient supertrack and step resets, can move forward or back within the ordered chain, and wakes the route poll even after completion; ordinary movement remains sticky until the authored yard radius is reached. (2026.09.15.0332)
		- Selected only current-map step.coordinateHotspots before directionText in Quest Helper and fallback distance guidance, excluding continentID-only points, and released an [Active] coordblock when its link is removed from the active Sandbox or database step. (2026.09.15.0332)
		- Left a cross-map coordinateHotspot unapplied when no current-map hotspot exists but an authored or client next-waypoint direction is available, preserving the requested directionText fallback without suppressing local coordOrder priority. (2026.09.15.0351)
		- Removed synthesized coordinateHotspot and coordOrder direction strings, sourced displayed guidance and cross-map fallback decisions from C_QuestLog.GetNextWaypointText, refreshed that text on quest/step/map changes, and retained a completed same-quest route-reselect token through deferred supertracking events. (2026.09.15.1022)
		- Added a route-only Blizzard map-pin fallback when TomTom is unavailable and verified that either TomTom or Blizzard's existing pin is still live before treating an ordered point as unchanged, so reached or removed points are restored until RQE's visitedRadius advances the chain. (2026.09.15.1037)
		- Verified same-map coordinateHotspot ownership against a real installed waypoint, reused the Blizzard pin-presence check, and installed a normal Blizzard map pin when TomTom and Carbonite are absent without supertracking that pin; this prevents an empty cached hotspot from suppressing the portal fallback across all three client versions. (2026.09.15.1059)
		- Verified ordered-route Blizzard pin installation before granting route ownership, and checked a same-map TomTom hotspot's actual presence before reusing its cached target; a failed or removed pin is retried instead of falsely blocking portal guidance in Retail, Season of Discovery, and TBC Anniversary. (2026.09.15.1109)
		- Cleared the stale duplicate-coordinate and TomTom UID caches after detecting a vanished matching-map hotspot, allowing the low-level waypoint creator to reinstall that exact coordinate instead of skipping it as unchanged. (2026.09.15.1112)


12.1.0.2 (2026.09.07)

	**HIGHLIGHTS**
		- Fixed method for sorting quests in the tracker by proximity and displaying the distance to objective.
		- Fixed Retail 12.1 secret-aura and world-map protected-action errors.
		- Item and spell tooltips now appear reliably across the full name, even when quest-step text wraps onto another line in Retail, Classic/Season of Discovery, and TBC Anniversary.

	Core.lua
		- Resolved issue where debug log frame wasn't clearing data between closes. (2026.09.06.1809)
		- Added coding to display distance to quest objective in yds and fixed sort method for quests based on proximity. (2026.09.06.1809)
		- Saves stepIndex to character's DB file for quests for more accurate distance calculations. (2026.09.07.1228)
		- Routed automatic nearest-quest, saved-quest, and blacklist fallback super-tracking through Retail's map- and combat-safe tracking path. (2026.09.07.1228)
		- Removed the automatic quest-details map open/close fallback from super-tracking coordinate collection, using the non-UI waypoint query instead so boss updates cannot taint later Area POI widget tooltips. (2026.09.07.1617)
		- Rebuilt item/spell hover regions so every wrapped word has its own mouseover target while leaving the existing coordinate/coordblock waypoint overlays unchanged. (2026.09.07.1854)
		- Corrected SeparateFocusFrame wrap simulation to exclude trailing separators from line-fit decisions, preserve separators split around rich-text tags, and remeasure each complete rendered line so cumulative font kerning and rounding cannot shift later item/spell mouseover targets; StepsText behavior remains unchanged. (2026.09.07.1854)

	DebugLog.lua
		- Resolved issue where debug log frame wasn't clearing data between closes. (2026.09.06.1809)

	EventManager.lua
		- Resolved issue where debug log frame wasn't clearing data between closes. (2026.09.06.1809)
		- Stopped reading the secret UNIT_AURA update payload; aura-dependent quest checks are now safely coalesced from local quest data. (2026.09.07.1228)
		- Routed automatic event-driven super-tracking through map- and combat-safe paths, deferring any combat request until PLAYER_REGEN_ENABLED and World Map requests until the map closes so Blizzard's QuestDataProvider refresh cannot taint its protected map-pin Button:SetPassThroughButtons() setup; direct manual tracking remains unchanged. (2026.09.07.1515)
		- Stopped QUEST_WATCH_UPDATE from re-adding watched or completed quests, avoiding redundant world-quest map-pin refreshes during boss-progress updates. (2026.09.07.1617)
		- Skipped automatic QUEST_WATCH_UPDATE handling while WorldMapFrame is open, preventing boss/world-quest progress from mutating map pins or watch lists during an Area POI tooltip refresh. (2026.09.07.1617)
		- Stopped restoring saved super-tracking from AREA_POIS_UPDATED, preventing Retail's Area POI widget tooltip layout from inheriting RQE taint when a map icon is selected. (2026.09.07.1617)

	QuestingModule.lua
		- Added coding to display distance to quest objective in yds and fixed sort method for quests based on proximity.(2026.09.06.1809)
		- Removed map-frame mutation while resolving a quest-zone label, preventing protected map-pin setup from inheriting RQE taint. (2026.09.07.1228)
		- Resized the World Quests section from its final rendered row before anchoring the Bonus Quests section, preventing excess spacing between them. (2026.09.07.1515)
		- Preserved the measured World Quests section height during combat refreshes so the deferred row renderer cannot leave the Bonus Quests header below an estimated empty gap while world quests remain watched. (2026.09.07.1515)

	RQE.toc
		- Updated interface/version#. (2026.09.06.1809)

	RQEDatabase.lua
		- Added additional Midnight quests to DB for Season 2. (2026.09.06.1809)

	RQEFrame.lua
		- Added item and spell handling to the SeparateFocusFrame's native hyperlinks when a step also contains coordinate text, preserving item/spell tooltips across wrapped HTML links without changing coordinate waypoint behavior. (2026.09.07.1854)

	RQEMacro.lua
		- Retail, TBC Anniversary and Classic now use the main file instead of their own separate macro files for coding. (2026.09.06.1809)

	RQEMinimap.lua
		- Resolved issue where debug log frame wasn't clearing data between closes. (2026.09.06.1809)


12.1.0.1 (2026.09.04)

	**HIGHLIGHTS**
		- Added many fonts for use in the displays of the addon frames
		- Players can now search for a quest, in their logs, by questID, questName, objectiveText, descriptionText, or the description in the addon's quest DB
		- Addon re-write to allow handling of Retail, Classic and TBC Anniversary versions of game

	Buttons.lua
		- Updated CQButton, HQButton, ZQButton to scroll frame to the top when one of the buttons in RQEQuestFrame are pressed (2026.08.27.2204)
		- Fixed a number of mouseover errors (2026.08.27.2204)
		- Prevent RQEQuestFrame from scrolling to the top when player is mousing over frame (2026.08.30.0049)
		- Added button to show all quests (2026.09.04.2227)
		- Addon re-write to allow handling of Retail, Classic and TBC Anniversary versions of game (2026.09.04.2227)

	Core.lua
		- Fixed some colorize text issues (2026.08.27.2204)
		- Added functionality to gather quest data from Sandbox [author-mode ONLY] (2026.08.27.2204)
		- Resolved some issues with coordinates being displayed incorrectly when flying versus being on the ground (2026.08.27.2204)
		- Fixed issue with printing of questline (2026.09.01.1544)
		- Fixed sorting and display of zoneQuests (2026.09.04.2227)

	DatabaseMain.lua
		- Updated DB Controller to separate Vanilla retail zones from Season of Discovery and separate Burning Crusade retail zones with Burning Crusade anniversary (2026.08.30.0049)
		- Addon re-write to allow handling of Retail, Classic and TBC Anniversary versions of game (2026.09.04.2227)

	DebugLog.lua
		- Addon re-write to allow handling of Retail, Classic and TBC Anniversary versions of game (2026.09.04.2227)

	EventManager.lua
		- Fixed issue where quest tracking wouldn't update when transitioning between zones if autoTrackZoneQuests was enabled (2026.09.04.2227)

	QuestingModule.lua
		- Added functionality to search for quests in Quest Log by questID, questName, objectiveText, descriptionText, or the description in the DB entry (2026.08.27.2204)
		- Resolved issue where frame wasn't scrolling to the top when RQE.QuestScrollFrameToTop() function was being called (2026.08.27.2204)
		- Prevent RQEQuestFrame from scrolling to the top when player is mousing over frame (2026.08.30.0049)
		- Fixed issue where option to 'Print Questline' in quest's right-click menu was missing (2026.09.01.1544)
		- Added button to show all quests (2026.09.04.2227)

	RQE.toc/RQE-Tbc.toc/RQE-Classic.toc
		- Updated interface/version# (2026.08.27.2204)
		- Created new TOC files for TBC Anniversary and Classic editions (2026.09.04.2227)

	RQE_API.lua
		- Fixed issue where questID was being printed in place of questName when printing questline (2026.09.01.1544)
		- Updated addon's API file to work between Retail, TBC Anniversary and Classic editions of the game (2026.09.04.2227)

	RQE_Sandbox.lua
		- Added functionality to search Sandbox quests by questID [author-mode ONLY] (2026.08.27.2204)

	RQEDatabase.lua
		- Added many Classic WoW quests in the DB (2026.08.27.2204)
		- Added many Burning Crusade Anniversary WoW quests in the DB (2026.08.30.0049)
		- Added more Classic WoW Quests to the DB (2026.09.04.2227)

	RQEFrame.lua
		- Resolved issue where coordinates weren't being properly shown above the RQEFrame (2026.08.27.2204)
		- Fixed issue where option to 'Print Questline' in quest's right-click menu was missing (2026.09.01.1544)

	RQEMinimap.lua
		- Fixed a number of mouseover errors (2026.08.27.2204)
		- Addon re-write to allow handling of Retail, Classic and TBC Anniversary versions of game (2026.09.04.2227)


12.1.0.0 (2026.08.11)

	**HIGHLIGHTS**
		- Added many Classic WoW quests in the DB [I have a working separate RQE version for Classic Season of Discovery, but without the DB built up, it is not much more than a Quest Tracker in beta-development]

	Core.lua
		- Added RQE.GetCompletedDataForAddon(), RQE:ShowRQEDatabaseContributionCleanupConfirmationDialog() and RQE:ExecuteRQEDatabaseContributionCleanup() functions in order to obtain only completed quests from companion quest gathering add-on [author-mode ONLY] (2026.08.08.2253)

	QuestingModule.lua
		- Fixed nil error related to MouseIsOver in the AttachHoverHandlers local function (2026.08.12.1816)

	RQE.toc
		- Updated interface/version# (2026.08.12.1816)

	RQEDatabase.lua
		- Added many Classic WoW quests in the DB (2026.08.12.1816)


12.0.7.4 (2026.08.01)

	**HIGHLIGHTS**
		- Improved cross-version compatibility by routing quest and super-tracking calls through RQE’s API layer instead of directly calling Blizzard APIs.
		- Added nearby task-quest detection and tracking support.
		- Added frame to display task quests (such as localized quests to defeat rare mobs) and placed within the RQEQuestFrame.
		- Improved Quest Tracker section spacing and layout when different quest types are active.
		- Improved switching between the RQE Quest Tracker and Blizzard’s Objective Tracker.
		- Blizzard’s Objective Tracker now automatically displays when the RQE Quest Tracker is hidden.

	Buttons.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)

	Core.lua
		- Updated C_QuestLog.GetInfo(questLogIndex) calls to use RQE.API.GetQuestLogInfo(questLogIndex) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetQuestObjectives(questID) calls to use RQE.API.GetQuestObjectives(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetTitleForQuestID(questID) calls to use RQE.API.GetTitleForQuestID(questID)  in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsWorldQuest(questID) calls to use RQE.API.IsWorldQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsOnQuest(questID) calls to use RQE.API.IsOnQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetNumQuestLogEntries() calls to use RQE.API.GetNumQuestLogEntries() in the RQE_API instead (2026.08.01.1707)
		- Added RQE.ActiveTaskQuests to the top of file to sure task quests info are properly loaded (2026.08.01.1707)
		- Added RQE:PrintTaskQuestInfo() print quest info for a task quest (2026.08.01.1707)
		- Added RQE:GetActiveTrackedTaskQuests() function to obtain active task quests in player's area (2026.08.01.1707)
		- Added RQE:ToggleGraphicsOutlineMode() function to toggle between outline modes for the macro on certain quests in the DB (2026.08.01.1707)
		- Updated RQE:InitializeObjectiveTracker() and RQE:UpdateTrackerVisibility() to synchronize the Blizzard Objective Tracker with RQEQuestFrame visibility, including outside Mythic/Scenario mode (2026.08.01.1741)

	EventManager.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetTitleForQuestID(questID) calls to use RQE.API.GetTitleForQuestID(questID)  in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsWorldQuest(questID) calls to use RQE.API.IsWorldQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Added RQE.ActiveTaskQuests to the top of file to sure task quests info are properly loaded (2026.08.01.1707)
		- Updated PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event function so that RQE.ActiveTaskQuests[questID] is set to nil when not in blob or true when player is in blob (2026.08.01.1707)
		- Updated PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event function so that UpdateRQEQuestFrame() is called when player blob state changes (2026.08.01.1707)
		- Updated QUEST_ACCEPTED to cache task quests when fired and update the TaskQuestFrame (2026.08.01.1714)
		- Updated UNIT_QUEST_LOG_CHANGED to update the TaskQuestFrame when fired in player isn't in a quest blob (2026.08.01.1714)
		- Updated ObjectiveTrackerFrame OnShow handling to defer Blizzard Objective Tracker visibility decisions to RQE:EnforceObjectiveTrackerVisibility(), based on RQEQuestFrame visibility rather than RQEFrame visibility (2026.08.01.1741)
		- Updated RQE:ToggleFramesAndTracker() so the Blizzard Objective Tracker is shown whenever RQEQuestFrame is hidden and hidden when RQEQuestFrame is displayed (2026.08.01.1741)

	QuestingModule.lua
		- Updated C_QuestLog.GetNumQuestLogEntries() calls to use RQE.API.GetNumQuestLogEntries() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetTitleForQuestID(questID) calls to use RQE.API.GetTitleForQuestID(questID)  in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetNumQuestLogEntries() calls to use RQE.API.GetNumQuestLogEntries() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetInfo(questIndex) calls to use RQE.API.GetQuestLogInfo(questIndex) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsWorldQuest(questID) calls to use RQE.API.IsWorldQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsOnQuest(questID) calls to use RQE.API.IsOnQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetQuestObjectives(questID) calls to use RQE.API.GetQuestObjectives(questID) in the RQE_API instead (2026.08.01.1707)
		- Added RQE.TaskQuestsFrame to be placed below the RQE.WorldQuestsFrame and have its own header (2026.08.01.1714)
		- Added RQE:ClearTaskQuestElements() function to clear the 'Task Quests' section when task quests are removed (2026.08.01.1714)
		- Added UpdateRQETaskQuestFrame() to update the frame that includes task quests (2026.08.01.1707/1714)
		- Fixed height positioning for child frames within the RQEQuestFrame (2026.08.01.1729)
		- Updated RQE:EnforceObjectiveTrackerVisibility() to show the Blizzard Objective Tracker when RQEQuestFrame is hidden and hide it when RQEQuestFrame is displayed, while preserving manual Blizzard-tracker and Mythic/Scenario settings (2026.08.01.1741)

	RQE.toc
		- Updated version# (2026.08.01.1707)

	RQE_API.lua
		- Updated RQE.API.GetNumQuestLogEntries(), RQE.API.GetQuestObjectives(questID), RQE.API.IsSuperTrackingQuest(), RQE.API.GetQuestObjectives(questID), RQE.API.GetNumQuestLogEntries(), RQE.API.GetSuperTrackedQuestID(), RQE.API.GetTitleForQuestID(questID), RQE.API.GetQuestLogInfo(questLogIndex), RQE.API.IsWorldQuest(questID), RQE.API.IsOnQuest(questID) (2026.08.01.1707)

	RQE_Sandbox.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)

	RQEDatabase.lua
		- Updated many daily and weekly quests in the DB (2026.08.01.1707)

	RQEFrame.lua
		- Updated C_QuestLog.GetQuestObjectives(questID) calls to use RQE.API.GetQuestObjectives(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsWorldQuest(questID) calls to use RQE.API.IsWorldQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetTitleForQuestID(questID) calls to use RQE.API.GetTitleForQuestID(questID)  in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsOnQuest(questID) calls to use RQE.API.IsOnQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)
		- Added RQE:ToggleAutoClickAndStepControls() option to right-click menu when over frame [author-ONLY mode] (2026.08.01.1707)
		- Added RQE:ToggleStepControls() option to right-click menu when over frame [author-ONLY mode] (2026.08.01.1707)
		- Added RQE:ToggleAutoClickWaypointButton() option to right-click menu when over frame [author-ONLY mode] (2026.08.01.1707)

	RQEMacro.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)

	RQEMinimap.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)

	WaypointManager.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.GetTitleForQuestID(questID) calls to use RQE.API.GetTitleForQuestID(questID)  in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsWorldQuest(questID) calls to use RQE.API.IsWorldQuest(questID) in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsOnQuest(questID) calls to use RQE.API.IsOnQuest(questID) in the RQE_API instead (2026.08.01.1707)

	WPUtil.lua
		- Updated C_SuperTrack.GetSuperTrackedQuestID() calls to use RQE.API.GetSuperTrackedQuestID() in the RQE_API instead (2026.08.01.1707)
		- Updated C_SuperTrack.IsSuperTrackingQuest() calls to use RQE.API.IsSuperTrackingQuest() in the RQE_API instead (2026.08.01.1707)
		- Updated C_QuestLog.IsOnQuest(questID) calls to use RQE.API.IsOnQuest(questID) in the RQE_API instead (2026.08.01.1707)


12.0.7.3 (2026.07.23)

	**HIGHLIGHTS**
		- Major bug fixes and processing-efficiency improvements.
		- Added experimental previous and next step controls to the main quest guide, allowing quest steps to be previewed without interrupting automatic progression. This feature can be enabled under Configuration → Frame settings.
		- Added support for previewing quest steps by clicking their numbered step buttons, with automatic updates to quest details, macros and step-specific waypoints.
		- Improved waypoint handling during manual step previews so waypoints follow the currently displayed step while preserving automatic quest progression.
		- Added dynamically updated tooltips for the manual step navigation controls.
		- Improved the transition from manual step previews back to automatic quest progression.
		- Fixed an issue that prevented the weekly Jewelry quest "The Exhibition" in Valdrakken from advancing to the correct step.
		- Added clearer warband-wide quest completion information, including whether a quest was completed by the current character or elsewhere on the warband.
		- Improved quest tracking when progress is divided between completed objectives and temporary buff stacks or inventory items, such as gathering followers, delivering NPCs, collecting keys and opening cages.
		- Improved responsiveness and accuracy when buff or debuff stacks change, reducing delayed, skipped or incorrectly displayed quest steps.
		- Updated quest guidance for multiple Covenant campaigns, the Maw, Korthia and most Zereth Mortis quests.

	Ace3 Libraries
		- Updated LibDBIcon, LibSharedMedia (2026.07.31.1552)

	Core.lua
		- Added handling for a new RQE.ManualStepOverrideQLIB flag within RQE:StartPeriodicChecks() so that pressing the QuestLogIndexButton explicitly clears manual step preview state and restores automatic quest progression without causing a duplicate RQE:StartPeriodicChecks() call through RQE:ClearManualStepPreview(false) (2026.07.05.2208)
		- Resolved issue where RQE:STartPeriodicChecks() was not resetting its stepIndex when the QuestLogIndexButton has been pressed (2026.07.15.1644)
		- Removed an early return in the RQE:STartPeriodicChecks() function that was preventing macro check from running (2026.07.15.1644)
		- Added a TomTom waypoint reset if coordinateblock is pressed in the RQEFrame (2026.07.31.1552)
		- Added detailed warband-wide completion status information for searched quests, making it clear whether a quest was completed by the current character or elsewhere on the warband (2026.07.31.1552)
		- Enhanced RQE:CheckDBBuff() to evaluate active buff stack counts against neededAmt and added optional "N+objective" support for combining buff stacks with quest objective progress (2026.07.31.1552)
		- Enhanced RQE:CheckDBInventory() with optional "N+objective" support, allowing item counts to be combined with quest objective progress for quests involving consumable items, such as collecting keys and opening cages (2026.07.31.1552)

	EventManager.lua
		- Added RQE.ManualStepOverrideQLIB flag to allow RQE:StartPeriodicChecks() to run anytime enableStepControls is toggled and the QuestLogIndexButton is clicked (2026.07.05.2208)
		- Added helper to check if objective status changes so that the step can properly advance (2026.07.15.1644)
		- Modified UNIT_QUEST_LOG_CHANGED event function to not return prematurely before a check of correct step can be run (2026.07.15.1644)
		- Modified QUEST_WATCH_LIST_CHANGED to save the currently tracked/supertracked quest when event function runs (2026.07.15.1644)
		- Added a UNIT_SPELLCAST_SUCCEEDED handler that queues a delayed step evaluation after a successful player spellcast when the current supertracked quest step uses CheckDBBuff or CheckDBDebuff, allowing aura stack changes to update before they are checked (2026.07.31.1552)
		- Enhanced the UNIT_AURA handler to detect added, updated and removed player auras and re-evaluate buff stack requirements, including corrective checks for combined "N+objective" conditions so the RQEFrame returns to the appropriate quest step after aura counts change (2026.07.31.1552)

	QuestingModule.lua
		- Updated QuestLogIndexButton:SetScript("OnMouseDown") so that when leaving manual step preview it now sets RQE.ManualStepOverrideQLIB = true after calling RQE:ClearManualStepPreview(false), allowing RQE:StartPeriodicChecks() to treat the button press as an intentional return to automatic quest progression (2026.07.05.2208)
		- Added a reset to stepIndex when QuestLogIndexButton is pressed (2026.07.15.1644)
		- Added detailed information if a tracked quest had been completed by the warband or not (2026.07.31.1552)

	RQE.toc
		- Updated version# (2026.07.31.1552)

	RQEDatabase.lua
		- Updated Kyrian (Bastion) covenant campaign quests in DB (2026.07.04.0149)
		- Updated Night Fae (Ardenweald) covenant campaign quests in DB (2026.07.05.2208)
		- Updated Necrolord (Maldraxxus) covenant campaign quests in DB (2026.07.15.1644)
		- Updated end-game Maw, Korthia and most of Zereth Mortis campaign quests in DB (2026.07.31.1552)

	RQEFrame.lua
		- Set variables to only change certain way if enableStepControls is toggled on (2026.07.04.0149)
		- Added detailed information if a supertracked quest had been completed by the warband or not (2026.07.31.1552)

	RQEMacro.lua
		- Updated macro tooltip (non-item/spells) to have smaller print so most of the macroBody is shown (2026.07.04.0149)

	WPUtil.lua
		- Enabled RQE:StartPeriodicChecks() to be called when RQE.UnknownQuestButtonCalcNTrack() fires if enableStepControls is toggled off (2026.07.04.0149)
		- Fixed bug where sometimes RQE:GetStepCoordinates() would be called when a quest was not properly supertracked and would return an error (2026.07.04.0149)


12.0.7.2-alpha (2026-07-02)

	**HIGHLIGHTS**
		- Major bug fixes and improvements to efficiency of addon's processing
		- Added experimental manual step navigation controls (< and >) to the RQEFrame, allowing any quest step to be previewed without affecting automatic quest progression. This feature must first be enabled from the Configuration → Frame settings.
		- Added support for manually selecting quest steps by clicking the numbered step buttons within the RQEFrame, including automatic updating of quest details, macros and step-specific waypoints.
		- Waypoints created from the RQEFrame now intelligently use the currently displayed quest step, automatically updating when manually navigating between quest steps while preserving automatic quest progression.
		- Added automatic updating of manual navigation button tooltips as the displayed quest step changes.

	Buttons.lua
		- Updated coding so that stepIndex manual control must first be enabled through the addon's Configuration settings under the 'Frame Tab' (2026.07.02.2059)

	Config.lua
		- Created toggle for the stepIndex manual control to be handled in both Interface Settings and the addon's Configuration Frame (2026.07.02.2059)

	Core.lua
		- Updated coding so that stepIndex manual control must first be enabled through the addon's Configuration settings under the 'Frame Tab' (2026.07.02.2059)
		- Set local default option for the stepIndex manual control to be false as this is an experimental feature (2026.07.02.2059)

	QuestingModule.lua
		- Updated coding so that stepIndex manual control must first be enabled through the addon's Configuration settings under the 'Frame Tab' (2026.07.02.2059)

	RQE.toc
		- Updated version# (2026.07.02.2059)

	RQEFrame.lua
		- Updated coding so that stepIndex manual control must first be enabled through the addon's Configuration settings under the 'Frame Tab' (2026.07.02.2059)

	WaypointManager.lua
		- Updated coding so that stepIndex manual control must first be enabled through the addon's Configuration settings under the 'Frame Tab' (2026.07.02.2059)


12.0.7.1-alpha (2026-07-02)

	**HIGHLIGHTS**
		- Added manual step navigation controls (< and >) to the RQEFrame allowing any quest step to be previewed without affecting automatic quest progression.
		- Added support for manually selecting quest steps by clicking the numbered step buttons within the RQEFrame, including automatic updating of quest details, macros and step-specific waypoints.
		- Waypoints created from the RQEFrame now intelligently use the currently displayed quest step, automatically updating when manually navigating between quest steps while preserving automatic quest progression.
		- Added automatic updating of manual navigation button tooltips as the displayed quest step changes.

	Buttons.lua
		- Added Previous (<) and Next (>) manual step navigation buttons to the RQEFrame allowing navigation through quest steps independently of automatic quest progression (2026.07.01.1527)
		- Added dynamic tooltip generation for manual step navigation buttons displaying the destination step that will be selected when clicked (2026.07.01.1527)
		- Added RQE.Buttons.RefreshStepNavigationTooltips() helper function to automatically refresh navigation button tooltips while hovered as the displayed quest step changes (2026.07.01.1527)
		- Updated manual step navigation button positioning so that the buttons now appear in the order <, >, -/+, X (2026.07.01.1527)
		- Added automatic waypoint creation when manually navigating between quest steps using the Previous (<) and Next (>) buttons (2026.07.01.1715)

	Core.lua
		- Added manual step preview mode allowing quest steps to be viewed without affecting automatic quest progression (2026.07.02.1527)
		- Added RQE:SetDisplayedStepFromStepsList() function to update the displayed quest step, macro and SeparateFocusFrame from manual step selections (2026.07.01.1527)
		- Added RQE:ClearManualStepPreview() function to return control to automatic quest progression when appropriate (2026.07.01.1527)
		- Updated RQE:StartPeriodicChecks() to suspend automatic step evaluation while a manually selected quest step is being previewed (2026.07.01.1527)
		- Updated RQE:ClickWaypointButtonForIndex() to safely transition between manual and automatic quest progression modes while refreshing manual navigation tooltips (2026.07.01.1527)
		- Added nil guards around C_QuestLog.GetQuestObjectives() calls in quest progress/completion sound handling to prevent errors when objective data is temporarily unavailable (2026.07.01.1940)
		- Updated RQE.Timer_Stop() to stop the active timer frame tracked by RQE.TimerFrame while preserving the ScenarioChildFrame timer as a fallback (2026.07.01.1940)
		- Replaced continuous ObjectiveTrackerFrame OnUpdate visibility enforcement with hook-based visibility checks to reduce unnecessary per-frame processing (2026.07.01.1940)
		- Updated RQE:OnInitialize() and RQE:InitializeFrame() with safer function calls within (2026.07.01.2018)
		- Removed coding that attempted to enforce objective tracker and moved it instead to QuestingModule due to load order errors (2026.07.01.2018)
		- Removed calls to compare if contents in SeparateFocusFrame vs RQEFrame to determine if update should be called from within RQE:QueuePeriodicChecks() as this is already handled by RQE:StartPeriodicChecks() (2026.07.01.2036)
		- Fixed issue where RQE:StartPerdiodicChecks() kept thinking that frame was on manual mode and wouldn't advance even after pressing QuestLogIndexButton for supertracked quest (2026.07.02.0419)
		- Updates made to RQE:ClickWaypointButtonForIndex(index) to facilitate the reseting of the Index# when button press made [changes may be unnecessary] (2026.07.02.0419)
		- Disabled the RQE.ResumeAutomaticFromManualPreview early-return in RQE:StartPeriodicChecks() because it was blocking automatic progression after manual step preview and contributing to step/waypoint desync (2026.07.02.0454)
		- Updated RQE:StartPeriodicChecks() to only call RQE:ClearManualStepPreview(false) if flags fire and removed '-RQE.ResumeAutomaticFromManualPreview = false' from the RQE:ClearManualStepPreview(runChecks) function (2026.07.02.1957)

	EventManager.lua
		- Fixed issue in PLAYER_STARTED_MOVING handling where the IsFlying() result was not being used correctly, preventing the intended macro validation branch from running while moving on foot (2026.07.01.1940)
		- Fixed scoping issue in SUPER_TRACKING_CHANGED handling so the fetched super-tracked questID remains available for later fallback logic when the RQEQuestFrame is hidden (2026.07.01.1940)
		- Disabled leftover continuous Objective Tracker OnUpdate polling now that hook-based visibility enforcement is used instead (2026.07.01.1940)
		- Cleaned up placeholder event unregistration logic so RQE.UnregisterUnusedEvents() no longer performs a misleading dummy unregister call (2026.07.01.1940)
		- Updated RQE.handleAddonLoaded(...) with safer function calls within (2026.07.01.2018)
		- Moved call to Update RQEQuestFrame, within BAG_UPDATE as it was being called too earlier and utilized RQE:QueuePeriodicChecks() instead of RQE:StartPeriodicChecks() within that function call (2026.07.01.2036)
		- When PLAYER_ENTERING_WORLD event function fires the flag that will reset the index# on firing is reset prior to RestoreSuperTrackedQuestForCharacter() or RQE:QueuePeriodicChecks("PLAYER_ENTERING_WORLD", 0.1, questID) being called (2026.07.02.0419)
		- Updated UNIT_AURA buff/debuff matching to compare numeric spellIDs instead of aura names, preventing secret-string taint errors when evaluating CheckDBBuff and CheckDBDebuff conditions from quest step data (2026.07.02.0454)
		- Removed 'RQE.ResumeAutomaticFromManualPreview = true' from the PLAYER_ENTERING_WORLD event function (2026.07.02.1957)
		- Reverted change to UNIT_AURA for comparison of IDs as it appears unnecessary (2026.07.02.1957)
		- Modified QUEST_DETAIL event function to also inform if the DB entry is missing objectivesQuestText, descriptionQuestText or npc for a given quest prior to accepting (2026.07.02.1957)

	QuestingModule.lua
		- Moved calls for ObjectiveTrackerFrame OnUpdate visibility from Core to QuestingModule due to load errors (2026.07.01.2018)
		- When QuestLogIndexButton is pressed flag is reset allowing automatic quest progress to be restored from manual step (2026.07.02.0419)
		- Removed 'RQE.ResumeAutomaticFromManualPreview = true' from UpdateRQEQuestFrame() function in the click event of the QuestLogIndexButton (2026.07.02.1957)

	RQE.toc
		- Updated version# (2026.07.02.1957)

	RQEDatabase.lua
		- Fixed issue with the gossip macro being improperly used and parts missing as a result (2026.07.01.1527)
		- Added additional objective and descriptiontext to some quests in Bastion covenant (2026.07.01.1715)
		- Updates to some quests related to Dragonflight TW and Midsummer Fire Festival (2026.07.02.0419)
		- Updated/Added some Maw quests to the DB (2026.07.02.0454)
		- Updated some of the Bastion covenant quests in Ardenweald (2026.07.02.1957)

	RQEFrame.lua
		- Added support for manually selecting quest steps by clicking the numbered step buttons displayed beside each quest step within the RQEFrame (2026.07.01.1527)
		- Added stepIndex tracking to waypoint buttons to improve synchronization between manual step selection and automatic quest progression (2026.07.01.1527)

	WaypointManager.lua
		- Updated waypoint creation logic so that manual quest step previews create waypoints using the currently displayed quest step while preserving existing automatic waypoint behavior (2026.07.01.1527)
		- Cleaned up some debug language (2026.07.01.2018)
		- Updated RQE:CreateUnknownQuestWaypointNoDirectionText() to prioritize DB coordinates for the current displayed stepIndex, using Blizzard waypoint data only as fallback, so created waypoints now match the intended quest step guidance (2026.07.02.0454)

	WPUtil.lua
		- Disabled the RQE:StartPeriodicChecks() call when the W button click is processing hoveringOnRQEFrameAndButton, preventing manual step preview from being overwritten by automatic progression before the waypoint is generated and allowing the selected displayed stepIndex to produce the correct DB waypoint (2026.07.02.0454)


12.0.7.0 (2026.06.30)

	**HIGHLIGHTS**
		- Ready for Patch 12.0.7
		- Added some checks and fixes so that the RQEFrame (supertracked) and SeparateFocusFrame (step-specific frame) updates/populates properly rather than remaining empty
		- Resolved issue where Quest Watch wasn't updating when a quest would be tracked/untracked using the map
		- Added additional functionality for truncated clickable coord blocks within the supertracked RQEFrame
		- Increased size of SeparateFocusFrame and the tooltip for truncated clickable coordinates now appears in yellow and the x, y coordinates are included in the tooltip
		- Fixed issue when supertracking wouldn't be restored when making transitions to maps from one indoor location to another
		- Fixed issue where world quests weren't registering upon completion
		- Fixed issue where quest/map details wouldn't open when clicking on the supertracked frame
		- Fixed several issues affecting clickable coords, coordblocks, items and spells within the RQEFrame steps

	Core.lua
		- Added some checks and fixes so that the SeparateFocusFrame properly updates/populates rather than remaining empty (2026.06.18.2249)
		- Added some checks and fixes so that the RQEFrame updates properly when SeparateFocusFrame has data (2026.06.21.0326)
		- Updated old debug code to use debugLog instead of standard (2026.06.21.2305)
		- Added coordblock functionality that allows a more truncated display of clickable waypoints in the RQEFrame steps and SeparateFocusFrame (2026.06.23.0139)
		- Modified the tooltip for coordblock display to include the x, y coords and display it as yellow in color (2026.06.23.0215)
		- Modified some debug prints to inform if DB entry for supertracked quest uses legacy single coordinates or coordinateHotspots (2026.06.23.0432)
		- Added RQE.PrintCoordsForQuestStep() function to print locations array and coordinateHotspots for a given quest step if they use the legacy single coordinate system [author-mode ONLY] (2026.06.24.0117)
		- Cleaned up old debug language and resolved issue where incorrect stepIndex was used when calling RQE.PrintCoordsForQuestStep() function [author-mode ONLY] (2026.06.24.1816)
		- Resolved issue where coordblock wasn't clickable unless it was at the start of a new line (2026.06.25.1914)
		- Added coding to create a pop-up for entering questID/stepIndex to read existing coord block and add the current player's continent coords [author-mode ONLY] (2026.06.27.0134)
		- Fixed issue where gossip information wouldn't display in instances because NPC information is secret in these circumstances [author-mode ONLY] (2026.06.28.2121)
		- Added function to display coordinate information as it relates to the DB as well as zone waypoints through TomTom [author-mode ONLY] (2026.06.28.2121)
		- Removed old code from RQE:RestoreSuperTrackedQuestForCharacter() function (2026.06.30.2030)
		- Fixed issue where the "*" button for the SeparateFocusWaypoints wasn't appearing on reload (2026.06.30.2030)
		- Fixed issue in RQE.RenderTextWithItemsSteps() function where clickable coords weren't functional or correctly displayed in StepsText (2026.06.30.2030)

	EventManager.lua
		- Added calls for RQE:CheckSeparateFocusHasTextButRQEFrameMissingQuest() function to update the RQEFrame (2026.06.21.0326)
		- Resolved issue where RQEQuestFrame wasn't updating when a quest would be tracked/untracked using the map (2026.06.23.0139)
		- Added checks of RQEFrame and SeparateFocusFrame between 1-2 seconds after combat ends to ensure that these frames populate correctly (2026.06.23.0432)
		- Added call to RQE.PrintCoordsForQuestStep() function when QUEST_DETAIL event function fires so that the location array can be printed out on interaction with quest giver [author-mode ONLY] (2026.06.24.0117)
		- Re-enabled the UNIT_MODEL_CHANGED and added UPDATE_OVERRIDE_ACTIONBAR event functions to call RQE:StartPeriodicChecks() if the player's current stepIndex contains a CheckDBBuff or CheckDBDebuff check (2026.06.25.0244)
		- Minor fixes to debug print to reflect correct event function for the messages (2026.06.25.0244)
		- Fixed issue when supertracking wouldn't be restored when ZONE_CHANGED_INDOORS or AREA_POIS_UPDATED fire (2026.06.28.2121)
		- Fixed issue where world quests weren't registering upon completion when QUEST_REMOVED or QUEST_WATCH_LIST_CHANGED fire (2026.06.28.2121)
		- Reduced time that it takes to call RQE:RestoreSuperTrackedQuestForCharacter() function when PLAYER_ENTERING_WORLD fires (such as login/reload) in updating RQEFrame with most recent supertracked quest (2026.06.30.2030)

	RQE.toc
		- Updated interface & version# (2026.06.30.2030)

	RQEDatabase.lua
		- Updated raid marker macro for 12.0.7 change that adding a "~" to the existing "/tm ##" before the number creates a check to see if a raid marker exists on the target, but will not have a check for quest turn in or /tm 6 (2026.06.18.2249)
		- Updated Maw Intro, Bastion leveling campaign quests in DB (2026.06.18.2249)
		- Updated Maldraxxus and Ardenweald leveling campaign quests in DB (2026.06.21.0326)
		- Updated Revendreth leveling campaign quests in DB (2026.06.21.2305)
		- Updated early end-game Maw/Torghast quests in DB for Shadowlands expansion (2026.06.23.0215)
		- Updated some quests with Venthyr transport network in the DB (2026.06.23.0432)
		- Added initial quest information for some Midsummer Festival quests to the DB (2026.06.24.0117)
		- Switched legacy 'coordinates' to instead use coordinateHotspots (2026.06.24.1558)
		- Updated Venthyr covenant campaign quests in DB (2026.06.27.0134)
		- Updated many early covenant camapaign quests in DB for Bastion and Maldraxxus (2026.06.27.0134)
		- Updated additional Maw/Ve'nari quests in DB (2026.06.28.2121)
		- Cleaned up DB so that correct icon will show up for gossip quests (2026.06.30.2030)
		- Updated additional quests in the Bastion covenant campaign (2026.06.30.2030)

	RQEFrame.lua
		- Updated the SeparateFocusFrame size from 375, 100 to 380, 125 to make it taller and slightly wider to easily allow three coordblocks to be displayed per line (2026.06.23.0215)
		- Added RQE.CurrentDisplayedStepIndex variable to save the stepIndex tied to the current step as shown in SeparateFocusFrame for purpose of the RQE.PrintCoordsForQuestStep() function (2026.06.24.1816)
		- Minor clean-up of coding (2026.06.25.0244)
		- Added menu option for displaying coord information based on a questID/stepIndex that the player can enter [author-mode ONLY] (2026.06.27.0134)
		- Added function to display gossip information with dropdown menu in RQEFrame [author-mode ONLY] (2026.06.28.2121)
		- Added function call to display coordinate information as it relates to the DB as well as zone waypoints through TomTom [author-mode ONLY] (2026.06.28.2121)
		- Fixed issue where quest/map detail wouldn't appear if supertracked frame was displaying quest detail even though you weren't tracking something (2026.06.28.2121)
		- Fixed issue where coordblock, line breaks, items and spells weren't being displayed in tooltip or clickable in StepsText (2026.06.30.2030)

	RQEMacro.lua
		- Added RQE.ForceCheckCurrentMacroContents() function to force check/update of macro contents [author-mode ONLY] (2026.06.30.2030)

	WaypointManager.lua
		- Updated old debug code to use debugLog instead of standard (2026.06.21.2305)
		- Resolved issue where coordinates would be created at 0, 0 when no waypoint was present in the DB or Blizzard waypoint (2026.06.24.0117)

	WPUtil.lua
		- Resolved issue where coordinates would be created at 0, 0 when no waypoint was present in the DB or Blizzard waypoint (2026.06.24.0117)


12.0.5.1 (2026.06.15)

	**HIGHLIGHTS**
		- Added missing Kalimdor pet battle quests to the DB
		- Fixed issue where zone changes were not properly calling for an update to the current supertracked quest's step
		- Performance fix while in raid group to no longer check quest status of other members
		- Added The War of Light and Shadow to quest DB
		- Added Harandar side quests to DB
		- Updated alliance/neutral Cataclysm quests excluding Mount Hyjal, Vash'jir, Deepholm, Uldum and Twilight Highlands
		- Added support for manually supertracking DB-defined bonus/task quests directly from the RQEQuestFrame via the new "BQ" button
		- DB-defined bonus/task quests now populate the RQEFrame with quest steps, waypoint controls, macros, and Separate Focus Frame information when manually supertracked
		- Added visual highlighting for manually supertracked bonus/task quests within the RQEQuestFrame
		- Fixed issue where the Separate Focus Frame could clear itself and fail to refresh when progressing between quest steps
		- Improved zone detection for cave and interior locations, allowing quest steps to update correctly in areas where the map or minimap zone name does not change
		- Updated WoD campaign and side-leveling quests for alliance/neutral

	Core.lua
		- Fixed issue where zone changes were not properly calling for an update to the current quest's stepIndex (2026.05.17.1622)
		- Added function to obtain gossip information [author-mode ONLY] (2026.06.06.2241)
		- Updated frame clearing validation to prevent DB-defined bonus/task quests from being removed while supertracked (2026.06.11.1530)
		- Resolved issue where SeparateFocusFrame was being cleared between steps and not updating properly (2026.06.15.0005)
		- Updated CheckDBZoneChange to now also read the real zone text depicted in GetRealZoneText() API. This is often used for things like caves while the mapID, zoneName or minimap zoneName don't change (2026.06.15.0005)

	DebugLog.lua
		- Resolved issue where data wasn't properly printing to the log frame while inside garrison [author-mode ONLY] (2026.06.06.2241)

	EventManager.lua
		- Fixed issue where zone changes were not properly calling for an update to the current quest's stepIndex (2026.05.17.1622)
		- Added update to stepIndex when GOSSIP_CLOSED event function fires allowing transition between old/new zones after speaking with Zidormi (2026.06.06.0216)
		- When QUEST_DETAIL fires it will display if the given quest uses location or locations array in the existing DB entry [author-mode ONLY] (2026.06.10.2218)
		- Updated SUPER_TRACKING_CHANGED event function handling to preserve RQEFrame data when switching to manually tracked DB-defined bonus/task quests (2026.06.11.1530)
		- Updated REAGENT_BAG_UPDATE, UNIT_INVENTORY_CHANGED, MINIMAP_UPDATE_ZOOM, ZONE_CHANGED event functions so that if CheckDBZoneChange is listed in the DB entry for a quest it will now also read real zone text which is an often 'hidden' value as it doesn't appear on worldmap or minimap name (2026.06.15.0005)

	QuestingModule.lua
		- Performance update to no longer check quest status of other party/raid members while in raid (2026.05.17.1622)
		- Added helper function to populate the RQEFrame with DB-defined bonus/task quest information when manually supertracked (2026.06.11.1530)
		- Added "BQ" supertrack buttons for bonus/task quests displayed within the RQEQuestFrame, allowing DB-defined bonus/task quests to be manually supertracked (2026.06.11.1530)
		- Added support for manually supertracked bonus/task quests to automatically populate the RQEFrame, Separate Focus Frame, waypoint controls, and macro information from the quest database (2026.06.11.1530)
		- Updated bonus quest UI layout and anchoring to align BQ buttons, quest titles, and objective text consistently with tracked quest entries (2026.06.11.1530)
		- Added visual indication for manually supertracked bonus/task quests by highlighting the active BQ button within the RQEQuestFrame (2026.06.11.1530)

	RQE.toc
		- Updated version# (2026.06.15.2250)

	RQEDatabase.lua
		- Added missing Kalimdor pet battle quests to the DB (2026.05.02.0047)
		- Updated Tanaris and Un'Goro Crater alliance/neutral quests in DB (2026.05.17.1622)
		- Updated Horde cataclysm profession quests in DB (2026.05.25.1424)
		- Added The War of Light and Shadow to quest DB (2026.05.29.2255)
		- Added Harandar side quests to DB (2026.06.02.0043)
		- Added most of Zul'Aman and Voidstorm side quests to DB (2026.06.02.0043)
		- Updated Thousand Needles quests (alliance/neutral) within DB (2026.06.05.2137)
		- Updated Tanaan Jungle and early Shadowmoon Valley quests within DB (2026.06.06.0216)
		- Added Shadowmoon Valley (WoD) main storyline leveling quests to DB (2026.06.06.2241)
		- Added Talador main storyline alliance/neutral leveling quests to DB (2026.06.10.2218)
		- Added Spires of Arak main storyline alliance/neutral leveling quests to DB (2026.06.12.1833)
		- Added Gorgrond main storyline alliance/neutral leveling quests to DB (2026.06.15.0005)
		- Added Nagrand main storyline alliance/neutral to DB (2026.06.15.1711)
		- Updated some Maw Intro/Bastion campaign leveling quests to DB (2026.06.15.2250)

	RQEFrame.lua
		- Performance update to no longer check quest status of other party/raid members while in raid (2026.05.17.1622)
		- Updated supertracked quest validation to allow DB-defined bonus/task quests with objective data to populate the Separate Focus Frame (2026.06.11.1530)

12.0.5.0 (2026.04.30)

	**HIGHLIGHTS**
		- Resolved issue where addon was calling for values that are secret inside of instances and scenarios
		- Updated libraries
		- Resolved issue where coordinate block was not being displayed in the correct location when mousing over the "W" Button

	Libraries
		- Updated interface to work in 12.0.5 (2026.04.30.1500)

	Buttons.lua
		- Resolved issue where coordinate block was not being displayed in the correct location when mousing over the "W" Button (2026.04.30.1500)

	DebugLog.lua
		- Fixed scenario/instance issue (2026.04.17.1407)

	QuestingModule.lua
		- Fixed issue where RQE supertracked frame wasn't properly updating when the button is pressed to supertrack a quest (2026.04.17.1407)

	RQE.toc
		- Updated interface and version# (2026.04.30.1500)

	RQEDatabase.lua
		- Added additional Midnight quests to the DB (2026.04.30.1500)


12.0.1.2 (2026.04.13)

	**HIGHLIGHTS**
		- Fixed issue where AH was attempting to purchase an item, for an objective in the DB, that wasn't a whole number
		- Refactored displayed quest ID handling so code no longer derives quest IDs via tonumber(RQE.QuestIDText:GetText():match("%d+")). Quest IDs are now stored in RQE.DisplayedQuestID when the frame is populated and read back from that stored value. This separates display text from internal state, improves consistency, and helps prevent taint/secret-number issues caused by parsing quest IDs back out of UI elements
		- Improved quest ID handling by storing and normalizing the displayed quest ID internally instead of re-parsing it from UI text, which improves consistency and helps prevent quest-tracking taint issues
		- Refined periodic quest-check scheduling so repeated event-driven updates are queued more cleanly instead of stacking redundant delayed checks, helping reduce unnecessary CPU usage
		- Fixed issue with frame text for supertracked quests being displayed with overlapping steps
		- Fixed issue with AH purchasing being made via macro where it would incorrectly try to buy an invalid amount

	Buttons.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)

	Core.lua
		- Fixed issue where AH was attempting to purchase an item, for an objective in the DB, that wasn't a whole number (2026.03.24.2201)
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)
		- Added NormalizeQuestID helper for safe quest ID normalization from numeric or string inputs used by frame and tracking logic (2026.03.26.1220)
		- Replaced inline tonumber(questID) coercion with NormalizeQuestID(questID) in UpdateFrame quest resolution logic for safer and more consistent fallback handling (2026.03.26.1220)
		- Changed QuestIDText update flow to store the normalized displayed quest ID in RQE.DisplayedQuestID before updating the frame text, reinforcing display-only use of QuestIDText (2026.03.26.1220)
		- Added QueuePeriodicChecks helper to centralize delayed StartPeriodicChecks scheduling, reduce duplicate timer creation, and provide a safer event-driven path for periodic quest validation (2026.03.26.1325)
		- Fixed issue when SeparateFocusFrame text displaying multiple steps on top of each other (2026.04.13.0248)
		- Fixed issue where AH item counts were incorrectly displaying as values less than 1 (2026.04.13.0248)

	EventManager.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)
		- Replaced selected direct delayed StartPeriodicChecks calls with QueuePeriodicChecks in event handling so periodic quest validation is scheduled through a centralized queue path rather than repeated standalone timers (2026.03.26.1325)
		- Updated PLAYER_CONTROL_GAINED, PLAYER_ENTERING_WORLD, INSTANCE_INFO_UPDATE, QUEST_WATCH_LIST_CHANGED event functions to use the RQE:QueuePeriodicChecks instead of automatically going to RQE:StartPeriodicChecks() (2026.04.13.0248)
		- Improved performance on the firing of the QUEST_WATCH_UPDATE to check if steps should advance based on a change to the status of the objective API (2026.04.13.0248)
		- Updated usage of mapIDs to be based off the RQE.DisplayedQuestID variable when SUPER_TRACKING_CHANGED and ZONE_CHANGED event functions fire (2026.04.13.0248)

	QuestingModule.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)

	RQE.toc
		- Updated version# (2026.03.24.2201)

	RQEDatabase.lua
		- Updated many quests in the DB that had incorrect neededAmts for objective completion (2026.03.24.2201)
		- Updated the coordinates of many quests that were currently listed in the Midnight expansion section of the DB as well as coordinate instruction to leave "The Den" in Harondar (2026.03.26.1220)
		- Updated many quest in the Cataclysm, Mists of Pandaria, Shadowlands, Dragonflight, The War Within and Midnight expansions (2026.04.13.0248)

	RQEFrame.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)
		- Fixed issue when SeparateFocusFrame text displaying multiple steps on top of each other (2026.04.13.0248)

	WaypointManager.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)
		- Fixed issue where WQ that player would travel over would override the waypoint of an already supertracked quest (2026.04.13.0248)

	WPUtil.lua
		- Changed displayed quest ID handling from QuestIDText parsing to stored state (RQE.DisplayedQuestID) to reduce taint risk and prevent UI text from being used as a data source (2026.03.26.1220)


12.0.1.1 (2026.03.19)

	**HIGHLIGHTS**
		- Added/updated remainder of the leveling campaign quests into the DB for the Midnight expansion

	DebugLog.lua
		- Reverted changes made to debug log coding and added fail safes to not run when in an instance scenario as this resulted in errors (2026.03.19.0425)

	RQE.toc
		- Updated version# (2026.03.19.0425)

	RQEDatabase.lua
		- Updated Voidstorm leveling campaign quests in the DB (2026.03.19.0425)


12.0.1.0 (2026.03.15)

	**HIGHLIGHTS**
		- Searched quests [not in the player log to track] give NPC name and name of map that they are in to aid guidance to pick up those searched quests
		- Players can now get the right-click dropdown menu, when the RQEFrame ["supertrack" frame] is displaying a searched quest - allowing players to get the wowhead and warcraft wiki links for searched quest
		- When RQEFrame is displaying a searched quest, this ID is saved between sessions so that the searched quest will be displayed on next reload/login
		- Finished most DB quests for Outland/TBC for alliance/scryer
		- Fixed issue with RQEFrame SeparateFocusFrame and StepsText displaying color codes instead of the colored text in the RQEFrame
		- If world map is open already when player hovers over the Waypoint "W" Button in the supertrack frame, world map should now stay open
		- Updated PLAYER_REGEN_ENABLED to check if current step of supertracked quest uses inventory check and, if so, will run check of step player should be on shortly after combat ends
		- Added initial quests data for Midnight's leveling campaign quests in the DB
		- Added initial side quests for Eversong Woods into the DB
		- Adding coding to prevent the addon from creating a waypoint if the RQEFrame [supertrack frame] is closed
		- Added Eversong Woods, Zul'Aman and Harandar campaign quests to DB

	Ace3
		- Updated HBD TOC to 12.0 as not having this updated was preventing priorityBias, in coordinateHotspots, from working properly (2026.02.01.2334)
		- Updated LibDBIcon (2026.02.22.0318)

	Buttons.lua
		- Moved code that sets RQE.searchedQuestID to nil from RQE.Buttons.ClearButtonPressed() to RQE.Buttons.CreateClearButton(RQEFrame) as we only want nil if the button is actually pressed (2026.02.01.2334)
		- Updated coding to give raid warning [author-mode ONLY] when coords are accurate between DB and Blizz waypoints (2026.02.11.2106)
		- Fixed taint caused by WorldMapFrame:Hide during combat (2026.02.15.1834)
		- Added RQE:LegacyCoordsDetected() and RQE:NoLegacyCoordsDetected() functions to provide raid warning if legacy coordinates are used in a specific quest DB entry or coordinateHotspots [author-mode ONLY] (2026.02.16.2344)
		- Updated calls to check/compare quest info to see if specific DB entry is incomplete or incorrect [author-mode ONLY] (2026.02.17.0436)
		- When hovering over the "W" or "Waypoint" button in the RQEFrame the world map will more reliably stay open if it was open already (2026.02.19.0055)

	Config.lua
		- Removed duplicate coding for GossipOptions checkbox in configuration settings (2026.02.06.0327)

	Core.lua
		- Added code that gives NPC information and location for a searched quest that is in the DB (2026.01.31.0327)
		- Updated RQE:SaveSuperTrackedQuestToCharacter() and RQE:RestoreSuperTrackedQuestForCharacter() to work with searched quests (2026.02.01.2334)
		- When a quest is searched ["S" Button in the RQEFrame] and player presses "Track" the addon will save the "tracked" quest as a supertracked quest for restoration in following session (2026.02.01.2334)
		- Removed coding that was clearing debugLoggingCheckbox [author-mode ONLY, not applicable for users] (2026.02.06.0327)
		- Modified debugMode requirements for some of the debug print outs (2026.02.11.2106)
		- Added more colors to the global list (2026.02.15.1834)
		- Added RQE:CheckCoordHotspotsInSteps() function that checks to see if a given quest uses legacy 'coordinates' versus the newer 'coordinateHotspots' that include multizone and continentID in the coordinates (2026.02.16.2344)
		- Updated design of calls to check/compare quest info to see if specific DB entry is incomplete or incorrect [author-mode ONLY] (2026.02.17.0436)
		- Added flag for map closure within the RQE.ExtractAndSaveQuestCoordinates() function call (2026.02.19.0055)
		- Added requirement that the RQEFrame be displayed for coord information would be printed [author-mode ONLY] (2026.03.06.0217)
		- Added coding to obtain WQ information for Midnight that are currently active [author-mode ONLY] (2026.03.07.0223)

	DebugLog.lua
		- Fixed taint issue caused with debug log sometimes firing improperly while inside a scenario/instance (2026.03.15.2231)

	EventManager.lua
		- Fixed QUEST_ACCEPTED event function to update the frame and macro only if the searched quest was the quest picked up (2026.02.01.2334)
		- Removed coding that sets RQE.searchedQuestID to nil after the QUEST_COMPLETE and QUEST_AUTO_COMPLETE event functions fire (2026.02.01.2334)
		- Fixed SUPER_TRACKING_CHANGED event function that was updating new supertrack, when nothing being tracked, even when option was not selected by player in configuration settings (2026.02.06.0327)
		- Commented out coding in SUPER_TRACKING_CHANGED that was clearing the SeparateFocusFrame and causing possible issues (2026.02.06.0327)
		- Updated some debugModes for certain debug messages being displayed (2026.02.07.2233)
		- Updated QUEST_ACCEPTED to run the RQE:CheckCoordHotspotsInSteps() function to check if the accepted quest uses legacy coordinates or coordinateHotspots and prints data [author-mode ONLY] (2026.02.16.2344)
		- Added regular checks to see if world map is open and create a flag if it is to keep map open -- this only fires if the player is hovering over the RQEFrame (2026.02.19.0055)
		- Updated PLAYER_REGEN_ENABLED to check to see if current step of supertracked quest uses an inventory check and, if so, will run RQE:StartPeriodicChecks() shortly after combat ends (2026.02.20.0008)

	QuestingModule.lua
		- Updated some debugModes for certain debug messages being displayed (2026.02.07.2233)
		- Updated QuestLogIndexButton:SetScript to run the RQE:CheckCoordHotspotsInSteps() function to check if the supertracked quest uses legacy coordinates or coordinateHotspots and prints data [author-mode ONLY] (2026.02.16.2344)
		- Added menu option for RQE:CheckCoordHotspotsInSteps() function call to be run for specific quest that player right-clicks on [author-mode ONLY] (2026.02.17.0436)

	RQE.toc
		- Updated 'NOTES' section in TOC to provide better readability and stated what needs to be done to fix issues with Carbonite Quests and WaypointUI addons (2026.02.06.0327)
		- Updated version# (2026.02.15.0558)
		- Updated interface# (2026.03.07.0223)

	RQE_Sandbox.lua
		- Fixed issue with display of Sandbox data in the frame as the color codes were being displayed literally instead of the colored text in the RQEFrame (2026.02.13.1806)
		- Added button to clear all entries from the sandbox UI (2026.02.14.0457)
		- Updated saveBtn:SetScript to call RQE:CheckCoordHotspotsInSteps() function when button pressed (2026.02.17.0436)

	RQEDatabase.lua
		- Updated quest DB for the remainder of Netherstorm and Shadowmoon Valley alliance/scryer and intro to Netherwing quests (2026.01.31.0327)
		- Updated many Blade's Edge Mountains alliance quests in the DB (2026.02.01.2334)
		- Updated most remaining alliance/scryer quests [Outland] in the DB (2026.02.03.0437)
		- Updated Elwynn Forest and Loch Modan alliance quests in the DB (2026.02.03.0437)
		- Updated Westfall, Duskwood and Blasted Lands quests in the DB (2026.02.04.1632)
		- Updated coordinateHotspot for questID 90759 (2026.02.06.0327)
		- Updated Arathi Highlands and The Hinterlands quests (alliance) in the DB (2026.02.07.2233)
		- Updated Western Plaguelands quests (alliance/neutral) in the DB (2026.02.09.1950)
		- Updated Badlands quests (alliance/neutral) in the DB (2026.02.11.2106)
		- Updated Searing Gorge and many Burning Steppes quests (alliance/neutral) in the DB (2026.02.12.0342)
		- Updated Burning Steppes quests (alliance/neutral) in the DB (2026.02.12.1920)
		- Updated Northern Stranglethorn and Cape of Stranglethorn quests (alliance/neutral) in the DB (2026.02.14.0457)
		- Updated Swamp of Sorrows and Eastern Plaguelands quests (alliance/neutral) in the DB (2026.02.15.0558)
		- Updated some information in Wetlands and Dun Morogh (2026.02.15.1834)
		- Updated Dun Morogh quests in DB (2026.02.16.0352)
		- Updated Wetlands quests in DB (2026.02.16.2344)
		- Updated Dustwallow Marsh quests in DB (2026.02.17.2152)
		- Updated Silithus and Winterspring (alliance/neutral) quests in DB (2026.02.19.0055)
		- Updated Darkshore quests in DB (2026.02.20.0008)
		- Updated Ashenvale and Stonetalon (alliance/neutral) quests in DB (2026.02.22.0318)
		- Updated Felwood (alliance/neutral) quests in DB (2026.02.23.0337)
		- Updated Desolace and Feralas (alliance/neutral) quests in DB (2026.02.25.0249)
		- Updated Southern Barrens (alliance/neutral) quests in DB (2026.02.26.0449)
		- Added the initial information for campaign quests for Midnight to the DB, but most still need to be finalized (2026.03.06.0217)
		- Added initial information for side quests in the Eversong Woods [Midnight] to the DB (2026.03.07.0223)
		- Added additional quests to the DB in an initial, non-finalized state (2026.03.07.2251)
		- Updated most of the Eversong Woods leveling campaign quests in DB (2026.03.12.0042)
		- Updated Eversong Woods, Zul'Aman and Harandar campaign quests in DB (2026.03.15.2231)

	RQEFrame.lua
		- Updated CreateQuestTooltip() function to display objectivesQuestText and descriptionQuestText, from the DB, if available, and the quest in the RQEFrame is a searched quest (2026.02.01.2334)
		- Added ability for right-click dropdown menu to appear if the RQEFrame is displaying a searched quest to allow players to search warcraft wiki or wowhead for searched quests within the addon (2026.02.01.2334)
		- Added some extra line breaks in the tooltip for quests in the RQEFrame for better, more consistent viewing (2026.02.03.0437)
		- Updated some debugModes for certain debug messages being displayed (2026.02.07.2233)
		- Fixed issue with display of Sandbox data in the frame as the color codes were being displayed literally instead of the colored text in the RQEFrame (2026.02.13.1806)
		- Added menu option for RQE:CheckCoordHotspotsInSteps() function call to be run for specific quest that player right-clicks on [author-mode ONLY] (2026.02.17.0436)
		- Added true/false flags if player is hovering over the RQEFrame (2026.02.19.0055)

	RQEMacro.lua
		- Removed some unneeded comments in the code (2026.02.01.2334)
		- Changed debugMode from INFO to INFO+ when stating the CD is N/A for spell, within the RQE Macro Button, during combat (2026.02.03.0437)
		- Added tooltip for Set CVAR (2026.02.15.0558)

	WaypointManager.lua
		- Adding coding to prevent the addon from creating a waypoint if the RQEFrame [supertrack frame] is closed (2026.03.07.0223)

	WPUtil.lua
		- Adding coding to prevent the addon from creating a waypoint if the RQEFrame [supertrack frame] is closed (2026.03.07.0223)


12.0.0.2 (2026.01.29)

	**HIGHLIGHTS**
		- Updated remaining Storm Peaks (alliance/neutral) quests to the DB
		- Fixed patch 12.0 API issue that resulted in not being able to use the macro (RQE "Magic" Button) to purchase a quest item from a vendor
		- Added calculation helper to determine distance to coordinates for the current step of the current supertracked quest as well as the display for that distance above the coordinate block
		- Fixed code for the generation of a macro to direct player to quest giver following patch 12.0 API changes
		- Fixed issue with spell CDs so that these won't be displayed on the RQE Button if pressed during combat, but will update when combat concludes
		- Fixed issue where supertracked quest frame (RQEFrame) wasn't updating when a searched quest is accepted by the player
		- Fixed issue of supertracked quest not being restored on reload and login
		- Fixed issue where player's buffs can't be checked during combat [this applies to the occasional quest that checks the players buff to advance steps)

	Buttons.lua
		- Removed some print out information that was no longer needed (2026.01.26.0258)

	Config.lua
		- Added call to RQE:UpdateStepDistance() function within RQE options and when the coordinate checkbox gets updated (2026.01.24.2003)

	Core.lua
		- Fixed patch 12.0 API issue that resulted in not being able to use the macro (RQE "Magic" Button) to purchase a quest item from a vendor (2026.01.24.0528)
		- Added call for RQE:UpdateStepDistance() function when player is moving, at the end of RQE:StartPeriodicChecks() and the end of RQE:UpdateCoordinates() (2026.01.24.2003)

	EventManager.lua
		- Added call for RQE:UpdateStepDistance() function within PLAYER_MOUNT_DISPLAY_CHANGED, PLAYER_LOGIN, PLAYER_CONTROL_GAINED and SUPER_TRACKING_CHANGED (if a questID change occurred) event functions (2026.01.24.2003)
		- Fixed issue where searched quests hadn't been updating the RQEFrame when that quest had been accepted (2026.01.29.0021)
		- Fixed issue where supertracked quest wasn't being reapplied on login and reload (2026.01.29.0021)
		- Fixed issue to prevent CheckDBBuff from running a check of UNIT_AURA of player while in combat as this is secret during combat (2026.01.29.0021)

	RQE.toc
		- Updated version# (2026.01.29.1911)

	RQEDatabase.lua
		- Updated remaining Storm Peaks (alliance/natural) quests to the DB (2026.01.23.0528)
		- Updated many quests in Icecrown (alliance/neutral) in the DB (2026.01.24.0528)
		- Updated most alliance/neutral quests in DB for Hellfire Peninsula (2026.01.24.2003)
		- Updated most alliance/neutral quests in DB for Nagrand (2026.01.25.0555)
		- Updated most alliance/neutral quests in DB for Zangarmarsh (2026.01.26.0258)
		- Updated most alliance/neutral quests in DB for Terokkar Forest (2026.01.27.0338)
		- Updated many alliance/Scryer quests in DB for Shadowmoon Valley (2026.01.28.0350)
		- Updated more alliance/Scryer quests in DB for Shadowmoon Valley (2026.01.29.0021)
		- Updated several Scryer quests in DB for Netherstorm (2026.01.29.1911)

	RQEFrame.lua
		- Added code to create the string for the display of distance to coordinate block and attach it to the coordinate block (above RQEFrame) that displays current player coordinates (2026.01.24.2003)
		- Removed some print out information that was no longer needed (2026.01.26.0258)

	RQEMacro.lua
		- Updated macro coding for searched quests changing from this "/run RQE:SetMarkerIfNeeded('target', 3)" to "/tm 3" for quest giver (2026.01.25.0555)
		- Fixed issue where spell CD wasn't available for the RQE Button ("cast") when in combat, but will update the CD time after combat concludes. Item CDs are available during combat still (2026.01.27.0338)
		- Removed some old code that had been commented out (2026.01.27.0338)

	WaypointManager.lua
		- Updated debugLevel for print out within the RQE:CreateUnknownQuestWaypointWithDirectionText function to use INFO+ rather than INFO (2026.01.23.0528)

	WPUtil.lua
		- Updated RQE:GetStepCoordinates(stepIndex) to try and use stepIndex that was called when the function got called (2026.01.24.2003)
		- Added calculation helper to determine distance to coordinates for the current step of the current supertracked quest (2026.01.24.2003)
		- Updated stepDistance to show distance in tenths of yards (2026.01.28.0350)


12.0.0.1 (2026.01.21)

	**HIGHLIGHTS**
		- Removed additional coding for SetRaidTarget (placement of icon on current target) as this is a protected function

	EventManager.lua
		- Removed coding in GOSSIP_CLOSED, QUEST_ACCEPTED, QUEST_CURRENCY_LOOT_RECEIVED, QUEST_LOOT_RECEIVED, QUEST_TURNED_IN event functions that set raid marker on target since this is now protected (2026.01.21.0829)

	RQE.toc
		- Updated interface/version# (2026.01.21.0829)

	RQEDatabase.lua
		- Added initial run-through for quests related to Void Elf Demon Hunter to DB (2026.01.21.0829)


12.0.0.0 (2026.01.21)

	**HIGHLIGHTS**
		- Increased performance by fixing issue where the RQEFrame (supertracked quest) was being partially overridden/updates when a different quest is being supertracked
		- Fix for objectiveText sometimes not properly advancing or colorizing for certain event-style objectives such as Ring of Blood type quests
		- Workaround/fixed issue where marking the target via the RQE Button (Macro button) was protected
		- Removed the code that called the RQE:MarkQuestMobOnMouseover() function that was responsible for marking mouseover target as this is protected and no known work around is available, but will re-enable if this functionality becomes available again
		- Removed additional coding for SetRaidTarget (placement of icon on current target) as this is a protected function

	Core.lua
		- Updated RQE.DebugPrintPlayerContinentPosition() to print out location information in the locations array using the current player location from continentID x and y for quests in the DB (2025.12.29.0311)
		- Added timeouts to RQE:ConfirmAndBuyMerchantItem(index, quantity) and C_AuctionHouse.ConfirmCommoditiesPurchase(itemID, quantity) for confirmation popups (2026.01.07.1627)
		- Added function for reseting RQEFrame and RQEQuestFrame to default size/location for debugModes that are not 'NONE' (2026.01.08.0313)
		- Fixed issue where objectiveText wasn't colorizing green when completed following event-style quests (2026.01.15.1502)
		- Updated debug print outs with RQE:SetMarkerIfNeeded(...) and RQE.SelectMultipleGossipOptions(...) functions (2026.01.15.1502)
		- Removed RQE:MarkQuestMobOnMouseover() function code as mouseover raid targeting is now protected with patch 12.0 (2026.01.21.0108)

	DebugLog.lua
		- Updated logEntry for message to no longer be a string as % was not carrying over into the quest details popup [author-mode only] (2026.01.07.1627)

	EventManager.lua
		- Removed debug print within the UI_INFO_MESSAGE event function idx of 311 (2025.12.25.0431)
		- Added QUEST_REMOVED event function back in but limited it to only saves the tracked watch list for the player (2025.12.25.0431)
		- Added RQE:StartPerdiodicChecks to UI_INFO_MESSAGE for idx 310 which handles event type quests (2026.01.04.0350)
		- Fixed issue where the RQEFrame (supertracked quest) was being partially overridden/updates when a different quest is being supertracked (2026.01.07.1854)
		- Fixed issue where quests were not properly advancing following certain UI_INFO_MESSAGE events (2026.01.15.1502)
		- Removed coding in GOSSIP_CLOSED, QUEST_ACCEPTED, QUEST_CURRENCY_LOOT_RECEIVED, QUEST_LOOT_RECEIVED, QUEST_TURNED_IN event functions that set raid marker on target since this is now protected (2026.01.21.0829)

	QuestingModule.lua
		- Added menu option in RQEQuestFrame right-click to reset frame to default size/location [available if debugMode is set to anything other than 'NONE'] (2026.01.08.0313)
		- Fixed issue where objectiveText wasn't colorizing green when completed following event-style quests (2026.01.15.1502)

	RQE.toc
		- Updated interface/version# (2026.01.21.0108)

	RQEDatabase.lua
		- Added additional Legion quests to the DB (2025.12.25.0431)
		- Added more Legion world quests to the DB (2025.12.29.0311)
		- Added additional world quests and some Winter's Veil quests updated in the DB (2025.12.30.1725)
		- Updates to The War Within, Battle for Azeroth, and Wrath of the Lich King quests in the DB (2026.01.04.0350)
		- Updates to Borean Tundra, Dragonblight and Howling Fjord alliance quests (2026.01.07.1627)
		- Updates to Howling Fjord and Grizzly Hills alliance quests (2026.01.12.0513)
		- Updates to Grizzly Hills alliance quests and Sholazar Basin neutral quests (2026.01.13.2042)
		- Updates to Zul'Drak quests in the DB (2026.01.15.1502)
		- Changed macros for quests to apply a raid marker that doesn't violate protected code (2026.01.21.0108)
		- Added initial run-through for quests related to Void Elf Demon Hunter to DB (2026.01.21.0829)

	RQEFrame.lua
		- Added menu option in RQEFrame right-click to reset frame to default size/location [available if debugMode is set to anything other than 'NONE'] (2026.01.08.0313)



11.2.7.0 (2025.12.13)

	**HIGHLIGHTS**
		- Further improvements to performance with unnecessary frequency of waypoint updates removed
		- Removed debug msgs associated with profile from the addon
		- Fixed issue where previous supertracked quest wasn't restored to the RQEFrame on reload or login
		- Added additional Legion order hall quests and Midnight Beta quests
		- Updated some code in preparation for the 12.0 expansion to make it compatible
		- Added functionality to have class and faction in the step description to decide if it should skip for quests that may have different coord information depending on player class
		- Fixed nil errors associated with the mapID and timers as it relates to the mythic+ dungeons
		- Major improvement updates to reduce CPU load
		- Added/updated many Legion and Wrath of the Lich King quests

	Buttons.lua
		- When the "Clear" frame button is pressed in the RQEFrame, the waypoints are reset (2025.12.08.2356)

	Core.lua
		- Added some notations to RQE:ClickWaypointButtonForIndex/self:ClickWaypointButtonForIndex to denote possible/probably redundancy (2025.11.22.1449)
		- Removed macro check from the RQE:ClickWaypointButtonForIndex(index) function as this was firing too frequently and unnecessarily (2025.11.22.1449)
		- Removed redundant calls to self:ClickWaypointButtonForIndex(stepIndex) within RQE:CheckDBBuff(), RQE:CheckDBDebuff(), RQE:CheckDBZoneChange(), and RQE:CheckDBObjectiveStatus() as this was handled thru RQE:StartPeriodicChecks() already (2025.11.22.1449)
		- Updated RQE:StartPeriodicChecks() to set the RQE.OkayWaypointButtonToMove flag to true when a step advances (2025.11.22.1603)
		- Removed debug messages associated with profile that were being displayed on log in for most player (2025.11.22.1851)
		- Added delay before the supertracked quest would be restored on reload and login (2025.11.22.1851)
		- Added coding to have steps recognize player class and faction (including neutral) in the description similar to 'ALLIANCE:' and 'HORDE:' in the description (2025.12.06.2331)
		- Updated RQE:ClearSeparateFocusFrame() and RQE:ShouldClearFrame() functions to allow for the clearing of the RQEFrame when the current questID in the RQEFrame is 0 or nil or if RQE.AllFramesShouldUpdate is flagged true (2025.12.08.2356)
		- Fixed nil error associated with the OpenQuestLogToQuestDetails() function (2025.12.10.0251)

	EventManager.lua
		- Added RQE.OkayWaypointButtonToMove flag (set to false) to ADDON_LOADED event function (2025.11.22.1603)
		- Added to delay to restoration of watched quests and supertracked quest when PLAYER_LOGIN is fired (2025.11.22.1851)
		- Removed call of restoration of watched quests and supertracked quest in the ADDON_LOADED event function (2025.11.22.1851)
		- Added flags for reload/login/misc to the PLAYER_ENTERING_WORLD which should improve performance when using portals/hearthstone (2025.11.22.1851)
		- Removed some code to RemoveRaidTargets() when events fire as this is going away in patch 12.0 (2025.12.05.0359)
		- Removed situation where RQEQuestFrame (quest tracker) is not being updated in combat as this is generally a very helpful thing as you make progress, but may need to add it take with modifications if problems with lag (2025.12.06.2331)
		- Updated the PLAYER_ENTERING_WORLD event function so that RQE.AllFramesShouldUpdate flag is set to true when player reloads or logs in along with an update to the frames during these situations (2025.12.08.2356)
		- Adds a check to see if the RQEFrame should be cleared (if nothing is being tracked in the RQEFrame) upon the firing of QUEST_LOG_UPDATE or QUEST_WATCH_LIST_CHANGED - but this may be reverted if lag issues (2025.12.08.2356)
		- Updated debug print requirement to be 'INFO' instead of 'INFO+' for the printing of the args for the ITEM_COUNT_CHANGED event function (2025.12.10.0251)
		- Enabled check for macro within with the PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED and UI_INFO_MESSAGE [idx 311] event functions (2025.12.10.0251)
		- Removed RQE.HandleTimerStart(timerID) and RQE.StopTimer() calls within event handling as these are not valid (2025.12.10.0251)
		- Removed QUEST_REMOVED event function as this was acting duplicate with a number of other more reliable events (2025.12.13.0212)
		- Updated UI_INFO_MESSAGE to first check that a quest is being supertracked and for that supertracked quest to be ready for turn in before updating macro to the last step for turn in (2025.12.13.0212)
		- Updated QUEST_LOG_UPDATE to no longer call a check to clear the RQEFrame as this was running in addition to other event functions (2025.12.13.0212)
		- Added check of player configuration settings to see if a quest should be supertracked following QUEST_TURNED_IN (2025.12.13.0212)
		- Removed/commented out calls to ClearSeparateFocusFrame, UpdateFrame [RQEFrame], UpdateRQEQuestFrame and RQE:StartPeriodicChecks when QUEST_TURNED_IN event function fires (2025.12.13.0212)
		- Added a 'return' to the QUEST_FINISHED event function if nothing is being supertracked (2025.12.13.0212)

	QuestingModule.lua
		- Removed calls to save watched quests and supertrack quest when RQE:QuestType fires as this was resulting in the supertracked quest being set to nil before the restoration could happen on reload/login (2025.11.22.1851)
		- After clicking the questlogindexbutton, to supertrack a quest or world quest, the list of tracked quests and supertrack quest is saved for later restoration (2025.12.08.2356)

	QuestingModule.lua
		- Removed situation where RQEQuestFrame (quest tracker) is not being updated in combat as this is generally a very helpful thing as you make progress, but may need to add it take with modifications if problems with lag (2025.12.06.2331)

	RQE.toc
		- Updated interface/version# (2025.12.05.0359)

	RQEDatabase.lua
		- Fixed several quests in Legion DB, including qid 48280 "Visions of Another" that had a mislabeling preventing the entry from being registered properly (2025.11.20.2150)
		- Added additional Legion remix quests and profession quests to the DB (2025.11.20.2150)
		- Updates to several Legion remix quests in the quest DB (2025.11.22.1449)
		- Updated some macros, waypoints for some Legion quests in the DB (2025.11.22.1851)
		- Updated DB to include the Alliance Exile's Reach quests (2025.11.24.1931)
		- Updated DB for many Warrior and Paladin order hall quests (2025.11.24.2108)
		- Added quests for Alliance Housing (2025.12.03.0359)
		- Added additional Beta quests for Midnight expansion to the DB (2025.12.05.0359)
		- Added class order hall quests for Legion DB (2025.12.05.0359)
		- Added many Shaman and Rogue class order hall quests to the DB (2025.12.05.2223)
		- Added many Rogue, Druid and Paladin class order hall quests to the DB (2025.12.06.2331)
		- Updated some Borean Tundra quests in the DB for the Wrath of the Lich King expansion (2025.12.08.2356)
		- Updated coordinate info for a number of quests within the DB for Legion expansion quests (2025.12.10.0251)
		- Updated some Wrath of the Lich King and Legion quests in the DB (2025.12.13.0212)

	RQEFrame.lua
		- Removed RQE:ClickWaypointButtonForIndex(i) call within WaypointButton:SetScript("OnClick", function() as this was causing a loop (2025.11.22.1449)
		- Requires player to be hovering over the stepInded or "W" button in the RQEFrame for TomTom profile to reset, CoordsText to be generated or clicked reducing lag caused from frequent calls to this especially when skyriding between subzones (2025.11.22.1449)
		- Updated function for the clicking (sometimes handled thru different function vs player click) of the "W" or stepsIndex Button to update waypoint also if the RQE.OkayWaypointButtonToMove flag is set to true from the RQE:StartPeriodicChecks() (2025.11.22.1603)

	WaypointManager.lua
		- Removed initial call to reset TomTom profile and set UID to nil every time RQE:CreateUnknownQuestWaypointWithDirectionText fires as this was something that was checked and updated appropriately within the RQE.Waypoints:Replace call a few lines further down (2025.11.22.1449)


11.2.5.6 (2025.11.20)

	**HIGHLIGHTS**
		- Fixed many Legion Argus quests in chapters 1 and 2 including waypoints and steps
		- Steps should not update more reliably without impacting performance since 11.2.5.5 (previous version)

	Core.lua
		- Allowed checks for the correct stepIndex player should be on when objective progress is made as well as quest completion. This will help update the steps during times when it should've but didn't [done w/o impacting performance] (2025.11.20.0149)

	RQE.toc
		- Updated Interface# (2025.11.20.0149)

	RQEDatabase.lua
		- Added most of the Legion Argus campaign quests to the DB (2025.11.20.0149)


11.2.5.5 (2025.11.19)

	**HIGHLIGHTS**
		- Removed debug language "running macro check" from PLAYER_REGEN_ENABLED (fires after combat is over) event and updated function call for better handling
		- Updated call for updating RQEButton (macro button) to be more efficiently handled, removing duplicates and removed from several event functions that were contributing to lag

	Core.lua
		- Added delay within RQE:StartPeriodicChecks() before the call to the RQE:UpdateSeparateFocusFrame() function (2025.11.19.1715)
		- Adjusted RQE.SetInitialWaypointToOne(), RQE.CheckAndSetFinalStep(), RQE:StartPeriodicChecks(), RQE:ClickWaypointButtonForIndex(), and RQE:CheckDBComplete() functions to handling RQEButton (macro) checks before running RQEMacro:CreateMacroForCurrentStep() to update the macro if update is needed - meant to increase efficiency (2025.11.19.1735)
		- Removed macro update within CheckQuestObjectivesAndPlaySound() as the other functions should be able to handle more efficiently - may add this back handling checks if macro isn't being properly updated (2025.11.19.1735)
		- RQEMacro:CreateMacroForCurrentStep() will no longer do macro checks as this is handled prior to the function call as this is handled with RQE.CheckCurrentMacroContents() (2025.11.19.1735)

	EventManager.lua
		- Cleaned up macro creation and removed debug language following combat conclusion (2025.11.19.1715)
		- Updated PLAYER_REGEN_ENABLED, SPELLS_CHANGED, PLAYER_ENTERING_WORLD, SUPER_TRACKING_CHANGED, and UPDATE_INSTANCE_INFO event functions to handling RQEButton (macro) checks before running RQEMacro:CreateMacroForCurrentStep() to update the macro if update is needed - meant to increase efficiency (2025.11.19.1735)
		- Removed duplicate function call for RQEMacro:CreateMacroForCurrentStep() within PLAYER_REGEN_ENABLED and now only fires if the RQE.ClearSeparateFocusFrameAfterCombat flag is set to true (2025.11.19.1735)
		- Removed call for RQEMacro:CreateMacroForCurrentStep() within PLAYER_STARTED_MOVING event function (2025.11.19.1735)

	QuestingModule.lua
		- Updated RQE.ClickQuestLogIndexButton() function to call a check for macro confirmation prior to the call to create/update when fired (2025.11.19.1735)

	RQE.toc
		- Updated Interface# (2025.11.19.1715)

	RQEDatabase.lua
		- Added most of the Legion Argus campaign quests to the DB (2025.11.19.2143)

	RQEFrame.lua
		- Updated RQE.InitializeSeparateFocusWaypoints() function to call a check for macro confirmation prior to the call to create/update when fired (2025.11.19.1735)

	WPUtil.lua
		- Updated RQE.UnknownQuestButtonCalcNTrack click script to call a check for macro confirmation prior to the call to create/update when fired (2025.11.19.1735)


11.2.5.4 (2025.11.18)

	**HIGHLIGHTS**
		- Added ability to click sections in select quests where a waypoint is generated within the RQEFrame
		- Fixed Button taint associated with the RQE.RenderTextWithItems() function
		- Fixed issue with spacing and alignment of both item/spell tooltips and clickable coordinate blocks in the RQEFrame
		- Each step description can now support multiple item/spell tooltips in a description (previously limited to one). If a description line has item/spell tooltip, clickable coordinate block is NOT permitted.
		- Significant performance updates as stepsText and SeparateFocusFrame were being called too frequently mainly from UpdateFrame()	-- REVERTED FOR NOW DUE TO SEPARATEFOCUSFRAME NOT UPDATING CORRECTLY
		- Added campaigns for Val'sharah, Azsuna, Highmountain and Stormheim to include side quests, Suramar campaign w/ side quests and Suramar Insurrection campaign quests to the DB
		- Fixed issue where quantity needed, to be purchased from the auction house, was listed as 0 and wouldn't buy more. Now if this is invalid in this way, it will ask if you want to purchase the full quantity needed
		- Fixed some tainting issues with QuestType, UpdateRQEQuestFrame and UpdateRQEWorldQuestFrame
		- SeparateFocusFrame gets cleared prior to it being updated to prevent text from layering on top of the previous text
		- Taint issues have been eliminated
		- Addon will check if the current step that the player is on is correct when the mapID changes
		- Major improvements to the updating of the SeparateFocusFrame as this was being updated too frequently when it shouldn't have been
		- Major improvements to the updating of the RQEFrame as it was updating far too often and resulting in large lag spikes
		- Significant modifications to the inventory events as a variety of these were causing function to fire that checks if the player is on the correct stepIndex
		- Additional improvements to reduce the firing of the RQE:StartPeriodicChecks() function that is responsible for updating the stepIndex to fire only on objective changes or change to supertracked quest
		- Added many Argus campaign quests to the DB

	Buttons.lua
		- Added flag to set to true whenever the RQE.Buttons.ClearButtonPressed() function fires (2025.11.16.2003)
		- No longer fires RQE:StartPeriodicChecks() when mousing over the "W" button as this wasn't needed since clicking the button would run it anyway (2025.11.17.0033)
		- Reset the FrameState for lastQuestID, lastQuestName, lastObjectives, lastNumObjectives and lastStepIndex when Clear Button is pressed (2025.11.17.0033)
		- Modified RQE.UnknownButtonTooltip for better printing of waypoint information into chat for the coordinateHotspots [author-mode only] (2025.11.17.2256)

	Core.lua
		- Updated RQE.RenderTextWithItems() function to recognize SimpleHTML with the creation of the clickable waypoint within the RQEFrame (2025.11.10.1926)
		- Fixed button taint associated with RQE.RenderTextWithItems() function by changing local hover = CreateFrame("Button", nil, baseParent) to local hover = CreateFrame("Frame", nil, baseParent) (2025.11.10.1926)
		- Added RQE.BuildHTMLFromRichText() function that renders SimpleHTML for tooltip (2025.11.11.0120)
		- Simplified the RQE.RenderTextWithItems() function that deals with the spell/items for the SeparateFocusFrame and also using RQE.BuildHTMLFromRichText() (2025.11.11.0120)
		- Re-created, re-named and modified the original RQE.RenderTextWithItems() to align tooltips properly for the mouse hovering over them in the steps below the SeparateFocusFrame and this is now called RQE.RenderTextWithItemsSteps() to handle the bits that use FontStrings instead of SimpleHTML (2025.11.11.0120)
		- Modified UpdateFrame() to only call RQE:CreateStepsText() is quest progress has taken place or a change of the supertrackedquestID, or when the RQE.OkaytoUpdateCreateSteps flag is true, which was set primarily from PLAYER_ENTERING_WORLD (2025.11.11.0631)
		- Modified RQE:StartPeriodicChecks() function to only call RQE:UpdateSeparateFocusFrame() when either RQE.OkayToUpdateSeparateFF or RQE.OkayToUpdateSeparateFFOnce is true (2025.11.11.0631)
		- Added some debug print functions for testing (2025.11.11.0631)
		- Added RQE:UpdateSeparateFocusFrame() to section that within UpdateFrame() when the create steps gets updated (2025.11.11.2105)
		- Added ApplyInlineMarkup to make SimpleHTML markup friendly (2025.11.12.0402)
		- Modifications to BuildHTMLFromRichText as html coding was displaying in SeparateFocusFrame and not recognizing line breaks, and the color was not showing up in the SeparateFocusFrame or StepsText creation (2025.11.12.0402)
		- Reverted and fixed coding in the RQE:ClearSeparateFocusFrame() function to correctly handle not displaying HTML coding. Subsequent lines in the DB entry follow \n use FontStrings while the first paragraph will use SimpleHTML for coordinate clicking (2025.11.12.2202)
		- Reverted RQE.BuildHTMLFromRichText(raw) to an earlier version (2025.11.12.2202)
		- Modified UpdateFrame() and RQE:StartPeriodicChecks() functions to revert back without the performance enhancements - these will need to be added later after they can be done so safely without causing problems with SeparateFocusFrame and/or StepsText (2025.11.12.2202)
		- Removed taint issues from OpenQuestLogToQuestDetails(questID) as it might sometimes fire during combat (2025.11.13.2156)
		- Added InCombatLockdown() check at the top of the RQE:ClearSeparateFocusFrame() function, to prevent stack overflow, with flag set to true to be re-run after combat ends (2025.11.14.1815)
		- Added variables to the RQE:UpdateMapIDDisplay() function to compare previous and currentmapIDs and if there was a change it will run the RQE:StartPeriodicChecks() function to determine the correct stepIndex (2025.11.16.2003)
		- Added RQE.ClearSeparateFocusHistory table to the top of the file along with setting RQE.lastMapID, RQE._lastSeparateQuestID and RQE._lastSeparateStepIndex as nil in the variables (2025.11.16.2003)
		- Added RQE:LogSeparateFocusClear() function to save data to the RQE.ClearSeparateFocusHistory table (2025.11.16.2003)
		- Added RQE:ShouldClearSeparateFocusFrame() function to save the currently supertracked quest to RQE.CurrentlySuperQuestID variable and make a determination if there was a change to the quest tracking, mapID or stepIndex comparing RQE.ClearSeparateFocusHistory table to current (2025.11.16.2003)
		- Added call within RQE:ClearSeparateFocusFrame() to run RQE:ShouldClearSeparateFocusFrame() function to determine of the SeparateFocusFrame should be cleared and subsequently updated (2025.11.16.2003)
		- Set RQE.StoredStepIndex and RQE.AddonSetStepIndex to nil along with RQE.FrameState table when Core is loaded initially (2025.11.17.0033)
		- Modified UpdateFrame() to call RQE:ShouldUpdateFrame() for determining first if the RQEFrame should be updated or not [the RQEFrame was updating way too frequently and resulting in unnecessary massive lag] (2025.11.17.0033)
		- Added RQE:ShouldUpdateFrame() function to run utility helper functions RQE:GetQuestObjectiveSnapshot() and RQE:CompareObjectiveTables() to determine if the RQEFrame should be updated (2025.11.17.0033)
		- Added RQE:GetQuestObjectiveSnapshot() function to save the current objective progress to a table (2025.11.17.0033)
		- Added RQE:CompareObjectiveTables() function to compare previous objective progress with previous snapshotted progress before returning true/false (2025.11.17.0033)
		- Set flags for RQE.QuestLogIndexButtonPressed to false before returns in the UpdateFrame() function (2025.11.17.0033)
		- Added check to see if objectives changed (for the purpose of running RQE:StartPeriodicChecks() from calls within the event functions (2025.11.17.0426)
		- Added check for finding out if the DirectionText has changed before Updating the RQEFrame (2025.11.17.0426)
		- Modified UpdateFrame() to find out if the flag is set designating the DirectionText has changed and should thus bypass RQE:ShouldUpdateFrame(questID) function and continue the UpdateFrame() function to update the RQEFrame (2025.11.17.0426)
		- Removed RQE.DontUpdateFrame within UpdateFrame() as this was preventing the RQEFrame from updating appropriately when DirectionText changes (2025.11.17.0426)
		- Added RQE:StepUsesZoneChange(step) helper function, called from the ZONE_CHANGED_NEW AREA and ZONE_CHANGED event functions, that checks if the current step of the supertracked quest has CheckDBZoneChange (2025.11.17.0426)
		- Added functionality to print current player's mapID coordinates and continental coordinates in coordinateHotspot format (2025.11.17.2021)
		- Modified the RQE.DebugPrintPlayerContinentPosition function to ignore certain continentIDs that are not true continents (Argus/Shadowlands) from printing those (2025.11.17.2021)
		- Fixed nil errors associated with the modifications to RQE.DebugPrintPlayerContinentPosition(questID) function [author-mode only] (2025.11.17.2256)
		- Adjusted PlaySound for locations array when not yet implemented [author-mode only] (2025.11.18.2138)

	EventManager.lua
		- Set RQE.OkayToUpdateSeparateFF to be false when fired from the ADDON_LOADED event and true when fired from SUPER_TRACKING_CHANGED event (2025.11.11.0631)
		- Set RQE.OkayToUpdateSeparateFFOnce to be true when fired from the ADDON_LOADED, PLAYER_ENTERING_WORLD, SUPER_TRACKING_CHANGED events (2025.11.11.0631)
		- Set RQE.OkaytoUpdateCreateSteps to be true when fired within the PLAYER_ENTERING_WORLD and UI_INFO_MESSAGE if the msgIndex was 311 for quest complete [prior to calling UpdateFrame()] (2025.11.11.0631)
		- Updated call to RQE:UpdateSeparateFocusFrame() within the QUEST_LOG_UPDATE event function of RQE.handleQuestStatusUpdate() to only be called if player is supertracking a quest that isn't ready for turn in and has a needAmt for that step of < 50 and fulfilled < 5 as this was causing a flicker in the SeparateFocusFrame when rapidly progressing through the fulfilled (2025.11.11.0631)
		- Added additional performance improvements and fixes related to the SeparateFocusFrame within QUEST_ACCEPTED, UI_INFO_MESSAGE(311), QUEST_COMPLETE, QUEST_AUTO_COMPLETE, QUEST_REMOVED, QUEST_TURNED_IN, QUEST_FINISHED and QUEST_WATCH_UPDATE, but might remove some to improve performance further if multifirings are taking place too often (2025.11.11.2105)
		- Cleaned up code for the improvements to functionality in QUEST_ACCEPTED and QUEST_COMPLETE to limit frequency of frame updates (2025.11.12.0402)
		- Reverted some of the efficiency fixes as it was causing potential problems for the displaying of the StepsText and SeparateFocusFrame text (2025.11.12.2202)
		- Added check, following PLAYER_REGEN_ENABLED (leaving combat) to see if RQE:QuestType(), UpdateRQEQuestFrame(), and/or UpdateRQEWorldQuestFrame() should be refired (2025.11.13.2156)
		- Updated PLAYER_REGEN_ENABLED to no longer run RQE:QuestType() after combat, as this was redundant, and added RQE:ClearSeparateFocusFrame() function to potential run after combat, if flag is set to true (2025.11.14.1815)
		- Removed SUPER_TRACKING_PATH_UPDATED event function as no longer necessary given the improvements to the SeparateFocusFrame clearing and updating (2025.11.16.2003)
		- Removed code that clears the waypoint data and separate focus frame during PLAYER_LOGIN and ADDON_LOADED (2025.11.16.2003)
		- Removed coding to update tracker visibility in the ADDON_LOADED as this is handled through PLAYER_LOGIN (2025.11.16.2003)
		- Removed coding that makes a check before clearing the RQEFrame within the UPDATE_INSTANCE_INFO as this was returning an error as a result of the change to how the clearing of the SeparateFocusFrame now occurs (2025.11.16.2003)
		- Removed UNIT_MODEL_CHANGED from event function listener (2025.11.17.0033)
		- Updated ITEM_COUNT_CHANGED, MERCHANT_UPDATE, UNIT_INVENTORY_CHANGED, MAIL_SUCCESS, BAG_UPDATE (for reagents), and BAG_NEW_ITEMS_UPDATED to only call RQE:StartPeriodicChecks() function if CheckDBInventory exists in the current step that the player is on [this was causing massive lag anytime something was looted!] (2025.11.17.0033)
		- Removed duplicate call for RQE:StartPeriodicChecks() in the PLAYER_ENTERING_WORLD event function [causing massive lag when changing zones via portal/hearth] (2025.11.17.0033)
		- Updated SUPER_TRACKING_CHANGED to reset RQE.FrameState for the lastQuestID, lastQuestName, lastObjectives, lastNumObjectives and lastStepIndex (2025.11.17.0033)
		- Removed call for the RQE:StartPeriodicChecks() function within ZONE_CHANGED_NEW_AREA as this is now done anytime the mapID changes (2025.11.17.0033)
		- Removed call for RQE:StartPeriodicChecks() within UI_INFO_MESSAGE as this is already handled through a multide of different locations more efficiently and this was resulting in duplicate firing (2025.11.17.0033)
		- Created new flag: RQE.DirectionChangedUpdateRQEFrame to record that DirectionText has changed and UpdateFrame() should fire (2025.11.17.0426)
		- Created new flag: RQE.PeriodicIsFiring that when RQE:StartPeriodicChecks() fires it will allow the firing to click the RQE.WaypointButtons[RQE.AddonSetStepIndex] (2025.11.17.0426)
		- Reset RQE.AddonSetStepIndex flag to 1 when SUPER_TRACKING_CHANGED fires after verifying that the current supertracked quest is different from the previously recorded supertracked quest (2025.11.17.0426)
		- Set macro creation within SUPER_TRACKING_CHANGED if the RQEQuestFrame is hidden [such as during a scenario/instance] (2025.11.17.0426)
		- Modified PLAYER_CONTROL_GAINED, QUEST_WATCH_UPDATE, UNIT_QUEST_LOG_CHANGED, UPDATE_INSTANCE_INFO event functions to check if objective progress has been made from previous snapshot before calling RQE:StartPeriodicChecks() greatly reducing lag and the frequency that this function runs (2025.11.17.0426)
		- Added check within SUPER_TRACKING_CHANGED to not call RQE:StartPeriodicChecks() function unless there was a change to the previously supertracked quest and the current supertracked quest (2025.11.17.0426)
		- Updated GOSSIP_CLOSED, QUEST_CURRENCY_LOOT_RECEIVED, and QUEST_LOOT_RECEIVED to run RemoveRaidTargets() instead of SetRaidTarget("target", 0) when those event functions fire (2025.11.17.2021)
		- Removed RQE:CheckWatchedQuestsSync() in the QUEST_REMOVED event function (2025.11.17.2021)
		- Updated section that prints out coordinateHotspots on QUEST_TURNED_IN event function to use the map coordinates that exist in the DB instead of current player coordinates (2025.11.17.2021)
		- Saved supertracked questID to RQE.LastSuperTrackedQuestID when SUPER_TRACKING_CHANGED event function fires (2025.11.17.2256)
		- Modified QUEST_TURNED_IN event function to RemoveRaidTargets() if the quest turned in was the quest last supertracked via RQE.LastSuperTrackedQuestID (2025.11.17.2256)
		- Removed the 'return' within RQE.ClearSeparateFocusFrameAfterCombat of the PLAYER_REGEN_ENABLED (combat ended) and added a macro check if RQE.ClearSeparateFocusFrameAfterCombat was also flagged during combat (2025.11.18.2138)

	QuestingModule.lua
		- Fixed issue where a world quest had multiple objectiveIndex and would incorrectly sometimes set the stepIndex to 2 when it should be on 1 as that objective wasn't yet completed. This was done by calling RQE:StartPeriodicChecks() within the clicking of the WQuestLogIndexButton (2025.11.11.0631)
		- Fixed issue where steps weren't being created after pressing the QuestLogIndexButton in the quest tracker section of the addon (2025.11.11.2105)
		- Added functionality to clear the SeparateFocusFrame when pressing the QuestLogIndexButton as this was not clearling both SimpleHTML and FontStrings from this frame (2025.11.12.2202)
		- Removed taint issues from RQE:QuestType(), UpdateRQEQuestFrame() and UpdateRQEWorldQuestFrame() as it might sometimes fire during combat and pushed them to fire outside of combat via flag - but this may be reverted (2025.11.13.2156)
		- Removed the firing of RQE:QuestType() if InCombatLockdown() as the UpdateRQEQuestFrame() and UpdateRQEWorldQuestFrame() functions, that are already included in this function will potentially run after combat finishes (2025.11.14.1815)
		- Added flag when QuestLogIndexButton is pressed so that the RQEFrame updates appropriately via UpdateFrame() function (2025.11.17.0033)

	RQE.toc
		- Updated Interface# (2025.11.08.2054)

	RQE_Sandbox.lua
		- Updated so that when Sandbox is saved or cleared it will call the RQE:UpdateSeparateFocusFrame() function (2025.11.11.0631)

	RQEDatabase.lua
		- Added additional Suramar side quests to the DB (2025.11.10.0058)
		- Added remaining campaign and side quest storylines for Suramar to the quest DB except several chapters of 'Insurrection' (2025.11.10.0637)
		- Updated the questDB to include the Jandvik's Jarl questline of Suramar (2025.11.10.1926)
		- Updated half of the "Crafting War" storyline, part of Insurrection, of Suramar quests (2025.11.10.1926)
		- Added part of the "As Strong As Our Will" storyline, which is part of Insurrection to the questDB (2025.11.11.0120)
		- Updated macros for qid 40307 and 40334 (steps 1 thru 3) to have the item used in the descriptionText, that also contains a coords block, placed within the macro (2025.11.11.0631)
		- Completed campaign and side quests of Suramar including Insurrection campaign (2025.11.11.0821)
		- Added continentID for auction house Dragonflight [profession] quests (2025.11.11.2105)
		- Added additional updates to the questDB for the Monk Order Hall (2025.11.12.0402)
		- Added a few quests to the DB for the upcoming Midnight expansion (2025.11.12.2202)
		- Added additional Legion quests including some Druid Order Hall quests to the DB (2025.11.13.2156)
		- Updated some quests in the class order hall of Monk (2025.11.14.1815)
		- Added additional Legion Remix quests to DB (2025.11.15.0052)
		- Added many Rogue and Priest Order Hall quests to the DB (2025.11.15.2012)
		- Added many Paladin Order Hall quests to the DB (2025.11.16.0245)
		- Updated questID 47287 to the DB file (2025.11.16.2003)
		- Removed unnecessary code in the DB that was already commented out (2025.11.17.0033)
		- Added a few additional Legion quests to the DB, including some on Argus and some Druid Order Hall quests (2025.11.17.0426)
		- Added additional Legion quests in Argus (2025.11.17.2021)
		- Added many Argus campaign quests to the DB (2025.11.18.2138)

	RQEFrame.lua
		- Updated RQE.GetSeparateStepText() helper function to handle the SimpleHTML, FontString and plain text formats with older wrapper function (2025.11.10.1926)
		- Updated CreateQuestTooltip, RQE:CreateStepsText and RQE.InitializeSeparateFocusFrame() to utilize the RQE.GetSeparateStepText() helper function and updated to provide clickable blocks to create waypoints [such as if a step first requires you to enter a cave, but has no subzone, zone transition] (2025.11.10.1926)
		- Fixed issue where each description was limited to a single item/spell tooltip. Now additional item/spell tooltips calls will render within the same step's description (2025.11.11.0120)
		- Added additional color choices for the coordinate block to appear in within the RQEFrame (2025.11.11.0120)
		- Updated call within the RQE:CreateStepsText to use the modified older render, that works better when dealing with FontStrings instead of SimpleHTML (2025.11.11.0120)
		- Modified the function call for the RQE:UpdateSeparateFocusFrame() within the RQE.InitializeSeparateFocusFrame() to only fire during initialization such as PLAYER_ENTERING_WORLD (2025.11.11.0631)
		- Updates for preventing the display, within RQE:CreateStepsText and RQE.InitializeSeparateFocusFrame() from showing HTML coding in the SeparateFocusFrame and fix issues with StepsText not creating color variants within the description text of the DB entries (2025.11.12.0402)
		- Reverted changes to the RQE:CreateStepsText and RQE:UpdateSeparateFocusFrame() functions to correctly display the text in the SeparateFocusFrame and StepsText (2025.11.12.2202)
		- Added call to RQE:ClearSeparateFocusFrame() before the frame would get updated to prevent information in SeparateFocusFrame being placed on top of existing text (2025.11.13.2156)
		- Saves the supertracked quest to the RQE.CurrentlySuperQuestID variable when RQE:UpdateSeparateFocusFrame() function fires and before the RQE:ClearSeparateFocusFrame() function is called prior to update (2025.11.16.2003)
		- Fixed anchoring issue with SeparateWaypointButton where the button was lower, in the SeparateFocusFrame, than it should've been. (2025.11.17.2021)

	RQEMinimap.lua
		- Removed potential taint issue with the conversion of RQE.MinimapButton from Button to Frame type (2025.11.13.2156)
		- Adjusted spacing with using tabs vs spaces for a clear handling when updating code (2025.11.17.0033)

	WPUtil.lua
		- Added some commented out information in the event that RQE.UnknownQuestButtonCalcNTrack = function() is causing taint (2025.11.13.2156)


11.2.5.3 (2025.11.08)

	**HIGHLIGHTS**
		- Updated crafting profession quests for Dragonflight to better handle when player has some of the items in their inventory
		- Created RQE_Sandbox [author-mode ONLY] to override the RQEDatabase DB entry with what is used in the sandbox. This will speed up updating of quests in the DB for future versions.
		- Better handling for step transition when dealing with indoor spaces such as order hall with multiple mapIDs
		- Fixed issue where screen would have tinted background when using RQE:ConfirmAndBuyMerchantItem to purchase an item, using macro, from a merchant
		- Added/updates campaign and leveling quests for Val'sharah, Azsuna, Highmountain and Stormheim

	Ace3
		- Library Updates to 12.0 (2025.10.30.0758)

	Core.lua
		- Updates to some debugMode requirements for printing information on location (2025.10.25.0026)
		- Cleaned up unused code (2025.10.25.1924)
		- Added setting within the SelectMultipleGossipOptions to use the target. This is helpful when multiple mobs that start with the same name can be used, such as Empyrean Conjuror and Empyrean Disciple using the macro entry: macro = { "#showtooltip item:5830\n/tar Empyrean\n/run RQE.SelectMultipleGossipOptions(\"\", 0)" }, (2025.10.25.1924)
		- Added setting to print the sandbox for the current supertracked quest if an entry exists [author-mode ONLY] (2025.10.25.1924)
		- Added RQE.CheckScenarioStageCompleted and RQE.CheckDBZoneName conditions [still experimental] (2025.10.26.2233)
		- Updated line spacing within PrintSupertrackedQuest for sandbox (2025.11.03.0311)
		- Fixed issue where screen would have tinted background when using RQE:ConfirmAndBuyMerchantItem to purchase an item, using macro, from a merchant (2025.11.03.1858)
		- Updated some print out related to coordinateHotspots [author-mode ONLY] (2025.11.08.0416)
		- Cleaned up some debug print (2025.11.08.2054)

	DatabaseMain.lua
		- Added option within the RQE.getQuestData(questID) to use information from the sandbox instead of the RQEDatabase file [author-mode ONLY] (2025.10.25.1924)
		- Added type check for getQuestData to prevent errors (2025.11.03.0311)

	EventManager.lua
		- Enabled AREA_POIS_UPDATED and added SUPER_TRACKING_PATH_UPDATED to event functions to update the RQEFrame more effectively as it was noticed that steps weren't updating correctly when transitioning to different maps within indoor spaces (2025.11.03.0311)

	QuestingModule.lua
		- Added options to menu to show the Sandbox window and print information from the supertracked quest if a Sandbox entry exists [author-mode ONLY] (2025.10.25.1924)

	RQE.toc
		- Updated Interface# (2025.10.24.0030)
		- Updated Saved Variables to include RQE_SandboxDB (2025.10.25.1924)

	RQE_Sandbox.lua
		- New file added for the purpose of inputting an entry to take the place of a DB entry from the RQEDatabase file [author-mode ONLY] (2025.10.25.1924)
		- Updated function that when 'Save the Sandbox' is pressed it will set the stepIndex to 1, UpdateFrame() and RQE:StartPeriodicChecks() (2025.10.26.2233)
		- Updated function that when 'Clear Sandbox' is pressed it will set the stepIndex to 1, UpdateFrame() and RQE:StartPeriodicChecks() (2025.10.28.2059)

	RQEDatabase.lua
		- Added additional campaign quests for Hunter order hall to the quest DB (2025.10.24.0030)
		- Updated crafting profession quests for Dragonflight to better handle when player has some of the items in their inventory (2025.10.25.0026)
		- Added early order hall campaign quests for mage (2025.10.25.0026)
		- Added additional quests for the mage order hall campaign (2025.10.26.0308)
		- Added some Warrior order hall quests to the DB (2025.10.26.2233)
		- Added intro Suramar quests to the DB (2025.10.27.0144)
		- Added intro Monk and Priest order hall quests along with several chapters of Suramar campaign to DB (2025.10.28.0558)
		- Added additional Legion expansion and Le'mix quests to DB (2025.10.28.2059)
		- Added additional quests for order hall campaigns in Legion and Suramar quests (2025.10.30.0758)
		- Added additional Suramar quests into the DB [7016/17522] (2025.10.31.0253)
		- Added Warlock, Death Knight and Demon Hunter class order halls & additional Suramar quests into the DB [7044/17530] (2025.11.01.0214)
		- Added many quests in Suramar campaign to the DB (2025.11.03.0311)
		- Updated Suramar and Highmountain quests in the DB (2025.11.03.1858)
		- Added many leveling quests in Highmountain to the DB (2025.11.04.0346)
		- Added remainder of Highmountain leveling campaign quests to the DB [7132/17564] (2025.11.05.0340)
		- Added early available Broken Shore campaign quests to DB for Breaching the Tomb (2025.11.06.0405)
		- Added remainder campaign quests in Val'sharah, Highmountain, and Stormheim to the DB [7203/17622 2026-06-19 WQ: 2601] (2025.11.07.2024)
		- Added most side quests in Highmountain to the quest DB (2025.11.08.0416)
		- Added/updates campaign and leveling quests for Val'sharah, Azsuna, Highmountain and Stormheim [7266/17664 2026-03-12 WQ: 2602] (2025.11.08.2054)

	RQEFrame.lua
		- Added options to menu to show the Sandbox window and print information from the supertracked quest if a Sandbox entry exists [author-mode ONLY] (2025.10.25.1924)

	RQEMacro.lua
		- Fixed icon/item information for 'weaken' tooltip (2025.11.01.0214)

	WaypointManager.lua
		- Updates to some debugMode requirements for printing information on location (2025.10.25.0026)


11.2.5.2 (2025.10.23)

	**HIGHLIGHTS**
		- Added conditionals to the quest checks to see if player has a particular spell known and also if a certain objective has been registered as completed
		- Added conditionals for checking player faction, race and class in deciding if a stepIndex should be advanced to the next step.
		- Added inverse conditionals to check for not faction, not race and not class before deciding if it should advance to the next step.
		- RQE Button will now update the macro and display when inside a raid or dungeon group but only if the player manually presses the button to supertrack a quest
		- Added many order hall campaign quests to the DB

	Core.lua
		- Cleaned up some debug print (2025.10.19.1527)
		- New Conditional Functions:
			• RQE.CheckKnownSpell(self, ...)
				•• Checks if any of the listed spells in the conditional register as known for the player. (2025.10.20.2320)
			• RQE.CheckObjectiveStatus(self, ...)
				•• Checks if any of the listed objectiveIndexes in the conditional register as complete for the supertracked quest. (2025.10.20.2320)
			• RQE.CheckPlayerFaction(self, ...)
				•• Checks if any of the listed faction in the conditional register as the player's faction. (2025.10.21.0257)
			• RQE.CheckPlayerRace(self, ...)
				•• Checks if any of the listed races in the conditional register as the player's race. (2025.10.21.0257)
			• RQE.CheckPlayerClass(self, ...)
				•• Checks if any of the listed classes in the conditional register as the player's class. (2025.10.21.0257)
		- Added new code to the functionMap of RQE:StartPeriodicChecks that is 'CheckDBConditionalsOnly' which does nothing but assesses the conditional (2025.10.21.0257)
		- Added inverse conditionals to: RQE.CheckPlayerFaction(self, ...), RQE.CheckPlayerRace(self, ...) and RQE.CheckPlayerClass(self, ...) that are RQE.CheckNotPlayerFaction(self, ...), RQE.CheckNotPlayerRace(self, ...) and RQE.CheckNotPlayerClass(self, ...) to the listing (2025.10.21.0308)
		- Updated RQEMacro:CreateMacroForCurrentStep() to work inside raid and dungeon groups, but will only update the macro if the player presses the button to supertrack the quest (2025.10.23.0249)

	EventManager.lua
		- Added function call to RQE:StartPeriodicChecks() function within the SPELLS_CHANGED event function (2025.10.20.2320)
		- Added flag to SUPER_TRACKING_CHANGED for the updating of the RQE (macro) button when supertracking a quest as the RQEQuestFrame is not visible (2025.10.23.0249)

	RQE.toc
		- Updated Interface# (2025.10.19.1527)

	RQEDatabase.lua
		- Added additional campaign and Legion remix quests to DB (2025.10.19.1527)
		- Added many Highmountain leveling quests to DB (2025.10.20.0636)
		- Updated more quests in Legion Remix for the infinite research and some world quests (2025.10.22.0036)
		- Added additional order hall campaign quests to the DB [particularly demon hunter, death knight and druid, but more to go for these classes] (2025.10.23.0249)
		- Added some campaign quests for Hunter order hall to the quest DB (2025.10.23.1822)

	RQEMacro.lua
		- Added item:28912 to be used for 'Learn ability' in the tooltip of RQE Button (2025.10.20.2320)


11.2.5.1 (2025.10.18)

	**HIGHLIGHTS**
		- Added smart conditional checking system for quests — steps can now advance automatically based on location, quest state, or map ID.
		- Introduced coordinate-based progression using distance tracking; the addon now detects proximity to specific coordinates and can auto-advance quest steps.
		- Improved movement detection and performance optimization for distance checks, ensuring minimal CPU overhead during player motion.
		- Added support for conditional logic functions like RQE.CheckMap(), RQE.CheckQuestState(), and RQE.CheckCoordinateDistance().
		- Improved internal debug logging to make conditional evaluations more transparent for advanced users.
		- Additions and fixes to the Legion quest DB
		- Added the ability to see spell tooltips in the quest helper frame
		- Improved quest step macro handling for smoother transitions between objectives and final turn-in steps (no more disappearing or outdated macros).
		- Added automatic support for quest steps that use Extra Action Buttons — including proper spell tooltips and class-appropriate icons.
		- Fixed intermittent issues where macros would clear or fail to regenerate when selecting a quest from the Quest Log.
		- Fixed issue where only the first spell tooltip on a single line would appear; multiple spells on the same line now all display correctly.
		- Cooldowns will now appear, for items and spells, inside the RQE Magic/Macro button to the left of the quest helper [RQEFrame].

	Core.lua
		- New Conditional Functionality for Step Logic:
			• Extended RQE:StartPeriodicChecks() to support dynamically parsed conditional expressions defined within quest step data (cond = "RQE.CheckFunction(...)"). (2025.10.14.0142)
			• Added conditional parsing and execution system capable of handling multiple parameters and mixed argument types [numeric or string]. (2025.10.14.0142)
			• Added a detection mechanism that identifies if the active step contains a coordinate-distance conditional (RQE.CheckCoordinateDistance) and flags it accordingly via RQE.isCheckingCoordinateDistanceConditional. (2025.10.14.0142)
			• Reordered and modularized logic flow to ensure coordinate-distance conditionals only activate when relevant to the player’s current step. (2025.10.14.0142)
			• Added per-step detection for the presence of coordinate-distance checks, setting the internal flag at the end of the periodic evaluation for accuracy and efficiency. (2025.10.14.0142)
		- Enhanced Movement-Aware Updates:
			• Updated OnPlayerMoving(self, elapsed) to include support for monitoring coordinate-distance conditionals. (2025.10.14.0142)
			• Added logic to check both RQE.isMonitoringCoordinateDistance and RQE.isCheckingCoordinateDistanceConditional before invoking coordinate-distance updates, significantly reducing unnecessary calls. (2025.10.14.0142)
			• Improved grid-based coordinate change detection using sub-percent (tenths) granularity for smoother, lower-latency triggering of coordinate-based progressions. (2025.10.14.0142)
		- New Conditional Functions:
			• RQE.CheckMap(self, ...)
				•• Checks if the player’s current map matches any in a provided list of map IDs. (2025.10.14.0142)
				•• Supports multiple numeric arguments (e.g., RQE.CheckMap(1, 10, 199)), returning true if the player is in any of those maps. (2025.10.14.0142)
			• RQE.CheckQuestState(self, questID, state)
				•• Evaluates if a specific quest is COMPLETED or INCOMPLETE based on its current state in C_QuestLog. (2025.10.14.0142)
				•• Used as a flexible step conditional within quest logic to manage branching progression. (2025.10.14.0142)
			• RQE.CheckCoordinateDistance(self, x, y, mapID, maxYards)
				•• Determines if the player is within a specified yard distance (maxYards) of a coordinate on a given map. (2025.10.14.0142)
				•• Automatically applies a +10 yard buffer to improve range detection accuracy, allowing database entries to specify the intended distance directly. (2025.10.14.0142)
				•• Utilizes HereBeDragons-2.0 for accurate yard-based distance computation and includes a fallback normalized distance approximation if unavailable. (2025.10.14.0142)
			• RQE:CheckCoordinateDistanceConditional()
				•• Dynamically scans the current step’s checks for coordinate-distance conditionals. (2025.10.14.0142)
				•• Automatically evaluates and advances the current quest step when the player moves within range of the specified coordinates. (2025.10.14.0142)
				•• Includes robust error handling and debug trace support for precise runtime monitoring. (2025.10.14.0142)
		- Modified the RQE.RenderTextWithItems() function to also include functionality on spell tooltips, while retaining ability to see item tooltips, which diverts the function to call RQE.HandleSpellTag() function instead. (2025.10.14.0319)
		- Removed fade on spell tooltip (2025.10.14.0801)
		- Fixed nil error with xNorm, yNorm in the RQE:FindQuestZoneTransition() function (2025.10.14.0801)
		- Updated RQE:CheckDBComplete() to rebuild macros on quest readiness and added throttled logic to prevent macro spam. (2025.10.14.0801)
		- Enhanced RQE.CheckAndSetFinalStep() to ensure macro persistence when switching or re-selecting quests in the Quest Log. (2025.10.14.0801)
		- Added full macroArray compatibility to RQEMacro:CreateMacroForCurrentStep(), allowing hybrid macro definitions with tooltip and icon metadata. (2025.10.14.0801)
		- Extended RQE.RenderTextWithItems() to dynamically handle both {item:id:name} and {spell:id:name} tags with distinct color codes and unified rendering logic. (2025.10.14.1921)
		- Added new handler function RQE.HandleSpellTag(parentFrame, spellID, spellName, cursorX, yOffset, baseParent, lineHeight, width) to manage spell tooltip hover regions using GameTooltip:SetHyperlink("spell:ID") for reliable refresh behavior. (2025.10.14.1921)
		- Updated hover generation logic to measure font width using shared measureFS object, ensuring pixel-accurate hitboxes for multiple spells or items appearing on the same line. (2025.10.14.1921)
		- Refined line-wrapping system to allow spell hover regions to split across lines in the same way as item tooltips, improving multi-line description consistency. (2025.10.14.1921)
		- Fixed bug causing only the first spell tooltip on a line to appear; all subsequent tooltips now render independently and correctly, even without line breaks. (2025.10.14.1921)

	EventManager.lua
		- Added Coordinate-Distance Monitoring State Flags:
			• Introduced two new global flags to coordinate movement and distance evaluation:
				•• RQE.isMonitoringCoordinateDistance – toggled true when the player begins moving (PLAYER_STARTED_MOVING) and false when movement stops (PLAYER_STOPPED_MOVING). (2025.10.14.0142)
				•• RQE.isCheckingCoordinateDistanceConditional – toggled by the step logic in Core.lua to control whether coordinate-distance checks should be performed. (2025.10.14.0142)
			• Integrated initialization of these flags within the ADDON_LOADED event to ensure predictable startup behavior. (2025.10.14.0142)
		- Updated Movement Event Handlers
			• Updated RQE.handlePlayerStartedMoving() to initialize coordinate monitoring and reset last known grid data, activating coordinate-based distance tracking only when relevant. (2025.10.14.0142)
			• Updated RQE.handlePlayerStoppedMoving() to cleanly disable coordinate monitoring and stop OnUpdate loops to conserve system resources. (2025.10.14.0142)
		- Added SPELLS_CHANGED event function for the purpose to update the magic [macro] button when changing between different artifact trees in Legion Remix (2025.10.16.1726)

	README.md
		- Updated to reflect upcoming change of the spell tooltips being visible in the RQEFrame (2025.10.14.0319)

	RQE.toc
		- Updated Interface# and version# (2025.10.14.0142)

	RQEDatabase.lua
		- Updated quest DB for more additions to the Legion expansion (2025.10.14.0209)
		- Updates to the quest DB for Legion quests and also added macroArray for questID 42537 to display spell tooltip and ability to click extra action button (2025.10.14.0801)
		- Added additional Legion quests to the DB for Remix (2025.10.14.0801)
		- Updated quests for Legion Remix, including some order hall campaigns, and added some profession quests from Dragonflight to the DB (2025.10.16.2358)
		- Added some world quests and early player housing quests [preliminary] to DB (2025.10.18.1450)

	RQEMacro.lua
		- Refactored SetQuestStepMacro() to support both legacy and array-based macros, with automatic spell tooltip and icon assignment. (2025.10.14.0801)
		- Improved UpdateMagicButtonTooltip() to dynamically show spell tooltips for macroArray steps. (2025.10.14.0801)
		- Added normalization for numeric icon IDs to prevent API mismatches during macro creation. (2025.10.14.1959)
		- Updated Magic macro button to include cooldown for both items and spells (2025.10.16.1726)

	WaypointManager.lua
		- Modified debug print to require specific debugLevel setting (2025.10.14.0142)


11.2.5.0 (2025.10.13)

	**HIGHLIGHTS**
		- Added functionality for tooltips to appear in the step descriptions in the SeparateFocusFrame and those of the individual steps (2025.10.05.2235)
		- Isolated item tooltip overlays into a dedicated hover container to prevent ghost tooltips from persisting between step updates (2025.10.06.0640)
		- Resolved issue where item tooltips were still present in the main RQEFrame [quest helper] even after tracking a different quest (2025.10.06.2234) 
		- Fixed Initialize/UpdateSeparateFocusFrame function as it was displaying no step information when DirectionText exists starting with a 2/1 denoting steps (2025.10.11.1452)
		- Many Legion Remix quests have been added to the quest DB (2025.10.13.0220)

	Buttons.lua
		- Added coding to display Blizzard's coordinates for step in chat [author-mode only] (2025.10.10.0655)

	Core.lua
		- Added new parsing and rendering system for item tags within quest text:
			• RQE.ParseItemTag(text) – Parses {item:id:name} tags and returns item data in structured form. (2025.10.05.2235)
			• RQE.RenderTextWithItemTags(text) – Converts item tags into formatted text links for display. (2025.10.05.2235)
			• RQE.RenderTextWithItems(parentFrame, rawText, font, fontSize, textColor) – Full rendering function that replaces {item:id:name} tags with clickable hover regions supporting dynamic tooltips, line wrapping, and adaptive alignment within quest descriptions. (2025.10.05.2235)
			• RQE:CreateItemTooltip(frame, itemID) – Generates item tooltips with item counts and contextual info on hover. (2025.10.05.2235)
		- Fixed an issue where steps weren't clearing before they were rendered in UpdateFrame() (2025.10.06.0401)
		- Updated function signature to support a custom hover frame container (2025.10.06.0640)
		- Modified parent assignment logic to prefer the provided hover container over default frame hierarchy (2025.10.06.0640)
		- Improved hover frame input handling to prevent unintended mouse propagation (2025.10.06.0640)
		- Adjusted the tooltip text to be light pink instead of white in order to stand out from the cream color in the description text (2025.10.06.1341)
		- Added RQE.LastMapChangeTime variable for future optimization of QUEST_WATCH_LIST_CHANGED, ZONE_CHANGED_NEW_AREA and RQE:AutoSuperTrackClosestQuest() (2025.10.06.2234)
		- Added functionality to clear the stepsText in frame before CreateStepsText is called within UpdateFrame (2025.10.06.2234)
		- Fixed ghosting of item tooltips in the RQEFrame when a new quest populates the field [still issue with ghosting if frame is cleared until repopulated by a different quest] (2025.10.06.2234)
		- Updated the way that the RQE.infoLog displays including the file name and line number it originates from. Also created RQE.smartPrint as an additional debug bit to show also the function that a print command is called from (2025.10.11.1452)
		- Removed old commented out code within UpdateFrame() function (2025.10.11.1452)

	EventManager.lua
		- Removed call to RQE:ClearStepsTextInFrame() after UpdateFrame() fires within the SUPER_TRACKING_CHANGED event function (2025.10.06.0401)

	QuestingModule.lua
		- Adjusted position of the WQuestLogIndexButton as it was too far to the left and being cut off by frame (2025.10.13.0220)

	RQE.toc
		- Updated Interface# and version# (2025.10.05.0608)

	RQEDatabase.lua
		- Added some quests with the new item tooltip functionality in the descriptions (2025.10.05.2235)
		- Updated all profession quests in Darkmoon Faire quests in the DB (2025.10.06.0640)
		- Updates to location and coordinateHotspots, in Valdrakken, for quest DB (2025.10.08.1314)
		- Added initial Legion Remix quests to the DB (2025.10.08.2214)
		- Updated several quests in DB for Val'sharah as well as completed most of the leveling campaign quests of Azsuna for Legion Remix (2025.10.10.0655)
		- Updated some of the quests in the DB and sorted them (2025.10.10.1427)
		- Added most of the Val'sharah campaign leveling quests and a few of the intro quests in Highmountain to the DB (2025.10.10.0025)
		- Added several world quests to Legion quest DB (2025.10.11.1452)
		- Added early to mid campaign Stormheim (Alliance/Neutral) leveling quests to DB (2025.10.12.0716)
		- Added more Stormheim and other Legion Remix quests to the DB (2025.10.13.0220)

	RQEFrame.lua
		- Added new function RQE.GetSeparateStepText() to standardize how separate step text is retrieved for tooltips and frame rendering, improving maintainability and consistency. (2025.10.05.2235)
		- Updated tooltip and text-rendering logic to use RQE.GetSeparateStepText() instead of directly accessing RQE.SeparateStepText:GetText(), ensuring dynamic compatibility with the new rich-text rendering system. (2025.10.05.2235)
		- Added a dedicated container for hover buttons inside RQE:CreateStepsText(StepsText, CoordsText, MapIDs) to isolate tooltip overlays from the global UI (2025.10.06.0640)
		- Updated the rendering call for quest step text to specify the new container (2025.10.06.0640)
		- Fixed Initialize/UpdateSeparateFocusFrame function as it was displaying no step information when DirectionText exists starting with a 2/1 denoting steps (2025.10.11.1452)
		- Fixed SeparateFocusFrame that was displaying "1/0: No step..." when quest not in DB (2025.10.12.0716)

	WaypointManager.lua
		- Modified debug print to require specific debugLevel setting (2025.10.06.2234)


11.2.0.7 (2025.10.05)

	**HIGHLIGHTS**
		- Fixed RQE:QuestRewardsTooltip() function to include additional choice rewards as these were previously not showing up reliably (2025.09.22)
		- Improved multi-zone quest support: hotspot progress is now preserved when moving between zones (2025.09.23)
		- Fixed step progression with Blizzard waypoints: objectives now advance correctly even when waypointText is present (2025.09.23)
		- Improved waypoint reliability: fallback waypoints are now automatically created from Blizzard’s quest directions (2025.09.23)
		- Objective-aware guidance and marking: hotspots (`oI`) and npcTargets (`obj`) tied to completed objectives are now automatically filtered out, improving accuracy and reducing noise (2025.09.24)
		- Custom waypoint labels: coordinateHotspots may now include a wayText field. If present, the waypoint will display this custom text instead of the default “QID QuestName”. This allows authors to show context-specific guidance like “Collect the Book” or “Open the Chest” right on the map (2025.09.25)
		- Added new file to maintain what the API is with the current Blizzard system to future-proof and add for eventual functionality across other game versions (2025.09.26)
		- Waypoint labels are now more consistent: when Blizzard directions or DB hotspots aren’t available, fallback waypoints always use “QID: ###, Quest Name” instead of sometimes reverting to just the quest name (2025.09.27)
		- Fixed auction house purchase macros: `"x"` quantities are now resolved dynamically from quest objectives, ensuring correct counts across all objectives (2025.09.30)
		- Improved waypoint title handling in WaypointManager.lua: waypoints now consistently use hotspot wayText (via _currentHotspotIdx), correctly fall back when no direction text is available, and no longer revert to raw "QID: ###, Quest Name" strings. (2025.09.30)
		- Improved waypoint stability and accuracy:
			• Added continent-level fallback waypoints when zone locations aren’t available, so guidance never disappears.  
			• Waypoints now respect Blizzard’s built-in directions when present, avoiding confusing switches.  
			• Custom waypoint labels (wayText) are preserved more reliably when moving between hotspots. (2025.10.02)
		- Added functionality to track location by a set location or that of coordinates in an array, to also include mapID and/or continentID (2025.10.02)
		- Improved waypoint accuracy for searched quests: waypoints now correctly prioritize zone locations and only use continent fallbacks when outside the target area. (2025.10.04.1513)
		- Fixed an issue where waypoints sometimes appeared in the wrong map or wouldn’t recreate after the first click. (2025.10.04.1513)
		- Smarter searched-quest behavior: the “W” button now reliably creates or refreshes waypoints for quests you haven’t picked up yet. (2025.10.04.1513)
		- Updated NPC interaction macros to automatically use RQE’s built-in marker system, ensuring more consistent marking of quest givers and targets. (2025.10.04.1513)
		- Improved waypoint creation logic: searched quests without Blizzard direction text now correctly generate fallback waypoints, and tooltip data auto-refreshes for more accurate coordinate display. (2025.10.04.2046)
		- Improved event-type quest handling: RQE now advances steps for quests that are Ready for Turn-In even when objectives never flag as completed [via new CheckDBComplete support in Core.lua]. (2025.10.05.0301)

	Buttons.lua
		- Modified code in the RQE.UnknownButtonTooltip function to use RQE.GetPrimaryLocation instead of dbEntry.location to accommodate a location array in the DB (2025.10.02)
		- Updated RQE.UnknownButtonTooltip to reflect more accurate coordinate with locations array (2025.10.03.1419)
		- Fix for the waypoint creation to direct player to searched quests flagged as not yet picked up & completed in the RQE.UnknownQuestButtonMouseDown function (2025.10.03.1419)
		- Updated RQE.UnknownQuestButtonMouseDown function (2025.10.04.1402)
		- Updated RQE.UnknownQuestButtonMouseDown to correctly handle searched-quest waypoint creation across both mapID and continentID contexts. The function now passes the appropriate map or continent reference into RQE:CreateSearchedQuestWaypoint, ensuring accurate resolution of DB location arrays. (2025.10.04.1513)
		- Replaced redundant final debug print using undefined coordinate variables with context-aware output reflecting the selected map/continentID target for clearer feedback. (2025.10.04.1513)
		- Cleaned up click event logic and ensured that the W-button consistently creates waypoints on repeated clicks, resolving the “only creates once” behavior. (2025.10.04.1513)
		- Cleaned up code (2025.10.04.2046)

	Core.lua
		- Cleaned up spacing in the code (2025.09.22)
		- Resolved an issue in RQE:StartPeriodicChecks() where step progression would not update when waypointText was present. Steps now advance correctly while waypoints continue to follow Blizzard’s provided waypointText. (2025.09.23)
		- Fixed nil error when fetching questName within RQE.ObtainSuperTrackQuestDetails() function (2025.09.23)
		- Added objective-aware NPC marking: `npcTargets` may now include `obj` (objectiveIndex). Mobs tied to completed objectives are skipped automatically (2025.09.24)
		- Introduced local `_IsObjectiveComplete()` to decouple from WPUtil scope and ensure reliable checks (2025.09.24)
		- Filter `npcTargets` when building the current step’s `mobList`; only unfinished-objective entries are included (backwards compatible when `obj` is omitted) (2025.09.24)
		- `TryMarkUnit()` also short-circuits marking if a mob has `obj` and its objective is complete (belt-and-suspenders) (2025.09.24)
		- Reduced mouseover lag: added a small cache of the current step’s `mobList` keyed by `questID`/`stepIndex`; the list rebuilds only when those change (2025.09.24)
		- Removed noisy debug print during list construction; marking/debug output now occurs only when a unit is actually processed (2025.09.24)
		- Updated RQE:SearchPreparePurchaseConfirmAH(): quantity `"x"` is now resolved dynamically using quest objectives (`numFulfilled` / `numRequired`) instead of hard-coded objective #1. The function loops across all objectives to match the relevant item and calculates the remaining needed count correctly. This fixes auction-house macros that previously showed `0` quantity or fractional purchases. (2025.09.30)
		- Added RQE.DebugPrintPlayerContinentPosition() debug function to obtain current player coords as related to the continentID and coords (2025.10.02)
		- Modified code in the RQE.SaveCoordData(), UpdateFrame(), RQE.SearchModule:CreateSearchBox() and RQE:GetClosestFlightMasterToQuest() functions to use RQE.GetPrimaryLocation instead of dbEntry.location to accomodate a location array in the DB (2025.10.02)
		- Updated RQE.SaveCoordData(), UpdateFrame(), RQE.SearchModule:CreateSearchBox() and RQE:GetClosestFlightMasterToQuest(questID) functions to reflect more accurate coordinate with locations array (2025.10.03.1419)
		- Updated RQE.DebugPrintPlayerContinentPosition() function to print location and coordinateHotspots depending on flag from EventManager (2025.10.04.1402)
		- Enhanced RQE.DebugPrintPlayerContinentPosition(questID) to include database coordinate validation, prevent nil formatting errors, and dynamically print location or coordinateHotspots data based on quest state and DB structure. (2025.10.04.2046)
		- Updated RQE.DebugPrintPlayerContinentPosition() to skip coordinateHotspots output when the current quest step already defines them in the DB, preventing redundant prints and ensuring cleaner debug output. (2025.10.04.2148)
		- Improved event-type quest handling: RQE now advances steps for quests that are Ready for Turn-In even when objectives never flag as completed [via new CheckDBComplete support in Core.lua]. (2025.10.05.0301)
		- Cleaned up code and modified check for creating macro to be not in raid from the previous of being not in party OR raid (2025.10.05.0555)

	EventManager.lua
		- Cleaned up spacing in the code (2025.09.22)
		- Updated ZONE_CHANGED_NEW_AREA handling: RQE.WPUtil.ClearHotspotState now performs a full reset of visited hotspot states only for single-zone quest steps. For multi-zone quest steps (DB entries with hotspots across multiple mapIDs), it uses a light reset to preserve visited progress (2025-09-23)
		- Added delayed waypoint creation in EventManager.lua: when a super-tracked quest provides waypointText, RQE now waits 5 seconds before calling CreateUnknownQuestWaypointWithDirectionText, ensuring a fallback waypoint is placed using Blizzard’s direction text. (2025.09.23)
		- Added an UpdateFrame() function call within QUEST_WATCH_LIST_CHANGED event function higher up in the function (2025.09.23)
		- Added forced refresh of supertracked waypoint by removing the simulates RWButton click and then call instead ForceWaypointForSupertracked with a short delay to ensure the correct waypoint is set. (2025.09.27)
		- Added NAVIGATION_DESTINATION_REACHED and NEW_WMO_CHUNK event functions for the updating of the RQEFrame and waypoint via the SeparateButton as DirectionText would get updating [leaving SW Mage Tower/Wizard's Sanctum] and not update waypointText correctly (2025.09.27)
		- Fixed issue with SUPER_TRACKING_CHANGED where RQEFrame bits weren't updating properly when RQEQuestFrame wasn't visible [mythicMode enabled] (2025.09.27)
		- Increased C_Timer in PLAYER_ENTERING_WORLD event function to check if RQE macro is correct with the supertracked quest as this was a problem when dealing with the macro being from a searched quest on previous login (2025.10.03.1419)
		- Added flags and calling of the RQE.DebugPrintPlayerContinentPosition() function during QUEST_ACCEPTED and QUEST_TURNED_IN (2025.10.04.1402)

	QuestingModule.lua
		- Cleaned up spacing in the code (2025.09.22)
		- Fixed RQE:QuestRewardsTooltip() function to include additional choice rewards as these were previously not showing up reliably (2025.09.22)

	RQE.toc
		- Updated version# (2025.09.19)
		- Added RQE_API.lua to the TOC call (2025.09.26)

	RQE_API.lua
		- Added new file to maintain what the API is with the current Blizzard system to future-proof and add for eventual functionality across other game versions (2025.09.26)
		- Added and updated API calls and saving them to a table (2025.09.27)

	RQEDatabase.lua
		- Added some additional description and objective text within the DB (2025.09.22)
		- Added additional quests including questID 72396 that has multi-map visited bands support (2025.09.23)
		- Updated some of the profession quests to better handle coordinateHotspots and the applicable waypoint(s) in the DB entries (2025.09.23)
		- Fixed some quests in DB for Elwynn Forest (2025.09.23)
		- Added coding for the oI for coordinateHotspots [see WPUtil.lua] and obj for the npcTargets [see Core.lua] (2025.09.24)
		- Added additional quests in Legion and Duskwood (2025.09.27)
		- Updated profession quests for the coordinateHotspots for Valdrakken (Dragonflight) quests (2025.09.30)
		- Updates to some quests and added 'continentID' to questID 8149 (2025.10.02)
		- Added additional quests with continentIDs for quests in the coordinateHotspots (2025.10.03.1419)
		- Updates to some Duskwood quests to the DB (2025.10.04.1402)
		- Added Westfall quests to DB (2025.10.05.0555)

	RQEFrame.lua
		- Added check for if tracked quest was world quest so that the tooltip would only add an extra line above the RQE.SeparateStepText if it was not a world quest (2025.09.22)

	RQEMacro.lua
		- Updated RQE:GenerateNpcMacroIfNeeded(questID) to replace legacy /script SetRaidTarget("target",3) line with /run RQE:SetMarkerIfNeeded('target', 8). This change standardizes marker assignment through RQE’s internal handler, ensuring consistent icon logic and compatibility with NPC marker validation routines. (2025.10.04.1513)

	WaypointManager.lua
		- Extended RQE:CreateWaypoint() to support hotspot-specific wayText. If the current step uses coordinateHotspots and the active hotspot includes wayText, that string overrides the default waypoint title. (2025.09.25)
		- Updated RQE:CreateWaypoint(): default title now uses GetWaypointTitle() so fallbacks are always in “QID: ###, Quest Name” format instead of plain questName. (2025.09.27)
		- Adjusted duplicate-coordinate skip logic: waypoint is only skipped if both coordinates and title match, allowing title refresh without coordinate change. (2025.09.27)
		- Updated RQE:GetWaypointTitle() to respect the currently selected hotspot index (RQE._currentHotspotIdx) before falling back to coordinate-matching. This ensures the waypoint label stays stable as the player moves instead of reverting to the quest’s base title. (2025.09.30)
		- Fixed RQE:CreateUnknownQuestWaypointWithDirectionText() running even when no valid direction text was available. Added an early bail-out to re-route to the NoDirectionText handler. (2025.09.30)
		- Updated RQE:OnCoordinateClicked() to use GetWaypointTitle() for all waypoint creation instead of building raw "QID: ###, Quest Name" strings. Prevents title regressions and ensures hotspot wayText is consistently honored. (2025.09.30)
		- Added support for remembering and reusing the last stored wayText from SelectBestHotspot. This ensures waypoint titles remain consistent when switching between continent and zone hotspots, instead of falling back prematurely to quest titles or Blizzard waypoint text. (2025.10.02)
		- Updated RQE:CreateSearchedQuestWaypoint to more accurately create waypoint when pointing to a quest giver for a searched quest that the player doesn't have and is incomplete following the creation of the  locations array (2025.10.03.1419)
		- Updated RQE:CreateWaypoint() to support forced waypoint recreation via the RQE.isForcedWaypoint flag, bypassing duplicate-coordinate suppression for searched quests and manual waypoint triggers. Added corresponding debug output for transparency (2025.10.04.1402)
		- Updated RQE:CreateSearchedQuestWaypoint() to pass mapID into RQE.GetPrimaryLocation() for precise resolution of locations entries, including continentID-based coordinates. Added forced waypoint creation handling to allow multiple re-creations and fixed the “only creates once” behavior for searched quests (2025.10.04.1402)
		- Fixed location prioritization logic in RQE:CreateSearchedQuestWaypoint(questID, mapID) where continent-level coordinates were being used even when the player was inside the specific zone (mapID match). The function now correctly prefers mapID-based waypoints when present and falls back to continentID only when necessary. (2025.10.04.1513)
		- Adjusted continent waypoint creation to use the actual continent mapID rather than the current player zone, preventing misplaced continent-level waypoints. (2025.10.04.1513)
		- Verified consistency with forced waypoint creation via RQE.isForcedWaypoint, ensuring repeated searched-quest clicks always trigger fresh waypoint placement. (2025.10.04.1513)
		- Added conditional direction text handling in RQE:CreateSearchedQuestWaypoint(questID, mapID). The function now checks C_QuestLog.GetNextWaypointText() for valid Blizzard direction text and automatically falls back to RQE:CreateUnknownQuestWaypointNoDirectionText() when none is found. This prevents the creation of empty or misleading waypoints for quests without waypointText. (2025.10.04.2046)
		- Updated RQE:CreateUnknownQuestWaypointNoDirectionText(questID, mapID) to synchronize tooltip coordinate variables (DatabaseSuperX, DatabaseSuperY, and DatabaseSuperMapID) when a waypoint is created. Added automatic tooltip refresh for the “W” button when visible, ensuring coordinate display updates instantly without requiring mouseover. (2025.10.04.2046)

	WPUtil.lua
		- Cleaned up spacing in the code (2025.09.23)
		- Added objective-aware hotspot filtering: hotspots can now include `oI` (objectiveIndex). When the associated objective is complete, those hotspots are automatically excluded from selection (2025.09.24)
		- NormalizeCoordinates now carries `oI` through from DB entries (no change required for legacy `coordinates` or hotspots without `oI`) (2025.09.24)
		- Added helpers `IsObjectiveComplete()` and `FilterEligibleHotspots()`; filtering is applied at the start of `SelectBestHotspot()` (2025.09.24)
		- Rebuilds `priorityBands` after filtering to keep band/debug logic accurate; preserves `minSwitchYards` / `visitedRadius` per hotspot (2025.09.24)
		- Added a safety guard so throttled early-returns don’t reference a filtered-out hotspot (2025.09.24)
		- Fixed a rare crash in SelectBestHotspot: if a hotspot tied to a completed objective was filtered out, the function could still reference an invalid st.currentIdx. The index is now validated after filtering, preventing nil errors and ensuring a new hotspot is properly reselected. (2025.09.24)
		- EnsureWaypointForSupertracked() now passes a title from GetWaypointTitle() instead of nil, preventing unwanted fallbacks to plain questName. (2025.09.27)
		- Updated debug print for the waypointTitle labeled "ttl" within the RQE:EnsureWaypointForSupertracked() function (2025.09.30)
		- Added continent-level fallback resolution for hotspot selection when no same-map hotspot is available. This allows quests to retain meaningful waypoint guidance at the continent scale before zone entry. (2025.10.02)
		- Updated hotspot switching logic to respect Blizzard’s waypointText when available. Now prevents premature switching from continent → zone hotspots unless the player is physically in the destination zone, while still propagating custom wayText when Blizzard does not provide one. (2025.10.02)
		- Persisted last used wayText into _hotspotState when selecting a hotspot. This ensures that EnsureWaypointForSupertracked and GetWaypointTitle can consistently reuse the same text across hotspot transitions, instead of falling back to quest titles. (2025.10.02)
		- Added RQE.GetPrimaryLocation(dbEntry) helper function that is now called within Buttons.lua and Core.lua when tracking the location of the quest start (2025.10.02)
		- Fix to RQE.GetPrimaryLocation helper function for the handling of the location code and locations array (2025.10.03.1419)
		- Extended RQE.GetPrimaryLocation(dbEntry) to accept an optional targetMapID argument, enabling direct resolution of specific map or continent coordinates. Added short-circuit check within iteration loop to immediately return the matching entry. This ensures continent-level waypoints (e.g., mapID 13) resolve correctly when invoked via searched-quest buttons (2025.10.04.1402)
		- Refined RQE.GetPrimaryLocation(dbEntry, targetMapID) to improve map priority resolution logic. The function now strictly prioritizes player mapID matches before evaluating explicit targetMapID and continentID entries, ensuring correct location selection in multi-map DB entries. (2025.10.04.1513)
		- Added internal guards to skip invalid coordinate entries and prevent cross-map preference inversion (ensuring mapID entries always take precedence when both exist). (2025.10.04.1513)
		- Finalized reliable fallback chain: mapID → targetMapID → continentID → first valid, guaranteeing predictable behavior across all search and creation contexts. (2025.10.04.1513)

11.2.0.6 (2025.09.19)

	**HIGHLIGHTS**
		- Players can now use the Blizzard Objective Tracker to super track quests and have the RQEFrame (quest help direction frame) populate correctly (2025.09.19)

	Core.lua
		- Cleaned up old debug code (2025.09.19)
		- Better handling during UpdateFrame of RQEFrame so that the supertracked quest isn't being registered twice in the event handling (2025.09.19)

	EventManager.lua
		- Added coding to SUPER_TRACKING_CHANGED event function to correctly handle super tracking button presses within the default Blizzard Objective Frame (2025.09.19)

	RQE.toc
		- Updated version# (2025.09.15)

	RQEDatabase.lua
		- Updated some side-quest direction for Horrific Vision: Orgrimmar (2025.09.19)

	RQEMacro.lua
		- Cleaned up old debug code (2025.09.19)

	WaypointManager.lua
		- Cleaned up old debug code (2025.09.19)


11.2.0.5 (2025.09.17)

	**HIGHLIGHTS**
		- Waypoints for coordinateHotspots update on player movement to direct player to the correct quest blob for the supertracked quest (2025.09.15)
		- Waypoints in use for coordinateHotspots will now select the best location for doing a quest step and create waypoint to another location on proximity after previous hotspot visited with better drops (2025.09.15)
		- Functionality finally added to quests where auto-completable is available (2025.09.17)

	Buttons.lua
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE.Buttons.ClearButtonPressed() and RQE.Buttons.CreateRWButton(RQEFrame) functions (2025.09.15)

	Core.lua
		- Added call to RQE.CheckAndClickSeparateWaypointButtonButton(), at the top of the StartPerdiodicChecks function call to click the that button when initially run as sometimes a waypoint can be created even if the mapID for waypoint doesn't match that of player currentmapID (2025.09.15)
		- Added functionality to update waypoint location when player moves, but only on the whole number for the x, y coordinates (2025.09.15)
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE:SetTomTomWaypointToClosestFlightMaster() function. (2025.09.15)
		- Modified colorizeObjectives to use hex color helpers, in Core.lua (2025.09.17)
		- Added functionality to show dialog box Auto Complete dialog box when clicking on questID or questName in the RQEFrame/RQEQuestFrame, and objectives in RQEQuestFrame (2025.09.17)
		- Added functions that check to see if any quests, not being watched, have an auto-complete dialog available for immediate turn in and if so will watch quest or quests (2025.09.17)

	EventManager.lua
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE:ToggleFramesAndTracker() functions and VARIABLES_LOADED, QUEST_REMOVED and QUEST_TURNED_IN event functions (2025.09.15)
		- Added coding calls for RQE.WPUtil.ClearHotspotState() to be either hard (true) or soft (false) resets for the visitRadius and unlocked priorityBias (2025.09.15)
		- Removed RQE.WPUtil.ClearHotspotState() function call within QUEST_LOG_CHANGE and placed in SUPER_TRACKING_CHANGED and QUEST_WATCH_LIST_CHANGED as soft resets (2025.09.15)
		- Fixes to better update the scenario/dungeon/mythic frame when leaving an instance (UPDATE_INSTANCE_INFO) or on ZONE_CHANGED, ZONE_CHANGED_NEW_AREA, QUEST_WATCH_LIST_CHANGED (2025.09.16)
		- Added function call to PLAYER_ENTERING_WORLD to watch any quests, not currently watched, that can be immediately turned in (2025.09.17)
		- Fixed issue with hs.mapID being invalid if hs.continentID was used in coordinateHotspots (2025.10.02)

	QuestingModule.lua
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in UpdateRQEQuestFrame() function, after QuestLogIndexButton is pressed. (2025.09.15)
		- Added 'return' to button clicks within RQE.bonusQuestLabel:SetScript("OnMouseDown"... and UpdateRQEQuestFrame() function (2025.09.17)
		- Modified colorizeObjectives to use hex color helpers, in Core.lua (2025.09.17)

	RQE.toc
		- Updated version# (2025.09.15)
		- Added HereBeDragons to the list of libraries for distance calculation (2025.09.15)

	RQEDatabase.lua
		- Added coordinateHotspots in place of coordinates in questID 84776: "A Call to Delves" due to the multiple locations for delves, but only in Isle of Dorn, for now (2025.09.15)
		- Updated questID 90705: "Lorewalking" description to better describe the alternate turn-in locations (2025.09.15)
		- Updated and finished testing questID 52: "Protect the Frontier" with coordinateHotspots and priorityBias functional (2025.09.15)
		- Added additional fixes and updates to the DB which include more of the coordinateHotspots to be used with multiple waypoints for a single objective (2025.09.16)
		- Updated description and macros that used the old 'RQE:BlizzObjectiveTracker()' method to hide the tracker for blizzard tracker to come up for auto-complete quests as this functionality is now part of add-on. (2025.09.17)

	RQEFrame.lua
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE:CreateStepsText(StepsText, CoordsText, MapIDs) function. (2025.09.15)
		- Fixed nil error within waypointText of WaypointButton:SetScript("OnClick", function() within the larger RQE:CreateStepsText() function (2025.09.15)
		- Added 'return' to button clicks within RQE.QuestIDText:SetScript("OnMouseDown"... and RQE.QuestNameText:SetScript("OnMouseDown"... (2025.09.17)
		- RQEFrame quest tooltip now uses the RQE.colorizeObjective function (2025.09.17)

	RQEMinimap.lua
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE.ToggleBothFramesfromLDB() function. (2025.09.15)

	WaypointManager.lua
		- Updated RQE:CreateWaypoint(x, y, mapID, title) function to generate waypoints correctly when dealing with same mapID for coordinateHotspots and commented out the code to generate map pin (2025.09.15)
		- Many examples of 'TomTom:AddWaypoint' being replaced with the RQE.Waypoints:Replace() function call in WPUtil (2025.09.15)
		- Set 'RQE._currentTomTomUID' to nil after TomTom.waydb:ResetProfile() in RQE:CreateUnknownQuestWaypointWithDirectionText(), RQE:CreateUnknownQuestWaypointNoDirectionText() and RQE:CreateUnknownQuestWaypointForEvent(), and RQE:CreateWaypointForStep() functions (2025.09.15)

	WPUtil.lua
		- Added RQE.Waypoints = RQE.Waypoints or {} to list of addon tables (2025.09.15)
		- Added RQE.Waypoints:Replace(mapID, xNorm, yNorm, title) function for replacing waypoints when new waypoints for a supertracked quest are closer (2025.09.15)
		- Added _playerDistanceSqFlexible(hmap, hx, hy) helper to determine squared distance, in yards, to nearest coordinate block (2025.09.15)
		- Significant updates to RQE.WPUtil.SelectBestHotspot(questID, stepIndex, step) function to better handle when coordinateHotspots are on the same mapID as player (2025.09.15)
		- Added temporary RQE:MaybeUpdateWaypointOnSnap(elapsed) function, which after initial testing failed to live up to expectations and was replaced, but keeping this dead function in place, for now (2025.09.15)
		- Added HereBeDragons and local variables to the top of file (2025.09.15)
		- Added RQE.WPUtil.DebugDumpBands for debug langauge on distance to the priorityBias bands within the coordinateHotspots (2025.09.15)
		- Added _fmtHotspot and _dbgMarkVisited to flag when a priorityBias has been unlocked following visitedRadius being reached for previous priorityBias (2025.09.15)
		- Added _dbgEligibleBands and updated _eligibleBands functions to list which priorityBias has been unlocked for waypoint creation (2025.09.15)
		- Added  _getHBD(), _zoneDeltaYards and RQE.WPUtil.DeltaYards to calculate the distance to waypoint associated with the coordinateHotspot used (2025.09.15)
		- Updated RQE.WPUtil.NormalizeCoordinates() as well as _updateVisitedBands to update band unlock (2025.09.15)
		- Updated RQE.WPUtil.SelectBestHotspot() and RQE.WPUtil.ClearHotspotState() functions to better handle the priorityBias and visitedRadius in the DB entries while continuing to work with 'coordinates' (2025.09.15)
		- Added SlashCmdList.RQEDUMP = function() to call debug print out of distance and information on which bands are unlocked (2025.09.15)


11.2.0.4 (2025.09.15)

	**HIGHLIGHTS**
		- Better handling of waypoint creation when waypointText exists directing player to a portal or other transition method between zones (2025.09.12)
		- When quest was complete waypoint wouldn't be created unless player was already in correct zone, but now will provide better waypoint direction to quest turn in when zone transitions/portals exist (2025.09.13)
		- Added variable checks of RQE.DontPrintTransitionBits to ensure that text wasn't excessively/unintentionally printing for transition direction (2025.09.13)
		- Drop-down option exists for player to get directions to closest flight master, but enableTravelSuggestions must be enabled in the configuration settings (2025.09.13)
		- Quest Objectives truncated for better visibility of quest objective step and addon's stepText guidance (2025.09.14)
		- Added new feature to direct player to best coordinates when dealing with multiple quest blobs/turn-in locations for a given quest step (2025.09.15)

	Buttons.lua
		- Fixed nil error of missing RQE.AddonSetStepIndex within RQE.UnknownButtonTooltip = function() and nil check for RQE.WPxPos (2025.09.13)
		- Fixed issue where waypoint was disappearing when mousing over "W" button in RQEFrame when waypointText existed for quest either in or not in DB (2025.09.13)
		- Removed RQE:StartPeriodicChecks() function call within RQE.UnknownButtonTooltip to improve addon performance (2025.09.13)
		- Updated RQE.UnknownButtonTooltip = function() so that coordinates and coordinateHotspots are assessed in determining coordText in the array (2025.09.15)

	Core.lua
		- Updated RQE:StartPeriodicChecks() function to better handle situations with waypointText and CheckDBZoneChange scenarios (2025.09.12)
		- Updated RQE:GetClosestFlightMaster() function to only check the Alliance/Neutral or Horde/Neutral flight paths based on current faction info for taxi suggestion (2025.09.12)
		- Added RQE:FindQuestZoneTransition() function to handle when waypointText exists and points to location other than current step's (see RQE:StartPeriodicChecks() changes) waypoint information (2025.09.12)
		- Added check for waypointText to RQE.CheckAndClickWButton() function and if waypointText exists it will no longer call RQE.CheckAndClickSeparateWaypointButtonButton() function (2025.09.13)
		- Added RQE.getQuestData to the RQE:CheckAndCreateSuperTrackedQuestWaypoint() function (2025.09.13)
		- Modified RQE:StartPeriodicChecks() function to only run the self:ClickWaypointButtonForIndex(finalStepIndex), with quest ready for turn in if there is no waypointText (2025.09.13)
		- Added RQE:AskSetWaypointToClosestFlightMaster() and RQE:SetTomTomWaypointToClosestFlightMaster() functions to provide a pop-up asking player if they want directions to closest flight master (2025.09.13)
		- Modified RQE:GetClosestTrackedQuest(), PrintQuestStepsToChat(questID), RQE:FindQuestZoneTransition(questID) and RQE:GetClosestFlightMasterToQuest(questID) to work with 'coordinates' and 'coordinateHotspots' (2025.09.15)

	EventManager.lua
		- After firing of ZONE_CHANGED_NEW_AREA event function will run the RQE:FindQuestZoneTransition() function to find correct location to place waypoint for next step (2025.09.12)
		- Cleaned up debug language within the ZONE_CHANGED_NEW_AREA event function (2025.09.12)
		- Added call to RQE:FindQuestZoneTransition() function within PLAYER_CONTROL_GAINED event function to check for waypointText for next step upon landing from Taxi (2025.09.13)
		- Added PLAYER_CONTROL_LOST event function to include when waypoints could be created once again following landing from Taxi (2025.09.13)
		- Added helper calls for clearing and adding hotspot coordinate information for updating code prior to creating waypoint on PLAYER_ENTERING_WORLD, ZONE_CHANGED, ZONE_CHANGED_NEW_AREA, QUEST_LOG_UPDATE (2025.09.15)
		- Modified code for QUEST_WATCH_UPDATE to obtain coordinate information when dealing with coordinateHotspots (2025.09.15)

	QuestingModule.lua
		- Cleaned up debug language within the clicking of the QuestLogIndexButton inside the RQEQuestFrame (2025.09.12)
		- Modified the print out following clicking of QuestLogIndexButton to check if enableTravelSuggestions is enabled before running the RQE:RecommendFastestTravelMethod() function (2025.09.12)
		- Added drop-down menu option to RQE Quest Frame to call RQE:SetTomTomWaypointToClosestFlightMaster() function (2025.09.13)

	RQE.toc
		- Updated version# (2025.09.08)

	RQEDatabase.lua
		- Added some Delve quests for The War Within expansion (2025.09.13)
		- Added a few WQ for Legion/Battle for Azeroth and some additional quests in The War Within (2025.09.14)
		- Added coordinateHotspots in place of coordinates in questID 90705: "Lorewalking" due to the multiple turn-in locations which include Stormwind, Orgrimmar and Dornogal (2025.09.15)

	RQEFrame.lua
		- Commented out the RQE:ClickWaypointButtonForNextObjectiveIndex(nextObjectiveIndex, questData) function as this is no longer used (2025.09.12)
		- Modified the RQE.ClickUnknownQuestButton() function for better handling of waypoint creation when waypointText exists (2025.09.12)
		- Removed the RQE:CreateUnknownQuestWaypoint() function call within RQE.ClickUnknownQuestButton() as this now first calls RQE:FindQuestZoneTransition(), which then does waypoint creation (2025.09.12)
		- Added drop-down menu option to RQEFrame to call RQE:SetTomTomWaypointToClosestFlightMaster() function (2025.09.13)
		- Added validation check to see if waypointText exists within the RQE:CreateStepsText(StepsText, CoordsText, MapIDs) function and if not it will C_Map.ClearUserWaypoint() (2025.09.13)
		- Simplified the RQE.ClickUnknownQuestButton() function by removing unnecessary code (2025.09.13)
		- Quest Objectives are truncated (limit to one paragraph and also truncated to limit to set number of characters) so that objective steps and addon's step guidance is better able to be displayed (2025.09.14)
		- Modified the RQE.GetTooltipDataForCButton() function so that tooltip of coordText is correct when hovering over the "*" button in that frame for 'coordinates' and 'coordinateHotspots' (2025.09.15)

	WaypointManager.lua
		- Within the RQE:CreateUnknownQuestWaypoint() function a call is made to RQE:FindQuestZoneTransition() instead of the RQE:CreateUnknownQuestWaypointWithDirectionText() function (2025.09.12)
		- Mostly rewrite of RQE:CreateUnknownQuestWaypointWithDirectionText() to handle waypoint creation when waypointText exists (2025.09.12)
		- Added RQE.NearestFlightMasterSet variable check within functions that create waypoints to ensure that waypoint isn't overridden when player is seeking direction to nearest flight master (2025.09.13)
		- Fixed RQE:CreateUnknownQuestWaypointWithDirectionText(questID, mapID) function as waypoint wasn't being created when flagged C_QuestLog.ReadyForTurnIn() and had waypointText (2025.09.13)
		- Cleaned up waypointTitle so that more information would be shown and now also when waypointText exists will include this information in the waypointTitle (2025.09.13)
		- Fixed waypoint creation in RQE:CreateWaypoint(), RQE:CreateWaypoint(), and RQE:CreateWaypointForStep() functions to work with 'coordinates' and 'coordinateHotspots' array (2025.09.15)

	WPUtil.lua
		- Added RQE.WPUtil and RQE.WPUtil._hotspotState tables (2025.09.15)
		- Added coordinateHotspot Defaults (2025.09.15)
		- Modified RQE:GetStepCoordinates(stepIndex) function to work with either 'coordinates' or 'coordinateHotspots' (2025.09.15)
		- Added helpers to deal with 'coordinateHotspots' functionality (2025.09.15)


11.2.0.3 (2025.09.08)
		
	**HIGHLIGHTS**
		- Adjusted placement of the ObjectiveTrackerFrame to conform with the default location of the RQEQuestFrame (2025.08.23)
		- Added GARRISON_MISSION_COMPLETE_RESPONSE event function with updates to the RQEFrame and RQEQuestFrame (2025.08.23)
		- Added enableMouseOverMarking and enableTravelSuggestions to configuration options (2025.09.08)
		- Added function that checks to see if target has correct raid marker following press of RQE Macro button, and marks target if it doesn't (2025.09.08)
		- Adjusted when and how raid markers clear when pressing RQE Macro button as this was previously resulting in raid marker clearing due to raid marker already being applied on mouseover and target acquisition before mark would've been applied (2025.09.08)

	Config.lua
		- Added enableMouseOverMarking and enableTravelSuggestions options to configuration (2025.09.08)

	Core.lua
		- Fixed error when running the RQE:ConfirmAndPurchaseCommodity(itemID, quantity) function for purchasing an item from the auction house via RQE magic macro button (2025.08.14)
		- Added additional debug info for Saving/Restoring Tracked quests for character (2025.08.22)
		- Adjustment to debug print messages within the RQE:RecommendFastestTravelMethod(questID) function (2025.08.22)
		- Adjusted placement of the ObjectiveTrackerFrame to conform with the default location of the RQEQuestFrame (2025.08.23)
		- Added enableMouseOverMarking and enableTravelSuggestions options to local defaults (2025.09.08)
		- Added helper function to see if quest was being searched/tracked/watched (2025.09.08)
		- Added function that checks to see if target has correct raid marker following press of RQE Macro button, and marks target if it doesn't (2025.09.08)

	EventManager.lua
		- Additional fixes for the scenario frame remaining with completed objectives even after the conclusion of the scenario (2025.08.14)
		- Added RQE.UpdateScenarioFrame() function call to SCENARIO_CRITERIA_UPDATE event function (2025.08.19)
		- Added MINIMAP_UPDATE_ZOOM with proper handle for the CheckDBZoneChange with the MINIMAP_UPDATE_ZOOM event function and created PLAYER_MAP_CHANGED event function (2025.08.23)
		- Added GARRISON_MISSION_COMPLETE_RESPONSE event function with updates to the RQEFrame and RQEQuestFrame (2025.08.23)
		- Update to BAG_UPDATE event function to update RQEQuestFrame (2025.08.23)
		- Added RQE:StartPeriodicChecks() function call to within QUEST_WATCH_LIST_CHANGED, but may remove later (2025.08.28)
		- Added RQE.UpdateScenarioFrame() and RQE.updateScenarioUI() for scenario frame updates to the QUEST_WATCH_LIST_CHANGED event function (2025.08.29)
		- Enabled QUEST_CURRENCY_LOOT_RECEIVED event function (2025.09.08)
		- After GOSSIP_CLOSED fires will only clear the raid marker from target if it has the circle or "2" for the raid marker idx as this corresponds to the gossip choices fired from the RQE Macro button press (2025.09.08)
		- After the firing of ZONE_CHANGED and ZONE_CHANGED_NEW_AREA an update to the scenario frame is fired (2025.09.08)
		- Clears the raid marker on target if quest is no longer being tracked/watched when QUEST_CURRENCY_LOOT_RECEIVED or QUEST_LOOT_RECEIVED event functions fire (2025.09.08)
		- Commented out the code to save event info when QUEST_CURRENCY_LOOT_RECEIVED or QUEST_LOOT_RECEIVED event functions fire (2025.09.08)
		- Removed clearing of raid marker from target when QUEST_FINISHED event function fires as this was clearing the raid marker at an incorrect time (2025.09.08)

	QuestingModule.lua
		- Added additional nil checks within the RQE.UpdateScenarioFrame() function as well as a call to update the RQEQuestFrame (2025.08.15)
		- Removed the RQE.UpdateScenarioFrame() function call when updating the RQE Quest Frame as this was causing increased lag (2025.09.08)

	RQE.toc
		- Updated Interface# and version# (2025.08.14)

	RQEDatabase.lua
		- Added a few profession quests in the K'aresh zone (2025.08.14)
		- Updated info for questID 85949 in the DB (2025.08.15)
		- Added several Legion class order hall quests to the DB (2025.08.18)
		- Added intro to additional Legion class order hall for Druid, Priest, Rogue and Monk to the DB (2025.08.19)
		- Updated K'aresh campaign quests for raid story mode in DB (2025.08.19)
		- Added most of the Warlock class order hall quests to DB (2025.08.20)
		- Added additional class order hall quests to DB (2025.08.22)
		- Updated to Elwynn Forest quest DB (2025.08.23)
		- Updates to world quests in Legion (2025.08.23)
		- Added Eastern Kingdoms Cup courses, some Dragonflight profession quests, and world quests to DB (2025.08.28)
		- Added additional delve and WQ to the quest DB (2025.08.29)
		- Adjusted macros so that a check is carried out of the target before actually applying/improper clearing of marker from target (2025.09.08)

	RQEMacro.lua
		- Enabled the macro creation for setting a raid marker on target if quest is being searched due to the player not having the quest and needing directions for quest pickup (2025.09.08)


11.2.0.2 (2025.08.12)

	**HIGHLIGHTS**
		- Fixed several campaign quests in chapters 1 thru 3 of the K'aresh campaign (2025.08.11)
		- Completed chapter 4 of K'aresh campaign quests in DB for player access (2025.08.12)

	EventManager.lua
		- Update Scenario Frame after a brief delay following a zone change (2025.08.11)

	QuestingModule.lua
		- Fix for scenario frame continuing to exist after scenario is finished (2025.08.09)

	RQE.toc
		- Updated Interface# and version# (2025.08.08)

	RQEDatabase.lua
		- Added/updated world quests in the K'aresh zone (2025.08.09)
		- Fixed several campaign quests in chapters 1 thru 3 of the K'aresh campaign (2025.08.11)
		- Completed chapter 4 of K'aresh campaign quests in DB for player access (2025.08.12)


11.2.0.1 (2025.08.08)

	**HIGHLIGHTS**
		- Fixes to missing definitions with Core, EventManager and RQEMacro that were missing/listed incorrectly (2025.08.08)
		- Completed chapter 3 of K'aresh campaign quests in DB for player access (2025.08.08)

	Core.lua
		- Updated UnitBuff to C_UnitAuras.GetBuffDataByIndex within the RQE.getCurrentBuffs() function (2025.08.08)

	EventManager.lua
		- Updated onTaxi to be OnTaxi for uniformity and added definitions that were missing in functions within the events (2025.08.08)
		- Added currentMinimapZone definition to handleZoneChange (2025.08.08)
		- Added mythicMode definition to updateScenarioUI() (2025.08.08)

	RQE.toc
		- Updated Interface# and version# (2025.08.06)

	RQEDatabase.lua
		- Completed chapter 3 of K'aresh campaign quests in DB for player access (2025.08.08)

	RQEMacro.lua
		- Fixed debugLog definition to be RQE.db.profile.debugLevel within RQEMacro:UpdateMagicButtonTooltip() function (2025.08.08)


11.2.0.0 (2025.08.06)

	**HIGHLIGHTS**
		- Completed chapter 1 and 2 of K'aresh campaign quests in DB for player access (2025.08.06)

	RQE.toc
		- Updated Interface# and version# (2025.08.05)

	RQEDatabase.lua
		- Completed chapter 1 and 2 of K'aresh campaign quests in DB for player access (2025.08.06)


11.1.5.4 (2025.08.04)

	**HIGHLIGHTS**
		- Added Wrath of the Lich King and Battle for Azeroth (Horde) quests to DB (2025.06.14)
		- Added Mists of Pandaria (Horde) quests to DB (2025.07.13)
		- Added Rise of the Red Dawn quests to DB (2025.07.13)
		- Added chapters 4 of 5 on the 11.2 K'aresh campaign quests to DB, but only the preliminary data is within the DB (2025.07.16)
		- Fixed issue with ClearPoints in VARIABLES_LOADED that was preventing RQEFrame from displaying in patch 11.2 (2025.07.13)
		- Fixed issue with ClearAllPoints() within QUEST_WATCH_UPDATE and QUEST_WATCH_UPDATE event functions as it was invalidating frame in 11.2 (2025.07.14)
		- Added Suramar and Argus campaign quests to DB (2025.07.19)

	Core.lua
		- Removed RQE.GetDataForAddon() duplicate function (2025.06.16)
		- Added questID 27779 "Gnomebliteration" stepIndex 1 to the blacklist for improvement (2025.07.03)
		- Fixed RQE:SearchPreparePurchaseConfirmAH that prevented auction purchase macro from purchasing if player had TSM loaded (2025.07.15)

	EventManager.lua
		- Added arg info for UNIT_AURA event function (2025.06.06)
		- Added arg info for OBJECT_ENTERED_AOI and OBJECT_LEFT_AOI event functions (2025.06.08)
		- Fixed issue with ClearPoints in VARIABLES_LOADED that was preventing RQEFrame from displaying in patch 11.2 (2025.07.13)
		- Fixed issue with ClearAllPoints() within QUEST_WATCH_UPDATE and QUEST_WATCH_UPDATE event functions as it was invalidating frame in 11.2 (2025.07.14)
		- Added separate section for UNIT_EXITING_VEHICLE to include function that checks quest progress status (2025.08.04)

	RQE.toc
		- Updated Interface# and version# (2025.06.03)

	RQEDatabase.lua
		- Added remainder of Dragonblight (Horde/Neutral) quests to DB (2025.06.06)
		- Added Grizzly Hills, Storm Peaks and Icecrown (Horde/Neutral) quests to DB (2025.06.06)
		- Added Stormheim (Horde/Neutral) quests to DB (2025.06.06)
		- Added Zuldazar (Horde/Neutral) quests for DB (2025.06.08)
		- Added Nazmir (Horde/Neutral) quests to DB (2025.06.09)
		- Added Vul'dun, start of Nazjatar (Horde) and War Campaign (Horde) quests to DB (2025.06.14)
		- Added Tirisfal Glades, Silverpine Forest, Hillsbrad Foothills, Hinterlands, Western Plaguelands, Burning Steppes, Swamp of Sorrows, Blasted Lands, Badlands, and Arathi Highlands (Horde) quests to DB (2025.06.16)
		- Added Northern Stranglethorn (Horde/Neutral) quests to DB (2025.06.18)
		- Added Cape of Stranglethorn, Northern Barrens, and Durotar (Horde/Neutral) quests to DB (2025.06.19)
		- Added Ashenvale, Southern Barrens, Dustwallow Marsh, and Stonetalon Mountains (Horde/Neutral) quests to DB (2025.06.21)
		- Added Alliance quests for Midsummer Festival (Honor the Flame/Desecrate this Fire) quests to DB (2025.06.23)
		- Added Legion Anduin Wrynn questline to DB (2025.06.23)
		- Added Thousand Needles and Desolace (Horde/Neutral) quests to DB (2025.06.23)
		- Added Feralas (Horde/Neutral) quests to DB (2025.06.25)
		- Added Horde quests for Midsummer Festival (Honor the Flame/Desecrate this Fire) quests to DB (2025.06.25)
		- Added Azshara, Mulgore and Felwood (Horde/Neutral) quests to DB (2025.06.27)
		- Added Mount Hyjal and Vashj'ir (Horde/Neutral) quests to DB (2025.06.28)
		- Added Deepholm (Horde/Neutral) quests to DB (2025.06.29)
		- Added Uldum (Horde/Neutral) quests to DB (2025.07.01)
		- Added Twilight Highlands (Horde/Neutral) quests to DB (2025.07.03)
		- Added The Jade Forest (Horde/Neutral) quests to DB (2025.07.05)
		- Added Valley of the Four Winds (Horde/Neutral) quests to DB (2025.07.10)
		- Added Krasarang Wilds and Kun-lai Summit (Horde/Neutral) quests to DB (2025.07.11)
		- Added Townlong Steppes (Horde/Neutral) quests to DB (2025.07.12)
		- Added Rise of the Red Dawn quests to DB (2025.07.13)
		- Added Dread Wastes (Horde/Neutral) quests to DB (2025.07.13)
		- Added additional side quests for K'aresh to the DB (2025.07.14)
		- Added chapters 4 of 5 on the 11.2 K'aresh campaign quests to DB (2025.07.16)
		- Added Suramar and Argus campaign quests to DB (2025.07.19)
		- Added some Warrior, Hunter, Warlock class quests, from Legion expansion, to DB (2025.07.21)
		- Removed thousands of duplicate quests, mostly from Legion expansion, from the DB (2025.07.22)
		- Added more Warrior, Hunter, Warlock, Death Knight, Demon Hunter, Paladin Legion class order hall quests to DB (2025.07.26)
		- Added some Monk, Mage, and Rogue Legion class order hall quests to DB (2025.07.27)
		- Added additional Legion class order hall quests and updated Cataclysm quest details in DB (2025.08.04)

	RQEMacro.lua
		- Added 'Weaken' to list of macro icons for the RQE Button (2025.07.03)
		- Modified macro information to include option for "Collect" (2025.07.10)
		- Added details to denote the correct tooltip iconID for escort quests (2025.07.13)
		- Modified macro information to include option for "Interact" (2025.07.21)


11.1.5.3 (2025.06.03)

	**HIGHLIGHTS**
		- Search function, within RQE addon, now also includes ability to search through description or objectives in the DB, and also includes clickable custom tooltip for when player is not on the searched quest (2025.05.12)
		- Added RQE:MarkQuestMobOnMouseover() function for the purpose of setting raid marker on mouseover/target of specific mob(s) in DB for the supertracked quest (2025.05.18)
		- Set small delay following PLAYER_ENTERING_WORLD before UpdateRQEQuestFrame() fires as the RQEQuestFrame wasn't updating the quest objectives reliably (2025.05.18)
		- Added suggestedSize and levelText to include suggested group size for a quest within the questLevel brackets if it recommends a group to complete quest (2025.05.18)

	Core.lua
		- Can now use search function to search quest description or quest objectives, in addition to the already existing questID and/or questName (2025.05.12)
		- Added custom tooltip functionality for searched quests so player can see the description and objectives when clicking the questName following a search (2025.05.12)
		- Added & Removed RQE:CraftRecipeSmart(spellID, quantity) as this is a feature that won't work to craft a number of items based on objective status as the C_TradeSkillUI.CraftRecipe API is restricted (2025.05.14)
		- Added RQE:MarkQuestMobOnMouseover() function for the purpose of setting raid marker on mouseover/target of specific mob(s) in DB for the supertracked quest (2025.05.18)
		- Fixed RQE.ObtainSuperTrackQuestDetails() function that was causing nil error when RQEFrame was hidden at times (2025.05.18)
		- Fixed RQE:MarkQuestMobOnMouseover() function to better handle stepIndex by using RQE.AddonSetStepIndex of the supertracked quest (2025.05.18)
		- Added WQ Fetcher for WoD [author-only] (2025.05.24)
		- Modified fetcher for npc name for missing bits in DB [author-only] (2025.05.25)
		- Fixed issue where RQEFrame was coming up intermittently when enableFrame was unchecked (2025.05.25)
		- Fixed taint as it relates to the addon clicking the quest log index button in certain circumstances, now has an InCombat check (2025.05.25)
		- Modified search function to also include searching step descriptions (2025.05.27)
		- Modified TryMarkUnit(unitID, mobList) function to mark an already existing target/mouseover if it should be marked something else, but ignore re-marking if the correct mark already exists on target/mouseover (2025.06.01)
		- Fixed nil error within RQE:GetClosestTrackedQuest() function (2025.06.03)

	EventManager.lua
		- Added some debug and comment lines (2025.05.12)
		- Added UpdateRQEQuestFrame when SCENARIO_COMPLETED event function fires or PLAYER_STARTED_MOVING, as long as player is mounted (2025.05.12)
		- Added PLAYER_TARGET_CHANGED and UPDATE_MOUSEOVER_UNIT event functions that call RQE:MarkQuestMobOnMouseover() when fired (2025.05.18)
		- Set small delay following PLAYER_ENTERING_WORLD before UpdateRQEQuestFrame() fires as the RQEQuestFrame wasn't updating the quest objectives reliably (2025.05.18)
		- Enabled RQE:AutoSuperTrackClosestQuest() in the QUEST_ACCEPTED event function (2025.05.24)
		- Enabled RQE.CheckAndClickWButton() in handleZoneChange event set functions (2025.05.24)
		- Moved isLogin and isReload code within PLAYER_ENTERING_WORLD event function further up in the function (2025.05.27)
		- Added UpdateRQEQuestFrame() to UPDATE_INSTANCE_INFO event function and removed it from PLAYER_ENTERING_WORLD event function (2025.05.27)

	QuestingModule.lua
		- Added suggestedSize and levelText to include suggested group size for a quest within the questLevel brackets if it recommends a group to complete quest (2025.05.18)

	RQE.toc
		- Updated Interface# and version# (2025.05.12)

	RQEDatabase.lua
		- Added additional WQ and description/objectives text to the DB (2025.05.12)
		- Added TBC Hellfire Peninsula Horde quests to the DB (2025.05.14)
		- Added TBC Zangarmarsh, Nagrand, Blade's Edge Mountain and some Shadowmoon Valley Horde quests to the DB (2025.05.16)
		- Added TBC Shadowmoon Valley Horde and some Netherstorm Scryer quests to the DB (2025.05.18)
		- Added some Warlords of Draenor (Tanaan Intro & Frostfire Ridge) and Legion (Horde) quests to DB (2025.05.19)
		- Added Gorgrond and Taladar Horde quests to DB (2025.05.24)
		- Added Spires of Arak and Nagrand and some Eversong Horde quests to DB (2025.05.25)
		- Added Ghostlands and Howling Fjord (Horde) quests to DB (2025.06.01)
		- Added Borean Tundra and some Dragonblight (Horde/Neutral) quests to DB (2025.06.03)

	RQEMacro.lua
		- Removed (commented out) code to set raid marker on target for searched quest as this is instead being handled through the RQE:MarkQuestMobOnMouseover() function (2025.05.18)


11.1.5.2 (2025.05.10)

	**HIGHLIGHTS**
		- Fixed issue where RQEQuestFrame (quest tracker frame) wouldn't update following a scenario and sometimes not update when a quest should be flagged as complete (2025.05.07)

	EventManager.lua
		- Added UpdateRQEQuestFrame(), following brief delay within UNIT_QUEST_LOG_CHANGED and QUEST_WATCH_UPDATE functions (2025.05.07)
		- Enabled the firing of RQE:AutoSuperTrackClosestQuest() when PLAYER_MOUNT_DISPLAY_CHANGED and if player is going from not mounted to mounted (2025.05.10)
		- Added the calling of UpdateRQEQuestFrame() when SCENARIO_COMPLETED and SCENARIO_UPDATE events fire as well as when the RQE.updateScenarioUI() function is called (2025.05.10)
		- Removed the firing of UpdateRQEQuestFrame() and UpdateRQEWorldQuestFrame() functions when QUEST_LOG_UPDATE occurs as this results in intermittent lag spikes (2025.05.10)

	RQE.toc
		- Updated Interface# and version# (2025.05.07)

	RQEDatabase.lua
		- Added additional War Within quests to DB (2025.05.07)


11.1.5.1 (2025.05.07)

	**HIGHLIGHTS**
		- Fix taint related to the clicking of the QuestLogIndexButton in the RQEQuestFrame (2025.04.21)
		- Improved performance related to the checking of the RQEFrame visibility (2025.04.21)
		- Prints questText (descriptionQuestText) and objectivesQuestText in the custom quest tooltip following a print-out on the questline of the specified quest (2025.04.21)
		- Added coding to watch/track quests when rapidly accepted, as this would previously only track a few of the quests (2025.04.26)
		- New Feature: Mythic/Scenario Mode allows the display of the default blizzard tracker when player is in scenario [off by default] allowing player to see countdown timers associated with scenario stages (2025.04.28)
		- Major performance fixes for inefficient code and their firing too often, especially following combat ending (2025.05.07)

	Config.lua
		- Added mythicScenarioMode option to the configuration panels (2025.04.28)
		- Updated enableQuestFrame to immediately run RQE:UpdateTrackerVisibility() instead of RQE:ToggleRQEQuestFrame() when box is checked/unchecked (2025.04.29)

	Core.lua
		- Modified RQE.ObtainSuperTrackQuestDetails() to use the supertrackedquestID if the RQEFrame is not visible when obtaining debug information (2025.04.20)
		- Modified RQE:ShowCustomQuestTooltip(questID) to include the descriptionQuestText and objectivesQuestText, if available, and place in custom quest tooltip when clicking on a quest printed to chat following PrintQuestlineDetails (2025.04.21)
		- Recognizes "x" for the quantity when running/calling RQE:SearchPreparePurchaseConfirmAH(itemID, quantity) function as this will check how many are needed by looking at required and fulfilled quantity for the objective (2025.04.22)
		- Initialized RQE.DelayedQuestWatchCheck() for the purpose of watching quests that are rapidly accepted from an NPC (2025.04.26)
		- Added function to display current visibility of the RQEQuestFrame for new Mythic/Scenario mode (2025.04.28)
		- Fixed track closest watched quest on player movement based on proximity due to change Blizzard made with the release of patch 11.1.5 (2025.04.28)
		- Set mythicScenarioMode to true for local defaults (2025.04.29)
		- Updated RQE:UpdateTrackerVisibility() to include a compatibility fix for Carbonite Quests and ability to hide the RQEQuestFrame by clicking the close button or unchecking the box in the configuration panel (2025.04.29)
		- Added some debug prints within RQE:ToggleRQEQuestFrame() function (2025.04.29)
		- Added failsafe to RQE:UpdateTrackerVisibility() to check to make sure that the player has selected mythicMode before continuing (2025.04.30)
		- Added check to see if player was OnTaxi within the RQE:AutoSuperTrackClosestQuest() and 'returns' if this is the case to minimize lag on taxi (2025.04.30)
		- Added RQE:GetClosestFlightMaster(), RQE:GetClosestFlightMasterToCoords(mapID, targetX, targetY), RQE:GetClosestFlightMasterToQuest(questID), RQE:RecommendFastestTravelMethod(questID), RQE:GetDistance(mapID1, x1, y1, mapID2, x2, y2), and RQE:EstimatePlayerSpeed(sampleTime) for future editions for adding waypoint travel to flight masters if this is closer than flying/walking (2025.04.30)
		- Modified return check within RQE:UpdateTrackerVisibility() function to check if 'InCombatLockdown' AND 'inScenario' (2025.05.03)
		- Fixed 'Carbonite Quests' to be 'Carbonite Quest' within the RQE:UpdateTrackerVisibility() function (2025.05.03)
		- Commented out UpdateRQEQuestFrame() within the RQE:UpdateTrackerVisibility() function to minimize lag when this function fires as this update isn't required with every update event (2025.05.03)
		- Fixed macro check not firing with the RQE:StartPerdiodicChecks() function (2025.05.04)
		- Tweaked the handling of RQE:AutoSuperTrackClosestQuest() - but is broken now since removing QUEST_WATCH_LIST_CHANGED (2025.05.04)
		- Disabled the loading of several ObjectiveTracker bits within the RQE:UpdateTrackerVisibility() function (2025.05.06)
		- Fixed RQE:GetClosestTrackedQuest() and RQE:AutoSuperTrackClosestQuest() functions to integrate into the coordinates within the DB in assisting to determine closest quest and then supertracking it (2025.05.06)
		- Removed/edited debug messages and inefficient code (2025.05.07)

	EventManager.lua
		- Updated ArgPayload to only need debugMode Info instead of Info+ AND the specific event function chosen [ie RQE.db.profile.showEventAchievementEarned] (2025.04.21)
		- Removed RQE:CheckFrameVisibility from PLAYER_REGEN_ENABLED event function and ZONE_CHANGED_NEW_AREA, and modified that it be allowed to fire when PLAYER_STARTED_MOVING has fired (2025.04.21)
		- Check if ClickQuestLogIndexButton function attempted to run while in combat and if so to re-run it for the last quest it attempted to run with (2025.04.21)
		- Added ArgPayload to QUEST_ACCEPTED event function (2025.04.20)
		- Added coding to watch/track quests when rapidly accepted, as this would previously only track a few of the quests (2025.04.26)
		- Added InCombatLockdown() prior to ClearAllPoints from RQEFrame and RQEQuestFrame after QUEST_WATCH_UPDATE event fires (2025.04.26)
		- Modified the coding to display/hide the objective tracker based on new Mythic/Scenario mode (2025.04.28)
		- Removed RQE:AutoSuperTrackClosestQuest() from PLAYER_REGEN_ENABLED and PLAYER_MOUNT_DISPLAY_CHANGED event functions as this was causing a performance/CPU loss when run (2025.04.30)
		- Updated code within the PLAYER_REGEN_ENABLED to only update the scenarioUI if mythicMode is turned off to reduce redundancy. (2025.05.03)
		- Removed ClearAllPoints within PLAYER_REGEN_ENABLED, QUEST_COMPLETE and QUEST_REMOVED (2025.05.03)
		- Updated PLAYER_MOUNT_DISPLAY_CHANGED to reduce firings in order to improve add-on performance (2025.05.03)
		- Adjusted timed delays (2025.05.04)
		- Added macro check within PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event (2025.05.04)
		- Moved UpdateRQEQuestFrame/UpdateCampaignFrameAnchor functions outside of RQE.updateScenarioUI (2025.05.04)
		- Performance improvements to PLAYER_STOPPED_MOVING, QUEST_ACCEPTED, ZONE_CHANGED... events (2025.05.04)
		- Added debug messages to file (2025.05.04)
		- Modified call to UpdateRQEQuestFrame to instead use RQE:QuestType when QUEST_ACCEPTED fires in order to handle world quests (2025.05.04)
		- Major update to QUEST_WATCH_LIST_CHANGED event function to clean up order and improve performance. It will only handle the bulk of the updates if following UNIT_QUEST_LOG_CHANGED fires and only the one time (2025.05.04)
		- Removed QUEST_WATCH_LIST_CHANGED event function from being listened to in order to further increase addon performance (2025.05.04)
		- Updated PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event function (2025.05.04)
		- Enabled, once again, the QUEST_WATCH_LIST_CHANGED event function (2025.05.06)
		- Improved performance in the modification of the PLAYER_REGEN_ENABLED, PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED, PLAYER_STARTED_MOVING and QUEST_WATCH_UPDATE event function (2025.05.06)
		- Cleaned up function to update the scenario frame by only allowing this event function to be carried out if mythicMode is disabled (2025.05.06)
		- Removed redundant code from within RQE:ToggleFramesAndTracker() and PLAYER_REGEN_ENABLED event function (2025.05.07)
		- Added call to UpdateRQEQuestFrame() within UI_INFO_MESSAGE, if certain messageType fires, and QUEST_WATCH_UPDATE as the frame wasn't being updated immediately after a quest had been flagged as complete (2025.05.07)

	QuestingModule.lua
		- Checks if InCombatLockdown() when QuestLogIndexButton registers a click and then "refuses" to accept the click if the player isn't mousing over the RQEQuestFrame (2025.04.21)
		- Moved RQE.ClickQuestLogIndexButton(questID) and RQE.ClickRandomQuestLogIndexButton(bigQuestID) from RQEFrame.lua to QuestingModule.lua (2025.04.21)
		- Added helper function to verify that batch of accepted quests are watched/tracked properly (2025.04.26)
		- Added numQuestCurrencies for the purpose of reward tooltip (2025.04.26)
		- Updated DB record of saved tracked and saved supertracked quests player currently has (2025.04.26)
		- Failsafe to check to ensure that the player is mousing over RQEQuestFrame before accepting a mouse click (2025.04.26)
		- Fix to issue being generated where quests were removed from watch list when holding shift and turning in a quest (2025.04.28)
		- Added functionality to check RQEQuestFrame visibility based on mythicScenarioMode (2025.04.28)
		- Fixed issue with the QuestLogIndexButton click not working if mythicScenarioMode is enabled by changing OnClick to OnMouseDown (2025.04.29)
		- Added RQE:RecommendFastestTravelMethod() [author-mode only] (2025.04.30)
		- Modification to RQE:QuestRewardsTooltip(tooltip, questID) function to include profession skill points (2025.05.04)
		- Added RQE:CheckWatchedQuestsSync() function that checks the tracked quests and compares with the quests listed in the RQEQuestFrame to ensure that all applicably tracked quests are being properly shown (2025.05.04)
		- Ensured that the RQE:CheckWatchedQuestsSync() function only fires when player is not in combat, not casting, not channeling, not moving and the player is hovering over the WorldMapFrame or the RQEQuestFrame and still no more than once per second (2025.05.04)
		- Modified function that handles RQE:CheckWatchedQuestsSync() to include if the world map frame is open or the classic quest log frame (assuming player has this addon) is also open (2025.05.06)

	RQE.toc
		- Updated Interface# and version# (2025.04.28)

	RQEDatabase.lua
		- Changed objectivesText to instead be objectivesQuestText (2025.04.21)
		- Added additional alliance/neutral quests to DB for Mists of Pandaria expansion (2025.04.21)
		- Added 11.1.5 Sureki (Hallowfall) and Radiant (Azj-Kahet) Incursion quests to DB (2025.04.26)
		- Added additional WQ to the DB (2025.04.28)
		- Added additional weekly profession Valdrakken quests to the DB (2025.04.30)
		- Added additional notations to quests in DB for the objectiveText, descriptionText and npc info (2025.05.03)
		- Fixes/adjustments to quest in Darkmoon Faire within quest DB (2025.05.04)
		- Added some additional objectiveText, descriptionText and npc info to the quest DB (2025.05.06)

	RQEFrame.lua
		- Moved RQE.ClickQuestLogIndexButton(questID) and RQE.ClickRandomQuestLogIndexButton(bigQuestID) from RQEFrame.lua to QuestingModule.lua (2025.04.21)
		- Added a check for MagicButton visibility after RQE:CheckFrameVisibility has run (2025.04.21)
		- Modified RQE:CheckFrameVisibility to run continuously as long as player is not in combat and not moving (2025.04.21)
		- Increased the timer from 0 to 1.5 seconds when firing RQE:CheckFrameVisibility() function and also requiring player not be inside a scenario or moving (2025.05.06)

	RQEMacro.lua
		- Removed code to check macro after PLAYER_REGEN_ENABLED as this firing was causing massive lag as a result of inefficient code that wasn't needed, as the proper checks are already being handled at the proper events (2025.05.07)


11.1.0.6 (2025.04.20)

	**HIGHLIGHTS**
		- Fixed issue of StepsText table and DB being nil, particularly on fresh installs (2025.04.20)

	Core.lua
		- Added DB tables to the top of global declarations before AceDB initializes (2025.04.20)
		- Created helper function for default frame positions (2025.04.20)

	EventManager.lua
		- Moved code to initialize StepsText table further up in the VARIABLES_LOADED event function (2025.04.20)

	RQE.toc
		- Updated Interface# and version# (2025.04.18)

	RQEDatabase.lua
		- Added additional WQ to DB of quests (2025.04.20)

	RQEFrame.lua
		- Ensure that StepsText table is initialized when UpdateContentSize function is called (2025.04.20)
		- Fail safe to make sure the framePosition is properly loaded, even if the DB file doesn't yet exist (2025.04.20)


11.1.0.5 (2025.04.18)

	**HIGHLIGHTS**
		- Fixed RQE:StartPeriodicChecks(), RQE:CheckDBObjectiveStatus and RQE:CheckDBComplete to properly handle updates when quest is ready for turn in as this was giving a false positive previously with some quests (2025.03.28)
		- Fixed issue where searching for a quest and populating the RQEFrame wouldn't work unless a quest was already being supertracked (2025.03.30)
		- Performance improvement when using the search box to travel to a location to pick up a quest (2025.03.30)
		- Added directionText to UpdateFrame that would direct the player to the zone and continent if searching for a quest that isn't complete, isn't in their log but is present in the DB (2025.03.30)
		- Added special tooltip that would display quest information when clicking on a questName in the chat log after player opts to print specific questline (2025.03.30)
		- Added functionality that allows players to search for a questID (provided they have TomTom), using the "S" button, and if the quest is in the DB it will direct player where to go - but player needs to be on the continent for the waypoint arrow to appear (2025.03.30)
		- Fixed issue where dropdown menu wasn't appearing on right-clicking of the QuestLevelAndName string (2025.03.30)
		- Fixed issue where TrackClosestQuest wasn't working correctly and would not track the closest (2025.04.01)
		- Added function that first obtains the index from the itemID when purchasing an item. This will allow for greater reliability for when an objective/macro requires the purchase of an item from a merchant (2025.04.01)
		- Changed DB entries with RQE:ConfirmAndBuyMerchantItem(itemIndex, quantity) to instead use RQE:BuyItemByItemID(itemID, quantity) (2025.04.01)
		- Fix made for recipe tracking as it was listing some duplicate names based on if they had different itemIDs for other qualities (2025.04.09)
		- Creates a macro for a quest to target and mark the quest giver on a searched quest that the player hasn't yet completed (2025.04.12)
		- Fixed issue where world quests were automatically being supertracked when the RQEFrame was empty and overriding potentially waypoint (2025.04.13)
		- Fixed issue where world quests that were automatically tracked wouldn't disappear when leaving the world quest's blob (2025.04.13)
		- Fixed bug caused when RQEFrame is checking visibility status when combat is taking place (2025.04.17)

	Buttons.lua
		- Creates tooltip for the location of where to pick up a searched quest if the player doesn't have this quest in their log, hasn't completed it, and it is present in the DB file of the addon (2025.03.30)

	Core.lua
		- Added functionality to obtain WQ information, but this requires the author-only RQE Contribution addon (2025.03.28)
		- Fixed RQE:StartPeriodicChecks(), RQE:CheckDBObjectiveStatus and RQE:CheckDBComplete to properly handle updates when quest is ready for turn in as this was giving a false positive previously with some quests (2025.03.28)
		- Added function [RQE.ObtainSuperTrackQuestDetails()] to obtain quest details of super tracked quests for purpose of adding additional quests to the DB (2025.03.29)
		- Additional fix to RQE:CheckDBObjectiveStatus as some quests were still not properly advancing (2025.03.29)
		- Updated RQE:CheckDBObjectiveStatus handling of the progress bar to fall back to neededAmt 1 meaning 100% and 0.01 meaning 1% (2025.03.30)
		- Fixed issue where searching for a quest and populating the RQEFrame wouldn't work unless a quest was already being supertracked (2025.03.30)
		- Added flags to prevent UpdateFrame from running if searched quest was being displayed in the RQEFrame, but the flag does turn off when a non-searched quest populates the frame (2025.03.30)
		- Added directionText to UpdateFrame that would direct the player to the zone and continent if searching for a quest that isn't complete, isn't in their log but is present in the DB (2025.03.30)
		- Added special tooltip that would display quest information when clicking on a questName in the chat log after player opts to print specific questline (2025.03.30)
		- Fixes to the way quest information is gathered from contribution addon (2025.03.30)
		- Added brief delay before printing out quest information following a search as it was coming back "Unknown Quest" (2025.03.30)
		- Fixed issue where TrackClosestQuest wasn't working correctly and would not track the closest (2025.04.01)
		- Added function that first obtains the index from the itemID when purchasing an item. This will allow for greater reliability for when an objective/macro requires the purchase of an item from a merchant (2025.04.01)
		- Modification to RQE:GetClosestTrackedQuest() to print what the closest quest is to act as a debug tool (2025.04.03)
		- Adjustment to PrintQuestlineDetails function with delay timers (2025.04.03)
		- Added functions to track certain quests as based on the DB - this is an author-only function (2025.04.09)
		- Added brief delay in RQE:StartPeriodicChecks before checking the macro for the current step (2025.04.09)
		- Additional fix RQE:CheckDBObjectiveStatus to handle additional quest types to ensure that they advance in counter quests following a single count in the first objective, but haven't tested progress bar type quests (2025.04.09)
		- Fixed tracking of recipes to no longer list duplicate names based on those items that have different itemIDs based on quality, but still not listing 'Sparks' in the recipe being tracked (2025.04.09)
		- Generates macro when the player presses "Track" after searching for a quest that targets and marks the quest giver (2025.04.12)
		- Fixed issue where world quests were automatically being supertracked when the RQEFrame was empty and overriding potentially waypoint (2025.04.13)
		- Function to gather missing objectiveText and descriptionText for DB [author-only] (2025.04.16)
		- Added check for Contribution sister-companion add-on before running function to obtain objectiveText and descriptionText for DB [author-only] (2025.04.17)

	EventManager.lua
		- Updated GOSSIP_CONFIRM_CANCEL, GOSSIP_SHOW, MAIL_SUCCESS, BOSS_KILL to check if a quest is being super tracked before continuing through event function in order to improve performance (2025.03.28)
		- Updated QUEST_ACCEPTED and QUEST_DETAIL to print out information if the quest is present in the DB or not and # of steps when these two functions fire (2025.03.28)
		- Created flags that prevent the RQEFrame from updating when a quest is being searched unless the frame is cleared, or the player has picked up the quest that was being searched for (2025.03.30)
		- Removed 'return' of RQE.HasDragonraceAura from QUEST_LOG_UPDATE and QUEST_WATCH_LIST_CHANGED as this was preventing some quests from updating RQEFrame during dragonriding/skyriding races with objectives (2025.03.30)
		- Added functionality to track nearest, if that option is selected, after the firing of certain messageType within the UI_INFO_MESSAGE event (2025.04.01)
		- Increased delay slightly before the firing of RQE:StartPeriodicChecks in the ITEM_COUNT_CHANGED event (2025.04.09)
		- Fixed issue where world quests that were automatically tracked wouldn't disappear when leaving the world quest's blob (2025.04.13)
		- Added check for combat before allowing toggle of RQE Objective Tracker (2025.04.17)
		- Added visibility display for RQEFrame/RQEQuestFrame when PLAYER_REGEN_ENABLED [combat ending], PLAYER_STARTED_MOVING, and ZONE_CHANGED_NEW_AREA (2025.04.17)

	QuestingModule.lua
		- Added functionality to obtain WQ information, but this requires the author-only RQE Contribution addon (2025.03.28)
		- Added flags that when the questLogIndexButton, in the RQEQuestFrame, are pressed the flag that prevents the UpdateFrame from updating, in Core.lua, is set to false (2025.03.30)
		- Clears RQEFrame, if the frame is populated by a searched quest when the player clicks on different quest in the RQEQuestFrame (2025.03.30)
		- Fixed issue where dropdown menu wasn't appearing on right-clicking of the QuestLevelAndName string (2025.03.30)
		- Added additional menu items [author-only] to track specific quests based on their status in the DB (2025.04.09)
		- Removed requirement of IF.. THEN statement relating to the creation of macro after PLAYER_MOUNT_DISPLAY_CHANGED (2025.04.16)
		- Call for a function after PLAYER_LOGIN and QUEST_ACCEPTED to gather objectiveText and descriptionText for DB [author-only] (2025.04.16)
		- Added call to update macro after a brief delay of PLAYER_ENTERING_WORLD event function fires (2025.04.16)
		- Removed UpdateRQEQuestFrameVisibility from UpdateRQEQuestFrame as this was being called too often (2025.04.17)

	RQE.toc
		- Updated version# (2025.03.26)

	RQEDatabase.lua
		- Finished proofing campaign quests in Hallowfall and some of Azj-Kahet (2025.03.27)
		- Added a number of Dragonflight dungeon quests to DB (2025.03.27)
		- Added more WQ from Legion, Battle for Azeroth, Shadowlands, Dragonflight and The War Within (2025.03.28)
		- Added Forbidden Reach and Zaralek Cavern quests to DB from Dragonflight expansion (2025.03.29)
		- Added Emerald Dream campaign quests to DB (2025.03.30)
		- Added post-Emerald Dream (Amirdrassil) quests to the DB (2025.03.30)
		- Added a few more WQ and dragonriding/skyriding quests from Dragonflight to DB (2025.03.30)
		- Corrected mapID information for many WQ that were stored in DB (2025.03.30)
		- Added additional Thaldraszus side-quests, from Dragonflight expansion, into the DB (2025.04.01)
		- Changed DB entries with RQE:ConfirmAndBuyMerchantItem(itemIndex, quantity) to instead use RQE:BuyItemByItemID(itemID, quantity) (2025.04.01)
		- Added more preliminary world quests to DB as well as more Dragonflight quests (2025.04.03)
		- Added additional WQ to the DB along with alliance quests for The Jade Forest zone of the Mists of Pandaria expansion (2025.04.09)
		- Added remaining of The Jade Forest zone to DB (2025.04.10)
		- Added Valley of the Four Winds and Krasarang Wilds alliance quests to DB (2025.04.10)
		- Added many alliance quests of Kun-Lai Summit to the quest DB (2025.04.12)
		- Added additional WQ to the quest DB (2025.04.13)
		- Added Townlong Steppes [alliance/neutral] quests to DB (2025.04.16)
		- Added some Dread Wastes [alliance/neutral] quests to DB (2025.04.17)
		- Added additional WQ to the quest DB (2025.04.18)

	RQEFrame.lua
		- Added additional menu items [author-only] to track specific quests based on their status in the DB (2025.04.09)
		- Modified function for checking RQEFrame and RQEQuestFrame to fire when a function is called or every 10 seconds, instead of firing OnUpdate [as this was previously firing too often] (2025.04.17)

	RQEMacro.lua
		- Creates a macro for a quest to target and mark the quest giver on a searched quest that the player hasn't yet completed (2025.04.12)

	RQEMinimap.lua
		- Added combat check before allowing toggle (RQE Minimap/LDB button) to successfully toggle hiding/showing the RQEFrame (2025.04.17)

	WaypointManager.lua
		- Added function that creates a waypoint to where the player should pick up a quest that they don't have, and haven't completed, if they are using the search "S" function for the quest (2025.03.30)
		- Added functionality to prevent a waypoint from being created for hidden questTypes (2025.04.16)

	WPUtil.lua
		- Calls a function to create a waypoint if the RQEFrame is populated by a searched quest that the player doesn't have. This waypoint is created to direct the player to the location of where to pick up the quest (2025.03.30)


11.1.0.4 (2025.03.26)

	**HIGHLIGHTS**
		- Modified code to now accept multiple gossip options instead of just the first one allowing smoother control when multiple options appear in sequence when completing a quest (2025.03.24)
		- Fixed issue where waypoints and steps were being hidden when a quest was present in the DB and direction text is available (2025.03.25)
		- Fixed issue where CheckScenarioStage and CheckScenarioCriteria weren't working as intended (2025.03.26)
		- Fixed coordinates on campaign quests at The Ringing Deeps as coordinates off likely following Patch 11.1 Undermined (2025.03.26)
		- Fixed issue where Print Questline wasn't working when chosen in the RQEFrame (2025.03.26)

	**Libraries**
		- Updated LibDBIcon-1.0 and LibSharedMedia-3.0 (2025.03.23)

	Core.lua
		- Fixed wording for WowheadLink and wowWiki frames dialog box button to state 'Highlight Text' instead of 'Copy to Clipbaord' for accuracy/clarity (2025.03.20)
		- Fixed taint related to RQE:AutoSuperTrackClosestQuest() attempting to fire sometimes during combat (2025.03.23)
		- Modified code to now accept multiple gossip options instead of just the first one (2025.03.24)
		- Added delay before firing function that clicks the "W" button when RQE:AutoSuperTrackClosestQuest fires (2025.03.24)
		- Fixed section of code within RQE that caused the hiding of quest steps if quest in different zone/direction text is list (2025.03.25)
		- Fixed issue where CheckScenarioStage and CheckScenarioCriteria weren't working when under the 'checks' system and now only works under the 'check' system (2025.03.26)

	EventManager.lua
		- Set delay prior to running function that auto super track nearest quest after combat ends (2025.03.20)
		- Increased delay, after combat ending, before RQE:AutoSuperTrackClosestQuest() fires (2025.03.23)
		- Added RQE.CheckAndClickWButton(), after brief delay and not in scenario, following the firing of UPDATE_INSTANCE_INFO event (2025.03.24)
		- Added RQE:AutoSuperTrackClosestQuest, after brief delay, following the firing of QUEST_TURNED_IN event (2025.03.24)
		- Added additional commented lines for clarity as well as arg print option for UI_INFO_MESSAGE event (2025.03.25)
		- Added a save tracked quests to character profile when UI_INFO_MESSAGE event fires (2025.03.25)
		- Added a macro check following a brief delay when UPDATE_INSTANCE_INFO fires (2025.03.26)

	QuestingModule.lua
		- Changed "Stop Tracking" to "Untrack Quest" in the drop down menu when right-clicking on a quest in the RQEQuestFrame (2025.03.24)

	RQE.toc
		- Updated version# (2025.03.19)

	RQEDatabase.lua
		- Added Alliance and neutral Legion quests to DB excluding Suramar (2025.03.20)
		- Added Waking Shores quests to DB (2025.03.22)
		- Added Ohn'aharan Plains, Azure Span and Thaldraszus campaign/story quests, along with many side quests to DB (2025.03.23)
		- Added additional Dragonflight expansion side quests to DB (2025.03.24)
		- Fixes for The War Within quests' coding in DB (2025.03.25)
		- Updates to DB for Isle of Dorn quests and WQ in War Within, Dragonflight and Shadowlands (2025.03.26)
		- Finished proofing campaign quests in Isle of Dorn (2025.03.26)
		- Fixed coordinates on campaign quests at The Ringing Deeps as coordinates off likely following Patch 11.1 Undermined (2025.03.26)

	RQEFrame.lua
		- Changed "Stop Tracking" to "Untrack Quest" in the drop down menu when right-clicking on a quest in the RQEFrame (2025.03.24)
		- Fixed issue where Print Questline wasn't working when chosen in the RQEFrame (2025.03.26)
		- Added "View Quest" option in the RQEFrame right-click dropdown options (2025.03.26)

	WaypointManager.lua
		- Fix issue with waypoint being cleared when using waypoint system to travel to separate zone with direction text (2025.03.25)


11.1.0.3 (2025.03.19)

	**HIGHLIGHTS**
		- Added CPU profiling for RQE addon with display of % of current CPU usage (2025.03.08)
		- Added/Fixed LibDataBroker library in anticipation of 11.1.5 patch (2025.03.11)
		- Made fixes to the Undermine campaign quest DB (2025.03.12)
		- Fixed issue with RQE:GetBonusQuestsInCurrentZone() function as bonus quests weren't showing up in the frame (2025.03.14)
		- Added delay before running RQE.PrintQuestlineDetails after selected from right-click menu so that info is populated properly (2025.03.14)
		- Added ability to read progress bar percent to better direct player to waypoints when this is the objective type (2025.03.16)
		- Major fix/update to OnInit to correctly save/restore DB profiles as profiles weren't being correctly restored (2025.03.19)
		- Added option to supertrack the nearest quest even if player is already supertracking a question. This is an experimental feature (2025.03.19)
		- Added feature that creates a waypoint if direction text exists directing the player to travel to a portal to reach the next step, including an exclusion list of questIDs (2025.03.19)

	Config.lua
		- Added checkboxes to toggle CPU profiling/check to the settings pane and addon-specific configuration window (2025.03.08)
		- Added option to include timestamps with the debug log (2025.03.13)
		- Added enableAutoSuperTrackSwap option (experimental feature) to update the player's supertracked quest with the nearest quest, even if an existing quest is currently being super tracked (2025.03.19)

	Core.lua
		- Added CPU profiling for RQE addon with display of % of current CPU usage (2025.03.08)
		- Added code to make it easier to obtain data from the contribution companion addon (2025.03.09)
		- Set debug timestamps to be on by default (2025.03.13)
		- Fixed issue with RQE:GetBonusQuestsInCurrentZone() function as bonus quests weren't showing up in the frame (2025.03.14)
		- Added delay before running RQE.PrintQuestlineDetails after selected from right-click menu so that info is populated properly (2025.03.14)
		- Added ability to read progress bar percent to better direct player to waypoints when this is the objective type (2025.03.16)
		- Additional fixes for the RQE.PrintQuestlineDetails to prevent/minimize chance of questTitles not properly loading (2025.03.16)
		- Major fix/update to OnInit to correctly save/restore DB profiles as profiles weren't being correctly restored (2025.03.19)
		- Added option to supertrack the nearest quest even if player is already supertracking a question. This is an experimental feature (2025.03.19)

	DatabaseMain.lua
		- Set up for game version checks of the upcoming Midnight and future Last Titan expansions (2025.03.13)

	DebugLog.lua
		- Modification to print time stamps in debug log if checked in config (2025.03.13)
		- Fixed debug log for printing only message when timestamps are not selected (2025.03.14)
		- Fixed debug log to not print duplicate data (2025.03.14)

	EventManager.lua
		- Updates call to check CPU usage in the same circumstances as a memory usage update check occurs (2025.03.08)
		- Fix for profiles not being properly restored on reload and login (2025.03.19)

	QuestingModule.lua
		- Removed old code that had been commented out relating to a long, old method for bonus quests in the tracker (2025.03.14)
		- Additional fixes for the RQE.PrintQuestlineDetails to prevent/minimize chance of questTitles not properly loading (2025.03.16)

	RQE.toc
		- Updated interface# (2025.03.05)

	RQEDatabase.lua
		- Added Azuremyst Isle and Bloodmyst Isle quests to DB (2025.03.06)
		- Added Darkshore quests to DB (2025.03.08)
		- Added Ashenvale, Stonetalon Mountains, Desolace and some Feralas quests to DB (2025.03.09)
		- Added Feralas, Winterspring and part of Southern Barrens quests to DB (2025.03.09)
		- Added Southern Barrens, Dustwallow Marsh, and Thousand Needles quests to DB (2025.03.10)
		- Added preliminary for final campaign chapter of Undermine quests to DB (2025.03.11)
		- Made fixes to the Undermine campaign quest DB (2025.03.12)
		- Added preliminary side quests for Isle of Dorn, Ringing Deeps, Hallowfall and Azj-Kahet (2025.03.16)
		- Added Teldrassil and Felwood (Alliance/Neutral) quests to DB (2025.03.17)
		- Added some Alliance and neutral Stormheim (Legion) quests to DB (2025.03.19)

	RQEFrame.lua
		- Added display (above mem usage) to show the CPU usage of the addon (2025.03.08)
		- Fixed world quest for Undermine world boss (2025.03.11)

	WaypointManager.lua
		- Added feature that creates a waypoint if direction text exists directing the player to travel to a portal to reach the next step (2025.03.19)
		- Added a questID exclusion list for quests where direction text exists directing player to portal, for example in the event that something is needed to be done in a given zone before proceeding (2025.03.19)


11.1.0.2 (2025-03-05)

	**HIGHLIGHTS**
		- Updated Undermine campaign quests in DB to include the 5 available chapters of 6 (2025.03.01)
		- Added questID 85088 for the Undermine zone world boss (2025.03.05)

	RQE.toc
		- Updated interface# (2025.03.01)
		- Added category information for addon (2025.03.01)

	RQEDatabase.lua
		- Updated Undermine campaign quests in DB to include the 5 available chapters of 6 (2025.03.01)
		- Fixed questID 29520 to check inventory/zoneID before advancing in one of the steps (2025.03.02)
		- Fixed questID 29517 to check objective status rather than item that doesn't go into bags (2025.03.02)
		- Added rest of Tanaris (neutral/Alliance), Un'Goro Crater, Silithus and most of Azuremyst Isle quests to DB (2025.03.03)
		- Added preliminary additional side quests of Undermine to DB (2025.03.04)
		- Fixed and added several Undermine campaign quests in DB (2025.03.05)
		- Fixed several Undermine quests in DB (2025.03.05)

	RQEFrame.lua
		- Added questID 85088 for the Undermine zone world boss (2025.03.05)


11.1.0.1 (2025-03-01)

	**HIGHLIGHTS**
		- Updated most quests in Cataclysm (alliance) to include waypoints, macros and quest tips! (2025.02.10)
		- Super tracked quest is restored when the RQEFrame is re-enabled (2025.02.11)
		- Added functionality for sorting non-world quests in the RQEQuestFrame when UpdateRQEQuestFrame() function is called (2025.02.12)
		- Added Undermine campaign chapters to DB (2025.02.12)
		- Cleaned up available Undermine campaign quests in the DB (2025.03.01)

	**Misc/Experimental**
		- Experimental addition modification to CheckDBZoneChange and CheckDBObjectiveStatus but commented out for now until can perfect (2025.02.11)

	Buttons.lua
		- Fixed nil error associated with currentSuperTrackedQuestID in the "W" button tooltip (2025.02.09)
		- Removed code that was saving character's supertracked quest when the clear button was pressed (2025.02.11)

	Core.lua
		- Added/modified some debug language for when quest player was supertracking are saved to the savedvariables DB file (2025.02.11)
		- UpdateFrame() is now called after RQE:RestoreSuperTrackedQuestForCharacter() to ensure proper updates to the frame (2025.02.11)
		- Removed old commented out bits related to quest step automation (2025.02.11)

	EventManager.lua
		- Removed code that was saving character's supertracked quest when SUPER_TRACKING_CHANGED event fires as this was causing the function to fire too frequently (2025.02.11)
		- Added functionality for sorting non-world quests in the RQEQuestFrame when UpdateRQEQuestFrame() function is called within event handling (2025.02.12)
		- Added PLAYER_INSIDE_QUEST_BLOB_STATE_CHANGED event (2025.02.12)
		- Updated some commented out code for UNIT_QUEST_LOG_CHANGED for clarification (2025.02.24)

	QuestingModule.lua
		- Added functionality to provide a print-out of quests in current player zone of sorted quest list (2025.02.12)
		- Added functionality to sort non-world quests for tracked quests in player zone for the RQEQuestFrame and quests not in the zone are listed below the sorted ones (2025.02.12)

	RQE.toc
		- Updated version# (2025.02.02)
		- Updated info in notes to detail info on compatibility issues (2025.02.07)
		- Updated interface#  (2025.03.01)

	RQEDatabase.lua
		- Added 'Lingering Shadows' preliminary quests to DB (2025.02.05)
		- Added Mount Hyjal and Deepholm preliminary quests to DB (2025.02.05)
		- Updated Vashj'ir, Deepholm, Uldum and Twilight Highlands (alliance/neutral) quests to DB (2025.02.08)
		- Added Elwynn Forest, Westfall and Redridge Mountains quests to DB (2025.02.10)
		- Added Swamp of Sorrows, Burning Steppes and Blasted Lands (alliance/neutral) quests to DB (2025.02.11)
		- Updates to Love Is In The Air event quests (2025.02.11)
		- Added preliminary quests to Undermine to DB (2025.02.12)
		- Added Stranglethorn zones (alliance/neutral) quests to DB (2025.02.12)
		- Added Loch Modan, Badlands and some Dun Morogh zones (alliance/neutral) quests to DB (2025.02.13)
		- Added rest of Dun Morogh, Wetlands and some of Arathi Highlands (alliance/neutral) quests to DB (2025.02.14)
		- Added rest of Arathi Highlands and Hinterlands (alliance/neutral) quests to DB (2025.02.15)
		- Added Western Plaguelands and Eastern Plaguelands (alliance/neutral) quests to DB (2025.02.16)
		- Added some Dustwallow Marsh and Tanaris (alliance/neutral) quests to DB (2025.02.19)
		- Added rest of campaign quests for Undermine zone to DB (2025.02.24)
		- Added detail to most of the Undermine campaign chapters to DB (2025.02.28)
		- Added more Tanaris quests and cleaned up all available campaign chapters for Undermine patch (2025.03.01)

	RQEFrame.lua
		- Fixed nil error by ensuring that RQE>QuestLogIndexButton exists (2025.02.12)

	RQEMacro.lua
		- Added RQE Button tooltip text for when quest item is to be looted from a mob (2025.02.24)

	RQEMinimap.lua
		- When RQEFrame is restored via RQE.ToggleBothFramesfromLDB() or LDB/minimap button press it will now properly restore the quest that was saved to what the player was supertracking (2025.02.11)
		- Added functionality to save currently super tracked quest, if the RQEFrame is shown, prior to disabling of the RQEFrame (2025.02.11)


11.0.7.6 (2025-02-02)

	**HIGHLIGHTS**
		- Updated many quests in Burning Crusade (alliance) to include waypoints, macros and quest tips! (2025.01.02)
		- Ensure that the waypoint associated with the quest step, if listed in DB guide file and having steps is clicked instead of the "W" Blizzard waypoint (2025.01.03)
		- DB should now work with AND, OR, NOT and combo checks as well as multiple types of functional checks before advancing stepIndex (2025.01.06)
		- Cleaned up ZONE_CHANGED event function as too much unnecessary calls were firing whenever this event fired. This was especially noticeable in places like SW City where ZONE_CHANGED can fire quite frequently causing momentarily annoying freeze of character (2025.01.07)
		- CheckDBInventory successfully works for both 'check' and 'checks' (2025.01.07)
		- Added RQE:CombineCheckResults functionality to examine the DB logic checks on how handling quests in terms of AND, OR and NOT instead of just AND between the various logics (2025.01.08)
		- Updated tooltip display for RQE Magic Button and itemCount to be displayed with button (2025.01.18)
		- Added string for subzones on CheckDBZoneChange within the RQE:CheckDBZoneChange function (2025.01.24)
		- Added better handling for CheckDBComplete to not automatically enable without that funct in last stepIndex, in order to allow better guidance out of caves/undergrounds (2025.01.26)
		- Added functionality to save/restore the watched/tracked quests on character-basis (2025.01.28)
		- Fixed UNIT_AURA event to work better and print out more info for debugging (2025.01.29)
		- Improved handling of quests, particularly in certain caves or across multiple zones for waypoint guidance, such as Darkmoon Faire quests where you need to collect profession materials outside of the Darkmoon Faire. (2025.02.02)

	Buttons.lua
		- Modified RQE.UnknownButtonTooltip function to run RQE.CheckAndClickSeparateWaypointButtonButton() after RQE.ClickWButton() and RQE:StartPeriodicChecks() and also providing tooltip information if INFO debug option is set (2025.01.03)
		- Plays certain sound whether the waypoint information in the DB exists, matches or doesn't match the stored Blizzard waypoint for the super tracked quest (only on INFO debug level) (2025.01.03)
		- Modified the C_Timer.After in the RQE.UnknownButtonTooltip function (2025.01.03)
		- Cleaned up unused code (2025.01.12)
		- Removed duplicate call to save super tracked quest when frame cleared by button press (2025.01.28)

	Config.lua
		- Updated config to allow 'Show Event Debug Info' when Debug Mode is now either INFO or INFO+ (2025.01.13)
		- Updated config to allow 'Show Arg/Payload Info' when Debug Mode is now either INFO or INFO+ (2025.01.26)

	Core.lua
		- Created function aimed at clicking the RQE.SeparateWaypointButton (2025.01.03)
		- Fixed error related to the click of the RQE.SeparateWaypointButton (2025.01.03)
		- Fix to RQEMacro:CreateMacroForCurrentStep() function that allows for update to occur in instance if this was shortly after a zone change event occurred (2025.01.04)
		- Slight modification to RQE:StartPeriodicChecks() so that funct checks work correctly with CheckDBZone and CheckDBInventory (although CheckDBInventory won't handle failedchecks in DB, so these won't be used for the foreseeable future) (2025.01.04)
		- Slight modification to the RQE:CheckDBZoneChange function (will revert back to 11.0.7.5 addon version if needed) (2025.01.04)
		- Redesigned RQE:ClickWaypointButtonForIndex(index) function to look and handle when description starts out with 'ALLIANCE:' or 'HORDE:' (2025.01.06)
		- Updated RQE:CheckDBInventory(questID, stepIndex) function to handle ANDs and ORs for array of inventory items (2025.01.06)
		- Possible fix for RQE:CheckObjectiveProgress(questID, stepIndex) in the handling of advancement beyond the stepIndex that it should be (2025.01.06)
		- Added macro creation/check toward the end of the UpdateFrame function (2025.01.06)
		- Modified CheckDBInventory function to handle AND, OR, NOT, combo logic (2025.01.06)
		- Large re-work of RQE:StartPeriodicChecks() (along with subsequent related functions for evaluating the checks and funct) and subsequent functions that now will hopefully handle array checks and check with AND, OR and NOT logic (2025.01.06)
		- Modified RQE:StartPeriodicChecks() and subsequent related functions to better with single check, but still need to test the 'checks' versions - CheckDBInventory and CheckDBObjectiveStatus seem to function as well as ever (2025.01.06)
		- Changed CheckObjectiveProgress to CheckDBObjectiveStatus function call for ease of use (2025.01.07)
		- Updated RQE:CheckDBObjectiveStatus/RQE:CheckObjectiveProgress function as it wasn't working when objectiveIndex was not in the same numerically ascending order as the stepIndex (2025.01.07)
		- Fixed functionality in RQE:StartPeriodicChecks to handle the CheckDBInventory for both check and checks (2025.01.07)
		- Updates to RQE:EvaluateStepChecks to include more debug for future checks analysis/debugging (2025.01.07)
		- Modified RQE:CraftSpecificItem to only run if INFO+ debugMode is set as this only deals with printing the schematic/recipe materials (2025.01.07)
		- Updated RQE:CheckDBObjectiveStatus(questID, stepIndex, check, neededAmt) function to work for not just check but also checks (2025.01.07)
		- Added RQE:CombineCheckResults functionality to examine the DB logic checks on how handling quests in terms of AND, OR and NOT instead of just AND between the various logics (2025.01.08)
		- Updated RQE:StartPeriodicChecks() so that it would work with the RQE:CombineCheckResults function call (2025.01.08)
		- Fixed RQE:CheckDBObjectiveStatus function call to that it would work with the 'check' and 'checks' in the DB along with the modifiers (2025.01.08)
		- Updated RQE:CheckDBZoneChange() function call to that it would work with the 'check' and 'checks' in the DB (2025.01.08)
		- Removed call to update the macro when UpdateFrame fires as this was causing unreasonable lag (2025.01.08)
		- Updated functions that call CheckDBBuff, CheckDBDebuff, CheckScenarioStage and CheckScenarioCriteria DB functions to also handle 'checks' in addition to the 'check' as it existed (2025.01.08)
		- Added functionality to RQE:StartPeriodicChecks() function for failedfunct (2025.01.09)
		- Updated RQE:CheckFactionGroupAlliance and RQE:CheckFactionGroupHorde, but not reliably working (2025.01.09)
		- Reverted to an earlier RQE:StartPeriodicChecks() and commented out failedfunct section for now until can work reliably, but these checks can be handled through the 'checks' (2025.01.10)
		- Cleaned up unused code (2025.01.12)
		- Removed debug statement no longer needed (2025.01.16)
		- Added section that displays available quests from NPC when interacting (only prints when debugMode is INFO or INFO+ (2025.01.16)
		- Updated function selecting Gossip options to apply if the npcName used in the function call is 'target' then it will just use the current targetName (2025.01.18)
		- Added sound (INFO debugMode only) for when a quest is picked up that has no steps listed but is in the DB (2025.01.24)
		- Added string for subzones on CheckDBZoneChange within the RQE:CheckDBZoneChange function (2025.01.24)
		- Added placeholder for CheckDBModel for purposes of firing when the UNIT_MODEL_CHANGED fires (2025.01.26)
		- Added better handling for CheckDBComplete to not advance automatically to this stepIndex if CheckDBComplete doesn't exist for final step to better handle for zone requirements to more easily navigate out of caves where the exit isn't obvious (2025.01.26)
		- Added functionality to save/restore the watched/tracked quests on character-basis (2025.01.28)

	EventManager.lua
		- Changed info that allows viewing showEventDebugInfo to be debugMode INFO (user would still need to switch to INFO+ in order to toggle this option, but could then switch back to INFO (2025.01.07)
		- Fixed LUA typo errors by removing the double not not associated with RQE.ScrollFrameToTop() (2025.01.07)
		- Added MAIL_SUCCESS event to run the RQE:StartPeriodicChecks when mail item has been received, in the event that you pick up a quest item from there (2025.01.08)
		- Cleaned up code within UNIT_QUEST_LOG_CHANGED and QUEST_ACCEPTED to limit the circumstances of when RQE:StartPeriodicChecks() should be called, thus improving lag after quest acceptance (2025.01.08)
		- Fixed UNIT_AURA sometimes not recognizing that progress had been made on a quest, set it so that it wouldn't continuously fire whenever an aura change is detected on nearby players (2025.01.09)
		- Added RQE:StartPeriodicChecks() function call to ZONE_CHANGED/ZONE_CHANGED_INDOORS event function and removed LastAcceptQuest check for this function running within ITEM_COUNT_CHANGED as it wasn't firing reliably while working on quest (2025.01.10)
		- Cleaned up unused code (2025.01.12)
		- Added Scenario check to the top of SCENARIO_UPDATE function to prevent unnecessary running of rest of function (2025.01.12)
		- Reordered/cleaned up code within ZONE_CHANGED, ZONE_CHANGED_INDOORS and ZONE_CHANGED_NEW_AREA (2025.01.12)
		- Modified code to ZONE_CHANGED, ZONE_CHANGED_INDOORS and ZONE_CHANGED_NEW_AREA to check to see if CheckDBZoneChange is present in the current step of DB before calling RQE:StartPeriodicChecks (2025.01.12)
		- Modified SCENARIO_UPDATE to run if Scenario Child Frame is visible, as this would otherwise result in Scenario Child Frame remaining after concluding/leaving scenario/dungeon (2025.01.13)
		- Updated BAG_NEW_ITEMS_UPDATED to include a check for 'CheckDBInventory' under 'check' or 'checks' within the DB of the current super tracked quest and stepIndex (2025.01.15)
		- Will print the questLink on QUEST_ACCEPTED if debugMode is either INFO or INFO+ (2025.01.15)
		- Display of GOSSIP_SHOW for event function and will call function for the purpose of printing available quests from that NPC (2025.01.16)
		- Updated ITEM_COUNT_CHANGED, BAG_NEW_ITEMS_UPDATED, BAG_UPDATE, MERCHANT_UPDATE and UNIT_INVENTORY_CHANGED to require CheckDBInventory before firing RQE:StartPeriodicChecks() (2025.01.18)
		- Added QUEST_DETAIL to called events for the purpose of displaying the questID of the currently displayed quest from the NPC quest-giver (2025.01.18)
		- Call to compare RQE.totalStepforQuest and RQE.StepIndexForCoordMatch to determine on SUPER_TRACKING_CHANGED if DB entry details are incomplete (2025.01.24)
		- Fixed ITEM_COUNT_CHANGED, BAG_NEW_ITEMS_UPDATED and BAG_UPDATE to check if CheckDBInventory exists in any of the 'check' or 'checks' within the current supertracked quest of the other stepIndex (2025.01.25)
		- Added UNIT_MODEL_CHANGED for purposes when disguise occurs but UNIT_AURA doesn't call RQE:StartPeriodicChecks function (2025.01.26)
		- Updated BAG_UPDATE to now call RQE:StartPeriodicChecks (2025.01.27)
		- Added functionality to save/restore the watched/tracked quests on character-basis (2025.01.28)
		- Fixed UNIT_AURA event function to print out more info if showArgPayloadInfo is enabled and should work better now (2025.01.29)
		- Fixed timer delay before RQE:StartPeriodicChecks function is called in some circumstances (2025.02.02)

	QuestingModule.lua
		- Fixed issue related to bonus quests check firing too often, thus improving lag between zone changes as well as periodic gameplay when a primary function is called (2025.01.08)
		- Updated a notification for Currently Tracked Achievements but set the printing ability only to be if Tracked Achievements were greater than 0 (2025.01.09)
		- Modified QuestTypeLabel to be RQE.QuestTypeLabel so that it could be properly referenced as an anchor point for QuestObjectivesOrDescription (2025.01.12)
		- Updated the QuestLogIndexButton:SetScript Click event to have a 0.2 sec delay before firing RQE:StartPeriodicChecks (2025.01.15)

	RQE.toc
		- Updated version# (2025.01.09)

	RQEDatabase.lua
		- Added remainder of quests in Terokkar Forest quests (2025.01.02)
		- Added DB quests for alliance Nagrand quests (2025.01.03)
		- Added some aldor-side and neutral Netherstorm quests to DB (2025.01.03)
		- Updated ordering and spacing of quests in DB which should now correctly reflect quests with fewer digits than other questIDs (2025.01.03)
		- Updated quests in Darkmoon Faire to handle more advanced quest steps for obtaining items from vendors associated with profession quests (2025.01.06)
		- Updated Darkmoon Faire coordinates (2025.01.06)
		- Fixed notations for the AND, NOT, OR, combo logic in the DB (2025.01.06)
		- Updated some Aldor Netherstorm quests to DB (2025.01.07)
		- Updated DB coord information for a number of profession quest dailies (2025.01.07)
		- Updated questID 70563 to include the 'checks' feature for this quest - the original CheckDBObjectiveStatus would work just fine, but this was necessary in order to ensure that the checks for CheckDBInventory was functional (2025.01.07)
		- Updated many daily fishing/cooking quests in the DB (2025.01.09)
		- Updated daily cooking quests in the DB for Shattrath City (2025.01.13)
		- Updated DB to include preliminary info on War Campaign of TWW (2025.01.13)
		- Updated some Aldor/Alliance-Neutral Shadowmoon Valley quests to DB (2025.01.15)
		- Updated Alliance quests in Borean Tundra to DB (2025.01.18)
		- Updated Alliance quests in Howling Fjord to DB (2025.01.25)
		- Updated Alliance quests in Dragonblight to DB (2025.01.27)
		- Updated Alliance quests in Grizzly Hills to DB (2025.01.29)
		- Added most Lunar Festival 'Elder' quests to DB (2025.01.29)
		- Updated Alliance quests in Sholazar Basin to DB (2025.01.31)
		- Added some Alliance quests in The Storm Peaks to DB (2025.01.31)
		- Added some of the 11.1 quests to DB including Dalaran finale and early intro of Undermine (2025.01.31)
		- Updated The Darkmoon Faire profession quests in the DB (2025.02.02)

	RQEFrame.lua
		- Fixed some options within RQE.ClickRandomQuestLogIndexButton function to call RQE.CheckAndClickWButton() instead of immediately clicking the "W" button. This is because the function call performs various checks to make sure if it is first necessary to click the button (2025.01.03)
		- Changed dynamic padding of RQEFrame's QuestNameText to allow for better wrap for longer quest titles (2025.01.03)
		- Added RQE.totalStepforQuest to addon table for totalSteps for quest contribution purposes (2025.01.24)
		- Fixed nil error for the RQE.SeparateStepText (2025.02.02)

	RQEMacro.lua
		- Added better visibility for displaying tooltip of item associated with Magic Button macro, and works with spells too that are in the macro (2025.01.06)
		- Added counter to Magic Button for items in inventory to better keep track (2025.01.06)
		- Updated macro to display tooltip when itemID is listed in the 'use' and 'cast' showtooltip while maintaining previous functionality for 'use' & gives itemCount if no itemID is present following the '#showtooltip' (2025.01.18)
		- Added some more context to other exceptionItemIDs (2025.01.19)
		- Updated itemCount to display if an item has at least 1 and less than 999 as it was 2 (2025.01.24)
		- Added new icon for emote usage to the exception table of the macro showtooltip (2025.01.25)

	WaypointManager.lua
		- Cleaned up unused code (2025.01.12)


11.0.7.5 (2025-01-02)

	**HIGHLIGHTS**
		- Updated RQE:CheckDBZoneChange() function to handle for multiple mapID checks in DB for a single CheckDBZoneChange check
		- Fixed issue where objective progress wasn't reliably advancing to next steps with data in DB
		- Added information to tooltip to display step information when hovering over the QuestID/Name in RQEFrame as well as when hovering over the step frame
		- Modified colors and better handling for quest complete as some quests weren't showing that it was complete when it actually was (such as Escort quests)

	Buttons.lua
		- Added failsafe code that when obtaining coordinate info from "W" button's tooltip that it will run RQE:StartPeriodicChecks() shortly thereafter (This only is applicable for author purposes with INFO debug requirement)

	Config.lua
		- Updated tooltip for debug menu in config panel to reflect that the INFO and INFO+ options are designed for author use only due to the amount of information that would be useless for the users/players

	Core.lua
		- Added utility function for table.includes
		- Cleaned up spacing in code
		- Updated RQE:CheckDBZoneChange() function to handle for multiple mapID checks in DB for a single CheckDBZoneChange check
		- Added information to tooltip to display step information when hovering over the QuestID/Name in RQEFrame as well as when hovering over the step frame
		- Modified colors and better handling for quest complete as some quests weren't showing that it was complete when it actually was (such as Escort quests)

	EventManager.lua
		- Added slight delay before running RQE:StartPeriodicChecks() function after PLAYER_LOGIN event fires
		- Fixed issue where objective progress wasn't reliably advancing to next steps with data in DB

	QuestingModule.lua
		- Modified colors and better handling for quest complete as some quests weren't showing that it was complete when it actually was (such as Escort quests)

	RQEDatabase.lua
		- Added/updated quests for legendary Battle for Azeroth cloak, "Ashjra'kamas, Shroud of Resolve"
		- Added some Hero Call quests to DB along with their updates
		- Added some Cata quests for Mount Hyjal zone to DB
		- Updated iconID to use "item:28372" instead of "item:118474" for SetRaidTarget(\"target\",7) macros
		- Updated DB for Alliance Hellfire Peninsula & Zangarmarsh quests
		- Updated DB quests for some of alliance Terokkar Forest quests

	RQEFrame.lua
		- Added information to tooltip to display step information when hovering over the QuestID/Name in RQEFrame as well as when hovering over the step frame
		- Modified colors and better handling for quest complete as some quests weren't showing that it was complete when it actually was (such as Escort quests)


11.0.7.4 (2024-12-28)

	*HIGHLIGHTS*
		- Ace3 Library Updates
		- Players can now click waypoint button of their choice to act as failsafe (even if the addon doesn't recognize that the player is on that step).
		- Updated info for failedfunct in DB (some quests have steps listed that have player fly to a new zone that aren't specifically part of the objectives) so that conditions no longer being met will revert player to earlier, more appropriate stepIndex

	Ace3
		- Library Updates

	Core.lua
		- Set RQE:StartPeriodicChecks() function call to not run if the player is on a taxi
		- Modified RQE:StartPeriodicChecks() function debug msgs
		- Updated failedfunct checks in RQE:StartPeriodicChecks() function
		- Corrected RQE:CheckDBZoneChange() function to now properly/better handle situation with failedfunct calls

	EventManager.lua
		- Commented information in code to state what event is firing when a call is being made within to the RQE:StartPeriodicChecks() function

	RQEDatabase.lua
		- Updated some code in the DB to include failedchecks in order to revert back to earlier stepIndex when a condition is no longer being met that advanced the quest to a new step

	RQEFrame.lua
		- Updated some debug to print info only if certain debug level is set in the configuration


11.0.7.4-Beta (2024-12-27)

	Core.lua
		- Commented out RQE:UpdateWaypointForStep(questID, stepIndex) function as this doesn't link to anything
		- Fixed memUsageText/RQE.memUsageText

	EventManager.lua
		- Added RQE.WaypointButtonHover true/false variable to ADDON_LOADED event function (used within RQEFrame.lua file)

	RQEFrame.lua
		 - Utilized RQE.WaypointButtonHover true/false respectively on WaypointButton:SetScript("OnEnter", function(self) and WaypointButton:SetScript("OnLeave", function()
		 - Added functionality to custom-click a stepIndex that the addon doesn't recognize you on to update waypoint, macros, etc


11.0.7.4-Alpha (2024-12-27)

	Buttons.lua
		- Moved waypointX, waypointY and waypointMapID within the RQE.UnknownButtonTooltip function so that these would be recognized and saved appropriately to the addon table

	Core.lua
		- Changed RQE:OnCoordinateClicked(stepIndex) function calls to RQE:OnCoordinateClicked() as the function doesn't have anything passed to it within the function itself
		- Removed duplicate RQE:TableToString function
		- Created addon table variable for the highestCompletedObjectiveIndex to be saved as RQE.highestCompletedObjectiveIndex
		- Created addon table variable for the memUsageText to be saved as RQE.memUsageText
		- Changed C_QuestLog.AddQuestWatch(RQE.BlackListedQuestID, 1) API call to C_QuestLog.AddQuestWatch(RQE.BlackListedQuestID) as watchType isn't being used in this case

	QuestingModule.lua
		- Created local variable of receipeName to be included in RQE:CreateRecipeTrackingFrame function call that is temporarily not used until it can be cleaned up
		- Uncommented section for the numTrackedBonusQuests and have this saved to the RQE addon table
		- Changed function call from UpdateChildFramePositions(lastCampaignElement, lastQuestElement, lastWorldQuestElement, lastBonusQuestElement) to UpdateChildFramePositions(lastCampaignElement, lastQuestElement, lastWorldQuestElement) as the lastBonusQuestElement isn't used with the bonus quests appearing within the Normal Quest Child Frame

	RQEDatabase.lua
		- Modified macro icons and waypoint/description information for the Shadowlands leveling campaign quests

	RQEFrame.lua
		- Changed RQE:OnCoordinateClicked(stepIndex) function calls to RQE:OnCoordinateClicked() as the function doesn't have anything passed to it within the function itself
		- Within checkRQEFrames:SetScript OnUpdate modified RQEQuestFrame (show/hide) to be RQE.RQEQuestFrame so that it would be recognizable

	WaypointManager.lua
		- Changed waypointTitle to title in the variable within the RQE:CreateWaypoint(x, y, mapID, title) function so that it would be better recognized


11.0.7.3 (2024-12-25)

	*HIGHLIGHTS*
		- Combined Campaign/Meta quests to be added under the previously called 'Campaign' Header and renamed to be 'Campaign/Meta'
		- Added functionality to track Bonus Quests of the player's current zone to the section under "Normal Quests"
		- Added "macro = { "" }," to quest steps, in the DB, that didn't already have a macro set as this would clear the macro when a new step was reached
		- Fixed LFG Creation tool for world boss resulting from a change to the API in 11.0.7 that changed activityID to activityIDs

	Buttons.lua
		- Additional debug tool added with mousing over the "W" Button to get chat to print out the waypoint, after it clicks the "W" Button

	Core.lua
		- Fixed nil error for questData.location at RQE.SaveCoordData function
		- Added RQE:GetBonusQuestsInCurrentZone() function to retrieve bonus quests that are in the player's current zone
		- Added RQE:GetAllQuestsInCurrentZone() and RQE:InspectTaskPOIs() functions for the sake of debugging only

	EventManager.lua
		- Changed local isTaskQuest = C_QuestLog.IsQuestTask(questID) to local isTaskQuest = C_QuestLog.IsQuestTask(questID) or C_QuestLog.IsThreatQuest(questID) within QUEST_WATCH_UPDATE event function

	QuestingModule.lua
		- Combined Campaign/Meta quests to be added under the previously called 'Campaign' Header and renamed to be 'Campaign/Meta'
		- Added functionality to track Bonus Quests of the player's current zone to the section under "Normal Quests"
		- Adjusted position of RQE.ClearBonusQuestElements() and RQE.AddBonusQuestToFrame() functions, within the file for better organization
		- Added functionality to click Bonus Quest so that it would open the quest details and map associated with that

	RQE.toc
		- Updated version#

	RQEDatabase.lua
		- Updated data for 'Legacy of the Vrykul' world quest in DB
		- Updated step info for 'Peak Precision' quest in DB
		- Updated description info for stepIndex 2 for the quest 'To the Siren Isle!' in DB
		- Updated step information for some quests in Tiragarde Sound (Battle for Azeroth expansion)
		- Added some end-game initial quests for Battle for Azeroth & some Legion zone breadcrumb quests to DB
		- Added "macro = { "" }," to quest steps, in the DB, that didn't already have a macro set as this would clear the macro when a new step was reached
		- Added some Cata and updated some Shadowlands quests in DB
		- Updated waypoint, macro, step info for DB on Shadowlands quests
		- Added additional details for Shadowlands quests and Winter Veil to DB

	RQEFrame.lua
		- Adds debug info to print coordText on mouse-over of the SeparateFocusFrameButton (removed for now)
		- Fixed RQE:LFG_Create(questID) due to an API change with C_LFGList.GetSearchResultInfo that changed activityID to activityIDs

	WaypointManager.lua
		- Fixed RQE:CreateWaypoint function designed to create custom waypoint if we have the x, y and mapID info (this is currently only utilized by manually running the function and isn't tied into any functions for auto running)


11.0.7.2 (2024-12-18)

	*HIGHLIGHTS*
		- Fix for hiding or closing RQE Frames, Hide Frames option in right click frame menu, and fix for Blizz Objective Tracker not showing up on press of LDB
		- Added initial quests for Siren Isle to DB

	Buttons.lua
		- Added setting to 'check' the enableFrame or enableQuestFrame when closing one of the frames with the "x" or close button

	Core.lua
		- Updated C_TaskQuest.GetQuestsForPlayerByMapID(uiMapID) to be C_TaskQuest.GetQuestsOnMap(uiMapID) as the old was deprecated with patch 11.0.5 and will be removed in patch 12.0, being replaced by the new API variant
		- Updated GetMerchantItemInfo(index) to be C_MerchantFrame.GetItemInfo(index) as the old was deprecated with patch 11.0.5 and will be removed in patch 12.0, being replaced by the new API variant

	EventManager.lua
		- Added function that temporarily hides the RQEFrame and RQEQuestFrame for 10 seconds on right-click menu in these frames
		- Modified the macro update when PLAYER_MOUNT_DISPLAY_CHANGED

	QuestingModule.lua
		- Added option to Hide RQE Objective Tracker by right-clicking on quest in this frame

	RQE.toc
		- Update Interface version

	RQEDatabase.lua
		- Added additional Battle For Azeroth (alliance) quests to DB
		- Added some Twilight Highlands (Cataclysm/Alliance) quests to DB
		- Added initial quests for Siren Isle to DB

	RQEFrame.lua
		- Added option to Hide RQE Objective Tracker by right-clicking on quest in this frame for 10 seconds
		- Added option to Print Questline (if available) by right-clicking on quest in this frame

	RQEMinimap.lua
		- Fixed issue where closing the frames from the LDB button resulted in the Blizzard Objective Tracker not being displayed


11.0.7.1 (2024-12-15)

	Config.lua
		- Modified the supertracking toggles to be independent of each other and also added additional tooltip info for enableNearestSuperTrack

	Core.lua
		- Modified RQE.CheckAndClickWButton() to better check if there is data in the RQEDatabase if not, the "W" Button won't be pressed
		- Modified RQE:GetClosestTrackedQuest() to check that quest is being watched and added failsafe to supertrack a quest that returns as being part of that zone if nothing is still supertracked
		- Added RQE:CheckMemoryUsage() to RQE:StartPeriodicChecks() to get a better idea, for debugging, add-on's performance
		- Only print schematics (reagents needed) if debug is set to INFO+
		- Modified code within RQE.CheckAndClickWButton() to only fire in more specific circumstances by adding a flag
		- Added flag to avoid multi clicking the "W" button when stepIndex was 1, but that stepIndex required multi steps (such as the step requiring killing 12 bears before advancing to stepIndex 2)
		- Check added to make sure quest is being supertracked before attempting to click the "W" button
		- Removed a RQEMacro:ClearMacroContentByName("RQE Macro") as this was resulting in macro clearing at inappropriate times

	DebugLog.lua
		- Removed debug print when DebugLog is cleared

	EventManager.lua
		- Added functionality to UNIT_INVENTORY_CHANGED and PLAYER_ENTERING_WORLD to run RQE:StartPeriodicChecks() as long as player isn't in combat
		- Removed RQE:ClickWaypointButtonForIndex(1) from RQE.handleSuperTracking() as this was overriding the waypoint location of what is specified in the DB when step 1 waypoint location differs from the waypoint under the "W" Button
		- Removed set to Waypoint Step One after SUPER_TRACKING_CHANGED as this might interfere with method to properly set stepIndex
		- Moved RQE:StartPeriodicChecks() into  nested check to first see if something was being supertracked in the PLAYER_ENTERING_WORLD event
		- Updates player coordinates (above RQEFrame) after PLAYER_MOUNT_DISPLAY_CHANGED (mounting/dismounting), PLAYER_CONTROL_GAINED (post-taxi with slight delay), & UPDATE_INSTANCE_INFO events (such as new dungeon/jumping into the Maw)
		- Updates player mapID (above RQEFrame) after UPDATE_INSTANCE_INFO event
		- Added BAG_NEW_ITEMS_UPDATED to better handle for CheckDBInventory check in DB
		- Set RQE:StartPeriodicChecks() to run after combat finishes
		- Added call to update mapID and coordinates to area above RQEFrame on zone change
		- Added flags for click of the "W" button within the RQEFrame so that it fires at more appropriate times and nixing much of the potential redundancy (including one that checks numfullfilled vs required to avoid clicking button multiple times when the stepIndex remains at 1)
		- Added function to close the RQEFrame and RQEQuestFrame and show the Blizzard Objective Tracker so that players could use run macro to complete quests that were completed via the Blizzard Objective Tracker

	QuestingModule.lua
		- Better handle if mouse is over the RQEQuestFrame when handling updates - this GREATLY improves memory performance from ~20mb to 7mb

	RQE.toc
		- Update version# with the upcoming release of patch 11.0.7

	RQEDatabase.lua
		- Removal of quest data not currently in the DB
		- Added side quests of Bastion, Maldraxxus, Ardenweald, and Revendreth to DB
		- Added Night Fae, Venthyr, Kyrian & Necrolord campaign quests to DB
		- Added additional callings for the 4 covenants (Shadowlands) to DB
		- Added 'Among the Kyrian' and 'Torghast' chapters of Kyrian campaign to DB
		- Added Chains of Domination Korthia campaign (Shadowlands) to DB
		- Added remainder of Zereth Mortis campaign quests to DB
		- Fixed some quests for the Darkmoon Faire for the CheckDBObjectiveStatus and CheckDBComplete as well as cleaned up for Blacksmithing quest in Darkmoon Faire to better handle item count checks
		- Added Enchanting weekly Dornogal questID 84084 to DB
		- Changed some questTitles in DB to move the type of quest to commented out lines when it comes to the profession of the Darkmoon Faire quests
		- Modified questID 29509 to include CheckDBInventory for cleaner macros
		- Updated waypoints, macros, etc for Maw and some Bastion campaign quests in DB
		- Updated Bastion, Maldraxxus, Ardenweald and Revendreth leveling campaign quests to DB
		- Added many of the initial quests for Battle for Azeroth to the DB

	RQEFrame.lua
		- Modified totalHeight of the RQEFrame content to handle larger numbers of quest steps

	WPUtil.lua
		- Commented out/removed code that dealt with opening the quest details/map when determining coordinates for quest (this is no longer needed as the DB will contain most of these waypoints and keeping this was resulting in complication of the map opening at inappropriate times.


11.0.5.2 (2024-11-26)

	Core.lua
		- Function that checks to see if quest is in the DB already and if it needs to be updated with new quest details

	DatabaseMain.lua
		- Added code to distinguish between quests in the various levels of the Warlords of Draenor garrison (as there are different pickup/turn-in coordinates for these quests based on garrison level)

	EventManager.lua
		- Function call that checks to see if quest is in the DB already
		- Cleaned up old/unused debug code

	RQEDatabase.lua
		- Added Borean Tundra, Howling Fjord, Grizzly Hills, Sholazar Basin, Storm Peaks Icecrown, Dragonblight, and Zul'Drak (Alliance) quests
		- Added Shadowmoon Valley (Warlords of Draenor-Alliance), Gorgrond, Talador, Spires of Arak and Nagrand quests to DB
		- Added Maw introduction quests from Shadowlands expansion, as well as Bastion, Maldraxxus, Ardenweald and Revendreth campaign quests
		- Added 'Cursed Tome' quest picked up from Shadowmoon Valley (Draenor) which is part of the Legion expansion of quests
		- Added many horde zone intro quests to DB
		- Added some weekly quests (including more in Dornogal) and cleaned up DB
		- Added some raid quests to DB for Castle Nathria and Sanctum of Domination

	RQEFrame.lua
		- Modified SearchGroup search section to work better for world quests (such as world bosses)
		- Fixed SearchGroup for LFG to better work between the various world bosses as some weren't showing up in the search

	WaypointManager.lua
		- Fixed nil error related to Waypoint creation system when questID is unknown/unlisted


11.0.2.47 (2024-10-29)

	Core.lua
		- Added function that checks to see if questData or steps exist in the RQEFrame and if not function will continue where it will click the "W" button in the RQEFrame
		- Added function in preparation of tracking certain event quests (such as the pumpkin quests)
		- Fixed table index nil error for taskPOI.questId
		- Require that the RQEFrame be shown before it will track nearest quest (this was a fix for a nil error)

	EventManager.lua
		- Clicks "W" Button upon PLAYER_ENTERING_WORLD, PLAYER_LOGIN, QUEST_WATCH_UPDATE, UNIT_QUEST_LOG_CHANGED, and ZONE_CHANGED_NEW_AREA if autoClickWaypointButton is a selected option by the player
		- Require that the RQEFrame be shown before it will track nearest quest (this was a fix for a nil error)

	QuestingModule.lua
		- Added RQE.CheckAndClickWButton() function call to be run when the QuestLogIndexButton in the RQEQuestFrame is pressed by player

	RQEDatabase.lua
		- Updates/Additions to quests in the DB
		- Cleaning up TBC and Wrath quests in the DB
		- Added Hero's Call (Hero's Call Board) quests to the DB
		- Added many Hellfire Peninsula, Zangarmarsh, Nagrand, Terokkar Forest, Netherstorm, and Shadowmoon Valley (Alliance) quests
		- Added Candy Buckets across Azeroth (more to come)
		- Added additional weekly quests in Dornogal

	RQEFrame.lua
		- Added function in preparation of tracking certain event quests (such as the pumpkin quests)

	WaypointManager.lua
		- Fixed nil error related to RQE.QuestIDText or missing questID at time of extractedQuestID


11.0.2.46 (2024-10-15)

	Buttons.lua
		- Added RQE.hoveringOnRQEFrameAndButton to be marked true/false based on if the player is hovering over the RQE.UnknownQuestButton within the RQEFrame or not
		- Added RQE:SaveSuperTrackedQuestToCharacter() when ClearButton is pressed in the RQEFrame
		- Cleared commented out function that has been resolved already
		- Fixed issue where groups for World Bosses either prevented existing groups from being located or your current group from being visible
		- Modified tooltip over the "W" button as it was using continentID instead of mapID to display waypoint tooltip (not impacting waypoint creation, only the tooltip itself)

	Config.lua
		- Added enableNearestSuperTrackCampaignLevelingOnly option to the settings panel and configuration frame

	Core.lua
		- Added (preliminary) function for the purpose of adding tradeskill tracking to the RQEQuestFrame (currently not clickable, only shows up in the RQEQuestFrame)
		- Added code to re-supertrack world quests in addition to the campaign/regular quests that could be re-supertracked as last quest, but runs a check to make sure that that WQ is available
		- Added RQE.CheckQuestInfoExists() for the purpose of clearing the Focus Frame when it should be blank as nothing is being tracked
		- Added function to print the mapID, x and y position for the C_QuestLog.GetNextWaypointForMap, using the GetQuestUiMapID to obtain a quests appropriate mapID
		- Adjusted frameHeight, frameWidth, xPos and yPos of RQEFrame and RQEQuestFrame
		- Modified RQE:GetClosestTrackedQuest() to take into account for campaign quests at max level vs leveling up (an option for the player to potentially level up through the campaign but super track the nearest quest in general at max level)
		- Set enableNearestSuperTrackCampaignLevelingOnly option as 'false' by default

	EventManager.lua
		- Added check to potentially clear macro and FocusFrame on ZONE_CHANGE... and QUEST_WATCH_LIST_CHANGED
		- Added check to find if Focus Frame should be cleared as nothing is being super tracked when UPDATE_INSTANCE_INFO event function is fired
		- Added check to RQE:StartUpdatingCoordinates() within PLAYER_STARTED_MOVING event only if this is selected (in order to save on memory usage)
		- Added event function to listen for TRACKED_RECIPE_UPDATE for the tracking of the tradeskill in the RQEQuestFrame
		- Fix for UNIT_AURA to change filter to arg5 (previously had two arg4)
		- Added RQE:UpdateContentSize() to PLAYER_STARTED_MOVING and SUPER_TRACKING_CHANGED event functions
		- Adjusted yPos of RQEQuestFrame
		- Fixed QUEST_ACCEPTED to now automatically track all quests (such as Meta) when they are accepted
		- Removed section of ClearMacroContents within PLAYER_STARTED_MOVING as this is redundant and accomplished further down in the code
		- Set RQE.hoveringOnRQEFrameAndButton as 'false' by default on ADDON_LOADED event
		- Set restoration of Frame Position for the RQEFrame on ADDON_LOADED to prevent frame from sometimes glitching out and moving to inappropriate location and changing your positional preference

	QuestingModule.lua
		- Adjusted yPos of RQEQuestFrame
		- Added child frame for the tracking of tradeskill in the RQEQuestFrame

	RQEDatabase.lua
		- Added MANY more side quests for TWW expansion

	RQEFrame.lua
		- Adjusted frameHeight, frameWidth, xPos and yPos of RQEFrame and its anchor point
		- Modified totalHeight calculation within RQE:UpdateContentSize(), which is responsible for handling the height of the RQEFrame and allow proper scroll function
		- Fixed issue where groups for World Bosses either prevented existing groups from being located or your current group from being visible
		- Fix for the RQEFrame to update the correct frame size and position on resize and dragging as this SetScript was missing

	RQEMacro.lua
		- LUA error fix: Add-on will not clear the macro if player is inside an raid or dungeon group while inside an instance or in combat

	WPUtil.lua
		- Run RQE:StartPeriodicChecks() when player manually presses the "W" button in the RQEFrame (this prevents this weighty function from being called automatically through other functions firing that interact with the RQE.UnknownQuestButtonCalcNTrack function


11.0.2.45 (2024-10-04)

	Buttons.lua
		- Modified function behind the button click for the 'Search Group' button (this is used to create/list or search for groups for quests of such things like World Bosses

	Core.lua
		- Added qualityString for criteriaInfo for GetCriteriaInfoByStep and GetCriteriaInfo

	EventManager.lua
		- Added RQE:UpdateMapIDDisplay() to PLAYER_CONTROL_GAINED event (follows after getting off taxi)

	QuestingModule.lua
		- Nil fix for criteriaInfo within UpdateScenarioFrame function

	RQEDatabase.lua
		- Added more quests to DB

	RQEFrame.lua
		- Modified the functions that control the searching for and creation of group for the world boss that is called when the button is clicked from Buttons.lua that was edited in this update
		- Ensured that the questID used was not looking at a global questID potentially causing conflicts with other add-ons


11.0.2.44 (2024-10-02)

	Core.lua
		- Created ability to restore last super tracked quest on login of character (questID is saved anytime there is a super track change to the character-specific DB and restored on login) as long as player still has that quest
		- Fix made for the CreteMacroForCurrentStep call within RQE:ClickWaypointButtonForIndex(index) function to have the appropriate flag usage
		- Temporarily had SearchBox and SearchButton initialized in InitializeFrame, within Core.lua but moved back to RQEFrame.lua
	
	EventManager.lua
		- Added flags for QUEST_WATCH_UPDATE and SUPER_TRACKING_CHANGED that prevent UNIT_QUEST_LOG_UPDATE from firing immediately after (some quests may not fire QUEST_WATCH_UPDATE when progress is made, but UNIT_QUEST_LOG_UPDATE does fire). Flags are reset at start with QUEST_LOG_UPDATE if they exists.
		- Added additional flags for ITEM_COUNT_CHANGED
		- Added macro check to PLAYER_STARTED_MOVING if not flying, mounted or using taxi and if the macro is empty and removed it from PLAYER_REGEN_ENABLED (leaving combat) as this was causing lag after combat ended.
		- Cleaned up code under ADDON_LOADED & SUPER_TRACKING_CHANGED event functions
		- Created events on PLAYER_LOGIN to restore last super tracked quest

	QuestingModule.lua
		- Added method for the saving of super tracked quest when super tracking has been changed under the UpdateRQEQuestFrame() and UpdateRQEWorldQuestFrame() functions

	RQE.toc
		- Reordering of load list

	RQEFrame.lua
		- Added method for the saving of super tracked quest when super tracking has been changed under the RQE.ClickUnknownQuestButton() function


11.0.2.43 (2024-09-28)

	Config.lua
		- Added enableNearestSuperTrackCampaign options
		- Added showPlayerMountDisplayChanged and separated it from showPlayerRegenEnabled
		- Added enableGossipModeAutomation to allow/disallow for function of macro operation with Gossip function calls

	Core.lua
		- Added enableGossipModeAutomation to local defaults with turned off as this is fairly experimental and may result in some breakage if changes are made by Blizzard in the future to the index or NPC names
		- Added failsafe that UpdateFrame won't fire unless something is being super tracked. This should improve the overall efficiency of the add-on's operation
		- Added failsafe to RQEMacro:CreateMacroForCurrentStep() when CheckQuestObjectivesAndPlaySound() fires a sound for objective complete or quest complete
		- Reverted bits of the file to 11.0.2.41 to fix SeparateFocusFrame waypoint button being missing and re-enabled the performance fixes from 11.0.2.42
		- Set default to display 'showPlayerMountDisplayChanged' as false in local defaults

	EventManager.lua
		- Added RQE:GetClosestTrackedQuest() / RQE.TrackClosestQuest() to various events as well as a timed delay to the one associated with the PLAYER_ENTERING_WORLD
		- Added UPDATE_SHAPESHIFT_COOLDOWN and UPDATE_SHAPESHIFT_FORM to check for macro if not in combat, not in instance and macro is empty to ensure that it gets updated just as is done with PLAYER_MOUNT_DISPLAY_CHANGED for non-druids (commented this out for now until I can get better addon performance with this enabled)
		- Added UNIT_ENTERING_VEHICLE to check quest step status/macro operation when entering another player's vehicle to accommodate for similar circumstance as PLAYER_MOUNT_DISPLAY_CHANGED if not doing 2-player/multi-mount mounting
		- Separated PLAYER_MOUNT_DISPLAY_CHANGED from PLAYER_REGEN_ENABLED and added failsafe to new PLAYER_MOUNT_DISPLAY_CHANGED event handler to check macro contents if they are correct with quest's current step

	QuestingModule.lua
		- Commented out BonusObjectiveChildFrame for now as it was improperly operating
		- Reverted to pre-BonusObjectiveChildFrame for anchor update functions

	RQEDatabase.lua
		- Added RQE.SelectGossipOption to macro section for questID 78631 for testing and eventual expansion (along with other additional quests following this)
		- Fixed neededAmt for questID 78383's objectiveIndex 2 as it was stuck and wouldn't advance the WaypointButton further

	RQEFrame.lua
		- Fixed issue where the SeparateFocusFrame was extending beyond the RQEFrame and preventing clicks of the buttons in the RQEQuestFrame or interacting with some of the top-most quests in that frame


11.0.2.42 (2024-09-26)

	- Performances fixes as add-on would lag spike between some quest objectives


11.0.2.41 (2024-09-26)

	Buttons.lua
		- Created system of saving waypoint information to a variable to be used in waypoint creation under the automation system
		- Fixed macro not being cleared when the "C" ClearButton was pressed within the RQEFrame
		- Modified code for the "C" Clear Button to better handle clearing the frame (focus frame, in particular) when pressed.
		- Moved "C" ClearButton script function outside of the button so that it could be more easily called
		- Removed SetPropagateMouse code

	Config.lua
		- Utilized different method for calling function to ensure persistent update of the RQEMagicButton key binding between sessions

	Core.lua
		- Added check for if player was in party/raid instance and if so, not to update/check macro (prior to this existing there was a momentary bump in lag whenever it checked which was more noticeable in these environments)
		- Added function that is responsible for checking and tracking closest quest
		- Added nil check for questData within the RQE:CheckScenarioStage(questID, stepIndex) function
		- Changed way that isSuperTracking is handled by running a function that checks the RQEFrame, but kept the original method of API in case RQEFrame is empty but quest is being super tracked
		- Created separate function that creates a tooltip as this needed to be able to accommodate for the Bonus Objective quests
		- Creates/checks macro status when RQE:StartPeriodicChecks runs to see if it has the correct macro in place
		- Moved RQE.InitializeSeparateFocusFrame() function call outside of the debug statement so that it would fire appropriately
		- Removed SetPropagateMouse code
		- Fix for WQ not being removed when it should've been cleared from the RQEQuestFrame
		- Fixed text that gets used when checking the add-on memory usage above the RQEFrame
		- Start of work in adding counter for the bonus quests to be counted in the world quest frame
		- Adjusted x, y of RQEFrame and RQEQuestFrame default location to not interfere with default minimap location

	DebugLog.lua
		- Removed SetPropagateMouse code

	EventManager.lua
		- Added calls to start/stop/update timer that would give timer in scenario that persists between reloads
		- Added check when PLAYER_STARTED_MOVING that if not in a scenario and nothing super tracked it will clear the RQEFrame and macro if it exists
		- Added enableNearestSuperTrack for PLAYER_ENTERING_WORLD event
		- Added functionality for the RQEFrame to scroll to top under zone change occurs as long as player isn't mousing over the RQEFrame at the time
		- Added modification to have dynamic height for scenario child frame based on number of criteria
		- Added some calls to add/remove non-world quests when QUEST_ACCEPTED and QUEST_REMOVED fire to act as a failsafe
		- Code cleanup
		- Fixed bug that resulted in WQ being tracked that shouldn't be and proper removal when leaving the area of those automatically accepted WQ
		- Fixed error with ToggleFramesAndTracker attempting to run while in combat
		- Fixed to be sure to run UpdateRQEWorldQuestFrame() when a quest is accepted as normal triggers don't fire with bonus objectives
		- Removed (commented out) enableNearestSuperTrack for PLAYER_LOGIN event as this is now covered by the optimal PLAYER_ENTERING_WORLD
		- Simulated click of "C" ClearButton when quest turned in and nothing is being super tracked
		- Utilized different method for calling function to ensure persistent update of the RQEMagicButton key binding between sessions

	QuestingModule.lua
		- Added Bonus Objectives child frame & GatherAndSortBonusQuestsByProximity
		- Added check for scenario to update the frame when the RQEFrame/RQEQuestFrame are re-opened
		- Added dynamic height adjustment for scenario child frame
		- Added functionality to track bonus objectives when player is at that location
		- Added questClassification to better understand if a freshly acquired quest was a bonus quest or something else
		- Corrected anchoring of child frames
		- Fix made that was preventing bonus objective quests from showing up in the RQE Quest Tracker or being removed when either QUEST_ACCEPTED or QUEST_REMOVED events fired
		- Modified height and position of the child frames, adjusted anchoring with child frames
		- Modified position of the QuestLevel and Name associated with the Bonus Objective quest
		- Modified the size of the child frames
		- Removed some debug messages
		- Reverted GatherAndSortWorldQuestsByProximity function to older version as Bonus Objectives are placed in their own child frame
		- Timer associated with scenario will persist between /reloads and reads how long player has been inside that instance/scenario

	RQEDatabase.lua
		- Added some non-campaign leveling quests from Isle of Dorn to the DB
		- Updated waypoints on some quests in Hallowfall

	RQEFrame.lua
		- Added visible slider with animation as aid/option for scrolling the RQEFrame
		- Fixed SeparateFocusFrame so that it would no longer be moveable
		- Modified InitializeSeparateFocusFrame to display how many stepIndex (waypoint buttons) exist for a particular quest to better aid player in where they are in the chain of events for super tracked quest.
		- Modified the totalHeight of RQE.content in the RQE:UpdateContentSize() function as it was too large making scrolling a bit of a headache
		- Removed SetPropagateMouse code
		- Renamed the RQEFrame header to be "RQE Quest Helper" to better describe its function

	RQEMacro.lua
		- Fix 'EditMacro' error received, script rang too long
		- Fix for RQEMagicButton keybinding not working

	RQEMinimap.lua
		- Fix issue with RQE:ToggleFramesAndTracker() being protected and unable to close, thru toggle during combat.
		- Added another method to check the text of the RQEFrame for possible super track questID

	WaypointManager.lua
		- Added code to save x, y and mapID into addon table when RQE:OnCoordinateClicked(stepIndex) function fires as a means to attempt to correct issue where waypoint created was from previous stepIndex's waypoint from the DB

	WPUtil.lua
		- Added system to save coordinate data to a specific variable as the quest progress moves through the objectives


11.0.2.40 (2024-09-14)

	Buttons.lua
		- Modified code for the "C" Clear Button to better handle clearing the frame (focus frame, in particular) when pressed.
		- Removed SetPropagateMouse code

	Core.lua
		- Added nil check to RQE:ClearSeparateFocusFrame() to make sure it first exists
		- Modified and fixed RQE:ClearSeparateFocusFrame() to obtain questID (current supertracked questID), stepIndex and stepData as some variables were returning nil

	DebugLog.lua
		- Removed SetPropagateMouse code

	EventManager.lua
		- Fixed nil error with waypoint click in QUEST_WATCH_UPDATE and SUPER_TRACKING_CHANGED events
		- Added RQE:StartPeriodicChecks() for CheckDBZoneChange (tested with questID 79197) to run after ZONE_CHANGED_NEW_AREA event (which ticks when mapID changes)
		- Added enableNearestSuperTrack for QUEST_WATCH_LIST_CHANGED event
		- Fixed PLAYER_LOGIN event for DB file fetching in Saved Variables

	RQEDatabase.lua
		- Added quests from Hallowfall and Azj-Kahet to DB
		- Fix of some spelling errors
		- Fix questID 78642 in the database in terms of values

	RQEMacro.lua
		- Fix 'EditMacro' error received


11.0.2.39 (2024-09-13)

	Core.lua
		- Fixed RQE:StartPeriodicChecks() as CheckDBObjectiveStatus wasn't updating the waypoint and now it is. Tentative switch for CheckScenarioStage and CheckScenarioCriteria but will need further testing to be sure same fix worked
		- Modified waypoint creation to correctly 'click' the applicable waypoint - this was previously clicking earlier 'clicked' waypoints in the RQEFrame

	EventManager.lua
		- Modified ITEM_COUNT_CHANGED, BAG_UPDATE, MERCHANT_UPDATE, and UNIT_INVENTORY_CHANGED events to use string.find just as was done in the RQE:StartPeriodicChecks() function in Core.lua
		- Fixed nil error with waypoint click in SUPER_TRACKING_CHANGED event

	RQEDatabase.lua
		- Modified waypoint coordinate for a few quests in Ringing Deeps

	WaypointManager.lua
		- Created backup method for waypoint creation (for testing purposes)


11.0.2.38 (2024-09-12)

	Core.lua
		- Removed flags in RQEMacro:CreateMacroForCurrentStep() and RQE:StartPeriodicChecks() as not working as desired
		- Added 'CheckScenarioStage' and 'CheckScenarioCriteria' as options for auto waypoint/stepIndex advancement
		- Added RQE:UpdateSeparateFocusFrame() to end of RQE:StartPeriodicChecks()

	EventManager.lua
		- Fixed nil error caused on lines 1780 and 2455: RQE.WaypointButtons[RQE.AddonSetStepIndex]:Click()
		- Validation to stepData.funct before use in UNIT_AURA
		- Added RQE:StartPeriodicChecks() to SCENARIO_UPDATE event
		- Added RQE:StartPeriodicChecks() to UNIT_QUEST_LOG_CHANGED event
		- Removed (commented out) several RQE:UpdateSeparateFocusFrame() as this was added to end of RQE:StartPeriodicChecks()

	QuestingModule.lua
		- Code cleanup

	RQEDatabase.lua
		- Modifications to some of the Darkmoon Faire profession weekly quests
		- Fixed questID 78741 check funct used in step 2
		- Updated questID 78642 to include those steps from that scenario quest

	RQEFrame.lua
		- Code cleanup


11.0.2.37 (2024-09-05)

	Buttons.lua
		- Added flag for RQE.ClearButtonPressed

	Config.lua
		- Added option to debug settings to show debug messages from StartPeriodicChecks function

	Core.lua
		- Added flag priority for RQE:StartPeriodicChecks() function to limit the number of calls to this function to determine if it is time to advance the stepIndex (waypoint button denoted by a number in the RQEFrame/super-track frame)
		- Added flag system for RQEMacro:CreateMacroForCurrentStep() for efficiency and went different code slightly with RQE:StartPeriodicChecks(), while code is new and works in current form, flags are not yet properly in place. The RQE:StartPeriodicChecks() will be ready for the update once flags are ready
		- Fixed issue with RQEQuestFrame:IsShown and RQEQuestFrame:Show to be RQE.RQEQuestFrame and not RQE.RQEQuestFrame:IsShown()

	DebugLog.lua
		- Cleaned up code

	EventManager.lua
		- Created system of flags before and after the event firings call the RQE:StartPeriodicChecks() function to check if it should advance the stepIndex
		- Added ability to remove Raid Marker from target when QUEST_ACCEPTED or QUEST_FINISHED fires
		- Added additional requirements for selection before some Scenario-type debugs would print to chat
		- Changed RQEQuestFrame and not RQEQuestFrame:IsShown() to be RQE.RQEQuestFrame and not RQE.RQEQuestFrame:IsShown()
		- Cleaned up code

	RQEDatabase.lua
		- Added some additional description to some quests to make it easier to understand location of certain NPCs/objects, etc

	RQEMacro.lua
		- Fixed stack overflow LUA error from the RQE.CheckCurrentMacroContents() function
		- Removed old code relating to combat checks since macros update just fine while in combat

	WaypointManager.lua
		- Fixed error of DatabaseSuperX, DatabaseSuperY being saved as globals vs more efficient addon namespace

	Misc.
		- Switched many macro creation functions to the newer RQEMacro:CreateMacroForCurrentStep() function call that does a more efficient job and has checks to make sure that the macro is correct. If correct, it won't run further - making add-on more efficient at handling memory resources and lag
		- Added note of compatibility issue between RQE and World Quest Tracker add-on in the TOC. A notation is currently listed on the RQE Curseforge page. This is something that doesn't exist if either RQE or WQT are used, but manifests in the form of some quests being listed as world quests when they shouldn't be. Problem goes away when WQT is disabled.


11.0.2.36 (2024-09-04)

	Config.lua
		- Added DebugLog Toggle in Debug Setting in Configuration Frame

	Core.lua
		- Created flags between QUEST_ACCEPTED and SUPER_TRACKING_CHANGED
		- Added RQEMacro:CreateMacroForCurrentStep() function that creates macros based on current step of current super tracked quest and, before proceeding, checks to see if current macro (if exists) matches what it should be

	DebugLog.lua
		- Added functionality to only send info to debug log for storage if box is checked in Configuration Frame
		- Added ability to clear Debug Log via slash command

	EventManager.lua
		- Added flags between QUEST_ACCEPTED and SUPER_TRACKING_CHANGED to increase efficiency/performance of add-on
		- Re-enabled functionality to supertrack nearest tracked (watched quest). This was a feature in 11.0.2.35 release from 2004-09-02, but had been temporarily purged to conduct fixes to performance and bugs

	QuestingModule.lua
		- Reverted to QuestingModule from 2024-09-02.1726 as WQ were being hidden and made slight changes so some non-world quests wouldn't be counted but WQ would remain counted and listed

	RQEFrame.lua
		- Cleared out some of the code that was used in the creation of macros that was duplicative and potentially impacting add-on performance
		- Added functionality that requires modifier key be held to scroll master status frame when hovering over it, otherwise the RQEFrame (super track frame remains focus of scrolling)

	RQEMacro.lua
		- Cleared unused debug msg
		- Fixed RQE.CheckCurrentMacroContents() function so it once again checks to see if existing macro is the expected macro

	WaypointManager.lua
		- Cleared unused debug msg


11.0.2.35 (2024-09-02)

	Buttons.lua
		- Added RQE:ClearSeparateFocusFrame functionality to the ClearButton in the RQEFrame

	Config.lua
		- Added additional options for debugging in Config Frame.
		- Added option that super track the nearest quest, if super track frame is empty when QUEST_FINISHED event fires (default: on). Placed this option in settings panel and configuration frame
		- Modified order numbers to accommodate addition of Blizzard objective frame toggle option

	Core.lua
		- Updated debug prints with RQE.CheckThatQuestStep() -- this is a 'disconnected function' that is able to only be run using the in-game /run command in order to act as a debugging tool for quest progression
		- Added new setting to save Waypoint value (RQE.AddonSetStepIndex) to prevent RQEFrame from overriding when autoClickWaypoint is actively assisting player in quest step guidance (this would manifest by going to inappropriate waypoint buttons as quest progression occurred).
		- Added additional 'defaults' to set for the additional config options added to the Config Frame.
		- Added function to get the nearest super track questID
		- Added RQE:ClearSeparateFocusFrame function to clear the newly created master status frame within the RQEFrame

	DebugLog.lua
		- DEFAULT_CHAT_FRAME:AddMessage() will now be displayed in the DebugLog

	EventManager.lua
		- Commented out most of the code within RQE.handleUnitQuestLogChange function as much of what is done here is already handled through the QUEST_WATCH_UPDATE event that gets fired before it
		- Optimized QUEST_WATCH_UPDATE event listener to improve efficiency of the add-on as increased lag was sometimes noticed when this event fired as a result of a quest being completed.
		- Settings added for when RQE.AddonSetStepIndex should be initialized and reset
		- Added better visibility to debug messages based on new setting added to 'Debug' section of the Config Frame.
		- Removed (commented out) many events that are redundant and were causing massive performance issues (particularly as player would progress through more and more quests)
		- Added code to set super track to nearest quest, if enableNearestSuperTrack is enabled (default: on) when QUEST_FINISHED event fires

	QuestingModule.lua
		- Added fix for WQ header being displayed when none are selected (some quests were returning with the C_QuestLog.GetNumWorldQuestWatches() API even though they weren't actually WQ as determined thru C_QuestLog.IsWorldQuest(questID)
		- Commented out defunct code

	RQEDatabase.lua
		- Modified some quests in the neededAmt and objectiveIndex as some quests with multiple steps associated with a single objective need to start off a neededAmt of 0, some with a neededAmt of 1 (based on how the add-on is reading this step/its 'objective')
		- Improvements to the information from the pre-Isle of Dorn quests

	RQEFrame.lua
		- Switched some debug code to only print if INFO+ debug level is active
		- Created a master status frame that states which stepIndex you're on and what the stepIndex description reads (to avoid need to scroll with each stepIndex progression made)

	WaypointManager.lua
		- Added nil checks

	Misc.:
		- Cleaned up code (including spacing and indents).


11.0.2.34 (2024-09-01)

	Core.lua
		- Major improvements to the performance of the add-on
		- Corrected for nil error in RQE:CheckObjectiveProgress function
		- Many debugs added to solve issue with quest steps not advancing when the quest steps are listed in the RQEDatabase
		- Implemented new changes into the RQE:StartPeriodicChecks()
		- Cleaned up code and debug msgs to be swapped over the RQE.debugLog/RQE.infoLog instead of print

	EventManager.lua
		- Improved performance as associated with the SCENARIO_CRITERIA_UPDATE listener running too often and using a lot of resources (particularly loading screens when zoning out of story instances)
		- Added a display memUsageText with each event listener that fires to check if certain events are causing problems
		- Removed extra bits of RQE:StartPeriodicChecks() from some of the listeners that were slowing performance of the add-on by doing redundant/repeat checks of this hog of a function

	RQEDatabase.lua
		- Many updates for quests (some quests need to have their first neededAmt of the first objectiveIndex set to 0 instead of 1, more changes may be further needed as debugging continues)
		- Modifications to some quests to fix waypoints

	RQEFrame.lua
		- Fix to performance problems and with quests not advancing properly from one stepIndex to the next


11.0.2.33-beta (2024-09-01)

	Core.lua
		- Implemented new changes from RQE.CheckThatQuestStep() into the RQE:StartPeriodicChecks()
		- Major improvements to the performance of the add-on

	EventManager.lua
		- Added a display memUsageText with each event listener that fires to check if certain events are causing problems
		- Removed extra bits of RQE:StartPeriodicChecks() from some of the listeners that were slowing performance of the add-on by doing redundant/repeat checks of this hog of a function

	RQEDatabase.lua
		- Many updates for quests (some quests need to have their first neededAmt of the first objectiveIndex set to 0 instead of 1, more changes may be further needed as debugging continues)

	RQEFrame.lua
		- Commented out the added debug print msgs as they are no longer needed (or at least not at this time since seemingly fixing the quest advancement and performance problems)


11.0.2.33-alpha (2024-09-01)

	Core.lua
		- Corrected for nil error in RQE:CheckObjectiveProgress function
		- Many debugs added to solve issue with quest steps not advancing when the quest steps are listed in the RQEDatabase

	EventManager.lua
		- Improved performance as associated with the SCENARIO_CRITERIA_UPDATE listener running too often and using a lot of resources (particularly loading screens when zoning out of story instances)
		- Added several print debugs associated with 'RQE.LastClickedButtonRef.stepIndex being set to 1' (this is temporary)

	RQEDatabase.lua
		- Modifications to some quests to fix waypoints

	RQEFrame.lua
		- Potential fix in place to keep RQE.LastClickedButtonRef and WaypointButton.stepIndex from resetting to "1" when in the middle of a quest (this is having the effect of setting the stepIndex/waypoint button to 1 and preventing advancement without a reload


11.0.2.32 (2024-08-31)

	Buttons.lua
		- Removed unneeded code for preventing some code from running during combat - this appeared to be an error when this is actually taint and most of what I run should be fine to update their own frames in or out of combat

	Config.lua
		- Removed some debug print lines

	Core.lua
		- Removed unneeded code meant to prevent taint (handling different way for now)
		- Add ability to select specific gossip option based on macro in the RQEDatabase (when available)

	DebugLog.lua
		- Reverted to a previous version of the DebugLog before I did button checks to determine cause of taint.

	EventManager.lua
		- Added GOSSIP_CLOSED, GOSSIP_CONFIRM, GOSSIP_CONFIRM_CANCEL, and GOSSIP_SHOW events along with set up for the add-on to automatically chose gossip option for an NPC based on macro in RQEDatabase
		- Removed unneeded code meant to prevent taint

	QuestingModule.lua
		- Removed some code that was setting RQE.shouldCheckFinalStep flag to false when may be causing problems with advancing steps
		- Removed unneeded code meant to prevent taint

	RQEDatabase.lua
		- Added more code and detail to The Rising Deeps (now all three chapters are in the RQEDatabase and able to be accessed by the RQEFrame when super tracked
		- Added initial steps into Hallow Fall zone to the database

	RQEFrame.lua
		- Add additional bits to run function to update frame size when number of steps may exceed window size of the frame.
		- Removed unneeded code meant to prevent taint

	RQEMacro.lua
		- Code clean-up

	Taintless.XML
		- Added to file to reduce issues with such things like Button and Frame Pass-Thru errors that don't effect the overall functionality of the add-on, but are a nuisance unless you have BugSack/BugGrabber addons
		
	WPUtil.lua
		- Removed unneeded code meant to prevent taint


11.0.2.31 (2024-08-30)

	Buttons.lua
	Core.lua
		- Fix of error stemming from UpdateFrame function, in Core.lua that some bits weren't allowed to be fired in combat - this this function is now fixed
		- Updated function name for the colorize objective function in Core

	EventManager.lua
		- Added flags to be checked following combat ending to see if functions need to be run that were attempted to have been run while combat took place

	QuestingModule.lua
	RQEFrame.lua
		- Updated function name for the colorize objective function
		- Added InCombatLocked at top of colorize function located here


11.0.2.30 (2024-08-29)

	Core.lua
		- Set a number of flags to default values that will trigger if certain functions fire during an event while combat is in progress. That flag is then checked to re-run the paused function once combat terminates
		- Sorted list of flags

	EventManager.lua
		- Fix to propagate error related to RQE:QuestTypes() firing during SUPER_TRACKING_CHANGED event - made so it would re-run function after combat ends
		- Added additional checks after combat ends (PLAYER_REGEN_ENABLED event) to re-run functions if flag passes as true because an earlier attempt, during combat, was made to run said function

	QuestingModule.lua
		- Added Rewards Tooltip for the RQEFrame (SuperTrack quest frame) and the RQEQuestFrame (quest tracker)
		- Fix to propagate error with setting anchor points (RQE.RQEQuestFrameSetChildFramePoints() function) of child frames while in combat (with reset flag after combat ends)
		- Moved a number of lines of code dealing with child frame anchors of the RQEQuestFrame (scenario, campaign, regular, world quest, achievement) to function outside of previous UpdateRQEQuestFrame() function with call after combat flag/check
		- Added code to prevent PropagateMouseClicks when combat is in process for QuestLogIndexButton button clicks

	RQEDatabase.lua
		- Added more quests, including for 2 of the 3 campaign chapters for "The Ringing Deeps" zone

	RQEFrame.lua
		- Set code/checks to prevent/delay adjustment of frame width of the RQEFrame (SuperTrack frame) to run after combat ends, should they be called when combat is in process


11.0.2.29 (2024-08-29)

	Core.lua
	QuestingModule.lua
		- Fix implemented following the API change from 11.0 where scenario criteria was no longer available


11.0.2.28 (2024-08-29)

	EventManager.lua
		- Added functionality to automatically track a quest when QUEST_ACCEPTED fires (not sure why this wasn't the case before)

	RQEDatabase.lua
		- 78715: updates to waypoints on consoles
		- 80321: updates to waypoints for Khadgar's Portal in Dalaran before porting to Khaz Algar "shores"
		- 78462: Added some more info to description


11.0.2.27b (2024-08-28)

	Core.lua
		- Made it default that autoClickWaypointButton is true as this is of paramount importance in use of the walk thru guide!

	Misc.:
		- Reverted some code due to pass-thru error by commenting it out as this didn't fix the problem that came with 11.0 api passthru button changes


11.0.2.27 (2024-08-28)

	Buttons.lua
		- Misc. code clean-up and spacing

	Core.lua
		- Added RQE:CheckObjectiveProgress function for purposes of checking what stepIndex player should be on for a given quest
		- Update to StartPeriodicChecks to include potential for CheckDBObjectiveStatus in the RQEDatabase

	DatabaseMain.lua
	DebugLog.lua
		- Added debug coding for button click checks (disabled for players as not relevant)

	EventManager.lua
	QuestingModule.lua
		- Prevent WaypointButton (stepIndex# buttons) from being updated while in combat as may have been responsible for button passthru error

	RQEDatabase.lua
		- Include WarWithin for examining of information from the RQEDatabase
		- Added campaign quests through Isle of Dorn and part of The Ringing Deeps (including waypoints and macros)

	RQEFrame.lua
		- Update the content height of the RQEFrame after a brief delay following ADDON_LOADED and SUPER_TRACKING_CHANGED events in order to populate for quests with many steps
		- Added RQE:UpdateContentSize to when using scrollwheel as some quests with >7 objectives were being cut off/hidden unless frame were resized
		- Prevent WaypointButton (stepIndex# buttons) from being updated while in combat as may have been responsible for button passthru error

	RQEMacro.lua
		- Modified code for RQE.MagicButton macro

	WPUtil.lua
		- Prevent UnknownQuestButton "W" from being updated while in combat as may have been responsible for button passthru error


11.0.2.26 (2024-08-22)

	EventManager.lua
		- Fix made for ObjectiveTracker continuing to show up constantly
		- Removed many lines previously added for HideObjectiveTracker that existed before the fix went in place with this version
		- Added some additional functions for payload information temporarily (these are commented out and are not running on release client)


11.0.2.25 (2024-08-19)

	EventManager.lua
		- Additional placements of HideObjectiveTracker() function -- additions were needed following 11.0
		- Cleaned up code

11.0.2.24 (2024-08-19)

	Core.lua
		- Fixed coding so that the Minimap button would reflect properly the checkbox in the SettingsPanel and ConfigFrame


11.0.2.23 (2024-08-19)

	- Massive code cleanup (removed/re-worded comment lines)

	Config.lua
		- Added minimapButtonAngle for minimap button position as it relates to minimap (also included this setting in the ConfigFrame)
	
	Core.lua
		Variables removed no longer used:
		- Removed RQE.OverrideHasProgress, RQE.hasClickedQuestButton, RQE.AutoWaypointHasBeenClicked and RQE.canUpdateFromCriteria
		
		Functions removed no longer used:
		- RQE.CheckMouseHoverForTooltip, RQE.ScanAndCacheZoneQuests (duplicate), RQE:HighlightCurrentStepWaypointButton
		
		Re-enabled function for debug purposes later on:
		- AutoWatchQuestsWithProgress, RQE:DetermineCurrentStepIndex, RQE.PrintQuestLineInfo

	RQEFrame.lua
		Functions removed no longer used:
		- RQE:UpdateQuestDescription, RQE:GetCurrentObjectiveIndex

	RQEMinimap.lua
		- Modified tooltip for minimap and LDB buttons
		- Renamed minimap button
		- Created new function RQE:UpdateMinimapButtonPosition to update location on minimap and to also snap button to minimap
		- Transferred dynamic anchoring for menu system to minimap button that already existed in the LDB button
		- Moved section #8 'drag n drop' to section #6 'event handler'


11.0.2.22 (2024-08-18)

	Config.lua
		- Updates to Config Frame window
		- Fixed issue where config setting names were being truncated

	RQEMinimap.lua
		- Update to LDB & Minimap dropdown
		- Switched coding to Toggle Config Window instead of Creating (as this was previously resulting in duplication of window)
		- Commented out section in the dropdown for RQE:ShowMoreOptionsMenu as these options, to trigger settings opening for subcategories are not yet functional


11.0.2.21 (2024-08-17)

	RQEFrame.lua
		- API updates to change IsAddOnLoaded to C_AddOns.IsAddOnLoaded within RQE:CreateStepsText function

	RQEMinimap.lua
		- Update to LDB & Minimap buttons to reflect Shift-Right-Click option to toggle settings directly
		- Added 'Config Window' to More Options in LDB menu


11.0.2.2 (2024-08-17)

	Config.lua
		- Experimental: Update to OpenFrameSettings() function to include changes allegedly made with 11.0 API to open subcategories

	Core.lua
		- API updates to change IsAddOnLoaded to C_AddOns.IsAddOnLoaded

	EventManager.lua
		- Better DB check in PLAYER_LOGIN event

	QuestingModule.lua
		- API updates to change IsAddOnLoaded to C_AddOns.IsAddOnLoaded

	RQE.toc
		- Included 110005 in the accepted Game versions


	RQEMinimap.lua
		- Fix to LDBdatabroker as buttons weren't clicking before
		- Fix to Minimap Button as buttons weren't clicking before

11.0.2.1 (2024-08-14)

	Initial Release
