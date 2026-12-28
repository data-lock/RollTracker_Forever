local _, RTC = ...
local view, pool = nil, {}

local function label(parent, font, align)
    local text = parent:CreateFontString(nil, "OVERLAY", font)
    text:SetJustifyH(align or "LEFT")
    text:SetWordWrap(false)
    return text
end

local function background(parent)
    local texture = parent:CreateTexture(nil, "BACKGROUND")
    texture:SetAllPoints()
    return texture
end

function RTC.InitRollView(enter, leave)
    local main = RollTrackerForeverMainWindow
    local panel = RollTrackerForeverFrame
    local scroll = RollTrackerForeverFrameRollScrollFrame
    local child = scroll:GetScrollChild()
    view = {scroll=scroll, child=child, enter=enter, leave=leave}
    main:SetClampedToScreen(true)
    main:SetBackdrop({bgFile="Interface/Buttons/WHITE8X8", edgeFile="Interface/Buttons/WHITE8X8", edgeSize=1})
    main:SetBackdropColor(0.055, 0.06, 0.08, 0.96)
    main:SetBackdropBorderColor(0.32, 0.31, 0.28, 1)
    local compact = CreateFrame("Button", nil, main, "UIPanelButtonTemplate")
    compact:SetSize(72, 20)
    compact:SetPoint("RIGHT", RollTrackerForeverMainWindowLootTable, "LEFT", -5, 0)
    view.compact = compact
    local summary = CreateFrame("Frame", nil, panel)
    summary:SetAllPoints(RollTrackerForeverFrameStatusText)
    summary:EnableMouse(true)
    summary:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Waiting by class")
        local names = {}
        for class in pairs(view.waiting) do names[#names+1] = class end
        table.sort(names)
        if #names == 0 then GameTooltip:AddLine("None") end
        for _, class in ipairs(names) do
            local className = LOCALIZED_CLASS_NAMES_MALE[class] or class
            GameTooltip:AddDoubleLine(className, tostring(view.waiting[class]))
        end
        GameTooltip:Show()
    end)
    summary:SetScript("OnLeave", leave)
    compact:SetScript("OnClick", function()
        RTC.DB.CompactRolls = not RTC.DB.CompactRolls
        RTC.UpdateRollList()
    end)
    local header = CreateFrame("Frame", nil, panel)
    header:SetPoint("TOPLEFT")
    header:SetPoint("TOPRIGHT")
    header:EnableMouse(true)
    header:SetScript("OnEnter", function(self)
        local link = RTC.CurrentItem and RTC.CurrentItem:match("|H(item:[^|]+)|h")
        if link then
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetHyperlink(link)
        end
    end)
    header:SetScript("OnLeave", leave)
    view.header = header
    background(header):SetColorTexture(0.11, 0.13, 0.17, 1)
    view.item = label(header, "GameFontNormal")
    view.item:SetPoint("LEFT", 9, 2)
    view.item:SetPoint("RIGHT", -64, 2)
    view.clock = label(header, "GameFontHighlight", "RIGHT")
    view.clock:SetPoint("RIGHT", -9, 2)
    view.bar = CreateFrame("StatusBar", nil, header)
    view.bar:SetPoint("BOTTOMLEFT")
    view.bar:SetPoint("BOTTOMRIGHT")
    view.bar:SetHeight(3)
    view.bar:SetStatusBarTexture("Interface/Buttons/WHITE8X8")
    view.bar:SetMinMaxValues(0, 1)
    scroll:ClearAllPoints()
    scroll:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -4)
    scroll:SetPoint("BOTTOMRIGHT", RollTrackerForeverFrameClearButton, "TOPRIGHT", -22, 6)
    scroll:HookScript("OnSizeChanged", function(_, width) child:SetWidth(math.max(1, width)) end)
    child:SetWidth(math.max(1, scroll:GetWidth()))
    for _, suffix in ipairs({"Roll","Greed","Pass","Announce","Clear","NotRolled"}) do
        _G["RollTrackerForeverFrame"..suffix.."Button"]:SetHeight(22)
    end
end

function RTC.UpdateRollClock()
    if not view then return end
    local left = RTC.Countdown and math.max(0, RTC.Countdown - GetTime())
    view.bar:SetValue(left and math.min(1, left / RTC.CountdownDuration) or 0)
    local seconds = left and math.ceil(left)
    if seconds ~= view.seconds then
        view.seconds = seconds
        view.clock:SetText(seconds and seconds .. "s" or "")
        if seconds and seconds <= 5 then view.bar:SetStatusBarColor(1, 0.36, 0.2)
        else view.bar:SetStatusBarColor(0.95, 0.73, 0.27) end
    end
end

local function createRow(index)
    local row = CreateFrame("Button", nil, view.child)
    pool[index] = row
    row.bg = background(row)
    row.score = label(row, "GameFontNormal", "RIGHT")
    row.score:SetPoint("LEFT", 4, 0)
    row.score:SetWidth(34)
    row.player = label(row, "GameFontHighlight")
    row.player:SetPoint("LEFT", 48, 0)
    row.player:SetPoint("RIGHT", -124, 0)
    row.state = label(row, "GameFontHighlightSmall", "RIGHT")
    row.state:SetPoint("RIGHT", -7, 0)
    row.state:SetWidth(112)
    row:SetHighlightTexture("Interface/QuestFrame/UI-QuestTitleHighlight")
    row:SetScript("OnClick", function(self) RTC.EditNote(self.playerName) end)
    row:SetScript("OnEnter", function(self) view.enter(self, "player:" .. self.playerName) end)
    row:SetScript("OnLeave", view.leave)
    return row
end

function RTC.RenderRolls(rows, winners, counts, players, complete)
    local db = RTC.DB
    local compact = db.CompactRolls
    local height = compact and 18 or 25
    view.compact:SetText(compact and "Expand" or "Compact")
    view.header:SetHeight(compact and 25 or 36)
    view.item:SetText(RTC.CurrentItem or (db.NeedAndGreed and "Need / Greed" or "Open rolls"))
    RTC.UpdateRollClock()
    local normal = RTC.Tool.RGBtoEscape(db.ColorNormal)
    local guild = RTC.Tool.RGBtoEscape(db.ColorGuild)
    local warning = RTC.Tool.RGBtoEscape(db.ColorCheat)
    local muted = RTC.Tool.RGBtoEscape(db.ColorInfo)
    view.waiting = {}
    for i, entry in ipairs(rows) do
        local row = pool[i] or createRow(i)
        row:ClearAllPoints()
        row:SetPoint("TOPLEFT", 0, -(i-1)*height)
        row:SetPoint("TOPRIGHT", 0, -(i-1)*height)
        row:SetHeight(height)
        row.playerName = entry.name
        local player = players[entry.name]
        local class = player and player.class
        if entry.tier == 5 then
            local key = class or "Unknown"
            view.waiting[key] = (view.waiting[key] or 0) + 1
        end
        local icon = db.ShowClassIcon and RTC.Tool.IconClass[class] or ""
        local color = db.ColorName and RAID_CLASS_COLORS[class]
        local rank = player and not compact and db.ShowGuildRank and player.rank or ""
        row.player:SetText(icon .. (color and "|c"..color.colorStr or normal) .. entry.name ..
            "|r" .. RTC.NoteMarker(entry.name) .. guild .. " " .. rank .. "|r")
        local roll = entry.roll
        local state = entry.label
        if entry.leading then
            state = (#winners > 1 and "Tied" or "Leading") .. (state ~= "" and " · " .. state or "")
            row.bg:SetColorTexture(0.92, 0.63, 0.16, 0.18)
        else
            row.bg:SetColorTexture(1, 1, 1, i % 2 == 0 and 0.055 or 0.015)
        end
        if roll and roll.Roll > 0 and not db.NeedAndGreed and (roll.Low ~= 1 or roll.High ~= 100) then
            state = state .. " " .. roll.Low .. "-" .. roll.High
        end
        if roll and roll.Count > 1 then state = state .. " #" .. roll.Count end
        local tint = entry.leading and "|cffffcf64" or entry.tier == 3 and warning or entry.tier >= 4 and muted or normal
        row.score:SetText(roll and roll.Roll > 0 and tint .. roll.Roll .. "|r" or "")
        row.state:SetText(tint .. state .. "|r")
        row:Show()
    end
    for i = #rows+1, #pool do pool[i]:Hide() end
    view.child:SetHeight(math.max(1, #rows * height))
    view.scroll:UpdateScrollChildRect()
    RollTrackerForeverFrameStatusText:SetText(("|cffffffff%d rolled|r     |cffb0bac8%d passed|r     |ffffce68%d waiting%s|r")
        :format(counts.rolled, counts.passed, counts.waiting, complete and "" or " + ?"))
end
