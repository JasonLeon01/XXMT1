-- @general-data-blueprint {"type":"Enemy","parent":"Source.MapActors.Enemy","memberField":"ID"}
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local GlobalFunctions = require("GlobalFunctions")
local ConditionalActor = require("Source.MapActors.ConditionalActor")
local Data = require("Source.Data")
local ChildActorComponent = require("Source.Components.ChildActorComponent")
local Battler = require("Source.Battler")
local DefeatSpawns = require("Source.Utils.Enemy.DefeatSpawns")
local Effects = require("Source.Gameplay.Effects")
local GeneralDataGraphAbility = require("Source.Gameplay.GeneralDataGraphAbility")
local GameplayScene = require("Source.Gameplay.GameplayScene")
local TowerBattle = require("Source.Gameplay.TowerBattle")
local TowerCells = require("Source.Gameplay.TowerCells")
local Locale = require("Source.Locale.Core")
local Player = require("Source.MapActors.Player")
local MotaBattleAbility = require("Source.Gameplay.MotaBattleAbility")
local SpecialAbilities = require("Source.Gameplay.SpecialAbilities")
local GameplayConstants = require("Source.Configs.GameplayConstants")
local GeneralDataKey = require("Enums.GeneralDataKey")

local GameplayEffectSpec = GlobalCore.GameplayEffectSpec
local GameplayEventData = GlobalCore.GameplayEventData
local ComponentsFunctions = GlobalFunctions.Components
local Actor = Engine.Actor

local componentTypes = {}
for name, componentType in pairs(ComponentsFunctions.getComponentTypes(Actor)) do
    componentTypes[name] = componentType
end
componentTypes.childActorComp = ChildActorComponent

local operationExpressions = {
    ["="] = "value",
    ["+"] = "current + value",
    ["-"] = "current - value",
    ["*"] = "current * value",
    ["/"] = "current / value",
    ["//"] = "current // value",
    ["%"] = "current % value",
    ["**"] = "current ^ value",
}

---@class Source.MapActors.Enemy
local Enemy = {}

Enemy.ID = "FILL_IT_BY_YOURSELF"
Enemy.DefeatShatterEffectEnabled = false
Enemy._componentTypes = componentTypes
Enemy.childActorComp = ChildActorComponent.new({
    className = "Source.MapActors.EnemyDamageText",
    relativePosition = sf.Vector2f.new(0.0, 0.0),
})
Enemy.collisionEnabled = true
Enemy.animatable = true
Enemy.animateWithoutMoving = true
Enemy.afterBattleVarChanges = {}

function Enemy:init(texture, rect, tag)
    super(Enemy, self).init(texture, rect, tag)
    self:_normaliseChildActorComp()
    local attributes = Data.CreateGeneralAttributeSet(GeneralDataKey.Enemy, self.ID)
    Battler.init(self, attributes)
    self._defeatFinalising = false
    self._defeatFinalised = false
    local abilitySystem = self:getAbilitySystemComponent()
    abilitySystem:giveAbility(MotaBattleAbility.new(), "Builtin.MotaBattle")
    for _, specialID in ipairs(table.orderedStringKeys(self.attributes.special)) do
        ---@cast specialID Enums.GeneralData.Special
        local effect = SpecialAbilities.CreateEffect(specialID, self.attributes.special[specialID])
        abilitySystem:applyGameplayEffectSpec(
            GameplayEffectSpec.new(
                effect, GameplayEventData.new(self, self, GameplayConstants.SPECIAL_INITIALISE_EVENT), 1,
                GameplayConstants.SPECIAL_PREFIX .. specialID
            )
        )
    end
end

function Enemy:_normaliseChildActorComp()
    if not Class.hasOwnField(self, "childActorComp") or not Class.isInstance(self.childActorComp, ChildActorComponent) then
        self.childActorComp = ComponentsFunctions.componentFromData(ChildActorComponent, self.childActorComp)
    end
end

function Enemy:_getAfterBattleOperation(key)
    return self.afterBattleVarChanges[key][1], self.afterBattleVarChanges[key][2]
end

---@param instance Source.GameInstance.GameInstance
function Enemy:_evaluateAfterBattleVariableChanges(instance)
    local changes = {}
    for _, key in ipairs(table.orderedStringKeys(self.afterBattleVarChanges)) do
        local operator, value = self:_getAfterBattleOperation(key)
        local expression = operationExpressions[operator]
        assert(expression ~= nil, "Unsupported after-battle variable operator: " .. tostring(operator))
        if operator == "/" or operator == "//" or operator == "%" then
            assert(value ~= 0, "After-battle variable operation cannot divide by zero")
        end
        local defaultValue = operator == "=" and nil or 0
        local current = instance:getVariable(key)
        if current == nil then
            current = defaultValue
        end
        changes[key] = Engine.Eval(expression, { current = current, value = value })
    end
    return changes
end

---@param player Source.MapActors.Player.Player
---@param scene  Source.Gameplay.GameplayScene
function Enemy:_preparePostBattle(player, scene)
    self:_evaluateAfterBattleVariableChanges(scene:getGameInstance())
    local rebornEnemy, droppedActors, spawnLayer = DefeatSpawns.Prepare(self, scene)
    local eventData = GameplayEventData.new(self, player, GameplayConstants.COMBAT_REWARD_EVENT)
    local effectSpecs = {
        Effects.CreateInstantModifierSpec(
            "Combat.Reward.Gold", "GOLD", GlobalCore.GameplayModifier.OPERATION_ADD, self.attributes.GOLD, eventData
        ),
        Effects.CreateInstantModifierSpec(
            "Combat.Reward.Exp", "EXP", GlobalCore.GameplayModifier.OPERATION_ADD, self.attributes.EXP, eventData
        ),
    }
    local playerAbilitySystem = player:getAbilitySystemComponent()
    for _, effectSpec in ipairs(effectSpecs) do
        playerAbilitySystem:validateGameplayEffectSpec(effectSpec)
    end
    return {
        player = player,
        rebornEnemy = rebornEnemy,
        droppedActors = droppedActors,
        spawnLayer = spawnLayer,
        effectSpecs = effectSpecs,
    }
end

function Enemy:_executeDropAbility(player, droppedActor)
    local ability = GeneralDataGraphAbility.new(GeneralDataKey.Item, droppedActor.ID, "onDrop")
    ability:activate(
        player:getAbilitySystemComponent(),
        GameplayEventData.new(self, droppedActor, GameplayConstants.ITEM_DROP_EVENT, { itemID = droppedActor.ID })
    )
end

---@param scene  Source.Scenes.SceneMap.SceneMap
---@param energy number
local function showCollectedEnergy(scene, energy)
    if energy <= 0 then
        return nil
    end
    local message = tostring(Locale.GetContent("BATTLE_ENERGY")):gsub("{value}", tostring(energy))
    return scene:showPickup(message)
end

---@param scene  Source.Scenes.SceneMap.SceneMap
---@param energy number
function Enemy:_finaliseDefeat(scene, prepared, energy)
    if self._defeatFinalised then
        return
    end
    self._defeatFinalised = true
    local variableChanges = self:_evaluateAfterBattleVariableChanges(scene:getGameInstance())
    for _, key in ipairs(table.orderedStringKeys(variableChanges)) do
        scene:getGameInstance():setVariable(key, variableChanges[key])
    end
    TowerCells.ClearLargeMonster(scene, self, prepared.player)
    local story
    if self.ID == "Monster47" then
        story = scene:getGameMap():getActorByTag("TowerPrincessStory")
        if story ~= nil then
            ---@cast story Source.MapActors.TowerUpperNPC
            story:onPrincessDefeated(scene, self, showCollectedEnergy(scene, energy))
        end
    end
    scene:recordDestroyedActor(self)
    if bool(Enemy.DefeatShatterEffectEnabled) then
        scene:getGameMap():playActorPixelShatterEffect(self)
    end
    self:destroy()
    if prepared.rebornEnemy ~= nil then
        DefeatSpawns.Spawn(scene, prepared.rebornEnemy, prepared.spawnLayer)
    end
    for _, droppedActor in ipairs(prepared.droppedActors) do
        DefeatSpawns.Spawn(scene, droppedActor, prepared.spawnLayer)
        self:_executeDropAbility(prepared.player, droppedActor)
    end
    for _, effectSpec in ipairs(prepared.effectSpecs) do
        prepared.player:getAbilitySystemComponent():applyGameplayEffectSpec(effectSpec)
    end
    if story == nil then
        showCollectedEnergy(scene, energy)
    end
end

function Enemy:onCollision(other)
    local gameMap = self:getMap()
    ---@cast gameMap GameMap | nil
    local player = Player.MeetPlayer(other, gameMap ~= nil and gameMap:getPlayer() or nil)
    if player == nil or self._defeatFinalising then
        return
    end
    assert(gameMap ~= nil, "Enemy combat requires an owning map")
    local scene = gameMap:getScene()
    assert(Class.isInstance(scene, GameplayScene), "Enemy combat requires a GameplayScene on its owning map")
    ---@cast scene Source.Scenes.SceneMap.SceneMap
    local window = scene._windowBattle
    if window:isRunning() then
        return
    end
    local state = TowerBattle.New(self, player)
    window:open(state, self, function (outcome)
        TowerBattle.Settle(state, outcome)
        if outcome == "dead" then
            scene:requestGameOver(player, 0)
        elseif outcome == "victory" then
            local prepared = self:_preparePostBattle(player, scene)
            self._defeatFinalising = true
            Actor.BlueprintEvent(self, Actor, "onDefeat", {}, function ()
                self:_finaliseDefeat(scene, prepared, state.energy)
            end)
        end
    end)
end

---@diagnostic disable-next-line: unused, Blueprint event implementations use colon dispatch
function Enemy:onDefeat() end

return class(Enemy, ConditionalActor, Battler)
