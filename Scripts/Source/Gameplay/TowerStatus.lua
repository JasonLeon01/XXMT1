local TowerStatus = { NORMAL = 0, POISON = 1, WEAK = 2, WEAKENING = 3 }

local losses = { ATK = "LOST_AT", DEF = "LOST_DF", MISS = "LOST_MISS" }

function TowerStatus.ApplyWeakness(player)
    if player:getAttr("STATUS") == TowerStatus.WEAK then return end
    ---@type table<string, number>
    local changes = { STATUS = TowerStatus.WEAK }
    for attr, loss in pairs(losses) do
        local current = player:getAttr(attr)
        local penalty = current - math.floor(current / 2 + 0.5)
        changes[attr] = player:getAttr(attr, true) - penalty
        changes[loss] = penalty
    end
    player:getAbilitySystemComponent():setNumericAttributeBases(changes)
end

function TowerStatus.CureWeakness(player)
    local status = player:getAttr("STATUS")
    if status ~= TowerStatus.WEAK and status ~= TowerStatus.WEAKENING then return end
    ---@type table<string, number>
    local changes = { STATUS = TowerStatus.NORMAL }
    for attr, loss in pairs(losses) do
        changes[attr] = player:getAttr(attr, true) + player:getAttr(loss, true)
        changes[loss] = 0
    end
    player:getAbilitySystemComponent():setNumericAttributeBases(changes)
end

return TowerStatus
