# RollTracker Forever

A community fork of RollTracker Classic 2.21 for WoW Forever 1.60.1 (16001). [Version 0.3.0](releases/v0.3.0.md) introduces the new Rolls view. Full in-game testing is pending.

See the [development roadmap](ROADMAP.md) for milestones and [contributing guide](CONTRIBUTING.md) for branches and checks.

Install the RollTracker_Forever folder under _forever_/Interface/AddOns. Disable RollTracker Classic because the two share commands and some frame names. Restart WoW after first installation.

## Rolls

Open `/rtf` and drag a bag item onto the card. Alternatively, click the card and Shift-click an item or paste a full in-game item link. Escape cancels editing. Remove clears only the pending selection.

1. Click **Start Roll** to move the previous results to Undo and announce the item and rules. **Open Roll** starts an empty round without an item. You can also use `/rtf start [item link]`.
2. Select a duration from 5, 10, 15, 20, 30, 45 or 60 seconds. This updates the countdown setting. Use **Countdown** to start the timer. **Stop** cancels it without announcing a result. Right-clicking Announce or using `/rtf cd 10` also starts a timer.
3. When the timer ends, RollTracker announces the result. Selecting another item does not affect the current round. Start it after the timer ends or remove the selection to use Countdown on the existing round.

Gold rows show the current winner or tied leaders under your announcement rules. Duplicate and invalid rolls that were recorded but excluded appear below eligible rolls. The footer counts distinct players. Hover there for the waiting list by class. A question mark indicates an incomplete roster.

Compact reduces row height and hides guild ranks. Use `/rtf config` for window scale and background opacity. Clear stops the countdown. Undo restores the previous rolls and item without restarting the timer.

**Announce** shares the result with your group or displays it locally when solo. **Remind** lists players who have not rolled or passed in group chat. It is hidden when solo. **Clear** resets the round and changes to **Undo**. The first load of this build disables closing on Clear, closing on Announce and clearing on Announce. You can opt back in under Settings.

## Group loot history

Use the Loot Rolls button, type `/rtf lootrolls`, or Shift-click the minimap icon to toggle Blizzard's group loot window. In Settings, enable automatic opening and choose whether to close it after the last result. A window you opened yourself stays open.

On Forever, `/rtf clear lootrolls` dismisses this window. Blizzard retains the encounter history. The separate `/rtf clear loot` command clears the addon's own loot list.

## Player notes

Click a name in Rolls, the waiting list or Loot to edit a private note for that realm. Save or press Enter to keep it. Cancel or Escape discards edits. Delete removes the saved note immediately. A scroll icon marks players with notes. Hover over the name to read one.

## Diagnostics

- `/rtf version` prints the addon version, client build, interface and locale.
- `/rtf diag` or `/rtf diagnostics` opens a movable window with roll and loot counts, active settings and how many restricted chat events the addon skipped since reload. The count includes non-roll messages. Click **Refresh** to update the snapshot or **Select All** followed by Ctrl+C to copy it. Escape closes the window. Output stays local and omits player names and chat contents.

## Smoke test

1. Enable the addon and check for the loaded message.
2. Open /rtf (also /rtc), run /roll and compare the displayed player and result with chat.
3. Run /rtf clear rolls and confirm the list clears.
4. Open /rtf config, change a setting, close Settings and /reload to check persistence.
5. Test group rolls, loot tracking and CSV export in a party. Check the Loot Rolls button and Shift-click shortcut. Verify the close delay after multiple drops, then repeat with the window already open.
6. With a party member, clear the list and have everyone type pass. Announce in both normal and Need/Greed modes. Expect “No rolls” in each round. Repeat with one real roll and confirm that player wins.

Settings and loot use RollTrackerForeverDB and RollTrackerForeverLoot. Classic data is left untouched. The original readme files describe the upstream release.

## Source and notices

The upstream-2.21 tag preserves the [original archive](https://www.curseforge.com/wow/addons/rolltracker-classic/files/2901638) by GPI / Erytheia-Razorfen, based on RollTracker Lite by Jerry Chong. Compare with git diff upstream-2.21 HEAD.

[CurseForge lists MIT](https://www.curseforge.com/wow/addons/rolltracker-classic/license) with placeholder copyright fields. The archive includes Jerry Chong's BSD-style LICENSE.txt. Both notices are retained. The listing does not identify which files each covers.
