"""AS1 sprite 1608's basement dispatch table and frame 184's coordinate triggers."""

SPEAKERS = {
    (-1, 131): "HolyWaterElder",
    (-2, 134): "MysticFairy",
    (-5, 129): "BasementGoldShrine",
    (-5, 130): "AmplifierAdvice",
    (-7, 128): "BasementExpShrine",
    (-7, 130): "DefenseAdvice",
    (-7, 131): "DoorDonor",
    (-8, 131): "CrownWarning",
    (-9, 131): "Doctor",
    (-11, 130): "ThresholdAdvice",
    (-11, 131): "LatentAdvice",
    (-14, 130): "SwordAdvice",
    (-14, 131): "DoorRecharge",
    (-16, 130): "MagicAmulet",
    (-17, 130): "SecretRumor",
    (-17, 131): "SageAdvice",
    (-18, 130): "SecretLocation",
    (-18, 131): "SwordmasterAdvice",
    (-19, 131): "PoisonAdvice",
    (-21, 131): "CriticalAdvice",
    (-22, 131): "CrystalAdvice",
    (-25, 133): "DepthPrincess",
    (108, 133): "HiddenPrincess",
}

TAGS = {
    (-5, 129): "{FLASH_TEXT_1414}",
    (-7, 128): "{FLASH_TEXT_1428}",
    (-9, 131): "{DEPTH_DOCTOR}",
    (-14, 131): "{DEPTH_DOOR_RECHARGE}",
    (-25, 133): "TowerDepthPrincess",
    (108, 133): "TowerDepthPrincess",
}


def npc_at(floor, tile):
    event = SPEAKERS.get((floor, tile))
    return "NPC.BP_" + event if event else None


def shop_tag(floor, tile):
    return TAGS.get((floor, tile))


def extra_actors(floor, place):
    if floor == -2:
        place(
            "BP_Stair125", 0, 0, attrs={"conditionVariable": "TowerFairyPassageOpen", "conditionValue": 1}
        )
    elif floor == -24:
        place(
            "NPC.BP_AbyssWarning",
            6,
            0,
            "floor",
            tag="TowerAbyssWarning",
            attrs={"conditionVariable": "TowerAbyssReturnOpen", "conditionValue": 1},
        )
    elif floor == -25:
        place("NPC.BP_DemonApproach", 5, 5, "floor", tag="TowerDemonApproach")
        place("NPC.BP_PrincessIllusion", 5, 9, "floor", tag="TowerPrincessIllusion")
        place("BP_Stair124", 5, 0, attrs={"conditionVariable": "TowerAbyssReturnOpen", "conditionValue": 1})


def _shop_graph(name, speech, offers, price, increment, currency):
    from floors import graph

    events = graph()
    params = [None, name, speech, offers, price, increment, currency]
    nodes = [
        {"nodeFunction": "GlobalFunctions.Scene.OpenAttrShop", "params": params, "pos": [0, 0]},
        {"nodeFunction": "GlobalFunctions.Utils.SELF", "params": [], "pos": [-640, 280]},
    ]
    links = [{"left": 1, "right": 0, "leftOutPin": 0, "rightInPin": 0, "linkType": "Params"}]
    if isinstance(price, str):
        params[4] = 0
        nodes.append(
            {
                "nodeFunction": "GlobalFunctions.Utils.GetGameVariableRef",
                "params": [price, 50],
                "pos": [-640, 540],
            }
        )
        links.append({"left": 2, "right": 0, "leftOutPin": 0, "rightInPin": 4, "linkType": "Params"})
    events["nodeGraph"]["onCollision"] = {"nodes": nodes, "links": links}
    events["startNodes"]["onCollision"] = 0
    return events


def make_blueprints(blueprint, artwork, cell_attrs):
    shops = {
        "BasementGoldShrine": (
            "FLASH_TEXT_1414",
            "FLASH_TEXT_1422",
            {"HP": 800, "ATK": 6, "DEF": 6},
            "TowerBasementGoldPrice",
            2,
            "GOLD",
        ),
        "BasementExpShrine": (
            "FLASH_TEXT_1428",
            "FLASH_TEXT_1435",
            {"LEVEL": 3, "ATK": 3, "DEF": 5},
            [190, 50, 50],
            0,
            "EXP",
        ),
        "Doctor": ("FLASH_TEXT_1473", "FLASH_TEXT_1452", {"STATUS": -1}, [200], 0, "GOLD"),
        "DoorRecharge": ("FLASH_TEXT_1557", "FLASH_TEXT_1558", {"DoorCharge": 1}, [150], 0, "GOLD"),
    }
    for (_, tile), event in SPEAKERS.items():
        attrs = {
            **artwork(f"NPC{tile}"),
            "animatable": True,
            "switchInterval": 4 / 26,
            "collisionEnabled": True,
        }
        if event in shops:
            parent = "Source.MapActors.ConditionalActor.ConditionalActor"
            if event != "BasementGoldShrine":
                parent = "Source.MapActors.TowerServiceShop"
                attrs["service"] = event
            blueprint("NPC/BP_" + event, parent, attrs, _shop_graph(*shops[event]))
        else:
            blueprint("NPC/BP_" + event, "Source.MapActors.TowerBasementNPC", {**attrs, "encounter": event})
    for event in ("AbyssWarning", "DemonApproach", "PrincessIllusion"):
        blueprint(
            "NPC/BP_" + event,
            "Source.MapActors.TowerBasementNPC",
            {**artwork("Trigger"), "encounter": event, "collisionEnabled": False},
        )
