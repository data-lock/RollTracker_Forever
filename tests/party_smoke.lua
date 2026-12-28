-- Exercise the registered event handlers through selection and export.
-- No WoW client, network or real player data is used.
local events, messages = {}, {}
RTC.Tool.RegisterEvent = function(event, handler) events[event] = handler end
RollTrackerForeverMainWindow = {SetBackdrop=function() end, SetResizeBounds=function() end}
RTC.OnLoad()
function IsInGroup() return true end
function IsInRaid() return false end
function IsInInstance() return true, "party" end
function GetNumGroupMembers() return 3 end
function GetUnitName(id) return ({player="Ada",party1="Bob",party2="Cal"})[id] end
function UnitClass() return "Mage", "MAGE" end
function tContains(t, value)
    for _, v in ipairs(t) do if v == value then return true end end
    return false
end
C_ChatInfo = {SendChatMessage=function(text, channel)
    assert(channel == "PARTY")
    table.insert(messages, text)
end}
RTC.DB = {NotfiyInparty=true, IgnoreDouble=false, AnnounceIgnoreDouble=true,
    ColorScroll={}, LootTracker={Enable=true, TrackGroup=true, Rarity={[3]=true},
    ItemType={}, NbLoots=100, CSVexport="%name%;%class%;%iid%;%icount%;%itypetxt%"}}
RTC.L = {MsgAnnounce="%s won with %d", MsgForcedAnnounce="No rolls"}
RTC.rollArray, RTC.rollNames, RTC.PassTags = {}, {}, {pass=true}
RTC.PatternRoll = RTC.Tool.CreatePattern("%s rolls %d (%d-%d)")
RTC.ShowWindow = function() end
RTC.UpdateRollList = function() end
RTC.CurrentItem = "Boots"
RTC.DB.ClearOnStart = true
events.CHAT_MSG_PARTY(RTC.MSGPREFIX_START .. "roll or pass", "Ada-Realm")
assert(RTC.CurrentItem == "Boots" and #RTC.rollArray == 0)
events.CHAT_MSG_SYSTEM("Ada rolls 74 (1-100)")
events.CHAT_MSG_SYSTEM("Bob rolls 83 (1-100)")
events.CHAT_MSG_SYSTEM("Ada rolls 99 (1-100)")
events.CHAT_MSG_PARTY("pass", "Cal-Realm")
assert(#RTC.rollArray == 4 and RTC.rollNames.Ada == 2 and RTC.rollArray[4].Roll == 0)
RTC.ClearRolls()
assert(#RTC.rollArray == 0)
RTC.UndoRolls()
RTC.RollAnnounce()
assert(#messages == 1 and messages[1] == "RTC: Bob won with 83")

RTC.PatternLoot = RTC.Tool.CreatePattern("%s receives loot: %s.", true)
RTC.PatternLootOwn = RTC.Tool.CreatePattern("You receive loot: %s.", true)
RollTrackerForeverLoot, RTC.CSV_Transfer_Table = {}, {}
date, time = os.date, os.time
Item = {CreateFromItemLink=function(self) return self end,
    IsItemEmpty=function() return false end,
    ContinueOnItemLoad=function(_, callback) callback() end}
function C_Item.GetItemInfo(link)
    return "Boots", link, 3, 60, nil, nil, nil, nil, nil, 1, 25, 4
end
local preview, exported
RollTrackerForeverCSVFrame_MessageFrame = {AddMessage=function(_, text) preview = text end}
RTC.LootList_AddItem = function() end
RTC.UpdateLootList = function() end
RTC.Tool.CopyPast = function(text) exported = text end
events.CHAT_MSG_LOOT("Bob receives loot: |cff0070dd|Hitem:123:0|h[Boots]|h|rx2.")
RTC.BtnExport()
assert(preview == "Bob;MAGE;123;2;Armor", tostring(preview))
assert(exported == preview .. "\n" and #messages == 1)

RTC.L.MsgNotRolled, RTC.L.pass = "Roll or say %s", "pass"
RTC.NotRolled()
assert(#messages == 1)
RTC.rollNames.Cal = nil
RTC.NotRolled()
assert(#messages == 3 and messages[3] == "Cal")
