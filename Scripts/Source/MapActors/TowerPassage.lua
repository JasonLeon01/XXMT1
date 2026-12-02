local Player = require("Source.MapActors.Player")
local Teleporter = require("Source.MapActors.Teleporter")

---@class Source.MapActors.TowerPassage
local TowerPassage = {}
TowerPassage.destinationMap = ""
TowerPassage.landing = sf.Vector2i.new(0, 0)
TowerPassage.requiredVariable = ""

function TowerPassage:onOverlap(other)
    local map = self:getMap()
    ---@cast map GameMap?
    if map == nil or Player.MeetPlayer(other, map:getPlayer()) == nil then
        return
    end
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    if self.requiredVariable ~= "" and scene:getGameInstance():getVariable(self.requiredVariable) ~= 1 then
        return
    end
    self:goToMap(self.destinationMap, self.landing, true)
end

return class(TowerPassage, Teleporter)
