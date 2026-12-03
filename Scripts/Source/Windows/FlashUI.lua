local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local GameSystem = require("Source.System")
local Locale = require("Source.Locale.Core")

local Input = Engine.Input
local FlashUI = {}

-- The in-game selection cursor is sound sprite 1625, frame 4.
function FlashUI.PlayCursor()
    GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/1618.mp3")
end

function FlashUI.PlayDecision()
    GlobalCore.AudioManager.playSound(GameSystem.GetDecisionSE())
end

function FlashUI.PlayCancel()
    GlobalCore.AudioManager.playSound(GameSystem.GetCancelSE())
end

-- Original artwork is associated with its default zh_CN wording. Workbook
-- edits use a native PlainText control at the same authored location.
function FlashUI.Digest(value)
    local hash = 2166136261
    for index = 1, #value do
        hash = ((hash ~ value:byte(index)) * 16777619) & 0xffffffff
    end
    return string.format("%08x", hash)
end

function FlashUI.RefreshText(controller)
    for name, image in pairs(controller.ui.controls) do
        local stem, symbol, hash = name:match("^(%a+Text(%d+))Ink_(%x+)$")
        if stem ~= nil then
            local value = Locale.GetContent("FLASH_TEXT_" .. symbol)
            local cached = FlashUI.Digest(value) == hash
            image:setVisible(cached)
            controller.ui.controls[stem .. "Text"]:setVisible(not cached)
            controller:setText(stem .. "Text", cached and "" or value)
        end
    end
    controller.view:reflow()
end

function FlashUI.Bind(controller, name, action)
    local control = controller.ui.controls[name]
    control:setCanReceiveFocus(false)
    control:addClickCallback(controller:bindCallback(action))
end

local function isMouseChoiceInput()
    return Input.isMouseInputMode() and Input.getInputHintDevice() == Engine.InputHintDevice.KeyboardMouse
        and not Input.isTouchActive() and not Input.isTouchEnded()
end

-- selectRow returns true when it moves the shared keyboard/gamepad cursor.
-- A native touch tap has a position but no mouse button.
function FlashUI.BindChoice(controller, name, selectRow, confirmRow)
    local control = controller:requireControl(name)
    ---@cast control Engine.Button
    control:setCanReceiveFocus(false)
    local hover = controller:bindCallback(function (owner)
        if isMouseChoiceInput() then
            selectRow(owner)
        end
    end)
    control:addHoverCallback(hover)
    control:addMouseMovedCallback(hover)
    control:addClickCallback(controller:bindCallback(function (owner, _, event)
            if event.button == nil then
                if not selectRow(owner) then
                    confirmRow(owner)
                end
            elseif event.button == sf.Mouse.Button.Left and isMouseChoiceInput() then
                selectRow(owner)
                confirmRow(owner)
            end
        end))
end

function FlashUI.Confirm()
    return Input.getKeyPressed(sf.Keyboard.Key.Enter, true) or Input.getKeyPressed(sf.Keyboard.Key.Space, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getA(), true)
end

function FlashUI.Cancel()
    return Input.isActionTriggered(Input.getCancelKeys(), true)
end

function FlashUI.Step()
    if Input.isActionTriggered(Input.getUpKeys(), true) or Input.isActionTriggered(Input.getLeftKeys(), true) then
        return -1
    end
    if Input.isActionTriggered(Input.getDownKeys(), true) or Input.isActionTriggered(Input.getRightKeys(), true) then
        return 1
    end
    return 0
end

function FlashUI.Show(host, visible)
    host:setVisible(visible)
    host:setActive(visible)
    if visible then
        host:requestKeyboardFocus()
    end
end

return FlashUI
