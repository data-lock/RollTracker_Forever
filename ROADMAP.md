# RollTracker Forever roadmap

Help one raid leader distribute loot from a single window. Raiders should only need ordinary chat and /roll. Prioritize a loot queue, clear winner explanations and recoverable raid history. Versions below are planning targets.

## 0.2.0 · Stabilize Forever support

- [x] Simulate party messages through roll selection, undo, winner announcement and loot CSV export.

- [x] Import Classic 2.21 and isolate Forever settings and loot.
- [x] Patch item classes, tabs, tooltip restrictions, XML anchors, scrolling and resizing through 0.1.6.
- [ ] Run the [smoke test](README.md#smoke-test) on Forever. Check each tab, resize edge, scroll wheel, player tooltip and note editor. Record the client build and failures.
- [ ] Verify rolls, passes, duplicate handling, undo, winner announcements and CSV in a group with only the leader running the addon.
- [x] Add version and diagnostic commands, guard restricted chat and test all-pass rounds in both roll modes.
- [x] Replace the legacy note editor, group loot controls and color picker. Remove unused chat helpers and guard restricted rosters and uncached loot.
- [ ] Verify notes, group loot, color and opacity changes, item clicks and guild ranks in the live client.

## 0.3.0 · One-window interface

- [x] Add drag-and-drop, focused Shift-click, item link paste, round start and countdown controls.
- [ ] Verify bag drops, linked items, group announcements and timer controls in-game.
- [x] Add the Rolls item header, timer, standings, response counts and action buttons.
- [x] Show class colors, icons, item tooltips, highlighted leaders and reasons for excluded rolls.
- [x] Save position, scale, background opacity and compact mode.
- [ ] Verify the new view in Blizzard and ElvUI layouts, including a 40-player raid.
- [ ] Add Queue, History and Raid views as their data becomes available.

## 0.4.0 · Roll decisions

- [ ] Separate parsing from winner selection. Test duplicate, out-of-group, invalid-range and late rolls. Keep rejected rolls visible.
- [ ] Add configurable countdowns, optional late-roll extensions, pass tracking and reminders.
- [ ] Handle ties with a reroll restricted to tied players. Award multiple copies to distinct eligible winners.
- [ ] Add Explain Winner with a preview before posting to group chat.

## 0.5.0 · Rules and presets

- [ ] Save Free Roll, main spec over off spec, +1, raid roll and custom presets. Support configurable ranges and transmog.
- [ ] Announce rules and freeze them at roll start. Update win counts on award and reverse them on undo.
- [ ] Test that an 87 with zero prior wins beats a 96 with one win under MS +1, and loses under Free Roll.

## 0.6.0 · Loot queue

- [ ] Add items by shift-click or drag. Reorder, skip, revisit or mark for disenchant.
- [ ] Award and advance with optional auto-start. Separate awards from delivery.
- [ ] Recover after reload or disconnect. Test five drops including two identical items without double-counting awards.

## 0.7.0 · Raid sessions

- [ ] Store roster, timestamps, boss when available, rolls, passes, rules, decisions and corrections per item.
- [ ] Search player and item history, compare sessions and export CSV or Discord-friendly summaries.
- [ ] Verify that reopening a completed roll preserves the original decision and its explanation.

## 0.8.0 · Reserves and delivery

- [ ] Preview SoftRes imports, flag unmatched names and support SR and SR +1.
- [ ] Verify what trade data Forever exposes. Allow manual delivery confirmation when unavailable.

## 0.9.0 · Release testing

- [ ] Test 40-player workloads, localization, saved-data upgrades, restricted values and optional addon compatibility.
- [ ] Validate a clean install from the release ZIP and document known limitations.

## 1.0.0 · Publication

- [ ] Confirm ownership or pick a distinct name before publishing. [RollTracker Forever](https://www.curseforge.com/wow/addons/rolltracker-forever) is already listed.
- [ ] Review license notices, screenshots, changelog, supported builds and release package. Publish when ready.

## Later ideas

- [ ] Assistant synchronization, leader handover and optional loot council voting.
- [ ] Opt-in roll statistics, natural 100 and 1 effects, and end-of-raid highlights. Keep automatic chat output off by default.
