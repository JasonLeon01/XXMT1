---@meta Source.Scenes.SceneInit.Controller

---@class Source.Scenes.SceneInit.Controller: Internal.UIBase.UiController
---@field ui        Internal.UI.Init
---@field _progress number
---@field _metrics  { digitAdvance: integer[], sourceBytes: integer }
---@field new       fun(model: Source.Scenes.SceneInit.SceneInit, logicalSize: sf.Vector2u): Source.Scenes.SceneInit.Controller
local Controller = {}

---@param value number
function Controller:setProgress(value) end

return Controller
