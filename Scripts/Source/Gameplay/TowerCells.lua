local Engine = require("Engine")
local Data = require("Global.Data")

local TowerCells = {}
local MIRROR_BLUEPRINT = "Data.Blueprints.Tower.Monsters.BP_Monster48"

-- The Flash cell's timeline contained both terrain and occupants. Ludork
-- stores them separately; each replacement must survive map reloads in both.
function TowerCells.IsBareFloor(map, position, player)
    if map:getTerrainTile("floor", position) ~= 126 then
        return false
    end
    for _, actor in ipairs(map:getActorsByPosition(position)) do
        if actor ~= player and actor:getParent() == nil and map:getActorLayer(actor) == "default" then
            return false
        end
    end
    return true
end

function TowerCells.Replace(scene, position, tile, keep)
    local map = scene:getGameMap()
    local player = scene:getPlayer()
    for _, actor in ipairs(map:getActorsByPosition(position)) do
        if actor ~= keep and actor ~= player and actor:getParent() == nil and map:getActorLayer(actor) == "default" then
            scene:recordDestroyedActor(actor)
            actor:destroy()
        end
    end
    if map:getTerrainTile("floor", position) ~= tile then
        scene:recordTerrainDestructions("floor", map:setTerrainTiles("floor", { position }, tile))
    end
end

function TowerCells.ClearHotLava(scene, position)
    local map = scene:getGameMap()
    if map:getTerrainTile("floor", position) ~= 123 then return end
    for _, overlay in ipairs(map:getActorsByPosition(position)) do
        if map:getActorLayer(overlay) == "floor" and overlay:getMapTag():match("_BP_HotLava$") then
            scene:recordDestroyedActor(overlay)
            overlay:destroy()
        end
    end
    scene:recordTerrainDestructions("floor", map:setTerrainTiles("floor", { position }, 126))
end

function TowerCells.ChooseBadge(scene, player, tile)
    -- SWF 673/676/679, frame 2. Only the acquired emblem changes rank.
    local attribute = ({ [84] = "INTTER", [85] = "KING", [86] = "BRAVE" })[tile]
    player:setAttr(attribute, 0.1)
    for i, x in ipairs({ 0, 5, 10 }) do
        TowerCells.Replace(scene, sf.Vector2i.new(x, 1), tile == 83 + i and 126 or 93)
    end
    for i, cell in ipairs({ { 4, 6 }, { 5, 5 }, { 6, 6 } }) do
        if tile ~= 83 + i then
            TowerCells.Replace(scene, sf.Vector2i.new(cell[1], cell[2]), 93)
        end
    end
    local position = sf.Vector2i.new(5, 9)
    TowerCells.Replace(scene, position, 126)
    local _, form = player:getStandingForm()
    local overrides
    if form then
        overrides = { texturePath = "/Game/Assets/Characters/Tower/" .. form .. ".png", animatable = false }
    end
    local mirror = assert(Data.GenActorFromClassPath(MIRROR_BLUEPRINT, nil, overrides))
    mirror:setMapPosition(sf.Vector2f.new(position:unpack()))
    mirror:setMapTag("TowerBadge" .. tile .. "_Mirror")
    local map = scene:getGameMap()
    local instance = scene:getGameInstance()
    -- Persist the trial immediately. Spawning inside the pickup collision would
    -- rebuild the list of actors while the native fixed update is iterating it.
    instance:recordAddedActor(assert(instance:getCurrentMapPath()), mirror, "default")
    scene:addTimer(0, function ()
        if scene:getGameMap() == map then
            map:spawnActor(mirror, "default")
        end
    end)
end

function TowerCells.HasUnbeatenMirror(instance, mapPath)
    local defeated = instance:getDestroyedActors(mapPath)
    for _, actor in ipairs(instance:getAddedActors(mapPath)) do
        if actor.bp == MIRROR_BLUEPRINT and not table.contains(defeated, actor.tag) then
            return true
        end
    end
    return false
end

function TowerCells.ClearLargeMonster(scene, enemy, player)
    if (enemy.ID ~= "Monster01" and enemy.ID ~= "Monster02" and enemy.ID ~= "Monster03")
        or player.direction ~= Engine.Direction.UP then
        return
    end
    local origin = enemy:getMapCell()
    local size = scene:getGameMap():getSize()
    for y = math.max(0, origin.y - 2), origin.y do
        for x = math.max(0, origin.x - 1), math.min(size.x - 1, origin.x + 1) do
            TowerCells.Replace(scene, sf.Vector2i.new(x, y), 126, enemy)
        end
    end
end

return TowerCells
