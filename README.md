# Rhodan's Quest Explorer (RQE)

Rhodan's Quest Explorer is a World of Warcraft add-on. It pairs a **Quest Tracker** for the quests you're watching with a **Quest Helper** for the one you're working on. Choose a quest to see its objectives, where to go, and any instructions RQE has for the current step.

[Download on CurseForge](https://www.curseforge.com/wow/addons/rqe-rhodans-quest-explorer) · [Wiki / player guide](https://github.com/rhodan412/RQE/wiki) · [Watch the overview](https://www.youtube.com/watch?v=JKvJi32zfag) · [Report an issue](https://github.com/rhodan412/RQE/issues)

[![Olemba Seed Oil at 29 and 30 seeds, with the Olemba Cone, Rakoria and three Tracker guidance labels](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Questing-at-a-Glance.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Questing-at-a-Glance.png)

*One seed left? The Object Viewer shows what to look for. Once you have all 30, the Quest Helper points you to Rakoria for the turn-in.*

**RQE 12.1.7.0 preview** · Earlier versions may lack the guidance labels, personal notes, return button, or shopping list.

## What RQE helps you do

- **Follow a quest.** See the next objective, directions and available waypoints. Scroll through a long step or switch steps manually.
- **Pick up where you left off.** Hover over **Return to Previous Quest** in the Quest Helper header to check the quest name and ID. Click the curved arrow to return if that quest is still available.
- **Choose what to track.** Search your quest log, select a campaign, or keep the Tracker up to date as you change zones.
- **Save a reminder.** Attach a personal note to a quest and read it on any of your characters.
- **Plan a supply run.** Check what you're missing for a step, a quest, or all tracked quests. You can send selected shortages to Auctionator.
- **Follow live scenarios on Retail.** See Torghast, Delve, and timed-event stages inside the Quest Tracker, with Blizzard's progress displays and hover details.
- **Watch recipes and achievements.** See tracked profession recipes with their required materials and current counts, alongside achievement criteria and numeric progress.
- **Recognize NPCs and objects.** Hover over linked names to preview them. Click a 3D object link to inspect the model from another angle.
- **Use quest-aware controls.** Access helpful targeting and quest-item macros where a step provides them. RQE can update its macro button when a needed quest item becomes available.
- **Choose your layout.** Move, resize, or lock the main frames. Reorder and collapse Tracker sections, or adjust fonts, colors, previews, and themes.
- **Find a group.** Use the quest interface to find groups for eligible quests.

## Get started

1. [Install RQE from CurseForge](https://www.curseforge.com/wow/addons/rqe-rhodans-quest-explorer) for your WoW client and enable the addon.
2. Supertrack a quest in WoW to focus it in the Quest Helper. To look up a quest outside your log, use the Helper's magnifying glass.
3. Type `/rqe` in chat to see the available commands. Use `/rqe config` for settings or `/rqe toggle` to show or hide the Quest Helper.

RQE has addon builds for Retail, Classic Era/Season of Discovery, Classic Forever, and TBC Anniversary. Guided step coverage varies by quest.

## See it in action

| Quest guidance | Quest search and reference links |
| --- | --- |
| [![Watch the RQE overview](https://github.com/user-attachments/assets/646aaa29-921c-432a-9371-23b054c0669f)](https://www.youtube.com/watch?v=JKvJi32zfag) | [![Watch RQE search Wowhead and Warcraft Wiki](https://github.com/user-attachments/assets/94117e37-7fbf-4d2d-996d-99f303f3ea0e)](https://www.youtube.com/watch?v=0jAIiBSai3I) |

## Questing with RQE

### Read the current step

Hover over a quest's name or ID for objectives, rewards, and help with the current step. For a long instruction, drag the blue scroll bar inside the step panel. The [guidance label](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#guidance-coverage) tells you what to expect. **Guided** means RQE has instructions or a destination. **Live** means Blizzard supplies directions for the active quest. **Partial** means RQE lists the quest but has no directions to show right now.

| Quest context and guided steps | Guidance coverage |
| --- | --- |
| [![The Voidspire rewards and two views of the scrollable Gasping Plea step](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Context-and-Guided-Steps.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Context-and-Guided-Steps.png) | [![Live, Guided and Partial above three sets of Tracker objectives](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Guidance-Coverage.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Guidance-Coverage.png) |

### Find a quest or its giver

Use **Search** in the Tracker to find quests in your log and **Restore** to return to your previous list. The [filter menu](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#quest-tracker-filters) lets you choose quests once or keep a category up to date automatically. Right-click a quest to copy a Wowhead link or a Warcraft Wiki search address.

| Tracker search and reference links | Compact tracking filters |
| --- | --- |
| [![Searching for Booterang in the Tracker, copying a Wowhead link and opening filters](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Find-Quests-and-References.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Find-Quests-and-References.png) | [![Quest counts, automatic tracking, campaign choices and more filters](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Track-Quests-from-Compact-Filters.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Track-Quests-from-Compact-Filters.png) |

The **Quest Helper** can also [look up a quest outside your log](https://github.com/rhodan412/RQE/wiki/Getting-Started#find-a-quest-giver). Search RQE's database by ID, title, description, or objective. If you're eligible and the quest has pickup details, preview the giver and use the Magic Button to target them nearby. Optional TomTom integration adds the arrow. You still need to accept the quest in the game.

<details>
<summary>See the search for A Bulwark Remade and the route to Alonsus Faol</summary>

[![Quest 86833 in the Search Frame, then the pickup step with Alonsus Faol, the Magic Button and TomTom arrow](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Look-Up-a-Quest-Beyond-Your-Log-Two-Panels.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Look-Up-a-Quest-Beyond-Your-Log-Two-Panels.png)

</details>

### Check progress and save a reminder

In *It's Called Silvermoon*, the quest asks for 10 Brilliant Silver Ore. With 3 collected, **What am I missing?** shows **7 left**, and the step tells you to collect 7. To leave yourself a tip, right-click the quest ID or name, choose **Create Personal Note**, then **Save**. Hover over the quest again to read the note on any character.

| What am I missing? | Personal quest notes |
| --- | --- |
| [![The tooltip and current step agree that 7 Brilliant Silver Ore remain](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-What-Am-I-Missing.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-What-Am-I-Missing.png) | [![Creating a Gasping Plea reminder and reading it in the quest tooltip](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Personal-Quest-Notes.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Personal-Quest-Notes.png) |

### Make a shopping list

Click the **bag** in the Quest Helper or choose **Quest Shopping List** from a quest's right-click menu. Compare **Have**, **Need**, and **Missing** for **This quest**, **Current step**, or **Tracked quests**. With Auctionator installed, [send selected items to a temporary search](https://github.com/rhodan412/RQE/wiki/Quest-Shopping-List#search-with-auctionator) at the Auction House for just the missing amounts. You choose what to buy.

<details>
<summary>Compare all three lists and see the temporary Auctionator search</summary>

[![All three Quest Shopping List views, with 16 Argentleaf and 7 Brilliant Silver Ore missing across two quests](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Shopping-List.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Quest-Shopping-List.png)

[![Auctionator Shopping results for 16 Argentleaf and 7 Brilliant Silver Ore in RQE (temporary)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Auctionator-Integration.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Auctionator-Integration.png)

</details>

### Inspect a quest target

Hover over a linked NPC or click a supported 3D object link. Drag the model to reposition it, **Shift-drag** to rotate, and use the mouse wheel to zoom. The center arrow restores the front view and keeps your zoom and position. See [NPC and object previews](https://github.com/rhodan412/RQE/wiki/NPC-and-Object-Previews) for the controls.

| Interactive NPC Viewer | Interactive 3D Object Viewer |
| --- | --- |
| [![Peculiar Fish in its initial, rotated and close-up views](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Interactive-NPC-Viewer.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Interactive-NPC-Viewer.png) | [![Olemba Cones in the original view, from above and zoomed in](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Interactive-3D-Object-Viewer.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Interactive-3D-Object-Viewer.png) |

## More examples

### Live scenario stages

On Retail, RQE keeps Blizzard's live stage displays in the Quest Tracker's **Scenario** section. With Azure & Gold enabled, Torghast, timed events such as Superbloom, and Delves each have their own stage artwork. Floor information, countdowns, tier, objectives, currencies, and weighted progress remain live and readable. This panel combines screenshots from three separate activities.

[![Azure and Gold scenario artwork for Torghast, Superbloom, and Delves](https://github.com/user-attachments/assets/dc222588-1155-43be-92fd-ccd6ebb4c2c4)](https://github.com/user-attachments/assets/dc222588-1155-43be-92fd-ccd6ebb4c2c4)

Hover stage icons and Torghast powers for Blizzard's details; the **Anima Powers** control opens a power list. Mythic+ runs can also show the countdown, keystone, affixes, and death penalty. For smoother transitions into and out of scenarios, leave **Mythic/Scenario Mode** unchecked and use RQE's Scenario section. See the [scenario tracker guide](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#live-scenario-stages) for the tracker choice.

### Dungeon cards by difficulty

With Azure & Gold, **Follower**, **Normal**, and **Heroic** dungeons have distinct name-card backgrounds and difficulty badges. **Mythic 0** and **Mythic+** both keep the simpler Blizzard background, without an added difficulty badge, so the name, timer, and run icons stay clear. The Mythic 0 example below illustrates that shared background; it is not a Mythic+ screenshot.

[![Follower, Normal, Heroic, and Mythic 0 dungeon cards in RQE](https://github.com/user-attachments/assets/fdbad68e-5a98-448f-8dcc-776951eb2245)](https://github.com/user-attachments/assets/fdbad68e-5a98-448f-8dcc-776951eb2245)

Hover a Follower, Normal, or Heroic difficulty badge for its difficulty and player-count tooltip. Follower identifies the mode as **Follower Dungeon**; Normal and Heroic use Blizzard-style details. See the [dungeon card guide](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#dungeon-cards-by-difficulty) for more context and the [card-style gallery](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#azure--gold-card-style-gallery) for every Azure & Gold activity style.

<details>
<summary>See the three dungeon difficulty tooltips</summary>

[![Follower, Normal, and Heroic dungeon difficulty badge hover tooltips](https://github.com/user-attachments/assets/8f969fe9-807e-4741-acde-6b7698c7ff09)](https://github.com/user-attachments/assets/8f969fe9-807e-4741-acde-6b7698c7ff09)

</details>

### Arrange the Quest Tracker

Open **Frame Settings → Tracker Section Order** in AddOn Settings or the Config Window. Move Scenario, Campaign/Meta, Normal Quests, World Quests, Bonus Objectives, Task Quests, Profession, and Achievements with **Up** and **Down**. Changes appear immediately and are saved with the active profile; **Restore default order** returns to the original arrangement.

Click a section-header chevron to collapse or expand that section independently (except Scenario). The remaining sections close the gap, and each section remembers its state in the active profile. The Quest Tracker header has a separate control to minimize the entire frame.

| Set your section order | Fold the sections you do not need |
| --- | --- |
| [![Tracker Section Order controls in Frame Settings](https://github.com/user-attachments/assets/de5a23fb-22de-49dd-b6a5-9f78a87f2543)](https://github.com/user-attachments/assets/de5a23fb-22de-49dd-b6a5-9f78a87f2543) | [![Quest Tracker sections collapsed and selectively expanded](https://github.com/user-attachments/assets/be383715-4699-49bf-960c-d6991f1d4e9b)](https://github.com/user-attachments/assets/be383715-4699-49bf-960c-d6991f1d4e9b) |

See the [Tracker section order settings](https://github.com/rhodan412/RQE/wiki/Settings-and-Controls#tracker-section-order) and [collapse guide](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker#collapse-tracker-sections) for details.

### Profession recipes and achievements

By default, the Quest Tracker places tracked recipes in a **Profession** section above **Achievements**. It lists each recipe's materials and the amount you own; counts turn green when you have enough to craft one. A tracked recipe keeps the Tracker available even when you have no quests or achievements watched.

Achievement entries show each criterion, including numeric progress and the objective text. Achievements without a usable criterion show their description instead. Completed criteria appear in green.

[![RQE tracked recipes: material counts and item tooltips in the Profession section](https://github.com/user-attachments/assets/e99fd348-0326-4666-b909-8fdf0a03423f)](https://github.com/user-attachments/assets/e99fd348-0326-4666-b909-8fdf0a03423f)

[![RQE tracked achievements: completed criteria, numeric progress, and description fallback](https://github.com/user-attachments/assets/a37d24bc-d66c-45e6-916d-7b358d0f9199)](https://github.com/user-attachments/assets/a37d24bc-d66c-45e6-916d-7b358d0f9199)

Hover a recipe or ingredient for details, and click it to open the profession recipe or inspect an unlearned recipe. Hover an achievement for its category, icon, and criteria summary; click its title to open it. **Shift+left-click** a recipe, ingredient, or achievement title to stop tracking that entry. The [Quest Helper and Tracker guide](https://github.com/rhodan412/RQE/wiki/Quest-Helper-and-Tracker) has more examples.

### Interactive guidance

Click a panel to view it at full size. The [player guide](https://github.com/rhodan412/RQE/wiki) explains the controls in detail.

| Interactive quest-step links | Quest-aware actions |
| --- | --- |
| [![Item and spell tooltips in RQE steps](https://github.com/user-attachments/assets/5892a54b-3f6e-475e-8088-737b34e58be6)](https://github.com/user-attachments/assets/5892a54b-3f6e-475e-8088-737b34e58be6) | [![RQE action button and quest macro](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/quest-aware-actions.png)](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/quest-aware-actions.png) |

### More quest tools in action

Use the group control to find a party for an eligible world quest. In a dungeon, follow the boss objectives in the Tracker.

| Find a group for a world quest | Dungeon objectives in play |
| --- | --- |
| [![RQE group control and matching Premade Group listings for a world quest](https://github.com/user-attachments/assets/780e8ed6-11df-48c3-af64-78d7483f0ad3)](https://github.com/user-attachments/assets/780e8ed6-11df-48c3-af64-78d7483f0ad3) | [![RQE tracking live Windrunner Spire dungeon boss objectives](https://github.com/user-attachments/assets/cec1a32b-bb63-47e2-8167-b7845d257bc4)](https://github.com/user-attachments/assets/cec1a32b-bb63-47e2-8167-b7845d257bc4) |

<details>
<summary>See frame settings, fonts, and profiles</summary>

![RQE frame, font, and profile settings](https://github.com/user-attachments/assets/c581fe08-874f-4eae-8009-19be32341c67)

</details>


### Azure & Gold interface

The optional Azure & Gold theme gives RQE's frames, sections, and controls a consistent look. Switch between Basic and Azure & Gold in **Themes**, and choose separate card artwork for each supported activity. See [Themes and card styles](https://github.com/rhodan412/RQE/wiki/Settings-and-Controls#themes-and-card-styles) for the controls and defaults.

[![RQE Basic and Azure & Gold theme comparison](https://github.com/user-attachments/assets/9ba5b5eb-ee3e-4dfa-ae27-bb54fac7b7bb)](https://github.com/user-attachments/assets/9ba5b5eb-ee3e-4dfa-ae27-bb54fac7b7bb)

### A quest item when time matters

In *The Ghostfish*, the caught item must be used quickly. This example shows RQE updating its quest macro button when the item becomes available.

![RQE updating its macro button for The Ghostfish](https://github.com/user-attachments/assets/5f635ddb-a233-493f-b86b-0ff0676a87ab)

<details>
<summary>More screenshots and feature examples</summary>

- [Step-by-step quest guidance](https://github.com/user-attachments/assets/9e549a8a-6529-44dc-84e8-12b3135e13c2)
- [Tracked quests and waypoints](https://github.com/user-attachments/assets/13f32e34-e4ea-48d8-848c-681059b0180c)
- [Switching between Blizzard's tracker and RQE's tracker](https://github.com/user-attachments/assets/6cd710e2-54c2-4452-a5ae-904b244751b6)
- [Additional quest tooltips](https://github.com/user-attachments/assets/d0ce9e53-3db8-42a6-a7f6-4ffc71ce5968)
- [Quest search filters](https://raw.githubusercontent.com/rhodan412/RQE/main/.github/images/12.1.7.0/RQE-Track-Quests-from-Compact-Filters.png)
- [Mythic/Scenario Mode](https://github.com/user-attachments/assets/bcb934dd-d354-407d-882d-a3943d0894cb)
- [Spell and item cooldowns on the macro button](https://github.com/user-attachments/assets/7faca85a-6175-4422-b279-e5779c15f890)
- [Extra Action Button support](https://github.com/user-attachments/assets/93a13e45-9a17-435f-b9c1-e578705f1638)

</details>

## Compatibility and feedback

When RQE and World Quest Tracker are enabled together, some quests may appear as both world quests and regular quests. This has not been reproduced with either addon running alone; there is no confirmed workaround yet.

If you run into a problem or have a feature request, [open a GitHub issue](https://github.com/rhodan412/RQE/issues). Issues are easier for the author to track than CurseForge comments.
