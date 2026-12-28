local _, RTC = ...
local window, report, scroll

local function refresh()
    report:ClearFocus()
    report:SetText(RTC.DiagnosticsText())
    report:SetCursorPosition(0)
    scroll:UpdateScrollChildRect()
    scroll:SetVerticalScroll(0)
end

local function createWindow()
    window = RTC.CreateWindow("RollTrackerForeverDiagnostics", "RollTracker Forever diagnostics", 560, 344)
    local hint = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("TOPLEFT", 16, -42)
    hint:SetText("Click Select All, then press Ctrl+C to copy this report.")
    scroll = CreateFrame("ScrollFrame", nil, window, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, -68)
    scroll:SetPoint("BOTTOMRIGHT", -36, 52)
    report = CreateFrame("EditBox", nil, scroll)
    report:SetMultiLine(true)
    report:SetAutoFocus(false)
    report:SetFontObject(ChatFontNormal)
    report:SetSize(500, 224)
    report:SetPoint("TOPLEFT", scroll, "TOPLEFT")
    report:SetScript("OnEscapePressed", function() window:Hide() end)
    window:SetScript("OnHide", function() report:ClearFocus() end)
    scroll:SetScrollChild(report)

    local selectAll = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    selectAll:SetSize(110, 24)
    selectAll:SetPoint("BOTTOMLEFT", 16, 12)
    selectAll:SetText("Select All")
    selectAll:SetScript("OnClick", function()
        report:SetFocus()
        report:HighlightText()
    end)
    local update = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    update:SetSize(100, 24)
    update:SetPoint("LEFT", selectAll, "RIGHT", 8, 0)
    update:SetText("Refresh")
    update:SetScript("OnClick", refresh)
end

function RTC.ShowDiagnostics()
    if not window then createWindow() end
    window:Show()
    refresh()
end
