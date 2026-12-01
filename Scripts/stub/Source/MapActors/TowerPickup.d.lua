---@meta Source.MapActors.TowerPickup

---@class Source.MapActors.TowerPickup: Source.MapActors.ConditionalActor
---@field tileCode integer
local TowerPickup = {}

---@param other Engine.Actor[]
function TowerPickup:onCollision(other) end

return TowerPickup
