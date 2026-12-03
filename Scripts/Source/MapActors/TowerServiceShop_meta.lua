return {
    TowerServiceShop = {
        moduleReturn = true,
        attrs = { "service" },
        bases = { { "Source.MapActors.ConditionalActor", "ConditionalActor" } },
        service = { type = "string", default = "" }
    }
}
