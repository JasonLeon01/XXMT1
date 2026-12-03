local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.GameOver")
local FlashUI = require("Source.Windows.FlashUI")
local WindowSaveLoad = require("Source.Windows.WindowSaveLoad")

---@class Source.Windows.WindowDefeat.Controller
local Controller = {
    windowOptions = { screen = true, hidden = true, focusable = true }
}

function Controller:init(scene)
    self._scene = scene
    self._phase = "closed"
    local timeline = Engine.loadData("./Data/Flash/Presentation.json")
    assert(Class.isInstance(timeline, "table"), "Expected Flash presentation data")
    ---@cast timeline table
    assert(Class.isInstance(timeline.map, "table") and Class.isInstance(timeline.battle, "table"))
    ---@cast timeline { map: Source.Windows.WindowDefeat.Pose[], battle: Source.Windows.WindowDefeat.Pose[] }
    self._timeline = timeline
    FlashUI.Bind(self, "Return", Controller.goBack)
    for index, name in ipairs({ "Load", "Quit" }) do
        FlashUI.BindChoice(self, name, function (owner)
            return owner:_select(index)
        end, self._confirmSelected
        )
    end
end

function Controller:open(inBattle)
    self._phase = "animation"
    self._frames = inBattle and self._timeline.battle or self._timeline.map
    self._elapsed = 0
    self._frame = 0
    self._choice = 1
    self.ui.controls.Prompt:setActive(false)
    self.ui.controls.Prompt:setVisible(false)
    self.ui.controls.Moving:setVisible(true)
    FlashUI.RefreshText(self)
    FlashUI.Show(self.host, true)
    self.host:setZOrder(20)
    GlobalCore.AudioManager.stopMusic("BGM")
    GlobalCore.AudioManager.stopSound()
    self:advance(1)
end

function Controller:isBlocking()
    return self._phase ~= "closed"
end

function Controller:advance(index)
    if self._frame < 2 and index >= 2 then
        GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/1375.mp3")
    end
    self._frame = index
    if index > #self._frames then
        self:showPrompt()
        return
    end
    local pose = assert(self._frames[index])
    self.ui.controls.Moving:setPosition(sf.Vector2f.new(pose[1], pose[2]))
    local tint = sf.Color.new(255, 255, 255, pose[3])
    self.ui.controls.DefeatText1377Text:setColour(tint)
    self.ui.controls.DefeatText1377Ink_31d5296f:setColour(tint)
end

function Controller:showPrompt()
    self._phase = "prompt"
    self._armed = false
    self._scene._windowBattle:setVisible(false)
    self.ui.controls.Moving:setVisible(false)
    self.ui.controls.Prompt:setVisible(true)
    self.ui.controls.Prompt:setActive(true)
    self:_select(self._choice)
    FlashUI.Show(self.host, true)
end

function Controller:_select(index)
    local changed = self._choice ~= index
    self._choice = index
    if changed then FlashUI.PlayCursor() end
    self.ui.controls.DefeatCursor:setPosition(sf.Vector2f.new(87, index == 1 and 60 or 94))
    return changed
end

function Controller:_confirmSelected()
    if self._phase ~= "prompt" then return end
    FlashUI.PlayDecision()
    if self._choice == 1 then
        self:openLoad()
    else
        self:quit()
    end
end

function Controller:goBack()
    if self._phase == "animation" then
        FlashUI.PlayCancel()
        self:showPrompt()
    elseif self._phase == "prompt" then
        FlashUI.PlayCancel()
        self:quit()
    end
end

function Controller:quit()
    if self._phase ~= "prompt" then
        return
    end
    local SceneTitle = require("Source.Scenes.SceneTitle")
    self._phase = "closed"
    GlobalCore.SceneManager.setScene(SceneTitle.new())
end

function Controller:openLoad()
    if self._phase ~= "prompt" then
        return
    end
    self._phase = "load"
    FlashUI.Show(self.host, false)
    if self._load == nil then
        self._load = WindowSaveLoad.new(
            true, nil,
            function ()
                self:showPrompt()
            end,
            function (instance)
                local SceneMap = require("Source.Scenes.SceneMap")
                local nextScene = SceneMap.new()
                nextScene:setInst(instance)
                self._phase = "closed"
                GlobalCore.SceneManager.setScene(nextScene)
            end
        )
        self._load:mount(assert(self._scene:getUIManager()))
        self._load:setZOrder(21)
    end
    self._load:open()
end

function Controller:onTick(deltaTime)
    if self._phase == "animation" then
        self._elapsed = self._elapsed + deltaTime
        local index = 1 + math.floor(self._elapsed * 26)
        if index ~= self._frame then
            self:advance(index)
        end
    elseif self._phase == "prompt" then
        if not self._armed then
            self._armed = true
            return
        end
        local step = FlashUI.Step()
        if step ~= 0 then
            self:_select(step > 0 and 2 or 1)
        end
        if FlashUI.Cancel() then
            self:goBack()
        elseif FlashUI.Confirm() then
            self:_confirmSelected()
        end
    end
end

function Controller:dispose()
    if self._load ~= nil then
        self._load:dispose()
    end
    super(Controller, self).dispose()
end

return Ui.DefineWindow(View, Controller)
