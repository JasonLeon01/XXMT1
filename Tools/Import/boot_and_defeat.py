"""Build the native loading and defeat views from SWF timeline placements."""
import argparse
from copy import deepcopy
import json
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image
from ui import ART, ROOT, button, digest, graphic, node, panel, picture, slot, text_layer, text_node, ui


def loading_digits(tags, swf, work, ffdec):
    # Render the dynamic Impact face through the source movie's actual edit
    # fields. Measuring doubled digits also recovers their individual advances.
    document = ET.Element("swf", {**swf.attrib, "frameCount": "12"})
    document.append(deepcopy(swf.find("displayRect")))
    output = ET.SubElement(document, "tags")
    placements, fields = [], []
    for entry in tags:
        kind = entry.get("type")
        if kind == "ShowFrameTag":
            break
        if kind == "PlaceObject2Tag":
            placements.append(entry)
        elif kind == "DefineEditTextTag":
            fields.append(entry)
        elif kind not in {"DoActionTag", "SoundStreamBlockTag", "SoundStreamHead2Tag"}:
            output.append(deepcopy(entry))
    empty_bar = deepcopy(next(t for t in output if t.get("spriteId") == "13"))
    empty_bar.set("spriteId", "1998")
    content = empty_bar.find("subTags")
    content.remove(next(t for t in content if t.get("name") == "mainbar"))
    output.append(empty_bar)
    empty_holder = deepcopy(next(t for t in output if t.get("spriteId") == "14"))
    empty_holder.set("spriteId", "1999")
    empty_holder.find(".//item[@characterId='13']").set("characterId", "1998")
    output.append(empty_holder)
    for frame in range(12):
        if frame:
            for placement in placements:
                ET.SubElement(output, "item", type="RemoveObject2Tag", depth=placement.get("depth"))
        for i, field in enumerate(fields):
            edit = deepcopy(field)
            edit.set("characterID", str(2000 + 3 * frame + i))
            edit.set("initialText", str(frame) * (i + 1) if frame < 10 else "")
            output.append(edit)
        for placement in placements:
            inst = deepcopy(placement)
            symbol = int(inst.get("characterId"))
            if symbol in (2, 3, 4):
                inst.set("characterId", str(2000 + 3 * frame + symbol - 2))
            if frame == 11 and symbol == 14:
                inst.set("characterId", "1999")
            output.append(inst)
        ET.SubElement(output, "item", type="ShowFrameTag")
    work.mkdir(exist_ok=True, parents=True)
    fixture = work / "digits.xml"
    ET.ElementTree(document).write(fixture, encoding="utf-8", xml_declaration=True)
    binary = fixture.with_suffix(".swf")
    subprocess.run([ffdec, "-xml2swf", fixture, binary], check=True)
    subprocess.run([ffdec, "-export", "frame", work, binary], check=True)
    artwork = Image.open(work / "11.png").convert("RGB")
    bg = Image.new("RGB", artwork.size)
    nodes = []
    for name, symbol, box, value in [
        ("Prefix", 6, (0, 0, 68, 300), "L:\nT:\nP:"),
        ("Loaded", 7, (320, 55, 490, 131), "Bytes"),
        ("Total", 7, (320, 132, 490, 209), "Bytes"),
        ("Percent", 5, (320, 209, 400, 290), "%"),
    ]:
        nodes.extend(text_layer(name, symbol, box, artwork, bg, 60, value=value))
    bar_box = (10, 323, 563, 348)
    nodes.append(graphic("LoadingTrack", Image.open(work / "12.png").crop(bar_box), *bar_box[:2]))
    nodes.append(graphic("LoadingFill", artwork.crop(bar_box), *bar_box[:2], z=1))
    atlas = Image.new("RGBA", (330, 66))
    advance = []
    for digit in range(10):
        frame = Image.open(work / f"{digit + 1}.png").convert("L")
        first = frame.crop((69, 55, 102, 121))
        second = frame.crop((69, 132, 160, 198))
        advance.append(second.getbbox()[2] - first.getbbox()[2])
        ink = Image.new("RGBA", first.size, "white")
        ink.putalpha(first)
        atlas.paste(ink, (33 * digit, 0))
    atlas.save(ART / "LoadingDigits.png")
    for row, y, count in [("Loaded", 55, 7), ("Total", 132, 7), ("Percent", 206, 3)]:
        for i in range(1, count + 1):
            item = picture(f"{row}{i}", "LoadingDigits.png", 69, y, 33, 66, 2)
            item["properties"]["textureRect"] = [0, 0, 33, 66]
            nodes.append(item)
    ui("Init", nodes)
    return advance


def placement_track(sprite, depth, first, end, offset):
    frame = 1
    symbol, x, y, alpha = None, 0, 0, 255
    result = []
    for t in sprite.find("subTags"):
        if t.get("depth") == depth:
            if t.get("type").startswith("RemoveObject"):
                symbol = None
            elif t.get("type").startswith("PlaceObject"):
                if t.get("placeFlagMove") == "false":
                    alpha = 255
                symbol = t.get("characterId", symbol)
                m = t.find("matrix")
                if m is not None:
                    x = int(m.get("translateX")) / 20
                    y = int(m.get("translateY")) / 20
                c = t.find("colorTransform")
                if c is not None:
                    alpha = round(int(c.get("alphaMultTerm", 256)) * 255 / 256)
        if t.get("type") == "ShowFrameTag":
            if first <= frame <= end:
                result.append([round(x + offset[0] - 163.4, 2), round(y + offset[1] - 40.3, 2),
                               alpha if symbol == "1379" else 0])
            frame += 1
    return result


def build_defeat(source, tags):
    phrase = Image.open(source / "sprites/DefineSprite_1379/1.png")
    sprite_dir = source / "sprites/DefineSprite_1608"
    foreground = Image.open(sprite_dir / "138.png").convert("RGBA")
    plain = Image.open(source / "sprites/DefineSprite_1454/1.png").convert("RGBA")
    bg = Image.new("RGBA", foreground.size)
    bg.paste(plain, (0, 2))
    # The same pointer appears on a different row in frame 139.
    clean = foreground.copy()
    clean.paste(Image.open(sprite_dir / "139.png").crop((74, 47, 110, 83)), (74, 47))
    other = Image.open(sprite_dir / "139.png").convert("RGBA")
    arrow = Image.new("RGBA", (14, 14))
    pixels = []
    for ink, background in zip(foreground.crop((87, 60, 101, 74)).getdata(),
                               other.crop((87, 60, 101, 74)).getdata()):
        channel = min(range(3), key=lambda i: background[i])
        opacity = round(255 * (ink[channel] - background[channel]) / max(1, 255 - background[channel]))
        pixels.append((255, 255, 255, max(0, min(opacity, 255))))
    arrow.putdata(pixels)
    prompt = [graphic("DefeatPanel", plain, 0, 2)]
    # Match the zh_CN catalogue to the authored bitmap; edits use the native text control.
    prompt.extend(text_layer("Defeat", 1606, (0, 0, 259, 133), clean, bg, 18, value="要载入进度吗?\n是\n否"))
    prompt += [graphic("DefeatCursor", arrow, 87, 60, 4), button("Load", 76, 43, 105, 39),
               button("Quit", 76, 83, 105, 39)]
    artwork = graphic("Banner", phrase)
    artwork["name"] = "DefeatText1377Ink_" + digest("Game Over")
    art = [artwork, text_node("DefeatText1377Text", 0, 0, 60)]
    ui("GameOver", [panel("Moving", art, phrase.size, slot(0, 0, *phrase.size)),
                    panel("Prompt", prompt, (259, 133), slot(236, 62, 259, 133, 2)),
                    button("Return", 2, 2, 26, 26, True)])
    sprites = {t.get("spriteId"): t for t in tags if t.get("type") == "DefineSpriteTag"}
    return {"map": placement_track(sprites["1673"], "1", 2, 305, (368, 223)),
            "battle": placement_track(sprites["1408"], "97", 38, 229, (175, 127))}


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("swf", type=Path)
    parser.add_argument("xml", type=Path)
    parser.add_argument("export", type=Path)
    parser.add_argument("ffdec", type=Path)
    args = parser.parse_args()
    doc = ET.parse(args.xml).getroot()
    tags = doc.find("tags")
    data = build_defeat(args.export, tags)
    data["digitAdvance"] = loading_digits(tags, doc, ROOT / "build/flash/digits", args.ffdec)
    data["sourceBytes"] = args.swf.stat().st_size
    output = ROOT / "Data/Flash/Presentation.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")
