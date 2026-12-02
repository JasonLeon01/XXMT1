local Engine = require("Engine")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Init")
local FlashUI = require("Source.Windows.FlashUI")

---@class Source.Scenes.SceneInit.Controller
local Controller = {}

function Controller:init(model, logicalSize)
    self._logicalSize = logicalSize
    self._progress = 0
    local metrics = Engine.loadData("./Data/Flash/Presentation.json")
    assert(Class.isInstance(metrics, "table"), "Expected Flash presentation data")
    ---@cast metrics table
    assert(Class.isInstance(metrics.sourceBytes, "number"))
    ---@cast metrics { sourceBytes: integer }
    self._sourceBytes = metrics.sourceBytes
    super(Controller, self).init(model, nil)
end

function Controller:refresh()
    FlashUI.RefreshText(self)
    self:setProgress(self._progress)
end

function Controller:setProgress(value)
    self._progress = math.clamp(value, 0, 1)
    self:setText("Loaded", string.format("%d", math.round(self._sourceBytes * self._progress)))
    self:setText("Total", string.format("%d", self._sourceBytes))
    self:setText("Percent", string.format("%d", math.round(100 * self._progress)))
    self.ui.controls.Progress:setProgress(self._progress)
end

return Ui.Define(View, Controller)
