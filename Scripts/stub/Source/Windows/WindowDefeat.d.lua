---@meta

---@alias Source.Windows.WindowDefeat.Pose [number, number, integer]

---@class Source.Windows.WindowDefeat.Controller: Internal.UIBase.UiController
---@field ui        Internal.UI.GameOver
---@field host      Source.Windows.WindowDefeat
---@field _scene    Source.Scenes.SceneMap.SceneMap
---@field _timeline { map: Source.Windows.WindowDefeat.Pose[], battle: Source.Windows.WindowDefeat.Pose[] }
---@field _frames   Source.Windows.WindowDefeat.Pose[]
---@field _phase    string
---@field _elapsed  number
---@field _frame    integer
---@field _choice   integer
---@field _armed    boolean
---@field _load     Source.Windows.WindowSaveLoad | nil
local Controller = {}

---@param scene Source.Scenes.SceneMap.SceneMap
function Controller:init(scene) end

---@param inBattle boolean
function Controller:open(inBattle) end

---@return boolean
function Controller:isBlocking() end

---@param index integer
function Controller:advance(index) end

function Controller:showPrompt() end
function Controller:goBack() end
function Controller:quit() end
function Controller:openLoad() end

---@param deltaTime number
function Controller:onTick(deltaTime) end

function Controller:dispose() end

---@param index integer
---@return boolean
function Controller:_select(index) end

function Controller:_confirmSelected() end
