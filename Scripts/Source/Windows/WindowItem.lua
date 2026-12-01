local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local FlashUI = require("Source.Windows.FlashUI")
local GameSystem = require("Source.System")
local TowerTools = require("Source.Gameplay.TowerTools")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowItem")

---@class Source.Windows.WindowItem.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true }

function Controller:init(player, onClose)
    self._player = player
    self._onCloseCallback = onClose
end

function Controller:setPlayer(player)
    self._player = player
end

function Controller:bind()
    FlashUI.Bind(self, "Return", self.closeByCancel)
    for _, kind in ipairs({ "Door", "Sword" }) do
        FlashUI.Bind(self, kind .. "Quit", self.closeByCancel)
        FlashUI.Bind(self, kind .. "Use", self.useSelectedItem)
    end
end

function Controller:open(scene, kind)
    self._scene = scene
    self._kind = kind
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
    end
end

function Controller:close(onHidden)
    FlashUI.Show(self.host, false)
    if onHidden ~= nil then
        onHidden()
    end
end

function Controller:setOnCloseCallback(callback)
    self._onCloseCallback = callback
end

function Controller:setOnUseCallback(callback)
    self._onUseCallback = callback
end

function Controller:closeByCancel()
    self:close(self._onCloseCallback)
end

function Controller:useSelectedItem()
    if TowerTools.Use(self._scene, self._kind) then
        self:close(self._onUseCallback)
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
            self:closeByCancel()
        elseif FlashUI.Confirm() then
            self:useSelectedItem()
        end
    end
    self._armed = true
end

return Ui.DefineWindow(View, Controller)
