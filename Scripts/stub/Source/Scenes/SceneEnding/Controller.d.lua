---@meta Source.Scenes.SceneEnding.Controller

---@class Source.Scenes.SceneEnding.Controller: Internal.UIBase.UiController
---@field new     fun(scene: Source.Scenes.SceneEnding): Source.Scenes.SceneEnding.Controller
---@field model   Source.Scenes.SceneEnding
---@field ui      Internal.UI.Ending
---@field _layers table<string, Engine.ControlBase>
local Controller = {}

---@param phase Source.Scenes.SceneEnding.Phase
---@param frame integer
function Controller:showFrame(phase, frame) end

return Controller
