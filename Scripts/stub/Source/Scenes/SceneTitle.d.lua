---@meta Source.Scenes.SceneTitle
---@class Source.Scenes.SceneTitle: GlobalCore.SceneBase
---@field new                   fun(): Source.Scenes.SceneTitle
---@field _ui                   Source.Scenes.SceneTitle.Controller
---@field showStoryOnCreate     boolean | nil
---@field _inputSuspended       boolean | nil
---@field _configWindow         Internal.UIBase.LazyWindow<Source.Windows.ConfigWindow>
---@field _windowSaveLoad       Internal.UIBase.LazyWindow<Source.Windows.WindowSaveLoad>
---@field private _mapEntryTask AsyncioTask | nil
---@field private _mapEntryCue  sf.Sound | nil
local Scene = {}

---@brief Start with a blind transition effect.
function Scene:onEnter() end

---@brief Create background, command window, and load UI elements.
function Scene:onCreate() end

---@brief Stop title BGM when leaving this scene.
function Scene:onQuit() end

---@brief Ensure title BGM is stopped when scene is destroyed.
function Scene:onDestroy() end

function Scene:startGame() end

function Scene:exitGame() end

function Scene:openLoad() end

---@param handle Internal.UIBase.LazyWindow<Source.Windows.ConfigWindow> | Internal.UIBase.LazyWindow<Source.Windows.WindowSaveLoad>
function Scene:_openHomeWindow(handle) end

function Scene:_resumeHome() end

function Scene:toggleConfig() end

return Scene
