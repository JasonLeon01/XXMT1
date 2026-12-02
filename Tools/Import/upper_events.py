"""Upper-tower and chamber event placements from SWF timelines 184 and 1608."""

SPEAKERS = {
    (13, 130): "KnightWarning",
    (14, 131): "Appraiser",
    (15, 130): "KeyExchange",
    (19, 131): "PrincessWarning",
    (105, 131): "ChamberElder",
}

# Button 1498 (shop 1608, frame 57). Coordinates here are zero-based.
PRINCESS_REWARDS = {
    56: [(0, 0), (10, 0)],
    57: [(0, 1), (10, 1)],
    59: [(7, 1), (8, 1), (9, 1)],
    60: [(1, 1), (2, 1), (3, 1)],
    61: [(1, 0), (2, 0), (3, 0), (7, 0), (8, 0), (9, 0)],
    77: [(5, 0)],
}


def npc_at(floor, tile):
    event = SPEAKERS.get((floor, tile))
    return "NPC.BP_" + event if event else None


def extra_actors(floor, place):
    if floor == 15:
        place("NPC.BP_SageAmplifier", 8, 0, "events", tag="TowerSageAmplifier")
    if floor == 20:
        place("NPC.BP_PrincessApproach", 5, 1, "events", tag="TowerPrincessStory")
        active = {"conditionVariable": "TowerPrincessRewarded", "conditionValue": 1}
        for tile, cells in PRINCESS_REWARDS.items():
            for x, y in cells:
                place(f"Pickups.BP_Item{tile}", x, y, attrs=active)
        for x in (0, 10):
            place("BP_Stair125", x, 4, attrs=active)
    if floor == 105:
        place("NPC.BP_ChamberTrial", 5, 8, "floor", tag="TowerChamberTrial")


def make_blueprints(blueprint, artwork, cell_attrs):
    for (_, tile), event in SPEAKERS.items():
        attrs = {
            **artwork(f"NPC{tile}"),
            "encounter": event,
            "animatable": True,
            "switchInterval": 4 / 26,
            "collisionEnabled": True,
        }
        if event == "KeyExchange":
            from floors import graph

            events = graph()
            events["nodeGraph"]["onCollision"] = {
                "nodes": [
                    {
                        "nodeFunction": "GlobalFunctions.Scene.OpenShop",
                        "params": [["KEY_Y", "KEY_B", "KEY_R"], False, None],
                        "pos": [0, 0],
                    },
                    {"nodeFunction": "GlobalFunctions.Utils.SELF", "params": [], "pos": [-640, 280]},
                ],
                "links": [{"left": 1, "right": 0, "leftOutPin": 0, "rightInPin": 2, "linkType": "Params"}],
            }
            events["startNodes"]["onCollision"] = 0
            blueprint(
                "NPC/BP_" + event,
                "Source.MapActors.TowerKeyBuyer",
                {
                    **artwork("NPC130"),
                    "animatable": True,
                    "switchInterval": 4 / 26,
                    "collisionEnabled": True,
                    "sellPrices": {"KEY_Y": 10, "KEY_B": 40, "KEY_R": 500},
                },
                events,
            )
        else:
            blueprint("NPC/BP_" + event, "Source.MapActors.TowerUpperNPC", attrs)
    blueprint(
        "NPC/BP_SageAmplifier",
        "Source.MapActors.TowerUpperNPC",
        {
            **artwork("NPC130"),
            "encounter": "SageAmplifier",
            "animatable": True,
            "switchInterval": 4 / 26,
            "collisionEnabled": True,
        },
    )
    for event in ("PrincessApproach", "ChamberTrial"):
        blueprint(
            "NPC/BP_" + event,
            "Source.MapActors.TowerUpperNPC",
            {**artwork("Trigger"), "encounter": event, "collisionEnabled": False},
        )
    # The 20F axe is spawned by the post-battle page rather than encoded in flor[20].
    blueprint("Pickups/BP_Item77", "Source.MapActors.TowerPickup", {**cell_attrs(77), "tileCode": 77})
