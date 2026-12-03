local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local FlashUI = require("Source.Windows.FlashUI")
local Item = require("Enums.GeneralData.Item")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowTowerCommands")

---@class Source.Windows.WindowTowerCommands.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true }

local commands = { "Music", "Restart", "Save", "Load", "Fly", "Book", "Door", "Sword" }
local optionalLabels = { Fly = 1670, Book = 1664, Door = 1666, Sword = 1668 }

function Controller:init(scene)
    self._scene = scene
    self._index = 1
end

function Controller:bind()
    FlashUI.Bind(self, "Return", self.onReturn)
    for _, name in ipairs(commands) do
        FlashUI.BindChoice(self, name, function (owner)
            return owner:_select(assert(table.index(owner._available, name)))
        end, self._confirmSelected
        )
    end
    for index, name in ipairs({ "RestartYes", "RestartNo" }) do
        FlashUI.BindChoice(self, name, function (owner)
            return owner:_select(index)
        end, self._confirmSelected
        )
    end
end

function Controller:_select(index)
    local changed = self._index ~= index
    self._index = index
    if changed then FlashUI.PlayCursor() end
    self:_moveCursor()
    return changed
end

function Controller:_confirmSelected()
    if self._restartPage then
        self:_restart(self._index == 1)
    else
        self:choose(assert(self._available[self._index]))
    end
end

function Controller:open()
    self._restartPage = false
    self._index = 1
    self._armed = false
    self._player = self._scene:getPlayer()
    self._movementEnabled = self._player:getMoveEnabled()
    self._player:setMoveEnabled(false)
    self:refreshRows()
    FlashUI.Show(self.host, true)
end

function Controller:close()
    FlashUI.Show(self.host, false)
    if self._player == self._scene:getPlayer() and not self._player:isDestroyed() then
        self._player:setMoveEnabled(self._movementEnabled)
    end
    self._scene:blockMapInput(2)
end

function Controller:onReturn()
    FlashUI.PlayCancel()
    if self._restartPage then
        self._restartPage = false
        self._index = self._previousIndex
        self._armed = false
        self:refreshRows()
    else
        self:close()
    end
end

function Controller:_restart(yes)
    if yes then FlashUI.PlayDecision() else FlashUI.PlayCancel() end
    self:close()
    if yes then
        local SceneTitle = require("Source.Scenes.SceneTitle")

        local title = SceneTitle.new()
        title.showStoryOnCreate = true
        GlobalCore.SceneManager.setScene(title)
    end
end

function Controller:choose(name)
    if name == "Restart" then
        FlashUI.PlayDecision()
        self._previousIndex = self._index
        self._restartPage = true
        self._index = 1
        self._armed = false
        self:refreshRows()
        return
    end
    self:close()
    if name == "Music" then
        if self._scene:toggleTowerMusic() then FlashUI.PlayDecision() end
    elseif name == "Load" then
        self._scene:openLoadUI()
    elseif name == "Save" then
        self._scene:openSaveUI()
    elseif name == "Fly" then
        if self._scene:showFloorTeleporter() then FlashUI.PlayDecision() end
    elseif name == "Book" then
        if self._scene:showEnemyBook() then FlashUI.PlayDecision() end
    elseif name == "Door" or name == "Sword" then
        self._scene:openTowerItem(name)
    end
end

function Controller:refreshRows()
    FlashUI.RefreshText(self)
    local instance = self._scene:getGameInstance()
    local optional = {
        Fly = self._player:hasItem(Item.Teleport),
        Book = self._player:hasItem(Item.EnemyBook),
        Door = (instance:getVariable("towerDoorCharges") or -1) >= 0,
        Sword = (instance:getVariable("towerSwordCharges") or -1) >= 0
    }
    self._available = {}
    for _, name in ipairs(commands) do
        if optional[name] ~= false then
            self._available[#self._available + 1] = name
        end
        self.ui.controls[name]:setVisible(optional[name] ~= false)
        self.ui.controls[name]:setActive(optional[name] ~= false)
        if optional[name] == false then
            local prefix = "MenuText" .. optionalLabels[name]
            for key, control in pairs(self.ui.controls) do
                if key:sub(1, #prefix) == prefix then
                    control:setVisible(false)
                end
            end
        end
    end
    if not self._restartPage then
        self._index = math.min(self._index, #self._available)
    end
    self.ui.controls.CommandPanel:setVisible(not self._restartPage)
    self.ui.controls.CommandPanel:setActive(not self._restartPage)
    self.ui.controls.RestartPanel:setVisible(self._restartPage)
    self.ui.controls.RestartPanel:setActive(self._restartPage)
    self:_moveCursor()
end

function Controller:_moveCursor()
    self.ui.controls.Cursor:setVisible(not self._restartPage)
    if self._restartPage then
        self.ui.controls.RestartArrow:setPosition(sf.Vector2f.new(87, (self._index == 1) and 58 or 90))
    else
        local target = self.ui.controls[self._available[self._index]]:getPosition()
        self.ui.controls.Cursor:setPosition(sf.Vector2f.new(target.x + 178, target.y + 38))
    end
end

function Controller:onTick(_)
    if not self.host:getVisible() or not self.host:getActive() then
        return
    end
    if not self._armed then
        self._armed = true
        return
    end
    if FlashUI.Cancel() or Engine.Input.getKeyPressed(sf.Keyboard.Key.L, true) then
        self:onReturn()
        return
    end
    local step = FlashUI.Step()
    if step ~= 0 then
        local count = self._restartPage and 2 or #self._available
        self:_select((self._index - 1 + step) % count + 1)
    elseif FlashUI.Confirm() then
        self:_confirmSelected()
    end
end

return Ui.DefineWindow(View, Controller)
