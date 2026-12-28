RTC.DB = {LootTracker={Enable=true,TrackSolo=true,Rarity={},ItemType={},NbLoots=2}}
RTC.whitelist = {["123"]=true}
RollTrackerForeverLoot = {}
function IsInRaid() return false end
function IsInGroup() return false end
function time() return 12345 end
function RTC.GetPlayerList() return {}, {Ada={class="MAGE"}} end
local pending, csv, row
Item = {}
function Item:CreateFromItemLink(link)
    assert(link == "|Hitem:123:0|h[Boots]|h")
    return self
end
function Item:IsItemEmpty() return false end
function Item:ContinueOnItemLoad(fn) pending = fn end
function C_Item.GetItemInfo(link)
    return "Boots",link,3,60,nil,nil,nil,nil,nil,1234,100,4
end
function RTC.CSVList_AddItem(loot) csv = loot end
function RTC.LootList_AddItem(loot) row = loot end
function RTC.UpdateLootList() end
local text = "|cff0070dd|Hitem:123:0|h[Boots]|h|rx2"
RTC.AddLoot("Ada", "not an item")
assert(not pending)
RTC.AddLoot("Ada", text)
assert(pending and #RollTrackerForeverLoot == 0)
pending()
assert(csv == row and row == RollTrackerForeverLoot[1])
assert(row.ItemCount == 2 and row.itemType == 4 and row.class == "MAGE")
RTC.AddLoot("Ada", text)
RollTrackerForeverLoot = {}
pending()
assert(#RollTrackerForeverLoot == 0)
local clicked
function SetItemRef(link, _, button) clicked = link .. button end
function tContains() return false end
local frame = {SetHyperlinksEnabled=function() end, SetScript=function(self,k,v) self[k]=v end}
upvalue(RTC.Init, "initHyperlink")(frame)
frame:OnHyperlinkClick("item:123:0",text,"LeftButton")
assert(clicked == "item:123:0LeftButton")
