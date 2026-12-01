local Teleporter = require("Source.MapActors.Teleporter")
local Player = require("Source.MapActors.Player")
local MapPath = require("Global.Utils.MapPath")
local RegionDict = require("Source.Configs.RegionDict")

---@class Source.MapActors.TowerStair
local TowerStair = {}

function TowerStair:onOverlap(other)
    local map = self:getMap()
    ---@cast map GameMap?
    if map == nil or Player.MeetPlayer(other, map:getPlayer()) == nil then
        return
    end
    ---@cast map GameMap
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    local instance = scene:getGameInstance()
    local region = RegionDict[instance:getCurrentRegion()] or {}
    local current = MapPath.BasenameWithoutExtension(assert(instance:getCurrentMapPath()))
    local index = table.index(region, current)
    if index == nil then
        return
    end
    local step = self.stairDirection == "Up" and 1 or -1
    local nextMap = region[index + step]
    if nextMap ~= nil then
        self:goToMap(nextMap .. ".json", self:getMapPosition(), true)
    end
end

return class(TowerStair, Teleporter)
