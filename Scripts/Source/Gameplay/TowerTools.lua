local Engine = require("Engine")
local Data = require("Global.Data")
local TowerDoorWall = require("Source.MapActors.TowerDoorWall")
local Enemy = require("Source.MapActors.Enemy")

local TowerTools = {}
local chargeKeys = { Door = "towerDoorCharges", Sword = "towerSwordCharges" }
local offsets = {
    [Engine.Direction.UP] = { 0, -1 },
    [Engine.Direction.DOWN] = { 0, 1 },
    [Engine.Direction.LEFT] = { -1, 0 },
    [Engine.Direction.RIGHT] = { 1, 0 }
}

function TowerTools.Count(scene, kind)
    return scene:getGameInstance():getVariable(chargeKeys[kind]) or -1
end

---@param map    GameMap
---@param target sf.Vector2i
---@return Engine.Actor | nil
local function cellOccupant(map, target)
    -- The map's cell index returns only live, visible actors.
    for _, actor in ipairs(map:getActorsByPosition(target)) do
        if map:getActorLayer(actor) == "default" then
            return actor
        end
    end
    return nil
end

function TowerTools.Target(scene, kind)
    local player = scene:getPlayer()
    local offset = offsets[player.direction]
    if offset == nil or TowerTools.Count(scene, kind) < 0 then
        return nil
    end
    local pos = player:getMapPosition()
    local target = sf.Vector2i.new(pos.x + offset[1], pos.y + offset[2])
    if target.x < 0 or target.y < 0 or target.x >= 11 or target.y >= 11 then
        return nil
    end
    local map = scene:getGameMap()
    local actor = cellOccupant(map, target)
    if kind == "Door" then
        if actor ~= nil and Class.isInstance(actor, TowerDoorWall) then
            return target, actor
        end
        local tile = map:getTerrainTile("floor", target)
        if actor == nil and (tile == 123 or tile == 126) then
            return target
        end
    elseif actor ~= nil and Class.isInstance(actor, Enemy) then
        ---@cast actor Source.MapActors.Enemy
        local id = tonumber(actor.ID:match("^Monster(%d+)$"))
        if id ~= nil
            and (id >= 4 and id <= 23 or id >= 25 and id <= 35 or id >= 38 and id <= 40 or id >= 43 and id <= 46) then
            return target, actor
        end
    end
    return nil
end

function TowerTools.Use(scene, kind)
    local target, previous = TowerTools.Target(scene, kind)
    local count = TowerTools.Count(scene, kind)
    if target == nil or count <= 0 then
        return false
    end
    local path = kind == "Door" and "Data.Blueprints.Tower.Doors.BP_Door50"
        or "Data.Blueprints.Tower.Monsters.BP_Monster32"
    local actor = assert(Data.GenActorFromClassPath(path))
    actor:setMapPosition(target)
    -- Repeated casts at the same coordinate must remain distinct save records.
    local map = scene:getGameMap()
    local instance = scene:getGameInstance()
    local sequence = (instance:getVariable("towerToolSequence") or 0) + 1
    actor:setMapTag("TowerTool_" .. sequence)
    if previous ~= nil then
        scene:recordDestroyedActor(previous)
        previous:destroy()
    elseif map:getTerrainTile("floor", target) ~= 126 then
        scene:recordTerrainDestructions("floor", map:setTerrainTiles("floor", { target }, 126))
    end
    map:spawnActor(actor, "default")
    scene:recordAddedActor(actor)
    instance:setVariable("towerToolSequence", sequence)
    instance:setVariable(chargeKeys[kind], count - 1)
    return true
end

return TowerTools
