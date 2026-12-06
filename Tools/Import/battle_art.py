"""Build the native Ludork combat UI from FFDec symbols, plus the original attack animation clips.

The export directory supplies original sprite frames. The blank directory holds
a generated text-free rendering for glyph extraction. Use --panel-only when
updating just the battle and timing windows. Animation import uses ffprobe
to measure the MP3 files in Assets/Sounds/Flash.
"""
import argparse
import json
import os
import re
import shutil
import subprocess
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image
from ui import digest, isolate_ink, outline_rect, remove_text, solid_rect, tiled_floor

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


def timing_controls(export, symbols, locale):
    # Shape registration points are relative to the centre of the SWF timing ring.
    # Only the three curved opening shapes and the illustrated hand/check/cross use textures.
    def shape(name, symbol, x, y, order=0, visible=True):
        source = symbols / f"{symbol}.png"
        filename = name + ".png"
        shutil.copyfile(source, ART / filename)
        with Image.open(source) as art:
            w, h = art.size
        return node(name, "Image", {"texture": ART_PATH + filename, "visible": visible}, slot(x, y, w, h, order))

    target = node("TimingTarget", "Canvas", {"size": [91, 91], "visible": False}, slot(465.5, 129.5, 91, 91, 4))
    target["children"] = [
        shape("TimingCircleSmall", 1190, 30, 30), shape("TimingCircleLarge", 1192, 21, 21, visible=False),
        shape("TimingCurve", 1193, 8, 12, visible=False),
        node("TimingTargetBox", "SolidRect", {"size": [68, 68], "fillColor": [255, 0, 0, 77],
             "outlineColor": [51, 255, 0, 255], "outlineThickness": 2, "visible": False}, slot(12, 12, 68, 68))
    ]
    ring = node("TimingRing", "Canvas", {"size": [102, 102], "visible": False}, slot(460, 124, 102, 102, 5))
    ring["children"] = [
        solid_rect("RingFill", 1, 1, 100, 100, (255, 153, 0, 0)),
        solid_rect("RingTop", 0, 0, 12, 2, (0, 255, 0, 255), 1),
        solid_rect("RingRight", 100, 0, 2, 12, (51, 255, 0, 255), 1),
        solid_rect("RingLeft", 0, 90, 2, 12, (51, 255, 0, 255), 1),
        solid_rect("RingBottom", 90, 100, 12, 2, (51, 255, 0, 255), 1),
    ]
    guide = node("TimingGuide", "Canvas", {"size": [73, 74], "visible": False}, slot(468, 52, 73, 74, 6))
    glyph = Image.open(export / "sprites/DefineSprite_1205/1.png").convert("RGBA").crop((0, 58, 73, 72))
    filename = "Timing_" + locale["BATTLE_TIMING"].encode().hex() + ".png"
    glyph.save(ART / filename)
    guide["children"] = [
        shape("TimingHandUp", 1198, 13, 7),
        shape("TimingHandDown", 1201, 6, 14, visible=False),
        node("TimingCaptionInk", "Image", {"texture": ART_PATH + filename}, slot(0, 58, 73, 14, 1)),
        shape("TimingWrong", 1203, 9, 6, 2), shape("TimingRight", 1204, 0, 0, 2, visible=False),
    ]
    flash = solid_rect("TimingFlash", 461.5, 125.5, 99, 99, (255, 255, 255, 255), 6)
    flash["properties"]["visible"] = False
    return [target, ring, flash, guide,
            node("TimingPrompt", "PlainText", {"text": "", "characterSize": 15, "visible": False},
                 slot(504, 105, 0, 0, 7, 0.5, True)),
            node("TimingTouch", "Button", {"texture": ART_PATH + "Transparent.png", "visible": False},
                 slot(420, 72, 150, 198, 8))]


def import_panel(export, blank, symbols):
    ART.mkdir(exist_ok=True, parents=True)
    Image.new("RGBA", (1, 1)).save(ART / "Transparent.png")
    panel = node("Panel", "Canvas", {"size": [387, 165]}, slot(174, 126, 387, 165))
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
    # Shapes 881 and 1362 repeat bitmap 27. Shapes 899 and 1363 draw their
    # blue 3 px outline about the 384 x 128 field and the 32 px reward row.
    parts.append(tiled_floor("FightStone", (384, 128), origin=(1, 1)))
    parts.append(outline_rect("FightBorder", 0, 0, 387, 131))
    rewards = node("Rewards", "Canvas", {"size": [387, 37], "visible": False}, slot(0, 128, 387, 37, 1))
    rewards["children"] = [tiled_floor("RewardStone", (384, 32), origin=(1, 2)),
                           outline_rect("RewardBorder", 0, 0, 387, 37)]
    parts.append(rewards)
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
    parts.append(outline_rect("MonsterPortraitBorder", 32, 32, 34, 34, thickness=2, z=3))
    parts.append(outline_rect("HeroPortraitBorder", 320, 32, 34, 34, thickness=2, z=3))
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
        colour = (255, 255, 0) if key == "BATTLE_RETREAT" else (255, 255, 255)
        ink = isolate_ink(original[i], stripped[i], region, colour)
        mask = ink.getbbox()
        assert mask
        x, y = region[0] + mask[0], region[1] + mask[1]
        artwork = ink.crop(mask)
        filename = locale[key].encode().hex() + ".png"
        artwork.save(ART / filename)
        obsolete.discard(filename)
        # The controller can replace the image with a regular text node if the workbook changes.
        image(key + "_Art_" + digest(locale[key]), filename, x, y, *artwork.size, 3)
        label(key, x, max(0, y - 4), 30 if key == "BATTLE_VICTORY" else 15)
    for filename in obsolete:
        (ART / filename).unlink()
    # Center both names above their 32 px portraits on the same baseline.
    label("MonsterName", 49, 16, 15, 0.5)
    label("HeroName", 337, 16, 15, 0.5)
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
    root["children"].extend(timing_controls(export, symbols, locale))
    flash = {"name": "Matched", "target": "TimingFlash", "duration": 7 / 26, "pivot": [0.5, 0.5],
             "tracks": {"scale": [{"time": 0, "value": [42 / 99, 42 / 99]}, {"time": 7 / 26, "value": [1, 1]}],
                        "colour": [{"time": 0, "value": [255, 255, 0, 128]},
                                   {"time": 7 / 26, "value": [255, 255, 255, 0]}]}}
    write(ROOT / "Data/UI/WindowBattle.json", {"type": "uiAsset", "designSize": {"width": 570, "height": 410},
          "palette": {"exposed": True, "displayName": "Window Battle", "category": "Windows"},
          "animations": [flash], "root": root})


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
    "Vital": (262, (-595, -595), [(2, 9), (11, 14), (16, 19)]),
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


def effect_segment(assets, kind, asset, frame, x=0, y=0):
    if asset not in assets:
        assets.append(asset)
    segment = {"type": kind, "asset": assets.index(asset)}
    for offset, key in enumerate(("startFrame", "endFrame")):
        segment[key] = {"time": (frame + offset) / 26, "position": [x, y], "rotation": 0, "scale": [1, 1]}
    return segment


def sound_duration(asset):
    path = ROOT / asset.removeprefix("/Game/")
    info = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-select_streams", "a:0", "-show_entries",
        "stream=sample_rate:frame=nb_samples", "-of", "json", str(path),
    ]))
    samples = sum(frame["nb_samples"] for frame in info["frames"])
    if not samples:
        raise ValueError(f"No audio samples in {path}")
    return samples / int(info["streams"][0]["sample_rate"])


def sound_tracks(assets, audio, durations):
    tracks = [[]]
    for sound in audio:
        start = sound["startFrame"]["time"]
        duration = durations[assets[sound["asset"]]]
        sound["originalDuration"] = duration
        sound["endFrame"]["time"] = start + duration
        for track in tracks:
            if not track or track[-1]["endFrame"]["time"] <= start:
                track.append(sound)
                break
        else:
            tracks.append([sound])
    return tracks


def import_effects(export, xml, clips=CLIPS):
    EFFECTS.mkdir(parents=True, exist_ok=True)
    locale = original_captions()
    miss_art = "Miss_" + locale["BATTLE_MISSED"].encode().hex() + "_"
    tags = ET.parse(xml).getroot().find("tags")
    sprites = {int(t.get("spriteId")): t for t in tags if t.get("type") == "DefineSpriteTag"}
    effects = []
    for kind, (sprite, (origin_x, origin_y), spans) in clips.items():
        sounds = {}
        f = 1
        for t in sprites[sprite].find("subTags"):
            if t.get("type") == "ShowFrameTag":
                f += 1
            if t.get("type") == "StartSoundTag":
                sounds[f] = t.get("soundId")
        if kind == "Vital":
            # checkpos and battle frame 28 start these sounds in sprite 1625
            # while the character plays me_eff, a separate child movieclip.
            sounds.update({2: "1624", 11: "1623", 16: "1623"})
        for start, end in spans:
            assets, picture, audio = [], [], []
            for f in range(start, min(end, int(sprites[sprite].get("frameCount"))) + 1):
                im = Image.open(export / f"sprites/DefineSprite_{sprite}/{f}.png").convert("RGBA")
                bounds = im.getbbox()
                if bounds:
                    frame = im.crop(bounds)
                    name = f"{miss_art if kind == 'Miss' else kind}{f}.png"
                    frame.save(EFFECTS / name)
                    x = origin_x / 20 + (bounds[0] + bounds[2]) / 2
                    y = origin_y / 20 + (bounds[1] + bounds[3]) / 2
                    picture.append(effect_segment(assets, "frame", ANIMATION_PATH + name, f - start, x, y))
                if f in sounds:
                    asset = f"/Game/Assets/Sounds/Flash/{sounds[f]}.mp3"
                    audio.append(effect_segment(assets, "sound", asset, f - start))
            name = "Battle" + kind + str(start)
            effects.append((name, kind, assets, picture, audio))

    files = sorted({assets[s["asset"]] for _, _, assets, _, audio in effects for s in audio})
    durations = {}
    if files:
        with ThreadPoolExecutor(max_workers=min(len(files), os.cpu_count() or 1)) as pool:
            durations = dict(zip(files, pool.map(sound_duration, files)))
    for name, kind, assets, picture, audio in effects:
        tracks = [picture, *sound_tracks(assets, audio, durations)]
        write(ROOT / f"Data/Animations/{name}.json", {"type": "animation", "name": name, "frameRate": 26,
              "assets": assets, "timeLines": [{"timeSegments": track} for track in tracks], "timeTags": combo_events(kind)})


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("export", type=Path)
    parser.add_argument("blank", type=Path, help="Intermediate directory for the text-free battle rendering")
    parser.add_argument("xml", type=Path, nargs="?", help="Existing FFDec -swf2xml output for attack animations")
    parser.add_argument("--ffdec", type=Path, required=True, help="Path to ffdec.jar")
    parser.add_argument("--swf", type=Path, default=ROOT / "Reference/新新魔塔.swf")
    parser.add_argument("--panel-only", action="store_true", help="Import the panel and timing controls without attack animations")
    args = parser.parse_args()
    work = ROOT / "build/flash"
    work.mkdir(parents=True, exist_ok=True)
    symbols = work / "battle-symbols"
    args.blank.mkdir(parents=True, exist_ok=True)
    blank_swf = work / "battle-text-free.swf"
    remove_text(args.swf, blank_swf)
    ffdec = ["java", "-Djava.awt.headless=true", "-jar", str(args.ffdec)]
    subprocess.run([*ffdec, "-selectid", "1408", "-export", "sprite", str(args.blank), str(blank_swf)], check=True)
    subprocess.run([*ffdec, "-selectid", "1190,1192,1193,1198,1201,1203,1204", "-format", "shape:png",
                    "-export", "shape", str(symbols), str(args.swf)], check=True)
    import_panel(args.export, args.blank, symbols)
    if not args.panel_only:
        xml = args.xml
        if xml is None:
            xml = work / "battle.xml"
            subprocess.run([*ffdec, "-swf2xml", str(args.swf), str(xml)], check=True)
        import_effects(args.export, xml)
