return {
    TowerPassage = {
        moduleReturn = true,
        attrs = { "destinationMap", "landing", "requiredVariable" },
        bases = { { "Source.MapActors.Teleporter", "Teleporter" } },
        destinationMap = { type = "string", default = "" },
        landing = { type = "sf.Vector2i", default = { 0, 0 } },
        requiredVariable = { type = "string", default = "", Meta = { InstVar = { types = { "int" } } } }
    }
}
