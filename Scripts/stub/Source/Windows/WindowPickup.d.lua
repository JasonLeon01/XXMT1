---@meta

---@class Source.Windows.WindowPickup.Controller: Internal.UIBase.UiController
---@field host   Source.Windows.WindowPickup
---@field ui     Internal.UI.WindowPickup
---@field _done  fun() | nil
---@field _armed boolean
local Controller = {}

---@param itemName string
---@param onDone   fun()
function Controller:open(itemName, onDone) end
function Controller:close() end
