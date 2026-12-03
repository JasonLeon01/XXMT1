local Engine = require("Engine")
local FlashUI = require("Source.Windows.FlashUI")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.WindowMessage")
local WindowBase = require("Internal.UIBase.WindowBase")

---@type fun(key: string): string
local getText = Locale.GetContent

---@class Source.Windows.WindowMessage.Controller
local Controller = {}
Controller.windowOptions = { hidden = true, focusable = true, content = "Content", returnButton = false }

function Controller:init()
    self._inDialogue = false
    self._options = {}
    self._lines = {}
    self._page = 1
    self._pageLines = 5
    self.host:setPauseMarkEnabled(false)
end

function Controller:bind()
    FlashUI.Bind(self, "Advance", self.confirmMessage)
    FlashUI.Bind(self, "AdvanceChoice", self.confirmMessage)
    for index = 1, 4 do
        FlashUI.BindChoice(
            self, "Choose" .. index,
            function (owner)
                return owner:_selectChoice(index)
            end,
            function (owner)
                if owner:_choosing() and owner._options[index] ~= nil then
                    owner:_finish(index - 1)
                end
            end
        )
    end
end

function Controller:isInDialogue()
    return self._inDialogue
end

function Controller:_moreText()
    return #self._lines > self._page * self._pageLines
end

function Controller:_choosing()
    return #self._options > 0 and not self:_moreText()
end

function Controller:isAwaitingMessageConfirm()
    return self._inDialogue and not self:_choosing()
end

function Controller:getSelectionResult()
    return self._selectionResult
end

function Controller:confirmMessage()
    if not self:isAwaitingMessageConfirm() then
        return false
    end
    if self:_moreText() then
        FlashUI.PlayDecision()
        self._page = self._page + 1
        self:_showPage()
    else
        self:_finish(0)
    end
    return true
end

function Controller:cancelDialogue()
    self._inDialogue = false
    self._onFinished = nil
    self.host:hideImmediate()
end

function Controller:_finish(index)
    if not self._inDialogue then
        return
    end
    if index == -1 or self._presentation.purchase and index == 1 then
        FlashUI.PlayCancel()
    elseif #self._options > 0 and not self._presentation.purchase then
        FlashUI.PlayDecision()
    end
    self._selectionResult = index
    local done = self._onFinished
    self:cancelDialogue()
    if done ~= nil then
        done()
    end
end

function Controller:onReturn()
    if #self._options > 0 then
        if self._allowCancel then
            self:_finish(-1)
        end
    else
        self:confirmMessage()
    end
end

function Controller:_start(presentation, done, allowCancel)
    self._selectionResult = nil
    self._allowCancel = allowCancel
    self._onFinished = done
    self._inDialogue = true
    self._index = 1
    self._page = 1
    self._armed = false
    self._presentation = presentation
    FlashUI.Show(self.host, true)
end

function Controller:setMessage(presentation, name, message, done)
    self:_start(presentation, done, true)
    self:refreshMessage(name, message)
end

function Controller:setSelection(presentation, name, message, options, allowCancel, done)
    self:_start(presentation, done, allowCancel ~= false)
    self:refreshSelection(name, message, options)
end

function Controller:refreshMessage(name, message)
    self._options = {}
    self:_setContent(name, message)
end

function Controller:refreshSelection(name, message, options)
    assert(#options <= 4, "WindowMessage supports up to four choices")
    self._options = options
    self:_setContent(name, message)
end

function Controller:_setContent(name, message)
    local choice = #self._options > 0
    self._group = choice and "Choice" or "Speech"
    self._pageLines = choice and 4 or 5
    local group = self._group
    self.ui.controls.Speech:setVisible(not choice)
    self.ui.controls.Speech:setActive(not choice)
    self.ui.controls.Choice:setVisible(choice)
    self.ui.controls.Choice:setActive(choice)
    local x = choice and 255 or 237
    local y = choice and 63 or self._presentation.lower and 223 or 65
    self.host:setPosition(sf.Vector2f.new(x, y))
    local panel = choice and self.ui.controls.Choice or self.ui.controls.Speech
    self.host:resize(panel:getSize())
    self.host:setView(self.host:getDefaultView())
    self:setText(group .. "Name", name)
    self:setText("ContinueText", getText("FLASH_TEXT_250"))

    local portrait = self:requireControl(group .. "Portrait")
    ---@cast portrait Engine.CharacterView
    local texture = self._presentation.texture
    self:requireControl(group .. "PortraitBorder"):setVisible(texture ~= nil)
    portrait:setVisible(texture ~= nil)
    if texture ~= nil then
        portrait:setCharacter(
            texture, self._presentation.rect, sf.Vector2f.new(1, 1), self._presentation.animated,
            self._presentation.interval
        )
    end

    local firstLine = self:requireControl(group .. "Line1")
    ---@cast firstLine Engine.PlainText
    local wrapped = Engine.TextLayout.wrapPlainText(message:gsub("\\n", "\n"), choice and 154 or 199, firstLine)
    self._lines = {}
    for line in (wrapped .. "\n"):gmatch("([^\n]*)\n") do
        self._lines[#self._lines + 1] = line
    end
    self._page = math.min(self._page, math.max(1, math.ceil(#self._lines / self._pageLines)))
    self:_showPage()
end

function Controller:_showPage()
    for row = 1, self._pageLines do
        local line = self._lines[(self._page - 1) * self._pageLines + row]
        self:setText(self._group .. "Line" .. row, line or "")
    end
    local choosing = self:_choosing()
    self:setText("ChoiceContinue", (not choosing and self:_moreText()) and getText("FLASH_TEXT_250") or "")
    self.ui.controls.ChoiceCursor:setVisible(choosing)
    self.ui.controls.AdvanceChoice:setActive(not choosing)
    self.ui.controls.AdvanceChoice:setVisible(not choosing)
    for i = 1, 4 do
        local available = choosing and self._options[i] ~= nil
        self:setText("ChoiceText" .. i, available and self._options[i] or "")
        local hit = self:requireControl("Choose" .. i)
        ---@cast hit Engine.Button
        hit:setVisible(available)
        hit:setActive(available)
    end
    self.view:reflow()
    self:_moveCursor()
end

function Controller:_moveCursor()
    self.ui.controls.ChoiceCursor:setPosition(sf.Vector2f.new(self._presentation.cursorX, 130 + (self._index - 1) * 31))
end

function Controller:_selectChoice(index)
    if not self._inDialogue or not self:_choosing() or self._options[index] == nil or index == self._index then
        return false
    end
    self._index = index
    FlashUI.PlayCursor()
    self:_moveCursor()
    return true
end

function Controller:onTick(deltaTime)
    WindowBase.onTick(self.host, deltaTime)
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
        if self:_choosing() then
            self:_finish(self._index - 1)
        else
            self:confirmMessage()
        end
    elseif self:_choosing() then
        local step = FlashUI.Step()
        if step ~= 0 then
            self:_selectChoice(math.max(1, math.min(#self._options, self._index + step)))
        end
    end
end

return Ui.DefineWindow(View, Controller, WindowBase)
