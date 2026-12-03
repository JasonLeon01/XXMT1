"""Import the original two epilogues and shared credits as editable Ludork UI layers.

Use the Big5 SWF XML (ffdec -charset Big5 -swf2xml), its resource export, and
the FFDec jar. Positions in Data/Flash/Endings.json retain original SWF twips.
"""

import argparse
from collections import defaultdict
from copy import deepcopy
import json
import math
from pathlib import Path
import shutil
import subprocess
import xml.etree.ElementTree as ET

from PIL import Image, ImageFont
from ui import ROOT, button, digest, node, panel, slot, solid_rect, text_node

WORK = ROOT / "build/ending-import"
ART = ROOT / "Assets/System/Ending"
IDENTITY = (1, 0, 0, 1, 0, 0)
STORY = {243: 1704, 244: 1707}
TEXT = {1700, 1705, 1775, 1777, 1778}


def matrix(element):
    if element is None:
        return IDENTITY
    attrs = element.attrib
    return tuple(
        float(attrs.get(k, v))
        for k, v in zip(
            (
                "scaleX",
                "rotateSkew0",
                "rotateSkew1",
                "scaleY",
                "translateX",
                "translateY",
            ),
            IDENTITY,
        )
    )


def combine(m, n):
    a, b, c, d, x, y = m
    e, f, g, h, u, v = n
    return (
        a * e + c * f,
        b * e + d * f,
        a * g + c * h,
        b * g + d * h,
        a * u + c * v + x,
        b * u + d * v + y,
    )


def timeline(tags):
    display = {}
    result = []
    for tag in tags:
        kind = tag.get("type")
        if kind.startswith("PlaceObject"):
            depth = int(tag.get("depth"))
            old = (
                display.get(depth, (None, IDENTITY, 256))
                if tag.get("placeFlagMove") == "true"
                else (None, IDENTITY, 256)
            )
            tint = tag.find("colorTransform")
            display[depth] = (
                int(tag.get("characterId", old[0] or 0)),
                matrix(tag.find("matrix"))
                if tag.find("matrix") is not None
                else old[1],
                int(tint.get("alphaMultTerm", 256)) if tint is not None else old[2],
            )
        elif kind.startswith("RemoveObject"):
            display.pop(int(tag.get("depth")), None)
        elif kind == "ShowFrameTag":
            result.append(display.copy())
    return result


def symbol_id(tag):
    return next(
        (
            int(tag.get(k))
            for k in (
                "shapeId",
                "spriteId",
                "characterID",
                "fontID",
                "fontId",
                "bitmapId",
            )
            if tag.get(k)
        ),
        None,
    )


def data_file(path, obj, compact=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(
        json.dumps(
            obj,
            ensure_ascii=False,
            indent=None if compact else 2,
            separators=(",", ":") if compact else None,
        )
        + "\n"
    )


def export_symbols(doc, defs, symbols, jar):
    temp = WORK / "symbols.xml"
    tags = doc.find("tags")
    needed = set(symbols)
    for key in symbols:
        for elem in defs[key].iter():
            for attr in ("bitmapId", "fontId"):
                if elem.get(attr):
                    needed.add(int(elem.get(attr)))
    tags[:] = [
        el
        for el in tags
        if el.get("type") == "SetBackgroundColorTag"
        or (el.get("type").startswith("Define") and symbol_id(el) in needed)
    ]
    for key in sorted(symbols):
        wrapper = ET.SubElement(
            tags,
            "item",
            type="DefineSpriteTag",
            spriteId=str(5000 + key),
            frameCount="1",
            hasEndTag="true",
            forceWriteAsLong="true",
        )
        sub = ET.SubElement(wrapper, "subTags")
        place = ET.SubElement(
            sub,
            "item",
            type="PlaceObject2Tag",
            depth="1",
            characterId=str(key),
            placeFlagHasCharacter="true",
            placeFlagHasMatrix="true",
        )
        ET.SubElement(
            place,
            "matrix",
            type="MATRIX",
            hasScale="false",
            hasRotate="false",
            translateX="0",
            translateY="0",
            nTranslateBits="1",
        )
        ET.SubElement(sub, "item", type="ShowFrameTag")
    ET.SubElement(tags, "item", type="ShowFrameTag")
    ET.SubElement(tags, "item", type="EndTag")
    doc.getroot().set("frameCount", "1")
    doc.write(temp, encoding="utf-8", xml_declaration=True)
    ffdec = ["java", "-jar", str(jar), "-charset", "Big5"]
    swf = WORK / "symbols.swf"
    subprocess.run([*ffdec, "-xml2swf", str(temp), str(swf)], check=True)
    ids = ",".join(str(5000 + key) for key in sorted(symbols))
    subprocess.run(
        [*ffdec, "-selectid", ids, "-export", "sprite", str(WORK), str(swf)], check=True
    )


def lettering_atlases(doc, defs, phases, jar):
    """Rasterize single original lettering layers at their Flash subpixel positions."""
    tags = doc.find("tags")
    tags[:] = [
        r
        for r in tags
        if r.get("type").startswith("Define")
        or r.get("type") == "SetBackgroundColorTag"
    ]
    frames = []
    specs = {}
    for phase in phases.values():
        for name, track in phase["tracks"].items():
            key = int(name[6:]) if name[6:].isdigit() else 0
            if key not in TEXT | {1708}:
                continue
            bounds = next(n for n in defs[key] if n.tag.lower().endswith("bounds"))
            left, top = int(bounds.get("Xmin")), int(bounds.get("Ymin"))
            width = math.ceil((int(bounds.get("Xmax")) - left) / 20) + 3
            height = math.ceil((int(bounds.get("Ymax")) - top) / 20) + 3
            samples = (
                list(range(20)) if isinstance(track["y"], list) else [track["y"] % 20]
            )
            columns = min(4, len(samples))
            track["lettering"] = [width, height, columns]
            specs[name] = (width, height, columns, len(samples))
            for index, dy in enumerate(samples):
                frames.append((name, index))
                place = ET.SubElement(
                    tags,
                    "item",
                    type="PlaceObject2Tag",
                    depth="1",
                    characterId=str(key),
                    placeFlagHasCharacter="true",
                    placeFlagHasMatrix="true",
                )
                ET.SubElement(
                    place,
                    "matrix",
                    type="MATRIX",
                    hasScale="false",
                    hasRotate="false",
                    translateX=str(20 + track["x"] % 20 - left),
                    translateY=str(20 + dy - top),
                )
                ET.SubElement(tags, "item", type="ShowFrameTag")
                ET.SubElement(tags, "item", type="RemoveObject2Tag", depth="1")
    ET.SubElement(tags, "item", type="EndTag")
    doc.getroot().set("frameCount", str(len(frames)))
    doc.find("displayRect").set("Ymax", "9000")
    xml, swf = WORK / "lettering.xml", WORK / "lettering.swf"
    doc.write(xml, encoding="utf-8", xml_declaration=True)
    ffdec = ["java", "-jar", str(jar), "-charset", "Big5"]
    subprocess.run([*ffdec, "-xml2swf", str(xml), str(swf)], check=True)
    subprocess.run(
        [*ffdec, "-export", "frame", str(WORK / "lettering"), str(swf)], check=True
    )
    images = {
        name: Image.new("RGBA", (w * cols, h * math.ceil(count / cols)))
        for name, (w, h, cols, count) in specs.items()
    }
    for number, (name, index) in enumerate(frames, 1):
        w, h, cols, _ = specs[name]
        with Image.open(WORK / "lettering" / f"{number}.png") as frame:
            pixels = Image.new("RGBA", (w, h), "white")
            pixels.putalpha(frame.crop((0, 0, w, h)).convert("L"))
        images[name].paste(pixels, ((index % cols) * w, (index // cols) * h))
    return {name: (im, specs[name][:2]) for name, im in images.items()}


def main(xml, export, jar):
    WORK.mkdir(parents=True, exist_ok=True)
    ART.mkdir(parents=True, exist_ok=True)
    doc = ET.parse(xml)
    tags = doc.find("tags")
    defs = {symbol_id(t): t for t in tags if t.get("type").startswith("Define")}
    root = timeline(tags)
    clips = {}

    def clip(i):
        if i not in clips:
            clips[i] = timeline(defs[i].find("subTags"))
        return clips[i]

    controls = {}
    phases = {}
    frames = {
        "243": [(root[242], i) for i in range(801)],
        "244": [(root[243], i) for i in range(701)],
        "title": [(r, 0) for r in root[244:399]],
        "credits": [(root[399], i) for i in range(4071)],
    }

    def collect(state, frame, parent, alpha, depths, out):
        for depth, (sid, transform, tint) in sorted(state.items()):
            m = combine(parent, transform)
            opacity = round(alpha * tint / 256)
            order = (*depths, depth)
            if defs[sid].get("type") == "DefineSpriteTag":
                seq = clip(sid)
                collect(seq[frame % len(seq)], frame, m, opacity, order, out)
                continue
            assert m[:4] == IDENTITY[:4] or sid == 1702, (sid, m)
            name = "CreditsCopy" if sid == 1715 else f"Symbol{sid}"
            if sid == 1702:
                name += "Bottom" if m[1] < 0 else "Top"
            bounds = next(c for c in defs[sid] if c.tag.lower().endswith("bounds"))
            corners = [
                (m[0] * x + m[2] * y, m[1] * x + m[3] * y)
                for x in (int(bounds.get("Xmin")), int(bounds.get("Xmax")))
                for y in (int(bounds.get("Ymin")), int(bounds.get("Ymax")))
            ]
            x = round(m[4] + min(c[0] for c in corners))
            y = round(m[5] + min(c[1] for c in corners))
            # Root depth 1 carries the entire scene. The nested depth determines the layer.
            z = order[1] if len(order) > 1 else 1
            if sid == 1702:
                z = 10
            if sid == 1715:
                z = 5
            controls[name] = (sid, z)
            assert name not in out
            out[name] = (x, y, opacity)

    def compact(values):
        return values[0] if all(v == values[0] for v in values) else values

    for phase, source in frames.items():
        states = defaultdict(list)
        for frame, (display, playhead) in enumerate(source, 1):
            out = {}
            collect(display, playhead, IDENTITY, 255, (), out)
            for name, value in out.items():
                states[name].append((frame, *value))
        tracks = {}
        for name, rows in states.items():
            assert len(rows) == rows[-1][0] - rows[0][0] + 1
            tracks[name] = dict(
                first=rows[0][0],
                last=rows[-1][0],
                x=compact([r[1] for r in rows]),
                y=compact([r[2] for r in rows]),
                alpha=compact([r[3] for r in rows]),
            )
        phases[phase] = {"frames": len(source), "tracks": tracks}
    export_symbols(doc, defs, {i for i, z in controls.values() if i != 1715}, jar)
    lettering = lettering_atlases(doc, defs, phases, jar)
    children = [solid_rect("Backdrop", 0, 0, 570, 410, (0, 0, 0, 255), -1)]
    copy = {}
    html = defs[1715].get("initialText")
    edit = defs[1715]
    size = int(edit.get("fontHeight")) / 20
    leading = int(edit.get("leading")) / 20
    links = {}
    y = 2
    lines = []
    for i, paragraph in enumerate(ET.fromstring("<html>" + html + "</html>"), 1):
        value = "".join(paragraph.itertext())
        font = next((n for n in paragraph.iter("FONT") if n.get("SIZE")), None)
        if font is not None:
            size = int(font.get("SIZE"))
        if value:
            key = f"TOWER_CREDIT_{i:02}"
            copy[key] = value
            anchor = paragraph.find(".//A")
            green = (0, 255, 0, 255)
            name = f"CreditLine{i:02}"
            control = text_node(
                name, 2, y, size, green if anchor is not None else (255, 255, 255, 255)
            )
            control["properties"]["text"] = "{" + key + "}"
            lines.append(control)
            if anchor is not None:
                links[name] = anchor.get("HREF")
                face = ImageFont.truetype(
                    str(ROOT / "Assets/Fonts/HarmonyOS_SansSC_Medium.ttf"), size
                )
                url_width = round(face.getlength(anchor.get("HREF")))
                url_x = 2
                if value.startswith("(") and value.endswith(")"):
                    url_x += round(face.getlength("("))
                    control["slot"]["offsets"]["left"] = url_x
                    lines.extend(
                        [
                            text_node(name + "Left", 2, y, size),
                            text_node(name + "Right", url_x + url_width, y, size),
                        ]
                    )
                link = button(name + "Link", url_x, y, url_width, size + leading)
                lines.append(link)
        # Empty <P> inherits the preceding text size. The embedded face has
        # ascent+descent of one em; DefineEditText.leading is in twips.
        y += size + leading
    phases["credits"]["links"] = links
    children.append(panel("CreditsCopy", lines, (370, 1120), slot(0, 0, 370, 1120, 5)))
    for name, (sid, z) in controls.items():
        if sid == 1715:
            continue
        im = Image.open(WORK / f"DefineSprite_{5000 + sid}/1.png").convert("RGBA")
        if sid == 1702:
            im = im.transpose(
                Image.Transpose.ROTATE_90
                if name.endswith("Bottom")
                else Image.Transpose.TRANSPOSE
            )
        size = im.size
        props = {"texture": "/Game/Assets/System/Ending/" + name + ".png"}
        if name in lettering:
            im, size = lettering[name]
            props["textureRect"] = [0, 0, *size]
        if im.height > 2048:
            # Keep all sampled letter positions on textures supported by mobile GPUs.
            cut = (2048 // size[1]) * size[1]
            extra = name + "Page2"
            im.crop((0, cut, im.width, im.height)).save(
                ART / (extra + ".png"), optimize=True
            )
            im = im.crop((0, 0, im.width, cut))
            children.append(
                node(
                    extra,
                    "Image",
                    {
                        **props,
                        "texture": "/Game/Assets/System/Ending/" + extra + ".png",
                    },
                    slot(0, 0, *size, z),
                )
            )
            for phase in phases.values():
                if name in phase["tracks"]:
                    phase["tracks"][name]["secondPage"] = (cut // size[1]) * (
                        im.width // size[0]
                    )
        im.save(ART / (name + ".png"), optimize=True)
        image = node(name, "Image", props, slot(0, 0, *size, z))
        children.append(image)
        if sid in TEXT:
            raw = export / "texts" / f"{sid}.txt"
            from flash_text import decode_text

            original = decode_text(raw).replace("\n--- RECORDSEPARATOR ---\n", "\n")
            label = text_node(name + "Text", 0, 0, 20)
            label["slot"]["zOrder"] = z
            children.append(label)
            for phase in phases.values():
                track = phase["tracks"].get(name)
                if track is not None:
                    track["locale"] = f"FLASH_TEXT_{sid}"
                    track["digest"] = digest(original)
    finish = button("Continue", 0, 0, 570, 410)
    finish["properties"]["visible"] = False
    finish["slot"]["zOrder"] = 20
    children.append(finish)
    data_file(
        ROOT / "Data/UI/Ending.json",
        dict(
            type="uiAsset",
            designSize=dict(width=570, height=410),
            palette=dict(exposed=True, displayName="Ending", category="Scenes"),
            root=panel("Root", children),
        ),
    )
    data_file(ROOT / "Data/Flash/Endings.json", phases, compact=True)
    data_file(ROOT / "Tools/Locale/credits.json", copy)
    shutil.copyfile(export / "sounds/1717.mp3", ROOT / "Assets/Musics/Credits.mp3")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    for arg in ("xml", "export", "jar"):
        parser.add_argument(arg, type=Path)
    args = parser.parse_args()
    main(args.xml, args.export, args.jar)
