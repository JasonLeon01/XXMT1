local Item = require("Enums.GeneralData.Item")

local TowerInventory = {}

local projectedConditions = { Pickaxe = Item.TowerPickaxe, TowerMysticKey = Item.TowerMysticKey }
local toolIDs = { Door = Item.TowerDoorSpell, Sword = Item.TowerSwordProof }
local seals = { INTTER = Item.TowerSageSeal, KING = Item.TowerCrownSeal, BRAVE = Item.TowerBraveSeal }
local proofs = { INTTER = Item.TowerSageProof, KING = Item.TowerCrownProof, BRAVE = Item.TowerBraveProof }
local pickupIDs = {
    [56] = Item.KEY_Y, [57] = Item.KEY_B, [58] = Item.KEY_R, [77] = Item.TowerPickaxe,
    [78] = Item.TowerGemPickaxe, [79] = Item.TowerIceCharm, [80] = Item.TowerSwordProof, [81] = Item.TowerCross,
    [84] = Item.TowerSageSeal, [85] = Item.TowerCrownSeal, [86] = Item.TowerBraveSeal
}

function TowerInventory.ToolID(kind)
    return toolIDs[kind]
end

function TowerInventory.RetainsEmpty(itemID)
    return itemID == Item.TowerDoorSpell or itemID == Item.TowerSwordProof
end

function TowerInventory.PickupID(tile)
    return pickupIDs[tile]
end

function TowerInventory.SealID(attribute)
    return seals[attribute]
end

function TowerInventory.ProofID(attribute)
    return proofs[attribute]
end

function TowerInventory.HasEmblem(player)
    for attr, seal in pairs(seals) do
        if player:hasItem(seal) or player:hasItem(proofs[attr]) then return true end
    end
    return false
end

function TowerInventory.SetCount(player, itemID, amount)
    local current = player:getItemCount(itemID)
    if current > amount then
        player:removeItem(itemID, current - amount)
    elseif current < amount or not player:hasItem(itemID) then
        player:addItem(itemID, amount - current)
    end
end

-- These two game variables drive existing ConditionalActor and passage
-- Blueprints. Project them from the active player's inventory, including on
-- map creation/restore, and omit them from the saved variable dictionary.
function TowerInventory.RefreshConditions(instance)
    local player = instance:getPlayer()
    if player == nil then return end
    for name, id in pairs(projectedConditions) do
        local value = player:hasItem(id) and 1 or 0
        if instance:getVariable(name) ~= value then instance:setVariable(name, value) end
    end
end

function TowerInventory.SavedVariables(variables)
    local values = copy(variables)
    values.Pickaxe = nil
    values.TowerMysticKey = nil
    return values
end

-- v1 stores communal tools in variables and passive equipment in player
-- attributes. Only the active player inherits the former. A zero tool count
-- represents ownership; -1 means that the tool has never been acquired.
function TowerInventory.UpgradeSave(old)
    local data = copy(old)
    data.version = 2
    data.variables = copy(old.variables)
    data.players = copy(old.players)
    data.obtainedItems = copy(old.obtainedItems)
    local grants = {
        Pickaxe = Item.TowerPickaxe, TowerGemPickaxes = Item.TowerGemPickaxe, TowerIceCharm = Item.TowerIceCharm,
        TowerMysticKey = Item.TowerMysticKey, towerDoorCharges = Item.TowerDoorSpell, towerSwordCharges = Item.TowerSwordProof
    }
    for key, previous in pairs(old.players) do
        local saved = copy(previous)
        saved.attr = copy(previous.attr)
        saved.items = copy(previous.items)
        local function carry(id, value)
            if saved.items[id] == nil and value ~= nil and (value > 0 or (value == 0 and TowerInventory.RetainsEmpty(id))) then
                saved.items[id] = value
            end
        end
        carry(Item.TowerCross, saved.attr.LIFE)
        carry(Item.TowerMagicAmulet, saved.attr.BETTER_DF)
        saved.attr.LIFE, saved.attr.BETTER_DF = nil, nil
        for attr, seal in pairs(seals) do
            local rank = saved.attr[attr] or 0
            if rank > 0 then carry(rank < 1 and seal or proofs[attr], 1) end
        end
        if key == old.playerKeys[1] then
            for name, id in pairs(grants) do carry(id, old.variables[name]) end
        end
        data.players[key] = saved
    end
    for name in pairs(grants) do data.variables[name] = nil end
    local seen = data.obtainedItems
    for tile, id in pairs(pickupIDs) do
        local key = "TowerPickup." .. tile
        if seen[key] then seen[id], seen[key] = true, nil end
    end
    for key, id in pairs({
        TowerDoorGift = Item.TowerDoorSpell, TOWER_SAGE_CERTIFIED = Item.TowerSageProof,
        TOWER_CROWN_CERTIFIED = Item.TowerCrownProof, TOWER_BRAVE_CERTIFIED = Item.TowerBraveProof
    }) do
        if seen[key] then seen[id], seen[key] = true, nil end
    end
    return data
end

return TowerInventory
