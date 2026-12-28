local events, drops, now = {}, {}, 0
function GetTime() return now end
local function advance(seconds)
    now = now + seconds
    RTC.UpdateLootHistoryTimer()
end
RTC.DB = {AutoLootRolls=true, AutoCloseLootRolls=true, AutoCloseDelay="5"}
RTC.Tool.RegisterEvent = function(event, fn) events[event] = fn end
C_LootHistory = {GetSortedDropsForEncounter=function(id) return drops[id] end}
local frame = {shown=false}
GroupLootHistoryFrame = frame
function frame:IsShown() return self.shown end
function frame:Show() self.shown = true end
function frame:Hide()
    self.shown = false
    if self.onHide then self.onHide() end
end
function frame:HookScript(key, fn)
    assert(key == "OnHide" and not self.onHide)
    self.onHide = fn
end
RTC.RegisterLootHistory()
local start, complete = events.START_LOOT_ROLL, events.LOOT_ROLLS_COMPLETE
local begin, update = events.LOOT_HISTORY_GO_TO_ENCOUNTER, events.LOOT_HISTORY_UPDATE_ENCOUNTER

-- A manually opened window belongs to the player.
RTC.LootHistoryShow()
start(1, 1000, 7)
complete(7)
advance(6)
assert(frame.shown)
RTC.LootHistoryShow()
assert(not frame.shown)

-- Duplicate handles must not keep the window open. Other handles must.
start(2, 1000, 7)
start(3, 1000, 7)
start(4, 1000, 8)
complete(7)
complete(7)
advance(6)
assert(frame.shown)
complete(8)
assert(RTC.LootHistoryStatus():find("closing soon"))
advance(4)
assert(frame.shown)
advance(1)
assert(not frame.shown)

-- No handle, multiple drops, and a late drop during the close delay.
start(5, 1000, nil)
drops[42] = {{winner={}}, {}}
begin(42)
advance(10)
assert(frame.shown)
drops[42][2].allPassed = true
update(42)
advance(3)
drops[42][3] = {}
update(42)
advance(5)
assert(frame.shown)
drops[42][3].winner = {}
update(42)
advance(5)
assert(not frame.shown)

-- Closing and reopening cancels an outstanding auto-close.
start(6, 1000, 9)
complete(9)
frame:Hide()
RTC.LootHistoryShow()
advance(6)
assert(frame.shown)
local message
function print(text) message = text end
RTC.LootHistoryClear()
assert(not frame.shown and message:find("No records") and #drops[42] == 3)
RTC.DB.AutoLootRolls = false
start(7, 1000, 10)
begin(42)
assert(not frame.shown)
RTC.DB.AutoLootRolls, RTC.DB.AutoCloseLootRolls = true, false
begin(42)
advance(10)
assert(frame.shown)
frame:Hide()
GroupLootHistoryFrame = nil
assert(RTC.LootHistoryStatus() == "Unavailable")
RTC.LootHistoryShow()
assert(message:find("unavailable"))
