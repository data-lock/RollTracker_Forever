local init = upvalue(RTC.Init, "initHyperlink")
RTC.L, RTC.Notes = {MsgAddNote="Note"}, {Ada="Leader"}
local secret = {}
function issecretvalue(value) return value == secret end
local name, unit, lines = "Ada", "party1", 0
local function displayed() return name, unit end
function UnitIsPlayer(token)
    assert(not issecretvalue(name) and token == "party1")
    return true
end
for _, mode in ipairs({"modern", "legacy", "unsupported"}) do
    local callback
    local function register(_, fn)
        assert(not callback, "duplicate hook")
        callback = fn
    end
    StaticPopupDialogs = {}
    TooltipDataProcessor = mode == "modern" and {AddTooltipPostCall=register}
    TooltipUtil = mode == "modern" and {GetDisplayedUnit=displayed}
    GameTooltip = {GetUnit=displayed}
    function GameTooltip:HasScript(key) return mode == "legacy" and key == "OnTooltipSetUnit" end
    function GameTooltip:HookScript(key, fn) assert(self:HasScript(key)) register(key, fn) end
    function GameTooltip:AddLine(line) assert(line == "Leader") lines = lines + 1 end
    for i = 1, 2 do
        local frame = {SetHyperlinksEnabled=function(_, enabled) assert(enabled) end,
                       SetScript=function(self, key, fn) self[key] = fn end}
        init(frame)
        assert(frame.OnHyperlinkClick and frame.OnHyperlinkEnter and frame.OnHyperlinkLeave)
    end
    assert(StaticPopupDialogs.RollTrackerForever_AddNote)
    assert((callback ~= nil) == (mode ~= "unsupported"))
    if callback then
        lines = 0
        name, unit = "Ada", "party1"
        callback(GameTooltip)
        assert(lines == 1)
        for _, pair in ipairs({{secret, unit}, {name, secret}, {secret, secret}}) do
            name, unit = pair[1], pair[2]
            callback(GameTooltip)
        end
        assert(lines == 1)
    end
end
