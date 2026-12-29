"""Qinghe river ward. Called by town.py, and by waterward_map.py for the walk mask.
The upstream market, institute court, pass and lower wharfs share a continuous
pedestrian graph. Units and deck radii correspond to river/canal.gd.
"""
from math import pi, tau, sin, cos, sqrt, ceil
from random import Random
import orchard
from array import array
import numpy as np

rand = Random(871114)
pick, roll = rand.choice, rand.uniform
ROCK, SHALE, NIGHT, BONE = '828889', '495967', '283247', 'e1cba2'
IRON, WARM, TEAL, BLUE = '3f3138', 'b47b4b', '416e70', '274352'
ROPE, FIRE, MOSS, ROSE = 'cda869', 'ffaf46', '678457', 'd24a35'
WATER = -20

def height(x,z):
    clip=lambda n:min(1,max(0,n))
    v=24*min(clip((x-320)/72),clip((814-x)/72))*clip((593-z)/72)
    north=25*clip((x-830)/32)*clip((1020-x)/30)*(clip((292-z)/72)+clip((192-z)/72))
    return max(v,north)

def shift_group(key,y):
    for (group,kind),b in list(m.parts.items()):
        if group!=key:continue
        points=np.frombuffer(b.pts,np.float32).reshape(-1,3)
        points[:,1]+=y

def paved(x0,z0,x1,z1,h,hue,course=14,span=29):
    B((x0+x1)/2,h-1.68,(z0+z1)/2,x1-x0,2.25,z1-z0,t.tint(hue,-36),'stone')
    for j in range(ceil((z1-z0)/course)):
        z=z0+j*course
        d=min(course,z1-z)
        x=x0
        while x<x1:
            w=min(roll(.88,1.19)*(span if x!=x0 or j%2==0 else span*.54),x1-x)
            if w<.93:break
            c=t.tint(hue,roll(-13,9))
            y=h+roll(-.05,.06)
            k=roll(.22,min(1.6,w*.32))
            F([(x+.25,y,z+.27),(x+w-k,y,z+.27),(x+w-.28,y,z+k),(x+w-.28,y,z+d-.29),
               (x+k,y,z+d-.29),(x+.23,y,z+d-k)],c,'stone')
            Q((x+.5,y+.08,z+d-.72),(x+w-.38,y+.08,z+d-.72),(x+w-.38,y+.08,z+d-.25),(x+.48,y+.08,z+d-.25),t.tint(c,18),'stone')
            if rand.random()<.21:
                a=x+.75*w
                for k in range(4):
                    E(a-2*k,y+.12,z+.65*k,roll(1,3),.12,roll(.4,1.3),pick(['818059','767b56','94945e']),4,2,'grass')
            x+=w

def finial(x,y,z,stone=True):
    c='bdb5a0' if stone else '7f3b27'
    mat='stone' if stone else 'wood'
    B(x,y+9,z,4.15,18,4.15,c,mat)
    for dy,w,h,k in [(1,6,2,SHALE),(14,5,1.7,ROPE),(18,6,1.5,BONE),(19.4,4.5,1.5,c)]:
        B(x,y+dy,z,w,h,w,k,mat)
    E(x,y+22,z,2.55,3.3,2.55,BONE if stone else FIRE,6,3,mat)

def railing(a,b,stone=True,pitch=31):
    x,y,z=a
    X,Y,Z=b
    n=max(1,round(sqrt((X-x)**2+(Z-z)**2)/pitch))
    def point(i,h=0):
        u=i/n
        return x+(X-x)*u,y+(Y-y)*u+h,z+(Z-z)*u
    for i in range(n+1):
        finial(*point(i),stone)
        if i:
            for dy,w,hue in [(4,1.8,'756f67' if stone else IRON),(14,2.6,'cbbca4' if stone else 'a55336')]:
                L(point(i-1,dy),point(i,dy),w,hue,'stone' if stone else 'wood')
            for dx in (.23,.5,.77):
                L(point(i-dx,4),point(i-dx,14),1.4,'9d998b' if stone else IRON,'stone' if stone else 'wood')
            if not stone:
                L(point(i-.74,9),point(i-.5,13),1.4,ROPE,'wood')
                L(point(i-.5,13),point(i-.26,9),1.4,ROPE,'wood')
                L(point(i-.74,9),point(i-.5,5),1.4,ROPE,'wood')
                L(point(i-.5,5),point(i-.26,9),1.4,ROPE,'wood')

def rubble(x0,x1,z,base,top,w=26):
    B((x0+x1)/2,(top+base)/2,z-4,x1-x0,top-base,7.8,SHALE,'stone')
    n=max(1,round((top-base)/9))
    for j in range(n):
        h=(top-base)/n
        x=x0
        while x<x1-.6:
            size=min(w*roll(.65,1.27)*(.48 if x==x0 and j%2 else 1),x1-x)
            B(x+size*.5,base+(j+.5)*h,z-1.7,size-.45,h-.52,roll(3.7,5.1),t.tint('7d8784',roll(-20,12)),'stone')
            if rand.random()<.2:
                for k in range(5):
                    E(x+size*.5+k-3,base+(j+1)*h-1,z+1.1,roll(1.4,3),roll(.7,1.62),.7,pick([MOSS,'485441','7e8c57']),4,2,'grass')
            x+=size
    B((x0+x1)/2,top-.7,z-1,x1-x0+1.6,2.5,9,'c4bb9f','stone')

def risers():
    # The maple rooted beside the second flight follows the raised bed.
    shift_group('hide_Orchard_2',height(928,174))
    # A stone court on a 24-unit plinth, approached from either market.
    # The two stairs to the south follow the original gaps in the stalls.
    for name in ['WenxianPagoda','TwelveHours','ScaleOfBreaths','RitualStandards','hide_LowerCourt','hide_CourtTree0','hide_CourtTree1','CourtMotes']:
        shift_group(name,24)
    for name in ['PassOfQinghe','WatchHouse_0','WatchHouse_1']:shift_group(name,50)
    for (group,kind),b in list(m.parts.items()):
        if group=='GateStreet':
            pts=np.frombuffer(b.pts,np.float32).reshape(-1,3)
            for p in pts:p[1]+=height(928,round(float(p[2])/40)*40)
    for light in m.lights:
        if 375<light[0]<750 and light[2]<540:light[1]+=24
        elif light[2]<230 and 800<light[0]<1030:light[1]+=height(928,light[2])
    G('land_podium')
    B(567,10.9,325,350,23.4,392,'71747b','stone')
    paved(392,245,742,521,24,'adab9e',16,32)
    for side in [-1,1]:
        for i in range(10):
            x=567+side*(175+7.2*(i+.5))
            h=(10-i)*2.4
            B(x,h*.5-.03,346,7.23,h,354,'999384','stone')
            for j in range(4):
                B(x,h+.11,180.5+j*23,7.08,.38,22.8,'ae9e87','stone')
                B(x+side*3.32,h+.34,180.5+j*23,.7,.31,22.8,'dbcdae','stone')
            for j in range(12):
                z=261+(j+.5)*262/12
                B(x+side*.13,h+.12,z,7.07,.33,21.4,t.tint('cbb897',roll(-9,9)),'stone')
                B(x+side*3.32,h+.34,z,.67,.31,21.3,'ebdcbb','stone')
            for z in [312,485]:
                B(x,h+.83,z,7.34,1.84,8.3,'988b72','stone')
                B(x,h+2,z,7.08,.74,3.74,'d9b15f','gold')
        G('hide_jadeSteps'+str(side))
        for z in [310,488]:
            railing((567+side*175,24,z),(567+side*247,0,z),True,23)
        x=567+side*242
        for z in [311,487]:
            t.standing_lamp(x,z,40,True)
        G('land_podium')
    for i in range(10):
        z=521+7.2*(i+.5)
        h=(10-i)*2.4
        for x in [392,727]:
            B(x,h/2,z,110,h,7.22,'908877','stone')
            B(x,h+.21,z,110,.54,7.05,'cab696','stone')
            B(x,h+.58,z+3,110,.52,.97,'e3cfa9','stone')
    rubble(438,671,521,0,24)
    for x0,x1 in [(456,549),(586,661)]:
        railing((x0,25,515),(x1,25,515))
    for x in [397,741]:
        for z in [317,483]:
            B(x,26,z,13,4,13,SHALE,'stone')
            C((x,28,z),(x,60,z),3.8,'713431',8,mat='wood')
            for y in [31,49,54]:B(x,y,z,9,1.4,9,ROPE,'gold')
            t.lamp(x,65,z,6.3,'932f20',True)
            t.roof(x,72,z,20,20,7,'smoke',0)
    # Stair at the pass. Two landings, an intermediate gate and lantern piers.
    G('land_pass')
    B(928,23.,-149.,220,52,538,'6c7577','stone')
    B(928,11.,206,150,26.,28.,SHALE,'stone')
    paved(818,-170,1038,120,50,'b8ab92')
    paved(854,192,1002,220,25,'b9ac90')
    for j in range(2):
        for i in range(12):
            y=25*(j+(i+1)/12)
            z=289-j*100-i*6
            B(928,y*.5,z,154,y,6.01,t.tint('a9a38f',roll(-10,8)),'stone')
            for k in range(5):
                u=928+(k-2)*28
                B(u,y+.05,z,27.65,.22,5.9,t.tint('c6baa3',roll(-12,12)),'stone')
                B(u,y+.27,z+2.39,27.5,.33,1.13,'ead7af','stone')
            for x in [858,998]:B(x,y+1,z,9,3,6.2,'8b806e','stone')
        for x in [856,1000]:
            railing((x,25*j,292-j*100),(x,25*j+25,220-j*100),True,23)
    # Transverse steps at the landing. North of it the wing joins the
    # upper flight, south of it the risers descend toward the open market.
    for side,origin,run in [(-1,850,60),(1,1006,40)]:
        for i in range(10):
            x=origin+side*(i+.5)*run/10
            for j in range(20):
                z=175+j*6
                h=height(928,z)*(1.-(i+.5)/10)
                B(x,h*.5,z,run/10+.03,h,6.02,'8c8377','stone')
                B(x,h+.14,z,run/10-.08,.31,5.81,'bcaf95' if (j+i)%4 else 'afa28c','stone')
                B(x+side*.4*run/10,h+.37,z,.53,.23,5.84,'dfcfad','stone')
    G('hide_temple_lane')
    for x in [830,1023]:
        for z,h in [(162,40)]:
            E(x,h-1,z,13,13,14,'656d69',8,3,'stone')
            t.cluster(x,h+4,z,12,'mint',1)
    # Half-hipped side galleries framing the royal courtyard.
    for x in (360,776):
        G('hide_upper_awning'+str(x))
        for xx in (x-25,x+25):
            t.column(xx,0,270,72,3.6,'913830')
            t.dougong(xx,68,271,16)
        t.roof(x,77,245,79,73,22,'smoke',1)
        B(x,66,271,62,6,6,TEAL,'wood')
        t.cord((x-25,66,275),(x+25,66,275),3,5,4.)
    G('hide_CourtFestival')
    for x1,x2,z,h in [(52,256,336,72),(257,365,335,72),(747,853,300,82),(994,1220,337,71)]:
        for x in [x1,x2]:
            y=height(x,z)
            C((x,y,z),(x,h+7,z),1.45,IRON,7,mat='wood')
            B(x,y+2,z,6,5,6,ROCK,'stone')
            B(x,h+6,z,5,2,5,ROPE,'gold')
        t.cord((x1,h,z),(x2,h,z),round((x2-x1)/27),11,4.5)
    for a,b in [(421,495),(641,715)]:
        t.cord((a,104,293),(b,114,293),4,7,4.6)

def moon_bridge(x,rise,w,wood=False,covered=False):
    """Wide masonry arch, exposed chestnut arch or roofed rain bridge."""
    G('hide_bridge_'+str(x))
    def y(u):return 4*rise*u*(1-u)
    def z(u):return 676+232*u
    def at(u,dx=0,dy=0):return x+dx,y(u)+dy,z(u)
    n=38
    for j in range(n):
        a,b=j/n,(j+1)/n
        if wood:
            L(at(a,0,-1.62),at(b,0,-1.62),w*2,t.tint('a5653c',roll(-14,15)),3,'wood')
            Q(at(a,-w),at(b,-w),at(b,w),at(a,w),t.tint('ac754d',roll(-17,8)),'wood')
            for dx in [-w+11,w-11]:
                B(x+dx,y(a)+.31,z(a)+1.62,1.3,.34,1.3,IRON,'gold')
        else:
            for k in range(3):
                xl=-w+k*w*2/3
                xr=xl+w*2/3-.39
                Q(at(a,xl),at(a,xr),at(b-.0018,xr),at(b-.0018,xl),t.tint('b6afa1',roll(-10,8)),'stone')
            L(at(a,0,-2.2),at(b,0,-2.2),w*2,SHALE,3.9,'stone')
        for s in [-1,1]:
            dx=w*s
            L(at(a,dx,-1),at(b,dx,-1),3,IRON if wood else BONE,4,'wood' if wood else 'stone')
            if wood:
                L(at(a,dx,-5),at(b,dx,-5),5,'632e26',3,'wood')
                if j%5==0:
                    u=(j+1)/n
                    C((x+dx*.91,-25,z(u)),at(u,dx*.91,-2),2.65,IRON,7,mat='wood')
                    for e in [1,-1]:
                        L(at(u,dx*.91,-17),at(u+.047*e,dx*.91,-2),3.23,'895035','wood')
            else:
                # An open, elliptical arch with separate voussoirs and coping.
                def inner(k):
                    return -30.+46.*sqrt(max(0,1.-((k-.5)*2.47)**2))
                p0,p1=(x+dx,inner(a),z(a)),(x+dx,inner(b),z(b))
                Q(at(a,dx,-2.),at(b,dx,-2.),p1,p0,t.tint('697582',roll(-15,9)),'stone')
                L(p0,p1,5,t.tint('cec3a2',roll(-16,10)),6,'stone')
                if s==1:Q(p0,p1,(x-w,inner(b),z(b)),(x-w,inner(a),z(a)),'394356','stone')
    for s in [-1,1]:
        for j in range(10):
            a,b=j/10,(j+1)/10
            dx=(w-3)*s
            if j==0:finial(*at(0,dx),not wood)
            finial(*at(b,dx),not wood)
            for dy in [4,14]:L(at(a,dx,dy),at(b,dx,dy),2.35,IRON if wood else 'd3c7af','wood' if wood else 'stone')
            L(at(a+.03,dx,4),at(a+.069,dx,14),1.6,WARM if wood else ROCK,'wood' if wood else 'stone')
            L(at(a+.03,dx,14),at(a+.069,dx,4),1.6,WARM if wood else ROCK,'wood' if wood else 'stone')
            if j in (0,5,10) or covered and j%2==0:
                h=68 if covered else 46
                C(at(a,dx),at(a,dx,h),2.5,'823a32',8,mat='wood')
                for k in [4,18,34,h-5]:
                    B(x+dx,y(a)+k,z(a),6,1,6,ROPE,'gold')
                if covered:
                    t.dougong(x+dx,y(a)+h-2,z(a),16)
                    L(at(a,dx,50),at(a,dx*.63,64),2.67,ROSE,'wood')
                else:
                    B(x+dx,y(a)+46,z(a),12,2.5,13,TEAL,'roof')
                    B(x+dx,y(a)+38,z(a),8,13,8,'ffbf65','glow')
                    for k in [31,43]:B(x+dx,y(a)+k,z(a),10,2,10,IRON,'wood')
                    if s>0:m.light(*at(a,dx-5,40),'ffa553',78,.88)
    if covered:
        for j in range(3):
            G('hide_gallery_'+str(j))
            zz=715+77*j
            t.roof(x,69.,zz,103 if j!=1 else 123,87 if j!=1 else 116,27 if j!=1 else 40,'smoke' if j!=1 else 'king',1)
            B(x,64.,zz,88,6,79,TEAL,'wood')
            B(x,60.,zz,88,2,79,WARM,'wood')
            for d in [-1,1]:
                t.lamp(x+d*33,50.,zz+36,5.45,'e64125',d==1)
        t.plaque('清河',x,61,912,40,17,TEAL)

def dock(x,z,w,d):
    G('hide_mooring_'+str(x))
    n=round(w/8)
    for i in range(n):
        xx=x-w/2+(i+.5)*w/n
        B(xx,-.91,z,w/n-.43,1.84,d+roll(-1.,1.),t.tint('995c3b',roll(-16,18)),'wood')
        for zz in [z-d/2+8,z+d/2-7]:
            B(xx,.08,zz,1,.32,1,IRON)
    for side in [-1,1]:
        for end in [-1,1]:
            xx=x+side*(w*.5-6)
            zz=z+end*(d*.5-6)
            C((xx,-27,zz),(xx,11,zz),3.4,IRON,8,mat='wood')
            for j in [5,6.3,7.6]:
                C((xx,j,zz),(xx,j+.96,zz),3.9,ROPE,8,mat='wood')
    for zz in [z-d/2+4,z+d/2-5]:
        B(x,-3.5,zz,w+7,4,d*.092,'4c3431','wood')

def skiff(x,z,w,color,rig=False):
    G('hide_skiff_'+str(x))
    y=WATER+3
    n=10
    # Curved plank hull with gunwales and tapered prow.
    def point(u,h,s):
        return x+(u-.5)*w,y+8*(2*u-1)**4+h,z+s*(w*.157-9*(2*u-1)**2)
    for j in range(n):
        u,v=j/n,(j+1)/n
        Q(point(u,2,-1),point(u,2,1),point(v,2,1),point(v,2,-1),t.tint('805137',roll(-10,9)),'wood')
        for s in [-1,1]:
            Q(point(u,-7,s*.76),point(u,7,s),point(v,7,s),point(v,-7,s*.76),t.tint(IRON,roll(-8,5)),'wood')
            L(point(u,7,s),point(v,7,s),2.3,WARM,'wood')
            L(point(u,4,s),point(v,4,s),.8,'e7b555','gold')
            if j in [1,2,7,8]:B(x+(u-.5)*w,y+6,z,5.6,1.5,w*.26,'b67a45','wood')
    for j in range(12):
        def bow(u,side):
            return x+side*w*.185,y+5+sin(u)*20,z+cos(u)*w*.174
        u,v=pi*j/12,pi*(j+1)/12
        Q(bow(u,-1),bow(v,-1),bow(v,1),bow(u,1),t.tint(color,roll(-12,12)),'roof')
        for s in [-1,1]:L(bow(u,s),bow(v,s),1.6,WARM,'wood')
    L((x-19,y+8,z+9),(x-w*.56,y-2,z+28),1.6,WARM,'wood')
    L((x+w*.32,y+3,z),(x+w*.32,y+36,z),1.43,IRON,'wood')
    L((x+w*.31,y+33,z),(x+w*.45,y+33,z),1.36,WARM,'wood')
    t.lamp(x+w*.41,y+25,z,4.4,'ff5726',True)
    if rig:
        xx=x-w*.26
        L((xx,y+6,z),(xx,y+96,z),2,IRON,'wood')
        for k in range(7):
            a=k/7
            def f(b,s):return xx+(15+9*b)*s,y+94-b*70,z+9*sin(pi*b)+3*s
            Q(f(a,-1),f(a,1),f(a+1/7,1),f(a+1/7,-1),t.tint('d67838',roll(-18,17)),'leaf')
            L(f(a,-1),f(a,1),1.36,'6c372c','wood')
        for s in [-1,1]:L((xx,y+95,z),point(.34+.32*s,8,s),.73,ROPE,'wood')

def waterside():
    G('land_oldRiver')
    Q((-640,WATER,664),(3280,WATER,664),(3280,WATER,918),(-640,WATER,918),'1a747e','water')
    B(1240,-6,964,3700,11.6,112,'748059','stone')
    rubble(-550,1368,675,-26,-.3)
    B(1240,-13,914,3700,25,13,'54615f','stone')
    paved(-210,917,1368,1020,.15,'ac9d80',13.,27.)
    for j in range(54):
        B(23*j+19,-.64,912,22.6,2.32,11,t.tint('c8bc9e',roll(-16,7)),'stone')
    for a,b in [(13,182),(266,374),(502,636),(739,870),(989,1106),(1197,1301)]:
        railing((a,0,674),(b,0,674),True)
    for a,b in [(10,174),(269,462),(587,635),(739,933),(1026,1106),(1199,1330)]:
        railing((a,0,916),(b,0,916),False)
    # The tops of the courtyards remain legible from the elevated main street.
    for a,b,c,d in [(165,532,283,675),(654,551,747,676),(989,557,1258,675)]:
        paved(a,b,c,d,.22,'ac9e86',13,26)
    for a,b in [(264,650),(748,989),(0,165)]:paved(a,631,b,673,.2,'9e907b',12.,24.)
    for j,(x,w,d,clr,title) in enumerate([(60,144,86,'smoke','茶'),(395,140,59,'dusk','酒'),(829,134,63,'reed','香铺'),(1294,122,66,'rust','绣铺')]):
        G('hide_river_house'+str(j))
        h=t.hall(x,632,0,w,d,55,clr,title,1)
        if j==2:
            t.roof(x,h,632-d*.5,w+22,d+22,25,clr,0)
            h=t.hall(x,623,h+11,w-16,d-13,45,clr,'',1,True)
        t.roof(x,h,632-d*.5,w+26,d+27,32,clr,1)
        for s in [-1,1]:
            xx=x+s*w*.44
            B(xx,14,636,11,28,11,IRON,'wood')
            t.vase(xx,28,636,5.4,pick([TEAL,BONE,IRON]))
        t.cord((x-w*.41,54,636),(x+w*.4,55,636),5,11,4.8)
    # Four dissimilar waterside landings, each with its own visual cue.
    dock(432,703,136,73)
    dock(928,715,127,99)
    dock(515,883,119,65)
    dock(980,893,94,61)
    for x,z in [(393,695),(405,717),(886,737),(948,691),(473,887),(1003,905)]:
        t.chest(x,0,z,17,roll(-.17,.17))
        t.vase(x+14,0,z,6,TEAL,1)
    for x,r,w,wood,covered in [(224,13,36,True,False),(688,32,43,False,False),(1150,4.5,38,True,True)]:
        moon_bridge(x,r,w,wood,covered)
    for x,z,w,c,r in [(93,846,87,'61635f',False),(439,782,101,'23576b',False),(831,818,116,'827159',True),(1042,754,77,'38556c',False),(1280,801,102,'29425d',False)]:
        skiff(x,z,w,c,r)
    G('hide_waterside_cargo')
    for x,z in [(189,930),(274,920),(901,682),(1091,633),(616,933),(375,667),(915,926),(1121,932),(933,633)]:
        t.standing_lamp(x,z,46,True)
    for x,z in [(162,632),(613,692),(750,681),(296,683),(1228,939),(82,934),(810,980),(286,972),(631,977),(1092,948)]:
        t.tree(x,z,roll(64,97),roll(29,46),pick(['mint','willow','maple','blossom']),False)
        t.cluster(x-14,8,z+6,17,'willow')
        t.rock(x+21,z+5,15,12)
    orchard.riparian(m)
    G('hide_waterside_cargo')
    for x,z in [(944,954),(379,953),(846,941),(567,992),(1254,975)]:
        t.parasol(x,z,26,rand.randint(0,2))
    for x,z in [(569,714),(810,699),(321,883),(112,706),(337,720),(604,896),(927,783),(101,892),(1073,870),(134,799)]:
        G('LotusLights')
        for k in range(11):
            u,v=x+roll(-26,26),z+roll(-12,12)
            radius=roll(2.4,7)
            t.circle(u,WATER+1.25+k*.048,v,radius,0,pick(['42786c','7e9f65','688a59']),7,'leaf')
            if k%4==0:
                for j in range(7):
                    t.blade(u,WATER+1.8,v,cos(j*.897)*4,sin(j*.897)*4,4.7,1.8,'ed9594','leaf')
                E(u,WATER+6.3,v,1.7,.85,1.7,'ffdf82',6,2,'glow')
    G('SmallLanterns')
    for j in range(88):
        x=roll(-20,1320)
        z=roll(684,901)
        if min(abs(x-u) for u in [224,688,1150])<54:continue
        if 373<x<521 and not 749<z<844 or 864<x<994 and z<759:continue
        r=roll(1.85,3.87)
        B(x,WATER+1,z,r*2.5,.69,r*2.5,IRON,.68,'wood')
        B(x,WATER+2.7,z,r*1.8,3.5,r*1.8,'f67b2e',.68,'glow')
        E(x,WATER+4.6,z,r*.63,1.2,r*.63,'ffdf76',5,2,'glow')
        for k in range(3):
            B(x+roll(-2,2),WATER+.54,z+r*(1.7+k*.85),roll(1,5),.1,roll(.23,.61),'db9950','glow')


def build(source):
    global t,m,G,L,Q,F,B,E,C
    t=source
    m=t.m
    G,L,Q,F,B,E,C=m.group,m.beam,m.quad,m.face,m.box,m.ell,m.tube
    risers()
    waterside()
    import eastbank,sys
    eastbank.build(source,sys.modules[__name__])
    import brushwork
    brushwork.oldtown(source)
    if '--east-only' not in sys.argv:
        import southcity
        southcity.build(source,sys.modules[__name__])
    # Side entrances along the small lane at the foot of the kiln.
    G('potter_alley')
    for x,sign in [(2467,1),(2613,-1)]:
        B(x+sign*3,21,1104,6,44,29,'412535','wood')
        for k in range(7):
            B(x+sign*6.5,21,1093+k*3.7,1.4,39,3.4,'9b5434','wood')
        for y in (6,32,42):
            B(x+sign*7,y,1104,3,3,30,'41222d','wood')
        B(x+sign*8,47,1104,19,4,38,'365057','roof')
        t.lamp(x+sign*14,37,1121,5,'fb8025',True)
    import horizons
    horizons.build(source)
    if '--east-only' not in sys.argv:
        import manor_fronts
        manor_fronts.build(source)
    m.save('town')
