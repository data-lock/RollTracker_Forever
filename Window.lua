local _, RTC = ...

function RTC.CreateWindow(name, caption, width, height)
    local window = CreateFrame("Frame", name, UIParent, "DefaultPanelFlatTemplate")
    window:SetSize(width, height)
    window:SetPoint("CENTER")
    window:SetFrameStrata("DIALOG")
    window:SetClampedToScreen(true)
    window:SetMovable(true)
    window:EnableMouse(true)
    window:RegisterForDrag("LeftButton")
    window:SetScript("OnDragStart", window.StartMoving)
    window:SetScript("OnDragStop", window.StopMovingOrSizing)
    table.insert(UISpecialFrames, name)

    window.TitleContainer.TitleText:SetText(caption)
    local close = CreateFrame("Button", nil, window, "UIPanelCloseButtonDefaultAnchors")
    close:SetScript("OnClick", function() window:Hide() end)

    return window
end
