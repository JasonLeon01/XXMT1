local FlashUI = require("Source.Windows.FlashUI")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowPickup")

---@class Source.Windows.WindowPickup.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true, position = sf.Vector2f.new(146, 188) }

function Controller:bind()
    FlashUI.Bind(self, "Advance", function (owner)
        FlashUI.PlayDecision()
        owner:close()
    end)
end

function Controller:open(itemName, onDone)
    self._done = onDone
    self._armed = false
    self:setText("Obtained", Locale.GetContent("FLASH_TEXT_1611"))
    self:setText("ItemName", Locale.ApplyStringLocaleFormat(itemName))
    self.view:reflow()
    FlashUI.Show(self.host, true)
end

function Controller:close()
    local done = self._done
    self._done = nil
    FlashUI.Show(self.host, false)
    if done ~= nil then
        done()
    end
end

function Controller:onTick(_)
    if self.host:getVisible() then
        if self._armed then
            if FlashUI.Cancel() then
                FlashUI.PlayCancel()
                self:close()
            elseif FlashUI.Confirm() then
                FlashUI.PlayDecision()
                self:close()
            end
        end
        self._armed = true
    end
end

return Ui.DefineWindow(View, Controller)
