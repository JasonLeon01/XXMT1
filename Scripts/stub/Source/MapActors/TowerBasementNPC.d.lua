---@meta Source.MapActors.TowerBasementNPC
---@class Source.MapActors.TowerBasementNPC: Source.MapActors.TowerNPC
local BasementNPC = {}
---@param other Engine.Actor[]
function BasementNPC:_interact(other) end
---@param other Engine.Actor[]
function BasementNPC:onCollision(other) end
---@param other Engine.Actor[]
function BasementNPC:onOverlap(other) end
return BasementNPC
