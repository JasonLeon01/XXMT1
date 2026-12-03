local ConditionalActor = require("Source.MapActors.ConditionalActor")

---@class Source.MapActors.TowerServiceShop
local ServiceShop = {}
ServiceShop.service = ""

-- These offers retain the transaction rules behind Flash's displayed prices.
-- Button 1450 advertises $200, accepts a poisoned hero with $70, and debits $100.
local rules = {
    Doctor = {
        action = {
            label = "DEPTH_CURE",
            leave = "TOWER_LEAVE",
            available = function (player)
                return player:getAttr("STATUS") == 1 and player:getAttr("GOLD", true) >= 70
            end,
            perform = function (player)
                player:getAbilitySystemComponent():setNumericAttributeBases({
                    STATUS = 0,
                    GOLD = player:getAttr("GOLD", true) - 100
                })
            end
        }
    },
    DoorRecharge = {
        action = {
            label = "DEPTH_REFILL",
            leave = "DEPTH_SKIP",
            available = function (player) return player:getAttr("GOLD", true) >= 150 end,
            perform = function (player)
                local map = assert(player:getMap())
                ---@cast map GameMap
                local scene = map:getScene()
                ---@cast scene Source.Scenes.SceneMap.SceneMap
                local instance = scene:getGameInstance()
                instance:setVariable("towerDoorCharges", instance:getVariable("towerDoorCharges") + 1)
                player:addAttr("GOLD", -150)
            end
        }
    },
    BasementExpShrine = { levelBonus = { HP = 600, ATK = 10, DEF = 10 } }
}

function ServiceShop:getTerms()
    return assert(rules[self.service], "Unknown basement shop service: " .. self.service)
end

return class(ServiceShop, ConditionalActor)
