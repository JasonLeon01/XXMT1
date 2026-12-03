local EventKey = require("Enums.EventKey")
local Item = require("Enums.GeneralData.Item")
local FlashUI = require("Source.Windows.FlashUI")
local Locale = require("Source.Locale.Core")
local Ui = require("Internal.UIBase.Ui")
local View = require("Internal.UI.PlayerAttrHUD")

---@type fun(text: string): string
local localize = Locale.ApplyStringLocaleFormat

---@class Source.Windows.PlayerAttrHUD.Controller
local Controller = {}
Controller.refreshEvents = { EventKey.PlayerChanged, EventKey.AbilitySystemChanged, EventKey.LocaleChanged }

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
local statusLabels = { [0] = "TOWER_STATUS_NORMAL", "TOWER_STATUS_POISON", "TOWER_STATUS_WEAK", "TOWER_STATUS_WEAKENING" }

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
end

return Ui.DefineWindow(View, Controller)
