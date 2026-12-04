"""Extract editable Ludork UI layers from a JPEXS export of the original SWF.

Run with Python, Pillow and OpenCC. The SWF stays an import input; no Flash runtime is
shipped. Static lettering is kept as a shaped-run cache. Locale.xlsx supplies
the text at runtime, including for edits without a matching original outline.
"""
import argparse
from copy import deepcopy
import json
import math
import struct
import subprocess
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image, ImageDraw
from opencc import OpenCC
from flash_text import decode_text

ROOT = Path(__file__).resolve().parents[2]
ART = ROOT / 'Assets/System/Flash'
ART.mkdir(exist_ok=True, parents=True)
ART_PATH = '/Game/Assets/System/Flash/'
SIZE = (570, 410)
BLANK = (0, 0, 0, 0)
SIMPLIFIED = OpenCC("t2s")


def rect_size(data):
    return (5 + 4 * (data[0] >> 3) + 7) // 8


def remove_text(source, out):
    data = source.read_bytes()
    if data[:3] != b'FWS':
        raise ValueError('Expected an uncompressed SWF')
    position = 8 + rect_size(data[8:]) + 4
    result = bytearray(data[:position])
    while position < len(data):
        header, = struct.unpack_from('<H', data, position)
        position += 2
        tag, length = header >> 6, header & 63
        if length == 63:
            length, = struct.unpack_from('<I', data, position)
            position += 4
        body = data[position:position + length]
        position += length
        if tag in (11, 33, 37):
            # Empty shape, same character ID and bounding rectangle. Retaining
            # bounds keeps every nested movie clip's registration point intact.
            body = body[:2 + rect_size(body[2:])] + bytes(4)
            tag = 2
        length = len(body)
        result.extend(struct.pack('<H', tag << 6 | min(63, length)))
        if length >= 63:
            result.extend(struct.pack('<I', length))
        result.extend(body)
    result[4:8] = struct.pack('<I', len(result))
    out.write_bytes(result)


def slot(x, y, w, h, z=0, auto=False):
    return dict(anchors=dict(min=[0, 0], max=[0, 0]),
                offsets=dict(left=x, top=y, right=w, bottom=h),
                alignment=[0, 0], autoSize=auto, zOrder=z)


def node(name, kind, props, bounds=None, children=None):
    result = dict(name=name, controlId='Engine.' + kind, properties=props,
                  editor={}, children=children or [])
    if bounds is not None:
        result['slot'] = bounds
    return result


def panel(name, children, size=SIZE, bounds=None):
    return node(name, 'Canvas', dict(size=list(size)), bounds, children)


CYAN = [0, 153, 204, 255]


def solid_rect(name, x, y, width, height, colour, z=0):
    return node(name, 'SolidRect', {'size': [width, height], 'fillColor': list(colour)},
                slot(x, y, width, height, z))


def outline_rect(name, x, y, width, height, colour=CYAN, thickness=3, z=1):
    # The control registry supports outward outlines. Anchor four filled
    # edges inside the box so its measured and visible bounds agree.
    edges = []
    t = thickness
    for side, low, high, offsets, size in [
        ('Top', [0, 0], [1, 0], (0, 0, 0, t), (width, t)),
        ('Bottom', [0, 1], [1, 1], (0, -t, 0, t), (width, t)),
        ('Left', [0, 0], [0, 1], (0, t, t, t), (t, height - 2*t)),
        ('Right', [1, 0], [1, 1], (-t, t, t, t), (t, height - 2*t)),
    ]:
        placement = slot(*offsets)
        placement['anchors'] = {'min': low, 'max': high}
        edges.append(node(name + side, 'SolidRect',
                          dict(size=list(size), fillColor=list(colour)), placement))
    return panel(name, edges, (width, height), slot(x, y, width, height, z))


def stone_panel(name, x, y, width, height, z=0):
    return dict(name=name, controlId='Project:Parts/Shared/TowerPanel', properties={},
                slot=slot(x, y, width, height, z), editor={}, children=[])


def tiled_floor(name, size, origin=(0, 0), z=0):
    return node(name, 'Image', {
        'texture': '/Game/Assets/Tilesets/Tower.png',
        'textureRect': [448, 224, 32, 32], 'drawAs': 'Tile',
    }, slot(*origin, *size, z))


def build_shared_panel():
    width, height = 160, 96
    children = [tiled_floor('Stone', (width, height)), outline_rect('Border', 0, 0, width, height)]
    for z, child in enumerate(children):
        child['slot'] = slot(0, 0, 0, 0, z)
        child['slot']['anchors']['max'] = [1, 1]
    asset = dict(type='uiAsset', designSize=dict(width=width, height=height),
                 palette=dict(exposed=True, displayName='Tower Panel', category='Parts / Shared'),
                 root=panel('Root', children, (width, height)))
    (ROOT / 'Data/UI/Parts/Shared/TowerPanel.json').write_text(
        json.dumps(asset, ensure_ascii=False, indent=2) + '\n', encoding='utf-8')


def picture(name, filename, x, y, w, h, z=0):
    return node(name, 'Image', {'texture': ART_PATH + filename}, slot(x, y, w, h, z))


def graphic(name, im, x=0, y=0, z=0):
    filename = name + '.png'
    im.save(ART / filename, optimize=True)
    return picture(name, filename, x, y, *im.size, z)


def text_node(name, x, y, size, colour=(255, 255, 255, 255), align=0):
    item = node(name, 'PlainText', dict(text='', characterSize=size, colour=list(colour)), slot(x, y, 0, 0, 4, True))
    item['slot']['alignment'][0] = align
    return item


def button(name, x, y, w, h, return_button=False):
    path = '/Game/Assets/System/ReturnButton.png' if return_button else ART_PATH + 'Hit.png'
    return node(name, 'Button', dict(texture=path), slot(x, y, w, h, 10))


def ui(name, children, size=SIZE, animations=None):
    asset = dict(type='uiAsset', designSize=dict(width=size[0], height=size[1]),
                 palette=dict(exposed=True, displayName=name, category='Scenes' if name in ['Init','Title'] else 'Windows'),
                 root=panel('Root', children, size))
    if animations:
        asset['animations'] = animations
    (ROOT / 'Data/UI' / (name + '.json')).write_text(json.dumps(asset, ensure_ascii=False, indent=2) + '\n')


def digest(value):
    # Locale.xlsx uses zh_CN. Its original wording selects the original Flash
    # artwork verbatim. Edits fall back to native text at the same location.
    value = SIMPLIFIED.convert(value)
    result = 2166136261
    for byte in value.encode():
        result = ((result ^ byte) * 16777619) & 0xffffffff
    return f'{result:08x}'


def text_value(number):
    s=decode_text(args.export/'texts'/f'{number}.txt')
    return s.replace('\n--- RECORDSEPARATOR ---\n','\n')


def isolate_ink(fg, bg, box, ink):
    # Invert source-over blending against the text-free render. Use the
    # strongest contrasting channel to minimise roundoff on textured surfaces.
    orig = fg.crop(box).convert('RGBA')
    clean = bg.crop(box).convert('RGBA')
    bitmap = Image.new('RGBA', orig.size)
    pixels = []
    for a,b in zip(orig.getdata(),clean.getdata()):
        if a == b:
            pixels.append(BLANK)
            continue
        channel=max(range(3),key=lambda i:abs(ink[i]-b[i]))
        delta = ink[channel] - b[channel]
        alpha = round(255*(a[channel]-b[channel])/delta) if delta else 255
        if b[3] == 0:
            alpha = a[3]
        alpha = max(1,min(255,alpha))
        out=list(ink)
        if b[3]==255 and a[3]==255:
            for channel in range(3):
                delta=a[channel]-b[channel]
                limit=(255-b[channel]) if delta>0 else b[channel]
                if limit:
                    alpha=max(alpha,math.ceil(255*abs(delta)/limit))
            out=[max(0,min(255,round(b[c]+(a[c]-b[c])*255/alpha))) for c in range(3)]
        pixels.append((*out, alpha))
    bitmap.putdata(pixels)
    return bitmap


def text_layer(group, key, box, fg, bg, size, ink=(255,255,255), value=None):
    bitmap = isolate_ink(fg, bg, box, ink)
    bounds = bitmap.getbbox()
    if bounds is None:
        return []
    x,y = box[0]+bounds[0],box[1]+bounds[1]
    im=bitmap.crop(bounds)
    stem=f'{group}Text{key}'
    fn=f'{stem}.png'
    im.save(ART/fn,optimize=True)
    keyvalue = text_value(key) if value is None else value
    return [picture(f'{stem}Ink_{digest(keyvalue)}',fn,x,y,*im.size,3),
            text_node(stem+'Text',x,y,size,(*ink,255))]


def xml_matrix(t):
    if t is None:
        return 0,0,1,1
    return tuple(float(t.get(k,d)) for k,d in [('translateX','0'),('translateY','0'),('scaleX','1'),('scaleY','1')])


def compose(a,b):
    return (a[0]+a[2]*b[0],a[1]+a[3]*b[1],a[2]*b[2],a[3]*b[3])


def timeline(tags, frame):
    frame_index=1
    objects={}
    for t in tags:
        kind=t.get('type')
        if kind.startswith('PlaceObject'):
            depth=int(t.get('depth'))
            obj=objects.get(depth,{}).copy() if t.get('placeFlagMove')=='true' else {}
            if 'characterId' in t.attrib:
                obj['id']=int(t.get('characterId'))
            if t.find('matrix') is not None:
                obj['m']=xml_matrix(t.find('matrix'))
            objects[depth]=obj
        elif kind.startswith('RemoveObject'):
            objects.pop(int(t.get('depth')),None)
        elif kind=='ShowFrameTag':
            if frame_index==frame:
                break
            frame_index+=1
    return objects


def walk_text(items, parent=(0,0,1,1)):
    for item in items:
        ident=item.get('id')
        if ident not in definitions:
            continue
        tag=definitions[ident]
        kind=tag.get('type')
        m=compose(parent,item.get('m',(0,0,1,1)))
        if kind in ('DefineTextTag','DefineText2Tag'):
            rect=tag.find('textBounds')
            bbox=tuple((m[i%2]+float(rect.get(k))*m[i%2+2])/20 for i,k in enumerate(('Xmin','Ymin','Xmax','Ymax')))
            record=tag.find('textRecords/item')
            colour=record.find('textColor')
            yield ident, (math.floor(bbox[0])-1,math.floor(bbox[1])-1,math.ceil(bbox[2])+1,math.ceil(bbox[3])+1), max(1,round(float(record.get('textHeight'))/20*m[3])), tuple(int(colour.get(c)) for c in ('red','green','blue'))
        elif kind=='DefineSpriteTag':
            yield from walk_text(timeline(tag.find('subTags'),1).values(),m)
        elif kind=='DefineButton2Tag':
            chars=[dict(id=int(c.get('characterId')),m=xml_matrix(c.find('placeMatrix'))) for c in tag.findall('characters/item') if c.get('buttonStateUp')=='true']
            yield from walk_text(chars,m)


def clamp_box(box,size):
    return max(0,box[0]),max(0,box[1]),min(size[0],box[2]),min(size[1],box[3])


def stage_text(group, frame):
    # The frame pair is an import-time stencil for individual text runs only.
    original = Image.open(args.export / "frames" / f"{frame}.png")
    without_text = Image.open(blank / f"{frame}.png")
    labels = []
    for number, box, size, ink in walk_text(timeline(tags, frame).values()):
        box = clamp_box(box, original.size)
        if box[2] > box[0] and box[3] > box[1]:
            labels.extend(text_layer(group, number, box, original, without_text, size, ink))
    return labels


def motion(name,target,start,end,depth,origin):
    tracks={'translation':[], 'colour':[]}
    xy,alpha=origin,255
    frame=1
    for tag in tags:
        if tag.get('type','').startswith('PlaceObject') and tag.get('depth')==str(depth):
            if tag.get('placeFlagMove')!='true':
                alpha=255
            matrix=tag.find('matrix')
            if matrix is not None: xy=xml_matrix(matrix)[:2]
            colour=tag.find('colorTransform')
            if colour is not None: alpha=round(int(colour.get('alphaMultTerm',256))*255/256)
        if tag.get('type')=='ShowFrameTag':
            if start<=frame<=end:
                tracks['translation'].append({'time':(frame-start)/26,'value':[(xy[i]-origin[i])/20 for i in (0,1)]})
                tracks['colour'].append({'time':(frame-start)/26,'value':[255,255,255,alpha]})
            if frame==end: break
            frame+=1
    return dict(name=name,target=target,duration=(end-start)/26,tracks=tracks)


def fade(name,target,frames):
    keys=[dict(time=(f-frames[0][0])/26,value=[255,255,255,a]) for f,a in frames]
    return dict(name=name,target=target,duration=keys[-1]['time'],tracks={'colour':keys})


def class_portraits():
    from hud_layout import face_controls
    return face_controls()


def hud_resource_marks(parts, group):
    from hud_layout import split_resource_marks
    with Image.open(args.export / "frames/181.png") as foreground, Image.open(blank / "181.png") as background:
        return split_resource_marks(parts, group, foreground, background)


def title_artwork():
    """Import the two navigation ornaments and the isolated SWF radial overlay."""
    shapes = work / "title-shapes"
    shapes.mkdir(parents=True, exist_ok=True)
    subprocess.run(
        [
            "java",
            "-jar",
            str(args.ffdec),
            "-selectid",
            "60,62",
            "-format",
            "shape:png",
            "-export",
            "shape",
            str(shapes),
            str(args.swf),
        ],
        check=True,
    )
    dot = Image.open(shapes / "62.png").convert("RGBA")
    dot.save(ART / "TitlePageDot.png", optimize=True)
    # The white help-frame edges are native rectangles. Only its rounded ends
    # need art. Store the four original 13px corners on a small texture.
    frame = Image.open(shapes / "60.png").convert("RGBA")
    w, h = frame.size
    radius = 13
    corners = Image.new("RGBA", (4 * radius, radius))
    for i, (x, y) in enumerate(((0, 0), (w - radius, 0), (0, h - radius), (w - radius, h - radius))):
        corners.paste(frame.crop((x, y, x + radius, y + radius)), (i * radius, 0))
    corners.save(ART / "TitleFrameCorners.png", optimize=True)

    # Sprite 19 contains only shape 18, an uncoloured radial alpha gradient.
    # Its registration point places it at (-96,-168) on the stage.
    vignette = Image.open(args.export / "sprites/DefineSprite_19/1.png").convert("LA")
    assert vignette.getextrema()[0] == (0, 0)
    vignette.save(ART / "TitleVignette.png", optimize=True)


def build_title_help_frame():
    # Shapes 60 and 79 have the same corner radius and stroke thickness.
    # All four edge lengths follow the nested frame's designer slot.
    width, height = 512, 280
    radius, stroke = 13, 6
    children = []
    for name, low, high, offsets, size in [
        ("Top", [0, 0], [1, 0], (radius, 0, radius, stroke), (width - 2 * radius, stroke)),
        ("Bottom", [0, 1], [1, 1], (radius, -stroke, radius, stroke), (width - 2 * radius, stroke)),
        ("Left", [0, 0], [0, 1], (0, radius, stroke, radius), (stroke, height - 2 * radius)),
        ("Right", [1, 0], [1, 1], (-stroke, radius, stroke, radius), (stroke, height - 2 * radius)),
    ]:
        edge = solid_rect(name, 0, 0, *size, (255, 255, 255, 255))
        edge["slot"] = slot(*offsets)
        edge["slot"]["anchors"] = {"min": low, "max": high}
        children.append(edge)
    for i, (name, ax, ay) in enumerate(
        (("TopLeft", 0, 0), ("TopRight", 1, 0), ("BottomLeft", 0, 1), ("BottomRight", 1, 1))
    ):
        corner = picture(name, "TitleFrameCorners.png", -radius * ax, -radius * ay, radius, radius)
        corner["properties"]["textureRect"] = [i * radius, 0, radius, radius]
        corner["slot"]["anchors"] = {"min": [ax, ay], "max": [ax, ay]}
        children.append(corner)
    asset = dict(
        type="uiAsset",
        designSize={"width": width, "height": height},
        palette=dict(exposed=True, displayName="Help Frame", category="Parts / Title"),
        root=panel("Root", children, (width, height)),
    )
    path = ROOT / "Data/UI/Parts/Title/HelpFrame.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(asset, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def title_help_frame(name, x, y, width, height):
    return dict(
        name=name,
        controlId="Project:Parts/Title/HelpFrame",
        properties={},
        slot=slot(x, y, width, height),
        editor={},
        children=[],
    )


def bestiary_portraits():
    from floors import MONSTERS

    placements = timeline(tags, 111)
    portraits = []
    for placed in placements.values():
        symbol = placed.get("id")
        if symbol not in (87, 92, 97, 102, 107, 112, 117, 122):
            continue
        monster = MONSTERS.index(symbol) + 1
        mx, my, *_ = placed["m"]
        portraits.append(
            node(
                f"BestiaryMonster{monster:02}",
                "CharacterView",
                {
                    "size": [32, 32],
                    "texture": f"/Game/Assets/Characters/Tower/Monsters/{monster:02}.png",
                    "textureRect": [0, 0, 32, 32],
                    "characterScale": [1, 1],
                    "animatable": True,
                    "switchInterval": 4 / 26,
                },
                slot(round(mx / 20) - 16, round(my / 20) - 16, 32, 32, 2),
            )
        )
    return portraits


def opening_page(home_text):
    children, animations = [], []
    for ident, name, depth, start, origin in [
        (21, "Logo", 238, 4, (2880, 1286)),
        (23, "Version", 240, 101, (6318, 2198)),
    ]:
        run = []
        for label in home_text:
            if label["name"].startswith(f"HomeText{ident}"):
                clone = deepcopy(label)
                clone["name"] = clone["name"].replace("Home", "Opening")
                run.append(clone)
        children.append(panel(name, run, bounds=slot(0, 0, *SIZE)))
        animation = motion("Reveal" + name, name, start, 108, depth, origin)
        if start > 4:
            for track, keys in animation["tracks"].items():
                for entry in keys:
                    entry["time"] += (start - 4) / 26
                initial = [255, 255, 255, 0] if track == "colour" else keys[0]["value"]
                keys.insert(0, dict(time=0, value=initial))
        animation["duration"] = 104 / 26
        for keys in animation["tracks"].values():
            keys[-1]["time"] = animation["duration"]
        animations.append(animation)
    return panel("Opening", children, bounds=slot(0, 0, *SIZE, 2)), animations


def title_pointer():
    source = args.export / "sprites"
    corners = Image.open(source / "DefineSprite_56/1.png")
    frames = [Image.open(source / f"DefineSprite_54/{n}.png") for n in range(1, 18)]
    atlas = Image.new("RGBA", (87 * len(frames), 42))
    for i, frame in enumerate(frames):
        atlas.paste(frame, (87 * i, 0))
    atlas.save(ART / "PointerFill.png", optimize=True)
    fill = picture("PointerFill", "PointerFill.png", 0, 0, 87, 42)
    fill["properties"]["textureRect"] = [0, 0, 87, 42]
    children = [fill]
    flips = [
        None,
        Image.Transpose.FLIP_LEFT_RIGHT,
        Image.Transpose.FLIP_TOP_BOTTOM,
        Image.Transpose.ROTATE_180,
    ]
    for i, flip in enumerate(flips, 1):
        children.append(
            graphic("PointerCorner" + str(i), corners.transpose(flip) if flip is not None else corners)
        )
    children.append(graphic("PointerCross", Image.open(source / "DefineSprite_58/1.png")))
    return panel("Pointer", children, bounds=slot(0, 0, *SIZE, 7))


def build_title():
    from hud_layout import atlas_tile

    title_artwork()
    build_title_help_frame()
    home_text = stage_text("Home", 108)
    opening, animations = opening_page(home_text)
    # The SWF first places bitmap 15 (Tower cell 93) at exactly one source
    # pixel per stage pixel. Its spotlight fades independently at frames 112–150.
    children = [
        atlas_tile("TitleBricks", 93, 0, 0, *SIZE),
        picture("Vignette", "TitleVignette.png", -96, -168, 740, 740, 1),
        opening,
    ]
    animations.append(fade("LiftShade", "Vignette", [(112, 255), (150, 0)]))
    home = []
    # Keep the diagonal arrangement between the logo and the footer. Offsets
    # of the three original lettering runs are relative to their SWF plates.
    commands = [("Start", 30, 70, 174), ("Load", None, 0, 0), ("Settings", None, 0, 0),
                ("Help", 37, 223, 238), ("Monsters", 42, 383, 302)]
    native_captions = {
        "Load": ("ui.json", "TITLE_LOAD"),
        "Settings": ("title_settings.json", "TITLE_GAME_SETTINGS"),
    }
    for row, (name, symbol, original_x, original_y) in enumerate(commands):
        # Keep both ends of the four-option diagonal; divide it into four equal steps.
        x, y = 70 + row * 78, 158 + row * 36
        home.append(tiled_floor(name + "Surface", (128, 32), (x, y)))
        home.append(button(name, x, y, 128, 32))
        if name in native_captions:
            source, key = native_captions[name]
            label = text_node("Home" + name + "Text", x + 64, y + 3, 27, align=0.5)
            label["properties"]["bold"] = True
            lettering = deepcopy(label)
            lettering["name"] = "Home" + name + "Ink_Brush"
            lettering["properties"]["font"] = "/Game/Assets/Fonts/MaShanZheng-Title.ttf"
            lettering["editor"]["previewText"] = json.loads(
                (ROOT / "Tools/Locale" / source).read_text(encoding="utf-8")
            )[key]
            home.extend([lettering, label])
        else:
            for label in home_text:
                if label["name"].startswith(f"HomeText{symbol}"):
                    offsets = label["slot"]["offsets"]
                    offsets["left"] += x - original_x
                    offsets["top"] += y - original_y
    children.append(panel("Home", home + home_text, bounds=slot(0, 0, *SIZE, 2)))

    page_buttons = {
        "Guide": [("Next", 41, 357, 37, 346, 140, 55), ("GuideBack", 404, 357, 383, 346, 170, 55)],
        "GuideEnd": [("GuideEndBack", 404, 357, 383, 346, 170, 55)],
        "Bestiary": [("BestiaryBack", 394, 332, 390, 326, 160, 52)],
    }
    for group, frame in [("Guide", 109), ("GuideEnd", 110), ("Bestiary", 111)]:
        if group == "Bestiary":
            parts = [title_help_frame(group + "Frame", 14, 66, 544, 325), *bestiary_portraits()]
        else:
            parts = [title_help_frame(group + "Frame", 33, 63, 512, 280)]
        for name, dot_x, dot_y, x, y, w, h in page_buttons[group]:
            parts.extend(
                [
                    picture(name + "Dot", "TitlePageDot.png", dot_x, dot_y, 41, 41, 2),
                    button(name, x, y, w, h),
                ]
            )
        parts += stage_text(group, frame)
        parts.append(button(group + "Return", 2, 2, 26, 26, True))
        children.append(panel(group, parts, bounds=slot(0, 0, *SIZE, 2)))

    story_labels = stage_text("Story", 181)
    body = [label for label in story_labels if label["name"].startswith("StoryText246")]
    prompt = [label for label in story_labels if label["name"].startswith("StoryText250")]
    hud_labels = hud_resource_marks(
        [label for label in story_labels if label not in body and label not in prompt], "Story"
    )
    story = [
        # The story precedes the map sprites, so the inner part of shape 248's
        # three-pixel stroke is still visible inside the shared gameplay opening.
        solid_rect("StoryMapRim", 192, 32, 352, 352, CYAN),
        solid_rect("StoryMapBlack", 194, 33, 349, 349, (0, 0, 0, 255)),
        dict(
            name="StoryTowerFrame",
            controlId="Project:Parts/Shared/TowerHUDFrame",
            properties={},
            slot=slot(0, 0, *SIZE, 1),
            editor={},
            children=[],
        ),
        *class_portraits()[:1],
        *hud_labels,
        panel("StoryBody", body, bounds=slot(0, 0, *SIZE, 3)),
        panel("StoryPrompt", prompt, bounds=slot(0, 0, *SIZE, 3)),
        button("Continue", 0, 0, *SIZE),
    ]
    children.append(panel("Story", story, bounds=slot(0, 0, *SIZE, 2)))
    animations.append(fade("TellStory", "StoryBody", [(151, 0), (180, 255), (181, 255)]))
    children.append(title_pointer())
    ui("Title", children, animations=animations)


def build_hud():
    group='Hud'
    fg=Image.open(args.export/'frames/181.png')
    bg=Image.open(blank/'181.png')
    from hud_layout import write_frame
    parts=[write_frame(args.export, work, args.ffdec), *class_portraits()]
    for n,box,size,ink in walk_text([dict(id=172)]):
        parts.extend(text_layer(group,n,box,fg,bg,size,ink))
    # Align 15px stat digits with their label baselines and center the larger
    # resource counts on their multiplication signs in the 32px rows.
    number_y_adjustment = {
        'lv': 2, 'hp': 2, 'at': 2, 'df': 3, 'miss': 3, 'exp': 2,
        'yellowkey': 6, 'bluekey': 5, 'redkey': 6, 'gold': 7,
    }
    for obj in timeline(tags,181).values():
        n=obj.get('id')
        if n not in [174,176,177,178,179,180,181,183,184,185,186]:
            continue
        t=definitions[n];m=obj['m'];r=t.find('bounds'); center=t.get('align')=='2'
        x=m[0]/20+int(r.get('Xmin'))/20
        if center:
            x+=(int(r.get('Xmax'))-int(r.get('Xmin')))/40
        name=t.get('variableName')
        y=(m[1]+int(r.get('Ymin')))/20+2+number_y_adjustment.get(name,0)
        c=t.find('textColor')
        field=text_node(name,x,y,int(t.get('fontHeight'))//20,
                        tuple(int(c.get(k,'255')) for k in ('red','green','blue','alpha')),0.5 if center else 0)
        font=definitions[int(t.get('fontId'))]
        field['properties']['bold']=font.get('fontFlagsBold')=='true'
        field['properties']['italic']=font.get('fontFlagsItalic')=='true'
        parts.append(field)
    map_name = text_node('MapName', 368, 5, 15, align=0.5)
    map_name['properties']['bold'] = True
    parts.append(map_name)
    hint=Image.open(args.export/'frames/220.png')
    parts+=text_layer('Hud',1691,(445,385,568,410),hint,bg,18,(46,0,0))
    parts += [button('Menu',33,32,40,44),button('KeyList',447,385,119,25),button('RemoteShop',34,351,60,33)]
    ui('PlayerAttrHUD',hud_resource_marks(parts, group))


def build_menu():
    src=args.export/'sprites/DefineSprite_1672/2.png'
    fg=Image.open(src)
    bg=Image.open(blank/'DefineSprite_1672/2.png')
    without_logo=bg.copy()
    ImageDraw.Draw(without_logo).rectangle((45,50,327,270),fill=(0,0,0,255))
    # The command screen is black with two placements of the same white
    # flourish (Flash shape 1660), above the separate title and option labels.
    flourish_mask=bg.crop((2,19,77,29)).convert('L')
    flourish=Image.new('RGBA',flourish_mask.size,'white')
    flourish.putalpha(flourish_mask)
    body=[solid_rect('CommandSurface',0,0,*fg.size,[0,0,0,255]),
          graphic('CommandFlourish',flourish,2,19,1),
          picture('ItemFlourish','CommandFlourish.png',190,18,*flourish.size,1)]
    body.extend(text_layer('Menu',21,(45,50,327,270),bg,without_logo,72,(77,77,77)))
    for n,box,size,ink in walk_text(timeline(definitions[1672].find('subTags'),2).values()):
        box=clamp_box(box,fg.size)
        if box[0]<box[2] and box[1]<box[3]:
            body.extend(text_layer('Menu',n,box,fg,bg,size,ink))
    for name,x,y,w,h in [('Music',0,141,176,30),('Restart',0,177,176,30),('Save',0,210,176,30),('Load',0,244,176,30),('Fly',187,24,163,40),('Book',187,76,163,38),('Door',187,126,163,38),('Sword',187,175,163,38)]:
        body.append(button(name,x,y,w,h))
    frame=panel('CommandPanel',body,fg.size,slot(192,32,*fg.size))
    cursor=picture('Cursor','ChoiceArrow.png',0,0,16,16,8)
    fg=Image.open(args.export/'sprites/DefineSprite_1608/128.png')
    bg=Image.open(blank/'DefineSprite_1608/128.png')
    bounds=fg.getbbox()
    box_size=(bounds[2]-bounds[0],bounds[3]-bounds[1])
    confirm=[stone_panel('RestartSurface',0,0,*box_size)]
    confirm+=text_layer('Restart',1591,clamp_box((35,0,250,132),fg.size),fg,bg,16)
    confirm.extend([button('RestartYes',0,54,259,33),button('RestartNo',0,87,259,35)])
    confirm.append(picture('RestartArrow','ChoiceArrow.png',87,58,14,14,7))
    ui('WindowTowerCommands',[frame,cursor,panel('RestartPanel',confirm,(259,133),slot(237,63,259,133)),button('Return',2,2,26,26,True)])


def build_message_window():
    arrow_source=Image.open(args.export/'buttons/DefineButton2_1592/1_up.png')
    arrow_source.crop(arrow_source.getbbox()).save(ART/'ChoiceArrow.png',optimize=True)
    speech, choice = [], []
    for group,size,children in [('Speech',(259,131),speech),('Choice',(227,259),choice)]:
        is_choice=group=='Choice'
        children.append(stone_panel(group+'Panel',0,0,*size))
        # Map actors supply a live portrait texture. The Hero uses the idle
        # front-facing cell even when movement last faced the other direction.
        px,py=(33,33) if is_choice else (14,11)
        children.append(node(group+'Portrait','CharacterView',dict(size=[32,32],texture='',animatable=False),
                             slot(px,py,32,32,2)))
        x,y=(32,31) if is_choice else (13,10)
        children.append(outline_rect(group+'PortraitBorder',x,y,35,35,z=3))
        if is_choice:
            children.append(solid_rect('ChoiceDivider',2,112,size[0]-4,3,CYAN,1))
        name=text_node(group+'Name',120 if is_choice else 139,8,19,align=0.5)
        name['properties']['bold']=True
        children.append(name)
        for i in range(4 if is_choice else 5):
            row=text_node(f'{group}Line{i+1}',70 if is_choice else 57,32+17*i,14)
            row['properties']['bold']=not is_choice
            children.append(row)
    speech.extend([text_node('ContinueText',248,103,16,align=1),button('Advance',0,0,259,131)])
    for i in range(4):
        choice.append(text_node(f'ChoiceText{i+1}',111,126+i*31,19,align=0.5))
        choice.append(button(f'Choose{i+1}',2,116+i*31,223,31))
    choice.append(picture('ChoiceCursor','ChoiceArrow.png',64,130,14,14,7))
    # Long replacement text paginates in the upper part of an offer before
    # exposing purchase choices.
    choice.append(text_node('ChoiceContinue',215,227,16,align=1))
    choice.append(button('AdvanceChoice',0,0,227,259))
    content=panel('Content',[panel('Speech',speech,(259,131),slot(0,0,259,131)),
                             panel('Choice',choice,(227,259),slot(0,0,227,259))],(259,259),slot(0,0,259,259))
    chrome=dict(name='WindowChrome',controlId='Project:Parts/Shared/WindowChrome',properties={},
                slot=slot(0,0,227,26,11),editor={},children=[])
    pause=dict(name='WindowPauseMark',controlId='Project:Parts/Shared/WindowPauseMark',properties={},
               slot=slot(0,0,16,16,0),editor={},children=[])
    # WindowBase uses its host frame for sizing; the shared TowerPanel draws each page.
    host_frame=node('WindowFrame','Window',dict(size=[259,259],windowSkin='',visible=False),slot(0,0,259,259))
    ui('WindowMessage',[host_frame,content,pause,chrome],(259,259))


def build_pickup():
    width, height = 419, 35
    parts = [
        stone_panel('PickupSurface',0,0,width,height),
        text_node('Obtained',13,10,18),
        text_node('ItemName',61,10,18),
        button('Advance',0,0,width,height),
    ]
    ui('WindowPickup',parts,(width,height))


def build_map_cover():
    fg=Image.open(args.export/'sprites/DefineSprite_877/1.png')
    bg=Image.new('RGBA',fg.size,'black')
    children=[solid_rect('CoverSurface',0,0,*fg.size,[0,0,0,255])]
    children.extend(text_layer('Map',21,(0,0,*fg.size),fg,bg,64))
    children.append(text_node('RegionName',176,280,23,align=0.5))
    ui('RegionTitle',[panel('Cover',children,fg.size,slot(192,32,*fg.size))],
       animations=[motion('Display','Cover',201,220,711,(7356,4162)),
                   motion('Departure','Cover',222,241,711,(7356,4162))])


def build_item():
    pages=[]
    for prefix,sprite_id,y,icon_rect in [('Door',1648,270,[64,96,32,32]),('Sword',1658,173,[0,160,32,32])]:
        fg=Image.open(args.export/f'sprites/DefineSprite_{sprite_id}/2.png')
        bg=Image.open(blank/f'DefineSprite_{sprite_id}/2.png')
        parts=[stone_panel(prefix+'Surface',0,0,*fg.size),
               node(prefix+'Icon','Image',{'texture':'/Game/Assets/Tilesets/Tower.png',
                                           'textureRect':icon_rect},slot(22,34,32,32,1)),
               outline_rect(prefix+'IconFrame',20,32,35,35,z=2),
               picture(prefix+'Cursor','ChoiceArrow.png',70,43,13,14,2)]
        quit_cursor=picture(prefix+'QuitCursor','ChoiceArrow.png',46,75,13,14,2)
        quit_cursor['properties']['visible']=False
        parts.append(quit_cursor)
        for n,box,sz,ink in walk_text(timeline(definitions[sprite_id].find('subTags'),2).values(),(30,30,1,1)):
            box=clamp_box(box,fg.size)
            if box[0]<box[2] and box[1]<box[3]:parts.extend(text_layer(prefix,n,box,fg,bg,sz,ink))
        parts.append(text_node(prefix+'Count',153,6,19))
        parts.extend([button(prefix+'Use',38,28,140,35),button(prefix+'Quit',30,65,151,31)])
        pages.append(panel(prefix,parts,fg.size,slot(334,y,*fg.size)))
    pages.append(button('Return',2,2,26,26,True))
    ui('WindowTowerTool',pages)


def build():
    build_shared_panel()
    Image.new('RGBA',(1,1),BLANK).save(ART/'Hit.png')
    build_title()
    build_hud()
    build_menu()
    build_message_window()
    build_pickup()
    build_item()
    build_map_cover()


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--swf',type=Path,required=True)
    parser.add_argument('--ffdec',type=Path,required=True,help='Path to ffdec.jar')
    parser.add_argument('--export',type=Path,required=True,help='Original FFDec export directory')
    args=parser.parse_args()
    work=ROOT/'build/flash/ui'; work.mkdir(parents=True,exist_ok=True)
    blank=work/'blank'; blank.mkdir(exist_ok=True)
    xml=work/'source.xml'
    java=['java','-jar',str(args.ffdec)]
    subprocess.run([*java,'-swf2xml',str(args.swf),str(xml)],check=True)
    remove_text(args.swf,work/'blank.swf')
    subprocess.run([*java,'-select','1,4,108-111,181','-export','frame',str(blank),str(work/'blank.swf')],check=True)
    subprocess.run([*java,'-selectid','1608,1616,1648,1658,1672,1673','-export','sprite',str(blank),str(work/'blank.swf')],check=True)
    tags=ET.parse(xml).getroot().find('tags')
    definitions={}
    for t in tags:
        if not t.get('type','').startswith('Define') or t.get('type')=='DefineButtonSoundTag':
            continue
        for k in ('characterID','spriteId','buttonId','shapeId','fontID','bitmapId','morphShapeId'):
            if k in t.attrib:
                definitions[int(t.get(k))]=t
                break
    build()
