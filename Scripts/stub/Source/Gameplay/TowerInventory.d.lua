---@meta Source.Gameplay.TowerInventory

local TowerInventory = {}

---@param kind string
---@return string
function TowerInventory.ToolID(kind) end

---@param itemID string
---@return boolean
function TowerInventory.RetainsEmpty(itemID) end

---@param tile integer
---@return string?
function TowerInventory.PickupID(tile) end

---@param attribute string
---@return string
function TowerInventory.SealID(attribute) end

---@param attribute string
---@return string
function TowerInventory.ProofID(attribute) end

---@param player Source.MapActors.Player.Player
---@return boolean
function TowerInventory.HasEmblem(player) end

---@param player Source.MapActors.Player.Player
---@param itemID string
---@param amount integer
function TowerInventory.SetCount(player, itemID, amount) end

---@param instance Source.GameInstance.GameInstance
function TowerInventory.RefreshConditions(instance) end

---@param variables table<string, Source.GameInstance.RecordValue>
---@return table<string, Source.GameInstance.RecordValue>
function TowerInventory.SavedVariables(variables) end

---@param old Source.GameInstance.SaveData
---@return Source.GameInstance.SaveData
function TowerInventory.UpgradeSave(old) end

return TowerInventory
