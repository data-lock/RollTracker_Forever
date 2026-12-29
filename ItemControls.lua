local _, RTC = ...
local controls
local durations = {5, 10, 15, 20, 30, 45, 60}

local function restricted(value)
    return issecretvalue and issecretvalue(value)
end

-- Accept one item hyperlink. Never send surrounding clipboard text to chat.
local function itemLink(text)
    if restricted(text) or type(text) ~= "string" then return end
    local link = text:match("^%s*|c%x%x%x%x%x%x%x%x(|Hitem:%d+[^|]*|h%[[^|]+%]|h)|r%s*$")
        or text:match("^%s*|cn[%w_]+:(|Hitem:%d+[^|]*|h%[[^|]+%]|h)|r%s*$")
        or text:match("^%s*(|Hitem:%d+[^|]*|h%[[^|]+%]|h)%s*$")
    if link and not link:find("[%c]") then return link end
end

local function button(parent, text, width, callback)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(width, 22)
    b:SetText(text)
    b:SetScript("OnClick", callback)
    return b
end

local function duration()
    return math.max(1, tonumber(RTC.DB.DefaultCD) or 10)
end

local function chooseSeconds(owner)
    MenuUtil.CreateContextMenu(owner, function(_, menu)
        local function selected(seconds) return duration() == seconds end
        local function selectSeconds(seconds)
            RTC.DB.DefaultCD = seconds
            if RTC.DurationInput then RTC.DurationInput:SetNumber(seconds) end
            owner:SetText(seconds .. "s  ▼")
        end
        for _, seconds in ipairs(durations) do
            menu:CreateRadio(seconds .. " seconds", selected, selectSeconds, seconds)
        end
    end)
end

function RTC.RefreshItemControls()
    local c = controls
    if not c then return end
    local active = RTC.Countdown ~= nil
    c.duration:SetText(duration() .. "s  ▼")
    c.duration:SetEnabled(not active)
    c.count:SetText(active and "Stop" or "Countdown")
    c.start:SetText(c.link and "Start Roll" or "Open Roll")
    local canStart = c.link ~= nil or (not RTC.CurrentItem and #RTC.rollArray == 0)
    c.start:SetEnabled(canStart and not active and not c.loading and not c.edit:IsShown())
    c.count:SetEnabled(active or not (c.link or c.loading or c.edit:IsShown()))
    c.remove:SetShown(c.link ~= nil or c.loading ~= nil or c.edit:IsShown())
    local hint = (RTC.CurrentItem or #RTC.rollArray > 0) and "Next item (optional)" or "Drop an item or click to link"
    c.title:SetText(c.link or (c.loading and "Loading item…" or hint))
    c.detail:SetText(c.detailText or "Click, then Shift-click or paste")
    c.icon:SetTexture(c.texture or RTC.IconDice)
end

local function closeInput()
    controls.edit:ClearFocus()
    controls.edit:Hide()
    controls.title:Show()
    controls.detail:Show()
    RTC.RefreshItemControls()
end

local function remove()
    local c = controls
    c.link, c.texture, c.detailText, c.loading = nil, nil, nil, nil
    closeInput()
end

local function selectLink(text)
    local link = itemLink(text)
    if not link then return false end
    local item = Item:CreateFromItemLink(link)
    if item:IsItemEmpty() then return false end
    local c = controls
    remove()
    c.loading = item
    RTC.RefreshItemControls()
    item:ContinueOnItemLoad(function()
        if c.loading ~= item then return end
        c.loading = nil
        local _, canonical, quality, _, _, kind, subtype, _, _, icon = C_Item.GetItemInfo(link)
        if canonical and itemLink(canonical) then
            c.link, c.texture = canonical, icon
            local rarity = _G["ITEM_QUALITY" .. tostring(quality) .. "_DESC"] or ""
            local category = subtype or kind or ""
            c.detailText = rarity .. (rarity ~= "" and category ~= "" and " · " or "") .. category
        else
            c.detailText = "Could not load item. Try linking it again."
        end
        RTC.RefreshItemControls()
    end)
    return true
end

local function receiveItem()
    local kind, id, link = GetCursorInfo()
    if restricted(kind) or kind ~= "item" or restricted(link) or restricted(id) then return end
    if not link and id then link = select(2, C_Item.GetItemInfo(id)) end
    if selectLink(link) then ClearCursor() end
end

local function beginInput()
    local c = controls
    local kind = GetCursorInfo()
    if restricted(kind) then return end
    if kind then receiveItem() return end
    c.title:Hide()
    c.detail:Hide()
    c.edit:Show()
    c.edit:SetText("")
    c.edit:SetFocus()
    RTC.RefreshItemControls()
end

local function start()
    local link = controls.link
    remove()
    RTC.StartRoll(link or "")
end

function RTC.InitItemControls(panel, header)
    local c = {}
    controls = c
    local box = CreateFrame("Frame", nil, panel)
    box:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -3)
    box:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", 0, -3)
    box:SetHeight(76)
    local card = CreateFrame("Button", nil, box)
    card:SetPoint("TOPLEFT")
    card:SetPoint("TOPRIGHT")
    card:SetHeight(48)
    local bg = card:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetAtlas("looting_itemcard_bg")
    c.icon = card:CreateTexture(nil, "ARTWORK")
    c.icon:SetSize(34, 34)
    c.icon:SetPoint("LEFT", 7, 0)
    local function line(font, y)
        local text = card:CreateFontString(nil, "OVERLAY", font)
        text:SetPoint("LEFT", 48, y)
        text:SetPoint("RIGHT", -78, y)
        text:SetJustifyH("LEFT")
        text:SetWordWrap(false)
        return text
    end
    c.title = line("GameFontNormal", 8)
    c.detail = line("GameFontHighlightSmall", -9)
    c.remove = button(card, "Remove", 72, remove)
    c.remove:SetPoint("RIGHT", -4, 0)
    c.edit = CreateFrame("EditBox", nil, card, "InputBoxTemplate")
    c.edit:SetPoint("LEFT", 52, 0)
    c.edit:SetPoint("RIGHT", -82, 0)
    c.edit:SetHeight(24)
    c.edit:SetAutoFocus(false)
    c.edit:Hide()
    c.edit:SetScript("OnEscapePressed", closeInput)
    c.edit:SetScript("OnEnterPressed", function(self)
        if not selectLink(self:GetText()) then
            print(RTC.MSGPREFIX .. "Paste one item link or press Escape to cancel.")
        end
    end)
    c.edit:SetScript("OnTextChanged", function(self, userInput)
        if userInput then selectLink(self:GetText()) end
    end)
    c.edit:SetScript("OnReceiveDrag", receiveItem)
    card:SetScript("OnReceiveDrag", receiveItem)
    card:SetScript("OnClick", beginInput)
    card:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if c.link then GameTooltip:SetHyperlink(c.link)
        else GameTooltip:AddLine("Drag an item here, or click and Shift-click an item.") end
        GameTooltip:Show()
    end)
    card:SetScript("OnLeave", function() GameTooltip:Hide() end)
    box:SetScript("OnHide", closeInput)
    if ChatFrameUtil and ChatFrameUtil.InsertLink then
        hooksecurefunc(ChatFrameUtil, "InsertLink", function(link)
            if c.edit:IsVisible() and c.edit:HasFocus() and IsModifiedClick("CHATLINK") then
                selectLink(link)
            end
        end)
    end
    c.start = button(box, "Start Roll", 104, start)
    c.start:SetPoint("BOTTOMLEFT")
    c.start:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine("Start a fresh round")
        GameTooltip:AddLine("Announce the item and rules. Previous rolls move to Undo.")
        GameTooltip:AddLine("Use Countdown when you are ready to finish.")
        GameTooltip:Show()
    end)
    c.start:SetScript("OnLeave", function() GameTooltip:Hide() end)
    c.duration = button(box, "", 78, chooseSeconds)
    c.duration:SetPoint("BOTTOM")
    c.count = button(box, "Countdown", 104, function()
        if RTC.Countdown then RTC.StopCountdown() else RTC.StartCountdown(duration()) end
    end)
    c.count:SetPoint("BOTTOMRIGHT")
    RTC.RefreshItemControls()
    return box
end
