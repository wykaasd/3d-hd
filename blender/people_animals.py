"""Editable livestock for Qingxi. Rebuild with Blender 5.3's bpy Python.

GlTF export uses the Tangmen vertex pigments and a compact articulated rig.
Coordinates are centimetres, -Y forward, feet at Z = 0. The tallest point
including horn, comb or crown fluff sets the nominal one-metre game scale.
"""
from collections import defaultdict
from math import sin, cos, tau
from pathlib import Path
import sys

import bpy
from mathutils import Euler, Vector

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import tangmen as t
from tangmen_rig import _add_bones, _skin

NAMES = {'ox': '黄牛', 'hen': '母鸡', 'chick': '雏鸡', 'rooster': '雄鸡'}
CREAM = 'FFF0BE'
INK = '211927'
CLAY = 'B76035'
COAT = 'DF8944'
CORAL = 'DB3732'
FEET = 'E78D27'


def part(label, joint):
    t.part(label, joint)
    return t.g


def joint(name, start, end, parent='root'):
    bones[name] = (Vector(start) * t.scale, Vector(end) * t.scale, parent)


def ombre(low, high, z, height):
    return lambda p,i,j: t.fade(low, high, t.clamp((p[2]-z)/height))


def eye(p, r, ox=False):
    x,y,z = p
    s = 1 if x>0 else -1
    g = t.g
    g.orb((x, y, z), (r, r*.82, r*1.18), INK, t.ENAMEL, 14, 8)
    g.orb((x+s*r*.34, y-r*.18, z-r*.1), (r*.71,r*.72,r*.89),
          ombre('AC5C29',INK,z-r,r*1.07), t.ENAMEL, 12, 7)
    g.orb((x+s*r*.48,y-r*.42,z+r*.02), (r*.62,r*.58,r*.72), '191520', t.ENAMEL, 12, 7)
    for dx,dy,h,sz in ((.51,.89,.39,.25),(.99,.55,.24,.13)):
        g.orb((x+s*r*dx,y-r*dy,z+r*h), (r*sz,)*3, 'FFFADA', t.ENAMEL, 8, 5)
    if ox:
        g.tube([(x+s*r*a,y+r*b,z+r*c) for a,b,c in
                [(-1.27,.1,.74),(-.44,-.18,1.1),(.51,.15,1.08),(1.4,.63,.61)]],
               [.21,.84,.78,.21], '5D322A', n=7, steps=2)


def ox_leg(s, suffix, rear):
    b = ('hind' if rear else 'fore')+suffix
    x = s*15.5
    y = 33 if rear else -30
    knee = y + (4.5 if rear else -2)
    joint(b, (x,y,56), (x,knee,29))
    joint(b+'_shin', (x,knee,29), (x,y,8), b)
    joint(b+'_foot', (x,y,8), (x,y-9,3), b+'_shin')
    g = part('后腿' + suffix if rear else '前腿' + suffix,b)
    g.lathe([(26,5,5.5,x,knee),(30,6.8,7,x,knee),(38,8,9,x,y+1),
             (48,10,14 if rear else 12,x,y),(57,11.3,15,x,y),
             (63,9,13,x-s*2,y),(70,6.5,9,x-s*3,y)],
            ombre('AA5233',COAT,25,38), n=14)
    g = part('小腿'+b,b+'_shin')
    g.lathe([(5,4,5,x,y),(11,5.1,5.5,x,y),(16,4.6,5,x,y),
             (24,5.2,5.8,x,knee),(30,6.55,6.74,x,knee),(33,5.8,6,x,knee)],
            ombre('D6904F',CLAY,12,11), n=14)
    g.lathe([(7,5.34,5.87,x,y),(13,5.19,5.58,x,y),(15,4.8,5.14,x,y)], 'F3CB8D', n=14)
    g = part('分蹄'+b,b+'_foot')
    for side in (-1,1):
        xx = x+side*3.1
        g.lathe([(0,2.84,7.4,xx,y-1.8),(.85,3.14,7.78,xx,y-1.8),
                 (4,3.06,7.3,xx,y-1.3),(8,2.88,5.5,xx-side*.39,y),
                 (9,2.5,4.2,xx-side*.63,y)], ombre('262033','684536',0,7), n=12,ex=2.65)


def ox():
    joint('body',(0,0,55),(0,0,73))
    joint('neck',(0,-31,59),(0,-58,69),'body')
    joint('head',(0,-58,69),(0,-73,60),'neck')
    joint('tail',(0,48,71),(0,61,39),'body')
    g = part('牛身','body')
    g.lathe([(27,7,18,0,4),(30,14,36,0,4),(36,23,45,0,3),
             (46,27,50,0,2),(56,28,52,0,1),(66,26,51,0,1),
             (75,22,47,0,1),(80,16,39,0,0),(83,7,29,0,0)],
            ombre('9B492D','E99F54',31,44), n=32, ex=2.33)
    g.orb((0,-24,68),(23,26,19), ombre(CLAY,'E9A059',48,34), n=20,l=12)
    for s, suffix in t.SIDE:
        ox_leg(s,suffix,False)
        ox_leg(s,suffix,True)
    g = part('牛尾','tail')
    g.tube([(0,45,70),(0,54,69),(0,59,58),(1,61,39),(4,62,27)],
           [4.3,3.3,2.46,2.06,1.92],CLAY,n=9,steps=3)
    for i in (-1,0,1):
        g.tube([(4,62,29),(4+i*2,63,23),(6+i*2,63,18),(10+i*3,61,14+abs(i))],
               [1.67,3.4,2.56,.14], '582B28' if i else '774130',n=7,steps=3)
    g = part('牛颈','neck')
    g.tube([(0,-24,60),(0,-35,63),(0,-46,66),(0,-55,67)],
           [20,21,19,16],ombre(CLAY,'EA9850',48,35),n=20,steps=2)
    # The vermilion collar sits behind the ears. A small brass bell hangs off it.
    for h,c,r in ((-2,'941C23',1.36),(0,'D83C27',2.25),(2,'EB8C41',.94)):
        g.tube([(20*sin(i*tau/24),-45+h+cos(i*tau/24)*6.28,
                 65.5+20*cos(i*tau/24)) for i in range(24)],r,c,n=7,closed=True)
    g.tube([(0,-48,48),(0,-49,40)],1.6,'7F3420',n=7)
    g.lathe([(34,5,5,0,-49),(36,5.56,5.56,0,-49),(37,4.6,4.6,0,-49),
             (42,3.72,3.72,0,-49),(44,2.16,2.16,0,-49)],'E7AB42',t.BRASS,14)
    g.orb((0,-49,34),(1.92,1.92,2.55),'793D23',t.BRASS,10,6)
    g = part('面颊','head')
    g.lathe([(49,8,9,0,-67),(52,14,15,0,-67),(61,18,19,0,-63),
             (70,22.8,21,0,-60),(78,23,20,0,-59),(85,19,17,0,-58),
             (90,13,11,0,-57),(91,6,6,0,-57)],
            ombre('AB4F2F','EBA054',52,32), n=28, ex=2.23)
    g.orb((0,-77,53),(15.6,12.4,10.25),ombre('B16957','F7C695',45,15), n=24,l=14)
    for s, suffix in t.SIDE:
        g.orb((s*7.4,-87,55),(2.61,1.66,2.23),'55312E',n=12,l=6,tilt=s*.34)
        eye((s*14.5,-75,70),3.4,True)
    g.tube([(-8,-86.2,50),(-4,-87.7,48.7),(0,-88,48.5),
            (4,-87.7,48.7),(8,-86.2,50)], [.12,.38,.42,.38,.12],'7E4341',n=6,steps=2)
    for s, suffix in t.SIDE:
        g.tube([(s*4,-81.4,62),(s*14,-75,61),(s*19.45,-66,63),(s*22,-57,69)],
               1.18,'BB3327',n=7,steps=3)
        horn = [(s*x,y,z) for x,y,z in ((14,-57,82),(23,-55,85),(30,-55,89),
                                         (35,-57,94),(37,-62,100))]
        g.tube(horn,[6,5.45,3.7,2,.12],ombre('AD764B',CREAM,81,15),n=12,steps=3)
        joint('ear'+suffix,(s*18,-56,76),(s*34,-53,70),'head')
        ear = part('牛耳'+suffix,'ear'+suffix)
        for front in (False,True):
            ear.tube([(s*x,y-(2.8 if front else 0),z) for x,y,z in
                      ((18,-56,75),(26,-56,75),(32,-55,73),(38,-53,70))],
                     [.22,3.4,3.22,.1] if front else [1.71,5.42,5.22,.13],
                     'ED9A78' if front else CLAY,n=10,steps=3,normal=(0,1,0),flat=.38 if front else .68)
        g = part('额纹'+suffix,'head')
    for i in (-2,-1,0,1,2):
        x = 4.5*i
        g.tube([(x,-59,89),(x+2,-66,89),(x+1,-74,85),(x-3,-79,79+abs(i))],
               [2.2,4,3.41,.13], '864127' if i%2 else '9F522A', n=8, steps=3)


def bird_leg(s, suffix):
    x = s*10.1
    leg = 'fore'+suffix
    joint(leg,(x,0,31),(x,4,16))
    joint(leg+'_shin',(x,4,16),(x,0,3),leg)
    joint(leg+'_foot',(x,0,3),(x,-11,2),leg+'_shin')
    g = part('小腿'+suffix,leg)
    g.tube([(x,-1,32),(x,3,23),(x,4,15)],[4,2.83,2.6],FEET,n=10)
    g = part('跗蹠'+suffix,leg+'_shin')
    g.tube([(x,4,18),(x,4,15),(x,0,3)],[2.3,2.72,2.2],FEET,n=10)
    for i in range(3):
        g.tube([(x,1+i,5+3*i),(x,1.46+i,6.3+3*i)],2.53,'F6B537',n=8)
    g = part('鸡爪'+suffix,leg+'_foot')
    for d in (-1,0,1):
        g.tube([(x,1,3),(x+d*3.25,-5,1.98),(x+d*6.6,-14+4*abs(d),1.54)],
               [2.13,1.86,.76], 'F7AC37',n=8,steps=2)
    g.tube([(x,1,3),(x,6,1.48)], [2.1,.63], 'DF7329',n=8)


def bird(kind):
    chick = kind == 'chick'
    rooster = kind == 'rooster'
    color, light, shade = {
        'hen':('DC9150','FFF0C7','894535'),
        'chick':('FFCE46','FFF3A1','E8872B'),
        'rooster':('C34A26','FEB447','562839')}[kind]
    y,z,r = (-16,68,27) if chick else ((-30,72,15.2) if rooster else (-31,67,18.6))
    joint('body',(0,0,40),(0,0,58))
    joint('neck',(0,-2 if chick else -13,40),(0,y,z),'body')
    joint('head',(0,y,z),(0,y-15,z),'neck')
    joint('tail',(0,25,44),(0,42,57),'body')
    g = part('绒羽','body')
    g.orb((0,3,40),(30 if chick else 26,35 if chick else 39,25),
          ombre(shade,color,17,34),n=26,l=16)
    g.orb((0,-11,38),(25 if chick else 23,26,22),
          ombre(color,light,18,31),n=22,l=14)
    g = part('颈羽','neck')
    g.tube([(0,-10,40),(0,y*.68,50),(0,y*.93,z-7),(0,y,z)],
           [22,20,r*.89,r*.72], ombre(color,light,42,27),n=20,steps=2)
    if not chick:
        for k in range(11):
            a = tau*k/11
            g.tube([(sin(a)*w,cy-cos(a)*w,h) for w,cy,h in
                    ((10,y,z),(14,y*.88,z-10),(19,y*.73,53),(21,y*.67,44+k%3))],
                   [1.5,4.4,5.5,.22], light if k%2 else t.fade(color,light,.68),n=7,steps=2)
    g = part('眉眼','head')
    g.orb((0,y,z),(r,r*1.04,r),ombre(color,light,z-r,r*1.74),n=24,l=15)
    for s,_ in t.SIDE:
        eye((s*.71*r,y-.71*r,z+.057*r),r*.192)
        if chick:
            g.orb((s*.75*r,y-.58*r,z-.296*r),(4,3.1,2.2),'FC9A5C',n=10,l=5)
    g = part('鸟喙','head')
    end = -51 if chick else -56 if not rooster else -53
    for lower in (False,True):
        h = z - (8 if lower else 4.9)
        g.tube([(0,y-r*.69,h),(0,y-r*.98,h),
                (0,end+(1 if lower else 0),z-6.85)],
               [6.7,7,.32], 'CA6427' if lower else 'FFA82F',n=12,steps=2,
               normal=(0,0,1),flat=.37 if lower else .59)
    if chick:
        for k in (-1,0,1):
            g.tube([(k*4,y,90),(k*5+1,y+4,96-abs(k)),(k*9+4,y+10,100-3*abs(k))],
                   [3.7,3,.18], 'F8B637',n=8,steps=3)
    else:
        g = part('鸡冠','head')
        for k in range(-1,2):
            length = (12 if rooster else 9) - abs(k)*2.2
            g.orb((0, y+k*7.6, z+r-1.1),(4.01,6.51,length),
                  ombre('AD1F2B','FA4C32',z+r-4,12),n=12,l=9)
        for s in (-1,1):
            g.orb((s*3.31,y-r*.91,z-12),(3.8,3.71,8.8 if rooster else 5.7),
                  CORAL,n=12,l=8,tilt=-.24*s)
    for s,suffix in t.SIDE:
        bird_leg(s,suffix)
        joint('wing'+suffix,(s*22,-9,50),(s*28,12,36),'body')
        g = part('羽翼'+suffix,'wing'+suffix)
        side = 26 if chick else 23
        g.orb((s*side,3,42),(7.6,21,15),ombre(shade,color,33,22),n=16,l=10)
        for k in range(4):
            g.tube([(s*(side+4),-10,45),(s*(side+6),2,34+k*4.5),
                    (s*(side+4),17,33+k*4.46),(s*(side-2),24+k*3,35+k*5.6)],
                   [3.6,5.22,4.26,.24], t.fade(shade,color,.18+k*.23),
                   n=8,steps=3,normal=(1,0,0),flat=.52)
        for k in range(3):
            g.tube([(s*(side+1),-10,48),(s*(side+7),-5+k*5,45+k*2),
                    (s*(side+8),3+k*6,39+k*4.6)],
                   [3.2,5.41,.18], t.fade(color,light,.17+k*.21),
                   n=8,steps=3,normal=(1,0,0),flat=.61)
    g = part('尾翎','tail')
    if rooster:
        for s,_ in t.SIDE:
            for i in range(4):
                drop = 9.6*i
                points = [(s*5,23,46),(s*8,39,72-drop*.7),(s*11,58-i*2,76-drop),
                          (s*12,72-i*3,63-drop),(s*10,78-i*4,43-drop*.81)]
                g.tube(points,[4,8,8.1,6.7,.22],('153240','285C58','213A4C','47746E')[i],
                       n=9,steps=4,normal=(1,0,0),flat=.72)
                g.tube([(x+5.5*s,y,h+1) for x,y,h in points],[.25,1.13,1.31,.81,.07],
                       '6FA388',n=6,steps=4)
    else:
        for k in range(-2,3):
            g.tube([(k*4,21,40),(k*6,34,48),(k*6,40,54),
                    (k*5,45 if chick else 57,(62 if chick else 72)-abs(k)*6)],
                   [5.2,7.51,7.21,.69], t.fade(light,color,abs(k)*.41),n=9,steps=3)


def save(kind):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version = 0
    t.mats = []
    t.materials()
    t.artist = NAMES[kind]
    t.scale = .01
    t.g = None
    t.groups = defaultdict(list)
    bones.clear()
    joint('root',(0,0,0),(0,0,10),None)
    if kind == 'ox':
        ox()
    else:
        bird(kind)
    t.part(None)
    pieces = [obj for group in t.groups.values() for obj in group]
    height = max(v.co.z for obj in pieces for v in obj.data.vertices)
    for obj in pieces:
        for v in obj.data.vertices:
            v.co /= height
    for a,b,_ in bones.values():
        a /= height
        b /= height
    rig = bpy.data.objects.new(kind,bpy.data.armatures.new(kind))
    bpy.context.collection.objects.link(rig)
    _add_bones(rig,bones)
    for name, objects in t.groups.items():
        for obj in objects:
            _skin(obj,name,obj.matrix_world,bones,None)
            obj.parent = rig
            obj.modifiers.new('Qingxi skin','ARMATURE').object = rig
    bpy.context.view_layer.update()
    bpy.ops.object.select_all(action='DESELECT')
    for area in bpy.context.screen.areas:
        if area.type == 'VIEW_3D':
            space = area.spaces.active
            space.clip_start = .001
            space.overlay.show_overlays = False
            space.shading.type = 'SOLID'
            space.shading.color_type = 'VERTEX'
            space.shading.light = 'STUDIO'
            space.shading.show_cavity = True
            space.shading.cavity_type = 'WORLD'
            space.region_3d.view_rotation = Euler((1.34,0,.87)).to_quaternion()
            space.region_3d.view_location = (0,0,.48)
            space.region_3d.view_distance = 1.8
            space.region_3d.view_perspective = 'ORTHO'
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'people'/(kind+'.blend')),compress=True)
    for obj in pieces:
        obj.select_set(True)
    bpy.context.view_layer.objects.active = pieces[0]
    bpy.ops.object.join()
    merged = bpy.context.object
    merged.name = 'Body'
    rig.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(HERE.parent/'models'/'people'/(kind+'.glb')),
        export_format='GLB',use_selection=True,export_skins=True,export_animations=False,
        export_vertex_color='MATERIAL',export_extras=True,export_materials='EXPORT')
    print('ANIMAL',kind,len(bones),'bones',len(merged.data.loop_triangles),'triangles',flush=True)


bones = {}
if __name__ == '__main__':
    (HERE/'people').mkdir(exist_ok=True)
    (HERE.parent/'models'/'people').mkdir(parents=True,exist_ok=True)
    for animal in NAMES:
        save(animal)
