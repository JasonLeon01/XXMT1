local ConditionalActor = require("Source.MapActors.ConditionalActor")
local Pickup = require("Source.Utils.Pickup")
local TowerCells = require("Source.Gameplay.TowerCells")

---@class Source.MapActors.TowerPickup
local TowerPickup = {
    tileCode = 56,
    collisionEnabled = true
}

---@type table<integer, string?>
local keyIds = { [56] = "KEY_Y", [57] = "KEY_B", [58] = "KEY_R" }
---@type integer[]
local attackGains = { 8, 16, 30, 40, 50 }
---@type integer[]
local defenseGains = { 7, 13, 22, 35, 50 }

---@param player Source.MapActors.Player.Player
---@param tile   integer
---@param scene  Source.Scenes.SceneMap.SceneMap
local function apply(player, tile, scene)
    local key = keyIds[tile]
    if key then
        player:addItem(key, 1)
    elseif tile == 59 then
        player:addAttr("ATK", 2)
    elseif tile == 60 then
        player:addAttr("DEF", 2)
    elseif tile == 61 or tile == 62 then
        player:addAttr("HP", tile == 61 and 150 or 400)
    elseif tile == 63 then
        if player:getAttr("STATUS") == 2 then
            for _, pair in ipairs({ { "ATK", "LOST_AT" }, { "DEF", "LOST_DF" }, { "MISS", "LOST_MISS" } }) do
                player:addAttr(pair[1], player:getAttr(pair[2]))
                player:setAttr(pair[2], 0)
            end
            player:setAttr("STATUS", 0)
        end
    elseif tile == 64 then
        if player:getAttr("STATUS") == 1 then
            player:setAttr("STATUS", 0)
        end
    elseif tile >= 65 and tile <= 69 then
        player:addAttr("ATK", assert(attackGains[tile - 64]))
        player:addAttr("NEAR_AT", (tile - 64) * 10)
        player:setAttr("ATTACK_STYLE", 20)
    elseif tile >= 70 and tile <= 74 then
        player:addAttr("DEF", assert(defenseGains[tile - 69]))
        player:addAttr("NEAR_DF", -5)
    elseif tile == 75 then
        player:addAttr("GOLD", 200)
    elseif tile == 76 then
        for _, keyId in pairs(keyIds) do
            player:addItem(keyId, 1)
        end
    elseif tile == 77 then
        scene:getGameInstance():setVariable("Pickaxe", 1)
    elseif tile == 78 then
        local instance = scene:getGameInstance()
        instance:setVariable("TowerGemPickaxes", instance:getVariable("TowerGemPickaxes") + 1)
    elseif tile == 79 then
        scene:getGameInstance():setVariable("TowerIceCharm", 1)
    elseif tile == 80 then
        scene:getGameInstance():setVariable("towerSwordCharges", 5)
    elseif tile == 81 then
        player:addAttr("LIFE", 1)
    elseif tile == 82 or tile == 88 then
        player:addAttr("MISS", tile == 82 and 3 or 1)
    elseif tile == 83 then
        player:addAttr("LEVEL", 1)
        player:addAttr("HP", 400)
        player:addAttr("ATK", 5)
        player:addAttr("DEF", 5)
    elseif tile >= 84 and tile <= 86 then
        TowerCells.ChooseBadge(scene, player, tile)
    elseif tile == 87 then
        player:addAttr("HP", player:getAttr("HP"))
    else
        error("Unknown tower pickup frame: " .. tostring(tile))
    end
end

function TowerPickup:onCollision(other)
    Pickup.HandleCollision(self, other, super(TowerPickup, self).onCollision, function (player, _instance, scene)
        apply(player, self.tileCode, scene)
        -- Consumables are applied on contact and share a record across every
        -- occurrence of their SWF tile, without inserting a backpack item.
        local itemID = keyIds[self.tileCode] or "TowerPickup." .. self.tileCode
        Pickup.ShowFirstAcquisition(scene, itemID, "TOWER_PICKUP_" .. self.tileCode)
    end)
end

return class(TowerPickup, ConditionalActor)
