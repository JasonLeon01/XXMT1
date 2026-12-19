local Engine = require("Engine")
local EventKey = require("Enums.EventKey")
local MotaEventKey = require("Enums.MotaEventKey")
local Item = require("Enums.GeneralData.Item")
local FlashUI = require("Source.Windows.FlashUI")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.PlayerAttrHUD")

---@type fun(text: string): string
local localize = Locale.ApplyStringLocaleFormat

---@class Source.Windows.PlayerAttrHUD.Controller
local Controller = {}
Controller.refreshEvents = { MotaEventKey.PlayerChanged, MotaEventKey.AbilitySystemChanged, EventKey.LocaleChanged }

local RESOURCE_FRAME = {
    "ResourceIconBackground",
    "UpperCounterStone",
    "LowerCounterStone",
    "QuantityStone",
    "YellowKeyIcon",
    "BlueKeyIcon",
    "RedKeyIcon",
    "CoinIcon",
    "ResourceBorderPenEnd",
    "ResourceBorder",
}
local RESOURCE_VALUES = {
    "HudText135Ink_4148bced",
    "HudText135Text",
    "yellowkey",
    "bluekey",
    "redkey",
    "gold",
    "RemoteShop",
}
local RESOURCE_ORIGIN = sf.Vector2f.new(31, 255)
local RESOURCE_SIZE = sf.Vector2f.new(132, 131)

---@param controls table<string, Engine.ControlBase>
---@param names    string[]
---@param position sf.Vector2f
---@param scale    number
local function placeResourceControls(controls, names, position, scale)
    for _, name in ipairs(names) do
        local control = controls[name]
        control:setPosition(position + (control:getPosition() - RESOURCE_ORIGIN) * scale)
        control:setScale(control:getScale() * scale)
    end
end

function Controller:init(inst, openMenuCallback, shortcutCallbacks)
    self._inst = inst
    self._openMenu = openMenuCallback
    self._shortcuts = shortcutCallbacks
end

function Controller:bind()
    FlashUI.Bind(self, "Menu", function (owner)
        owner._openMenu()
    end)
    FlashUI.Bind(self, "KeyList", function (owner)
        owner._shortcuts.commands()
    end)
    FlashUI.Bind(self, "RemoteShop", function (owner)
        owner._shortcuts.shopRecords()
    end)
end

function Controller:setInstance(inst)
    self._battleStatus = nil
    self._inst = inst
    self:refresh()
end

---@type table<integer, string>
local statusLabels = {
    [0] = "TOWER_STATUS_NORMAL",
    "TOWER_STATUS_POISON",
    "TOWER_STATUS_WEAK",
    "TOWER_STATUS_WEAKENING",
}

function Controller:_refreshStatus()
    local status = self._battleStatus or self._inst:getPlayer().attributes.STATUS
    self:setText("stats", Locale.GetContent(statusLabels[status] or statusLabels[0]))
end

function Controller:setBattleStatus(status)
    if status == self._battleStatus then return end
    self._battleStatus = status
    self:_refreshStatus()
end

function Controller:refresh()
    FlashUI.RefreshText(self)
    local player = self._inst:getPlayer()
    local values = player.attributes
    local portrait = values.BRAVE >= 1 and 3 or values.INTTER >= 1 and 4 or values.KING >= 1 and 2 or 1
    for index = 1, 4 do
        self.ui.controls["ClassPortrait" .. index]:setVisible(index == portrait)
    end
    self:_refreshStatus()
    self:setText("lv", tostring(values.LEVEL))
    self:setText("hp", tostring(values.HP))
    self:setText("at", tostring(values.ATK))
    self:setText("df", tostring(values.DEF))
    self:setText("miss", tostring(values.MISS))
    self:setText("exp", tostring(values.EXP))
    self:setText("gold", tostring(values.GOLD))
    self:setText("yellowkey", tostring(player:getItemCount(Item.KEY_Y)))
    self:setText("bluekey", tostring(player:getItemCount(Item.KEY_B)))
    self:setText("redkey", tostring(player:getItemCount(Item.KEY_R)))
    local gameMap = player:getMap()
    if gameMap ~= nil then
        ---@cast gameMap GameMap
        local floorName = localize(tostring(gameMap.mapName))
        ---@cast floorName string
        self:setFloorName(floorName)
    else
        self:setFloorName("")
    end
end

function Controller:setFloorName(name)
    self:setText("MapName", name)
    self.view:reflow()
    self:_placeResources()
end

function Controller:setVirtualJoystickBounds(bounds)
    if bounds == self._joystickBounds then
        return
    end
    self._joystickBounds = bounds
    self.view:reflow()
    self:_placeResources()
end

function Controller:_placeResources()
    local stick = self._joystickBounds
    local shop = self.ui.controls.RemoteShop
    shop:setTouchHitBounds(nil)
    if stick == nil then
        return
    end
    local right = stick.position.x + stick.size.x
    local top = stick.position.y
    if right <= RESOURCE_ORIGIN.x or stick.position.x >= RESOURCE_ORIGIN.x + RESOURCE_SIZE.x
        or top >= RESOURCE_ORIGIN.y + RESOURCE_SIZE.y or top + stick.size.y <= RESOURCE_ORIGIN.y then
        return
    end

    local frame = self.ui.assets.TowerHUDFrame.controls
    local gap = 4
    local sidebarRight = frame.MapFrame:getPosition().x - gap
    local attributeBottom = frame.AttributeBorder:getPosition().y + frame.AttributeBorder:getSize().y + gap
    local beside = math.min(1, (sidebarRight - right - gap) / RESOURCE_SIZE.x)
    local above = math.min(1, (top - gap - attributeBottom) / RESOURCE_SIZE.y)
    local scale = math.max(0.5, beside, above)
    local position
    if above >= beside and above >= 0.5 then
        position = sf.Vector2f.new(RESOURCE_ORIGIN.x, top - gap - RESOURCE_SIZE.y * scale)
    else
        position = sf.Vector2f.new(right + gap, RESOURCE_ORIGIN.y + RESOURCE_SIZE.y * (1 - scale))
    end
    placeResourceControls(frame, RESOURCE_FRAME, position, scale)
    placeResourceControls(self.ui.controls, RESOURCE_VALUES, position, scale)
    local size = shop:getLocalBounds().size
    local drawn = shop:getScale()
    local hitHeight = math.max(size.y, 40 / drawn.y)
    shop:setTouchHitBounds(Engine.ToFloatRect(0, size.y - hitHeight, math.max(size.x, 40 / drawn.x), hitHeight))
end

return Ui.DefineWindow(View, Controller)
