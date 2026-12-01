---@meta

---@class Source.Windows.WindowItem.Controller: Internal.UIBase.UiController
---@field host             Source.Windows.WindowItem
---@field ui               Internal.UI.WindowItem
---@field _player          Source.MapActors.Player.Player
---@field _scene           Source.Scenes.SceneMap.SceneMap
---@field _kind            string | nil
---@field _armed           boolean
---@field _onUseCallback   fun() | nil
---@field _onCloseCallback fun() | nil
local Controller = {}

---@param player  Source.MapActors.Player.Player
---@param onClose fun() | nil
function Controller:init(player, onClose) end

---@param scene Source.Scenes.SceneMap.SceneMap
---@param kind  string
function Controller:open(scene, kind) end

function Controller:bind() end

---@param player Source.MapActors.Player.Player
function Controller:setPlayer(player) end

function Controller:refreshLocale() end

---@param onHidden fun() | nil
function Controller:close(onHidden) end

---@param callback fun()
function Controller:setOnCloseCallback(callback) end

---@param callback fun()
function Controller:setOnUseCallback(callback) end

function Controller:closeByCancel() end

function Controller:useSelectedItem() end
