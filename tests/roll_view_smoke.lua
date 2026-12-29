local widget, rows, buttons = {}, {}, {}
function widget:SetScript(key, fn) self[key] = fn end
widget.HookScript = widget.SetScript
function widget:GetScrollChild() return self.child end
function widget:GetWidth() return 360 end
function widget:SetHeight(h) self.height=h end
function widget:SetText(text) self.text=text end
function widget:SetAtlas(atlas) self.atlas = atlas end
function widget:IsShown() return self.shown end
function widget:SetEnabled(value) self.enabled = value end
function widget:SetTexture(value) self.texture = value end
function widget:SetAutoFocus() end
ChatFrameUtil = {}
function hooksecurefunc() end
function widget:SetShown(shown) self.shown = shown end
function widget:SetValue(value) self.value=value end
function widget:Show() self.shown=true end
function widget:Hide() self.shown=false end
function widget:CreateFontString() return CreateFrame("Text") end
function widget:CreateTexture() return CreateFrame("Texture") end
for _, method in ipairs({"SetPoint","SetWidth","SetSize","SetAllPoints","ClearAllPoints",
    "SetJustifyH","SetWordWrap","SetClampedToScreen","SetBackdrop","SetBackdropColor",
    "SetBackdropBorderColor","SetColorTexture","SetHighlightTexture","SetStatusBarTexture",
    "SetMinMaxValues","SetStatusBarColor","EnableMouse","UpdateScrollChildRect"}) do
    widget[method] = function() end
end
local child
function CreateFrame(kind, _, parent)
    local obj = setmetatable({}, {__index=widget})
    if kind == "Button" then
        buttons[#buttons+1] = obj
        if parent == child then rows[#rows+1] = obj end
    elseif kind == "StatusBar" then
        timer = obj
    end
    return obj
end
RollTrackerForeverMainWindow = CreateFrame("Frame")
RollTrackerForeverFrame = CreateFrame("Frame")
RollTrackerForeverFrameStatusText = CreateFrame("Text")
RollTrackerForeverFrameRollScrollFrame = CreateFrame("ScrollFrame")
child = CreateFrame("Frame")
RollTrackerForeverFrameRollScrollFrame.child = child
for _, suffix in ipairs({"Roll","Greed","Pass","Announce","Clear","NotRolled"}) do
    _G["RollTrackerForeverFrame"..suffix.."Button"] = CreateFrame("Control")
end
RTC.DB = {AnnounceIgnoreDouble=true, AnnounceRejectOutBounds=true,
    ColorNormal={},ColorInfo={},ColorGuild={},ColorCheat={},DefaultCD=10}
RTC.L = {BtnClear="Clear",BtnUndo="Undo", MsgAnnounce="%s %d", MsgAnnounceTie="Tie %s %d",
    TxtNeed="Need", TxtGreed="Greed"}
RTC.Notes, RTC.rollUndoArray, RTC.rollNames = {}, {}, {}
local party = {{name="Ada"},{name="Bob"},{name="Cal"},{name="Dee"}}
RTC.GetPlayerList = function() return party, {}, true end
local function roll(name, value, high, count)
    return {Name=name, Roll=value, Low=1, High=high or 100, Count=count or 1}
end
RTC.rollArray = {roll("Ada",20),roll("Bob",70),roll("Ada",99,100,2),roll("Cal",0)}
RTC.InitRollView(function() end, function() end)
RTC.RollViewReady = true
local settings, loot = false, false
RTC.BtnSettings = function() settings = true end
RTC.LootHistoryShow = function() loot = true end
assert(buttons[2].text == "Loot Rolls" and buttons[3].text == "Settings")
buttons[2]:OnClick()
buttons[3]:OnClick()
assert(settings and loot)
RTC.UpdateRollList()
assert(not timer.shown)
local summary = RollTrackerForeverFrameStatusText.text
local plain = summary:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
assert(plain == "2 rolled     1 passed     1 waiting", plain)
assert(rows[1].check.atlas == "lootroll-icon-checkmark" and rows[1].check.shown)
assert(not rows[2].check.shown)
assert(rows[1].playerName == "Bob" and rows[1].state.text:find("Leading"))
assert(rows[3].state.text:find("Duplicate") and rows[5].playerName == "Dee")
local message
RTC.AddChat = function(text) message = text end
RTC.RollAnnounce()
assert(message == "RTC: Bob 70")
RTC.rollArray[1].Roll = 70
RTC.UpdateRollList()
assert(rows[1].state.text:find("Tied") and rows[2].state.text:find("Tied"))
RTC.RollAnnounce()
assert(message == "RTC: Tie Ada, Bob 70")
RTC.rollArray = {roll("Ada",50,50),roll("Bob",2)}
RTC.DB.NeedAndGreed = true
buttons[1]:OnClick()
assert(RTC.DB.CompactRolls and rows[1].height == 18 and not rows[5].shown)
assert(rows[1].playerName == "Bob" and rows[1].state.text:find("Need"))
RTC.RollAnnounce()
assert(message == "RTC: Need! Bob 2")
local now = 5
GetTime = function() return now end
function C_Item.GetItemIconByID(id) assert(id == 123) return 456 end
RTC.CurrentItem = "|Hitem:123:0|h[Boots]|h"
RTC.UpdateRollList()
RTC.StartCountdown()
now = 10
RTC.UpdateRollClock()
assert(timer.shown and timer.value == 0.5)
RTC.ClearRolls()
assert(not RTC.CurrentItem and not RTC.Countdown and not timer.shown and timer.value == 0)
RTC.UndoRolls()
assert(RTC.CurrentItem == "|Hitem:123:0|h[Boots]|h" and #RTC.rollArray == 2)

-- Grow the pool to raid size, then verify recycled rows and roster counts.
for i = 5, 40 do party[i] = {name="Member" .. i} end
RTC.UpdateRollList()
assert(#rows == 40 and rows[40].shown and rows[40].playerName == "Member40")
assert(RollTrackerForeverFrameStatusText.text:find("38 waiting"))
for i = 40, 5, -1 do party[i] = nil end
RTC.UpdateRollList()
assert(not rows[40].shown and rows[4].shown)
RTC.DB.NeedAndGreed = false
RTC.rollArray = {roll("Ada",100,200),roll("Bob",4)}
RTC.UpdateRollList()
assert(rows[1].playerName == "Bob" and rows[2].state.text:find("Invalid range"))
RTC.RollAnnounce()
assert(message == "RTC: Bob 4")

-- Upgrade the old defaults once. Clear, Undo and Announce must keep the frame open.
local migrate = upvalue(RTC.Init, "migrateActionSettings")
RTC.DB.CloseOnClear, RTC.DB.ClearOnAnnounce, RTC.DB.CloseOnAnnounce = true, true, true
migrate(RTC.DB)
local hidden = 0
RTC.HideWindow = function() hidden = hidden + 1 end
RTC.BtnAnnounce()
assert(hidden == 0 and #RTC.rollArray == 2 and message == "RTC: Bob 4")
RTC.StartCountdown(1)
now = now + 2
RTC.Timers()
assert(not timer.shown)
assert(hidden == 0 and #RTC.rollArray == 2 and not RTC.Countdown)
for i = 1, 2 do
    RTC.BtnClearRolls()
    assert(#RTC.rollArray == 0 and RollTrackerForeverFrameClearButton.text == "Undo")
    RTC.BtnClearRolls()
    assert(#RTC.rollArray == 2 and RollTrackerForeverFrameClearButton.text == "Clear")
end
assert(hidden == 0)
RTC.ClearRolls()
RTC.CurrentItem = "Boots"
RTC.StartCountdown(5)
RTC.BtnClearRolls()
assert(not RTC.CurrentItem and not RTC.Countdown and hidden == 0)
RTC.BtnClearRolls()
assert(RTC.CurrentItem == "Boots")
RTC.DB.CloseOnClear = true
migrate(RTC.DB)
RTC.BtnClearRolls()
assert(hidden == 1)
