local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local FlashUI = require("Source.Windows.FlashUI")
local Controller = require("Source.Scenes.SceneEnding.Controller")

---@class Source.Scenes.SceneEnding: GlobalCore.SceneBase
local Scene = {}

function Scene.Play(rootFrame)
    assert(rootFrame == 243 or rootFrame == 244, "Unknown Flash ending")
    local nextScene = Scene.new()
    nextScene._phase = tostring(rootFrame)
    GlobalCore.SceneManager.setScene(nextScene)
end

function Scene:onCreate()
    GlobalCore.AudioManager.stopMusic("BGM")
    GlobalCore.AudioManager.stopSound()
    local timeline = Engine.loadData("./Data/Flash/Endings.json")
    assert(Class.isInstance(timeline, "table") and timeline.credits ~= nil, "Invalid ending timeline")
    ---@cast timeline table<string, Source.Scenes.SceneEnding.Phase>
    self._timeline = timeline
    self._elapsed = 0
    self._frame = 0
    self._view = Controller.new(self)
    self._view:mount(self:getUIManager(), GlobalCore.Display.getGameSize())
    self:onTick(0)
end

function Scene:onTick(dt)
    if self._ended then return end
    self._elapsed = self._elapsed + dt * 26
    local phase = self._timeline[self._phase]
    while self._phase ~= "credits" and self._elapsed >= phase.frames do
        self._elapsed = self._elapsed - phase.frames
        if self._phase == "title" then
            self._phase = "credits"
            self._music = GlobalCore.AudioManager.playMusic("BGM", "/Game/Assets/Musics/Credits.mp3")
            if self._music ~= nil then self._music:setLooping(false) end
        else
            self._phase = "title"
        end
        phase = self._timeline[self._phase]
        self._frame = 0
    end
    local frame = math.min(phase.frames, math.floor(self._elapsed) + 1)
    if frame ~= self._frame then
        self._frame = frame
        self._view:showFrame(phase, frame)
    end
    if self._phase == "credits" and frame == phase.frames then
        self._ended = true
        self._view.ui.controls.Continue:setVisible(true)
        self._view.ui.controls.Continue:setActive(true)
        GlobalCore.AudioManager.stopMusic("BGM")
    end
end

function Scene:onInput()
    if self._ended and (Engine.Input.isActionTriggered(Engine.Input.getConfirmKeys(), true) or FlashUI.Confirm()) then
        self:returnToTitle()
    end
end

function Scene:returnToTitle()
    if not self._ended or self._returning then return end
    self._returning = true
    FlashUI.PlayDecision()
    local SceneTitle = require("Source.Scenes.SceneTitle")
    GlobalCore.SceneManager.setScene(SceneTitle.new())
end

function Scene:onDestroy()
    GlobalCore.AudioManager.stopMusic("BGM")
    self._view:dispose()
end

return class(Scene, GlobalCore.SceneBase)
