local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local ActionKind = require("Enums.Engine.ActionKind")

local TimeManager = GlobalCore.TimeManager

local PlaytestFastForward = {}
local speedKey = { Engine.InputActionKey.new({ kind = ActionKind.Key, code = sf.Keyboard.Key.P }) }
---@type AsyncioTask?
local task
---@type number?
local previousSpeed

local function restoreSpeed()
    if previousSpeed ~= nil then
        TimeManager.setSpeed(previousSpeed)
        previousSpeed = nil
    end
end

local function watchKey()
    while true do
        if Engine.Input.isActionHeld(speedKey) then
            if previousSpeed == nil then
                previousSpeed = TimeManager.getSpeed()
                TimeManager.setSpeed(10)
            end
        else
            restoreSpeed()
        end
        asyncio.sleep(0)
    end
end

function PlaytestFastForward.SetEnabled(enabled)
    if enabled then
        if task == nil then task = asyncio.create_task(watchKey) end
    elseif task ~= nil then
        asyncio.cancel_task(task)
        task = nil
        restoreSpeed()
    end
end

return PlaytestFastForward
