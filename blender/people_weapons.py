"""Tangmen equipment. Build around the grip, then unpose into the hand frame."""
from mathutils import Matrix, Vector
import tangmen as t

IRON='45536B'
EDGE='C5DFE2'
SHAFT='703931'
RED='C3372C'

def build(code):
    role=code.split('_')[1]
    left=role!='smith'
    s=1 if left else -1
    t.part('兵器 · Arms','hand.L' if left else 'hand.R')
    g=t.g
    if role=='guard':
        pose=(-.12,0.,-1.54,0.)
        g.tube([(0,0,-101),(0,0,80)],2.03,SHAFT,n=12)
        for a,b,r,c in [(-101,-97,2.81,t.gold),(-13,-9,2.33,t.gold),(9,13,2.33,t.gold),
                        (66,77,3.6,IRON),(67,69,3.97,t.gold),(74,79,4.1,t.gold)]:
            g.tube([(0,0,a),(0,0,b)],r,c,t.BRASS,12)
        g.lathe([(61,7,7,0,0),(75,3.6,3.6,0,0)],RED,n=28,pleat=.13,waves=8)
        g.lathe([(78,3,2,0,0),(86,7.8,3,0,0),(114,.1,.12,0,0)],EDGE,t.BRASS,n=4)
        g.tube([(0,-2,78),(0,-3,86),(0,-.4,111)],[1.44,2.15,.06],t.under,n=6)
        t.diamond(0,-4.05,85,3.1,5.3,t.gold,t.jade)
    elif role=='smith':
        pose=(-.88,0.,-1.22,0.)
        g.tube([(0,5,-11),(0,-9,36)],2.79,SHAFT,n=10)
        for d in [-6,9,12,25]:
            g.tube([(0,2-d*.31,d),(0,2-(d+2)*.31,d+2)],3.25,t.gold,t.BRASS,n=10)
        for a,b,r,c in [(-25,8,10,IRON),(-13,-6,10.68,t.gold),(-26,-22,10.42,EDGE), (7,10,9.,t.under)]:
            g.tube([(0,a,33),(0,b,33)],r,c,t.BRASS,n=8,normal=(0,0,1),flat=.89)
        for j in [-1,1]:
            g.orb((j*10,-9.5,33),(1.4,2.4,2.4),t.gold,t.BRASS,10,6)
    elif role=='bow':
        pose=(-.69,-.35,-.97,-.74)
        g.tube([(0,18,4),(0,9,5),(0,-30,5),(0,-45,5)],[4.7,4.4,3.3,2.2],SHAFT,n=8)
        g.tube([(0,0,-7),(0,0,5)],2.75,IRON,n=9)
        for side in (-1,1):
            g.tube([(0,-31,6),(side*16,-32,6),(side*32,-26,6),(side*42,-13,6)],
                   [4.3,3.14,2.5,1.32],t.navy,n=9,steps=3)
            g.tube([(0,-33,6),(side*16,-34,6),(side*32,-28,6),(side*42,-13,6)],
                   .83,t.gold,t.BRASS,6,steps=3)
            g.tube([(side*42,-13,6),(0,9,8)],.38,t.ivory,n=6)
            g.orb((side*42,-13,6),(2.07,1.7,1.97),t.jade,t.ENAMEL,10,7)
        g.tube([(0,10,10),(0,-47,10)],.79,t.ivory,n=7)
        g.tube([(0,-44,10),(0,-55,10)],[3.5,.02],EDGE,t.BRASS,n=4)
        for y in [9,-5,-30]:
            g.tube([(0,y+1,5),(0,y-1,5)],4.95,t.gold,t.BRASS,8)
    else:
        raise ValueError(f'Unsupported disciple weapon: {code}')
    px,az,ex,ez=pose
    spin=Matrix.Rotation(az,3,'Z') @ Matrix.Rotation(px,3,'X')
    spin=spin @ Matrix.Rotation(ez,3,'Z') @ Matrix.Rotation(ex,3,'X')
    inverse=spin.transposed()
    palm=Vector((t.limb_coords(s)[2][0],-9.6,67.1))*t.scale
    g.verts=[tuple(palm+inverse@Vector(v)) for v in g.verts]
    t.part(None)
