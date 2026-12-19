local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local MotaEventKey = require("Enums.MotaEventKey")
local GameplayScene = require("Source.Gameplay.GameplayScene")

local Visibility = {}
---@type table<Engine.Actor, boolean>
local shops = setmetatable({}, { __mode = "k" })
local subscription

local function qualified(player)
    return player:getAttr("INTTER") == 80 and player:getAttr("LEVEL") >= 35
end

local function onRankChanged(payload)
    if payload.name ~= "INTTER" and payload.name ~= "LEVEL" then
        return
    end
    local scene = GlobalCore.SceneManager.getScene()
    if not Class.isInstance(scene, GameplayScene) then
        return
    end
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    if scene:getPlayer() ~= payload.owner then
        return
    end
    local currentMap = scene:getGameMap()
    local eligible = qualified(payload.owner)
    for actor, showUpgrade in pairs(shops) do
        if actor:isDestroyed() or actor:getMap() ~= currentMap then
            shops[actor] = nil
        else
            actor:setVisible(eligible == showUpgrade, false)
        end
    end
end

-- One subscriber for every visit. Neither an unloaded map nor a replaced
-- player is retained by the event bus; each map owns its actual actor refs.
function Visibility.Observe(actor, showUpgrade)
    local map = assert(actor:getMap())
    ---@cast map GameMap
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    if subscription == nil then
        subscription = Engine.subscribe(MotaEventKey.AbilitySystemChanged, onRankChanged)
    end
    shops[actor] = showUpgrade
    actor:setVisible(qualified(scene:getPlayer()) == showUpgrade, false)
end

function Visibility.Forget(actor)
    shops[actor] = nil
end

return Visibility
