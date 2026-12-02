---@meta Source.Gameplay.MotaBattleAbility

---@class Source.Gameplay.MotaBattleData
---@field damage       number?
---@field critical     Source.Gameplay.MotaCriticalResult
---@field handbookDefense integer
---@field playerAttack table<string, integer>
---@field enemyAttack  table<string, integer>

---@class Source.Gameplay.MotaBattleResult: GlobalCore.GameplayAbilityResult
---@field code Enums.BattleResultCode
---@field data Source.Gameplay.MotaBattleData

---@class Source.Gameplay.MotaCriticalResult: GlobalCore.GameplayAbilityResult
---@field code Enums.CriticalResultCode
---@field data { value?: integer }

---@class Source.Gameplay.MotaBattleAbility: GlobalCore.GameplayAbility
---@field id  string
---@field new fun(): Source.Gameplay.MotaBattleAbility
local MotaBattleAbility = {}

---@param abilitySystem GlobalCore.AbilitySystemComponent
---@param eventData     GlobalCore.GameplayEventData
---@return Source.Gameplay.MotaBattleResult
function MotaBattleAbility:calculate(abilitySystem, eventData) end

---@param abilitySystem GlobalCore.AbilitySystemComponent
---@param eventData     GlobalCore.GameplayEventData
---@return Source.Gameplay.MotaBattleResult
function MotaBattleAbility:activate(abilitySystem, eventData) end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return number
function MotaBattleAbility.CalculateDamagePerRound(enemy, player) end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return Source.Gameplay.MotaCriticalResult
function MotaBattleAbility.CalculateCriticalValue(enemy, player) end

return MotaBattleAbility
