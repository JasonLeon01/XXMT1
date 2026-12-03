"""Secret passages in SWF frame 184. Coordinates here use Ludork's zero-based grid."""

# A tool wall covers a visible passage on the floor layer. Ordinary landings
# retain the source floor. SWF frame 222 has no return passage from Magic_08.
PASSAGES = {
    "Main_10": ((0, 0), "Magic_10", (5, 10), "TowerTenPassageOpen", 125),
    "Magic_10": ((5, 10), "Main_10", (0, 0), "", 126),
    "Main_17": ((2, 0), "Magic_01", (5, 10), "TowerMysticKey", 126),
    "Magic_01": ((5, 10), "Main_17", (2, 0), "", 126),
    "Basement_09": ((4, 0), "Magic_06", (5, 10), "", 125),
    "Magic_06": ((5, 10), "Basement_09", (4, 0), "", 126),
    "Basement_17": ((10, 10), "Magic_07", (5, 10), "", 126),
    "Magic_07": ((5, 10), "Basement_17", (10, 10), "", 126),
    "Basement_22": ((10, 0), "Magic_09", (5, 10), "", 126),
    "Magic_09": ((5, 10), "Basement_22", (10, 0), "", 126),
    "Basement_25": ((5, 10), "Magic_08", (5, 10), "", 125),
}


def add_portal_blueprints(blueprint, cell_attrs):
    for tile in (136, 137):
        blueprint(f"Doors/BP_DoorWall{tile}", "Source.MapActors.TowerDoorWall",
                  {**cell_attrs(tile), "collisionEnabled": True})
    for key, (_, destination, landing, variable, tile) in PASSAGES.items():
        blueprint(f"Portals/BP_Passage_{key}", "Source.MapActors.TowerPassage", {
            **cell_attrs(tile),
            "destinationMap": destination + ".json",
            "landing": list(landing),
            "requiredVariable": variable,
            "stairSE": "/Game/Assets/Sounds/Flash/1622.mp3",
        })


def place_portals(key, cells, ground, place):
    for i, tile in enumerate(cells):
        if tile in (136, 137):
            y, x = divmod(i, 11)
            ground[y][x] = 126
            place(f"Doors.BP_DoorWall{tile}", x, y)
    if key in PASSAGES:
        position = PASSAGES[key][0]
        place(f"Portals.BP_Passage_{key}", *position, "floor", tag="{TOWER_SECRET_PASSAGE}")
