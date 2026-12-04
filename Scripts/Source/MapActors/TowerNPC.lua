local Item = require("Enums.GeneralData.Item")
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local ConditionalActor = require("Source.MapActors.ConditionalActor")
local Player = require("Source.MapActors.Player")
local Pickup = require("Source.Utils.Pickup")
local GameSystem = require("Source.System")

---@class Source.MapActors.TowerNPC
local TowerNPC = {}
TowerNPC.encounter = ""
TowerNPC.collisionEnabled = true

local function removeActor(actor, scene)
    scene:recordDestroyedActor(actor)
    actor:destroy()
end

-- Flash advances these pages from an Enter button on the dialogue timeline.
-- Wait for Ludork's dialogue operation before awarding items or removing the NPC.
---@param operation Engine.AsyncOperation
---@param nextPage? fun(result: any)
function TowerNPC:awaitPage(operation, nextPage)
    self._operation = operation
    self._nextPage = nextPage
    self:setTickable(true, false)
end

local function textKey(symbol)
    if Class.isInstance(symbol, "number") then
        return "FLASH_TEXT_" .. symbol
    end
    return symbol
end

function TowerNPC:speakPages(scene, pages, speakerActor, complete)
    ---@param index integer
    local function page(index)
        ---@type Source.MapActors.TowerNPC.Page?
        local entry = pages[index]
        if entry == nil then
            if complete ~= nil then
                complete()
            end
            return
        end
        local speaker = entry.speaker == "FLASH_TEXT_1475" and scene:getPlayer() or speakerActor
        local operation = scene:showMessage(entry.speaker, textKey(entry.text), speaker)
        self:awaitPage(operation, function () page(index + 1) end)
    end
    page(1)
end

function TowerNPC:onTick(_delta)
    if self._operation == nil then
        return
    end
    local status = self._operation:getStatus()
    if status == Engine.AsyncOperation.PENDING then
        return
    end
    local operation, nextPage = self._operation, self._nextPage
    self._operation, self._nextPage = nil, nil
    self:setTickable(false, false)
    if status == Engine.AsyncOperation.COMPLETED and nextPage ~= nil then
        nextPage(operation:getResult())
    end
end

local function message(actor, scene, speaker, text, after, speakerActor)
    local operation = scene:showMessage("{" .. speaker .. "}", "{" .. text .. "}", speakerActor or actor)
    actor:awaitPage(operation, after)
end

local function upgradeCrown(actor, scene, player)
    message(actor, scene, "TOWER_ELDER", "TOWER_SHAPE_1563", function ()
        player:setAttr("KING", 20)
        Pickup.ShowFirstAcquisition(scene, "TowerCrownAmplifier", "TOWER_CROWN_UPGRADE")
    end)
end

local function offer(actor, scene, player, speaker, text, price, changes, tip, permanent)
    local function choose()
        -- The source displays the question above two options in a single panel.
        local options = { "{TOWER_ACCEPT}", "{TOWER_LEAVE}" }
        if permanent then
            options = { "{TOWER_BUY}", "{TOWER_DECLINE}" }
        end
        local operation = scene:showDialogueChoice(
            "{" .. speaker .. "}", "{" .. text .. "}", options, actor, true, permanent and 24 or nil, true
        )
        actor:awaitPage(operation, function (index)
            if index ~= 0 then
                return
            end
            local gold = player:getAttr("GOLD", true)
            if gold < price then
                GlobalCore.AudioManager.playSound(GameSystem.GetBuzzerSE())
                choose()
                return
            end
            local bases = { GOLD = gold - price }
            for attr, delta in pairs(changes) do
                bases[attr] = player:getAttr(attr, true) + delta
            end
            player:getAbilitySystemComponent():setNumericAttributeBases(bases)
            GlobalCore.AudioManager.playSound(permanent and GameSystem.GetGetSE() or GameSystem.GetShopSE())
            if not permanent then
                removeActor(actor, scene)
            end
            if tip then
                local itemID = permanent and "TowerBraveAmplifier" or "TowerPickup.59"
                Pickup.ShowFirstAcquisition(scene, itemID, tip)
            end
        end)
    end
    choose()
end

local function grantItem(actor, scene, player, item, messageKey, pickupKey)
    message(actor, scene, "TOWER_TEXT_1471", messageKey, function ()
        player:addItem(item, 1)
        removeActor(actor, scene)
        Pickup.ShowFirstAcquisition(scene, item, pickupKey)
    end)
end

---@param actor Source.MapActors.TowerNPC
---@param other Engine.Actor[]
local function interact(actor, other)
    if actor._operation ~= nil then
        return
    end
    local map = actor:getMap()
    ---@cast map GameMap?
    local player = map ~= nil and Player.MeetPlayer(other, map:getPlayer()) or nil
    if player == nil then
        return
    end
    ---@cast map GameMap
    local scene = map:getScene()
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    local instance = scene:getGameInstance()
    local event = actor.encounter
    if event == "RescueThief" and not player:hasItem(Item.TowerPickaxe) then return end
    if event == "Entrance" then
        message(actor, scene, "TOWER_TEXT_1475", "TOWER_TEXT_1489", nil, player)
        instance:setVariable("TowerIntroSeen", 1)
    elseif event == "EntranceMerchant" then
        if player:getAttr("BRAVE") == 1 and player:getAttr("LEVEL") >= 20 then
            offer(
                actor, scene, player, "TOWER_TEXT_1490", "TOWER_SHAPE_1551", 500, { HITS = 1, BRAVE = 1 },
                "TOWER_BRAVE_UPGRADE", true
            )
        else
            message(actor, scene, "TOWER_TEXT_1490", "TOWER_TEXT_1491")
        end
    elseif event == "EmblemMerchant" then
        message(actor, scene, "TOWER_TEXT_1456", "TOWER_TEXT_1458", function ()
            message(actor, scene, "TOWER_TEXT_1456", "TOWER_TEXT_1461")
        end)
    elseif event == "TowerElder" then
        if player:getAttr("KING") == 10 and player:getAttr("LEVEL") >= 20 then
            upgradeCrown(actor, scene, player)
        else
            message(actor, scene, "TOWER_ELDER", "TOWER_TEXT_1494")
        end
    elseif event == "PickaxeMerchant" then
        message(actor, scene, "TOWER_TEXT_1456", "TOWER_TEXT_1463")
    elseif event == "Healing" then
        offer(actor, scene, player, "TOWER_TEXT_1496", "TOWER_TEXT_1497", 15, { HP = 200 })
    elseif event == "TwoGems" then
        offer(actor, scene, player, "TOWER_GEM_MERCHANT", "TOWER_TEXT_1467", 40, { ATK = 4 }, "TOWER_TWO_GEMS")
    elseif event == "MirrorElder" then
        grantItem(actor, scene, player, "EnemyBook", "TOWER_TEXT_1472", "TOWER_MIRROR")
    elseif event == "FeatherElder" then
        grantItem(actor, scene, player, "Teleport", "TOWER_TEXT_1492", "TOWER_FEATHER")
    elseif event == "RescueThief" then
        message(actor, scene, "TOWER_THIEF", "TOWER_SHAPE_1502", function ()
            local shop = map:getActorByTag("{TOWER_THIEF}")
            if shop ~= nil then
                removeActor(shop, scene)
            end
            player:removeItem(Item.TowerPickaxe, 1)
            instance:setVariable("TowerThiefMet", 1)
            removeActor(actor, scene)
        end)
    end
end

function TowerNPC:onOverlap(other)
    if self.encounter == "Entrance" then
        interact(self, other)
    end
end

function TowerNPC:onCollision(other)
    if self.encounter ~= "Entrance" then
        interact(self, other)
    end
end

return class(TowerNPC, ConditionalActor)
