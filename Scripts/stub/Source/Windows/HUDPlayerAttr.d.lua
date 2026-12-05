---@meta

---@class Source.Windows.PlayerAttrHUD.Controller: Internal.UIBase.UiController
---@field host                    Source.Windows.PlayerAttrHUD
---@field ui                      Internal.UI.PlayerAttrHUD
---@field _inst                   Source.GameInstance.GameInstance
---@field _battleStatus           integer?
---@field private _joystickBounds sf.FloatRect?
---@field _openMenu               fun()
---@field _shortcuts              table<string, fun(): boolean>
local Controller = {}

---@param inst              Source.GameInstance.GameInstance
---@param openMenuCallback  fun()
---@param shortcutCallbacks table<string, fun(): boolean>
function Controller:init(inst, openMenuCallback, shortcutCallbacks) end

---@param inst Source.GameInstance.GameInstance
function Controller:setInstance(inst) end

function Controller:refresh() end

function Controller:_refreshStatus() end

---@param status integer?
function Controller:setBattleStatus(status) end

function Controller:bind() end

---@param name string
function Controller:setFloorName(name) end

---@param bounds sf.FloatRect?
function Controller:setVirtualJoystickBounds(bounds) end

---@private
function Controller:_placeResources() end
