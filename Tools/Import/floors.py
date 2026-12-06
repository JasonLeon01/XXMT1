"""Import the tower, basement, chambers and the rewritten abyss map from FFDec exports.

Usage: python Tools/Import/floors.py PATH_TO_FFDEC_EXPORT
Map cells are 1-based frame numbers in sprite 875. Each cell occupies 32 px.
"""

import argparse
import json
import re
import shutil
from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[2]
TOWER = ROOT / "Data/Blueprints/Tower"
CHARACTERS = ROOT / "Assets/Characters/Tower"
GRAPH_EVENTS = ("onCollision", "onCreate", "onDestroy", "onFixedTick", "onLateTick", "onOverlap", "onTick")
# Symbol numbers from the placement tags on the map-cell timeline (sprite 875).
MONSTERS = (
    368,
    373,
    378,
    87,
    383,
    388,
    393,
    398,
    92,
    403,
    408,
    413,
    418,
    97,
    423,
    102,
    428,
    433,
    438,
    443,
    107,
    448,
    453,
    458,
    112,
    463,
    468,
    473,
    117,
    478,
    483,
    488,
    493,
    498,
    503,
    508,
    513,
    122,
    518,
    523,
    528,
    533,
    538,
    543,
    548,
    553,
    558,
    363,
)
# Remaining frames of sprite 875, including empty separator frames.
CELL_SYMBOLS = MONSTERS[:47] + (
    560,
    None,
    568,
    575,
    582,
    589,
    596,
    None,
    138,
    141,
    144,
    599,
    602,
    605,
    608,
    611,
    614,
    617,
    620,
    623,
    626,
    629,
    632,
    635,
    638,
    641,
    644,
    147,
    647,
    650,
    653,
    656,
    659,
    662,
    667,
    670,
    673,
    676,
    679,
    682,
    685,
    688,
    692,
    696,
    699,
    701,
    704,
    707,
    710,
    713,
    718,
    723,
    728,
    733,
    738,
    743,
    748,
    753,
    758,
    763,
    768,
    773,
    778,
    783,
    788,
    793,
    798,
    803,
    808,
    813,
    818,
    823,
    828,
    833,
    None,
    838,
    841,
    844,
    560,
    None,
    849,
    854,
    859,
    864,
    869,
    558,
    874,
    None,
    688,
    699,
)
NPC_SPRITES = {128: 849, 129: 854, 130: 859, 131: 864, 132: 869, 133: 558, 134: 874}
TERRAIN = {89, 90, 91, 92, 93, 94, 95, 96, 97, 126, 136, 137}
ANIMATED_TERRAIN = {90: "StarField", 91: "Lava"}
LARGE_MONSTER_BODY = range(98, 122)
MAIN_FLOORS = tuple(range(21))
BASEMENT = tuple(range(-25, 0))
CHAMBERS = tuple(range(101, 111))
FLOORS = BASEMENT + MAIN_FLOORS + CHAMBERS


def map_key(floor):
    if floor < 0:
        return f"Basement_{-floor:02}"
    return f"Magic_{floor - 100:02}" if floor > 100 else f"Main_{floor:02}"


def map_music(floor):
    if -23 <= floor < 0:
        return "Basement"
    return "UpperTower" if 1 <= floor <= 19 else "Entrance"


ACTOR_NS = "Data.Blueprints.Tower."
SHOP_EVENTS = {
    (2, 132): "Thief",
    (3, 129): "GoldShrine",
    (7, 128): "ExpShrine",
    (4, 130): "Healing",
    (5, 130): "TwoGems",
}
SPEAKERS = {
    (0, 130): "EntranceMerchant",
    (1, 130): "EmblemMerchant",
    (1, 131): "TowerElder",
    (2, 130): "PickaxeMerchant",
    (5, 131): "MirrorElder",
    (8, 131): "FeatherElder",
}


def write(path, value):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def graph():
    return {
        "nodeGraph": {k: {"nodes": [], "links": []} for k in GRAPH_EVENTS},
        "startNodes": dict.fromkeys(GRAPH_EVENTS),
    }


def blueprint(name, parent, attrs, node_graph=None):
    data = {"type": "blueprint", "parent": parent, "attrs": attrs}
    if not attrs.get("scriptMixin"):
        data["graph"] = node_graph or graph()
    write(TOWER / (name + ".json"), data)


def artwork(name, fallback=None):
    return {
        "texturePath": "/Game/Assets/Characters/Tower/" + name + ".png",
        "defaultRect": [[0, 0, 32, 32]] if fallback is None else [fallback],
    }


def sprite(source, symbol, frame):
    return Image.open(source / f"sprites/DefineSprite_{symbol}/{frame}.png").convert("RGBA")


def strip(source, symbol, frames, path):
    sheet = Image.new("RGBA", (32 * len(frames), 32))
    for i, frame in enumerate(frames):
        im = sprite(source, symbol, frame)
        if im.size != (32, 32):
            raise ValueError(f"Expected a 32px map cell in symbol {symbol}, frame {frame}")
        sheet.paste(im, (32 * i, 0))
    dest = CHARACTERS / (path + ".png")
    dest.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(dest)


def grate_texture(source):
    # Shape 589 composites a clipped grate over floor 126. At three boundary
    # pixels its rasterized contour can include the floor or the gate. A sweep
    # of all 121 original stage placements gives three distinct column groups;
    # store those five-frame strips as rows of one door sheet.
    floor = sprite(source, 560, 1)
    atlas = Image.new("RGBA", (5 * 32, 3 * 32))
    for row, sample_x in enumerate((5, 0, 10)):
        for frame in range(1, 6):
            image = sprite(source, 589, frame)
            exposed = None
            if frame == 1 and 2 <= sample_x <= 9:
                exposed = (2, 20)
            elif frame == 2:
                exposed = (24, 16)
            elif frame == 3 and sample_x >= 2:
                exposed = (6, 28)
            if exposed is not None:
                image.putpixel(exposed, floor.getpixel(exposed))
            atlas.paste(image, ((frame - 1) * 32, row * 32))
    atlas.save(CHARACTERS / "Door53.png")


def inventory_icons(atlas):
    # The door spell shows tile 50 in its use window. Appraisal keeps the same jewel.
    folder = ROOT / "Assets/Icons/Tower"
    folder.mkdir(parents=True, exist_ok=True)
    for tile in (50, 56, 57, 58, 77, 78, 79, 80, 81, 84, 85, 86):
        x, y, width, height = cell_attrs(tile)["defaultRect"][0]
        atlas.crop((x, y, x + width, y + height)).save(folder / f"{tile}.png")


def make_assets(source):
    CHARACTERS.mkdir(parents=True, exist_ok=True)
    atlas = Image.new("RGBA", (512, 288))
    # The master clip's 60px effect bounds introduce a fractional-pixel offset
    # in FFDec's standalone PNGs. On the stage the child is centered on an
    # integer pixel (e.g. p1_1 at 208,48). Render the 32px child directly.
    for tile, symbol in enumerate(CELL_SYMBOLS, 1):
        if symbol is None:
            continue
        im = sprite(source, symbol, 1)
        if tile == 48:
            im.alpha_composite(sprite(source, 169, 1))
        atlas.paste(im, ((tile % 16) * 32, (tile // 16) * 32))
    atlas.save(ROOT / "Assets/Tilesets/Tower.png")
    inventory_icons(atlas)
    # Ludork Character has four animation columns and DOWN, LEFT, RIGHT, UP rows.
    # Frames 1–4 in each authored pose are the novice and the three class forms.
    poses = ((169, 271, 281), (290, 299, 308), (317, 326, 335), (344, 353, 362))
    for form, name in enumerate(("Hero", "HeroKing", "HeroBrave", "HeroSage"), 1):
        hero = Image.new("RGBA", (128, 128))
        for y, (rest, first_step, second_step) in enumerate(poses):
            for x, symbol in enumerate((rest, first_step, rest, second_step)):
                hero.paste(sprite(source, symbol, form), (x * 32, y * 32))
        hero.save(CHARACTERS / f"{name}.png")
    for i, symbol in enumerate(MONSTERS[:47], 1):
        strip(source, symbol, [1, 5], f"Monsters/{i:02}")
    # The mirror is the idle hero over a separate floor. Sprite 363 is
    # placed at (-16,-16) in cell 48; its inner body is at (+16,+16).
    strip(source, 169, [1], "Monsters/48")
    for tile, s in NPC_SPRITES.items():
        strip(source, s, [1, 5], f"NPC{tile}")
    for tile, s in enumerate((568, 575, 582), 50):
        strip(source, s, [1, 2, 3, 4, 5], f"Door{tile}")
    grate_texture(source)
    strip(source, 596, [1, 2, 3, 4, 5, 6], "Door54")
    # Sprite 838 animates every three timeline frames (not the usual four).
    strip(source, 838, [1, 4], "HotLava")
    # BGM sprite 1698 selects these three embedded sounds on frames 2,4,6.
    for sound, name in ((1695, "Basement"), (1696, "UpperTower"), (1697, "Entrance")):
        shutil.copyfile(source / f"sounds/{sound}.mp3", ROOT / f"Assets/Musics/{name}.mp3")
    for tile, name in ANIMATED_TERRAIN.items():
        strip(source, CELL_SYMBOLS[tile - 1], [1, 5], name)
    for tile in LARGE_MONSTER_BODY:
        strip(source, CELL_SYMBOLS[tile - 1], [1, 5], f"OctopusBody{tile}")
    Image.new("RGBA", (32, 32)).save(CHARACTERS / "Trigger.png")


def cell_attrs(tile):
    return {
        "texturePath": "/Game/Assets/Tilesets/Tower.png",
        "defaultRect": [[(tile % 16) * 32, (tile // 16) * 32, 32, 32]],
        "animatable": False,
    }


def shop_graph(event):
    events = graph()
    if event == "Thief":
        function = "OpenShop"
        params = [["KEY_Y", "KEY_B"], False, None]
        actor_pin = 2
    else:
        function = "OpenAttrShop"
        gold = event == "GoldShrine"
        params = [
            None,
            "{TOWER_TEXT_1414}" if gold else "{TOWER_TEXT_1428}",
            "{TOWER_TEXT_1415}" if gold else "{TOWER_TEXT_1429}",
            {"HP": 500, "ATK": 3, "DEF": 3} if gold else {"LEVEL": 1, "ATK": 1, "DEF": 2},
            "TowerGoldShopPrice" if gold else [70, 20, 20],
            1 if gold else 0,
            "GOLD" if gold else "EXP",
        ]
        actor_pin = 0
    nodes = [
        {"nodeFunction": "GlobalFunctions.Scene." + function, "params": params, "pos": [0, 0]},
        {"nodeFunction": "GlobalFunctions.Utils.SELF", "params": [], "pos": [-640, 280]},
    ]
    links = [{"left": 1, "right": 0, "leftOutPin": 0, "rightInPin": actor_pin, "linkType": "Params"}]
    if event == "GoldShrine":
        nodes.append(
            {
                "nodeFunction": "GlobalFunctions.Utils.GetGameVariableRef",
                "params": ["TowerGoldShopPrice", 20],
                "pos": [-640, 540],
            }
        )
        params[4] = 0
        links.append({"left": 2, "right": 0, "leftOutPin": 0, "rightInPin": 4, "linkType": "Params"})
    events["nodeGraph"]["onCollision"] = {"nodes": nodes, "links": links}
    events["startNodes"]["onCollision"] = 0
    return events


def make_blueprints(all_tiles):
    import basement_events
    import upper_events
    import upper_portals

    blueprint(
        "BP_Hero",
        "Source.MapActors.Player",
        {
            "texturePath": "/Game/Assets/Characters/Tower/Hero.png",
            "direction": 3,
            "speed": 160,
            "ID": "Bravor",
        },
    )
    for tile in range(1, 49):
        blueprint(
            f"Monsters/BP_Monster{tile:02}",
            "Source.MapActors.Enemy",
            {**artwork(f"Monsters/{tile:02}"), "ID": f"Monster{tile:02}", "switchInterval": 4 / 26},
        )
    for tile in sorted(all_tiles):
        if 56 <= tile <= 88:
            blueprint(
                f"Pickups/BP_Item{tile}",
                "Source.MapActors.TowerPickup",
                {**cell_attrs(tile), "tileCode": tile},
            )
    for tile, parent in enumerate(("Y", "B", "R", "General"), 50):
        # Mixin inheritance permits an empty graph-less child override.
        blueprint(
            f"Doors/BP_Door{tile}",
            "Data.Blueprints.Doors.BP_Door_" + parent,
            {
                **artwork(f"Door{tile}"),
                "openInterval": 1 / 26,
                "gateSE": "/Game/Assets/Sounds/Flash/564.mp3",
                "scriptMixin": True,
            },
        )
    blueprint(
        "Doors/BP_Door54",
        "Source.MapActors.TowerCrystalDoor",
        {**artwork("Door54"), "openInterval": 1 / 26, "gateSE": "/Game/Assets/Sounds/Flash/564.mp3"},
    )
    for tile, step in ((124, 1), (125, -1)):
        blueprint(
            f"BP_Stair{tile}",
            "Source.MapActors.TowerStair",
            {
                **cell_attrs(tile),
                "stairDirection": "Up" if step == 1 else "Down",
                "stairSE": "/Game/Assets/Sounds/Flash/1617.mp3",
            },
        )
    for (floor, tile), event in {**SHOP_EVENTS, **SPEAKERS}.items():
        attrs = {
            **artwork(f"NPC{tile}"),
            "animatable": True,
            "switchInterval": 4 / 26,
            "collisionEnabled": True,
        }
        if event in ("GoldShrine", "ExpShrine", "Thief"):
            blueprint(
                "NPC/BP_" + event,
                "Source.MapActors.ConditionalActor.ConditionalActor",
                attrs,
                shop_graph(event),
            )
        else:
            blueprint("NPC/BP_" + event, "Source.MapActors.TowerNPC", {**attrs, "encounter": event})
    blueprint(
        "NPC/BP_RescueThief",
        "Source.MapActors.TowerNPC",
        {
            **artwork("NPC132"),
            "encounter": "RescueThief",
            "conditionVariable": "Pickaxe",
            "conditionValue": 1,
            "animatable": True,
            "switchInterval": 4 / 26,
        },
    )
    blueprint(
        "NPC/BP_Entrance",
        "Source.MapActors.TowerNPC",
        {
            **artwork("Trigger"),
            "encounter": "Entrance",
            "collisionEnabled": False,
            "conditionVariable": "TowerIntroSeen",
            "conditionValue": 0,
        },
    )
    blueprint(
        "BP_EntranceWall",
        "Source.MapActors.ConditionalActor.ConditionalActor",
        {
            **cell_attrs(89),
            "conditionVariable": "TowerThiefMet",
            "conditionValue": 0,
            "collisionEnabled": True,
        },
    )
    for name in ANIMATED_TERRAIN.values():
        blueprint(
            f"BP_{name}",
            "Source.MapActors.ConditionalActor.ConditionalActor",
            {**artwork(name), "animatable": True, "switchInterval": 4 / 26},
        )
    for tile in LARGE_MONSTER_BODY:
        # A tentacle is a blocking figure without a battle event. Removing
        # its actor on the main monster's death exposes the normal stone floor.
        blueprint(
            f"Monsters/BP_OctopusBody{tile}",
            "Source.MapActors.ConditionalActor.ConditionalActor",
            {
                **artwork(f"OctopusBody{tile}"),
                "collisionEnabled": True,
                "animatable": True,
                "switchInterval": 4 / 26,
            },
        )
    blueprint(
        "BP_HotLava",
        "Source.MapActors.ConditionalActor.ConditionalActor",
        {**artwork("HotLava"), "animatable": True, "switchInterval": 3 / 26, "collisionEnabled": False},
    )
    basement_events.make_blueprints(blueprint, artwork, cell_attrs)
    upper_events.make_blueprints(blueprint, artwork, cell_attrs)
    upper_portals.add_portal_blueprints(blueprint, cell_attrs)


def write_map(floor, cells, destination=None):
    import basement_events
    import upper_events
    import upper_portals

    key = map_key(floor)
    ground = [[126 for _ in range(11)] for _ in range(11)]
    empty = [[None] * 11 for _ in range(11)]
    actors = {"floor": [], "default": [], "events": []}
    overrides = {}

    def place(name, x, y, layer="default", *, attrs=None, tag=None):
        shop_names = {
            "NPC.BP_Thief": "{TOWER_THIEF}",
            "NPC.BP_GoldShrine": "{TOWER_TEXT_1414}",
            "NPC.BP_ExpShrine": "{TOWER_TEXT_1428}",
            "NPC.BP_KeyExchange": "{TOWER_KEY_BUYER}",
        }
        if tag is None:
            tag = shop_names.get(name, f"{key}_{x}_{y}_{name.split('.')[-1]}")
        actors[layer].append({"bp": ACTOR_NS + name, "tag": tag, "position": [x, y]})
        if attrs:
            overrides[tag] = attrs
        return tag

    for i, tile in enumerate(cells):
        x, y = i % 11, i // 11
        if tile == 123:
            ground[y][x] = tile
            place("BP_HotLava", x, y, "floor")
        elif tile in TERRAIN:
            ground[y][x] = tile
            if tile in ANIMATED_TERRAIN:
                place("BP_" + ANIMATED_TERRAIN[tile], x, y, "floor")
        elif tile <= 48:
            place(f"Monsters.BP_Monster{tile:02}", x, y)
        elif tile in LARGE_MONSTER_BODY:
            place(f"Monsters.BP_OctopusBody{tile}", x, y)
        elif 50 <= tile <= 54:
            attrs = None
            if tile == 53 and (x < 2 or x == 10):
                row = 1 if x < 2 else 2
                attrs = {"defaultRect": [[0, row * 32, 32, 32]]}
            place(f"Doors.BP_Door{tile}", x, y, attrs=attrs)
        elif 56 <= tile <= 88:
            place(f"Pickups.BP_Item{tile}", x, y)
        elif tile in (124, 125):
            place(f"BP_Stair{tile}", x, y)
        else:
            event = {**SPEAKERS, **SHOP_EVENTS}.get((floor, tile))
            if event:
                place("NPC.BP_" + event, x, y)
            else:
                name = upper_events.npc_at(floor, tile) or basement_events.npc_at(floor, tile)
                if not name:
                    raise ValueError(f"No binding for SWF tile {tile} on {key} at ({x},{y})")
                place(name, x, y, tag=basement_events.shop_tag(floor, tile))
    if floor == 0:
        place("NPC.BP_Entrance", 5, 9)
        # When freed on floor 2 the thief digs out two cells in the entrance.
        place("NPC.BP_Thief", 2, 1)
        overrides[actors["default"][-1]["tag"]] = {"conditionVariable": "TowerThiefMet", "conditionValue": 1}
        ground[1][1] = 126
        place("BP_EntranceWall", 1, 1, "events")
        place("BP_Stair125", 1, 1)
        overrides[actors["default"][-1]["tag"]] = {"conditionVariable": "TowerThiefMet", "conditionValue": 1}
    if floor == 2:
        thief = next(a for a in actors["default"] if a["bp"].endswith(".BP_Thief"))
        overrides[thief["tag"]] = {"conditionVariable": "Pickaxe", "conditionValue": 0}
        place("NPC.BP_RescueThief", 5, 1, "events")
    upper_events.extra_actors(floor, place)
    basement_events.extra_actors(floor, place)
    upper_portals.place_portals(key, cells, ground, place)
    layers = {
        k: {
            "layerName": k,
            "layerTileset": "Tower",
            "tiles": ground if k == "floor" else empty,
            "autoTiles": empty,
            "actors": [],
        }
        for k in actors
    }
    write(
        destination or (ROOT / f"Data/Maps/{key}.json"),
        {
            "type": "map",
            "mapName": "{TOWER_" + key.upper() + "}",
            "width": 11,
            "height": 11,
            "layerOrder": list(layers),
            "layers": layers,
            "actors": actors,
            "ambientLight": [255, 255, 255, 255],
            "bgm": "/Game/Assets/Musics/" + map_music(floor) + ".mp3",
            "bgmFilter": {},
            "bgs": "",
            "bgsFilter": {},
            "panorama": "",
            "fog": {
                "enabled": False,
                "colour": [255, 255, 255, 255],
                "density": 0.5,
                "scale": 256,
                "velocity": [15, 15],
                "turbulence": 0.5,
                "seed": 0,
            },
            "BPClassVarChanged": overrides,
        },
    )


def main(source):
    floors = {}
    source_as = (source / "scripts/frame_183/DoAction.as").read_text()
    for bank, index, seq in re.findall(r'^(flor|ofloor|bfloor)\[(\d+)\] = "([^"]+)";', source_as, re.M):
        floor = -int(index) if bank == "bfloor" else int(index) + (100 if bank == "ofloor" else 0)
        if floor in FLOORS:
            cells = [int(n) for n in seq.removesuffix("$").split("$")]
            if len(cells) != 121 or floor in floors:
                raise ValueError(f"Invalid 11×11 source array for {map_key(floor)}")
            floors[floor] = cells
    if set(floors) != set(FLOORS):
        raise ValueError(f"Missing SWF floors: {set(FLOORS) - set(floors)}")
    make_assets(source)
    make_blueprints({v for cells in floors.values() for v in cells})
    passable = [t in (123, 126) for t in range(144)]
    write(
        ROOT / "Data/Tilesets/Tower.json",
        {
            "type": "tileset",
            "name": "Tower",
            "fileName": "/Game/Assets/Tilesets/Tower.png",
            "passable": passable,
            "dir4": [[p] * 4 for p in passable],
            "materials": {},
        },
    )
    for floor in FLOORS:
        write_map(floor, floors[floor])
    reset_as = (source / "scripts/frame_221/DoAction.as").read_text()
    reset = re.search(r'bfloor\[24\] = "([^"]+)";', reset_as)
    if reset is None:
        raise ValueError("Missing rewritten bfloor[24] in frame 221")
    replaced = [int(n) for n in reset[1].removesuffix("$").split("$")]
    if len(replaced) != 121:
        raise ValueError("Invalid rewritten basement layout")
    write_map(-24, replaced, ROOT / "Data/MapStates/Basement_24.json")
    write(ROOT / "Data/Maps/_info.json", {"order": [map_key(floor) for floor in FLOORS]})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    main(parser.parse_args().export)
