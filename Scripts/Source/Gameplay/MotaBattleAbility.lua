local GlobalCore = require("GlobalCore")
local BattleResultCode = require("Enums.BattleResultCode")
local CriticalResultCode = require("Enums.CriticalResultCode")
local TowerBattle = require("Source.Gameplay.TowerBattle")

local Ability = GlobalCore.GameplayAbility
local Result = GlobalCore.GameplayAbilityResult

---@class Source.Gameplay.MotaBattleAbility
local MotaBattleAbility = {
    id = "Ability.Combat.MotaBattle"
}

function MotaBattleAbility:init()
    Ability.init(self, {})
    self.id = MotaBattleAbility.id
end

function MotaBattleAbility.CalculateDamagePerRound(enemy, player)
    local stats = TowerBattle.Stats(enemy, player, false)
    local difference = stats.attack - player.attributes.DEF
    ---@type number
    local damage = 0
    if stats.magic then
        damage = stats.attack
    elseif difference >= -player.attributes.NEAR_DF then
        damage = math.max(1, difference)
    end
    return damage * stats.hits
end

---@diagnostic disable-next-line: unused, Gameplay Ability override
function MotaBattleAbility:calculate(abilitySystem, eventData)
    local enemy = abilitySystem:getOwner()
    local player = assert(eventData.target)
    local damage, m = TowerBattle.Estimate(enemy, player)
    local code = damage >= player.attributes.HP and BattleResultCode.LETHAL_COUNTER_DAMAGE or BattleResultCode.WIN
    -- The SWF uses a numeric sentinel for an opponent whose armour cannot be pierced.
    return assert(Result.Success(code, {
            damage = damage,
            playerAttack = {
                attackerATK = player.attributes.ATK,
                defenderDEF = m.defense,
                hitCount = player.attributes.HITS
            },
            enemyAttack = { attackerATK = m.attack, defenderDEF = player.attributes.DEF, hitCount = m.hits }
        }))
end

function MotaBattleAbility:activate(abilitySystem, eventData)
    return self:calculate(abilitySystem, eventData)
end

function MotaBattleAbility.CalculateCriticalValue()
    return assert(Result.Success(CriticalResultCode.NOT_NEEDED))
end

return class(MotaBattleAbility, Ability)
