local GlobalCore = require("GlobalCore")
local Locale = require("Source.Locale.Core")
local FlashUI = require("Source.Windows.FlashUI")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.RegionTitle")

---@class Source.Scenes.SceneMap.RegionTitle.Controller
local Controller = {}

function Controller:init(size)
    self._size = size
    self._showing = false
    super(Controller, self).init(nil, nil)
end

function Controller:prepare(size)
    return super(Controller, self).prepare(size or self._size)
end

function Controller:refresh()
    FlashUI.RefreshText(self)
    self.ui.controls.Cover:setVisible(self._showing)
end

function Controller:onViewUpdate(payload)
    self:stopAnimation("Departure", "Cover")
    self:setText("RegionName", payload.region ~= nil and Locale.GetContent(payload.region) or "")
    self._showing = true
    self.ui.controls.Cover:setVisible(true)
    self:playAnimation("Display", "Cover", function ()
        self._showing = false
        self.ui.controls.Cover:setVisible(false)
    end)
end

function Controller:showDeparture(onCovered)
    self:stopAnimation("Display", "Cover")
    self._showing = true
    self:setText("RegionName", "")
    self.ui.controls.Cover:setVisible(true)
    self:playAnimation("Departure", "Cover", onCovered)
end

function Controller:getVisible()
    return self._showing
end

function Controller:update(deltaTime)
    if self._showing then
        self.root:update(deltaTime)
    end
end

function Controller:draw()
    self.root:render()
    GlobalCore.Graphics.draw(self.root)
end

return Ui.Define(View, Controller)
