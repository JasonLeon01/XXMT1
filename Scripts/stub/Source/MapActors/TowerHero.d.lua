---@meta Source.MapActors.TowerHero

---@class Source.MapActors.TowerHero: Source.MapActors.Player.Player
---@field _lastCell sf.Vector2i?
---@field _walkTime number?
local TowerHero = {}

---@return sf.Vector2i?
function TowerHero:_getContinueMoveOffset() end

---@param delta number
function TowerHero:onFixedTick(delta) end

---@param delta number
function TowerHero:onLateTick(delta) end

return TowerHero
