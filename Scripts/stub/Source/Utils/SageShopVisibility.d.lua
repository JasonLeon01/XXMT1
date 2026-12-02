---@meta Source.Utils.SageShopVisibility
local Visibility = {}

---@param actor       Engine.Actor
---@param showUpgrade boolean
function Visibility.Observe(actor, showUpgrade) end

---@param actor Engine.Actor
function Visibility.Forget(actor) end

return Visibility
