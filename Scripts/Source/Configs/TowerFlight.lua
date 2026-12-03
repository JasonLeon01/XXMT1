local MapPath = require("Global.Utils.MapPath")
local RegionDict = require("Source.Configs.RegionDict")

local TowerFlight = {}

---@param mapPath string
---@return boolean
function TowerFlight.CanDepart(mapPath)
    local current = MapPath.BasenameWithoutExtension(mapPath)
    if current == "Main_10" or current == "Main_20" or current == "Basement_24" or current == "Basement_25" then
        return false
    end
    for _, floors in pairs(RegionDict) do
        if table.contains(floors, current) then
            return true
        end
    end
    return false
end

return TowerFlight
