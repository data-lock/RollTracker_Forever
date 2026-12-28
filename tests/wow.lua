RTC = {}
C_AddOns = { GetAddOnMetadata = function(_, key) return key end }
C_Item = { GetItemClassInfo = function(id) return ({[0]="Food", [4]="Armor"})[id] end }
Enum = { ItemClass = {Food=0, Armor=4, Alias=4, Unknown=7}, TooltipDataType = {Unit=2} }
tinsert = table.insert
tremove = table.remove

-- Reach private handlers without adding test hooks to the shipping addon.
function upvalue(fn, key)
    for index = 1, 100 do
        local name, value = debug.getupvalue(fn, index)
        if name == key then return value end
        if not name then break end
    end
    error("Missing handler " .. key)
end
LOCALIZED_CLASS_NAMES_MALE, LOCALIZED_CLASS_NAMES_FEMALE = {}, {}
