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
    return TowerBattle.CounterDamage(stats, player.attributes)
end

local function criticalValue(m, p, counterRounds)
    if counterRounds == 0 then
        return assert(Result.Success(CriticalResultCode.NOT_NEEDED))
    end
    if m.hard or m.timingDamage ~= nil then
        return assert(Result.Success(CriticalResultCode.UNKNOWN))
    end
    -- Ludork displays the absolute ATK needed to eliminate one more counter round.
    -- When the hero cannot deal damage yet, show the first ATK that can hit.
    local attack = m.defense - p.NEAR_AT
    if counterRounds ~= nil then
        attack = m.defense + math.ceil(math.ceil(m.hp / counterRounds) / p.HITS)
    end
    return assert(Result.Success(CriticalResultCode.VALUE, { value = attack }))
end

---@diagnostic disable-next-line: unused, Gameplay Ability override
function MotaBattleAbility:calculate(abilitySystem, eventData)
    local enemy = abilitySystem:getOwner()
    local player = assert(eventData.target)
    local damage, m, rounds = TowerBattle.Estimate(enemy, player)
    local code = BattleResultCode.WIN
    if rounds == nil and m.timingDamage == nil then
        code = BattleResultCode.CANNOT_DAMAGE
    elseif damage ~= nil and damage >= player.attributes.HP then
        code = BattleResultCode.LETHAL_COUNTER_DAMAGE
    end
    return assert(Result.Success(code, {
            damage = damage,
            handbookDefense = m.handbookDefense,
            critical = criticalValue(m, player.attributes, rounds),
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

function MotaBattleAbility.CalculateCriticalValue(enemy, player)
    local _, m, rounds = TowerBattle.Estimate(enemy, player)
    return criticalValue(m, player.attributes, rounds)
end

return class(MotaBattleAbility, Ability)
