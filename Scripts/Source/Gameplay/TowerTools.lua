local TowerInventory = require("Source.Gameplay.TowerInventory")
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local MapPath = require("Global.Utils.MapPath")
local TowerCells = require("Source.Gameplay.TowerCells")
local TowerDoorWall = require("Source.MapActors.TowerDoorWall")
local Enemy = require("Source.MapActors.Enemy")

local TowerTools = {}
local offsets = {
    [Engine.Direction.UP] = { 0, -1 },
    [Engine.Direction.DOWN] = { 0, 1 },
    [Engine.Direction.LEFT] = { -1, 0 },
    [Engine.Direction.RIGHT] = { 1, 0 },
}

local function floorKey(scene)
    return MapPath.BasenameWithoutExtension(assert(scene:getGameInstance():getCurrentMapPath()))
end

function TowerTools.Count(scene, kind)
    local player = scene:getPlayer()
    local id = TowerInventory.ToolID(kind)
    return player:hasItem(id) and player:getItemCount(id) or -1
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
    local pos = player:getMapCell()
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
    elseif kind == "Sword" then
        local floor = floorKey(scene)
        -- W is disabled throughout the true princess's chamber (SWF floor 108).
        if floor == "Magic_08" then return nil end
        if floor == "Basement_25" then
            local princess = map:getActorByTag("TowerDepthPrincess")
            if princess ~= nil and not princess:isDestroyed()
                and princess:isVisibleInHierarchy() and princess:getMapCell() == target then
                return target, princess
            end
        end
        if actor ~= nil and Class.isInstance(actor, Enemy) then
            ---@cast actor Source.MapActors.Enemy
            local id = tonumber(actor.ID:match("^Monster(%d+)$"))
            if id ~= nil
                and (id >= 4 and id <= 23 or id >= 25 and id <= 35 or id >= 38 and id <= 40 or id >= 43 and id <= 46) then
                return target, actor
            end
        end
    end
    return nil
end

function TowerTools.Use(scene, kind)
    local target, previous = TowerTools.Target(scene, kind)
    local count = TowerTools.Count(scene, kind)
    -- Button 1652 spends positive charges first. At zero, an owned sword
    -- still works on Basement 25 without changing its displayed count.
    if target == nil or count <= 0 and not (count == 0 and kind == "Sword" and floorKey(scene) == "Basement_25") then
        return false
    end
    local path = kind == "Door" and "Data.Blueprints.Tower.Doors.BP_Door50"
        or "Data.Blueprints.Tower.Monsters.BP_Monster32"
    local actor = assert(Data.GenActorFromClassPath(path))
    actor:setMapPosition(sf.Vector2f.new(target.x, target.y))
    -- Repeated casts at the same coordinate must remain distinct save records.
    local map = scene:getGameMap()
    local instance = scene:getGameInstance()
    local sequence = (instance:getVariable("towerToolSequence") or 0) + 1
    actor:setMapTag("TowerTool_" .. sequence)
    if previous ~= nil then
        scene:recordDestroyedActor(previous)
        previous:destroy()
    else
        TowerCells.ClearHotLava(scene, target)
    end
    map:spawnActor(actor, "default")
    scene:recordAddedActor(actor)
    instance:setVariable("towerToolSequence", sequence)
    if count > 0 then scene:getPlayer():removeItem(TowerInventory.ToolID(kind), 1) end
    GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/1615.mp3")
    return true
end

return TowerTools
