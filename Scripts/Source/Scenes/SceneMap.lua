local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local TowerInventory = require("Source.Gameplay.TowerInventory")
local Item = require("Enums.GeneralData.Item")
local MapDisplayName = require("Source.Utils.MapDisplayName")
local WindowDefeat = require("Source.Windows.WindowDefeat")
local WindowBattle = require("Source.Windows.WindowBattle")
local PlayerChangeKind = require("Enums.PlayerChangeKind")
local MotaEventKey = require("Enums.MotaEventKey")
local MapSceneBase = require("Source.Scenes.MapSceneBase")
local GameplayScene = require("Source.Gameplay.GameplayScene")
local ConditionalActor = require("Source.MapActors.ConditionalActor")
local MapClickAutoPath = require("Source.SceneComponents.MapClickAutoPath")
local LiveDebug = require("Internal.LiveDebug")
local MapSession = require("Source.Mota.MapSession")
local Dialogue = require("Source.Scenes.SceneMap.Dialogue")
local Windows = require("Source.Scenes.SceneMap.Windows")
local RegionTitleController = require("Source.Scenes.SceneMap.RegionTitle.Controller")
local PlayerAttrHUD = require("Source.Windows.HUDPlayerAttr")
local TutorialController = require("Source.SceneComponents.Tutorial")

local Display = GlobalCore.Display
local Transition = GlobalCore.Transition
local Input = Engine.Input

---@param sceneRef Source.Scenes.SceneMap.SceneMap[]
---@param action   fun(scene: Source.Scenes.SceneMap.SceneMap): boolean
---@return fun(): boolean
local function bindSceneShortcut(sceneRef, action)
    return function ()
        local scene = sceneRef[1]
        if scene ~= nil then
            return action(scene)
        end
        return false
    end
end

---@class Source.Scenes.SceneMap.SceneMap: Source.Gameplay.GameplayScene
local Scene = {}

function Scene:_createMapServices()
    TowerInventory.RefreshConditions(self.inst)
    local uiManager = assert(self:getUIManager())
    self._gameOverRequest = nil
    self._mapClickMoveBlockedUntilLateTick = false
    self._maps = MapSession.new(self, self._environment, self._preparedEntry)
    self._dialogue = Dialogue.new(self)
    self._windows = Windows.new(self)
    self._windowBattle = WindowBattle.new(self)
    self._windowBattle:mount(uiManager)
    self._windowDefeat = WindowDefeat.new(self)
    self._windowDefeat:mount(uiManager)
    self._tutorials = TutorialController.new(self)
    ---@type Source.Scenes.SceneMap.SceneMap[]
    local sceneRef = setmetatable({ self }, { __mode = "v" })
    self._playerHUD = PlayerAttrHUD.new(
        self.inst,
        function ()
            local scene = sceneRef[1]
            if scene ~= nil then
                scene:openMenu()
            end
        end,
        {
            commands = bindSceneShortcut(sceneRef, Scene.openTowerCommands),
            enemyBook = bindSceneShortcut(sceneRef, Scene.showEnemyBook),
            floorTeleporter = bindSceneShortcut(sceneRef, Scene.showFloorTeleporter),
            shopRecords = bindSceneShortcut(sceneRef, Scene.showShopRecords),
        }
    )
    self._regionTitleUI = RegionTitleController.new(Display.getGameSize())
    self._regionTitleUI:prepare()
    self._playerHUD:mount(uiManager)
    self._inventoryConditionToken = Engine.subscribe(MotaEventKey.PlayerChanged, function (payload)
        local scene = sceneRef[1]
        if scene and payload.owner == scene.player
            and (payload.name == Item.TowerPickaxe or payload.name == Item.TowerMysticKey) then
            TowerInventory.RefreshConditions(scene.inst)
        end
    end)
end

function Scene:onCreate()
    MapSceneBase.onCreate(self)
    if PLATFORM == "web" then
        self._tutorials:request("WebMenu")
    end
end

function Scene:onQuit()
    MapSceneBase.onQuit(self)
    if self._towerVolume ~= nil then
        GlobalCore.AudioManager.setMusicVolume(self._towerVolume)
        self._towerVolume = nil
    end
end

function Scene:_bindLiveDebug()
    LiveDebug.BindScene(self, MapClickAutoPath.CancelForMap, ConditionalActor.OnLiveVariableChanged)
end

function Scene:_cancelInteractions()
    self:_setVirtualJoystickMovement(false)
    MapSceneBase._cancelInteractions(self)
    self._gameOverRequest = nil
    self._dialogue:cancel()
    self._windows:cancelAsyncOperations()
    self._tutorials:cancel()
end

function Scene:_disposeMapServices()
    if self._inventoryConditionToken ~= nil then
        Engine.unsubscribe(self._inventoryConditionToken)
    end
    self._windowDefeat:dispose()
    self._windowBattle:dispose()
    if self._pickup ~= nil then
        self._pickup:dispose()
    end
    self._tutorials:dispose()
    self._maps:dispose()
    self._dialogue:dispose()
    self._windows:dispose()
    self._playerHUD:dispose()
    self._regionTitleUI:dispose()
end

function Scene:refreshLocale()
    MapSceneBase.refreshLocale(self)
    self._tutorials:refreshLocale()
    self._dialogue:refreshLocale()
    self._windows:refreshLocale()
end

function Scene:onTick(deltaTime)
    self._tutorials:update()
    return MapSceneBase.onTick(self, deltaTime)
end

function Scene:_tickMap(deltaTime)
    self._dialogue:update()
    self._regionTitleUI:update(deltaTime)
    if LUDORK_ENABLE_VIRTUAL_JOYSTICK and PLATFORM ~= "web" then
        self._playerHUD:setVirtualJoystickBounds(Input.getVirtualJoystickBounds())
    end
    if self._maps:isTransferInProgress() then
        self:_setVirtualJoystickMovement(false)
        return
    end
    self._mapClickMoveBlockedUntilLateTick = self:_isMapClickMoveBlocked()
    self:_setVirtualJoystickMovement(not self._mapClickMoveBlockedUntilLateTick and self.player:getMoveEnabled()
            and not self.player:getForbiddenMoving() and not Transition.isTransitionPending()
            and not Transition.isInTransition())
    MapSceneBase._tickMap(self, deltaTime)
    if self._windows:canOpenMenu() and Scene.IsMenuOpenTriggered() then
        self:openMenu()
    end
end

function Scene:onLateTick(deltaTime)
    if self._maps:isTransferInProgress() then
        return super(Scene, self).onLateTick(deltaTime)
    end
    if self._mapClickMoveBlockedUntilLateTick or self:_isMapClickMoveBlocked() then
        Scene.ConsumeMapClickMoveInput()
        self._mapClickMoveBlockedUntilLateTick = false
    end
    if self._mapInputBlockFrames > 0 then
        Scene.ConsumeMapClickMoveInput()
    end
    return super(Scene, self).onLateTick(deltaTime)
end

function Scene:loadMap(mapPath, initialPosition)
    local mapFile = MapSceneBase.loadMap(self, mapPath, initialPosition)
    local region = self._maps:updateRegion()
    Scene.ShowRegionTitle(region)
    Engine.publish(MotaEventKey.PlayerChanged, { owner = self.player, kind = PlayerChangeKind.Map })
    return mapFile
end

function Scene:_renderMap(deltaTime)
    self._tutorials:updateUI(deltaTime)
    MapSceneBase._renderMap(self, deltaTime)
end

function Scene:_bindPlayer()
    MapSceneBase._bindPlayer(self)
    self._windows:rebindPlayer()
    self._playerHUD:setInstance(self.inst)
end

function Scene:applyPrimaryPlayer()
    self:_cancelPendingRequests()
    self:_cancelInteractions()
    self:_bindPlayer()
    local mapPath = assert(self.inst:getCurrentMapPath(), "Primary player has no stored map")
    self:gotoMapAndPos(mapPath, self.player:getMapCell())
end

function Scene:_drawCommonTipOverlay()
    super(Scene, self)._drawCommonTipOverlay()
    if self._regionTitleUI:getVisible() then
        self._regionTitleUI:draw()
    end
    self._tutorials:draw()
end

function Scene.IsMenuOpenTriggered()
    return Input.isMouseButtonTriggered(sf.Mouse.Button.Right, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getMenu(), true)
end

function Scene.ConsumeMapClickMoveInput()
    Input.isMouseButtonTriggered(sf.Mouse.Button.Left, true)
    Input.isTouchTap(true)
    Input.isTouchTriggered(true)
end

function Scene:isInputBlocked()
    return (self._maps ~= nil and self._maps:isLeavingByStairs()) or (self._windowBattle ~= nil
            and self._windowBattle:isRunning()) or (self._windowDefeat ~= nil and self._windowDefeat:isBlocking())
        or super(Scene, self).isInputBlocked()
end

function Scene:_isMapClickMoveBlocked()
    return self:isInputBlocked() or self:isTutorialBlocking() or self:isDialogueBlocking() or self._windows:isBlocking()
        or self._mapInputBlockFrames > 0
end

function Scene:_setVirtualJoystickMovement(enabled)
    if LUDORK_ENABLE_VIRTUAL_JOYSTICK then
        Input.setVirtualJoystickMovementEnabled(enabled)
        self.player:setVirtualJoystickMoveOffset(Input.getVirtualJoystickMoveOffset())
    end
end

function Scene:blockMapInput(frames)
    self:_setVirtualJoystickMovement(false)
    self._mapInputBlockFrames = math.max(self._mapInputBlockFrames, frames or 1)
end

function Scene:showPickup(itemName)
    if self._pickup == nil then
        local WindowPickup = require("Source.Windows.WindowPickup")

        self._pickup = WindowPickup.new()
        self._pickup:mount(assert(self:getUIManager()))
    end
    local player = self:getPlayer()
    local enabled = player:getMoveEnabled()
    player:setMoveEnabled(false)
    local operation = Engine.AsyncOperation.new()
    self._pickup:open(itemName, function ()
        if not player:isDestroyed() then
            player:setMoveEnabled(enabled)
        end
        self:blockMapInput(2)
        operation:complete(true)
    end)
    return operation
end

function Scene:isTutorialBlocking()
    return self._tutorials:isBlocking()
end

function Scene:isDialogueBlocking()
    return self._dialogue:isBlocking() or (self._pickup ~= nil and self._pickup:getVisible())
end

function Scene:requestGameOver(player, delay)
    assert(math.isFinite(delay) and delay >= 0, "Game over delay must be finite and non-negative")
    local gameMap = self._maps:peekGameMap()
    if not self:isGameplayRequestActive() or gameMap == nil or player ~= self.player or gameMap:getPlayer() ~= player
        or player:isDestroyed() or player:getMap() ~= gameMap or self._gameOverRequest ~= nil then
        return
    end
    local request = { player = player, gameMap = gameMap }
    self._gameOverRequest = request
    local function finishGameOver()
        if not self:isGameplayRequestActive() or self._gameOverRequest ~= request or self.player ~= request.player
            or self._maps:peekGameMap() ~= request.gameMap or request.gameMap:getPlayer() ~= request.player
            or request.player:isDestroyed() or request.player:getMap() ~= request.gameMap then
            return
        end
        self._gameplayRequestsActive = false
        self._gameOverRequest = nil
        self._windowDefeat:open(self._windowBattle:getVisible())
    end
    if delay == 0 then
        finishGameOver()
    else
        self:addTimer(delay, finishGameOver)
    end
end

function Scene:showMessage(name, message, refActor, localeArgs)
    return self:showMessageWithContext(name, message, refActor, localeArgs, Dialogue.CaptureLocalVars())
end

function Scene:showMessageWithContext(name, message, refActor, localeArgs, localVars)
    return self._dialogue:showMessage(name, message, refActor, localeArgs, localVars)
end

function Scene:showVoiceMessage(name, message, voiceFileName, refActor, minDistance, spatial)
    return self:showVoiceMessageWithContext(
        name, message, voiceFileName, refActor, minDistance, spatial, Dialogue.CaptureLocalVars()
    )
end

function Scene:showVoiceMessageWithContext(name, message, voiceFileName, refActor, minDistance, spatial, localVars)
    return self._dialogue:showVoiceMessage(name, message, voiceFileName, refActor, minDistance, spatial, localVars)
end

function Scene:showSelection(name, options, refActor, allowCancel, localeArgs)
    return self:showSelectionWithContext(name, options, refActor, allowCancel, localeArgs, Dialogue.CaptureLocalVars())
end

function Scene:showDialogueChoice(name, message, options, speaker, allowCancel, cursorX, purchase)
    return self._dialogue:showSelection(name, options, speaker, allowCancel, nil, {}, message, cursorX, purchase)
end

function Scene:showSelectionWithContext(name, options, refActor, allowCancel, localeArgs, localVars)
    return self._dialogue:showSelection(name, options, refActor, allowCancel, localeArgs, localVars)
end

function Scene:requestFloorStep(teleporter, step)
    return self._maps:requestFloorStep(teleporter, step)
end

function Scene:requestMapTransfer(teleporter, mapPath, position, record)
    return self._maps:requestMapTransfer(teleporter, mapPath, position, record)
end

function Scene:requestTeleporterTransfer(
    targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection
)
    return self._maps:requestTeleporterTransfer(
        targetMap, targetPosition, moveEnabled, findNearest, record, targetStairDirection
    )
end

function Scene:tryCenterSymmetricTeleport()
    return self._maps:tryCenterSymmetricTeleport()
end

function Scene:tryAdjacentFloorSamePos(step)
    return self._maps:tryAdjacentFloorSamePos(step)
end

function Scene:resolveRegionMapPath(mapKey)
    return self._maps:resolveRegionMapPath(mapKey)
end

function Scene:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker)
    return self._maps:buildFloorMapPreview(mapKey, telepoint, previewSize, previewScale, showTelepointMarker)
end

function Scene:clearFloorMapPreviewCache()
    return self._maps:clearFloorMapPreviewCache()
end

function Scene:showEnemyBook()
    return self._windows:showEnemyBook()
end

function Scene:showFloorTeleporter()
    return self._windows:showFloorTeleporter()
end

function Scene:showShopRecords()
    return self._windows:showShopRecords()
end

function Scene:openMenu()
    return self._windows:openMenu()
end

function Scene:openTowerCommands()
    return self._windows:openTowerCommands()
end

function Scene:openTowerItem(kind)
    local TowerTools = require("Source.Gameplay.TowerTools")

    if TowerTools.Target(self, kind) == nil then
        return false
    end
    return self._windows:openTowerTool(kind)
end

function Scene:openItemUI()
    return self._windows:openItemUI()
end

function Scene:toggleTowerMusic()
    if not self._windows:canOpenMenu() then
        return false
    end
    local audio = GlobalCore.AudioManager
    local volume = audio.getMusicVolume()
    if self._towerVolume == nil then
        self._towerVolume = volume
        audio.setMusicVolume(0)
    else
        audio.setMusicVolume(self._towerVolume)
        self._towerVolume = nil
    end
    return true
end

function Scene:showRestart()
    return self._windows:openTowerCommands(true)
end

function Scene:openEquipUI()
    return self._windows:openEquipUI()
end

function Scene:quickSave()
    return self._windows:quickSave()
end

function Scene:quickLoad()
    return self._windows:quickLoad()
end

function Scene:openPlayerName()
    return self._windows:openPlayerName()
end

function Scene:openShop(buyItemIDs, canSell, actor)
    return self._windows:openShop(buyItemIDs, canSell, actor)
end

function Scene:openAttrShop(actor, shopName, shopDescription, abilities, priceRef, priceIncrement, moneyName)
    return self._windows:openAttrShop(actor, shopName, shopDescription, abilities, priceRef, priceIncrement, moneyName)
end

function Scene:getFloorMapPreviewRevision(mapKey)
    return self._maps:getFloorMapPreviewState(mapKey)
end

function Scene.FindRegionForMap(mapFile)
    return MapSession.FindRegionForMap(mapFile)
end

function Scene.NormaliseRegionMapName(mapPath)
    return MapSession.NormaliseRegionMapName(mapPath)
end

function Scene:showTowerDeparture(targetMap, onCovered)
    self._regionTitleUI:showDeparture(onCovered)
    self:addTimer(1 / 26, function ()
        if self._maps:isLeavingByStairs() then
            self._playerHUD:setFloorName(MapDisplayName.Resolve(targetMap, self.inst:getCurrentMapPath()))
        end
    end, false
    )
end

function Scene.ShowRegionTitle(region)
    RegionTitleController.Publish({
        region = region,
    })
end

return class(Scene, GameplayScene)
