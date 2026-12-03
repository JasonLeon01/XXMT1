---@meta Source.Gameplay.TowerCells

local TowerCells = {}

---@param map      GameMap
---@param position sf.Vector2i
---@param player   Source.MapActors.Player.Player
---@return boolean
function TowerCells.IsBareFloor(map, position, player) end

---@param scene    Source.Scenes.SceneMap.SceneMap
---@param position sf.Vector2i
---@param tile     integer
---@param keep?    Engine.Actor
function TowerCells.Replace(scene, position, tile, keep) end

---@param scene Source.Scenes.SceneMap.SceneMap
---@param position sf.Vector2i
function TowerCells.ClearHotLava(scene, position) end

---@param scene  Source.Scenes.SceneMap.SceneMap
---@param player Source.MapActors.Player.Player
---@param tile   integer
function TowerCells.ChooseBadge(scene, player, tile) end

---@param instance Source.GameInstance.GameInstance
---@param mapPath string
---@return boolean
function TowerCells.HasUnbeatenMirror(instance, mapPath) end

---@param scene  Source.Scenes.SceneMap.SceneMap
---@param enemy  Source.MapActors.Enemy
---@param player Source.MapActors.Player.Player
function TowerCells.ClearLargeMonster(scene, enemy, player) end

return TowerCells
