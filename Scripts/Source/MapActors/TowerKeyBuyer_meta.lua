return {
    TowerKeyBuyer = {
        moduleReturn = true,
        attrs = { "sellPrices" },
        bases = { { "Source.MapActors.ConditionalActor", "ConditionalActor" } },
        sellPrices = { type = { dict = "int" }, default = {} }
    }
}
