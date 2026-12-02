---@meta

---@class Source.Windows.WindowBattle.Controller: Internal.UIBase.UiController
---@field ui             Internal.UI.WindowBattle
---@field host           Source.Windows.WindowBattle
---@field _scene         Source.Scenes.SceneMap.SceneMap
---@field _state         Source.Gameplay.TowerBattle.State?
---@field _enemy         Source.MapActors.Enemy?
---@field _onFinished    fun(outcome: string)?
---@field _movement      boolean
---@field _generation    integer
---@field _ringSize      number
---@field _targetSize    number
---@field _captionArt    table<string, { image: Engine.ControlBase, hash: string }>
---@field _showingMirror boolean
---@field _particles Engine.ParticleSystem
---@field _heroHP number?
---@field _monsterHP number?
local Controller = {}

---@param scene Source.Scenes.SceneMap.SceneMap
function Controller:init(scene) end

---@param state      Source.Gameplay.TowerBattle.State
---@param enemy      Source.MapActors.Enemy
---@param onFinished fun(outcome: string)
function Controller:open(state, enemy, onFinished) end

---@return boolean
function Controller:isRunning() end

--- Retreats while the fight is in progress.
function Controller:onReturn() end

--- Tests the timing rings during a silver or gold slime fight.
function Controller:confirm() end
function Controller:refreshLocale() end

---@param key     string
---@param visible boolean
function Controller:setCaption(key, visible) end

---@param visible boolean
function Controller:setTimingVisible(visible) end

function Controller:refreshValues() end
function Controller:strike() end
function Controller:afterStrike() end

--- Shows the reward strip and settles victory automatically after 0.3 seconds.
function Controller:showReward() end
function Controller:startTiming() end

---@param pressed boolean
function Controller:animateTimingHand(pressed) end
function Controller:shrinkRing() end
function Controller:afterTiming() end
function Controller:startFinisher() end
function Controller:endFinisher() end

---@param frame integer
function Controller:introFrame(frame) end

---@param kind  string
---@param style integer
---@param hero  boolean
---@param dx?   number
---@param dy?   number
function Controller:playEffect(kind, style, hero, dx, dy) end

---@param frames integer
---@param action fun(controller: Source.Windows.WindowBattle.Controller)
function Controller:schedule(frames, action) end

---@param name       string
---@param size       number
---@param nativeSize number
function Controller:resizeRing(name, size, nativeSize) end

---@param success boolean
function Controller:resolveTiming(success) end

---@param outcome string
function Controller:finish(outcome) end
