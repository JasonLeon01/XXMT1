return {
    TowerNPC = {
        moduleReturn = true,
        attrs = { "encounter" },
        bases = { { "Source.MapActors.ConditionalActor", "ConditionalActor" } },
        encounter = { type = "string", default = "" }
    }
}
