local Engine = require("Engine")
local GlobalCore = require("GlobalCore")
local GlobalData = require("Global.Data")
local BattleTextParticle = require("Source.CustomParticles.BattleTextParticle")
local TowerBattle = require("Source.Gameplay.TowerBattle")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local FlashUI = require("Source.Windows.FlashUI")
local View = require("Internal.UI.WindowBattle")

local Input = Engine.Input
---@class Source.Windows.WindowBattle.Controller
local Controller = {
    windowOptions = { hidden = true, screen = true, focusable = true }
}
local FRAME = 1 / 26
local REWARD_HOLD_SECONDS = 0.3
local commonLabels = {
    "BATTLE_VS", "BATTLE_HP_LEFT", "BATTLE_HP_RIGHT", "BATTLE_ATK_LEFT", "BATTLE_ATK_RIGHT", "BATTLE_DEF_LEFT",
    "BATTLE_DEF_RIGHT", "BATTLE_MISS_LEFT", "BATTLE_MISS_RIGHT"
}
local rewardLabels = { "BATTLE_VICTORY", "BATTLE_EXP", "BATTLE_GOLD" }

local function glyphKey(text)
    local id = text:gsub(".", function (byte)
        return string.format("%02x", string.byte(byte))
    end)
    return id
end

local function localizedArtPath(translated, prefix)
    return "/Game/Assets/System/Battle/" .. (prefix or "") .. glyphKey(translated) .. ".png"
end

function Controller:init(scene)
    self._scene = scene
    self._particles = assert(self.ui.controls.Effects:getParticleSystem())
    self._showingMirror = false
    self._state = nil
    self._generation = 0
end

function Controller:bind()
    self._captionArt = {}
    for name, image in pairs(self.ui.controls) do
        local key, hash = name:match("^(BATTLE_[%u_]+)_Art_(%x+)$")
        if key ~= nil and hash ~= nil then
            ---@cast image Engine.Image
            self._captionArt[key] = { image = image, hash = hash }
        end
    end
    local function retreat()
        self:onReturn()
    end
    local function act()
        if self._state ~= nil and self._state.phase == "hit" then
            self:onReturn()
        else
            self:confirm()
        end
    end
    local function bindAction(button, action)
        button:setCanReceiveFocus(false)
        button:addClickCallback(action)
    end
    bindAction(self.ui.controls.Return, retreat)
    bindAction(self.ui.controls.Action, act)
    bindAction(self.ui.controls.TimingTouch, self:bindCallback(Controller.confirm))
end

function Controller:isRunning()
    return self._state ~= nil
end

function Controller:setCaption(key, visible)
    local translated = Locale.GetContent(key)
    local art = self._captionArt[key]
    local authored = FlashUI.Digest(translated) == art.hash
    art.image:setVisible(visible and authored)
    self:setText(key, translated)
    local fallback = assert(self.ui.controls[key])
    ---@cast fallback Engine.PlainText
    fallback:setVisible(visible and not authored)
end

function Controller:refreshLocale()
    if self._state == nil then return end
    for _, key in ipairs(commonLabels) do
        self:setCaption(key, true)
    end
    self:setCaption("BATTLE_RETREAT", self._state.phase ~= "victory")
    for _, key in ipairs(rewardLabels) do
        self:setCaption(key, self._state.phase == "victory")
    end
    self:setText("MonsterName", Locale.ApplyStringLocaleFormat(assert(self._enemy).attributes.name))
    self:setText("HeroName", Locale.GetContent("BATTLE_HERO"))
    self.view:reflow()
end

---@param self Source.Windows.WindowBattle.Controller
---@param portrait Engine.Image
---@param delta number
local function showHit(self, portrait, delta)
    local controls = self.ui.controls
    local center = controls.Panel:getPosition() + portrait:getPosition() + portrait:getSize() / 2
    BattleTextParticle.Emit(self._particles, center - controls.Effects:getPosition(), delta)
end

function Controller:refreshValues()
    local s = assert(self._state)
    local m = s.monster
    local controls = self.ui.controls
    local heroHP = s.hp + (s.phase == "victory" and s.energy or 0)
    if self._heroHP ~= nil and heroHP ~= self._heroHP then
        showHit(self, controls.HeroPortrait, heroHP - self._heroHP)
    end
    if self._monsterHP ~= nil and m.hp ~= self._monsterHP then
        showHit(self, controls.MonsterPortrait, m.hp - self._monsterHP)
    end
    self._heroHP, self._monsterHP = heroHP, m.hp
    for key, value in pairs({
        MonsterHP = m.hp,
        MonsterATK = m.attack,
        MonsterDEF = m.defense,
        MonsterMISS = m.miss,
        HeroHP = heroHP,
        HeroATK = s.attack,
        HeroDEF = s.defense,
        HeroMISS = s.miss
    }) do
        self:setText(key, tostring(value))
    end
    self.view:reflow()
end

---@param self    Source.Windows.WindowBattle.Controller
---@param seconds number
---@param action  fun(controller: Source.Windows.WindowBattle.Controller)
local function scheduleAfter(self, seconds, action)
    local generation = self._generation
    self._scene:addTimer(seconds, function ()
        ---@diagnostic disable-next-line: preferred-local-alias, compare the live generation when the timer fires
        if self._generation == generation and self._state ~= nil then
            action(self)
        end
    end)
end

function Controller:schedule(frames, action)
    scheduleAfter(self, frames * FRAME, action)
end

function Controller:open(state, enemy, onFinished)
    assert(self._state == nil)
    self._generation = self._generation + 1
    self._state, self._enemy, self._onFinished = state, enemy, onFinished
    self._heroHP, self._monsterHP = nil, nil
    self._movement = state.player:getMoveEnabled()
    state.player:setMoveEnabled(false)
    self.host:setVisible(true)
    self.host:setActive(true)
    self.host:setZOrder(15)
    self.host:requestKeyboardFocus()
    local form = state.player:getStandingForm()
    local heroRect = Engine.ToIntRect(form * 32, 0, 32, 32)
    self.ui.controls.HeroPortrait:setTextureRect(heroRect)
    local portrait = self.ui.controls.MonsterPortrait
    local mirror = state.monster.id == 48
    if mirror ~= self._showingMirror then
        local sheet = mirror and "Hero" or "Monsters"
        self:setProperty("MonsterPortrait", "texture", "/Game/Assets/System/Battle/" .. sheet .. ".png")
        self._showingMirror = mirror
    end
    if mirror then
        portrait:setTextureRect(heroRect)
    else
        local id = state.monster.id - 1
        ---@cast id integer
        portrait:setTextureRect(Engine.ToIntRect(id % 8 * 32, math.floor(id / 8) * 32, 32, 32))
    end
    self.ui.controls.Action:setVisible(true)
    self.ui.controls.Rewards:setVisible(false)
    self.ui.controls.RewardExp:setVisible(false)
    self.ui.controls.RewardGold:setVisible(false)
    self:setTimingVisible(false)
    self:refreshLocale()
    self:refreshValues()
    self:schedule(2, Controller.strike)
end

function Controller:playEffect(kind, style, hero, dx, dy)
    if kind == "Miss" then
        local caption = Locale.GetContent("BATTLE_MISSED")
        if not Engine.assetExists("/Game/Assets/Animations/Battle/Miss_" .. glyphKey(caption) .. "_2.png") then
            local prompt = self.ui.controls.TimingPrompt
            self:setText("TimingPrompt", caption)
            prompt:setPosition(sf.Vector2f.new(hero and 470 or 181, 156))
            prompt:setVisible(true)
            self:schedule(7, function () prompt:setVisible(false) end)
            GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/1041.mp3")
            return
        end
    end
    local name = "Battle" .. kind .. tostring(style)
    local animation = GlobalCore.Animation.new(GlobalData.GetAnimation(name), false)
    animation:setPosition(sf.Vector2f.new((hero and 511 or 223) + (dx or 0), 175 + (dy or 0)))
    self.ui.controls.Effects:addAnim(animation)
    for _, cue in ipairs(animation:getAllTimeTags()) do
        local tag = cue.tag
        self:schedule(math.floor(cue.time * 26 + 0.5), function (controller)
            local m = assert(controller._state).monster
            local division = { half = 2, quarter = 4, sage = 1.2, hero = 1.1 }
            local divisor = division[tag]
            if divisor then
                m.hp = math.floor(m.hp / divisor + 0.5)
            elseif tag == "zero" then
                m.hp = 0
            else
                local delta = assert(tonumber(tag:match("^minus(%d+)$")))
                if m.hp > delta then m.hp = m.hp - delta end
            end
            controller:refreshValues()
        end)
    end
end

function Controller:strike()
    local s = assert(self._state)
    local kind, style = TowerBattle.Strike(s)
    self._scene._playerHUD:setBattleStatus(s.status)
    if s.charge then self:playEffect("Finisher", 2, true, 0, -10) end
    if s.pierce then self:playEffect("Rebound", 11, false) end
    if kind == "timing" then
        self:startTiming()
        return
    elseif kind == "finisher" then
        self:startFinisher()
        return
    end
    local kinds = { hit = "Hit", critical = "Critical", miss = "Miss", heal = "Heal", rebound = "Rebound" }
    if kind and style then
        self:playEffect(assert(kinds[kind]), style, not s.heroTurn and kind ~= "rebound")
    end
    self:refreshValues()
    self:schedule(s.heroTurn and 8 or 9, Controller.afterStrike)
end

function Controller:afterStrike()
    local s = assert(self._state)
    local outcome, revived = TowerBattle.AfterStrike(s)
    if revived then self:playEffect("Vital", 2, true, 0, 1) end
    self:refreshValues()
    if outcome == "victory" then
        -- The jingle starts at SWF frame 29. The reward strip is fully visible at frame 36.
        s.phase = "rewardIntro"
        GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/1350.mp3")
        self:schedule(7, Controller.showReward)
    elseif outcome == "dead" then
        self:finish(outcome)
    else
        self:schedule(s.heroTurn and 2 or 1, Controller.strike)
    end
end

function Controller:showReward()
    local state = assert(self._state)
    if state.phase ~= "rewardIntro" then return end
    state.phase = "victory"
    self:refreshValues()
    self.ui.controls.Action:setVisible(false)
    self.ui.controls.Rewards:setVisible(true)
    self.ui.controls.RewardExp:setVisible(true)
    self.ui.controls.RewardGold:setVisible(true)
    self:setText("RewardExp", tostring(assert(self._enemy).attributes.EXP))
    self:setText("RewardGold", tostring(assert(self._enemy).attributes.GOLD))
    self:refreshLocale()
    scheduleAfter(self, REWARD_HOLD_SECONDS, function (controller)
        controller:finish("victory")
    end)
end

function Controller:setTimingVisible(visible)
    for _, name in ipairs({ "TimingTarget", "TimingRing", "TimingGuide", "TimingTouch" }) do
        self.ui.controls[name]:setVisible(visible)
    end
    if not visible then
        self.ui.controls.TimingPrompt:setVisible(false)
        self.ui.controls.TimingFlash:setVisible(false)
        self:stopAnimation("Matched", "TimingFlash")
    end
end

-- The four outline strokes in MovieClip 1221 reach full length on frames 5–8.
local function setEdge(control, frame, frames, vertical, reverse, red)
    local fraction = math.min((frame - 1) / frames, 1)
    local length = 12 + 90 * fraction
    local start = reverse and 102 - length or 0
    if vertical then
        control:setSize(sf.Vector2f.new(2, length))
        control:setPosition(sf.Vector2f.new(reverse and 0 or 100, start))
    else
        control:setSize(sf.Vector2f.new(length, 2))
        control:setPosition(sf.Vector2f.new(start, reverse and 100 or 0))
    end
    control:setFillColor(
        sf.Color.new(math.floor(red + (255 - red) * fraction + 0.5), math.floor(255 - 51 * fraction + 0.5), 0, 255)
    )
end

local function showRing(ui, frame)
    setEdge(ui.controls.RingTop, frame, 4, false, false, 0)
    setEdge(ui.controls.RingRight, frame, 5, true, false, 51)
    setEdge(ui.controls.RingLeft, frame, 6, true, true, 51)
    setEdge(ui.controls.RingBottom, frame, 7, false, true, 51)
    local amber = frame >= 9 and frame % 2 == 1 and frame <= 13
    ui.controls.RingFill:setFillColor(sf.Color.new(255, amber and 255 or 153, 0, frame < 9 and 0 or 77))
end

local function showTarget(ui, frame)
    ui.controls.TimingCircleSmall:setVisible(frame == 1)
    ui.controls.TimingCircleLarge:setVisible(frame == 2)
    ui.controls.TimingCurve:setVisible(frame == 3)
    local box = ui.controls.TimingTargetBox
    box:setVisible(frame >= 4)
    if frame >= 4 then
        local width = frame == 4 and 87 or 68
        local offset = frame == 4 and 2 or 12
        local pale = frame <= 10 and frame % 2 == 0 and frame ~= 4 and 138 or 0
        box:setSize(sf.Vector2f.new(width, width))
        box:setPosition(sf.Vector2f.new(offset, offset))
        box:setFillColor(sf.Color.new(255, pale, pale, 77))
    end
end

function Controller:animateTimingHand(pressed)
    local s = self._state
    if s == nil or (s.phase ~= "timingIntro" and s.phase ~= "timing") then return end
    self.ui.controls.TimingHandUp:setVisible(not pressed)
    self.ui.controls.TimingHandDown:setVisible(pressed)
    self.ui.controls.TimingCaptionInk:setPosition(sf.Vector2f.new(0, pressed and 59 or 58))
    self:schedule(5, function (controller) controller:animateTimingHand(not pressed) end)
end

function Controller:startTiming()
    local s = assert(self._state)
    s.phase = "timingIntro"
    self._targetSize = 10 * (math.random(0, 6) + 3)
    self._ringSize = 102
    self:setTimingVisible(true)
    self.ui.controls.TimingRing:setVisible(false)
    local caption = Locale.GetContent("BATTLE_TIMING")
    self:setText("TimingPrompt", caption)
    local art = localizedArtPath(caption, "Timing_")
    local hasGlyphs = Engine.assetExists(art)
    self.ui.controls.TimingCaptionInk:setVisible(hasGlyphs)
    self.ui.controls.TimingPrompt:setVisible(not hasGlyphs)
    if hasGlyphs then
        self.ui.controls.TimingCaptionInk:setTexture(assert(GlobalCore.TextureManager.load(art, false)), true)
    end
    self.ui.controls.TimingWrong:setVisible(true)
    self.ui.controls.TimingRight:setVisible(false)
    self:resizeRing("TimingTarget", self._targetSize * 91 / 72, 91)
    self:animateTimingHand(false)
    self:introFrame(1)
end

function Controller:introFrame(frame)
    if assert(self._state).phase ~= "timingIntro" then return end
    showTarget(self.ui, math.min(frame, 11))
    if frame >= 5 then
        self.ui.controls.TimingRing:setVisible(true)
        showRing(self.ui, math.min(frame - 4, 14))
        self:resizeRing("TimingRing", 102, 102)
    end
    if frame == 19 then
        assert(self._state).phase = "timing"
        self:shrinkRing()
    else
        self:schedule(1, function (controller) controller:introFrame(frame + 1) end)
    end
end

function Controller:resizeRing(name, size, nativeSize)
    local control = assert(self.ui.controls[name])
    ---@cast control Engine.Canvas
    control:setScale(sf.Vector2f.new(size / nativeSize, size / nativeSize))
    control:setPosition(sf.Vector2f.new(511 - size / 2, 175 - size / 2))
end

function Controller:shrinkRing()
    if assert(self._state).phase ~= "timing" then return end
    self._ringSize = self._ringSize - 5
    self:resizeRing("TimingRing", self._ringSize, 102)
    local match = math.abs(self._ringSize - self._targetSize) <= 5
    self.ui.controls.TimingWrong:setVisible(not match)
    self.ui.controls.TimingRight:setVisible(match)
    self.ui.controls.RingFill:setFillColor(sf.Color.new(255, 153, 0, 77))
    if match then
        -- MovieClip 1220 alternates its orange and white fills while aligned.
        self:schedule(1, function (controller)
            if assert(controller._state).phase == "timing" then
                controller.ui.controls.RingFill:setFillColor(sf.Color.new(255, 255, 255, 77))
            end
        end)
        self.ui.controls.TimingFlash:setVisible(true)
        self:playAnimation("Matched", "TimingFlash", function ()
            self.ui.controls.TimingFlash:setVisible(false)
        end)
    end
    if self._ringSize <= 5 then
        self:resolveTiming(false)
    else
        self:schedule(2, Controller.shrinkRing)
    end
end

function Controller:resolveTiming(success)
    local s = assert(self._state)
    s.phase = "timingResult"
    self:setTimingVisible(false)
    if success then
        self:playEffect("Hit", 126, true)
        self:schedule(6, function (controller)
            controller:playEffect("TimingCounter", 1, true, -272.65, -0.65)
        end)
        self:schedule(16, function (controller)
            s.monster.hp = s.monster.hp - 1
            controller:refreshValues()
        end)
        self:schedule(34, Controller.afterTiming)
    else
        self:playEffect("Hit", 120, true)
        s.hp = math.max(0, s.hp - assert(s.monster.timingDamage))
        self:refreshValues()
        self:schedule(6, Controller.afterTiming)
    end
end

function Controller:afterTiming()
    assert(self._state).phase = "hit"
    self:schedule(9, Controller.afterStrike)
end

function Controller:startFinisher()
    local s = assert(self._state)
    s.phase = "finisher"
    self:playEffect("Finisher", 10, true, 0, -10)
    self:schedule(12, function (controller)
        local p = s.player.attributes
        local kind, dx, dy, duration = "Combo", -285.5, 0.35, 68
        if p.BRAVE >= 1 then
            kind, dx, dy, duration = "HeroCombo", -284.95, 0, 86
        elseif p.INTTER >= 1 then
            kind, dx, dy, duration = "SageCombo", -286, 0, 117
        elseif p.KING >= 1 then
            kind, dx, dy, duration = "GuardCombo", 0, -9, 46
        end
        controller:playEffect(kind, 1, true, dx, dy)
        controller:schedule(duration, function (window)
            if kind == "Combo" then
                window:playEffect("ComboEnd", 1, true, -264.95, -27)
                window:schedule(45, Controller.endFinisher)
            else
                window:endFinisher()
            end
        end)
    end)
end

function Controller:endFinisher()
    assert(self._state).monster.hp = 0
    assert(self._state).phase = "hit"
    self:afterStrike()
end

function Controller:confirm()
    if self._state ~= nil and self._state.phase == "timing" then
        self:resolveTiming(math.abs(self._ringSize - self._targetSize) <= 5)
    end
end

function Controller:onReturn()
    if self._state == nil or self._state.hp <= 0 then return end
    if self._state.phase ~= "rewardIntro" and self._state.phase ~= "victory" then
        self:finish("retreat")
    end
end

function Controller:onKeyDown()
    if self._state == nil then return end
    if Input.isActionTriggered(Input.getCancelKeys(), true) or Input.getKeyPressed(sf.Keyboard.Key.Q, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getB(), true) then
        self:onReturn()
    elseif Input.isActionTriggered(Input.getConfirmKeys(), true) or Input.getKeyPressed(sf.Keyboard.Key.Space, true)
        or Input.getKeyPressed(sf.Keyboard.Key.Enter, true)
        or Input.isAnyJoystickButtonTriggered(Engine.JoystickButton.getA(), true) then
        self:confirm()
    end
end

function Controller:finish(outcome)
    local player, callback = assert(self._state).player, assert(self._onFinished)
    self._generation = self._generation + 1
    self._state, self._onFinished, self._enemy = nil, nil, nil
    self.ui.controls.Effects:clearAnims()
    self._particles:clear()
    self:setTimingVisible(false)
    self.host:setActive(false)
    if outcome ~= "dead" then
        self.host:setVisible(false)
        player:setMoveEnabled(self._movement)
    end
    self._scene._playerHUD:setBattleStatus(nil)
    self._scene:blockMapInput(2)
    if outcome == "retreat" then FlashUI.PlayCancel() end
    callback(outcome)
end

function Controller:dispose()
    self._particles:clear()
    self._generation = self._generation + 1
    self._state = nil
    super(Controller, self).dispose()
end

return Ui.DefineWindow(View, Controller)
