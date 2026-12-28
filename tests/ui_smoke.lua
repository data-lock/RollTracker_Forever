local ids = {}
RTC.DB = {LootTracker={ItemType={}}}
RTC.Options.AddCheckBox = function(db, id, default, label)
    assert(db == RTC.DB.LootTracker.ItemType and not default and label)
    table.insert(ids, id)
end
upvalue(RTC.OptionsInit, "addItemClassOptions")()
assert(table.concat(ids, ",") == "0,4")

local widget = {}
function widget:GetName() return "Main" end
function widget:GetParent() return self.parent end
function widget:SetID(id) self.id = id end
function widget:GetID() return self.id end
function widget:SetText(text) self.text = text end
function widget:SetScript(key, fn) self[key] = fn end
function widget:Hide() self.shown = false end
function widget:Show() self.shown = true end
function widget:IsShown() return self.shown end
function widget:SetEnabled(value) self.enabled = value end
function widget:CreateTexture() return CreateFrame("Texture") end
function widget:SetRotation(angle, ...)
    assert(select("#", ...) == 0, "unexpected rotation point")
    self.angle = angle
end
for _, method in ipairs({"SetSize", "SetPoint", "SetWidth", "SetHeight", "SetFrameStrata",
    "SetAllPoints", "EnableMouse", "SetResizable", "SetTexture"}) do
    widget[method] = function() end
end
local handles = {}
function CreateFrame(kind, name, parent, template)
    assert(not template or template == "UIPanelButtonTemplate")
    local frame = setmetatable({parent=parent}, {__index=widget})
    if name and name:find("_size_") then table.insert(handles, frame) end
    return frame
end

local main = CreateFrame("Frame")
for _, label in ipairs({"Rolls", "Loot", "CSV"}) do
    RTC.Tool.AddTab(main, label, CreateFrame("Frame"))
end
assert(RTC.Tool.GetSelectedTab(main) == 1)
for _, index in ipairs({2, 3, 1}) do
    main.Tabs[index]:OnClick()
    for i, button in ipairs(main.Tabs) do
        assert(button.content:IsShown() == (i == index) and button.enabled == (i ~= index))
    end
end

function GetCursorInfo() return nil end
local started, saved = 0, 0
function main:StartSizing(edge, fromMouse)
    assert(fromMouse == true)
    self.edge = edge
    started = started + 1
end
function main:StopMovingOrSizing() self.edge = nil end
RTC.Tool.EnableSize(main, 8, nil, function(frame)
    assert(frame == main and not frame.edge)
    saved = saved + 1
end)
local cursor = upvalue(RTC.Tool.EnableSize, "ResizeCursor")
assert(#handles == 8)
for _, handle in ipairs(handles) do
    handle:OnMouseDown("RightButton")
    assert(not main.edge)
    handle:OnMouseDown("LeftButton")
    assert(main.edge == handle.GPI_SIZETYPE)
    handle:OnMouseUp("LeftButton")
    handle:OnEnter()
    assert(cursor.shown and cursor.Texture.angle == math.rad(handle.GPI_Rotation))
    handle:OnLeave()
    assert(not cursor.shown)
end

assert(started == 8 and saved == 8)
