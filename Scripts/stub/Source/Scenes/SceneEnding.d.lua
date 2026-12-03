---@meta Source.Scenes.SceneEnding

---@class Source.Scenes.SceneEnding.Track
---@field first      integer
---@field last       integer
---@field x          integer | integer[]
---@field y          integer | integer[]
---@field alpha      integer | integer[]
---@field locale     string?
---@field digest     string?
---@field lettering  [integer, integer, integer]?
---@field secondPage integer?

---@class Source.Scenes.SceneEnding.Phase
---@field frames integer
---@field tracks table<string, Source.Scenes.SceneEnding.Track>
---@field links  table<string, string>?

---@class Source.Scenes.SceneEnding: GlobalCore.SceneBase
---@field new       fun(): Source.Scenes.SceneEnding
---@field _phase    string
---@field _frame    integer
---@field _elapsed  number
---@field _ended    boolean?
---@field _returning boolean?
---@field _timeline table<string, Source.Scenes.SceneEnding.Phase>
---@field _view     Source.Scenes.SceneEnding.Controller
---@field _music    sf.Music?
local Scene = {}

---@param rootFrame integer
function Scene.Play(rootFrame) end

function Scene:returnToTitle() end

return Scene
