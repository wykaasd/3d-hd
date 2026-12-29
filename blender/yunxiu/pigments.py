"""Re-fit the original, centimetre-accurate Blender pieces to the Yunxiu set.
Keep the original hinges, animation space and hand-designed enamel patterns.
Put grain along the length of a beam and courses across each plane of a hip.
"""
from joinery import *
from functools import lru_cache

@lru_cache(None)
def code(v):
    return "".join("%02x"%round(max(0.,f)**(1./2.2)*255)for f in v[:3])

def xyz(v):
    return P(v.x,v.z,-v.y)

PIGMENT={
    'Tile':'1a4350 224e58 264c57 163d49 43737b 27636b 365f6b 254956 1b4051 233846 2b424e 253945 324654 506472 384e5c 657986 2d414f 4a7880',
    'SilkLamp':'ff631c f32912 ff5223 ff7421 ff4d0b ffca53 ffaf3c ff8228 bd3214 de3212 ff4b09 ffaf18 b3200d',
    'Window':'ffe3a3 ffcc74 edac55 efac55 ffda82 ffb055 ffbd64 ffbd57 ffd37c ffce73 ffe4a6',
    'Bronze':'f7bd5a c38742 99522b ba9558 dfb568 ad814d be9955 b59462 9f703d 989148 cb9560 d5a870 dfac5c b47a42 df9d48 edcb77',
    'Porcelain':'579baf aad8d5 65c2a3 37a79b 76bfaa 31938a 52938a 387873 4c9991 cddbc2 40718a 3a7971 336464',
    'Silk':'831e19 83201a af3726 84322a 933b26 97a44f 81365b 742653 933859 5b2443 254476 ad3540 bb242a 872435',
    'Lacquer':'af3024 cb492a 9c3929 1f615e 18484a 142d39 153f53 162e39 1a3842 143647 247979 a13720 6c2324 84342c 216261 205051',
    'Paper':'e6d3ae f1e3bf fff0d4 f1daab d9bc93 e5d3a6 f1c369',
    'Chalk':'e4d9bd ddd3a9 e5cfaa dbbf96',
    'Woven':'b99569 7e5940 84634a',
    'Slate':'343741 3d3c46 45494a 232029 494249 48444a 42414c 4d4b51 748693 4b4242 263c48 514650 403743 273242 314051 465e66',
    'Ashlar':'555057 807569 796e61 918377',
    'Moss':'97b64e 647a38 569243 6a9538 adc354 648529 516c2e 27563f 7ca250 b7cf52 537536 327159 778440 899c5e 97b828',
}
FINISH={k:m for m,keys in PIGMENT.items() for k in keys.split()}

@lru_cache(None)
def paint(label,k):
    m=FINISH.get(k)
    if not m:
        r,g,b=bytes.fromhex(k)
        m='Slab' if max(r,g,b)-min(r,g,b)<=42 and g>66 else 'Teak'
    if 'Banner' in label or 'Standard' in label:
        if k in ('18484a','142d39','1f615e','153f53'):m='Silk'
    if ('Lamp' in label or 'Belfry' in label) and m=='Window':m='SilkLamp'
    if 'Paving' in label or label in ('TrainingCourt','EastCourt','EastPlinth','WestPlinth'):
        if m in ('Tile','Lacquer'):m='Porcelain'
    if label=='PracticeBag' and m=='Teak':m='Woven'
    if label=='RegisterBoard' and k in ('c7985d','d4a869'):m='Paper'
    # Recover some detail in the blue eave shadows. Old primary reds and
    # yellow metal retain their local hue under the warm light.
    tone=rgba(k)[:3]
    if m=='Tile':tone=tuple(t*.945+v for t,v in zip(tone,(.043,.058,.092)))
    elif m=='Bronze':tone=tuple(t*.795+v for t,v in zip(tone,(.039,.03,.026)))
    elif m=='Slab':tone=tuple(t*.933+v for t,v in zip(tone,(.057,.063,.073)))
    elif m in ('Lacquer','Teak','Silk'):
        tone=tuple(t*.895+v for t,v in zip(tone,(.024,.022,.032)))
    elif m=='Porcelain':tone=tuple(t*.862+v for t,v in zip(tone,(.02,.031,.034)))
    elif m=='Window':tone=tuple(t*.894+v for t,v in zip(tone,(.052,.02,.013)))
    return m,tone

def recover(name,folder,omit=(),detail=None,interior=False):
    with bpy.data.libraries.load(str(Here.parent/(name+'.blend')),link=False) as (catalog,loaded):
        loaded.objects=catalog.objects[:]
    for ob in sorted(loaded.objects,key=lambda x:x.name):
        if ob.type!='MESH' or ob.name in omit:continue
        assert ob.parent is None and max(abs(x-1)for x in ob.scale)<1e-5
        assert max(abs(ob.rotation_euler[i])for i in (0,1))<1e-5
        g=Part(ob.name,xyz(ob.location),folder=folder)
        g.pivot_angle=ob.rotation_euler.z
        me=ob.data
        c=me.color_attributes.active_color
        assert c.domain=='POINT'
        coords=[xyz(v.co) for v in me.vertices]
        for poly in me.polygons:
            ids=poly.vertices[:]
            k=code(tuple(c.data[ids[0]].color[:3]))
            m,tone=paint(ob.name,k)
            vs=[coords[i] for i in ids]
            if interior:
                # Interior shading includes a measured visibility volume and
                # uses the original linear tones for lamp and fabric masks.
                tone=tuple(c.data[ids[0]].color[:3])
                if k=='ffd37c':
                    p=vs[0]
                    m='Window' if abs(p.x)>5.81 or abs(p.z)>3.61 else 'SilkLamp'
                elif k in ('ffce73','ffe4a6','e6d3ae'):m='Paper'
                elif k in ('d9bc93','b88056','d9ae7c'):m='Chalk'
                elif k in ('dc9d54','e5d3a6','fff0d4'):m='Porcelain'
                elif k in ('b47a42','cd9758'):m='Teak'
                elif (ob.name.endswith('Floor') or ob.name=='Room') and .01<vs[0].y<.064 and k in ('812b2c','872435','742653','367c77','205051'):m='Lozenge'
            along=None
            if m in ('Teak','Lacquer','Woven','Bronze'):
                along=max((v-vs[i-1] for i,v in enumerate(vs)),key=lambda v:v.length_squared)
                if along.y<-.01:along.negate()
            elif m=='Tile':
                # Follow the front and side cambers without shearing.
                along=X if abs(vs[1].x-vs[0].x)>abs(vs[1].z-vs[0].z) else Z
            g.face(vs,m,tone,along=along)
        if detail:detail(g)
    for ob in loaded.objects:
        bpy.data.objects.remove(ob,do_unlink=True)
    bpy.data.orphans_purge(do_recursive=True)
