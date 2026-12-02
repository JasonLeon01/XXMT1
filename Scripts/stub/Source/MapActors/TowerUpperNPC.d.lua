---@meta Source.MapActors.TowerUpperNPC
---@class Source.MapActors.TowerUpperNPC: Source.MapActors.TowerNPC
local UpperNPC = {}
---@param other Engine.Actor[]
function UpperNPC:onOverlap(other) end
---@param other Engine.Actor[]
function UpperNPC:onCollision(other) end
function UpperNPC:onCreate() end
function UpperNPC:onDestroy() end
---@param other Engine.Actor[]
function UpperNPC:_interact(other) end
---@param scene            Source.Scenes.SceneMap.SceneMap
---@param enemy            Source.MapActors.Enemy
---@param energyOperation? Engine.AsyncOperation
function UpperNPC:onPrincessDefeated(scene, enemy, energyOperation) end
return UpperNPC
