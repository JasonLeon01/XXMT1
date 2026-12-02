---@meta Source.MapActors.TowerNPC

---@class Source.MapActors.TowerNPC: Source.MapActors.ConditionalActor
---@field encounter  string
---@field _operation Engine.AsyncOperation?
---@field _nextPage  (fun(result: any))?
local TowerNPC = {}

---@param operation Engine.AsyncOperation
---@param nextPage? fun(result: any)
function TowerNPC:awaitPage(operation, nextPage) end

---@param delta number
function TowerNPC:onTick(delta) end

---@param other Engine.Actor[]
function TowerNPC:onOverlap(other) end

---@param other Engine.Actor[]
function TowerNPC:onCollision(other) end

return TowerNPC
