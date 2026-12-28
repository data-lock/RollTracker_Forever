local button = {}
function button:SetScript(key, fn) self[key] = fn end
function button:GetHeight() return 16 end
function button:CreateTexture() return self end
function button:GetNormalTexture() return self end
function button:SetVertexColor(r,g,b,a) self.alpha = a end
for _, method in ipairs({"SetTextColor", "SetWidth", "SetHeight", "SetPoint",
    "SetColorTexture", "SetNormalTexture", "ClearAllPoints", "SetScale"}) do
    button[method] = function() end
end
function CreateFrame() return button end
RTC.Options.Init()
RTC.Options.AddText = function() return button end
local db = {color={r=1,g=0,b=0,a=0.8}}
local info
ColorPickerFrame = {}
function ColorPickerFrame:SetupColorPickerAndShow(data) info = data end
function ColorPickerFrame:GetColorRGB() return 0.1, 0.2, 0.3 end
function ColorPickerFrame:GetColorAlpha() return 0.4 end
RTC.Options.AddColorButton(db, "color", nil, "Test")
button:OnClick()
assert(info.hasOpacity and info.opacity == 0.8)
info.swatchFunc()
info.opacityFunc()
assert(button.ColG == 0.2 and button.alpha == 0.4 and db.color.a == 0.8)
info.cancelFunc()
assert(button.ColR == 1 and button.alpha == 0.8)
button:OnClick()
info.swatchFunc()
RTC.Options.DoOk()
assert(db.color.r == 0.1 and db.color.b == 0.3 and db.color.a == 0.4)
