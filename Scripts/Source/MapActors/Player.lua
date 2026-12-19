-- @general-data-blueprint {"type":"Player","parent":"Source.MapActors.Player","memberField":"ID"}
local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local TowerInventory = require("Source.Gameplay.TowerInventory")
local PlayerChangeKind = require("Enums.PlayerChangeKind")
local PlayerBlueprint = require("Source.PlayerBlueprint")
local Data = require("Source.Data")
local Battler = require("Source.Battler")
local Effects = require("Source.Gameplay.Effects")
local TowerStatus = require("Source.Gameplay.TowerStatus")
local TowerFieldEffects = require("Source.Gameplay.TowerFieldEffects")
local GeneralDataGraphAbility = require("Source.Gameplay.GeneralDataGraphAbility")
local LocaleCore = require("Source.Locale.Core")
local MotaEventKey = require("Enums.MotaEventKey")
local GameplayConstants = require("Source.Configs.GameplayConstants")
local GeneralDataKey = require("Enums.GeneralDataKey")
local PlayerNameValidationError = require("Enums.PlayerNameValidationError")
local MotaActor = require("Source.MapActors.MotaActor")

local GameplayEffectSpec = GlobalCore.GameplayEffectSpec
local GameplayEventData = GlobalCore.GameplayEventData
local Character = Engine.Character
local Input = Engine.Input
---@type { up: Engine.InputActionKey[], down: Engine.InputActionKey[], left: Engine.InputActionKey[], right: Engine.InputActionKey[] } | nil
local movementKeys

---@param player Source.MapActors.Player.Player
---@param kind   string
---@param name?  string
local function publishPlayerChanged(player, kind, name)
    if player:getLoading() then
        return
    end
    Engine.publish(MotaEventKey.PlayerChanged, {
        owner = player,
        kind = kind,
        name = name,
    })
end

-- Class ranks below one are the unconfirmed profession branches in the SWF.
-- Changing the texture preserves the native Character's facing and walk frame.
---@param player Source.MapActors.Player.Player?
local function refreshClassAppearance(_old, _new, _change, player)
    if player == nil then
        return
    end
    local _, form = player:getStandingForm()
    local texture = player._normalWalkingTexture
    if form then
        texture = assert(GlobalCore.TextureManager.load("/Game/Assets/Characters/Tower/" .. form .. ".png"))
    end
    player:setTexture(texture, false)
end

local function constrainHP(value)
    return math.max(0, value)
end

---@return GlobalCore.GameplayEventData
local function createPlayerEvent(player, eventTag, payload)
    return GameplayEventData.new(player, player, eventTag, payload or {})
end

---@type function
local getHeldKeyboardMoveOffset
---@class Source.MapActors.Player.Player
local Player = {}

Player.MAX_NAME_GRAPHEMES = 32

Player.ID = "FILL_IT_BY_YOURSELF"
Player.tickable = true
Player.collisionEnabled = true
Player.animatable = true
Player.speed = 96.0

function Player:init(texture, tag)
    Character.init(self, texture, tag or "")
    self._loading = true
    local attributes = Data.CreateGeneralAttributeSet(GeneralDataKey.Player, self.ID)
    Battler.init(self, attributes)
    local abilitySystem = self:getAbilitySystemComponent()
    abilitySystem:setNumericAttributeConstraint("HP", constrainHP)
    self._normalWalkingTexture = texture
    self._classAppearanceParams = setmetatable({ self }, { __mode = "v" })
    for _, attribute in ipairs({ "BRAVE", "INTTER", "KING" }) do
        abilitySystem:addAttributeChangeListener(attribute, refreshClassAppearance, self._classAppearanceParams)
    end
    refreshClassAppearance(nil, nil, nil, self)
    self._items = {}
    self._equips = {}
    self._equipInfo = {}
    self._equipEffectHandles = {}
    self._classPath = ""
    self._customName = ""
    self._forbiddenMoving = false
    self._wasMovingOnLastFixedTick = false
    self._movementSpecialPath = {}
    self._loading = false
end

function Player:applyInitialEquipment()
    local classData = Data.GetGeneralClassData(self.attributes.CLASS)
    for _, slot in ipairs(table.orderedStringKeys(classData.slot or {})) do
        local equipID = classData.slot[slot]
        if bool(equipID) then
            self:equip(equipID)
        end
    end
end

function Player:_onArrivedAtMapCell()
    local position = self:getMapCell()
    self._movementSpecialPath[#self._movementSpecialPath + 1] = position
    TowerFieldEffects.OnArrive(self, position)
end

function Player:MapMove(offset)
    if not self:getMoveEnabled() then
        return false
    end
    local moved = MotaActor.MapMove(self, offset)
    if not moved then
        self:setMovementPresentation(self:isMoving(), sf.Vector2f.new(offset.x, offset.y))
    end
    return moved
end

function Player:update(delta)
    self:setMovementPresentation(self:isMoving(), self:getVelocity())
    super(Player, self).update(delta)
end

function Player:consumeMovementSpecialPath()
    local path = {}
    path, self._movementSpecialPath = self._movementSpecialPath, path
    return path
end

-- SWF sprite 363, frame 1 selects the same confirmed profession for the hero
-- and the mirror opponent. Fractional, unconfirmed ranks retain the base pose.
function Player:getStandingForm()
    if self:getAttr("BRAVE") >= 1 then return 2, "HeroBrave" end
    if self:getAttr("INTTER") >= 1 then return 3, "HeroSage" end
    if self:getAttr("KING") >= 1 then return 1, "HeroKing" end
    return 0, nil
end

function Player:getClassPath()
    return self._classPath
end

function Player:getDisplayName()
    if self._customName ~= "" then
        return self._customName
    end
    return LocaleCore.ApplyStringLocaleFormat(self.attributes.name)
end

function Player.ValidateName(name)
    local trimmedName = string.stripUnicode(name)
    if trimmedName == "" then
        return trimmedName, PlayerNameValidationError.EMPTY
    end
    if string.graphemeLength(trimmedName) > Player.MAX_NAME_GRAPHEMES then
        return trimmedName, PlayerNameValidationError.TOO_LONG
    end
    return trimmedName, nil
end

function Player:setName(name)
    local trimmedName, reason = Player.ValidateName(name)
    if reason ~= nil then
        return false
    end
    self._customName = trimmedName
    publishPlayerChanged(self, PlayerChangeKind.Name)
    return true
end

function Player:setClassPath(classPath)
    self._classPath = classPath
end

function Player:onFixedTick(_fixedDelta)
    if bool(self._movementSpecialPath) then
        local MovementSpecials = require("Source.Utils.MovementSpecials")

        MovementSpecials.NotifyPlayerMovementFinished(self, self:consumeMovementSpecialPath())
    end
    if self._wasMovingOnLastFixedTick and not self:isMoving() then
        self
            :getAbilitySystemComponent()
            :handleGameplayEvent(createPlayerEvent(self, GameplayConstants.MOVEMENT_STEP_EVENT))
    end
    self._wasMovingOnLastFixedTick = self:isMoving()
end

---@return sf.Vector2i | nil
function Player:_getContinueMoveOffset()
    if self:isInRoute() or self:getForbiddenMoving() then
        return nil
    end
    local offset = getHeldKeyboardMoveOffset() or self._virtualJoystickMoveOffset
    if offset == nil or self:_isSceneInputBlocked() then
        return nil
    end
    return offset
end

function Player:setVirtualJoystickMoveOffset(offset)
    self._virtualJoystickMoveOffset = offset
end

---@return sf.Vector2i | nil
function getHeldKeyboardMoveOffset()
    if movementKeys == nil then
        movementKeys = {
            up = Input.getUpKeys(),
            down = Input.getDownKeys(),
            left = Input.getLeftKeys(),
            right = Input.getRightKeys(),
        }
    end
    if Input.isActionHeld(movementKeys.up) then
        local offset = sf.Vector2i.new(0, -1)
        ---@cast offset sf.Vector2i
        return offset
    end
    if Input.isActionHeld(movementKeys.down) then
        local offset = sf.Vector2i.new(0, 1)
        ---@cast offset sf.Vector2i
        return offset
    end
    if Input.isActionHeld(movementKeys.left) then
        local offset = sf.Vector2i.new(-1, 0)
        ---@cast offset sf.Vector2i
        return offset
    end
    if Input.isActionHeld(movementKeys.right) then
        local offset = sf.Vector2i.new(1, 0)
        ---@cast offset sf.Vector2i
        return offset
    end
    return nil
end

function Player:asDict()
    local position = self:getStepOriginCell()
    local bases = self:getAbilitySystemComponent():getNumericAttributeBases()
    return {
        playerClass = self._classPath,
        customName = self._customName,
        tag = self.tag,
        position = { position.x, position.y },
        attr = copy(bases),
        items = copy(self._items),
        equips = copy(self._equips),
        equipInfo = copy(self._equipInfo),
        states = Effects.GetStateStacks(self),
    }
end

function Player.InitPlayer(playerPath, applyInitialEquipment)
    local actor = PlayerBlueprint.Create(playerPath)
    actor:setAnimatable(true, true)
    actor:setCollisionEnabled(true)
    if applyInitialEquipment ~= false then
        actor:applyInitialEquipment()
        actor:addItem("KEY_Y", 1)
        actor:addItem("KEY_B", 1)
        actor:addItem("KEY_R", 1)
    end
    return actor
end

function Player.FromDict(data)
    local player = Player.InitPlayer(data.playerClass, false)
    player:restoreFromData(data)
    return player
end

function Player:restoreFromData(data)
    assert(data.playerClass == self._classPath, "Saved player class does not match this player")
    assert(Class.isInstance(data.customName, "string"), "Saved player customName must be a string")
    assert(
        data.customName == ""
            or (string.stripUnicode(data.customName) == data.customName
                and string.graphemeLength(data.customName) <= Player.MAX_NAME_GRAPHEMES),
        string.format(
            "Saved player customName must be trimmed and contain at most %d graphemes", Player.MAX_NAME_GRAPHEMES
        )
    )
    local abilitySystem = self:getAbilitySystemComponent()
    for name in pairs(abilitySystem:getNumericAttributeBases()) do
        assert(Class.hasOwnField(data.attr, name), "Saved player is missing numeric attribute Base: " .. name)
    end
    self._customName = data.customName
    self.tag = data.tag
    PlayerBlueprint.RestorePosition(self, data.position)
    self._loading = true
    self:_clearEquipmentEffects()
    Effects.ClearStates(self)
    abilitySystem:setNumericAttributeBases(data.attr)
    -- Older saves could retain a pending hit after retreat, before weakness had settled.
    if data.attr.STATUS == TowerStatus.WEAKENING then
        TowerStatus.CureWeakness(self)
    end
    for itemID in pairs(self._items) do
        abilitySystem:removeAbilitiesBySource("Item." .. itemID)
    end
    self._items = deepcopy(data.items)
    self._equips = deepcopy(data.equips)
    self._equipInfo = {}
    self._equipEffectHandles = {}
    for _, itemID in ipairs(table.orderedStringKeys(self._items)) do
        self:_syncItemAbility(itemID)
    end
    for _, slot in ipairs(table.orderedStringKeys(data.equipInfo)) do
        local equipID = data.equipInfo[slot]
        if bool(equipID) then
            self:_setEquippedItem(slot, equipID, false)
        end
    end
    for _, stateID in ipairs(table.orderedStringKeys(data.states)) do
        local stacks = data.states[stateID]
        Effects.ApplyState(self, stateID, stacks, createPlayerEvent(self, GameplayConstants.STATE_RESTORE_EVENT))
    end
    self._loading = false
end

function Player:getLoading()
    return self._loading
end

function Player:getItems()
    return copy(self._items)
end

function Player:getEquips()
    return copy(self._equips)
end

function Player.MeetPlayer(actors, player)
    if player ~= nil and table.contains(actors, player) then
        return player
    end
    return nil
end

function Player:_syncItemAbility(itemID)
    local abilitySystem = self:getAbilitySystemComponent()
    local sourceKey = "Item." .. itemID
    abilitySystem:removeAbilitiesBySource(sourceKey)
    if self:hasItem(itemID) then
        abilitySystem:giveAbility(GeneralDataGraphAbility.new(GeneralDataKey.Item, itemID, "onUse"), sourceKey)
    end
end

function Player:addItem(itemID, count)
    local itemCount = count == nil and 1 or count
    ---@cast itemCount integer
    self._items[itemID] = (self._items[itemID] or 0) + itemCount
    self:_syncItemAbility(itemID)
    publishPlayerChanged(self, PlayerChangeKind.Inventory, itemID)
end

function Player:removeItem(itemID, count)
    local itemCount = count == nil and 1 or count
    ---@cast itemCount integer
    if self._items[itemID] == nil or self._items[itemID] < itemCount then
        return false
    end
    self._items[itemID] = self._items[itemID] - itemCount
    if self._items[itemID] == 0 and not TowerInventory.RetainsEmpty(itemID) then
        self._items[itemID] = nil
    end
    self:_syncItemAbility(itemID)
    publishPlayerChanged(self, PlayerChangeKind.Inventory, itemID)
    return true
end

function Player:activateItem(itemID)
    return self
        :getAbilitySystemComponent()
        :tryActivateAbility("GeneralData.Item." .. itemID .. ".onUse", createPlayerEvent(
            self, GameplayConstants.ITEM_USE_EVENT, { itemID = itemID }
        ))
end

function Player:getItemCount(itemID)
    return self._items[itemID] or 0
end

function Player:hasItem(itemID)
    local count = self._items[itemID]
    return count ~= nil and (count > 0 or TowerInventory.RetainsEmpty(itemID))
end

function Player:addEquip(equipID, count)
    local equipCount = count == nil and 1 or count
    ---@cast equipCount integer
    self._equips[equipID] = (self._equips[equipID] or 0) + equipCount
end

function Player:removeEquip(equipID, count)
    local equipCount = count == nil and 1 or count
    ---@cast equipCount integer
    if self._equips[equipID] == nil or self._equips[equipID] < equipCount then
        return false
    end
    self._equips[equipID] = self._equips[equipID] - equipCount
    if self._equips[equipID] == 0 then
        self._equips[equipID] = nil
    end
    return true
end

function Player:_executeEquipGraph(equipID, graphEvent)
    local ability = GeneralDataGraphAbility.new(GeneralDataKey.Equip, equipID, graphEvent)
    local eventTag = graphEvent == "onEquip" and GameplayConstants.EQUIPMENT_EQUIP_EVENT
        or GameplayConstants.EQUIPMENT_UNEQUIP_EVENT
    return ability:activate(self:getAbilitySystemComponent(), createPlayerEvent(self, eventTag, { equipID = equipID }))
end

function Player:_setEquippedItem(slot, equipID, executeGraph)
    local equipData = Data.GetGeneralEquipData(equipID)
    local effect = Effects.CreateEquipmentEffect(equipID, slot, equipData.attrPlus)
    local eventData = createPlayerEvent(self, GameplayConstants.EQUIPMENT_EQUIP_EVENT, {
        equipID = equipID,
        slot = slot,
    })
    local handle = self
        :getAbilitySystemComponent()
        :applyGameplayEffectSpec(GameplayEffectSpec.new(
            effect, eventData, 1, GameplayConstants.EQUIPMENT_PREFIX .. slot
        ))
    self._equipInfo[slot] = equipID
    self._equipEffectHandles[slot] = handle
    if executeGraph then
        self:_executeEquipGraph(equipID, "onEquip")
    end
end

function Player:equip(equipID)
    local equipData = Data.GetGeneralEquipData(equipID)
    local classData = Data.GetGeneralClassData(self.attributes.CLASS)
    local slot = equipData.slot or ""
    if classData.slot[slot] == nil then
        error("Equip " .. tostring(equipID) .. " is not in the player's class")
    end
    local currentID = self:getEquipInfo(slot)
    if currentID == equipID then
        return
    end
    if bool(currentID) then
        self:unequip(slot)
    end
    self:_setEquippedItem(slot, equipID, true)
    self:removeEquip(equipID)
end

function Player:unequip(slotID)
    local equipID = self:getEquipInfo(slotID)
    if not bool(equipID) then
        return
    end
    assert(self._equipEffectHandles[slotID] ~= nil, "Equipped item is missing its Gameplay Effect")
    self:getAbilitySystemComponent():removeActiveGameplayEffect(self._equipEffectHandles[slotID])
    self._equipInfo[slotID] = ""
    self._equipEffectHandles[slotID] = nil
    self:_executeEquipGraph(equipID, "onUnequip")
    self:addEquip(equipID)
end

function Player:_clearEquipmentEffects()
    for _, handle in pairs(self._equipEffectHandles) do
        self:getAbilitySystemComponent():removeActiveGameplayEffect(handle)
    end
    self._equipInfo = {}
    self._equipEffectHandles = {}
end

function Player:getEquipCount(equipID)
    return self._equips[equipID] or 0
end

function Player:hasEquip(equipID)
    return self._equips[equipID] ~= nil and self._equips[equipID] > 0
end

function Player:getEquipInfo(slotID)
    return self._equipInfo[slotID] or ""
end

function Player:getForbiddenMoving()
    return self._forbiddenMoving
end

function Player:setForbiddenMoving(value)
    self._forbiddenMoving = value
end

---@return boolean
function Player:_isSceneInputBlocked()
    local gameMap = self:getMap()
    if gameMap == nil then
        return false
    end
    ---@cast gameMap GameMap
    local scene = gameMap:getScene()
    return scene ~= nil and scene:isInputBlocked()
end

return class(Player, MotaActor, Character, Battler)
