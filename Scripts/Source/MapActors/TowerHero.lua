local Engine = require("Engine")
local Direction = require("Enums.Engine.Direction")
local Player = require("Source.MapActors.Player")

local Input = Engine.Input
local spriteRows = { [Direction.DOWN] = 0, [Direction.LEFT] = 1, [Direction.RIGHT] = 2, [Direction.UP] = 3 }
local directions = {
    { keys = Input.getUpKeys, x = 0, y = -1, direction = Direction.UP },
    { keys = Input.getDownKeys, x = 0, y = 1, direction = Direction.DOWN },
    { keys = Input.getLeftKeys, x = -1, y = 0, direction = Direction.LEFT },
    { keys = Input.getRightKeys, x = 1, y = 0, direction = Direction.RIGHT }
}

---@class Source.MapActors.TowerHero
local TowerHero = {}

function TowerHero:_getContinueMoveOffset()
    if self:isInRoute() or not self:getMoveEnabled() or self:getForbiddenMoving() or self:_isSceneInputBlocked() then
        return nil
    end
    for _, key in ipairs(directions) do
        if Input.isActionTriggered(key.keys(), true) then
            self.direction = key.direction
            self._walkTime = 0
            return sf.Vector2i.new(key.x, key.y)
        end
    end
    return nil
end

function TowerHero:onFixedTick(delta)
    local position = self:getMapPosition()
    if self._lastCell ~= nil and self._lastCell ~= position then
        local dx = position.x - self._lastCell.x
        local dy = position.y - self._lastCell.y
        if math.abs(dx) + math.abs(dy) == 1 then
            if dx ~= 0 then
                self.direction = dx < 0 and Direction.LEFT or Direction.RIGHT
            else
                self.direction = dy < 0 and Direction.UP or Direction.DOWN
            end
            self._walkTime = 0
        end
    end
    self._lastCell = position
    Player.onFixedTick(self, delta)
end

---@param delta number
function TowerHero:onLateTick(delta)
    -- Frames 2–5 and 6–8 of each direction are the two foot poses. Frame 9
    -- returns to the original stance, even if the key is no longer depressed.
    local column = 0
    if self._walkTime ~= nil then
        if self._walkTime < 4 / 26 then
            column = 1
        elseif self._walkTime < 7 / 26 then
            column = 3
        else
            self._walkTime = nil
        end
        if self._walkTime ~= nil then
            self._walkTime = self._walkTime + delta
        end
    end
    local row = spriteRows[self.direction]
    self:setTextureRect(sf.IntRect.new(sf.Vector2i.new(column * 32, row * 32), sf.Vector2i.new(32, 32)))
end

return class(TowerHero, Player)
