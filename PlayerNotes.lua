local _, RTC = ...
local window, player, details, input, status, remove, current
local limit = 48

function RTC.NoteMarker(name)
    local note = RTC.Notes[name]
    return note and note ~= "" and " |TInterface\\Icons\\INV_Misc_Note_01:13|t" or ""
end

function RTC.RefreshNotes()
    RTC.UpdateRollList()
    local frame = RollTrackerForeverLootFrame_MessageFrame
    local offset = frame:GetScrollOffset()
    RTC.LootListInit()
    frame:SetScrollOffset(offset)
end

local function restricted(value)
    return issecretvalue and issecretvalue(value)
end

local function describe(name)
    local raid = IsInRaid()
    for i = raid and 1 or 0, raid and MAX_RAID_MEMBERS or MAX_PARTY_MEMBERS do
        local unit = i == 0 and "player" or (raid and "raid" or "party") .. i
        local candidate = GetUnitName(unit)
        if not restricted(candidate) and candidate == name then
            local level, race, class = UnitLevel(unit), UnitRace(unit), UnitClass(unit)
            if not (restricted(level) or restricted(race) or restricted(class))
                and level and level > 0 and race and class then
                return ("Level %d  ·  %s %s"):format(level, race, class)
            end
        end
    end
    return "Private note for this realm"
end

function RTC.CloseNote()
    if window then window:Hide() end
end

local function save()
    local text = input:GetText():match("^%s*(.-)%s*$")
    RTC.Notes[current] = text ~= "" and text or nil
    RTC.CloseNote()
    RTC.RefreshNotes()
end

local function button(label, x, action)
    local control = CreateFrame("Button", nil, window, "UIPanelButtonTemplate")
    control:SetSize(88, 24)
    control:SetPoint("BOTTOMLEFT", x, 16)
    control:SetText(label)
    control:SetScript("OnClick", action)
    return control
end

local function label(font, y)
    local text = window:CreateFontString(nil, "OVERLAY", font)
    text:SetPoint("TOPLEFT", 18, y)
    return text
end

local function createEditor()
    window = RTC.CreateWindow("RollTrackerForeverPlayerNotes", "Player Notes", 440, 212)
    player = label("GameFontHighlightLarge", -48)
    details = label("GameFontHighlightSmall", -70)
    status = label("GameFontHighlightSmall", -136)
    input = CreateFrame("EditBox", nil, window, "InputBoxTemplate")
    input:SetPoint("TOPLEFT", 24, -98)
    input:SetSize(396, 28)
    input:SetAutoFocus(false)
    input:SetMaxLetters(limit)
    input:SetScript("OnEnterPressed", save)
    input:SetScript("OnEscapePressed", RTC.CloseNote)
    input:SetScript("OnTextChanged", function(self)
        status:SetText(("%d / %d"):format(self:GetNumLetters(), limit))
    end)
    window:SetScript("OnHide", function()
        input:ClearFocus()
        current = nil
    end)
    remove = button(DELETE or "Delete", 16, function()
        input:SetText("")
        save()
    end)
    button(CANCEL or "Cancel", 240, RTC.CloseNote)
    button(SAVE or "Save", 336, save)
end

function RTC.EditNote(name)
    if restricted(name) or not name or name == "" then return end
    if not window then createEditor() end
    if current and input:GetText() ~= (RTC.Notes[current] or "") then
        status:SetText("Save or cancel this note before switching players.")
        input:SetFocus()
        return
    end
    current = name
    player:SetText(name)
    details:SetText(describe(name))
    window:Show()
    input:SetText(RTC.Notes[name] or "")
    remove:SetEnabled(RTC.NoteMarker(name) ~= "")
    input:SetFocus()
    input:HighlightText()
end
