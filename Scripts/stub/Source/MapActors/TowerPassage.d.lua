---@meta Source.MapActors.TowerPassage

---@class Source.MapActors.TowerPassage: Source.MapActors.Teleporter.Teleporter
---@field destinationMap   string
---@field landing          sf.Vector2i
---@field requiredVariable string
local TowerPassage = {}

---@param other Engine.Actor[]
function TowerPassage:onOverlap(other) end

return TowerPassage
