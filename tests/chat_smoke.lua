local events, output = {}, {}
RTC.Tool.RegisterEvent = function(event, handler) events[event] = handler end
RollTrackerForeverMainWindow = {SetBackdrop=function() end, SetResizeBounds=function() end}
RTC.OnLoad()
RTC.PatternRoll = RTC.Tool.CreatePattern("%s rolls %d (%d-%d)")
RTC.PassTags = {pass=true}
RTC.DB = {LootTracker={Enable=false}, NeedAndGreed=false, IgnoreDouble=true}
RTC.rollArray, RollTrackerForeverLoot = {}, {}
local secret = {}
function issecretvalue(v) return v == secret end
function tContains(t, value)
    for _, v in ipairs(t) do if v == value then return true end end
    return false
end
local received = {}
RTC.AddRoll = function(...) table.insert(received, table.concat({...}, "/")) end
events.CHAT_MSG_SYSTEM(secret)
events.CHAT_MSG_LOOT(secret)
events.CHAT_MSG_PARTY(secret, "Ada")
events.CHAT_MSG_RAID("pass", secret)
assert(#received == 0)
events.CHAT_MSG_SYSTEM("Ada rolls 81 (1-100)")
events.CHAT_MSG_PARTY("pass", "Bob-Realm")
assert(received[1] == "Ada/81/1/100" and received[2] == "Bob/0/1/100")
function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
function GetLocale() return "enUS" end
function print(text) table.insert(output, text) end
RTC.PrintVersion()
assert(output[1]:find("71619") and output[1]:find("16001"))
local report = RTC.DiagnosticsText()
assert(report:find("skipped since reload  4"))
assert(report:find("Ignore duplicates  On"))
function IsInGroup() return true end
function IsInRaid() return false end
local sent
C_ChatInfo = {SendChatMessage=function(text, channel) sent = channel .. text end}
RTC.AddChat("test")
assert(sent == "PARTYtest")
function IsInRaid() return true end
C_ChatInfo, SendChatMessage = nil, C_ChatInfo.SendChatMessage
RTC.AddChat("test")
assert(sent == "RAIDtest")
