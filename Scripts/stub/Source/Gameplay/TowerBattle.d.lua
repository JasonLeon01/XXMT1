---@meta Source.Gameplay.TowerBattle

---@class Source.Gameplay.TowerBattle.Monster
---@field id               integer
---@field hp               number
---@field attack           number
---@field defense          number
---@field handbookDefense integer
---@field miss             number
---@field hits             integer
---@field crit             number
---@field style            integer
---@field poison           number
---@field weak             number
---@field magic            boolean
---@field hard             boolean
---@field timingDamage     integer?
---@field armorBreakImmune boolean
---@field counterImmune    boolean

---@class Source.Gameplay.TowerBattle.State
---@field player    Source.MapActors.Player.Player
---@field monster   Source.Gameplay.TowerBattle.Monster
---@field heroTurn  boolean
---@field remaining integer
---@field hp        number
---@field attack    number
---@field defense   number
---@field miss      number
---@field energy    number
---@field charge    boolean?
---@field pierce    boolean?
---@field phase     string
---@field status    integer

local TowerBattle = {}

---@param enemy    Source.MapActors.Enemy
---@param player   Source.MapActors.Player.Player
---@param handbook boolean
---@return Source.Gameplay.TowerBattle.Monster
function TowerBattle.Stats(enemy, player, handbook) end

---@param monster Source.Gameplay.TowerBattle.Monster
---@param playerAttributes Source.Configs.GeneralDataTypes.PlayerAttributeSet
---@return number
function TowerBattle.CounterDamage(monster, playerAttributes) end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return number? damage, Source.Gameplay.TowerBattle.Monster monster, integer? counterRounds
function TowerBattle.Estimate(enemy, player) end

---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
---@return Source.Gameplay.TowerBattle.State
function TowerBattle.New(enemy, player) end

---@param state Source.Gameplay.TowerBattle.State
---@param roll? fun(limit: integer): integer
---@return string?, integer?
function TowerBattle.Strike(state, roll) end

---@param state Source.Gameplay.TowerBattle.State
---@return string
---@return boolean? revived
function TowerBattle.AfterStrike(state) end

---@param state   Source.Gameplay.TowerBattle.State
---@param outcome string
function TowerBattle.Settle(state, outcome) end

return TowerBattle
