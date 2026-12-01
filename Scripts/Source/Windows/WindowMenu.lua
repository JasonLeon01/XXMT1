local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local FlashUI = require("Source.Windows.FlashUI")
local Item = require("Enums.GeneralData.Item")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowMenu")

---@class Source.Windows.WindowMenu.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true }

local commands = { "Music", "Restart", "Save", "Load", "Fly", "Book", "Door", "Sword" }
local optionalLabels = { Fly = 1670, Book = 1664, Door = 1666, Sword = 1668 }

function Controller:init(scene)
    self._scene = scene
    self._player = scene:getPlayer()
    self._index = 1
end

function Controller:bind()
    for _, name in ipairs(commands) do
        FlashUI.Bind(self, name, function (owner)
            owner:choose(name)
        end)
    end
    FlashUI.Bind(self, "Return", self.onReturn)
    FlashUI.Bind(self, "RestartYes", function (owner)
        owner:_restart(true)
    end)
    FlashUI.Bind(self, "RestartNo", function (owner)
        owner:_restart(false)
    end)
end

function Controller:setPlayer(player)
    self._player = player
end

function Controller:setMoveRestoreGuard(guard)
    self._moveRestoreGuard = guard
end

function Controller:isBlocking()
    return self.host:getVisible()
end

function Controller:open()
    self._restartPage = false
    self._index = 1
    self._selecting = false
    self._armed = false
    self._player:setMoveEnabled(false)
    self:refreshRows()
    FlashUI.Show(self.host, true)
end

function Controller:close(onHidden)
    FlashUI.Show(self.host, false)
    if self._moveRestoreGuard() and not self._player:isDestroyed() then
        self._player:setMoveEnabled(true)
    end
    self._scene:blockMapInput(2)
    if onHidden ~= nil then
        onHidden()
    end
end

function Controller:onReturn()
    if self._restartPage then
        self._restartPage = false
        self:refreshRows()
    else
        self:close()
    end
end

function Controller:_restart(yes)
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
        self._restartPage = true
        self._index = 1
        self:refreshRows()
        return
    end
    self:close()
    if name == "Music" then
        self._scene:toggleTowerMusic()
    elseif name == "Load" then
        self._scene:openLoadUI()
    elseif name == "Save" then
        self._scene:openSaveUI()
    elseif name == "Fly" then
        self._scene:showFloorTeleporter()
    elseif name == "Book" then
        self._scene:showEnemyBook()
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
    self.ui.controls.CommandPanel:setVisible(not self._restartPage)
    self.ui.controls.CommandPanel:setActive(not self._restartPage)
    self.ui.controls.RestartPanel:setVisible(self._restartPage)
    self.ui.controls.RestartPanel:setActive(self._restartPage)
    self:_moveCursor()
end

function Controller:_moveCursor()
    self.ui.controls.Cursor:setVisible(self._selecting and not self._restartPage)
    if self._restartPage then
        self.ui.controls.RestartArrow:setPosition(sf.Vector2f.new(87, (self._index == 1) and 58 or 90))
    elseif self._selecting then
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
        self._selecting = true
        self._index = (self._index - 1 + step) % (self._restartPage and 2 or #self._available) + 1
        self:_moveCursor()
    elseif FlashUI.Confirm() then
        if self._restartPage then
            self:_restart(self._index == 1)
        else
            self:choose(assert(self._available[self._index]))
        end
    end
end

return Ui.DefineWindow(View, Controller)
