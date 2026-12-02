local SceneMap = require("Source.Scenes.SceneMap")

local function binding(onPress, onRelease)
    return { Scene = SceneMap, Filter = { "casual" }, FunctionWhenPressed = onPress, FunctionWhenReleased = onRelease }
end

return {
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
    end)
}
