"""唐门 · 落霞岭. Run 'blender -b -t 4 --python blender/tang_school.py'.

Uses the existing Luoxia kit's pigment, masonry and roof helpers. Geometry is
authored in school-local Godot coordinates, in metres. The exported component
origins include the pivot for the roll-call tablet, practice bag and buckets.
"""
from pathlib import Path
from math import sin, cos, tau, pi
from random import Random
import sys
import bpy

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import luoxia as kit
from luoxia import (p, up, beam, box, face, turned, bracket, balustrade, lantern,
                    hip_roof, roof, facade, finish, ink, timber, red, vermilion,
                    teal, gold, brass, glow, tile, slate, lip, stone, grey, pale)

rng = Random(334)
jade, dark, sand, silk = '4c9991', '1a3842', 'b99569', 'f1e3bf'
copper, plume, maple, spruce = '9f703d', 'a24327', 'bc3d20', '327159'


def complete(name, x=0., z=0., y=0., facing=0.):
    finish(name,x,z)
    ob = bpy.data.objects[name]
    ob.location.z = y
    ob.rotation_euler.z = facing


def disc(x, y, z, radius, color, inner=0., start=0., end=tau, steps=64):
    """Level circular inlay or segment on a stone or timber surface."""
    def point(t, r):
        return p(x+sin(t)*r, y, z+cos(t)*r)
    for j in range(steps):
        a = start+(end-start)*j/steps
        b = start+(end-start)*(j+1)/steps
        verts = [point(a,radius), point(b,radius),point(b,inner)]
        if inner: verts.append(point(a,inner))
        face(verts,color)


def slab(x,z,w,d,y,c,edge):
    # Worn slab with a bevel turned towards the sun.
    shape = [p(x+w*s*.5,y-.008,z+d*t*.5) for s,t in ((-1,1),(1,1),(1,-1),(-1,-1))]
    inset = [p(x+(w-.028)*s*.5,y,z+(d-.028)*t*.5) for s,t in ((-1,1),(1,1),(1,-1),(-1,-1))]
    kit.join(shape,inset,edge)
    face(inset,c)


def stone_yard():
    box(0,-.373,0,24,.74,18,'686664')
    for z in range(-11,12):
        size = .736
        centers = [0] + [n*1.322*s for n in range(1,8) for s in (-1,1)]
        for xx in centers:
            x = xx+(.661 if z%2 else 0)
            if abs(x)>8.2 or z<-8 or (z>9 and abs(x)>3.): continue
            c = rng.choice(('c3b69d','c7bda5','beb49d','c4b9a2','c0b299','b1ad9e'))
            slab(x,z*size,1.313,.726,.012,c,'8e897f')
    # Shallow stone dais. The ring is flush, allowing clips to play anywhere.
    for y,rad,c,r in [(.013,3.18,'6f7771',3.08),(.014,3.06,'b6894f',3.017),
                      (.014,2.99,'647172',2.84),(.014,2.815,'756e61',2.79),
                      (.014,.9,'746e62',.847),(.015,.812,'94846a',.779)]:
        disc(0, y, .05, rad,c,r)
    for j in range(12):
        a=tau*j/12
        for r in (2.685,2.732):
            disc(0,.015,.05,r,'887353',r-.021,a-.13,a+.13,6)
        t=p(sin(a),0,cos(a))
        v=up.cross(t)
        for r,height,width in [(2.92,.064,.108),(2.53,.142,.08),(.988,.081,.046)]:
            pt=p(0,.016,.05)+t*r
            face([pt-t*height,pt+v*width,pt+t*height,pt-v*width],gold if r>2.9 else '8b714e')
    for j in range(6):
        t=p(sin(j*tau/6),0,cos(j*tau/6))
        v=up.cross(t)
        center = p(0,.016,.05)
        for s in (-1,1):
            face([center+t*.1,center+t*.36+v*.122*s,center+t*.727], 'ae8852' if s<0 else '908069')
    # Bands of ochre, gold and slate mark the outer margins of the practice court.
    for s in (-1,1):
        for k in range(13):
            slab(-6.9+k*1.15,5.44*s,1.14,.48,.017,'887d6f','61594f')
        for k in range(9):
            slab(7.18*s,4.6-k*1.15,.48,1.14,.017,'887d6f','61594f')
        for shift, w, c in [(-.1,.024,'cab488'),(.108,.05,'525759')]:
            box((7.18+shift)*s,.018,0,w,.003,10.36,c)
            box(0,.018,(5.44+shift)*s,14.36,.003,w,c)
    # Loose maple leaves concentrated towards the edges of the yard.
    for i in range(400):
        x = rng.uniform(-7.6,7.6)
        z = rng.uniform(-5.7,6.97)
        if (x*x+z*z < 23 and rng.random()<.9) or (z>5.2 and abs(x)>5.8): continue
        a=rng.random()*tau
        r=rng.uniform(.032,.088)
        v=p(sin(a)*r,0,cos(a)*r)
        at=p(x,.024,z)
        w=up.cross(v)
        tip = at+v*1.26+up*r*.102
        color =rng.choice(('dc481b','bc2518','e77d28','df892e','993120'))
        for j in (-1,1):
            face([at-v*.69,at+w*.53*j-v*.11,at+w*.73*j+v*.56,at+v*.44],color)
            face([at,at+w*.26*j+v*.12,tip],color)
    complete('TrainingCourt')


def wooden_plinth(w,d,h,deck=True):
    for y,height,width,depth,c in [(-.05,.36,w+.18,d+.22,grey),(.112,.09,w+.22,d+.27,stone),
                (.208,.122,w+.11,d+.15,timber), (h-.044,.09,w+.21,d+.28,brass)]:
        box(0,y,0,width,height,depth,c)
    if deck:
        for i in range(12):
            box(0,h+.017,((i+.5)/12-.5)*d,w,.052,d/12-.014,rng.choice((timber,'944f34','935333')))
    else:
        box(0,h+.021,0,w,.042,d,sand)


def column(x,z,y,bottom=0,r=.172):
    base = p(x,bottom,z)
    turned(base,[(-.037,r*1.51,grey),(.09,r*1.71,grey),(.139,r*1.68,pale),(.275,r*1.35,stone),
                 (.319,r*1.22,brass),(.393,r*1.13,ink),(.435,r*1.12,gold),(.82,r,red),
                 (y-.8,r,vermilion),(y-.74,r*1.036,brass),(y-.58,r*1.146,timber),
                 (y-.53,r*1.147,gold),(y-.22,r*1.1,red),(y-.11,r*1.26,teal),
                 (y-.03,r*1.3,brass),(y,r*1.21,red)],10)
    bracket(base+up*(y-.29),p(0,0,1))
    bracket(base+up*(y-.29),p(0,0,-1))


def ceiling(y,w,d):
    box(0,y-.11,0,w,.23,d,ink)
    for sign in (-1,1):
        for h,r,c in ((.39,.081,teal),(.31,.033,gold),(.205,.07,red)):
            box(0,y-h,d*.5*sign,w+.16,r*1.82,.14,c)


def crest(x,y,z,span):
    beam(p(x-span,y,z),p(x+span,y,z),.125,slate,8)
    beam(p(x-span,y+.128,z),p(x+span,y+.128,z),.047,brass,7)
    for s in (-1,1):
        a=p(x+(span-.21)*s,y,z)
        b=a+p(s*.285,.214,0)
        c=b+p(s*.11,.277,0)
        beam(a,b,.173,slate,8,.137)
        beam(b,c,.138,lip,8,.092)
        beam(c,c+p(-s*.112,.175,0),.095,gold,7,.014)
        beam(b,b+p(-s*.31,.111,0),.078,brass,7,.025)


def plaque(x,y,z,width,height):
    box(x,y,z,width+.09,height+.08,.157,ink)
    box(x,y,z+.088,width,height,.03,gold)
    box(x,y,z+.111,width-.053,height-.058,.028,dark)
    box(x,y,z+.133,width-.142,height-.142,.018,brass)
    box(x,y,z+.147,width-.182,height-.18,.022,'2a2828')
    for s in (-1,1):
        for j in (-1,1):
            a=p(x+s*(width/2-.134),y+j*(height/2-.128),z+.165)
            beam(a,a-up*j*.104,.012,gold,4)
            beam(a,a-p(s*.128,0,0),.012,gold,4)


def crossed_brace(x,y,z,sign):
    a=p(x,y,z)
    for i,c in enumerate((timber,brass)):
        beam(a+p(0,-.57-.16*i,0),a+p(sign*(.85+.27*i),0,0),.089-.058*i,c,4)
    beam(a+p(sign*.306,0,0),a+p(sign*.306,-.402,0),.039,teal,5)


def hall():
    wooden_plinth(15.77,3.38,.341)
    for k in range(3):
        box(0,.058+.13*k,2.06-.22*k,3.42,.115,.48,(stone,pale,stone)[k])
    facade(p(-6.9,.382,.34),p(6.9,.382,.34),3.39,9,True)
    box(0,2.014,-.716,13.77,3.34,2.084,red)
    for s in (-1,1):
        for x in (1.864,4.615,7.208):
            column(x*s,1.513,3.4,.382,.176)
            crossed_brace(x*s,3.449,1.486,-s)
        for x in (2.59,5.93):
            lantern(p(x*s,3.532,1.768),.968)
        balustrade(p(s*1.874,.38,1.523),p(s*7.208,.38,1.523),15)
        for x in (3.65,5.014):
            box(s*x,.725,1.267,.997,.105,.32,timber)
        # Woven narrow blue banners at the far ends.
        for j in range(7):
            k0=j/7
            k1=(j+1)/7
            def flag(u,v):
                return p((6.316+.614*u)*s,3.29-1.795*v-.209*v*(1-abs(u-.5)*2),
                         1.73+sin(u*5.8+.3)*.06*v)
            for v0,v1,c in ((0,.115,brass),(.115,.89,dark),(.89,.945,gold),(.945,1.,teal)):
                face([flag(k0,v0),flag(k1,v0),flag(k1,v1),flag(k0,v1)],c)
    ceiling(3.976,15.44,3.45)
    plaque(0,3.046,1.804,4.39,.724)
    # Gold-edged diamond friezes along the eave.
    for s in (-1,1):
        for j in range(9):
            x=s*(2.38+.567*j)
            anchor=p(x,3.59,1.885)
            a=p(.21,0,0)
            face([anchor-up*.08,anchor+a,anchor+up*.08,anchor-a],gold)
    complete('AncestralHall',0,-7.55)
    hip_roof(3.95,8.67,2.58,6.83,.124,1.8,.724)
    crest(0,5.81,0,6.92)
    turned(p(0,5.824,0),[(0,.196,slate),(.119,.122,gold),(.207,.156,brass),(.427,.015,gold)])
    for s in (-1,1):
        for k in (-1,1):
            for i in range(3):
                t=.19+.128*i
                at=p((8.67-(8.67-6.83)*t)*s,3.955+1.80*t**1.72+.724*(1-t)**2,(2.58-2.456*t)*k)
                turned(at,[(0,.103,slate),(.118,.092,lip),(.158,.074,brass),(.271,.025,lip)],6)
    complete('AncestralRoof',0,-7.55)


def side_lodge(west):
    x=-9.86 if west else 9.86
    facing=pi/2 if west else -pi/2
    name='Kitchen' if west else 'Infirmary'
    wooden_plinth(10.76,3.668,.25)
    for s in (-1,1):
        for i in range(2):
            box(s*2.61,.06+.12*i,2.132-.21*i,2.117,.135,.33,(stone,pale)[i])
    box(0,1.637,-1.023,10.36,2.706,1.518,'e5cfaa')
    facade(p(-5.2,.304,-.23),p(5.2,.304,-.23),2.764,7,True)
    for xx in (-5.1,-2.894,0,2.894,5.1):
        column(xx,1.602,2.863,.258,.123)
        if abs(xx)>1:
            crossed_brace(xx,2.93,1.563,1 if xx<0 else -1)
    for s in (-1,1):
        lantern(p(s*3.871,2.946,1.892),.796)
        balustrade(p(s*3.77,.294,1.62),p(s*5.109,.294,1.62),3)
    ceiling(3.089,10.999,3.547)
    plaque(0,2.598,1.874,1.651,.65)
    if west:
        # Stove, ash door and lidded iron pot; split firewood underneath.
        box(-1.589,.685,.671,1.976,.785,.928,grey)
        box(-1.589,1.102,.671,2.04,.108,1.044,stone)
        box(-1.672,.586,1.152,.631,.42,.06,ink)
        for j in range(7):
            beam(p(-1.98+.099*j,.371,1.197),p(-1.98+.099*j,.813,1.197),.016,timber,5)
        for xx in (-2.085,-1.097):
            turned(p(xx,1.167,.689),[(0,.23,dark),(.1,.366,slate),(.15,.389,tile),(.188,.41,slate),
                    (.201,.393,timber),(.239,.385,sand),(.284,.129,brass),(.367,.056,timber)],10)
        for i in range(10):
            h=.355+(i//5)*.142
            beam(p(1.22+(i%5)*.164,h,.254),p(1.22+(i%5)*.164,h,1.346+.065*sin(i)),
                 .082,'8b5a37',7)
        table(3.83,.86)
        bowl(p(3.682,1.1,.778))
        bowl(p(4.214,1.1,.987))
    else:
        # Two wood-frame daybeds with cotton bolsters, folded teal quilts.
        for s in (-1,1):
            xx=s*2.019
            box(xx,.668,.847,2.218,.186,.96,timber)
            for i in (-1,1):
                for k in (-1,1):
                    box(xx+i*.982,.49,.843+.412*k,.116,.4,.124,ink)
            box(xx,.8,.845,2.13,.132,.92,pale)
            beam(p(xx-s*.803,.946,.546),p(xx-s*.803,.946,1.101),.122,silk,8)
            box(xx+s*.518,.921,.822,.849,.117,.901,teal)
            box(xx+s*.542,.993,.821,.831,.032,.891,jade)
            for j in (-1,1):
                box(xx+s*.542+(.36*j),1.016,.821,.033,.016,.884,gold)
        table(4.242,.884)
        for j in range(3):
            jar(p(3.947+.317*j,1.094,.77),.41)
    complete(name,x,.41,0,facing)
    hip_roof(3.213,5.911,2.458,4.193,.122,1.251,.57)
    crest(0,4.51,0,4.21)
    if west:
        box(-3.57,4.522,-.577,.554,1.287,.519,grey)
        box(-3.57,5.158,-.577,.671,.129,.621,pale)
        box(-3.57,5.223,-.577,.516,.038,.449,ink)
    complete(name+'Roof',x,.41,0,facing)


def table(x,z):
    box(x,1.033,z,1.31,.112,.694,timber)
    for s in (-1,1):
        for t in (-1,1):
            box(x+s*.505,.645,z+t*.234,.108,.71,.089,red)


def bowl(at):
    turned(at,[(0,.074,dark),(.032,.096,teal),(.118,.151,silk),(.131,.152,jade),(.127,.134,sand)],9)


def jar(at,scale=1.):
    turned(at,[(y*scale,r*scale,c) for y,r,c in [(0,.212,ink),(.092,.256,timber),(.42,.331,plume),
            (.629,.311,'924926'),(.701,.188,timber),(.751,.22,brass),(.812,.219,red),(.86,.042,vermilion)]],11)


def gate():
    for s in (-1,1):
        column(s*2.371,0,3.584,0,.22)
        column(s*3.476,0,3.384,0,.144)
        crossed_brace(s*2.374,3.022,0,-s)
        for j in range(4):
            box(s*2.931,.541+.641*j,0,1.069,.062,.244,brass if j==3 else red)
        for j in range(3):
            box(s*(2.634+.282*j),1.502,0,.067,1.945,.17,teal)
        for j in range(3):
            for a in (-1,1):
                top=p(s*2.931,1.138+.641*j,.137*a)
                left=p(s*2.55,.866+.641*j,.137*a)
                bottom=p(s*2.931,.579+.641*j,.137*a)
                right=p(s*3.331,.866+.641*j,.137*a)
                for start,end in [(left,top),(top,right),(right,bottom),(bottom,left)]:
                    beam(start,end,.03,gold,5)
        lantern(p(s*1.725,3.144,.382),.811)
    for y,w,h,c in [(2.942,7.606,.152,ink),(3.04,7.788,.052,brass),
                    (3.16,7.858,.178,teal),(3.284,7.96,.061,gold),(3.414,7.824,.179,red)]:
        box(0,y,0,w,h,.471,c)
    plaque(0,2.99,1.061,2.484,.92)
    for s in (-1,1):
        box(.908*s,3.312,.566,.11,.172,1.064,red)
    for i in range(19):
        box(.388*(i-9),3.499,0,.103,.124,2.03,timber)
    hip_roof(3.704,4.449,1.356,3.038,.084,.979,.551)
    crest(0,4.716,0,3.136)
    complete('MountainGate',0,8.5)


def front_wall():
    for s in (-1,1):
        for y,w,h,d,c in [(.127,8.402,.556,.496,grey),(.399,8.42,.104,.554,pale),
                         (1.202,8.402,1.562,.39,'dbbf96'),(1.999,8.415,.123,.465,timber)]:
            box(s*7.76,y,0,w,h,d,c)
        for j in range(4):
            xx=s*(4.533+j*2.073)
            box(xx,1.231,0,1.515,.975,.422,'7e5940')
            box(xx,1.231,0,1.388,.845,.439,'344d4d')
            for k in (-1,1):
                for t in range(6):
                    box(xx+(t-2.5)*.225,1.228,k*.232,.036,.848,.038,'ba9558')
                for a in (-1,1):
                    box(xx,1.228+a*.289,k*.242,1.434,.033,.041,'be9955')
        for x in (3.659,7.616,11.873):
            column(s*x,0,2.213,0,.112)
        for k in (-1,1):
            for j in range(32):
                xx=s*(3.525+.267*j)
                a,b,c,d=[p(xx+s*u,2.048+.316*t*t,k*.52*(1-t)) for u,t in ((0,0),(.267,0),(.267,1),(0,1))]
                face([a,b,c,d] if s*k>0 else [d,c,b,a],slate if j%2==1 else tile)
                beam(a,d,.045,lip,6)
            beam(p(s*3.59,2.056,k*.52),p(s*12.04,2.056,k*.52),.063,tile,6)
        beam(p(s*3.59,2.35,0),p(s*12.04,2.35,0),.089,slate,8)
        complete('EastWall' if s>0 else 'WestWall',0,8.5)
def rollcall():
    # Pivot is at the board centre; the old bounty is pinned to its reverse.
    for s in (-1,1):
        box(s*1.047,1.161,0,.129,2.322,.159,timber)
        box(s*1.047,.074,0,.438,.148,.639,grey)
        beam(p(s*.982,1.337,0),p(s*1.159,1.337,0),.075,brass,8)
    box(0,2.224,0,2.44,.122,.217,timber)
    box(0,2.31,0,2.534,.074,.388,brass)
    box(0,2.373,0,2.643,.107,.653,slate)
    box(0,.604,.099,2.298,.104,.377,timber)
    beam(p(-.827,.687,.141),p(-.382,.687,.179),.03,ink,7)
    beam(p(-.384,.687,.179),p(-.336,.687,.182),.031,grey,6,.005)
    complete('RegisterFrame',3.4,6.3,0,pi)
    box(0,0,0,1.963,1.162,.118,'634433')
    for i in range(6):
        box(0,.47-i*.188,.059,1.926,.183,.036,rng.choice(('bd9358','d4a869','c7985d')))
    for s in (-1,1):
        box(s*.938,0,.095,.088,1.111,.072,brass)
        box(0,s*.543,.095,1.951,.068,.072,timber)
        beam(p(s*.959,0,.002),p(s*1.066,0,.002),.086,brass,8)
    box(0,.129,.085,1.724,.022,.012,timber)
    # Cast coins on the reverse, joined by two lengths of red cord.
    for x,y in [(-.373,.092),(-.168,-.166),(.154,.048),(.403,-.135)]:
        a=p(x,y,-.046)
        b=p(x,y,-.122)
        beam(a,b,.171,copper,14)
        beam(b,b+p(0,0,-.018),.133,gold,14)
        box(x,y,-.147,.099,.099,.044,ink)
        beam(p(0,.398,-.082),p(x,y,-.186),.017,vermilion,6)
    beam(p(0,.396,-.084),p(0,.396,-.152),.057,slate,7)
    complete('RegisterBoard',3.4,6.3,1.337,pi)


def water():
    for sign in (-1,1):
        tag='R' if sign>0 else 'L'
        turned(up*.01,[(.01,.202,timber),(.064,.22,brass),(.434,.265,sand),
                       (.478,.268,brass),(.484,.237,timber),(.065,.19,'6e4632')],12)
        for i in range(12):
            v=p(sin((i+.5)*tau/12),0,cos((i+.5)*tau/12))
            beam(v*.216+up*.08,v*.27+up*.487,.009,timber,4)
        for h,r in [(.12,.231),(.373,.26)]:
            turned(up*h,[(0,r,ink),(.028,r+.003,dark)],12)
        for s in (-1,1):
            box(.249*s,.463,0,.042,.286,.07,timber)
            beam(p(s*.23,.543,0),p(s*.302,.543,0),.024,gold,6)
            beam(p(.25*s,.544,0),p(.142*s,.72,0),.017,slate,5)
        beam(p(-.16,.712,0),p(.16,.712,0),.028,timber,7)
        complete('Bucket'+tag,1.1*sign,3.2)
        disc(0,0,0,.231,'579baf',steps=16)
        disc(.032,.002,.006,.129,'aad8d5',.113,.18,2.42,8)
        complete('Water'+tag,1.1*sign,3.2,.432)


def training():
    for i in (-1,1):
        beam(p(-.245,.1,.591*i),p(.104,.1,.591*i),.157,timber,4)
        beam(p(-.052,.105,.645*i),p(-.052,1.07,.0),.05,'84634a',6)
    beam(p(-.689,.096,0),p(.129,.096,0),.089,timber,5)
    beam(p(-.5,.062,0),p(-.5,2.71,0),.086,timber,8)
    beam(p(-.5,2.28,0),p(.028,2.66,0),.054,brass,5)
    beam(p(-.592,2.675,0),p(.228,2.675,0),.097,timber,6)
    complete('BagSupport',-4,0)
    for i in range(4):
        v=p(sin(i*tau/4),0,cos(i*tau/4))
        beam(up*-.022,v*.216+up*-.499,.021,sand,5)
    turned(up*-2.22,[(.019,.191,timber),(.084,.321,sand),(.152,.317,timber),(.192,.346,brass),
                     (.247,.338,'c88a54'),(1.371,.353,'bf8050'),(1.419,.343,red),
                     (1.494,.343,plume),(1.531,.317,timber),(1.734,.212,sand)],12)
    # Chalk circle on both the south face and the approach from the east.
    for n in (p(1,0,0),p(0,0,1)):
        a=up.cross(n)
        for i in range(15):
            def pt(k):
                t=k*tau/16
                return up*(-1.037+.167*sin(t))+a*(.167*cos(t))+n*(.351-.037*cos(t)**2)
            beam(pt(i),pt(i+1),.019,silk,5)
    complete('PracticeBag',-4,0,2.626)


def rack():
    for s in (-1,1):
        box(s*1.157,.074,0,.132,.143,.557,timber)
        box(s*1.157,.793,0,.113,1.594,.124,red)
        beam(p(1.159*s,1.611,0),p(1.159*s,1.779,0),.119,brass,7,.039)
    for y in (.188,1.197,1.38):
        box(0,y,0,2.575,.102,.115,timber)
        box(0,y+.048,.062,2.591,.022,.023,brass)
    for i in range(8):
        x=.269*(i-3.5)
        h=1.961+sin(i*1.828)*.152
        beam(p(x,.03,.302),p(x,h,.111),.038,sand if i%2 else timber,7)
        beam(p(x,h-.443,.151),p(x,h-.241,.13),.041,vermilion,7)
        beam(p(x,h-.081,.133),p(x,h,.113),.043,gold,7)
    complete('StaffRack',-4.015,6.473,0,pi)


def little_assets():
    # Reed hampers, drying herbs and terracotta storage jars.
    for i,(x,z) in enumerate([(-6.83,-4.97),(-6.12,-5.11),(6.95,-4.973),(6.57,-4.364)]):
        jar(p(x,0,z),.85+.15*(i%2))
    for i,xx in enumerate([5.94,6.78]):
        at=p(xx,0,4.966)
        turned(at,[(.03,.248,timber),(.465,.314,sand),(.499,.336,brass),(.538,.342,sand)],10)
        for j in range(14):
            v=p(sin(j*tau/14),0,cos(j*tau/14))
            beam(at+v*.24+up*.027,at+v*.337+up*.543,.012,timber,5)
        for j in range(22):
            v=p(sin(j*tau/22),0,cos(j*tau/22))
            a=up.cross(v)
            top=at+up*rng.uniform(.643,.957)+v*rng.uniform(.087,.375)
            face([at+up*.44,top*.83+(at+up*.5)*.17-a*.067,top,
                  top*.83+(at+up*.5)*.17+a*.067],rng.choice(('778440','899c5e',spruce,'989148')))
    for s in (-1,1):
        # Red standards, woven ends and gilt spear-shaped finials.
        x=s*5.5
        at=p(x,0,7.24)
        turned(at,[(0,.379,grey),(.294,.346,stone),(.373,.188,pale),(.469,.114,brass),
                   (3.255,.053,timber),(3.375,.118,gold),(3.703,.011,brass)],8)
        beam(at+p(-.628,3.07,0),at+p(.628,3.07,0),.049,timber,6)
        def cloth(u,t):
            delta=.103*sin(t*3.65+u*5.4)*t
            return at+p((u-.5)*1.011+s*.194*t*t,3.065-t*1.86-abs(.5-u)*.49*t,
                        .169*t+delta)
        bands = [0,.019,.052,.476,.654,.885,.967,1]
        for i in range(14):
            for j in range(len(bands)-1):
                u=(i/14,(i+1)/14)
                face([cloth(u[0],bands[j]),cloth(u[1],bands[j]),cloth(u[1],bands[j+1]),cloth(u[0],bands[j+1])],
                     brass if i in (0,13) or j in (1,5) else red if i in (1,12) else plume)
    complete('CornerStores')


def build():
    stone_yard()
    hall()
    side_lodge(True)
    side_lodge(False)
    gate()
    front_wall()
    rollcall()
    water()
    training()
    rack()
    little_assets()
    bpy.context.view_layer.update()
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.color_type='VERTEX'
            space.overlay.show_overlays=False
            space.shading.show_cavity=True
            space.region_3d.view_location=p(0,1.5,0)
            space.region_3d.view_rotation=p(.181,-.79,-1).to_track_quat('-Z','Y')
            space.region_3d.view_distance=23
            space.region_3d.view_perspective='ORTHO'
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'tang_school.blend'),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(HERE.parent/'models'/'tang_school.glb'),
                              export_format='GLB',export_apply=True,export_animations=False,
                              export_vertex_color='MATERIAL')


if __name__=='__main__':
    build()
