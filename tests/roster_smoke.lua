local secret = {}
function issecretvalue(value) return value == secret end
local names = {player="Ada", party1="Bob", party2=secret}
function GetUnitName(unit) return names[unit] end
function GetNumGroupMembers() return 3 end
function IsInRaid() return false end
function UnitClass(unit) return "Mage", unit == "party1" and secret or "MAGE" end
function GetGuildInfo(unit)
    if unit == "party1" then return secret, secret end
    return "Guild", "Officer"
end
function UnitIsInMyGuild(unit) return unit == "player" end
RTC.DB = {ShowGuildRank=true}
local list, players, complete = RTC.GetPlayerList(true)
assert(not complete and #list == 2 and players.Ada.rank == "<Officer>")
assert(players.Bob.rank == "" and not players.Bob.class)
local upper, warning
function RandomRoll(_, count) upper = count end
function print(text) warning = text end
RTC.RaidRoll()
assert(warning and not upper and not RTC.IsRaidRoll)
names.party2 = "Cal"
RTC.RaidRoll()
assert(upper == 3 and #RTC.IsRaidRoll == 3)
function IsInRaid() return true end
names = {raid1="Cal",raid2="Bob",raid3="Ada"}
list, players, complete = RTC.GetPlayerList()
assert(complete and players.Cal.rank == "<Guild / Officer>")
