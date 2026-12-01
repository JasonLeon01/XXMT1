---@meta

---@class Source.Windows.WindowMenu.Controller: Internal.UIBase.UiController
---@field host              Source.Windows.WindowMenu
---@field ui                Internal.UI.WindowMenu
---@field _player           Source.MapActors.Player.Player
---@field _scene            Source.Scenes.SceneMap.SceneMap
---@field _restartPage      boolean
---@field _index            integer
---@field _available        string[]
---@field _selecting        boolean
---@field _armed            boolean
---@field _moveRestoreGuard fun(): boolean
local Controller = {}

---@param scene Source.Scenes.SceneMap.SceneMap
function Controller:init(scene) end

---@param player Source.MapActors.Player.Player
function Controller:setPlayer(player) end

---@param guard fun(): boolean
function Controller:setMoveRestoreGuard(guard) end

---@return boolean
function Controller:isBlocking() end

function Controller:open() end

---@param onHidden fun() | nil
function Controller:close(onHidden) end

function Controller:onReturn() end

---@param name string
function Controller:choose(name) end

function Controller:refreshRows() end

---@param yes boolean
function Controller:_restart(yes) end

function Controller:_moveCursor() end
