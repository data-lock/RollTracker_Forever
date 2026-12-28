RTC.DB = {IgnoreDouble=true, RejectOutBounds=true, ColorChat={}}
RTC.L = {MsgCheat="Rejected %s", MsgAnnounce="%s %d", MsgAnnounceTie="Tie %s %d",
         TxtNeed="Need", TxtGreed="Greed"}
RTC.rollArray, RTC.rollNames = {}, {}
RTC.AllowInInstance = function() return true end
RTC.ShowWindow = function(tab) assert(tab == 1) end
RTC.UpdateRollList = function() end
RTC.StopCountdown = function() end
local announcement, warnings = nil, 0
RTC.AddChat = function(text) announcement = text end
DEFAULT_CHAT_FRAME = {AddMessage=function() warnings = warnings + 1 end}

RTC.AddRoll("Ada","81","1","100")
RTC.AddRoll("Ada","99","1","100")
RTC.AddRoll("Bob","100","99","100")
assert(#RTC.rollArray == 1 and warnings == 2 and RTC.rollNames.Bob == nil)
RTC.AddRoll("Bob","81","1","100")
RTC.RollAnnounce()
assert(announcement:find("Tie") and announcement:find("Ada") and announcement:find("Bob"))
RTC.ClearRolls()
assert(#RTC.rollArray == 0 and not next(RTC.rollNames))
RTC.UndoRolls()
assert(#RTC.rollArray == 2 and RTC.rollNames.Bob == 1)
RTC.ClearRolls()
RTC.DB.NeedAndGreed = true
RTC.AddRoll("Bob","50","1","50")
RTC.RollAnnounce()
assert(announcement == "RTC: Greed! Bob 50", announcement)
RTC.AddRoll("Ada","2","1","100")
RTC.RollAnnounce()
assert(announcement == "RTC: Need! Ada 2", announcement)

RTC.L.MsgForcedAnnounce = "No rolls"
for _, mode in ipairs({true, false}) do
    RTC.ClearRolls()
    RTC.DB.NeedAndGreed = mode
    RTC.AddRoll("Ada","0","1","100")
    RTC.AddRoll("Bob","0","1","100")
    RTC.RollAnnounce()
    assert(announcement == "RTC: No rolls", announcement)
    RTC.AddRoll("Cal","1","1","100")
    RTC.RollAnnounce()
    assert(announcement:find("Cal 1") and not announcement:find("Ada"))
end
