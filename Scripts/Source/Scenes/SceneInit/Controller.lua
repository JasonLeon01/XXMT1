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
    assert(Class.isInstance(metrics.digitAdvance, "table") and Class.isInstance(metrics.sourceBytes, "number"))
    ---@cast metrics { digitAdvance: integer[], sourceBytes: integer }
    self._metrics = metrics
    super(Controller, self).init(model, nil)
end

function Controller:refresh()
    FlashUI.RefreshText(self)
    self:setProgress(self._progress)
end

---@param self  Source.Scenes.SceneInit.Controller
---@param name  string
---@param value number
---@param limit integer
---@param y     integer
local function numberRow(self, name, value, limit, y)
    local digits = string.format("%d", value)
    local x = 69
    for i = 1, limit do
        local image = self.ui.controls[name .. i]
        ---@cast image Engine.Image
        image:setVisible(i <= #digits)
        if i <= #digits then
            local digit = digits:byte(i) - 48
            image:setTextureRect(sf.IntRect.new(digit * 33, 0, 33, 66))
            image:setPosition(sf.Vector2f.new(x, y))
            x = x + assert(self._metrics.digitAdvance[digit + 1])
        end
    end
end

function Controller:setProgress(value)
    self._progress = math.clamp(value, 0, 1)
    local total = self._metrics.sourceBytes
    numberRow(self, "Loaded", math.round(total * self._progress), 7, 55)
    numberRow(self, "Total", total, 7, 132)
    numberRow(self, "Percent", math.round(100 * self._progress), 3, 206)
    local fill = self.ui.controls.LoadingFill
    fill:setVisible(value > 0)
    if value > 0 then
        fill:setTextureRect(sf.IntRect.new(0, 0, math.max(1, math.round(553 * self._progress)), 25))
    end
end

return Ui.Define(View, Controller)
