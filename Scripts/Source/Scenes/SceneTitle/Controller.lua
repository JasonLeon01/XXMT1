local GlobalCore = require("GlobalCore")
local Locale = require("Source.Locale.Core")
local EventKey = require("Enums.EventKey")
local Pointer = require("Source.Scenes.SceneTitle.Pointer")
local FlashUI = require("Source.Windows.FlashUI")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Title")

local pages = {
    Home = { "Start", "Load", "Settings", "Help", "Monsters" },
    Guide = { "Next", "GuideBack" },
    GuideEnd = { "GuideEndBack" },
    Bestiary = { "BestiaryBack" },
    Story = { "Continue" }
}
local titles = {
    Start = "Text30",
    Load = "Load",
    Settings = "Settings",
    Help = "Text37",
    Monsters = "Text42",
    Next = "Text63",
    GuideBack = "Text70",
    GuideEndBack = "Text70",
    BestiaryBack = "Text70"
}
---@class Source.Scenes.SceneTitle.Controller
local Controller = {}
Controller.refreshEvents = { EventKey.LocaleChanged }

function Controller:bind()
    self._pointer = Pointer.new(self.ui)
    for page, choices in pairs(pages) do
        for index, name in ipairs(choices) do
            local control = self:requireControl(name)
            ---@cast control Engine.Button
            FlashUI.Bind(self, name, function (owner, _, event)
                if owner.page == page and not owner._entering
                    and (event.button == nil or event.button == sf.Mouse.Button.Left) then
                    owner.index = index
                    owner:choose(name)
                end
            end)
            control:addHoverCallback(self:bindCallback(function (owner)
                    if owner.page == page then
                        owner.index = index
                        owner:highlight(true)
                        owner._pointer:track(control)
                        if page ~= "Story" then
                            GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/33.mp3")
                        end
                    end
                end))
            control:addMouseButtonDownCallback(self:bindCallback(function (owner, _, event)
                    if owner.page == page and event.button == sf.Mouse.Button.Left
                        and event.position ~= nil and control:getAbsoluteBounds():contains(event.position) then
                        owner.index = index
                        owner:highlight(true, true)
                    end
                    return false
                end))
            control:addUnHoverCallback(self:bindCallback(function (owner)
                    if owner.page == page then
                        owner._pointer:track(nil)
                        owner:highlight(false)
                    end
                end))
        end
        if page ~= "Home" and page ~= "Story" then
            FlashUI.Bind(self, page .. "Return", self.back)
        end
    end
    self:setPage("Home")
end

-- Fall back to the complete project font when an edited caption needs a
-- character outside the OFL brush-font subset.
local function setCaption(controller, stem, localeKey)
    local caption = Locale.GetContent(localeKey)
    ---@cast caption string
    local lettering = controller:requireControl(stem .. "Ink_Brush")
    ---@cast lettering Engine.PlainText
    local face = assert(assert(lettering:getConfig()).font)
    local useBrush = true
    for _, code in utf8.codes(caption) do
        if not face:hasGlyph(code) then
            useBrush = false
            break
        end
    end
    lettering:setVisible(useBrush)
    controller:requireControl(stem .. "Text"):setVisible(not useBrush)
    controller:setText(stem .. "Ink_Brush", caption)
    controller:setText(stem .. "Text", caption)
end

function Controller:refresh()
    setCaption(self, "HomeLoad", "TITLE_LOAD")
    setCaption(self, "HomeSettings", "TITLE_GAME_SETTINGS")
    FlashUI.RefreshText(self)
end

function Controller:setHomeActive(active)
    self.ui.controls.Home:setActive(active)
    self._pointer:track(nil)
    self.ui.controls.Pointer:setVisible(false)
    self:highlight(active)
end

function Controller:setPage(page)
    self._pointer:track(nil)
    self.page = page
    self.index = 1
    for _, name in ipairs({ "Opening", "Home", "Guide", "GuideEnd", "Bestiary", "Story" }) do
        self.ui.controls[name]:setVisible(name == page)
        self.ui.controls[name]:setActive(name == page)
    end
    self.ui.controls.TitleBricks:setVisible(page ~= "Story")
    self.ui.controls.Vignette:setVisible(page ~= "Story")
    self:highlight(false)
end

function Controller:highlight(show, pressed)
    for index, action in ipairs(pages[self.page] or {}) do
        local suffix = titles[action]
        if suffix ~= nil then
            local stem = self.page .. suffix
            local ink = stem .. "Ink_"
            local colour = sf.Color.White
            if show and self.index == index then
                colour = pressed and sf.Color.Cyan or sf.Color.Green
            end
            local label = self:requireControl(stem .. "Text")
            ---@cast label Engine.PlainText
            label:setColour(colour)
            for key in pairs(self.ui.controls) do
                if key:sub(1, #ink) == ink then
                    self:setProperty(key, "colour", colour)
                    break
                end
            end
        end
    end
end

function Controller:choose(action)
    if action == "Load" then
        self.model:openLoad()
        return
    end
    if action == "Settings" then
        self.model:toggleConfig()
        return
    end
    if action:sub(-4) == "Back" then
        self:back()
        return
    end
    if self.page ~= "Story" then
        FlashUI.PlayDecision()
    end
    if action == "Start" then
        self:setPage("Passage")
        self:playAnimation("LiftShade", "Vignette", function ()
            self:startStory()
        end)
    elseif action == "Help" then
        self:setPage("Guide")
    elseif action == "Monsters" then
        self:setPage("Bestiary")
    elseif action == "Next" then
        self:setPage("GuideEnd")
    elseif action == "Continue" then
        self._entering = true
        self.model:startGame()
    end
end

function Controller:back()
    if self.page ~= "Home" then
        FlashUI.PlayCancel()
        self._tellingStory = false
        self:stopAnimation("TellStory", "StoryBody")
        self:setPage("Home")
    end
end

function Controller:beginOpening()
    self:setPage("Opening")
    self:playAnimation("RevealLogo", "Logo")
    self:playAnimation("RevealVersion", "Version", function ()
        self:setPage("Home")
    end)
end

function Controller:startStory()
    self:setPage("Story")
    self._tellingStory = true
    self.ui.controls.StoryPrompt:setVisible(false)
    self.ui.controls.Continue:setActive(false)
    self:playAnimation("TellStory", "StoryBody", function ()
        self.ui.controls.StoryPrompt:setVisible(true)
        self.ui.controls.Continue:setActive(true)
        self._tellingStory = false
    end)
end

function Controller:updatePointer(deltaTime)
    self._pointer:update(
        deltaTime, self.page == "Home" or self.page == "Guide" or self.page == "GuideEnd" or self.page == "Bestiary"
    )
end

function Controller:handleInput()
    if self._entering or self._tellingStory or pages[self.page] == nil then
        return
    end
    if self.page == "Story" then
        if FlashUI.Confirm() then
            self:choose("Continue")
        end
        return
    end
    if FlashUI.Cancel() then
        self:back()
        return
    end
    local step = FlashUI.Step()
    if step ~= 0 then
        local index = (self.index - 1 + step) % #pages[self.page] + 1
        if index ~= self.index then GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/33.mp3") end
        self.index = index
        self:highlight(true)
    elseif FlashUI.Confirm() then
        self:choose(assert(pages[self.page][self.index]))
    end
end

return Ui.Define(View, Controller)
