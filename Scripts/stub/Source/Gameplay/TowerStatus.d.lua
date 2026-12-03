---@meta Source.Gameplay.TowerStatus

---@class Source.Gameplay.TowerStatus
---@field NORMAL integer
---@field POISON integer
---@field WEAK integer
---@field WEAKENING integer
local TowerStatus = {}

---@param player Source.MapActors.Player.Player
function TowerStatus.ApplyWeakness(player) end

---@param player Source.MapActors.Player.Player
function TowerStatus.CureWeakness(player) end

return TowerStatus
