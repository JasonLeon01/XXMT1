-- Source: SWF sprite 1637, frames 2 and 6. Coordinates here are zero-based.
---@type table<string, { [1]: integer, [2]: integer } []>
local arrivals = {
    Main_00 = { { 5, 1 }, { 5, 1 } },
    Main_01 = { { 5, 1 }, { 7, 1 } },
    Main_02 = { { 7, 1 }, { 7, 9 } },
    Main_03 = { { 7, 9 }, { 1, 8 } },
    Main_04 = { { 1, 1 }, { 5, 5 } },
    Main_05 = { { 5, 5 }, { 5, 0 } },
    Main_06 = { { 5, 0 }, { 7, 10 } },
    Main_07 = { { 7, 10 }, { 0, 5 } },
    Main_08 = { { 0, 5 }, { 10, 5 } },
    Main_09 = { { 10, 5 }, { 9, 7 } },
    Main_10 = { { 1, 6 }, { 4, 0 } }
}

local TowerFlight = {}

---@param current string
---@return boolean
function TowerFlight.CanDepart(current)
    return arrivals[current] ~= nil and current ~= "Main_10"
end

---@param current string
---@param target  string
---@return sf.Vector2u?
function TowerFlight.Arrival(current, target)
    local positions = arrivals[target]
    if positions == nil then
        return nil
    end
    -- Equal floors use the upward landing.
    local point = assert(positions[current > target and 2 or 1])
    return sf.Vector2u.new(point[1], point[2])
end

return TowerFlight
