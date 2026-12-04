---@meta

---@class Source.Windows.WindowTowerTool.Controller: Internal.UIBase.UiController
---@field host             Source.Windows.WindowTowerTool
---@field ui               Internal.UI.WindowTowerTool
---@field _player          Source.MapActors.Player.Player
---@field _scene           Source.Scenes.SceneMap.SceneMap
---@field _kind            string | nil
---@field _armed           boolean
---@field _movementEnabled boolean
---@field _index           integer
local Controller = {}

---@param scene Source.Scenes.SceneMap.SceneMap
function Controller:init(scene) end

---@param kind string
---@param movementEnabled boolean
function Controller:open(kind, movementEnabled) end

function Controller:bind() end

function Controller:refreshLocale() end

function Controller:close() end

function Controller:onReturn() end

function Controller:useSelectedItem() end

---@param index integer
---@return boolean
function Controller:_select(index) end

function Controller:_confirmSelected() end
