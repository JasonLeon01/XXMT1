---@meta Source.Scenes.SceneTitle.Controller

---@class Source.Scenes.SceneTitle.Controller: Internal.UIBase.UiController
---@field ui            Internal.UI.Title
---@field model         Source.Scenes.SceneTitle
---@field new           fun(model: Source.Scenes.SceneTitle): Source.Scenes.SceneTitle.Controller
---@field page          string
---@field index         integer
---@field _pointer      Source.Scenes.SceneTitle.Pointer
---@field _entering     boolean | nil
---@field _tellingStory boolean | nil
local Controller = {}

function Controller:bind() end
function Controller:refresh() end
---@param active boolean
function Controller:setHomeActive(active) end
function Controller:beginOpening() end
function Controller:startStory() end
---@param deltaTime number
function Controller:updatePointer(deltaTime) end
function Controller:handleInput() end
---@param page string
function Controller:setPage(page) end
---@param show    boolean
---@param pressed boolean?
function Controller:highlight(show, pressed) end
---@param action string
function Controller:choose(action) end
function Controller:back() end

return Controller
