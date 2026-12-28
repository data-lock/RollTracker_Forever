local buttons, labels, edit, window = {}, {}
UISpecialFrames = {}
local widget = {}
function widget:SetScript(key, fn) self[key] = fn end
function widget:SetText(text)
    self.text = text
    if self.kind == "Button" then buttons[text] = self end
    if self.OnTextChanged then self:OnTextChanged() end
end
function widget:GetText() return self.text end
function widget:GetNumLetters() return #self.text end
function widget:SetEnabled(value) self.enabled = value end
function widget:Show() self.visible = true end
function widget:Hide() self.visible = false self:OnHide() end
function widget:CreateTexture() return self end
function widget:CreateFontString()
    local label = CreateFrame("Label")
    table.insert(labels, label)
    return label
end
for _, key in ipairs({"SetSize", "SetPoint", "SetFrameStrata", "SetClampedToScreen",
    "SetMovable", "EnableMouse", "RegisterForDrag", "StartMoving", "StopMovingOrSizing",
    "SetAllPoints", "SetColorTexture", "SetAutoFocus", "SetMaxLetters", "SetFocus",
    "ClearFocus", "HighlightText", "SetHyperlinksEnabled", "SetOwner", "ClearLines"}) do
    widget[key] = function() end
end
function CreateFrame(kind, name, parent, template)
    local obj = setmetatable({kind=kind}, {__index=widget})
    if kind == "EditBox" then edit = obj end
    if kind == "Frame" then
        assert(template == "DefaultPanelFlatTemplate")
        window = obj
        obj.TitleContainer = {TitleText=obj:CreateFontString()}
    end
    return obj
end
MAX_PARTY_MEMBERS = 4
function IsInRaid() return false end
function GetUnitName(id) if id == "party1" then return "Ada" end end
function UnitLevel() return 60 end
function UnitClass() return "Warrior" end
function UnitRace() return "Orc" end
function UnitGUID() return nil end
function GameTooltip_SetDefaultAnchor() end
function tContains() return false end
RTC.Notes, RTC.DB = {Ada="Tank"}, {LootTracker={Enable=false}}
local rolls, loot = CreateFrame("List"), CreateFrame("List")
RollTrackerForeverLootFrame_MessageFrame = loot
function loot:GetScrollOffset() return 4 end
function loot:SetScrollOffset(offset) assert(offset == 4) end
local updates = 0
RTC.UpdateRollList = function() updates = updates + 1 end
RTC.LootListInit = function() end
local init = upvalue(RTC.Init, "initHyperlink")
init(rolls)
init(loot)
rolls:OnHyperlinkClick("player:Ada")
assert(window.visible and edit.text == "Tank" and buttons.Delete.enabled)
assert(labels[3].text:find("Orc Warrior"))
edit:SetText(" Draft ")
loot:OnHyperlinkClick("player:Bob")
assert(edit.text == " Draft " and labels[2].text == "Ada")
buttons.Cancel:OnClick()
assert(not window.visible and RTC.Notes.Ada == "Tank" and updates == 0)
loot:OnHyperlinkClick("player:Bob")
assert(edit.text == "" and not buttons.Delete.enabled)
edit:SetText("  Leader  ")
buttons.Save:OnClick()
assert(RTC.Notes.Bob == "Leader" and RTC.NoteMarker("Bob") ~= "" and updates == 1)
GameTooltip = CreateFrame("Tooltip")
function GameTooltip:AddLine(line) self.last = line end
rolls:OnHyperlinkEnter("player:Bob")
assert(GameTooltip.last == "Leader")
rolls:OnHyperlinkClick("player:Bob")
edit:SetText("Discard")
edit:OnEscapePressed()
assert(RTC.Notes.Bob == "Leader")
loot:OnHyperlinkClick("player:Bob")
buttons.Delete:OnClick()
assert(not RTC.Notes.Bob and RTC.NoteMarker("Bob") == "" and updates == 2)
rolls:OnHyperlinkClick("player:Ada")
edit:SetText("Main tank")
edit:OnEnterPressed()
assert(RTC.Notes.Ada == "Main tank" and #UISpecialFrames == 1)
