local Item = require("Enums.GeneralData.Item")
local TowerInventory = require("Source.Gameplay.TowerInventory")
local ConditionalActor = require("Source.MapActors.ConditionalActor")
local Pickup = require("Source.Utils.Pickup")
local TowerStatus = require("Source.Gameplay.TowerStatus")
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
        TowerStatus.CureWeakness(player)
    elseif tile == 64 then
        if player:getAttr("STATUS") == TowerStatus.POISON then
            player:setAttr("STATUS", TowerStatus.NORMAL)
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
        TowerInventory.SetCount(player, Item.TowerPickaxe, 1)
    elseif tile == 78 then
        player:addItem(Item.TowerGemPickaxe, 1)
    elseif tile == 79 then
        TowerInventory.SetCount(player, Item.TowerIceCharm, 1)
    elseif tile == 80 then
        TowerInventory.SetCount(player, Item.TowerSwordProof, 5)
    elseif tile == 81 then
        player:addItem(Item.TowerCross, 1)
    elseif tile == 82 or tile == 88 then
        player:addAttr("MISS", tile == 82 and 3 or 1)
    elseif tile == 83 then
        player:addAttr("LEVEL", 1)
        player:addAttr("HP", 400)
        player:addAttr("ATK", 5)
        player:addAttr("DEF", 5)
    elseif tile >= 84 and tile <= 86 then
        TowerInventory.SetCount(player, assert(TowerInventory.PickupID(tile)), 1)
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
        -- Inventory objects use their catalogue ID; instant bonuses share
        -- their first-acquisition record across matching map tiles.
        local itemID = TowerInventory.PickupID(self.tileCode) or "TowerPickup." .. self.tileCode
        Pickup.ShowFirstAcquisition(scene, itemID, "TOWER_PICKUP_" .. self.tileCode)
    end)
end

return class(TowerPickup, ConditionalActor)
