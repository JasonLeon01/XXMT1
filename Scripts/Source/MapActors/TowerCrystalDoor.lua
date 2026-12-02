local DoorBase = require("Source.MapActors.DoorBase")
local Player = require("Source.MapActors.Player")
local MapPath = require("Global.Utils.MapPath")
local TowerCells = require("Source.Gameplay.TowerCells")

---@class Source.MapActors.TowerCrystalDoor: Source.MapActors.DoorBase.DoorBase
local TowerCrystalDoor = {}

function TowerCrystalDoor:onCollision(other)
    if self.opening or self:isDestroyed() then return end
    local map = self:getMap()
    ---@cast map GameMap?
    if map == nil then return end
    local player = Player.MeetPlayer(other, map:getPlayer())
    if player == nil then return end
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    local path = assert(scene:getGameInstance():getCurrentMapPath())
    if MapPath.BasenameWithoutExtension(path) ~= "Main_12" then return end
    -- Sprite 596, frame 2 checks all four cells, not merely four kills.
    for y = 7, 8 do
        for x = 9, 10 do
            if not TowerCells.IsBareFloor(map, sf.Vector2i.new(x, y), player) then return end
        end
    end
    self:openDoor()
end

return class(TowerCrystalDoor, DoorBase)
