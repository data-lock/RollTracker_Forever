local buttons, widget, callbacks, messages = {}, {}, {}, {}
local card, edit, insertLink
function widget:SetScript(key, fn) self[key] = fn end
function widget:SetText(text) self.text = text end
function widget:GetText() return self.text end
function widget:SetEnabled(value) self.enabled = value end
function widget:SetShown(value) self.visible = value end
function widget:IsShown() return self.visible end
widget.IsVisible = widget.IsShown
function widget:Show() self.visible = true end
function widget:Hide() self.visible = false end
function widget:ClearFocus() self.focus = false end
function widget:SetFocus() self.focus = true end
function widget:HasFocus() return self.focus end
function widget:CreateTexture() return CreateFrame("Texture") end
function widget:CreateFontString() return CreateFrame("Text") end
for _, method in ipairs({"SetPoint","SetHeight","SetWidth","SetSize","SetAllPoints",
    "SetJustifyH","SetWordWrap","SetTexture","SetAtlas","SetAutoFocus"}) do
    widget[method] = function() end
end
function CreateFrame(kind, _, _, template)
    local obj = setmetatable({visible=true}, {__index=widget})
    if kind == "EditBox" then edit = obj end
    if kind == "Button" then
        if template then buttons[#buttons+1] = obj else card = obj end
    end
    return obj
end
ChatFrameUtil = {InsertLink=function() end}
function hooksecurefunc(obj, key, fn)
    assert(obj == ChatFrameUtil and key == "InsertLink")
    insertLink = fn
end
function IsModifiedClick(key) return key == "CHATLINK" end
local cursor
function GetCursorInfo() if cursor then return "item", 123, cursor end end
function ClearCursor() cursor = nil end
function GetTime() return 100 end
local function link(id)
    return "|Hitem:" .. id .. ":0|h[Iron Boots]|h"
end
local function colored(id) return "|cff0070dd" .. link(id) .. "|r" end
Item = {}
function Item:CreateFromItemLink(text)
    return {IsItemEmpty=function() return false end,
        ContinueOnItemLoad=function(_, cb) callbacks[text] = cb end}
end
function C_Item.GetItemInfo(text)
    local id = text:match("item:(%d+)")
    return "Iron Boots", colored(id), 3, 60, nil, "Armor", "Plate", nil, nil, 456
end
local choices = {}
MenuUtil = {CreateContextMenu=function(owner, build)
    build(owner, {CreateRadio=function(_, text, selected, choose, n)
        choices[n] = function() choose(n) assert(selected(n)) end
    end})
end}
RTC.DB = {DefaultCD=5}
RTC.L = {MsgStart="Roll or %s", pass="pass", MsgNextItem="Item %s", MsgBar="==="}
RTC.CurrentItem, RTC.rollArray, RTC.rollNames = "Old", {{Name="Ada"}}, {Ada=1}
RTC.ShowWindow = function(id) assert(id==1) end
RTC.UpdateRollList = function() end
RTC.AddChat = function(text) messages[#messages+1] = text end
RTC.InitItemControls({}, {})
local remove, start, duration, count = unpack(buttons)
insertLink(colored(123))
assert(not next(callbacks), "an unrelated Shift-click selected an item")
cursor = colored(123)
card:OnReceiveDrag()
assert(not cursor and not start.enabled)
remove:OnClick()
callbacks[link(123)]()
assert(not remove.visible, "cancelled lookup returned")
card:OnClick()
assert(edit.focus and not start.enabled)
edit:SetText("invalid " .. colored(124))
edit:OnTextChanged(true)
assert(edit.focus and not callbacks[link(124)])
edit:SetText(colored(124))
edit:OnTextChanged(true)
assert(not edit.focus and not start.enabled)
card:OnClick()
insertLink("|cnIQ4:" .. link(125) .. "|r")
callbacks[link(125)]()
callbacks[link(124)]()
assert(start.enabled and not count.enabled and start.text == "Start Roll")
assert(RTC.CurrentItem == "Old" and #RTC.rollArray == 1 and #messages == 0)
duration:OnClick()
choices[15]()
assert(RTC.DB.DefaultCD == 15)
start:OnClick()
assert(#RTC.rollArray == 0 and RTC.CurrentItem == colored(125) and RTC.UndoItem == "Old")
assert(#messages == 3 and messages[1]:find("Roll or pass") and messages[2]:find(colored(125),1,true))
assert(not RTC.Countdown and count.enabled)
count:OnClick()
assert(RTC.Countdown == 115 and count.text == "Stop" and not start.enabled)
count:OnClick()
assert(not RTC.Countdown and #messages == 3 and not start.enabled)
cursor = colored(126)
card:OnReceiveDrag()
callbacks[link(126)]()
remove:OnClick()
assert(RTC.CurrentItem == colored(125) and count.enabled and not remove.visible)
