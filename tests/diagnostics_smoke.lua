local widgets, buttons = {}, {}
UISpecialFrames = {}
local widget = {}
function widget:SetScript(key, fn) self[key] = fn end
function widget:SetText(text)
    self.text = text
    if self.kind == "Button" then buttons[text] = self end
end
function widget:Show() self.visible = true end
function widget:Hide() self.visible = false self:OnHide() end
function widget:SetFocus() self.focus = true end
function widget:ClearFocus() self.focus = false end
function widget:HighlightText() assert(self.focus) self.selected = true end
function widget:CreateTexture() return self end
function widget:CreateFontString() return self end
for _, key in ipairs({"SetSize", "SetPoint", "SetFrameStrata", "SetClampedToScreen",
    "SetMovable", "EnableMouse", "RegisterForDrag", "StartMoving", "StopMovingOrSizing",
    "SetAllPoints", "SetColorTexture", "SetMultiLine", "SetAutoFocus", "SetFontObject",
    "SetScrollChild", "SetCursorPosition", "UpdateScrollChildRect", "SetVerticalScroll"}) do
    widget[key] = function() end
end
function CreateFrame(kind, name, parent, template)
    local obj = setmetatable({kind=kind}, {__index=widget})
    if kind == "Frame" then
        assert(template == "DefaultPanelFlatTemplate")
        obj.TitleContainer = {TitleText=obj:CreateFontString()}
        widgets.Frame = obj
    else
        widgets[template or kind] = obj
    end
    return obj
end
function GetBuildInfo() return "1.60.1", "71619", "", 16001 end
function GetLocale() return "enUS" end
function print() error("Diagnostics should not print to chat") end
RTC.rollArray, RollTrackerForeverLoot, RTC.DB = {}, {}, {LootTracker={}}
RTC.ShowDiagnostics()
local frame, edit = widgets.Frame, widgets.EditBox
assert(frame.visible and edit.text:find("71619") and edit.text:find("Roll entries  0"))
buttons["Select All"]:OnClick()
assert(edit.selected)
RTC.rollArray[1] = {Name="PrivateName"}
buttons.Refresh:OnClick()
assert(not edit.focus and edit.text:find("Roll entries  1") and not edit.text:find("PrivateName"))
edit:OnEscapePressed()
assert(not frame.visible)
RTC.ShowDiagnostics()
assert(frame.visible and frame == widgets.Frame and #UISpecialFrames == 1)
widgets.UIPanelCloseButtonDefaultAnchors:OnClick()
assert(not frame.visible)
