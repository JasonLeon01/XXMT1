---@meta Source.MapActors.TowerKeyBuyer
---@class Source.MapActors.TowerKeyBuyer: Source.MapActors.ConditionalActor
---@field sellPrices table<string, integer>
local KeyBuyer = {}
---@return Source.Windows.WindowShop.BuybackTerms
function KeyBuyer:getTerms() end
function KeyBuyer:onCreate() end
function KeyBuyer:onDestroy() end
return KeyBuyer
