local Item = require("Enums.GeneralData.Item")
local TowerInventory = require("Source.Gameplay.TowerInventory")
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local MapConstants = require("Source.Configs.MapConstants")
local TowerNPC = require("Source.MapActors.TowerNPC")
local Player = require("Source.MapActors.Player")
local Pickup = require("Source.Utils.Pickup")
local GameSystem = require("Source.System")

---@class Source.MapActors.TowerBasementNPC
local BasementNPC = {}

local hero = "FLASH_TEXT_1475"
local elder = "FLASH_TEXT_1473"
local merchant = "FLASH_TEXT_1456"
local princess = "FLASH_TEXT_1484"
local fairy = "FLASH_TEXT_1505"
local chief = "DEPTH_MONSTER_CHIEF"
local demon = "DEPTH_DEMON_KING"

-- Each page is a distinct SWF text symbol or transcribed outline. The
-- speaker chooses the original upper/lower panel and live portrait.
local advice = {
    HolyWaterElder = { { speaker = elder, text = "DEPTH_SHAPE_1526" } },
    AmplifierAdvice = { { speaker = merchant, text = "DEPTH_SHAPE_1534" } },
    CrownWarning = { { speaker = elder, text = 1589 } },
    ThresholdAdvice = {
        { speaker = merchant, text = "DEPTH_SHAPE_1536" },
        {
            speaker = merchant,
            text = "DEPTH_SHAPE_1537",
        },
    },
    LatentAdvice = { { speaker = elder, text = 1530 } },
    SageAdvice = { { speaker = elder, text = "DEPTH_SHAPE_1529" } },
    SwordmasterAdvice = { { speaker = elder, text = "DEPTH_SHAPE_1531" } },
    PoisonAdvice = { { speaker = elder, text = "DEPTH_SHAPE_1532" } },
    CriticalAdvice = { { speaker = elder, text = "DEPTH_SHAPE_1533" } },
    CrystalAdvice = { { speaker = elder, text = "DEPTH_SHAPE_1568" } },
}
local fairyKey = {
    { speaker = fairy, text = "DEPTH_SHAPE_1504" },
    { speaker = hero, text = 1506 },
    {
        speaker = fairy,
        text = "DEPTH_SHAPE_1508",
    },
}
local fairyPassage = { { speaker = hero, text = 1509 }, { speaker = fairy, text = "DEPTH_SHAPE_1511" } }
local ordinaryEnding = {
    { speaker = hero, text = "DEPTH_SHAPE_1569" },
    {
        speaker = princess,
        text = "DEPTH_SHAPE_1570",
    },
    {
        speaker = hero,
        text = "DEPTH_SHAPE_1572",
    },
}
local hiddenEnding = {
    { speaker = princess, text = "DEPTH_SHAPE_1584" },
    { speaker = hero, text = "DEPTH_SHAPE_1585" },
    {
        speaker = princess,
        text = "DEPTH_SHAPE_1586",
    },
    { speaker = hero, text = "DEPTH_SHAPE_1588" },
}
local illusion = {
    { speaker = hero, text = "DEPTH_SHAPE_1573" },
    { speaker = chief, text = "DEPTH_SHAPE_1574" },
    {
        speaker = hero,
        text = "DEPTH_SHAPE_1575",
    },
    { speaker = chief, text = "DEPTH_SHAPE_1577" },
}
local confrontation = {
    { speaker = demon, text = "DEPTH_SHAPE_1579" },
    { speaker = hero, text = "DEPTH_SHAPE_1580" },
    {
        speaker = demon,
        text = "DEPTH_SHAPE_1581",
    },
    { speaker = hero, text = "DEPTH_SHAPE_1582" },
    { speaker = demon, text = "DEPTH_SHAPE_1583" },
}

local function removeFromFloor(actor, scene)
    scene:recordDestroyedActor(actor)
    actor:destroy()
end

local function meetFairy(actor, scene, player)
    local instance = scene:getGameInstance()
    if not player:hasItem(Item.TowerMysticKey) then
        actor:speakPages(scene, fairyKey, actor, function ()
            TowerInventory.SetCount(player, Item.TowerMysticKey, 1)
            Pickup.ShowFirstAcquisition(scene, "TowerMysticKey", "DEPTH_MYSTIC_KEY")
        end)
    elseif instance:getVariable("TowerFairyPassageOpen") == 0 and TowerInventory.HasEmblem(player) then
        -- Frame 63 tests possession, so an unappraised 0.1 seal qualifies.
        actor:speakPages(scene, fairyPassage, actor, function ()
            instance:setVariable("TowerFairyPassageOpen", 1)
        end)
    else
        actor:speakPages(scene, { { speaker = fairy, text = 1512 } }, actor)
    end
end

local function offerAmulet(actor, scene, player)
    local options = { "TOWER_BUY", "TOWER_DECLINE" }
    local op = scene:showDialogueChoice(merchant, "DEPTH_SHAPE_1554", options, actor, true, 24, true)
    actor:awaitPage(op, function (index)
        if index ~= 0 then
            return
        end
        local gold = player:getAttr("GOLD", true)
        if gold < 700 then
            GameSystem.PlaySE(GameSystem.GetBuzzerSE())
            offerAmulet(actor, scene, player)
            return
        end
        player:setAttr("GOLD", gold - 700)
        TowerInventory.SetCount(player, Item.TowerMagicAmulet, 1)
        GameSystem.PlaySE(GameSystem.GetConfigValue("Audio", "getSE"))
        removeFromFloor(actor, scene)
        Pickup.ShowFirstAcquisition(scene, "TowerMagicAmulet", "DEPTH_AMULET")
    end)
end

local function ending(actor, scene, pages, frame)
    actor:speakPages(scene, pages, actor, function ()
        local SceneEnding = require("Source.Scenes.SceneEnding")
        SceneEnding.Play(frame)
    end)
end

local function meet(actor, scene, player)
    local event = actor.encounter
    local instance = scene:getGameInstance()
    local pages = advice[event]
    if pages ~= nil then
        actor:speakPages(scene, pages, actor)
    elseif event == "MysticFairy" then
        meetFairy(actor, scene, player)
    elseif event == "DoorDonor" then
        actor:speakPages(scene, { { speaker = elder, text = "DEPTH_SHAPE_1528" } }, actor, function ()
            TowerInventory.SetCount(player, Item.TowerDoorSpell, 10)
            removeFromFloor(actor, scene)
            Pickup.ShowFirstAcquisition(scene, Item.TowerDoorSpell, "DEPTH_DOOR_GIFT")
        end)
    elseif event == "DefenseAdvice" then
        if player:getAttr("INTTER") == 60 and player:getAttr("LEVEL") >= 20 then
            actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1546" } }, actor, function ()
                player:setAttr("INTTER", 80)
                Pickup.ShowFirstAcquisition(scene, "TowerSageAmplifierII", "DEPTH_SAGE_II")
            end)
        else
            actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1535" } }, actor)
        end
    elseif event == "SwordAdvice" then
        if player:getAttr("BRAVE") == 2 and player:getAttr("LEVEL") >= 35 then
            actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1548" } }, actor, function ()
                player:setAttr("BRAVE", 3)
                Pickup.ShowFirstAcquisition(scene, "TowerBraveAmplifierIII", "DEPTH_BRAVE_III")
            end)
        else
            local hint = player:hasItem(Item.TowerSwordProof) and "DEPTH_SHAPE_1539" or "DEPTH_SHAPE_1538"
            actor:speakPages(scene, { { speaker = merchant, text = hint } }, actor)
        end
    elseif event == "MagicAmulet" then
        offerAmulet(actor, scene, player)
    elseif event == "SecretRumor" then
        instance:setVariable("TowerBasement17Rumor", 1)
        actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1540" } }, actor)
    elseif event == "SecretLocation" then
        if instance:getVariable("TowerBasement17Rumor") == 1 and instance:getVariable("TowerTenPassageOpen") == 0 then
            instance:setVariable("TowerTenPassageOpen", 1)
            actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1541" } }, actor)
        else
            actor:speakPages(scene, { { speaker = merchant, text = "DEPTH_SHAPE_1542" } }, actor)
        end
    elseif event == "DepthPrincess" then
        ending(actor, scene, ordinaryEnding, 243)
    elseif event == "HiddenPrincess" then
        ending(actor, scene, hiddenEnding, 244)
    elseif event == "DemonApproach" and instance:getVariable("TowerDemonConfronted") == 0 then
        instance:setVariable("TowerDemonConfronted", 1)
        local texture = assert(GlobalCore.TextureManager.load("/Game/Assets/Characters/Tower/Monsters/42.png"))
        local face = Engine.Actor.new(texture, Engine.ToIntRect(0, 0, 32, 32))
        face.animatable = true
        face.switchInterval = 4 / 26
        actor:speakPages(scene, confrontation, face)
    elseif event == "PrincessIllusion" and instance:getVariable(MapConstants.ABYSS_VARIABLE) == 0 then
        -- Frame 114 places a second front-facing hero clip in the upper panel.
        local face = Engine.Actor.new(player:getTexture(), Engine.ToIntRect(0, 0, 32, 32))
        actor:speakPages(scene, illusion, face, function ()
            instance:clearMapEdits(MapConstants.ABYSS_MAP)
            instance:setVariable(MapConstants.ABYSS_VARIABLE, 1)
        end)
    elseif event == "AbyssWarning" and instance:getVariable("TowerAbyssExitWarned") == 0 then
        instance:setVariable("TowerAbyssExitWarned", 1)
        actor:speakPages(scene, { { speaker = hero, text = "DEPTH_SHAPE_1578" } }, player)
    end
end

function BasementNPC:_interact(other)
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
        meet(self, scene, player)
    end
end

function BasementNPC:onCollision(other)
    if self:getCollisionEnabled() then
        self:_interact(other)
    end
end

function BasementNPC:onOverlap(other)
    if not self:getCollisionEnabled() then
        self:_interact(other)
    end
end

return class(BasementNPC, TowerNPC)
