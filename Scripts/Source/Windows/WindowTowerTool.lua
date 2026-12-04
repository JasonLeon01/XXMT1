local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local FlashUI = require("Source.Windows.FlashUI")
local GameSystem = require("Source.System")
local TowerTools = require("Source.Gameplay.TowerTools")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowTowerTool")

---@class Source.Windows.WindowTowerTool.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true }

function Controller:init(scene)
    self._scene = scene
end

function Controller:bind()
    FlashUI.Bind(self, "Return", self.onReturn)
    for _, kind in ipairs({ "Door", "Sword" }) do
        for index, name in ipairs({ "Use", "Quit" }) do
            FlashUI.BindChoice(self, kind .. name, function (owner)
                return owner:_select(index)
            end, self._confirmSelected
            )
        end
    end
end

function Controller:open(kind, movementEnabled)
    self._player = self._scene:getPlayer()
    self._movementEnabled = movementEnabled
    self._player:setMoveEnabled(false)
    self._kind = kind
    self._index = 1
    self._armed = false
    for _, name in ipairs({ "Door", "Sword" }) do
        self.ui.controls[name]:setVisible(name == kind)
        self.ui.controls[name]:setActive(name == kind)
    end
    self:refreshLocale()
    FlashUI.Show(self.host, true)
end

function Controller:refreshLocale()
    FlashUI.RefreshText(self)
    if self._kind ~= nil then
        self:setText(self._kind .. "Count", tostring(TowerTools.Count(self._scene, self._kind)))
        self:_select(self._index)
    end
end

function Controller:_select(index)
    local changed = self._index ~= index
    self._index = index
    if changed then FlashUI.PlayCursor() end
    self.ui.controls[self._kind .. "Cursor"]:setVisible(index == 1)
    self.ui.controls[self._kind .. "QuitCursor"]:setVisible(index == 2)
    return changed
end

function Controller:_confirmSelected()
    if self._index == 1 then
        self:useSelectedItem()
    else
        self:onReturn()
    end
end

function Controller:onReturn()
    FlashUI.PlayCancel()
    self:close()
end

function Controller:close()
    FlashUI.Show(self.host, false)
    if self._player == self._scene:getPlayer() and not self._player:isDestroyed() then
        self._player:setMoveEnabled(self._movementEnabled)
    end
    self._scene:blockMapInput(2)
end

function Controller:useSelectedItem()
    if TowerTools.Use(self._scene, self._kind) then
        self:close()
    else
        GlobalCore.AudioManager.playSound(GameSystem.GetBuzzerSE())
    end
end

function Controller:onTick(_)
    if not self.host:getVisible() then
        return
    end
    if self._armed then
        if FlashUI.Cancel()
            or Engine.Input.getKeyPressed(self._kind == "Door" and sf.Keyboard.Key.T or sf.Keyboard.Key.W, true) then
            self:onReturn()
        else
            local step = FlashUI.Step()
            if step ~= 0 then
                self:_select(step > 0 and 2 or 1)
            elseif FlashUI.Confirm() then
                self:_confirmSelected()
            end
        end
    end
    self._armed = true
end

return Ui.DefineWindow(View, Controller)
