local Engine = require("Engine")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Ending")
local Locale = require("Source.Locale.Core")
local FlashUI = require("Source.Windows.FlashUI")

---@type fun(key: string): string
local getText = Locale.GetContent

---@class Source.Scenes.SceneEnding.Controller
local Controller = {}

function Controller:bind()
    self.ui.controls.Continue:setActive(false)
    FlashUI.Bind(self, "Continue", function (owner)
        owner.model:returnToTitle()
    end)
    local links = assert(self.model._timeline.credits.links)
    for name, url in pairs(links) do
        FlashUI.Bind(self, name .. "Link", function ()
            Engine.OpenWebView(url)
        end)
    end
    self._layers = {}
    for name, control in pairs(self.ui.controls) do
        if name == "CreditsCopy" or name:match("^Symbol%d+") and not name:match("Text$") and not name:match("Page2$") then
            self._layers[name] = control
        end
    end
end

---@param value integer | integer[]
---@param index integer
---@return integer
local function sample(value, index)
    if Class.isInstance(value, "table") then
        return assert(value[index])
    end
    ---@cast value integer
    return value
end

function Controller:showFrame(phase, frame)
    local controls = self.ui.controls
    ---@cast controls table<string, Engine.ControlBase>
    for name, control in pairs(self._layers) do
        local track = phase.tracks[name]
        local second = controls[name .. "Page2"]
        if second ~= nil then second:setVisible(false) end
        local label = controls[name .. "Text"]
        if label ~= nil then label:setVisible(false) end
        if track == nil or frame < track.first or frame > track.last then
            control:setVisible(false)
        else
            local index = frame - track.first + 1
            local target = control
            if label ~= nil then
                local text = getText(assert(track.locale))
                if FlashUI.Digest(text) ~= track.digest then
                    control:setVisible(false)
                    self:setText(name .. "Text", text)
                    target = label
                end
            end
            local x, y = sample(track.x, index), sample(track.y, index)
            local layout = track.lettering
            if layout ~= nil and target == control then
                local width, height, columns = layout[1], layout[2], layout[3]
                local variant = columns == 1 and 0 or y % 20
                if track.secondPage ~= nil and variant >= track.secondPage then
                    control:setVisible(false)
                    target = second
                    variant = variant - track.secondPage
                end
                ---@cast target Engine.Image
                target:setTextureRect(
                    Engine.ToIntRect((variant % columns) * width, (variant // columns) * height, width, height)
                )
                target:setPosition(sf.Vector2f.new(x // 20 - 1, y // 20 - 1))
            else
                target:setPosition(sf.Vector2f.new(x / 20, y / 20))
            end
            target:setVisible(true)
            if name ~= "CreditsCopy" then
                ---@cast target Engine.Image | Engine.PlainText
                target:setColour(sf.Color.new(255, 255, 255, sample(track.alpha, index)))
            end
        end
    end
end

function Controller:refresh()
    local controls = self.ui.controls
    ---@cast controls table<string, Engine.ControlBase>
    for name in pairs(controls) do
        local row = name:match("^CreditLine(%d+)$")
        if row then
            local text = getText("TOWER_CREDIT_" .. row)
            local left = controls[name .. "Left"]
            if left ~= nil then
                local url = text:match("^%((.+)%)$")
                self:setText(name .. "Left", url and "(" or "")
                self:setText(name .. "Right", url and ")" or "")
                text = url or text
            end
            self:setText(name, text)
        end
    end
end

return Ui.Define(View, Controller)
