local Engine = require("Engine")
local GlobalCore = require("GlobalCore")

local Input = Engine.Input
---@class Source.Scenes.SceneTitle.Pointer
local Pointer = {}
local directions = { { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }
local freeLag = { 5, 6, 5.5, 6.5 }
local targetLag = { 3, 4, 3.5, 4.5 }

local function move(point, x, y, divisor)
    point.x = point.x + (x - point.x) / divisor
    point.y = point.y + (y - point.y) / divisor
end

function Pointer:init(ui)
    self._ui = ui
    self._elapsed = 0.0
    self._steps = 0
    self._visible = false
    self._hoverFrame = 0
    self._cross = { x = -211, y = -3 }
    self._fill = { x = -210.5, y = -4 }
    self._corners = { { x = -259, y = -29 }, { x = -156, y = -30 }, { x = -260, y = 13 }, { x = -156, y = 13 } }
    ui.controls.Pointer:setVisible(false)
    ui.controls.Pointer:setActive(false)
end

function Pointer:track(button)
    self._target = button
    self._hoverFrame = 0
end

function Pointer:update(dt, enabled)
    if Input.isMouseMoved() then
        self._visible = true
    end
    local pos = Input.getMousePosition()
    local scale = GlobalCore.Display.getScale()
    local x, y = pos.x / scale, pos.y / scale
    local inside = x >= 0 and x < 570 and y >= 0 and y < 410
    local visible = enabled and self._visible and inside and not LUDORK_MOBILE
    self._ui.controls.Pointer:setVisible(visible)
    if not visible then
        return
    end
    self._elapsed = self._elapsed + dt * 26
    if self._target ~= nil then
        local bounds = self._target:getAbsoluteBounds()
        x, y = (bounds.position.x + bounds.size.x / 2) / scale, (bounds.position.y + bounds.size.y / 2) / scale
    end
    local captured = self._target ~= nil
    while self._elapsed >= 1 do
        self._elapsed = self._elapsed - 1
        self._steps = self._steps + 1
        self._hoverFrame = captured and self._hoverFrame % 16 + 1 or 0
        -- The original two-frame cursor clip updates its spring positions on frame one.
        if self._steps % 2 == 1 then
            for i, corner in ipairs(self._corners) do
                local sign = assert(directions[i])
                move(
                    corner, x + sign[1] * (captured and 75 or 20), y + sign[2] * (captured and 23 or 15),
                    captured and targetLag[i] or freeLag[i]
                )
                self._ui.controls["PointerCorner" .. i]:setPosition(sf.Vector2f.new(corner.x - 11, corner.y - 11))
            end
            move(self._cross, x, y, captured and 2 or 4)
            move(self._fill, x, y, captured and 3 or 6)
        end
    end
    local first, last = assert(self._corners[1]), assert(self._corners[4])
    local w = math.abs(first.x - last.x)
    local h = math.abs(first.y - last.y)
    local fill = self._ui.controls.PointerFill
    fill:setTextureRect(Engine.ToIntRect(87 * self._hoverFrame, 0, 87, 42))
    fill:setScale(sf.Vector2f.new(w / 87, h / 42))
    fill:setPosition(sf.Vector2f.new(self._fill.x - w / 2, self._fill.y - h / 2))
    self._ui.controls.PointerCross:setPosition(sf.Vector2f.new(self._cross.x - 11, self._cross.y - 11))
end

return class(Pointer)
