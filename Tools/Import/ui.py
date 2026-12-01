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

from PIL import Image, ImageChops, ImageDraw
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


def text_layer(group, key, box, fg, bg, size, ink=(255,255,255), value=None):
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


def stage(group, frame, exclude=()):
    fg=Image.open(args.export/'frames'/f'{frame}.png')
    bg=Image.open(blank/f'{frame}.png')
    nodes=[graphic(group+'Background',bg)]
    for number,box,size,ink in walk_text(timeline(tags,frame).values()):
        box=clamp_box(box, fg.size)
        if box[2]>box[0] and box[3]>box[1] and number not in exclude:
            nodes.extend(text_layer(group,number,box,fg,bg,size,ink))
    return nodes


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
    return [graphic('ClassPortrait'+str(i),Image.open(args.export/f'frames/{150+i}.png').crop((37,34,72,72)),37,34,1)
            for i in range(1,5)]


def build_title():
    groups=[]
    animations=[]
    for group,frame in [('Home',108),('Guide',109),('GuideEnd',110),('Bestiary',111),('Story',181)]:
        parts=stage(group,frame)
        if group=='Home':
            bare=Image.open(args.export/'frames/4.png')
            opening=[graphic('OpeningBricks',bare)]
            for ident,name,dep,start,origin in [(21,'Logo',238,4,(2880,1286)),(23,'Version',240,101,(6318,2198))]:
                called=[]
                for el in parts:
                    if el['name'].startswith(f'HomeText{ident}'):
                        clone=deepcopy(el);clone['name']=clone['name'].replace('Home','Opening');called.append(clone)
                opening.append(panel(name,called,bounds=slot(0,0,*SIZE)))
                anim=motion('Reveal'+name,name,start,108,dep,origin)
                if start>4:
                    for track,keys in anim['tracks'].items():
                        for entry in keys: entry['time']+=(start-4)/26
                        keys.insert(0,dict(time=0,value=[255,255,255,0] if track=='colour' else keys[0]['value']))
                anim['duration']=104/26
                # Last key uses the identical duration value accepted by the engine.
                for keys in anim['tracks'].values(): keys[-1]['time']=anim['duration']
                animations.append(anim)
            groups.append(panel('Opening',opening,bounds=slot(0,0,*SIZE)))
        if group=='Story':
            backdrop=graphic('TowerBricks',Image.open(args.export/'frames/150.png'))
            # In 112..150 the radial darkening is lifted off the same brick wall.
            dark=picture('Shade','OpeningBricks.png',0,0,*SIZE)
            groups.append(panel('Passage',[backdrop,dark],bounds=slot(0,0,*SIZE)))
            animations.append(fade('LiftShade','Shade',[(112,255),(150,0)]))
            body=[item for item in parts if item['name'].startswith('StoryText246')]
            prompt=[item for item in parts if item['name'].startswith('StoryText250')]
            parts=[item for item in parts if item not in body and item not in prompt]
            parts+=class_portraits()[:1]
            parts.append(panel('StoryBody',body,bounds=slot(0,0,*SIZE,3)))
            parts.append(panel('StoryPrompt',prompt,bounds=slot(0,0,*SIZE,3)))
            animations.append(fade('TellStory','StoryBody',[(151,0),(180,255),(181,255)]))
        targets={
            'Home':[('Start',70,173,128,34),('Help',222,238,130,33),('Monsters',382,302,129,34)],
            'Guide':[('Next',37,346,140,55),('GuideBack',383,346,170,55)],
            'GuideEnd':[('GuideEndBack',383,346,170,55)],
            'Bestiary':[('BestiaryBack',390,326,160,52)],
            'Story':[('Continue',0,0,570,410)]}[group]
        parts.extend(button(*spec) for spec in targets)
        if group!='Home':
            parts.append(button(group+'Return',2,2,26,26,True))
        groups.append(panel(group,parts,bounds=slot(0,0,*SIZE)))
    source=args.export/'sprites'
    corners=Image.open(source/'DefineSprite_56/1.png')
    cursor=[graphic('PointerFill',Image.open(source/'DefineSprite_54/1.png'))]
    frames=[Image.open(source/f'DefineSprite_54/{n}.png') for n in range(1,18)]
    atlas=Image.new('RGBA',(87*len(frames),42))
    for i,frame in enumerate(frames):atlas.paste(frame,(87*i,0))
    atlas.save(ART/'PointerFill.png',optimize=True)
    cursor[0]['properties']['textureRect']=[0,0,87,42]
    for i,flip in enumerate([None,Image.Transpose.FLIP_LEFT_RIGHT,Image.Transpose.FLIP_TOP_BOTTOM,Image.Transpose.ROTATE_180],1):
        cursor.append(graphic('PointerCorner'+str(i),corners.transpose(flip) if flip is not None else corners))
    cursor.append(graphic('PointerCross',Image.open(source/'DefineSprite_58/1.png')))
    groups.append(panel('Pointer',cursor,bounds=slot(0,0,*SIZE,7)))
    ui('Title',groups,animations=animations)


def build_hud():
    group='Hud'
    fg=Image.open(args.export/'frames/181.png')
    bg=Image.open(blank/'181.png')
    frame=bg.copy()
    # Tile sprites in Flash are painted above the two-pixel inner rim.
    ImageDraw.Draw(frame).rectangle((192,32,543,383),fill=BLANK)
    parts=[graphic('TowerFrame',frame), *class_portraits()]
    for n,box,size,ink in walk_text([dict(id=172)]):
        parts.extend(text_layer(group,n,box,fg,bg,size,ink))
    for obj in timeline(tags,181).values():
        n=obj.get('id')
        if n not in [174,176,177,178,179,180,181,183,184,185,186,187,188]:
            continue
        t=definitions[n];m=obj['m'];r=t.find('bounds'); center=t.get('align')=='2'
        x=m[0]/20+int(r.get('Xmin'))/20
        if center:
            x+=(int(r.get('Xmax'))-int(r.get('Xmin')))/40
        y=(m[1]+int(r.get('Ymin')))/20+2
        c=t.find('textColor')
        field=text_node(t.get('variableName'),x,y,int(t.get('fontHeight'))//20,
                        tuple(int(c.get(k,'255')) for k in ('red','green','blue','alpha')),0.5 if center else 0)
        font=definitions[int(t.get('fontId'))]
        field['properties']['bold']=font.get('fontFlagsBold')=='true'
        field['properties']['italic']=font.get('fontFlagsItalic')=='true'
        parts.append(field)
    hint=Image.open(args.export/'frames/220.png')
    parts+=text_layer('Hud',1691,(445,385,568,410),hint,bg,18,(46,0,0))
    parts += [button('Menu',33,32,40,44),button('KeyList',447,385,119,25),button('RemoteShop',34,351,60,33)]
    ui('PlayerAttrHUD',parts)


def build_menu():
    src=args.export/'sprites/DefineSprite_1672/2.png'
    fg=Image.open(src)
    bg=Image.open(blank/'DefineSprite_1672/2.png')
    without_logo=bg.copy()
    ImageDraw.Draw(without_logo).rectangle((45,50,327,270),fill=(0,0,0,255))
    body=[graphic('CommandBackdrop',without_logo)]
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
    no_arrow=bg.copy()
    alternate=Image.open(blank/'DefineSprite_1608/129.png')
    no_arrow.paste(alternate.crop((82,51,107,87)),(82,51))
    confirm=[graphic('RestartBackdrop',no_arrow.crop(bounds))]
    confirm+=text_layer('Restart',1591,clamp_box((35,0,250,132),fg.size),fg,bg,16)
    confirm.extend([button('RestartYes',0,54,259,33),button('RestartNo',0,87,259,35)])
    confirm.append(picture('RestartArrow','ChoiceArrow.png',87,58,14,14,7))
    ui('WindowMenu',[frame,cursor,panel('RestartPanel',confirm,(259,133),slot(237,63,259,133)),button('Return',2,2,26,26,True)])


def dialogue_skin():
    # Shapes 1409 and 1453 both tile bitmap 27. The clipped Flash shapes
    # produce transparent columns when separately rasterised by FFDec. Sample
    # the opaque source with wraparound at the SWF's half-pixel origin.
    bitmap = Image.open(args.export/'images/27.png').convert('RGB')
    assert bitmap.size == (32,32)
    tile = Image.new('RGBA',bitmap.size)
    for y in range(32):
        for x in range(32):
            samples = [bitmap.getpixel(((x-i)%32,(y-j)%32)) for i in (1,2) for j in (1,2)]
            tile.putpixel((x,y),tuple((sum(c)+2)//4 for c in zip(*samples))+(255,))
    atlas = Image.new('RGBA',(192,128))
    for x in range(0,128,32):
        for y in range(0,128,32):
            atlas.paste(tile,(x,y))
    atlas.save(ART/'DialogueStone.png',optimize=True)


def dialogue_outline(clip):
    # Keep only the original three-pixel stroke. The logical-size Image
    # preserves its width at both 1x and Retina scale.
    rim=Image.open(args.export/f'sprites/DefineSprite_{clip}/1.png').convert('RGBA')
    w,h=rim.size
    ImageDraw.Draw(rim).rectangle((3,3,w-4,h-4),fill=BLANK)
    return rim


def build_message_window():
    arrow_source=Image.open(args.export/'buttons/DefineButton2_1592/1_up.png')
    arrow_source.crop(arrow_source.getbbox()).save(ART/'ChoiceArrow.png',optimize=True)
    dialogue_skin()
    speech, choice = [], []
    for group,size,clip,children in [('Speech',(259,131),1454,speech),('Choice',(227,259),1410,choice)]:
        is_choice=group=='Choice'
        children.append(node(group+'Frame','Window',dict(size=list(size),windowSkin=ART_PATH+'DialogueStone.png',repeated=True),
                             slot(0,0,*size)))
        children.append(graphic(group+'Outline',dialogue_outline(clip),z=1))
        # Map actors supply a live portrait texture. The Hero uses the idle
        # front-facing cell even when movement last faced the other direction.
        px,py=(33,33) if is_choice else (14,11)
        children.append(node(group+'Portrait','CharacterView',dict(size=[32,32],texture='',animatable=False),
                             slot(px,py,32,32,2)))
        symbol,origin=(1411,(0,31)) if is_choice else (1402,(13,10))
        mount=Image.open(work/f'chrome/{symbol}.png')
        children.append(graphic(group+'PortraitMount',mount,*origin,3))
        name=text_node(group+'Name',120 if is_choice else 139,8,19,align=0.5)
        name['properties']['bold']=True
        children.append(name)
        for i in range(4):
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
    ui('WindowMessage',[content,pause,chrome],(259,259))


def build_pickup():
    src='DefineSprite_1616/2.png'
    fg=Image.open(args.export/'sprites'/src);bg=Image.open(blank/src)
    parts=[graphic('PickupPanel',bg)]
    parts+=text_layer('Picked',1611,(6,0,60,35),fg,bg,20)
    parts+=[text_node('ItemName',61,6,18),button('Advance',0,0,*fg.size),button('Return',0,0,20,20,True)]
    ui('WindowPickup',parts,fg.size)


def build_map_cover():
    fg=Image.open(args.export/'sprites/DefineSprite_877/1.png')
    bg=Image.new('RGBA',fg.size,'black')
    children=[graphic('MapCoverBackdrop',bg)]
    children.extend(text_layer('Map',21,(0,0,*fg.size),fg,bg,64))
    children.append(text_node('RegionName',176,280,23,align=0.5))
    ui('RegionTitle',[panel('Cover',children,fg.size,slot(192,32,*fg.size))],
       animations=[motion('Display','Cover',201,220,711,(7356,4162)),
                   motion('Departure','Cover',222,241,711,(7356,4162))])


def build_item():
    pages=[]
    for prefix,sprite_id,y in [('Door',1648,270),('Sword',1658,173)]:
        fg=Image.open(args.export/f'sprites/DefineSprite_{sprite_id}/2.png')
        bg=Image.open(blank/f'DefineSprite_{sprite_id}/2.png')
        parts=[graphic(prefix+'Background',bg)]
        for n,box,sz,ink in walk_text(timeline(definitions[sprite_id].find('subTags'),2).values(),(30,30,1,1)):
            box=clamp_box(box,fg.size)
            if box[0]<box[2] and box[1]<box[3]:parts.extend(text_layer(prefix,n,box,fg,bg,sz,ink))
        parts.append(text_node(prefix+'Count',153,6,19))
        parts.extend([button(prefix+'Use',38,28,140,35),button(prefix+'Quit',30,65,151,31)])
        pages.append(panel(prefix,parts,fg.size,slot(334,y,*fg.size)))
    pages.append(button('Return',2,2,26,26,True))
    ui('WindowItem',pages)


def build():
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
    subprocess.run([*java,'-selectid','1402,1411','-format','shape:png','-export','shape',str(work/'chrome'),str(args.swf)],check=True)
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
