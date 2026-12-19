local SceneMap = require("Source.Scenes.SceneMap")

---@cast SceneMap Source.Scenes.SceneMap.SceneMap & Class.ClassType<Source.Scenes.SceneMap.SceneMap>

---@class Source.Configs.HotKey.Binding
---@field Scene                Class.ClassType<Source.Scenes.SceneMap.SceneMap>
---@field Filter               string[] | nil
---@field FunctionWhenPressed  (fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil) | nil
---@field FunctionWhenReleased (fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil) | nil

---@param onPress?   fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil
---@param onRelease? fun(scene: Source.Scenes.SceneMap.SceneMap): boolean | nil
---@return Source.Configs.HotKey.Binding
local function binding(onPress, onRelease)
    return { Scene = SceneMap, Filter = { "casual" }, FunctionWhenPressed = onPress, FunctionWhenReleased = onRelease }
end

---@type table<sf.Keyboard.Key, Source.Configs.HotKey.Binding>
local HotKey = {
    [sf.Keyboard.Key.L] = binding(SceneMap.openTowerCommands),
    [sf.Keyboard.Key.I] = binding(SceneMap.openItemUI),
    [sf.Keyboard.Key.Escape] = binding(SceneMap.openMenu),
    [sf.Keyboard.Key.D] = binding(SceneMap.showEnemyBook),
    [sf.Keyboard.Key.F] = binding(SceneMap.showFloorTeleporter),
    [sf.Keyboard.Key.G] = binding(nil, SceneMap.showFloorTeleporter),
    [sf.Keyboard.Key.V] = binding(nil, SceneMap.showShopRecords),
    [sf.Keyboard.Key.S] = binding(SceneMap.toggleTowerMusic),
    [sf.Keyboard.Key.R] = binding(SceneMap.showRestart),
    [sf.Keyboard.Key.E] = binding(SceneMap.openSaveUI),
    [sf.Keyboard.Key.A] = binding(SceneMap.openLoadUI),
    [sf.Keyboard.Key.LBracket] = binding(SceneMap.quickSave),
    [sf.Keyboard.Key.RBracket] = binding(SceneMap.quickLoad),
    [sf.Keyboard.Key.T] = binding(function (scene)
        return scene:openTowerItem("Door")
    end),
    [sf.Keyboard.Key.W] = binding(function (scene)
        return scene:openTowerItem("Sword")
    end),
}

return HotKey
