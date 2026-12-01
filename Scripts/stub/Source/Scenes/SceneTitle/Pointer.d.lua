---@meta Source.Scenes.SceneTitle.Pointer
---@class Source.Scenes.SceneTitle.Pointer
---@field new         fun(ui: Internal.UI.Title): Source.Scenes.SceneTitle.Pointer
---@field _ui         Internal.UI.Title
---@field _target     Engine.Button | nil
---@field _elapsed    number
---@field _steps      integer
---@field _visible    boolean
---@field _hoverFrame integer
---@field _corners    { x: number, y: number } []
---@field _fill       { x: number, y: number }
---@field _cross      { x: number, y: number }
local Pointer = {}

---@param ui Internal.UI.Title
function Pointer:init(ui) end

---@param button Engine.Button | nil
function Pointer:track(button) end

---@param dt      number
---@param enabled boolean
function Pointer:update(dt, enabled) end

return Pointer
