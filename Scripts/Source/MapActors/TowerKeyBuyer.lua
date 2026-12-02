local ConditionalActor = require("Source.MapActors.ConditionalActor")
local SageShopVisibility = require("Source.Utils.SageShopVisibility")

---@class Source.MapActors.TowerKeyBuyer
local KeyBuyer = {}
KeyBuyer.sellPrices = {}

function KeyBuyer:getTerms()
    return { prices = self.sellPrices, name = "TOWER_KEY_BUYER", description = "FLASH_TEXT_1446" }
end

function KeyBuyer:onCreate()
    super(KeyBuyer, self).onCreate()
    SageShopVisibility.Observe(self, false)
end

function KeyBuyer:onDestroy()
    SageShopVisibility.Forget(self)
    super(KeyBuyer, self).onDestroy()
end

return class(KeyBuyer, ConditionalActor)
