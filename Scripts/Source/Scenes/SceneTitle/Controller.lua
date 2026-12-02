local GlobalCore = require("GlobalCore")
local Pointer = require("Source.Scenes.SceneTitle.Pointer")
local FlashUI = require("Source.Windows.FlashUI")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.Title")

local pages = {
    Home = { "Start", "Help", "Monsters" },
    Guide = { "Next", "GuideBack" },
    GuideEnd = { "GuideEndBack" },
    Bestiary = { "BestiaryBack" },
    Story = { "Continue" }
}
local titles = { Start = 30, Help = 37, Monsters = 42, Next = 63, GuideBack = 70, GuideEndBack = 70, BestiaryBack = 70 }
---@class Source.Scenes.SceneTitle.Controller
local Controller = {}

function Controller:bind()
    self._pointer = Pointer.new(self.ui)
    for page, choices in pairs(pages) do
        for index, name in ipairs(choices) do
            local control = self:requireControl(name)
            ---@cast control Engine.Button
            FlashUI.Bind(self, name, function (owner)
                if owner.page == page and not owner._entering then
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

function Controller:refresh()
    FlashUI.RefreshText(self)
end

function Controller:setPage(page)
    self._pointer:track(nil)
    self.page = page
    self.index = 1
    for _, name in ipairs({ "Opening", "Home", "Guide", "GuideEnd", "Bestiary", "Passage", "Story" }) do
        self.ui.controls[name]:setVisible(name == page)
        self.ui.controls[name]:setActive(name == page)
    end
    self:highlight(false)
end

function Controller:highlight(show)
    for index, action in ipairs(pages[self.page] or {}) do
        local number = titles[action]
        if number ~= nil then
            local prefix = self.page .. "Text" .. number .. "Ink_"
            for key, control in pairs(self.ui.controls) do
                if key:sub(1, #prefix) == prefix then
                    control:setColour(show and self.index == index and sf.Color.Green or sf.Color.White)
                end
            end
        end
    end
end

function Controller:choose(action)
    if self.page ~= "Story" then
        GlobalCore.AudioManager.playSound("/Game/Assets/Sounds/Flash/34.mp3")
    end
    if action == "Start" then
        self:setPage("Passage")
        self:playAnimation("LiftShade", "Shade", function ()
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
    else
        self:back()
    end
end

function Controller:back()
    if self.page ~= "Home" then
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
        self.index = (self.index - 1 + step) % #pages[self.page] + 1
        self:highlight(true)
    elseif FlashUI.Confirm() then
        self:choose(assert(pages[self.page][self.index]))
    end
end

return Ui.Define(View, Controller)
