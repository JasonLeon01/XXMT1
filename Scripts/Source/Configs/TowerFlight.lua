local MapPath = require("Global.Utils.MapPath")
local RegionDict = require("Source.Configs.RegionDict")
local TowerCells = require("Source.Gameplay.TowerCells")

local TowerFlight = {}

---@param instance Source.GameInstance.GameInstance
---@return boolean
function TowerFlight.CanDepart(instance)
    local mapPath = assert(instance:getCurrentMapPath())
    local current = MapPath.BasenameWithoutExtension(mapPath)
    if current == "Main_10" or current == "Main_20" or current == "Basement_24" or current == "Basement_25" then
        return false
    end
    if current == "Magic_05" and TowerCells.HasUnbeatenMirror(instance, mapPath) then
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
