"""Native, independently editable pieces of the frame shared by the tower and its story."""

from copy import deepcopy
import json
from math import ceil
from pathlib import Path
import subprocess
import xml.etree.ElementTree as XML

from PIL import Image, ImageDraw

from ui import ART, ART_PATH, ROOT, CYAN, node, panel, slot, solid_rect

ATLAS = "/Game/Assets/Tilesets/Tower.png"
HEROES = ("Hero", "HeroKing", "HeroBrave", "HeroSage")


def atlas_tile(name, tile, x, y, width, height):
    return node(
        name,
        "Image",
        {
            "texture": ATLAS,
            "textureRect": [32 * (tile % 16), 32 * (tile // 16), 32, 32],
            "drawAs": "Tile",
        },
        slot(x, y, width, height),
    )


def face_controls():
    # Keep four independent, transparent character frames in a shared texture.
    # Only the 0.4,0.3 subpixel placement differs from the on-map idle frames.
    texture = "/Game/Assets/Characters/Tower/HeroPortraits.png"
    return [
        node(
            f"ClassPortrait{i + 1}",
            "Image",
            {"texture": texture, "textureRect": [32 * i, 0, 32, 32]},
            slot(38, 37, 32, 32, 1),
        )
        for i in range(len(HEROES))
    ]


def placed_bitmap(source, phase_x, phase_y, matte=None):
    # Flash uses eight fractional bits with clamped edge samples. Its RGB
    # filter operates on premultiplied colour; the texture used by SFML
    # stores straight colour and keeps every transparent silhouette edge.
    image = source.convert("RGBA")
    width, height = image.size
    pixels = image.load()
    result = Image.new("RGBA", image.size)
    output = result.load()
    dx, dy = ceil(phase_x * 256), ceil(phase_y * 256)
    for y in range(height):
        row, v = divmod(y * 256 - dy, 256)
        top, bottom = max(0, min(height - 1, row)), max(0, min(height - 1, row + 1))
        for x in range(width):
            col, u = divmod(x * 256 - dx, 256)
            left, right = max(0, min(width - 1, col)), max(0, min(width - 1, col + 1))
            samples = (pixels[left, top], pixels[right, top], pixels[left, bottom], pixels[right, bottom])
            weights = ((256 - u) * (256 - v), u * (256 - v), (256 - u) * v, u * v)
            alpha = (sum(c[3] * w for c, w in zip(samples, weights)) + 32768) // 65536
            if alpha == 0:
                continue
            colour = []
            for channel in range(3):
                value = sum(((c[channel] * c[3] + 127) // 255) * w for c, w in zip(samples, weights))
                premultiplied = (value + 32768) // 65536
                straight = min(255, (premultiplied * 255 + alpha // 2) // alpha)
                if matte is not None and alpha < 255:
                    # A partially transparent 8-bit sample has several valid
                    # straight-alpha encodings. Resolve ties on the original
                    # unmodified stone tile so SFML's one-round blend agrees
                    # with Flash's separately rounded source and destination.
                    tile, origin_x, origin_y = matte
                    background = tile.getpixel(((origin_x + x) % tile.width, (origin_y + y) % tile.height))[
                        channel
                    ]
                    target = premultiplied + (background * (255 - alpha) + 127) // 255
                    actual = (straight * alpha + background * (255 - alpha) + 127) // 255
                    if actual != target:
                        straight = max(
                            0, min(255, (target * 255 - background * (255 - alpha) + alpha // 2) // alpha)
                        )
                colour.append(straight)
            output[x, y] = (*colour, alpha)
    return result


def build_portrait_texture(floor):
    directory = ROOT / "Assets/Characters/Tower"
    atlas = Image.new("RGBA", (32 * len(HEROES), 32))
    for index, name in enumerate(HEROES):
        sheet = Image.open(directory / (name + ".png"))
        pose = placed_bitmap(sheet.crop((0, 0, 32, 32)), 0.4, 0.3, (floor, 38, 37))
        atlas.paste(pose, (32 * index, 0))
    atlas.save(directory / "HeroPortraits.png", optimize=True)


def local_image(name, texture, x, y, w, h, *, tiled=False, z=0):
    props = {"texture": ART_PATH + texture + ".png"}
    if tiled:
        props["drawAs"] = "Tile"
    return node(name, "Image", props, slot(x, y, w, h, z))


def split_resource_marks(children, group, foreground, background):
    # Text 135 is the same white X drawn on four different stone cells. Extract
    # only its alpha, using all four placements to resolve 8-bit rounding.
    # Keep the workbook's one text entry and its editable replacement control.
    for index, ink in enumerate(children):
        if not ink["name"].startswith(group + "Text135Ink_"):
            continue
        source = ART / Path(ink["properties"]["texture"]).name
        with Image.open(source) as run:
            run_size = run.size
        x0, y0 = ink["slot"]["offsets"]["left"], ink["slot"]["offsets"]["top"]
        step = 32
        width, height = run_size[0], run_size[1] - 3 * step
        glyph = Image.new("RGBA", (width, height), (255, 255, 255, 0))
        for y in range(height):
            for x in range(width):
                samples = [
                    (
                        background.getpixel((x0 + x, y0 + y + row * step))[0],
                        foreground.getpixel((x0 + x, y0 + y + row * step))[0],
                    )
                    for row in range(4)
                ]
                alpha = next(
                    a
                    for a in range(256)
                    if all(a + (base * (255 - a) + 127) // 255 == shown for base, shown in samples)
                )
                glyph.putpixel((x, y), (255, 255, 255, alpha))
        glyph.save(ART / "ResourceTimes.png", optimize=True)
        marks = [
            local_image(group + name + "Times", "ResourceTimes", 0, row * step, width, height)
            for row, name in enumerate(("YellowKey", "BlueKey", "RedKey", "Gold"))
        ]
        children[index] = panel(ink["name"], marks, run_size, ink["slot"])
        source.unlink()
        break
    return children


def stroke_coverage(work, ffdec):
    """Rasterize just three vector outlines to recover the Flash pen's edge coverage."""
    doc = XML.parse(work / "source.xml")
    root = doc.getroot()
    tags = root.find("tags")
    shapes = {int(t.get("shapeId")): t for t in tags if t.get("shapeId") in ("149", "152", "248")}
    hud = next(t for t in tags if t.get("spriteId") == "172")
    placements = [
        (shapes[149], next(t for t in hud.find("subTags") if t.get("characterId") == "150")),
        (shapes[152], next(t for t in hud.find("subTags") if t.get("characterId") == "170")),
        (shapes[248], next(t for t in tags if t.get("characterId") == "249")),
    ]
    tags.clear()
    root.set("frameCount", "1")
    bg = XML.SubElement(tags, "item", type="SetBackgroundColorTag", forceWriteAsLong="false")
    XML.SubElement(bg, "backgroundColor", type="RGB", red="0", green="0", blue="0")
    for depth, (shape, placement) in enumerate(placements, 1):
        # Opaque white on opaque black gives the stroke alpha in each channel.
        # The import mask contains no textures, panel backgrounds or lettering.
        for colour in shape.iter("color"):
            colour.attrib.update(red="255", green="255", blue="255")
        tags.append(shape)
        place = deepcopy(placement)
        place.set("depth", str(depth))
        place.set("characterId", shape.get("shapeId"))
        tags.append(place)
    XML.SubElement(tags, "item", type="ShowFrameTag", forceWriteAsLong="false")
    XML.SubElement(tags, "item", type="EndTag", forceWriteAsLong="false")
    directory = work / "hud-strokes"
    directory.mkdir(exist_ok=True)
    xml, swf = directory / "strokes.xml", directory / "strokes.swf"
    doc.write(xml, encoding="utf-8", xml_declaration=True)
    java = ["java", "-jar", str(ffdec)]
    subprocess.run([*java, "-xml2swf", str(xml), str(swf)], check=True, stdout=subprocess.DEVNULL)
    subprocess.run(
        [*java, "-export", "frame", str(directory), str(swf)], check=True, stdout=subprocess.DEVNULL
    )
    mask = Image.open(directory / "1.png").getchannel("R")
    # Flash draws map tiles over the inner part of the map pen.
    ImageDraw.Draw(mask).rectangle((192, 32, 543, 383), fill=0)
    return mask


def hud_borders(coverage):
    """Each editable border uses four native rails and four small antialiased corner caps."""
    texture = "HUDStrokeCorners"
    atlas = Image.new("RGBA", (32, 32))
    borders = []
    for row, (name, x, y, w, h, corner, top, bottom, left, right, inset) in enumerate(
        (
            ("AttributeBorder", 31, 31, 131, 195, 3, 3, 3, 3, 3, 0),
            ("ResourceBorder", 32, 255, 131, 131, 3, 3, 3, 3, 3, 0),
            ("StatusBorder", 76, 51, 81, 27, 7, 1, 1, 1, 1, 1),
            ("MapFrame", 191, 30, 355, 355, 3, 2, 1, 1, 2, 0),
        )
    ):
        children = [
            solid_rect(name + "Top", corner, 0, w - 2 * corner, top, CYAN),
            solid_rect(name + "Bottom", corner, h - bottom, w - 2 * corner, bottom, CYAN),
            solid_rect(name + "Left", inset, corner, left, h - 2 * corner, CYAN),
            solid_rect(name + "Right", w - right, corner, right, h - 2 * corner, CYAN),
        ]
        corners = (
            ("TopLeft", 0, 0),
            ("TopRight", w - corner, 0),
            ("BottomLeft", 0, h - corner),
            ("BottomRight", w - corner, h - corner),
        )
        for col, (part, dx, dy) in enumerate(corners):
            mask = coverage.crop((x + dx, y + dy, x + dx + corner, y + dy + corner))
            ink = Image.new("RGBA", mask.size, tuple(CYAN))
            ink.putalpha(mask)
            atlas.paste(ink, (col * 8, row * 8))
            children.append(
                node(
                    name + part,
                    "Image",
                    {
                        "texture": ART_PATH + texture + ".png",
                        "textureRect": [col * 8, row * 8, corner, corner],
                    },
                    slot(dx, dy, corner, corner),
                )
            )
        if name == "ResourceBorder":
            # Shape 149 has a one-pixel spur on the left edge.
            alpha = coverage.getpixel((31, 353))
            borders.append(solid_rect(name + "PenEnd", 31, 353, 1, 1, [*CYAN[:3], alpha], 2))
        borders.append(panel(name, children, (w, h), slot(x, y, w, h, 2)))
    atlas.save(ART / (texture + ".png"), optimize=True)
    return borders


def write_frame(export, work, ffdec):
    # Four disjoint pieces leave an actual 352x352 opening in the HUD. All
    # tile origins stay aligned to the original 32px grid.
    children = [
        atlas_tile("TopWall", 93, 0, 0, 570, 32),
        atlas_tile("LeftWall", 93, 0, 32, 192, 352),
        atlas_tile("RightWall", 93, 544, 32, 26, 352),
        atlas_tile("BottomWall", 93, 0, 384, 570, 26),
        atlas_tile("FloorIndicatorStone", 126, 320, 0, 96, 32),
        atlas_tile("AttributeStone", 126, 32, 32, 128, 192),
    ]
    floor = Image.open(export / "images/27.png").convert("RGB")
    build_portrait_texture(floor)
    for name, phase in (("ResourceStoneTop", 0.10), ("ResourceStone", -0.15)):
        placed_bitmap(floor, 0.10, phase).save(ART / (name + ".png"), optimize=True)
    # Shape 133 has one column from x=64.1. Its top cell differs in phase from
    # the other three. Shape 148 supplies the remaining two right-hand columns.
    children += [
        solid_rect("ResourceIconBackground", 32, 256, 32, 128, (0, 0, 0, 255)),
        local_image("UpperCounterStone", "ResourceStoneTop", 64, 256, 32, 32, tiled=True),
        local_image("LowerCounterStone", "ResourceStone", 64, 288, 32, 96, tiled=True),
        local_image("QuantityStone", "ResourceStone", 96, 256, 64, 128, tiled=True),
    ]
    for name, bitmap, y, phase in (
        ("YellowKey", 136, 257, 0.10),
        ("BlueKey", 139, 288, 0.10),
        ("RedKey", 142, 320, 0.10),
        ("Coin", 145, 351, -0.15),
    ):
        art = "Resource" + name
        placed_bitmap(Image.open(export / f"images/{bitmap}.png"), 0.10, phase).save(
            ART / (art + ".png"), optimize=True
        )
        children.append(local_image(name + "Icon", art, 33, y, 32, 32))
    children.extend(hud_borders(stroke_coverage(work, ffdec)))
    frame = {
        "type": "uiAsset",
        "designSize": {"width": 570, "height": 410},
        "palette": {"exposed": True, "displayName": "Tower HUD Frame", "category": "Parts / Shared"},
        "root": panel("Root", children),
    }
    path = "Parts/Shared/TowerHUDFrame"
    (ROOT / "Data/UI" / (path + ".json")).write_text(json.dumps(frame, ensure_ascii=False, indent=2) + "\n")
    return {
        "name": "TowerHUDFrame",
        "controlId": "Project:" + path,
        "properties": {},
        "slot": slot(0, 0, 570, 410),
        "editor": {},
        "children": [],
    }
