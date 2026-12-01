local FlashUI = require("Source.Windows.FlashUI")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowMessage")

---@type fun(key: string): string
local getText = Locale.GetContent

---@class Source.Windows.WindowMessage.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true }

function Controller:init()
    self._inDialogue = false
    self._options = {}
end

function Controller:bind()
    FlashUI.Bind(self, "Advance", function (owner)
        if #owner._options == 0 then
            owner:confirmMessage()
        end
    end)
    FlashUI.Bind(self, "Return", self.onReturn)
    for index = 1, 4 do
        FlashUI.Bind(self, "Option" .. index, function (owner)
            if owner._options[index] ~= nil then
                owner:_finish(index - 1)
            end
        end)
    end
end

function Controller:isInDialogue()
    return self._inDialogue
end

function Controller:isAwaitingMessageConfirm()
    return self._inDialogue and #self._options == 0
end

function Controller:getSelectionResult()
    return self._selectionResult
end

function Controller:confirmMessage()
    if self:isAwaitingMessageConfirm() then
        self:_finish(0)
        return true
    end
    return false
end

function Controller:cancelDialogue()
    self._inDialogue = false
    self._onFinished = nil
    FlashUI.Show(self.host, false)
end

function Controller:_finish(index)
    if not self._inDialogue then
        return
    end
    self._selectionResult = index
    local done = self._onFinished
    self:cancelDialogue()
    if done ~= nil then
        done()
    end
end

function Controller:onReturn()
    if self:isAwaitingMessageConfirm() then
        self:confirmMessage()
    elseif self._allowCancel then
        self:_finish(-1)
    end
end

function Controller:_start(done, cancel)
    self._selectionResult = nil
    self._allowCancel = cancel
    self._onFinished = done
    self._inDialogue = true
    self._index = 1
    self._armed = false
    FlashUI.Show(self.host, true)
end

function Controller:setMessage(_, name, message, done, key)
    self:_start(done, true)
    self._key = key
    self:refreshMessage(name, message)
end

function Controller:setSelection(_, name, options, allowCancel, done, key)
    self:_start(done, allowCancel ~= false)
    self._key = key
    self:refreshSelection(name, options)
end

function Controller:refreshMessage(name, message)
    self._options = {}
    self._name = name
    self._message = message
    self:_layout()
end

function Controller:refreshSelection(name, options)
    self._options = options
    self._name = ""
    self._message = name
    self:_layout()
end

function Controller:_layout()
    local id = (self._key or ""):match("TOWER_%u+_(%d+)")
    local chosen = false
    local choices = #self._options > 0
    if choices then
        local merchants = { ["1467"] = "TOWER_GEM_SELLER", ["1497"] = "TOWER_TEXT_1496", ["1551"] = "TOWER_TEXT_1490" }
        self._name = merchants[id] and getText(merchants[id]) or ""
    end
    local fields = { "DialoguePanel", "Speaker", "Message", "Options" }
    local defaultPos = sf.Vector2f.new(237, 63)
    FlashUI.RefreshText(self)
    for name, control in pairs(self.ui.controls) do
        local symbol, top, messageHash, speakerHash, optionHash = name:match("^Page(%d+)Y(%d+)M(%x+)N(%x+)O(%x+)$")
        if symbol ~= nil then
            local match = symbol == id and FlashUI.Digest(self._message) == messageHash
                and (FlashUI.Digest(self._name) == speakerHash) and (not choices
                    or FlashUI.Digest(table.concat(self._options, "\n")) == optionHash)
                and FlashUI.Digest(getText("FLASH_TEXT_250")) == "ee3acd89"
            control:setVisible(match)
            if match then
                chosen = true
                defaultPos = sf.Vector2f.new(237, assert(tonumber(top)))
            end
        end
    end
    self.host:setPosition(defaultPos)
    for _, name in ipairs(fields) do
        self.ui.controls[name]:setVisible(not chosen)
    end
    if not chosen then
        self:setText("Speaker", self._name)
        self:setText("Message", self._message)
        self:setText("Options", table.concat(self._options, "\n"))
    end
    for name, control in pairs(self.ui.controls) do
        if name:match("^DialogueText250") then
            control:setVisible(
                not chosen and not choices
                    and ((name:match("Ink_") ~= nil) == (FlashUI.Digest(getText("FLASH_TEXT_250")) == "ee3acd89"))
            )
        end
    end
    self.ui.controls.Advance:setVisible(not choices)
    self.ui.controls.Advance:setActive(not choices)
    self.ui.controls.OptionCursor:setVisible(choices)
    for index = 1, 4 do
        local hit = self:requireControl("Option" .. index)
        ---@cast hit Engine.Button
        hit:setActive(index <= #self._options)
        hit:setVisible(index <= #self._options)
    end
    self.view:reflow()
    self._choiceX = id == "1551" and 42 or 82
    self:_positionOptions(chosen)
end

function Controller:_positionOptions(original)
    if #self._options == 0 then
        return
    end
    self._firstChoiceY = original and 125 or 62
    for index = 1, #self._options do
        self.ui.controls["Option" .. index]:setPosition(sf.Vector2f.new(0, self._firstChoiceY + (index - 1) * 31))
    end
    self.ui.controls.OptionCursor:setPosition(sf.Vector2f.new(
            self._choiceX,
            self._firstChoiceY + (self._index - 1) * 31
                + 5
        ))
end

function Controller:onTick(_)
    if not self._inDialogue then
        return
    end
    if not self._armed then
        self._armed = true
        return
    end
    if FlashUI.Cancel() then
        self:onReturn()
    elseif FlashUI.Confirm() then
        self:_finish(self._index - 1)
    elseif #self._options > 0 then
        local step = FlashUI.Step()
        if step ~= 0 then
            self._index = math.max(1, math.min(#self._options, self._index + step))
            self.ui.controls.OptionCursor:setPosition(sf.Vector2f.new(
                    self._choiceX,
                    self._firstChoiceY + (self._index - 1) * 31
                        + 5
                ))
        end
    end
end

return Ui.DefineWindow(View, Controller)
