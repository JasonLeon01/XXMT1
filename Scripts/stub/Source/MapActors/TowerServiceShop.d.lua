---@meta Source.MapActors.TowerServiceShop
---@class Source.MapActors.TowerServiceShop.Action
---@field label      string
---@field leave      string
---@field available  fun(player: Source.MapActors.Player.Player): boolean
---@field perform    fun(player: Source.MapActors.Player.Player)
---@class Source.MapActors.TowerServiceShop.Terms
---@field action     Source.MapActors.TowerServiceShop.Action?
---@field levelBonus table<string, integer>?
---@class Source.MapActors.TowerServiceShop        : Source.MapActors.ConditionalActor
---@field service    string
local ServiceShop = {}
---@return Source.MapActors.TowerServiceShop.Terms
function ServiceShop:getTerms() end
return ServiceShop
