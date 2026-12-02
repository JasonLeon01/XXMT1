"""Build the native loading and defeat views from SWF timeline placements."""
import argparse
from copy import deepcopy
import json
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image, ImageOps
from fontTools.fontBuilder import FontBuilder
from fontTools.pens.cu2quPen import Cu2QuPen
from fontTools.pens.transformPen import TransformPen
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.svgLib.path import parse_path
import vtracer
from ui import ART, ART_PATH, ROOT, button, digest, graphic, node, panel, picture, slot, stone_panel, text_layer, text_node, ui


def loading_bar(full, empty):
    # Shapes 9 and 12 use horizontal gradients. The native ProgressBar clips
    # the fill; the decorative stroke has two curved ends and straight rails.
    width, height = full.size
    cap = 16
    rail_width = width - 2 * cap
    rail = empty.crop((cap, 2, width - cap, 3)).resize((256, 1))
    rail.save(ART / "LoadingRimGradient.png")
    fill = full.crop((5, 12, 547, 13)).resize((256, 1))
    fill.save(ART / "LoadingGradient.png")
    children = [node("Progress", "ProgressBar", {
        "size": [542, 14], "progress": 0, "backgroundColor": [0, 0, 0, 255],
        "fillColor": [255, 255, 255, 255], "fillTexture": ART_PATH + "LoadingGradient.png",
    }, slot(5, 5, 542, 14))]
    for name, y, h in [("TopEdge", 0, 1), ("TopRim", 1, 4), ("BottomRim", 19, 5)]:
        image = picture(name, "LoadingRimGradient.png", cap, y, rail_width, h, 1)
        if name == "TopEdge":
            image["properties"]["colour"] = [255, 255, 255, 128]
        children.append(image)
    for name, x in [("LoadingLeftEnd", 0), ("LoadingRightEnd", width - cap)]:
        edge = empty.crop((x, 0, x + cap, height)).convert("RGBA")
        # Empty and full reference frames differ only inside the stroke.
        # Leave those pixels transparent so the live fill shows through.
        for row in range(height):
            for column in range(cap):
                point = (x + column, row)
                if full.getpixel(point) != empty.getpixel(point):
                    edge.putpixel((column, row), (0, 0, 0, 0))
        children.append(graphic(name, edge, x, 0, 1))
    return panel("LoadBar", children, full.size, slot(10, 323, *full.size))


def loading_number_font(frames):
    """Compile ten outlines for real PlainText fields at the movie's measured advances.

    The Flash edit fields use a device face. Its embedded subset lacks most
    digits. Trace the ten isolated FFDec reference glyphs at 4x, including
    counters, so the player's platform does not determine the appearance.
    Import dependencies: fontTools, Pillow and vtracer 1.x.
    """
    font = FontBuilder(960, isTTF=True)
    cmap = {ord(str(n)): f"digit{n}" for n in range(10)}
    glyphs = {".notdef": TTGlyphPen(None).glyph()}
    metrics = {".notdef": (0, 0)}
    config = vtracer.Config(clustering="binary", filter_speckle=1, path_precision=2)
    for digit in range(10):
        frame = Image.open(frames / f"{digit + 1}.png").convert("L")
        single = frame.crop((276, 220, 408, 484))
        double = frame.crop((276, 528, 640, 798))
        advance = double.getbbox()[2] - single.getbbox()[2]
        mask = ImageOps.invert(single).convert("RGBA")
        svg = ET.fromstring(vtracer.convert_pixels(mask.tobytes(), *mask.size, config))
        pen = TTGlyphPen(None)
        # 4x reference; 960 font units = 60 logical pixels. SVG y points down.
        outline = TransformPen(Cu2QuPen(pen, max_err=1), (4, 0, 0, -4, 0, 960))
        for path in svg.findall(".//{*}path"):
            parse_path(path.attrib["d"], outline)
        name = cmap[ord(str(digit))]
        glyphs[name] = pen.glyph()
        metrics[name] = (advance * 4, min(x for x, _ in glyphs[name].coordinates))
    font.setupGlyphOrder(list(glyphs))
    font.setupCharacterMap(cmap)
    font.setupGlyf(glyphs)
    font.setupHorizontalMetrics(metrics)
    font.setupHorizontalHeader(ascent=960, descent=-96)
    font.setupNameTable({"familyName": "Tower Loading Numbers", "styleName": "Regular",
                         "psName": "TowerLoadingNumbers", "fullName": "Tower Loading Numbers"})
    font.setupOS2(sTypoAscender=960, sTypoDescender=-96, usWinAscent=960, usWinDescent=96)
    font.setupPost()
    font.font.recalcTimestamp = False
    font.font["head"].created = font.font["head"].modified = 2082844800
    font.save(ROOT / "Assets/Fonts/TowerLoadingNumbers.ttf")


def build_loading(tags, swf, work, ffdec):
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
    outlines = work / "large"
    subprocess.run([ffdec, "-zoom", "4", "-select", "1-10", "-export", "frame", outlines, binary], check=True)
    loading_number_font(outlines)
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
    empty = Image.open(work / "12.png").convert("RGB")
    nodes.append(loading_bar(artwork.crop(bar_box), empty.crop(bar_box)))
    # PlainText anchors its ink bounds; these are the measured first ink pixels.
    for row, x, y in [("Loaded", 71, 67), ("Total", 70, 144), ("Percent", 71, 218)]:
        field = text_node(row, x, y, 60)
        field["properties"]["font"] = "/Game/Assets/Fonts/TowerLoadingNumbers.ttf"
        nodes.append(field)
    ui("Init", nodes)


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
    prompt = [stone_panel("PromptSurface", 0, 2, *plain.size)]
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
    build_loading(tags, doc, ROOT / "build/flash/digits", args.ffdec)
    data["sourceBytes"] = args.swf.stat().st_size
    output = ROOT / "Data/Flash/Presentation.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")
