local Item = require("Enums.GeneralData.Item")
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Data = require("Global.Data")
local GameplayScene = require("Source.Gameplay.GameplayScene")
local TowerCells = require("Source.Gameplay.TowerCells")

local TowerFieldEffects = {}

local function playEffect(scene, player, frame)
    local animation = GlobalCore.Animation.new(Data.GetAnimation("BattleVital" .. frame), false)
    local position = player:getPosition()
    local halfCell = Engine.GetCellSize() * 0.5
    -- The me_eff child of the map hero was registered at (16,17), with the
    -- player sprite itself registered at the top-left of the tile.
    animation:setPosition(sf.Vector2f.new(position.x + halfCell, position.y + halfCell + 1))
    scene:addAnim(animation)
end

local function takeDamage(player, scene, amount)
    player:setAttr("HP", math.max(0, player:getAttr("HP", true) - amount))
    if player:getAttr("HP") == 0 and player:hasItem(Item.TowerCross) then
        player:removeItem(Item.TowerCross, 1)
        player:setAttr("HP", 2000)
        if scene ~= nil then playEffect(scene, player, 2) end
    end
end

function TowerFieldEffects.OnArrive(player, position)
    local map = player:getMap()
    ---@cast map GameMap?
    local poisoned = player:getAttr("STATUS") == 1
    local hot = map ~= nil and map:getTerrainTile("floor", position) == 123
    if not poisoned and not hot then return end

    local scene = map ~= nil and map:getScene() or nil
    if scene ~= nil and not Class.isInstance(scene, GameplayScene) then scene = nil end
    ---@cast scene Source.Scenes.SceneMap.SceneMap?
    -- Frame 184/checkpos applies poison (and its potential revival) first.
    if poisoned then takeDamage(player, scene, 5) end
    if hot and scene ~= nil then
        if player:hasItem(Item.TowerIceCharm) then
            playEffect(scene, player, 16)
            TowerCells.ClearHotLava(scene, position)
        else
            playEffect(scene, player, 11)
            takeDamage(player, scene, 50)
        end
    end
    if scene ~= nil and player:getAttr("HP") == 0 then scene:requestGameOver(player, 0) end
end

return TowerFieldEffects
