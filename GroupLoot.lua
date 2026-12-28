local _, RTC = ...
local owned, hooked, closeAt
local handles, encounters = {}, {}

local function reset()
    owned, closeAt = nil, nil
    handles, encounters = {}, {}
end

local function history()
    return GroupLootHistoryFrame or LootHistoryFrame
end

function RTC.LootHistoryStatus()
    if not history() then return "Unavailable" end
    local mode = GroupLootHistoryFrame and "GroupLootHistoryFrame" or "LootHistoryFrame"
    if closeAt then return mode .. " (closing soon)" end
    if owned then return mode .. " (auto-opened)" end
    return mode
end

function RTC.LootHistoryShow()
    local frame = history()
    if not frame then
        print(RTC.MSGPREFIX .. "Group loot history is unavailable on this client.")
        return
    end
    reset()
    if frame:IsShown() then frame:Hide() else frame:Show() end
end

function RTC.LootHistoryClear()
    local frame = history()
    reset()
    if frame then frame:Hide() end
    print(RTC.MSGPREFIX .. "Group loot history is managed by WoW. No records were deleted.")
end

local function autoOpen()
    if not RTC.DB or not RTC.DB.AutoLootRolls then return end
    local frame = history()
    if not frame then return end
    if not frame:IsShown() then
        reset()
        if hooked ~= frame then
            frame:HookScript("OnHide", reset)
            hooked = frame
        end
        owned = frame
        frame:Show()
    end
    return owned == frame
end

local function restricted(value)
    return issecretvalue and issecretvalue(value)
end

local function schedule()
    if not owned or next(handles) then return end
    for _, pending in pairs(encounters) do
        if pending then return end
    end
    if RTC.DB.AutoCloseLootRolls and not closeAt then
        closeAt = GetTime() + (tonumber(RTC.DB.AutoCloseDelay) or 5)
    end
end

local function startRoll(_, _, handle)
    if not autoOpen() then return end
    closeAt = nil
    -- Several drops can share a loot handle. Some rolls have no handle.
    if not restricted(handle) and handle ~= nil then handles[handle] = true end
end

local function complete(handle)
    if restricted(handle) or not handles[handle] then return end
    handles[handle] = nil
    schedule()
end

local function updateEncounter(id)
    if restricted(id) or encounters[id] == nil then return end
    local drops = C_LootHistory.GetSortedDropsForEncounter(id)
    if not drops or #drops == 0 then return end
    for _, drop in ipairs(drops) do
        if restricted(drop.winner) or restricted(drop.allPassed)
            or not (drop.winner or drop.allPassed) then
            encounters[id], closeAt = true, nil
            return
        end
    end
    -- Keep watching through the delay in case another drop joins this encounter.
    encounters[id] = false
    schedule()
end

local function beginEncounter(id)
    if restricted(id) or id == nil or not autoOpen() then return end
    -- Blizzard selects the encounter itself. Roll IDs are not encounter IDs.
    closeAt = nil
    encounters[id] = true
    updateEncounter(id)
end

function RTC.UpdateLootHistoryTimer()
    if not closeAt or GetTime() < closeAt then return end
    local frame = owned
    reset()
    if frame and RTC.DB.AutoCloseLootRolls and frame:IsShown() then frame:Hide() end
end

function RTC.RegisterLootHistory()
    RTC.Tool.RegisterEvent("START_LOOT_ROLL", startRoll)
    RTC.Tool.RegisterEvent("LOOT_ROLLS_COMPLETE", complete)
    if C_LootHistory and C_LootHistory.GetSortedDropsForEncounter then
        RTC.Tool.RegisterEvent("LOOT_HISTORY_GO_TO_ENCOUNTER", beginEncounter)
        RTC.Tool.RegisterEvent("LOOT_HISTORY_UPDATE_ENCOUNTER", updateEncounter)
        RTC.Tool.RegisterEvent("LOOT_HISTORY_CLEAR_HISTORY", reset)
    end
end
