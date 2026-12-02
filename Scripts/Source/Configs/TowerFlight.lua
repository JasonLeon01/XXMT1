local RegionDict = require("Source.Configs.RegionDict")

local TowerFlight = {}

---@param current string
---@return boolean
function TowerFlight.CanDepart(current)
    -- Of the main-tower floors in this stage, only 10F blocks departure.
    return current ~= "Main_10" and table.contains(RegionDict.MainTower, current)
end

return TowerFlight
