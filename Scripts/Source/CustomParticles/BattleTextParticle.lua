local Engine = require("Engine")
local Data = require("Global.Data")

local BattleTextParticle = {}

function BattleTextParticle.Emit(system, position, delta)
    local motion = Data.GetVector2Curve("Battle/HitTextMotion")
    local duration = motion:getDuration()
    local function update(_dt, elapsed, particle)
        if elapsed >= duration then
            assert(particle:getParent()):removeText(particle)
            return
        end
        local offset = motion:evaluate(elapsed)
        particle:setPosition(sf.Vector2f.new(position.x + offset[1], position.y + offset[2]))
    end
    local healing = delta > 0
    local config = Data.GetPlainTextConfig(healing and "Global/HealingText" or "Global/DamageText")
    local value = (healing and "+" or "") .. string.format("%d", math.abs(delta))
    local particle = Engine.TextParticle.new(system, update, 0, value, config, true)
    local bounds = particle:getLocalBounds()
    particle:setOrigin(bounds.position + bounds.size / 2)
    update(0, 0, particle)
    system:addText(particle)
end

return BattleTextParticle
