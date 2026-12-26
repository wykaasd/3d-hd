"""Build the local cast and its Godot meshes with Blender 5.3 / bpy.
Pass optional character codes after -- to rebuild only specific people.
Each .blend keeps editable clothing and accessories, each GLB batches the
visible costume into as few skinned meshes as possible.
"""
import json
import sys
from pathlib import Path
from collections import defaultdict
import bpy
from mathutils import Euler
HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
from people_catalog import ROOT, SEATED, roster
from people_identity import PORTRAITS
import tangmen as t
import people_heads
import people_props
import people_weapons

SOURCES=HERE/'people'
OUT=ROOT/'models'/'people'
CLOTHES={'linen': ('386E83','22506B','C64030',52),
         'jade': ('74BFA9','246261','D5AE54',34),
         'ember': ('A63843','502E48','F29044',58)}

def palette(main,lining,cord,idx):
    t.main,t.under,t.accent=main,lining,cord
    t.navy=t.fade('141427',lining,.24)
    t.trim=t.fade(main,'FFEBBC',.32)
    t.jade=['62C7AE','8ED4B9','EFA964','72C6C5'][idx%4]
    t.ivory='FFEDCC'
    t.gold=['D99E58','C49358','E3AF67','D5A16A'][idx%4]

def weights(obj,point,bone):
    if obj['part'] in ('Pack','Fold','Carry'): return None
    x,y,z=point/t.scale
    if bone=='pelvis' and 'robe' in obj['part'] and z<78:
        # Attach the hem to the near leg. Ease the side pleats over a sitting
        # thigh while keeping the upper waistband firmly on the pelvis.
        w=t.clamp((78-z)/18)*.91
        side=t.clamp(.5+x/26)
        if y>0: w*=1.-.7*t.clamp(y/15.)
        return {'pelvis':1-w,'thigh.L':w*side,'thigh.R':w*(1-side)}
    return t.weighting(obj,point,bone)

def costume(cut,hem,bracers=False):
    t.who=cut
    t.robe(length=hem,seal=t.artist.partition('·')[0] in ('执枪弟子','锻造弟子','机弩弟子'))
    t.lower_coat()
    t.belt(pouches=False)
    for s,suffix in t.SIDE:
        t.arms(s,suffix,bracers)
        t.legs(s,suffix)
    t.part(None)

def proportions(name,row):
    # Vary the silhouette together with the skeleton. Hold weapon grips,
    # the porch exchange, equipment and the soles at their authored anchors.
    p=PORTRAITS[name]
    shoulder,waist,depth={'少年':(.94,.94,.95),'柔':(.91,.96,1.01),'修长':(.95,.87,.94),
        '娃':(.9,.99,1.),'壮童':(1.03,1.1,1.05),'健':(1.04,.97,1.01),
        '瘦':(.9,.88,.93),'厚':(1.07,1.22,1.17),'壮':(1.11,1.06,1.07),'魁':(1.16,1.14,1.14)}[p.build]
    if row['code'] in ('hero','mother'): shoulder=waist=depth=1.
    grip=row['code'].startswith('tm_')
    if grip: shoulder=1.
    child=row['height']<1.4 or name=='小药童'
    def fit(x,y,z):
        u=t.clamp((z-.84)/.29)
        strength=t.clamp((1.31-z)/.1)*t.clamp((z-.45)/.35)
        spread=1+(waist-1+(shoulder-waist)*u)*strength
        return (x*spread,y*(1+(depth-1)*strength),z)
    joints=t.joints()
    for key,pos in joints.items():
        if not grip or '.' not in key:joints[key]=fit(*pos)
    for bone,objects in t.groups.items():
        for ob in objects:
            if bone=='head':
                for v in ob.data.vertices:
                    v.co.x*=p.width*(1.115 if child else 1.)
                    if child:
                        v.co.y*=1.11
                        v.co.z=1.30+(v.co.z-1.30)*1.076
            elif not (grip and '.' in bone):
                for v in ob.data.vertices:v.co=fit(*v.co)
    return joints

def sculpt(name,row):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    t.mats=[]
    t.materials()
    t.g=None
    t.artist=name
    t.groups=defaultdict(list)
    t.scale=.01
    idx=row['idx']
    code=row['code']
    palette(row['main'],row['lining'],row['knot'],idx)
    people_heads.head(name,row)
    batches=defaultdict(list)
    def collect(label):
        for objects in t.groups.values():
            for obj in objects:
                if 'batch' not in obj:
                    obj['batch']=label
                    batches[label].append(obj)
    if code=='hero':
        collect('Head')
        for label,(color,lining,knot,hem) in CLOTHES.items():
            palette(color,lining,knot,idx)
            costume(2,hem,label=="ember")
            collect(label)
        palette(row['main'],row['lining'],row['knot'],idx)
    else:
        cut=row['cut']
        hem=(60 if name in SEATED else [23,55,41,45][cut]+(idx%5)*2-4)
        costume(cut,hem)
    if code.startswith('tm_'):
        people_weapons.build(code)
    elif code!='rider':
        people_props.build(t,name,row['job'])
        t.part(None)
    for objects in t.groups.values():
        for obj in objects:
            part=obj['part']
            if part in ('Wood','Sword','Pack','Fold'):
                obj['batch']=part
                batches[part].append(obj)
    collect('Body')
    rig=t.bind(code,t.groups,proportions(name,row),weights)
    rig['姓名']=name
    rig['身份']=row['job']
    rig['面部设定']=' · '.join(str(v) for v in PORTRAITS[name][:-1])
    for label,objects in batches.items():
        stage=bpy.data.collections.new(label)
        bpy.context.scene.collection.children.link(stage)
        for obj in objects:
            for coll in list(obj.users_collection): coll.objects.unlink(obj)
            stage.objects.link(obj)
            obj.hide_set(label in ('jade','ember','Sword','Wood','Fold'))
            obj.hide_render=obj.hide_get()
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.clip_start=.001
            space.overlay.show_overlays=False
            space.shading.type='SOLID'
            space.shading.color_type='VERTEX'
            space.shading.light='STUDIO'
            space.shading.show_cavity=True
            space.shading.cavity_type='WORLD'
            space.region_3d.view_rotation=Euler((1.469,0,0)).to_quaternion()
            space.region_3d.view_location=(0,0,.939)
            space.region_3d.view_distance=1.81
            space.region_3d.view_perspective='ORTHO'
    bpy.ops.object.select_all(action='DESELECT')
    bpy.ops.wm.save_as_mainfile(filepath=str(SOURCES/(code+'.blend')),compress=True)
    # Merge after skinning, so meshes with the same material render together.
    total=0
    for label,objects in batches.items():
        bpy.ops.object.select_all(action='DESELECT')
        for ob in objects:
            ob.hide_set(False)
            ob.hide_render=False
            ob.select_set(True)
        obj=objects[0]
        bpy.context.view_layer.objects.active=obj
        if len(objects)>1: bpy.ops.object.join()
        obj.name=label
        obj.data.name=code+'_'+label
        obj['part']=label
        total+=len(obj.data.loop_triangles)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(OUT/(code+'.glb')),export_format='GLB',use_selection=True,
        export_skins=True,export_animations=False,export_vertex_color='MATERIAL',export_extras=True,
        export_materials='EXPORT')
    print('CAST',code,name,total,'triangles',flush=True)

if __name__=='__main__':
    cast=roster()
    assert set(cast)==set(PORTRAITS),set(cast)^set(PORTRAITS)
    SOURCES.mkdir(exist_ok=True)
    OUT.mkdir(exist_ok=True,parents=True)
    codes=sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else []
    (ROOT/'people'/'roster.json').write_text(json.dumps(cast,ensure_ascii=False,indent=1)+'\n', encoding='utf8')
    for name,row in cast.items():
        if not codes or row['code'] in codes:
            sculpt(name,row)
