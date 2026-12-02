local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local TowerNPC = require("Source.MapActors.TowerNPC")
local Player = require("Source.MapActors.Player")
local Pickup = require("Source.Utils.Pickup")
local GameSystem = require("Source.System")
local SageShopVisibility = require("Source.Utils.SageShopVisibility")

---@class Source.MapActors.TowerUpperNPC
local UpperNPC = {}

-- The integers are the individual text symbols on shop sprite 1608. Broken-
-- apart Flash outlines have their own transcribed workbook entries.
local hero = "FLASH_TEXT_1475"
local elder = "FLASH_TEXT_1473"
local merchant = "FLASH_TEXT_1456"
local princess = "FLASH_TEXT_1484"
local introductions = { { elder, 1474 }, { hero, 1476 }, { elder, 1477 }, { hero, 1478 }, { elder, 1480 } }
local appraisals = {
    {
        attr = "BRAVE",
        rank = 1,
        bonus = { CRIT = 5 },
        gift = "TOWER_BRAVE_CERTIFIED",
        pages = { { hero, 1513 }, { elder, 1514 }, { hero, 1515 }, { elder, 1517 } }
    },
    {
        attr = "INTTER",
        rank = 60,
        bonus = { MISS = 5 },
        gift = "TOWER_SAGE_CERTIFIED",
        pages = { { hero, 1513 }, { elder, 1518 }, { hero, 1519 }, { elder, 1521 } }
    },
    {
        attr = "KING",
        rank = 10,
        bonus = { ATK = 15, DEF = 15 },
        gift = "TOWER_CROWN_CERTIFIED",
        pages = { { hero, 1513 }, { elder, 1522 }, { hero, 1523 }, { elder, "TOWER_APPRAISE_KING" } }
    }
}
local princessEncounter = { { hero, 1482 }, { princess, 1485 }, { hero, 1486 }, { princess, 1488 } }
local mirrorEncounter = { { hero, "TOWER_CHAMBER_REFLECTION" }, { "FLASH_TEXT_1565", "TOWER_CHAMBER_CHALLENGE" } }

local function textKey(symbol)
    if Class.isInstance(symbol, "number") then
        return "FLASH_TEXT_" .. symbol
    end
    return symbol
end

local function speak(actor, scene, pages, speakerActor, complete)
    local function page(index)
        local entry = pages[index]
        if entry == nil then
            if complete ~= nil then
                complete()
            end
            return
        end
        local speaker = entry[1] == hero and scene:getPlayer() or speakerActor
        local operation = scene:showMessage(entry[1], textKey(entry[2]), speaker)
        actor:awaitPage(operation, function () page(index + 1) end)
    end
    page(1)
end

local function identify(actor, scene, player)
    for _, seal in ipairs(appraisals) do
        if player:getAttr(seal.attr) == 0.1 then
            speak(actor, scene, seal.pages, actor, function ()
                ---@type table<string, number>
                local bases = { [seal.attr] = seal.rank }
                for attr, increment in pairs(seal.bonus) do
                    bases[attr] = player:getAttr(attr, true) + increment
                end
                player:getAbilitySystemComponent():setNumericAttributeBases(bases)
                Pickup.ShowFirstAcquisition(scene, seal.gift, seal.gift)
            end)
            return
        end
    end
    local instance = scene:getGameInstance()
    if instance:getVariable("TowerAppraiserMet") == 0 then
        instance:setVariable("TowerAppraiserMet", 1)
        speak(actor, scene, introductions, actor)
    else
        speak(actor, scene, { { elder, 1503 } }, actor)
    end
end

local function crownUpgrade(actor, scene, player)
    local options = { "TOWER_CROWN_DEAL", "TOWER_CROWN_THINK" }
    local operation = scene:showDialogueChoice(elder, "TOWER_CROWN_MAX_OFFER", options, actor, true, 24)
    actor:awaitPage(operation, function (index)
        if index ~= 0 then
            return
        end
        local exp = player:getAttr("EXP", true)
        if exp < 100 then
            GlobalCore.AudioManager.playSound(GameSystem.GetBuzzerSE())
            crownUpgrade(actor, scene, player)
            return
        end
        player:getAbilitySystemComponent():setNumericAttributeBases({ EXP = exp - 100, KING = 30 })
        Pickup.ShowFirstAcquisition(scene, "TOWER_CROWN_MAX", "TOWER_CROWN_MAX")
    end)
end

local function setPassage(scene, tile)
    local map = scene:getGameMap()
    local cells = map:setTerrainTiles("floor", { sf.Vector2i.new(5, 3) }, tile)
    scene:recordTerrainDestructions("floor", cells)
end

local function encounter(actor, scene, player)
    local event = actor.encounter
    local instance = scene:getGameInstance()
    if event == "KnightWarning" then
        speak(actor, scene, { { merchant, 1469 } }, actor)
    elseif event == "Appraiser" then
        identify(actor, scene, player)
    elseif event == "SageAmplifier" then
        speak(actor, scene, { { merchant, "TOWER_SAGE_MAX_OFFER" } }, actor, function ()
            player:setAttr("INTTER", 100)
            Pickup.ShowFirstAcquisition(scene, "TOWER_SAGE_MAX", "TOWER_SAGE_MAX")
        end)
    elseif event == "PrincessWarning" then
        if player:getAttr("KING") == 20 and player:getAttr("LEVEL") >= 35 then
            crownUpgrade(actor, scene, player)
        else
            speak(actor, scene, { { elder, 1481 } }, actor)
        end
    elseif event == "ChamberElder" then
        speak(actor, scene, { { elder, "TOWER_CHAMBER_HINT" } }, actor)
    elseif event == "PrincessApproach" and instance:getVariable("TowerPrincessMet") == 0 then
        instance:setVariable("TowerPrincessMet", 1)
        local texture = assert(GlobalCore.TextureManager.load("/Game/Assets/Characters/Tower/Monsters/47.png"))
        local portrait = Engine.Actor.new(texture, Engine.ToIntRect(0, 0, 32, 32))
        portrait.animatable = true
        portrait.switchInterval = 4 / 26
        speak(actor, scene, princessEncounter, portrait, function () setPassage(scene, 89) end)
    elseif event == "ChamberTrial" and instance:getVariable("TowerChamberTrialMet") == 0 then
        if player:getAttr("BRAVE") > 0 or player:getAttr("KING") > 0 or player:getAttr("INTTER") > 0 then
            instance:setVariable("TowerChamberTrialMet", 1)
            local reflection = Engine.Actor.new(player:getTexture(), Engine.ToIntRect(0, 0, 32, 32))
            speak(actor, scene, mirrorEncounter, reflection)
        end
    end
end

function UpperNPC:_interact(other)
    if self._operation ~= nil or not self:isVisibleInHierarchy() then
        return
    end
    local map = self:getMap()
    ---@cast map GameMap?
    if map == nil then
        return
    end
    local player = Player.MeetPlayer(other, map:getPlayer())
    if player ~= nil then
        local scene = map:getScene()
        ---@cast scene Source.Scenes.SceneMap.SceneMap
        encounter(self, scene, player)
    end
end

function UpperNPC:onOverlap(other)
    if not self:getCollisionEnabled() then
        self:_interact(other)
    end
end

function UpperNPC:onCollision(other)
    if self:getCollisionEnabled() then
        self:_interact(other)
    end
end

function UpperNPC:onCreate()
    super(UpperNPC, self).onCreate()
    if self.encounter == "SageAmplifier" then
        SageShopVisibility.Observe(self, true)
    end
end

function UpperNPC:onDestroy()
    SageShopVisibility.Forget(self)
    super(UpperNPC, self).onDestroy()
end

-- Battle sprite 1408, frame 37 requests shop page 57 on victory. A Sage can
-- also receive an energy notice on that frame: finish the notice first.
function UpperNPC:onPrincessDefeated(scene, enemy, energyOperation)
    local instance = scene:getGameInstance()
    if self._operation ~= nil or instance:getVariable("TowerPrincessRewarded") ~= 0 then
        return
    end
    local portrait = Engine.Actor.new(enemy:getTexture(), enemy:getTextureRect())
    portrait.animatable = enemy.animatable
    portrait.switchInterval = enemy.switchInterval
    local function epilogue()
        speak(self, scene, { { princess, 1500 } }, portrait, function ()
            setPassage(scene, 126)
            instance:setVariable("TowerPrincessRewarded", 1)
        end)
    end
    if energyOperation ~= nil and energyOperation:getStatus() == Engine.AsyncOperation.PENDING then
        self:awaitPage(energyOperation, epilogue)
    else
        epilogue()
    end
end

return class(UpperNPC, TowerNPC)
