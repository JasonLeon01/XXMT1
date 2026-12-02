---@meta

---@class Source.Windows.WindowTowerCommands.Controller: Internal.UIBase.UiController
---@field host             Source.Windows.WindowTowerCommands
---@field ui               Internal.UI.WindowTowerCommands
---@field _player          Source.MapActors.Player.Player
---@field _scene           Source.Scenes.SceneMap.SceneMap
---@field _restartPage     boolean
---@field _index           integer
---@field _available       string[]
---@field _armed           boolean
---@field _movementEnabled boolean
---@field _previousIndex   integer
local Controller = {}

---@param scene Source.Scenes.SceneMap.SceneMap
function Controller:init(scene) end

function Controller:open() end

function Controller:close() end

function Controller:onReturn() end

---@param name string
function Controller:choose(name) end

function Controller:refreshRows() end

---@param yes boolean
function Controller:_restart(yes) end

function Controller:_moveCursor() end

---@param index integer
---@return boolean
function Controller:_select(index) end

function Controller:_confirmSelected() end
