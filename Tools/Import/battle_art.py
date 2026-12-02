"""Import the SWF combat panel, localized labels and frame-timed Ludork animations."""
import argparse
import json
import re
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image, ImageChops

from ui import digest


ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / "Assets/System/Battle"
ART_PATH = "/Game/Assets/System/Battle/"
EFFECTS = ROOT / "Assets/Animations/Battle"
ANIMATION_PATH = "/Game/Assets/Animations/Battle/"


def write(path, data):
    path.parent.mkdir(exist_ok=True, parents=True)
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


def slot(x, y, w, h, order=0, align=0, auto=False):
    return {"anchors": {"min": [0, 0], "max": [0, 0]},
            "offsets": {"left": x, "top": y, "right": w, "bottom": h},
            "alignment": [align, 0], "zOrder": order, "autoSize": auto}


def node(name, control, props, layout=None):
    n = {"name": name, "controlId": "Engine." + control, "properties": props, "editor": {}, "children": []}
    if layout:
        n["slot"] = layout
    return n


def original_captions():
    return json.loads((ROOT / "Tools/Locale/combat.json").read_text())


def import_panel(export, blank):
    ART.mkdir(exist_ok=True, parents=True)
    Image.new("RGBA", (1, 1)).save(ART / "Transparent.png")
    panel = node("Panel", "Canvas", {"size": [387, 163]}, slot(174, 126, 387, 163))
    parts = panel["children"]

    def image(name, filename, x, y, w, h, z=0, visible=True):
        parts.append(node(name, "Image", {"texture": ART_PATH + filename, "visible": visible}, slot(x, y, w, h, z)))

    def label(name, x, y, size, align=0):
        parts.append(node(name, "PlainText", {"text": "", "characterSize": size,
                          "fillColor": [255, 255, 255, 255]}, slot(x, y, 0, 0, 4, align, True)))

    original, stripped = {}, {}
    for i in (2, 36):
        original[i] = Image.open(export / f"sprites/DefineSprite_1408/{i}.png").convert("RGBA").crop((451, 151, 838, 314))
        stripped[i] = Image.open(blank / f"DefineSprite_1408/{i}.png").convert("RGBA").crop((451, 151, 838, 314))
    back = stripped[2].crop((0, 0, 387, 131))
    # The source is a repeated 32 x 32 tile. Clear just the two actor interiors.
    for x in (34, 322):
        back.paste(back.crop((130, 34, 161, 65)), (x, 34))
    back.save(ART / "Panel.png")
    image("Background", "Panel.png", 0, 0, 387, 131)
    reward = stripped[36].crop((0, 130, 387, 163))
    reward.save(ART / "Rewards.png")
    image("Rewards", "Rewards.png", 0, 130, 387, 33, 1, False)
    portraits = Image.new("RGBA", (8 * 32, 6 * 32))
    for i in range(1, 49):
        im = Image.open(export / f"sprites/DefineSprite_875/{i}.png").crop((14, 13, 46, 45))
        portraits.paste(im, (((i - 1) % 8) * 32, ((i - 1) // 8) * 32))
    portraits.save(ART / "Monsters.png")
    parts.append(node("MonsterPortrait", "Image", {"texture": ART_PATH + "Monsters.png", "textureRect": [0, 0, 32, 32]},
                      slot(33, 33, 32, 32, 2)))
    heroes = Image.new("RGBA", (128, 32))
    for form in range(1, 5):
        heroes.paste(Image.open(export / f"sprites/DefineSprite_169/{form}.png"), ((form - 1) * 32, 0))
    heroes.save(ART / "Hero.png")
    parts.append(node("HeroPortrait", "Image", {"texture": ART_PATH + "Hero.png", "textureRect": [0, 0, 32, 32]},
                      slot(321, 33, 32, 32, 2)))
    texts = {
        "BATTLE_VS": (2, (170, 4, 212, 31)),
        "BATTLE_RETREAT": (2, (314, 99, 385, 128)),
        "BATTLE_VICTORY": (36, (3, 131, 102, 163)),
        "BATTLE_EXP": (36, (103, 131, 181, 163)),
        "BATTLE_GOLD": (36, (248, 131, 305, 163)),
    }
    for idx, attr in enumerate(("HP", "ATK", "DEF", "MISS")):
        y = 28 + 24 * idx
        texts["BATTLE_" + attr + "_LEFT"] = 2, (72, y, 122, y + 24)
        texts["BATTLE_" + attr + "_RIGHT"] = 2, (257, y, 313, y + 24)
    locale = original_captions()
    obsolete = {p.name for p in ART.glob("*.png") if re.fullmatch(r"[0-9a-f]+", p.stem)}
    for key, (i, region) in texts.items():
        ref = original[i].crop(region)
        mask = ImageChops.difference(ref.convert("RGB"), stripped[i].crop(region).convert("RGB")).getbbox()
        assert mask
        x, y = region[0] + mask[0], region[1] + mask[1]
        artwork = ref.crop(mask)
        filename = locale[key].encode().hex() + ".png"
        artwork.save(ART / filename)
        obsolete.discard(filename)
        # The controller can replace the image with a regular text node if the workbook changes.
        image(key + "_Art_" + digest(locale[key]), filename, x, y, *artwork.size, 3)
        label(key, x, max(0, y - 4), 30 if key == "BATTLE_VICTORY" else 15)
    for filename in obsolete:
        (ART / filename).unlink()
    # The titles share a baseline below Return and use the centres of their 32 px portraits.
    label("MonsterName", 49, 18, 15, 0.5)
    label("HeroName", 337, 18, 15, 0.5)
    for i, field in enumerate(("HP", "ATK", "DEF", "MISS")):
        label("Monster" + field, 125, 38 + 24 * i, 15)
        label("Hero" + field, 260, 38 + 24 * i, 15, 1)
    label("RewardExp", 181, 141, 20)
    label("RewardGold", 309, 140, 20)
    for name, x, y, w, h in (("Return", 2, 2, 16, 16), ("Action", 311, 98, 74, 32)):
        props = {"texture": "/Game/Assets/System/ReturnButton.png"} if name == "Return" else {"texture": ART_PATH + "Transparent.png"}
        parts.append(node(name, "Button", props, slot(x, y, w, h, 10)))
    # Attack effects can cross the panel boundary (notably the timing box and finishers).
    root = node("Root", "Canvas", {"size": [570, 410]})
    root["children"].append(panel)
    root["children"].append(node("Effects", "Canvas", {"size": [570, 410]}, slot(0, 0, 570, 410, 3)))
    for name, sprite, count, size in (("TimingTarget", 1197, 11, 91), ("TimingRing", 1221, 15, 102)):
        atlas = Image.new("RGBA", (size * count, size))
        for i in range(1, count + 1):
            atlas.paste(Image.open(export / f"sprites/DefineSprite_{sprite}/{i}.png"), (size * (i - 1), 0))
        atlas.save(ART / (name + ".png"))
        root["children"].append(node(name, "Image", {"texture": ART_PATH + name + ".png", "visible": False,
                                    "textureRect": [0, 0, size, size]}, slot(511 - size / 2, 175 - size / 2, size, size, 4)))
    prompt_name = "Timing_" + locale["BATTLE_TIMING"].encode().hex() + ".png"
    prompt = Image.new("RGBA", (146, 73))
    for i in (1, 2):
        prompt.paste(Image.open(export / f"sprites/DefineSprite_1205/{i}.png"), (73 * (i - 1), 0))
    prompt.save(ART / prompt_name)
    root["children"].append(node("TimingPromptIcon", "Image", {"visible": False, "texture": ART_PATH + prompt_name,
                                "textureRect": [0, 0, 73, 73]}, slot(468, 52, 73, 73, 5)))
    root["children"].append(node("TimingPrompt", "PlainText", {"text": "", "characterSize": 15, "visible": False},
                                slot(504, 105, 0, 0, 5, 0.5, True)))
    root["children"].append(node("TimingTouch", "Button", {"texture": ART_PATH + "Transparent.png", "visible": False}, slot(420, 72, 150, 198, 6)))
    write(ROOT / "Data/UI/WindowBattle.json", {"type": "uiAsset", "designSize": {"width": 570, "height": 410},
          "palette": {"exposed": True, "displayName": "Window Battle", "category": "Windows"}, "root": root})


# Sprite registration bounds (twips) from FFDec DefineSpriteTag.getRect().
CLIPS = {
    "Hit": (1250, (-8940, -3591), [(2, 6), (8, 12), (14, 18), (20, 25), (27, 32), (34, 38), (40, 43),
            (45, 48), (50, 54), (56, 60), (62, 65), (67, 70), (72, 76), (78, 82), (84, 89), (91, 95),
            (120, 124), (126, 131)]),
    "Critical": (1037, (-940, -2340), [(2, 6), (8, 12), (20, 25), (27, 32), (34, 38), (40, 43),
                 (45, 48), (50, 54), (56, 60), (62, 65), (67, 70), (72, 76)]),
    "Miss": (1042, (-924, -366), [(2, 8)]), "Heal": (1268, (-700, -680), [(2, 8)]),
    "Rebound": (1062, (-900, -900), [(2, 9), (11, 16)]),
    "Finisher": (1348, (-9665, -3708), [(2, 8), (10, 20)]),
    "ComboEnd": (1297, (-1926, -1379), [(1, 45)]),
    "Combo": (1296, (-2943, -3232), [(1, 68)]), "GuardCombo": (1319, (-8280, -2380), [(1, 46)]),
    "SageCombo": (1326, (-3945, -3908), [(1, 117)]), "HeroCombo": (1347, (-2134, -1339), [(1, 86)]),
    "TimingMatch": (1208, (-990, -990), [(2, 10)]),
    "TimingCounter": (1249, (-3487, -1467), [(1, 27)]),
}


def combo_events(kind):
    # AVM1 acknowledgements and damage pulses run on these nested sprite frames.
    events = []
    def add(frames, tag):
        events.extend({"tag": tag, "time": (f - 1) / 26} for f in frames)
    if kind == "Combo":
        add((4, 17, 21, 24, 27, 30, 33, 68), "half")
        add(range(37, 62, 2), "minus1")
    elif kind == "GuardCombo":
        add((24, 25), "quarter")
        add((26,), "zero")
    elif kind == "SageCombo":
        for begin, end in ((1, 96), (96, 108), (105, 109)):
            add(range(begin + 1, end, 2), "sage")
        add((109,), "zero")
    elif kind == "HeroCombo":
        add(range(2, 13, 2), "minus10")
        for begin in range(13, 72, 12):
            for delta, tag in ((1, "hero"), (3, "hero"), (5, "minus1"), (7, "minus2"), (9, "hero")):
                if begin + delta < 72:
                    add((begin + delta,), tag)
        add((73,), "zero")
    return sorted(events, key=lambda event: event["time"])


def import_effects(export, xml):
    EFFECTS.mkdir(parents=True, exist_ok=True)
    locale = original_captions()
    miss_art = "Miss_" + locale["BATTLE_MISSED"].encode().hex() + "_"
    tags = ET.parse(xml).getroot().find("tags")
    sprites = {int(t.get("spriteId")): t for t in tags if t.get("type") == "DefineSpriteTag"}
    for kind, (sprite, (origin_x, origin_y), spans) in CLIPS.items():
        sounds = {}
        f = 1
        for t in sprites[sprite].find("subTags"):
            if t.get("type") == "ShowFrameTag":
                f += 1
            if t.get("type") == "StartSoundTag":
                sounds[f] = t.get("soundId")
        for start, end in spans:
            assets, picture, audio = [], [], []
            for f in range(start, min(end, int(sprites[sprite].get("frameCount"))) + 1):
                im = Image.open(export / f"sprites/DefineSprite_{sprite}/{f}.png").convert("RGBA")
                bounds = im.getbbox()
                def segment(t, asset, x=0, y=0):
                    if asset not in assets:
                        assets.append(asset)
                    seg = {"type": t, "asset": assets.index(asset)}
                    for offset, key in enumerate(("startFrame", "endFrame")):
                        seg[key] = dict(time=(f - start + offset) / 26, position=[x, y], rotation=0, scale=[1, 1])
                    return seg
                if bounds:
                    frame = im.crop(bounds)
                    name = f"{miss_art if kind == 'Miss' else kind}{f}.png"
                    frame.save(EFFECTS / name)
                    x = origin_x / 20 + (bounds[0] + bounds[2]) / 2
                    y = origin_y / 20 + (bounds[1] + bounds[3]) / 2
                    picture.append(segment("frame", ANIMATION_PATH + name, x, y))
                if f in sounds:
                    sound = segment("sound", f"/Game/Assets/Sounds/Flash/{sounds[f]}.mp3")
                    audio.append(sound)
            name = "Battle" + kind + str(start)
            write(ROOT / f"Data/Animations/{name}.json", {"type": "animation", "name": name, "frameRate": 26,
                  "assets": assets, "timeLines": [{"timeSegments": picture}, {"timeSegments": audio}], "timeTags": combo_events(kind)})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    parser.add_argument("blank", type=Path, help="FFDec sprite export of the text-stripped SWF")
    parser.add_argument("xml", type=Path, help="FFDec -swf2xml output")
    args = parser.parse_args()
    import_panel(args.export, args.blank)
    import_effects(args.export, args.xml)
