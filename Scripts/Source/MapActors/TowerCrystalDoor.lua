local DoorBase = require("Source.MapActors.DoorBase")
local Player = require("Source.MapActors.Player")
local MapPath = require("Global.Utils.MapPath")
local TowerCells = require("Source.Gameplay.TowerCells")

---@class Source.MapActors.TowerCrystalDoor: Source.MapActors.DoorBase.DoorBase
local TowerCrystalDoor = {}

-- Sprite 596 tests the *current tile frame*, so replacing a monster with an
-- item or green slime still blocks the door. Coordinates here are zero-based.
local guardCells = {
    Main_12 = { { 9, 7 }, { 10, 7 }, { 9, 8 }, { 10, 8 } },
    Basement_11 = { { 8, 4 }, { 10, 4 } },
    Basement_12 = { { 6, 3 }, { 8, 3 } },
    Basement_18 = { { 0, 0 }, { 0, 10 }, { 10, 0 }, { 10, 10 } }
}

function TowerCrystalDoor:onCollision(other)
    if self.opening or self:isDestroyed() then return end
    local map = self:getMap()
    ---@cast map GameMap?
    if map == nil then return end
    local player = Player.MeetPlayer(other, map:getPlayer())
    if player == nil then return end
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    local instance = scene:getGameInstance()
    local floor = MapPath.BasenameWithoutExtension(assert(instance:getCurrentMapPath()))
    if floor == "Basement_22" then
        local count = instance:getVariable("TowerGemPickaxes")
        if count <= 0 then return end
        instance:setVariable("TowerGemPickaxes", count - 1)
    else
        local cells = guardCells[floor]
        if cells == nil then return end
        for _, cell in ipairs(cells) do
            if not TowerCells.IsBareFloor(map, sf.Vector2i.new(cell[1], cell[2]), player) then return end
        end
    end
    self:openDoor()
end

return class(TowerCrystalDoor, DoorBase)
