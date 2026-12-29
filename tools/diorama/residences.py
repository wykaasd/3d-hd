"""Bake independently lit playable cutaways and the street directory."""
import sys,json
from pathlib import Path
from math import sin,cos,pi,tau
from random import Random
import numpy as np
from PIL import Image
from craft import Model,DEST
import bake_surface as light, north_rooms, south_rooms, roomstyles, stockroom
from brushwork import screen,Brush,sprig,lotus,landscape
from eastbank import ink_sign
TINTS={
 'inn':('5c332b','a86238','ffc568','275251','efce91'),
 'home':('472d36','905649','eb9d5c','7b3032','f1d6b4'),
 'workshop':('382833','83543d','c8823d','324d62','e0c69f'),
 'garden':('1a383b','83614b','f5cf81','527453','d5e8c5'),
 'shop':('522a2a','864331','ffbd55','9b4a31','ead394'),
 'shrine':('362034','703339','e9bf60','204850','ae7356'),
 'study':('272d39','674238','eeae64','305671','e4d6b4'),
 'kitchen':('452633','8f4a33','efb154','89392b','deb67d'),
 'hall':('263139','6f493a','e2b16e','395150','ccac7e'),
 'stage':('4e2133','963329','ffc450','7a2043','c08064'),
 'dock':('213136','643c2e','e8a252','354b61','abc5b0'),
 'kiln':('382934','734035','e7954d','423335','99755f')}
PEOPLE=[77,50,59,61,62,82,63,84,86,54,79,58,80,65,66,78,81,83,88,90,67,69,74,71,85,60,76]
ROOMS=north_rooms.ROOMS+south_rooms.ROOMS
for r,h in zip(south_rooms.ROOMS,PEOPLE):r['actor']=h
def directory():
    walk=np.asarray(Image.open(DEST.parents[1]/'pixel/town_walk.png').convert('L'))
    from scipy.ndimage import distance_transform_edt
    dist=distance_transform_edt(walk>140)
    for j,r in enumerate(ROOMS):
        x,z=r['door']
        if dist[z,x]<4:
            score,u,v=min(((i-x)**2+(k-z)**2,i,k)for k in range(z-33,z+34)for i in range(x-33,x+34) if dist[k,i]>=5.)
            print('approach',r['name'],x,z,'->',u,v)
            r['door']=[u,v]
        assert len(r['id'])<14 and r['theme'] in TINTS and walk[r['door'][1],r['door'][0]]>140
        assert all((r['door'][0]-p['door'][0])**2+(r['door'][1]-p['door'][1])**2>48**2 for p in ROOMS[:j])
    dest=DEST.parents[1]/'river/houses.json'
    dest.write_text(json.dumps(ROOMS,indent=1,ensure_ascii=False),encoding='utf8')

def shell(m,j,r):
    rng=Random(909+j)
    B,L,C,E=m.box,m.beam,m.tube,m.ell
    style=r['theme']
    dark,wood,gold,accent,wall=TINTS[style]
    if j%4==0:accent=['295065','763042','2d5a50'][j%3]
    hard=style in ('hall','shrine','kiln','kitchen','dock')
    m.group('foundation')
    B(0,-16,0,345,28,248,'221b26','slate')
    B(0,-4,-1,334,6,237,dark,'wood')
    B(0,-19,0,1500,.6,1260,'111825','solid')
    for k in range(16):
        z=-105+14*k
        nodes=[-162]+[-115+43*a+9*(k%3) for a in range(6)]+[162]
        for a,b in zip(nodes,nodes[1:]):
            c=rng.choice(['78685b','7c7166','8a776a','785a4c']) if hard else rng.choice(['784235','7c4631','995937','8e5639','ac6d42'])
            B((a+b)/2,-.8,z,b-a-.19,1.75,13.86,c,'slate' if hard else 'wood')
    m.group('frame')
    if j not in roomstyles.OPEN:B(0,50,-113,330,102,6,wall,'plaster')
    B(0,12,-109,330,24,4,wood,'wood')
    B(0,87,-108,330,17,6,accent,'brocade')
    for h in [3,24,78,97]:
        B(0,h,-104,334,3.3,6,dark,'wood')
        B(0,h+.94,-100.8,334,.72,.7,gold,'gold')
    for d in [-1,1]:
        B(162*d,43,0,6,87,224,wall,'plaster')
        B(d*158,12,0,4,24,227,wood,'wood')
        for y in (4,24,82):
            B(157*d,y,0,3.8,4,227,dark,'wood')
        B(159*d,88,0,8,5,229,accent,'brocade')
        B(d*155.5,86,0,1.7,1.5,229,gold,'gold')
        for k in range(4):
            x=157*d
            z=-107+k*70
            B(x,46,z,8,94,9,dark,'wood')
            B(x,5,z,9,10,11,'877666','stone')
            if k==3:continue
            if (j+k)%3==0:
                for a in range(5):B(d*157,53,z+10+a*12,5,52,11,wood,'wood')
            else:
                B(d*157,55,z+35,4,41,54,'f3c880' if d>0 else 'ffe2a3','paper')
                for y in (34,42,69,76):B(d*154,y,z+35,1.9,1.7,56,dark,'wood')
                for a in range(7):B(d*154,55,z+9+a*8.6,2,43,1.42,dark,'wood')
        B(98*d,0,110,131,8,6,dark,'wood')
        B(98*d,4,110,131,1.2,6,gold,'gold')
        B(32*d,3,110,3,8,6,wood,'wood')
    for x in (-155,-114,-45,45,114,155):
        C((x,0,-103),(x,104,-103),3.7,dark,9,None,'wood')
        for h,col,rad in [(5,wood,5),(77,gold,4.5),(94,wood,6),(100,accent,6)]:
            C((x,h,-103),(x,h+3,-103),rad,col,8,None,'gold' if col==gold else 'wood')
    for d in [-1,1]:
        u=d*79
        if j in roomstyles.OPEN:continue
        if (j+d)%4 or style in ['inn','garden']:
            B(u,51,-108,61,48,2,'ffe0a3' if d<0 else 'ffb675','paper')
            for y in [28,34,68,74]:B(u,y,-106,63,2,3,dark,'wood')
            for k in range(9):B(u-30+7.5*k,51,-106,1.6,47,2,dark,'wood')
            for k in range(4):
                for side in [-1,1]:L((u-30+k*15,51,-104),(u-22.5+k*15,51+side*14,-104),.98,wood,'wood')
                for side in [-1,1]:L((u-15+k*15,51,-104),(u-22.5+k*15,51+side*14,-104),.98,wood,'wood')
        else:
            screen(m,u,52,-107,48,38,j%3==0)
    # Scroll, circular moon window or carved floral panel.
    m.group('workmanship')
    if j in roomstyles.OPEN:pass
    elif j%3==0:
        C((0,52,-109),(0,52,-106),26,dark,36,None,'wood')
        C((0,52,-106),(0,52,-105),23,'f4cf8f',36,None,'paper')
        b=Brush(m,lambda u,v,e:(u,52+v,-104.91+e))
        sprig(b)
        for d in [-1,1]:B(23*d,51,-104,1.5,19,2,wood,'wood')
    elif j%3==1:
        screen(m,0,49,-107,58,39,j%2==1,True)
    else:
        B(0,49,-107,38,50,3,'ecce99','silk')
        for h in (24,74):B(0,h,-105,44,2.2,3,wood,'wood')
        b=Brush(m,lambda u,v,e:(u,v+49,-104.2+e))
        landscape(b,17,22,False,17+j)
    ink_sign(m,0,91,-98,81,16,r['name'],gold,dark)
    # Twin lamps, suspension knots, separately modelled ribs and tassels.
    for s in [-1,1]:
        x=s*(126 if j%2==0 else 106)
        z=-45 if s==1 else -68
        y=69 if j%3 else 75
        L((s*154,86,z),(x,87,z),3.2,wood,'wood')
        C((x,y,z),(x,89,z),.78,gold,6,None,'gold')
        col='fb8b33' if j%2 else 'ff5d25'
        E(x,y,z,9,12,9,col,12,7,'glow')
        for h in (-10,-8,8,10):C((x,y+h,z),(x,y+h+1,z),6.58 if abs(h)==8 else 5,dark,12,None,'wood')
        for k in range(8):
            u,v=cos(k*tau/8),sin(k*tau/8)
            for a in [-1,1]:L((x+9.3*u,y,z+9.3*v),(x+6*u,y+a*9,z+6*v),.49,'8b3c28','gold')
        C((x,y-11,z),(x,y-23,z),.91,'a3271b',6,2.2,'silk')
        m.light(x,y-6,z+7,'ffab51',135,1.39)
    m.light(-48,48,78,'ffe4b8',172,.57)
    if style not in ('dock','kiln','kitchen') and j%4 in [0,2] and j not in roomstyles.HEAVY:
        w=[112,133,146,106][j%4]
        B(0,.22,5,w,.23,130,accent,'silk')
        for d in [-1,1]:
            for a in (3,6):
                B(d*(w*.5-a),.44,5,1,.12,130-2*a,gold,'gold')
                B(0,.44,5+d*(65-a),w-2*a,.12,1,gold,'gold')
            for i in range(int(w/4)):B(2+i*4-w/2,.2,5+d*67,1,.2,5,'e5b96d','silk')
        for k in range(8+j%3*2):
            a=k*tau/(8+j%3*2)
            def at(q,r):return (r*cos(a+q),.56,5+r*sin(a+q))
            m.quad(at(0,8),at(.21,17),at(0,31),at(-.21,17),gold,'silk')
            m.quad(at(0,10),at(.14,17),at(0,27),at(-.14,17),dark,'silk')
    for k in range(3):
        B(0,-2-4*k,115+k*7,67+6*k,6,8,wood,'wood')
        B(0,1.2-4*k,118+k*7,67+6*k,1,1.5,gold,'gold')
    m.group('interior')

def bake(j):
    # Legacy invocations also need the current floor plan and window data.
    import manors
    manors.bake('ground',[j])

if __name__=='__main__':
    (DEST/'rooms').mkdir(exist_ok=True)
    directory()
    ids=range(len(ROOMS)) if len(sys.argv)<2 else map(int,sys.argv[1:])
    for j in ids:bake(j)
