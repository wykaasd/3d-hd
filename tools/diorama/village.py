"""Crescent Brook. Original miniature set for the first two chapters.

The plan uses the game's walk coordinates. All geometry, from the graded
river bed up to the tile caps, is authored here without image textures.
X = east, Z = south, Y = elevation. Terraced streets and a humped bridge.
"""
from math import sin, cos, pi, sqrt, hypot, ceil, atan2
from random import Random
import orchard
from functools import lru_cache
from craft import Model

m = Model()
rng = Random(928391)
pick, rr, ri = rng.choice, rng.uniform, rng.randint
TAU = 2*pi
WOOD, RED, GOLD = '704032', 'bc4029', 'f0b953'
MAROON, DARK, TEAK = '813329', '482936', 'a76237'
JADE, BRASS, IVORY = '218078', 'b77a3e', 'ffe5a1'
STONE, GRAY, MOSS = 'aea78c', '707977', '67824d'
GLOW = 'ffcc66'
tile_blue = ('243451','385470','50768a','7394a2','a6b8b4')
tile_jade = ('163648','1a5258','27736c','409482','91b795')
tile_russet = ('442938','7a3f34','ae5f37','df8b44','fec172')

@lru_cache(None)
def rgb(s):
    return tuple(int(s[i:i+2],16) for i in (0,2,4)) if isinstance(s,str) else s

def mix(a,b,f):
    return tuple(round(p+(q-p)*f) for p,q in zip(rgb(a),rgb(b)))

def tint(a,f):
    return tuple(min(255,round(v*f)) for v in rgb(a))

def lerp(a,b,t):
    return tuple(x+(y-x)*t for x,y in zip(a,b))

def plus(a,b):
    return tuple(x+y for x,y in zip(a,b))

def ring(x,y,z,r,d,n=10,start=0):
    return [(x+r*cos(start+TAU*i/n),y,z+d*sin(start+TAU*i/n)) for i in range(n)]

def disk(x,y,z,r,d,c,n=10,mat='solid',rag=0):
    poly = ring(x,y,z,r,d,n)
    if rag:
        poly = [lerp((x,y,z),a,rr(1-rag,1+rag)) for a in poly]
    # A disk crossing a lip would bridge it and float above the street.
    if y<.1 and mat=='solid' and r>5 and (228<z<422 or 329<x<495 or 724<x<925):return
    m.face(poly,c,mat)

def brick(x,y,z,r,h,d,c,n=8,b=1,mat='stone',rag=0):
    # Random-sided flagstone or individual course. No buried lower faces.
    a = ring(x,y,z,r,d,n,rr(-.32,.32))
    if rag:
        a = [lerp((x,y,z),v,rr(1-rag,1+rag)) for v in a]
    top = [(x+(u-x)*b,y+h,z+(w-z)*b) for u,v,w in a]
    for i in range(n):
        m.quad(a[i-1],a[i],top[i],top[i-1],tint(c,rr(.68,.87)),mat)
    m.face(top,c,mat)

def tim(x,y,z,w,h,d,c=WOOD,yaw=0):
    m.box(x,y,z,w,h,d,c,yaw,'wood')

def rod(a,b,w,c=WOOD,h=None,mat='wood'):
    m.beam(a,b,w,c,h,mat)

def col(x,y,z,h,r,c,r2=None,n=8,mat='wood'):
    m.tube((x,y,z),(x,y+h,z),r,c,n,r2,mat)

def bulb(x,y,z,r,c,mat='solid',n=6):
    m.ell(x,y,z,r,r,r,c,n,3,mat)

def pennant(p,q,width,c,mat='grass',lift=.35):
    # Folded lanceolate leaf, petal or brush of grass.
    x,y,z = p
    u,v,w = q
    t = atan2(w-z,u-x)
    center = lerp(p,q,.54)
    d = (sin(t)*width,0,-cos(t)*width)
    peak = plus(center,(0,width*lift,0))
    m.tri(p,plus(peak,d),q,c,mat)
    m.tri(q,plus(peak,(-d[0],0,-d[2])),p,tint(c,.91),mat)

def pebble(x,z,r,y=0,c=None):
    c = c or pick(['777f78','969784','a8a797','a09d81'])
    brick(x,y,z,r,r*rr(.38,.8),r*rr(.55,.95),c,ri(5,8),.71,'stone',.23)

# ----------------------------- land and brook ------------------------------
# Left and right edges follow the accessible fishing paths, including the
# narrow low spit below the mill and the lane along the east-bank paddies.
banks = [(-575,527,703),(-314,483,645),(-146,540,681),(-24,556,682),
         (94,519,657),(145,507,650),(175,505,642),(210,506,639),
         (238,516,641),(264,516,642),(290,515,651),(339,519,661),
         (355,529,677),(398,536,693),(417,558,697),(439,574,701),
         (475,590,696),(520,590,696),(564,582,701),(593,570,689),
         (634,561,674),(692,535,681),(805,569,742),(940,571,752),(1225,455,690)]

def sides(z):
    for (a,x,k),(b,u,v) in zip(banks,banks[1:]):
        if z <= b:
            s=(z-a)/(b-a)
            wave=sin(z*.14)*1.5+sin(z*.09)*1.8
            return x+(u-x)*s+wave,k+(v-k)*s-wave
    return (455,690)

def ground():
    m.group('water_meadow')
    # Perfectly closed banks. No background plane lies under the water.
    last=None
    for j in range(-36,77):
        z=j*16
        a,b=sides(z)
        if last:
            y,l,r=last
            for s,L,R in [(-1,l,a),(1,r,b)]:
                meadow_edge(s,y,z,L,R)
                for h0,h1,color in [(0,-3,'737840'),(-3,-10,'836049'),(-10,-19,'445350')]:
                    m.quad((L-s*h0*.4,h0,y),(R-s*h0*.4,h0,z),(R-s*h1*.4,h1,z),(L-s*h1*.4,h1,y),color,'stone')
            m.quad((l-4,-12,y),(r+4,-12,y),(b+4,-12,z),(a-4,-12,z),'328e93','water')
            for s,L,R in [(-1,l,a),(1,r,b)]:
                for w,h,color in [(rr(14,24),-11.92,'48a7a1'),(rr(8,14),-11.85,'64bfb3'),(rr(2,6),-11.78,'87d2b9')]:
                    m.quad((L+s*4,h,y),(R+s*4,h,z),(R-s*w,h,z),(L-s*w,h,y),color,'water')
        last=(z,a,b)
    # Dappled lichen and moss. Broad shade masses under the northern canopy.
    for k in range(1320):
        x,z=rr(-165,1490),rr(-155,862)
        a,b=sides(z)
        r=rr(6,39)
        if a-r-3 < x < b+r+3: continue
        shade = z<207 or z>665 or x<85 or (x>1120 and z<276)
        c=pick(['67874e','7e9948','869f47','859e4c'] if shade else ['a8b75a','91ad51','b9bc60','afbd56','96ab4f'])
        disk(x,rr(.012,.095),z,r,r*rr(.52,1),c,ri(6,10),'solid',.24)
    for z in range(-116,878,9):
        for side,edge in zip((-1,1),sides(z)):
            x=edge+side*rr(1.8,4.5)
            r=rr(5,9)
            c=pick(['757b68','928d72','899080','8f8972','637265'])
            brick(x,-15,z,r,rr(13.8,18.6),rr(6.,10.),c,6,.83,'stone',.18)
            if ri(0,2)==0:
                pebble(x-side*rr(6,12),z,rr(2,7),-13)
            if ri(0,2)==1:
                pebble(x+side*rr(2,6),z+4,rr(2,7),0,mix(c,'829341',.6))
            if ri(1,7)==1:
                reed(x-side*6,z,rr(7,15))
    for _ in range(430):
        z=rr(-98,848)
        a,b=sides(z)
        x=rr(a+6,b-7)
        m.quad((x-rr(1,9),-11.54,z),(x,-11.54,z-.48),(x+rr(2,10),-11.54,z-.3),(x+2,-11.54,z+.4),
               pick(['46aba4','7ecec1','4cafa9','5fbfb5','a3ded0']),'water')
    for x,z in [(625,101),(575,210),(555,305),(627,483),(643,599),(598,688)]:
        lotus(x,z)
    for x,z in [(584,184),(613,274),(594,319),(625,441),(671,490),(611,618)]:
        for _ in range(2):
            X,Z=x+rr(-15,13),z+rr(-11,14)
            c=pick(['eca65a','ff9660','ffe598'])
            m.ell(X,-11.71,Z,4.4,.61,1.8,c,7,3,'water')
            m.tri((X-3,-11.4,Z),(X-7,-11.4,Z+1.7),(X-7,-11.4,Z-1.7),c,'water')

def reed(x,z,h):
    for i in range(10):
        p=(x+rr(-2,2),-13,z+rr(-2,2))
        q=(p[0]+rr(-7,7),-11+h*rr(.6,1.2),p[2]+rr(-6,6))
        pennant(p,q,rr(.7,1.4),pick(['639458','779645','99b854','bad666']))
        if i<2: rod(lerp(p,q,.76),q,1.3,'a16b34',mat='grass')

def lotus(x,z):
    for i in range(10):
        X,Z=x+rr(-13,11),z+rr(-8,7)
        r=rr(2.5,6)
        disk(X,-11.3+i*.04,Z,r,r*.87,pick(['4c884e','70a948','49935e','87b54f']),8,'leaf',.14)
    for i in range(7):
        a=i*TAU/7
        pennant((x,-10,z),(x+cos(a)*4,-7,z+sin(a)*4),1.5,pick(['ff8a9a','ffd8bd','ffbad0']),'leaf')
    bulb(x,-8,z,1.6,'fff594')

def paving(paths):
    """Join all paths on one irregular mesh. The surface is uninterrupted
    through intersections, with grit and scatter following its local verge."""
    import numpy as np
    g=np.random.default_rng(19461)
    step=5.4
    cols,rows=np.arange(-560,1850,step),np.arange(103,802,step)
    X,Z=np.meshgrid(cols,rows)
    X+=g.uniform(-1.2,1.2,X.shape)
    Z+=g.uniform(-1.2,1.2,Z.shape)
    U=(X[:-1,:-1]+X[1:,1:])*.5
    V=(Z[:-1,:-1]+Z[1:,1:])*.5
    D=np.zeros(U.shape)+1e4
    for path in paths:
        for (x,z,w),(u,v,r) in zip(path,path[1:]):
            k=((U-x)*(u-x)+(V-z)*(v-z))/((u-x)**2+(v-z)**2)
            k=np.clip(k,0.,1.)
            value=np.hypot(U-(x+(u-x)*k),V-(z+(v-z)*k))-(w+(r-w)*k)
            D=np.minimum(D,value)-np.maximum(0,14-np.abs(D-value))**2/56
    D+=np.sin(.075*U+.092*V)*1.9+np.cos(.041*V-.039*U)*2.1+g.uniform(-2.9,2.9,D.shape)
    D+=np.sin(U*.29)*np.cos(V*.23)*1.35
    for i,j in zip(*np.nonzero(D<4.)):
        x,z,d=float(U[i,j]),float(V[i,j]),float(D[i,j])
        l,r=sides(z)
        if l-3<x<r+3:continue
        c=mix('dec18c','d8b478',min(1,max(0,1+d/41)))
        c=mix(c,'98aa52',min(1,max(0,(d+16)/20))**1.16)
        c=tint(c,.99+.021*sin(x*.11+z*.074)+rr(-.017,.023))
        A,B,C,D1=((X[a,b],.17,Z[a,b]) for a,b in [(i,j),(i,j+1),(i+1,j+1),(i+1,j)])
        m.quad(A,B,C,D1,c,'solid')
        if x<-93 or x>1470:continue
        edge=d>-9
        if rr(0,1)<(.38 if edge else .19):
            grit=pick(['a0b04d','cfb572','e1c482','b9b258'] if edge else ['d1a96e','edcf98','c6a06a','efd6a4'])
            disk(x,.26,z,rr(.49,2.7),rr(.41,1.5),grit,5,'solid',.25)
        if ri(1,76)==1:
            brick(x,.15,z,rr(2,9),.56,rr(1.5,6),pick(['cfb17b','c4aa78','bba370']),7,.95,'stone',.22)
        if edge and ri(0,10)==0 and not (500<x<721 and 319<z<420):
            grass(x,z,rr(2.4,7.1))

def roads():
    m.group('dust_and_paving')
    paths=[
        [(-560,309,50),(50,359,48),(187,372,54),(296,372,54),(433,383,52),(484,375,47),(521,370,31)],
        [(707,370,30),(761,374,48),(840,380,52),(958,372,60),(1084,376,52),(1310,372,54),(1850,338,57)],
        [(261,210,52),(268,294,51),(276,380,42)],
        [(92,326,38),(157,324,39),(232,284,38),(311,280,40),(407,319,35),(487,381,33)],
        [(777,380,38),(774,461,35),(765,490,25),(772,588,36),(733,768,34)],
        [(958,244,46),(948,329,45),(963,378,48)],
        [(1158,231,36),(1167,364,36)],
        [(289,389,34),(243,478,32),(219,579,29),(154,658,33)],
        [(689,205,16),(696,256,23),(680,300,21),(743,381,20)]
    ]
    paving(paths)
    for X,z,n in [(770,391,8),(1037,393,5),(501,346,4)]:
        for j in range(n):
            for s in (-1,1):
                a=X+s*14+rr(-3,3)
                b=z+j*15+rr(-2,2)
                brick(a,.22,b,rr(11.,14.),1.2,rr(5.8,8.5),pick(['b7ae92','ccc297','c1b795','b1a481']),7,.93,'stone',.09)


# ------------------------- eaves and joinery -------------------------------
def lantern(x,y,z,s=1,lit=False):
    # Hand-ribbed silk lantern with lacquer caps, gold collar and fringe.
    col(x,y-12*s,z,12*s,.58*s,DARK)
    U=y-14*s
    profile=[(-7.,3.2,'ad2c20'),(-5.6,5.1,'ef3b20'),(-2.8,6.,'ff4721'),(2.8,6.,'ff6228'),(5.6,5.1,'ff4825'),(7.,3.2,'dd321c')]
    prev=None
    for i,(h,r,c) in enumerate(profile):
        row=ring(x,U+h*s,z,r*s,r*s,10)
        if prev:
            for j in range(10):
                m.quad(prev[j-1],prev[j],row[j],row[j-1],tint(c,.85 if j%2 else 1),'glow')
        prev=row
    for a in (-7.55,7.55):col(x,U+a*s-.68*s,z,1.36*s,3.1*s,'6b3121',n=10)
    for a in (-6.55,6.55):col(x,U+a*s-.36*s,z,.72*s,4.34*s,GOLD,n=10,mat='gold')
    bulb(x,U-9*s,z,1.41*s,GOLD,'gold')
    for i in (-1,0,1):
        p=(x+i*.58*s,U-9.5*s,z)
        rod(p,plus(p,(i*.55*s,-6.7*s,.63*s)),.85*s,'eb3522' if i else 'ff9e33')
    if lit:m.light(x,U,z+4,'ff832c',53,.83)

def bracket(x,y,z,f=1):
    for k in range(3):
        h=y+3.4*k
        tim(x,h,z+f*(k*1.8),8+6*k,2.2,6+3*k,RED if k==1 else TEAK)
        for s in (-1,1):
            tim(x+s*(4+k*2.6),h+1.7,z+f*1.7*k,2.3,1.7,7+2*k,GOLD if k==0 else MAROON)
    for s in (-1,1):rod((x,y-6,z),(x+11*s,y+6,z+f*4),2.4,WOOD)

def roof(x,y,z,w,d,h,kit,crest=.61,rich=False,small=False):
    # Continuous hip with a raised Chinese wing at all four corners. Caps
    # follow the same patch as every pan tile, so they meet at the hips.
    a,b=w*.5,d*.5
    lift=h*(.47 if rich else .33)
    R=a*crest
    down=3.3 if not small else 2.1
    def p(side,u,t,up=0):
        if side==0: X,Z=u*(R+(a-R)*t),b*t
        else: X,Z=R+(a-R)*t,b*t*u
        Y=y+h*(1-t)**1.82+lift*(abs(X/a)**5.2)*(.46+.54*(abs(Z)/b)**2)
        return (x+X,Y+up,z+Z)
    step=6.7 if not small else 5.4
    M=max(4,int(max(b,a-R)/6.8))
    for axis in [0,1]:
        N=max(5,round((d if axis else w)/step))
        if axis and not crest: N=int(N*.8)
        for s in [-1,1]:
            def pt(u,t,up=0):
                X,Y,Z=p(axis,u,t,up)
                return (x+s*(X-x),Y,z+s*(Z-z))
            # Deep soffit and recessed trim give the roof legible thickness.
            for j in range(N):
                u,v=j*2/N-1,(j+1)*2/N-1
                A,B=pt(u,1),pt(v,1)
                A1,B1=pt(u,1,-down),pt(v,1,-down)
                m.quad(A,B,B1,A1,kit[0],'roof')
                m.quad(A1,B1,pt(v,.77,-down),pt(u,.77,-down),MAROON,'wood')
                rod(A1,B1,1.4,GOLD if rich else TEAK)
                if j%2==0:
                    rod(pt(u,.68,-down-.8),pt(u,.96,-down-.8),1.8,RED if rich else WOOD)
                # Half round barrel-tile ridges with shadowed flanks. A
                # sequence of overlapping short courses instead of a texture.
                gap=min(.37/N,.09)
                for k in range(M):
                    l,r=k/M,(k+1)/M
                    c=tint(kit[1 if k<2 else 2],rr(.87,1.06))
                    cap=tint(kit[3 if k>=2 else 2],rr(.91,1.08))
                    q=pt(u,l)
                    e=pt(v,l)
                    f=pt(v,r)
                    g=pt(u,r)
                    if k==0 and (axis or not R):m.tri(q,f,g,c,'roof')
                    else:m.quad(q,e,f,g,c,'roof')
                    if k and not small and (s>0 or axis):
                        # Seated seams catch a sliver of light at each lip.
                        m.quad(pt(u+.22/N,r,.1),pt(v-.18/N,r,.1),pt(v-.18/N,r-.04/M,.44),pt(u+.22/N,r-.04/M,.44),mix(c,kit[4],.34),'roof')
                    if j and k>=int(axis):
                        h1=(1.27 if not small else .91)
                        m.quad(pt(u-gap,l,.17),pt(u,l,h1),pt(u,r,h1),pt(u-gap,r,.17),cap,'roof')
                        m.quad(pt(u,l,h1),pt(u+gap,l,.17),pt(u+gap,r,.17),pt(u,r,h1),kit[1],'roof')
                if j and s>0:
                    pos=pt(u,1,-.15)
                    normal=(1,0,0) if axis else (0,0,1)
                    end=plus(pos,normal)
                    m.tube(pos,end,1.55,kit[2],7,1.39,'roof')
                    if rich or j%3==0:
                        m.tube(end,plus(end,normal),.75,GOLD if rich else kit[4],6,None,'gold')
    # Ridge and four carved diagonal spines, extending into upturned finials.
    for sx in (-1,1):
        for sz in (-1,1):
            P=[]
            for j in range(M+1):
                X,Y,Z=p(0,sx,j/M,2.)
                P.append((X,Y,z+sz*(Z-z)))
            if not small:
                P.extend([plus(P[-1],(sx*4.5,5.3,sz*3)),plus(P[-1],(sx*7.6,12.2,sz*4.2))])
            for n,(l,r) in enumerate(zip(P,P[1:])):
                rod(l,r,3.6,kit[0],4.6,'roof')
                rod(plus(l,(0,2.5,0)),plus(r,(0,2.5,0)),1.97,GOLD if rich else kit[3],1.47,'gold' if rich else 'roof')
            if rich and not small:
                for pos in P[-4:-2]:bulb(pos[0],pos[1]+4.2,pos[2],1.86,'ebaf45','gold')
                X,Y,Z=P[-3]
                col(X,Y-12,Z,9.5,.52,GOLD)
                col(X,Y-16,Z,5,2.13,GOLD,1.32,7,'gold')
                bulb(X,Y-17,Z,.79,GOLD)
                col(X,Y-22,Z,5,.58,RED)
    if R:
        crest_points=[]
        for j in range(17):
            crest_points.append(p(0,j/8-1,0,2.8))
        for a1,b1 in zip(crest_points,crest_points[1:]):
            rod(a1,b1,5,kit[1],6,'roof')
            rod(plus(a1,(0,3,0)),plus(b1,(0,3,0)),3,kit[3],2.15,'roof')
        if not small:
            for k,s in ((0,-1),(-1,1)):
                v=crest_points[k]
                for j,(l,q) in enumerate(((6,2),(4,4),(2,6),(-1,6),(-4,-2))):
                    nxt=plus(v,(s*l,q,0))
                    rod(v,nxt,4.9-j*.7,kit[1] if j<3 else BRASS,mat='roof')
                    v=nxt
                bulb(v[0],v[1],z,1.6,GOLD,'gold')

def panel(X,Z,w,lit=False):
    # Framed saffron silk windows with a central diamond and carved fretwork.
    c='eda959' if lit else 'd39a61'
    tim(X,35,Z,w+1,38,2,'502933')
    m.box(X,36,Z+1.2,w-4,29,.77,c,mat='paper' if lit else 'plaster')
    for s in (-1,1):
        tim(X+s*w*.38,36,Z+2,1.8,30,1.6,MAROON)
        tim(X+s*w*.25,36,Z+2,1.4,30,1.6,WOOD)
    for y in (23,28,44,49):
        tim(X,y,Z+2,w,1.55,1.6,WOOD)
    for i in (-1,1):
        for k in (-1,1):
            rod((X,36+i*8,Z+2),(X+k*.236*w,36,Z+2),1.28,MAROON)
    tim(X,17,Z+2,w+4,3,5,TEAK)
    tim(X,53,Z+1,w+3,3,4,TEAK)
    tim(X,15.7,Z+3,w+3,.8,3,GOLD)
    for a in range(-2,3):
        tim(X+w*a*.151,26,Z+2,1,5,1.3,WOOD)
        tim(X+w*a*.151,46,Z+2,1,5,1.3,WOOD)

def house(name,x,z,w,d,kit,home=False):
    m.group(name)
    Z=z-d*.5
    m.box(x,3,Z,w+13,6,d+13,GRAY,'slate')
    m.box(x,7.1,Z,w+15,2.3,d+14,'c4ae8b','stone')
    tim(x,9,Z,w+10,2,d+11)
    # Fired tile and warm plaster between the wooden posts.
    m.box(x,35,Z,w-3,53,d-3,'e7c38c','plaster')
    for side in (-1,1):
        # A breathable lime side wall with recessed fired-brick footings.
        m.box(x+side*(w*.5-1.18),18,Z,1.92,6,d-3,'9c7260','slate')
        m.box(x+side*w*.263,19,z+3.1,w*.183,3.7,.9,'7b382b','brocade')
    for y,c,h in [(12,MAROON,5),(16,TEAK,2),(54,RED,3),(58,WOOD,5),(63,DARK,5),(65,TEAK,2)]:
        tim(x,y,Z,w+5,h,d+6,c)
    for s in (-1,1):
        for t in (0,.51,1):
            X=x+s*w*.485
            tim(X,35,z-d*t,5.8,56,6.8,MAROON)
        for h,c in ((24,TEAK),(47,WOOD)):
            tim(x+s*w*.494,h,Z,3.6,2.75,d,c)
    for j in (-1,-.77,-.29,.29,.77,1):
        X=x+j*(w*.5-1)
        for y,h,r,c in [(8,4,4.6,STONE),(12,3,4.1,TEAK),(15,39,3.14,MAROON),(54,2,3.6,BRASS),(56,7,3.2,RED)]:
            col(X,y,z+2.1,h,r,c)
        bracket(X,57,z+3.4)
    for s in (-1,1):
        panel(x+s*w*.263,z+1,w*.196,home)
        for b in range(5):
            tim(x+s*w*(.401+b*.016),35,z+.4,1.4,35,2.4,TEAK)
    # Recessed entrance. The darker interior reveals floorboards and a second
    # decorated door frame, set behind the sliding leaves.
    opening=w*.255
    if home:
        tim(x,34,z+2,opening,52,2,DARK)
        m.box(x,32,z+3.1,opening-4,45,.5,'2b2131')
        for j in range(4):
            tim(x,11+j*1.1,z+3.7,opening-5,.8,.68,tint(WOOD,1-j*.115))
    else:
        for s in (-1,1):
            tim(x+s*opening*.244,33,z+2,opening*.47,48,3,WOOD)
            for y in (16,39,49):tim(x+s*opening*.244,y,z+4,opening*.45,1.35,1.8,TEAK)
            bulb(x+s*3.45,31,z+4.9,1.6,GOLD,'gold')
    for s in (-1,1):
        for i in (0,2.5):tim(x+s*(opening*.5+i),34,z+4,2,52,3,TEAK if i else BRASS)
    for i in range(3):
        m.box(x,1.43+i*2.6,z+19-i*5,opening+16-i*3,2.86,7.4,pick(['aaa082','bca986','cabc98']),'stone')
    for s in (-1,1):
        lantern(x+s*w*.425,62,z+13,1.02 if home else .78,home)
        tim(x+s*w*.425,63,z+8,2.6,2,14,TEAK)
    tim(x,65,Z,w+20,3.5,d+19,MAROON)
    tim(x,67,Z,w+15,2,d+16,WOOD)
    roof(x,72,Z,w+41,d+40,46 if home else 39,kit,.615)
    for s in [-1,1]:
        if home:
            X=x+s*w*.327
            # Red paper charm with an abstract gold knot.
            for v in (-1,1):
                rod((X,58+v*3.5,z+6),(X+s*4,58,z+6),1.2,GOLD)
    if home:
        tim(x,58,z+6,32,9,2.5,JADE)
        for j in range(5):tim(x-13+j*6.5,58,z+7.5,2,2,1,GOLD)
        for s in (-1,1):
            for y in (-1,1):rod((x,58+y*3.7,z+8),(x+s*4.5,58,z+8),1.4,GOLD)

def pavilion():
    m.group('hide_Wangshan_Pavilion')
    x,z=951,201
    for i in range(4):
        m.box(x,1.22+i*2.4,z,139-i*3,2.52,111-i*3,['76746b','958f7b','c2aa86','926645'][i],'stone')
        m.box(x,1.2+i*2.1,269-i*4.4,68-i*4,2.38,5.3,'c2b496','stone')
    for j in range(13):
        tim(x,9.4,z-46+j*7.5,125,1.5,7.32,pick(['ba7045','c87d48','ad6646']))
    for a in (-58,58):
        for b in (-45,45):
            X,Z=x+a,z+b
            for y,h,r,c in [(10,5,6,STONE),(15,2,5.2,GOLD),(17,43,4.35,RED),(60,3,5,BRASS),(63,7,4,RED)]:
                col(X,y,Z,h,r,c,n=10)
            bracket(X,63,Z,1 if b>0 else -1)
            if b>0:
                lantern(X-a*.18,67,Z+8,.82,True)
            for ax in (0,1):
                for i in (0,4):
                    A=(X,46+i,Z)
                    B=(X-a*.395,68+i*.5,Z) if ax==0 else (X,68+i*.5,Z-b*.5)
                    rod(A,B,2.96,MAROON if not i else BRASS)
    for s in (-1,1):
        X=x+s*59
        for y in (15,26):
            tim(X,y,z,4,3,92,TEAK)
            tim(x+s*45,y,z+45,27,3,4,TEAK)
            tim(x,y,z-45,119,3,4,TEAK)
        for i in range(9):tim(X,20.5,z+9*(i-4),2.5,10,3,RED)
        for a in (36,46,54):tim(x+s*a,20.5,z+45,3,10,3,RED)
        for a in (-2,0,2):tim(x+54*s,70,z+a*23,8,7,6,TEAK)
    for j in (-1,1):tim(x,66,z+j*45,124,5,6,MAROON)
    for y,w,d,c in [(70,133,106,MAROON),(72,141,110,RED),(75,148,116,GOLD)]:
        tim(x,y,z,w,2.7,d,c)
    roof(x,79,z,166,139,37,tile_jade,.31,True)
    tim(x,111,z,77,14,54,MAROON)
    for i in range(-4,5):tim(x+i*8,111,z+27.5,4.6,7,1,GOLD)
    tim(x,118,z,90,3,71,TEAK)
    roof(x,120,z,110,93,39,tile_jade,.0,True)
    for y,h,r,r2,c in [(160,4,6,5,BRASS),(164,4,4,7,GOLD),(168,7,7,3,GOLD),(175,2,4,4,BRASS),(177,12,3,0,GOLD)]:
        col(x,y,z,h,r,c,r2,8,'gold')
    # A tea set in the shade.
    for a,b in ((-24,8),(24,8),(0,-16)):
        col(x+a,10,z+b,10,6.5,'939280',7.1,8,'stone')
    col(x,10,z,14,7,'988a71',9,9,'stone')
    col(x,24,z,3,15,'d8c49b',14.5,12,'stone')
    bulb(x,30,z,3.6,'41848e')
    for i in (-1,1):col(x+7*i,27,z+1.6,2.2,1.3,IVORY,2.12)


# ------------------------- village waterworks ------------------------------
def bridge():
    m.group('Qingxi_arched_bridge')
    def level(X):
        return 22*(1-((X-615.)/99.)**2)
    # Each deck plank has a small bevel and two warm brass rivets.
    z=370.5
    n=36
    for i in range(n):
        a,b=516+198*i/n+.055,516+198*(i+1)/n-.055
        ya,yb=level(a)+.26,level(b)+.26
        L,R=(a,ya,z),(b,yb,z)
        P,Q=(a,ya-3.7,z),(b,yb-3.7,z)
        c=pick(['c47840','b0683c','d08951','c77b45','be6f39'])
        def E(A):return plus(A,(0,0,33.5))
        def W(A):return plus(A,(0,0,-33.5))
        m.quad(E(P),E(L),E(R),E(Q),WOOD,'wood')
        m.quad(W(P),W(L),W(R),W(Q),WOOD,'wood')
        m.quad(W(R),W(L),E(L),E(R),c,'wood')
        m.quad(W(L),W(P),E(P),E(L),DARK,'wood')
        m.quad(W(R),W(Q),E(Q),E(R),WOOD,'wood')
        m.quad(W(Q),W(P),E(P),E(Q),DARK,'wood')
        for s in (-1,1):
            X,Y=(a+b)*.5,(ya+yb)*.5
            Z=z+s*30
            if not i%2:disk(X,Y+.15,Z-s*4.3,.63,.63,BRASS,6,'gold')
            for H,r,c in [(-6,4.3,MAROON),(-9.8,4.7,TEAK),(-12.4,1.6,BRASS)]:
                rod((a,ya+H,Z),(b,yb+H,Z),r,c)
        if i%6==0:
            tim(a,ya-5,z,4,5.4,66.5,MAROON)
    for X in (530,700):
        m.box(X,-6.5,z,24,14,61,'797566','stone')
        for s in (-1,1):
            for j in range(4):
                m.box(X+j%2*3,-13+j*5,z+s*31,21,4.86,7,['596055','747164','a58e73','aca382'][j],'stone')
    # The north rail leaves a deliberate opening onto the narrow riverside
    # lane. Both end posts on the near side are inset from the walk mask.
    for first,last,Z,n in [(518,665,337,5),(529,701,401,6)]:
        span=(last-first)/n
        for j in range(n+1):
            X=first+j*span
            Y=level(X)
            tim(X,Y+9.5,Z,5.3,26,5.3,MAROON)
            tim(X,Y+9,Z,3.8,24,5.8,RED)
            for q in (1,18.6,22.1):tim(X,Y+q,Z,6.1,1.6,6.1,GOLD)
            bulb(X,Y+25,Z,3,GOLD,'gold')
            if j==n:continue
            M=X+span*.5
            for t in (-1,1):
                U=M+t*6.9
                for s in (-1,1):
                    rod((M,level(M)+9+s*5.5,Z),(U,level(U)+9,Z),1.5,BRASS)
                V=M+t*9.1
                tim(V,level(V)+9,Z,2,11,2.2,RED)
            for k in range(4):
                a,b=X+span*k/4,X+span*(k+1)/4
                for H,r,c in [(3,2.7,RED),(15.5,3.4,RED),(17.5,1.3,'ffb74d')]:
                    rod((a,level(a)+H,Z),(b,level(b)+H,Z),r,c)
    # Approach ramp. Height matches stage.altitude() at every joint of the
    # planking. It shares the arch height from z=337 all the way to z=404.
    def ramp(X,Z):
        return .29+level(X)*max(0,min(1,(Z-313)/24))
    for i in range(8):
        z0,z1=313+3*i,316+3*i
        for k in range(7):
            a,b=665+7*k,672+7*k
            c=['b97539','c98a54','af6331','d99852'][i%4]
            A,B,C,D=(a,ramp(a,z0),z0),(b,ramp(b,z0),z0),(b,ramp(b,z1),z1),(a,ramp(a,z1),z1)
            m.quad(A,B,C,D,c,'wood')
            if k==0:m.quad(A,D,(a,-4,z1),(a,-4,z0),WOOD,'wood')
        if i%2:
            for x in (667,701):
                disk(x,ramp(x,z0)+.27,z0,.71,.58,BRASS,6,'gold')
    for X in (666,713):
        rod((X,.9,313),(X,level(X)+.9,337),1.8,WOOD)

    m.group('hide_Bridge_Lamps')
    for X,s in ((518,-1),(713,1)):
        post(X,331,75,-s,True)

def post(x,z,h,side=1,lit=False):
    brick(x,0,z,5.18,4,5.1,GRAY,8)
    col(x,3,z,h-3,2.35,WOOD,2.08)
    for y in (h-11,h-5):
        col(x,y,z,1.8,2.75,BRASS,2.75)
    tim(x+side*5,h-3,z,26,3,3,TEAK)
    tim(x,h,z,5,2,5,BRASS)
    rod((x,h-16,z),(x+side*13,h-3,z),2.2,WOOD)
    lantern(x+side*14,h-5,z,.9,lit)

def well():
    m.group('hide_Moon_well')
    x,z=425,306
    disk(x,.58,z,25,23,'8e7c5f',12,'stone')
    for k in range(3):
        for j in range(12):
            a=(j+.5*(k%2))*TAU/12
            X,Z=x+sin(a)*15.1,z+cos(a)*15.1
            m.box(X,3.25+5.6*k,Z,7.85,5.47,5.68,pick(['8b8c79','857b6b','b8a988','9e9b87']),-a,'stone')
            if k==2:m.box(X,18.9,Z,7.86,2.57,7.45,'cec3a5',-a,'stone')
    disk(x,14,z,13,13,'306270',14,'water')
    for s in (-1,1):
        tim(x+s*19,25,z,3.7,50,4.4,WOOD)
        rod((x+s*19,35,z),(x+s*19,47,z-8),3,TEAK)
        rod((x+s*19,35,z),(x+s*19,47,z+8),3,TEAK)
        tim(x+s*19,47,z,4,3,24,TEAK)
    tim(x,49,z,48,4,25,WOOD)
    roof(x,53,z,54,38,16,tile_blue,.68,False,True)
    m.tube((403,33,z),(450,33,z),2.2,TEAK,8,None,'wood')
    tim(450,37,z,2.6,9.5,3.2,MAROON)
    tim(453,42,z,9,2.8,2.5,TEAK)
    for j in range(7):
        m.tube((x-5+j*1.5,33,z),(x-3.6+j*1.5,33,z),3.3,'bc8b54',8,None,'wood')
    col(x,16,z+2.5,18,.75,'bb8751')
    # little stave bucket
    col(456,0,315,11,6,TEAK,7)
    disk(456,11.1,315,6.4,6.4,'336776',8,'water')
    for i in (3,9):col(456,i,315,1,6.4+i*.09,DARK)
    for a in (-1,1):col(456+6*a,9,315,7,.8,WOOD)
    tim(456,16,315,12,1,2,TEAK)

def mill():
    m.group('hide_Spillway')
    # Stone footings supporting a twin trestle and raised wooden flume.
    for z in (248,278):
        for a in (512,550):
            brick(a,-15,z,8,19,7,'81796c',7,.79)
            tim(a,16,z,5,31,5,WOOD)
            for y in (5,8,27):tim(a,y,z,6.1,1.4,6.2,BRASS if y==8 else MAROON)
        rod((512,5,z),(548,28,z),4.6,TEAK)
        tim(532,30,z,44,4.6,5,WOOD)
        if z<268:
            for X in (511,539):
                tim(X,38,z,4.6,82,4.6,WOOD)
                rod((X,61,z),(X-12,79,z),3,TEAK)
                rod((X,61,z),(X+12,79,z),3,TEAK)
    for i in (-1,1):
        rod((550,27,263+15*i),(559,0,263+15*i),3.2,WOOD)
    m.tube((551,28,241),(551,28,285),2.87,WOOD,10,None,'wood')
    rod((485,83,249),(574,78,249),12.2,WOOD,2.8)
    for s in (-1,1):
        rod((485,85,249+s*6),(575,80,249+s*6),2.34,TEAK,6)
    rod((485,85,249),(574,80,249),10.4,'61b8b4',1.8,'water')
    for X in (495,510,525,540,555):
        tim(X,84-(X-485)*.056,249,1.8,6.3,16,MAROON)
    # Cascading bands of water pour over the paddles.
    for i in range(7):
        a,b=(575+rr(-2,2),81,244+i*1.55),(598+rr(-2,3),-11,247+i*2)
        P=a
        color=pick(['55b9b7','70cdca','98e1d2'])
        for j in range(1,7):
            r=j/6
            Q=(a[0]+(b[0]-a[0])*sqrt(r),81-92*r,lerp(a,b,r)[2])
            rod(P,Q,1.78,color,2.1,'falls')
            P=Q
        m.ell(b[0],-11,b[2],rr(3,6),rr(1,3),rr(3,6),'cff9e1',6,3,'water')
    for _ in range(32):
        X,Y,Z=rr(526,578),rr(-11,-7),rr(250,275)
        bulb(X,Y,Z,rr(.38,1.7),'a0e5d4','water',4)
    m.group('wheel')
    def wp(a,r,t):
        return (551+r*cos(a),28+r*sin(a),263+t)
    for j in range(32):
        a,b=j*TAU/32,(j+1)*TAU/32
        for s in (-1,1):
            for r,w,c in [(39,4.3,TEAK),(36.4,1.5,WOOD),(16.5,2.1,'aa6232')]:
                rod(wp(a,r,s*9),wp(b,r,s*9),w,c)
            if j%2==0:
                rod(wp(a,3,s*9),wp(a,39,s*9),2.8,WOOD)
                for r in (16.5,39):bulb(*wp(a,r,s*11.35),1.15,GOLD,'gold')
        if j%2==0:
            for r,c in [(39.7,'af6533'),(37.1,'8c4829')]:
                for k in (-1,1):
                    A,B,C,D=wp(a+k*.024,r-1.92,-11),wp(a+k*.024,r-1.92,11),wp(a+k*.024,r+1.92,11),wp(a+k*.024,r+1.92,-11)
                    m.quad(A,B,C,D,c,'wood')
            rod(wp(a,41.15,-11),wp(a,41.15,11),1.72,BRASS)
    for s in (-1,1):
        m.tube((551,28,263),(551,28,263+s*11),7.7,MAROON,12,None,'wood')
        m.tube((551,28,263+s*11),(551,28,263+s*13),6.4,GOLD,12,None,'gold')


# --------------------------- orchard and grove -----------------------------
# Grounded, sculpted canopies. A tree is a family of asymmetrical branch
# tips. Each carries loose clouds of leaf clumps with individually lit edges.
palettes={
 'pine':('153d37','205240','2c7553','509657','86ac5a','b3ce6b'),
 'mint':('194443','246155','2d8565','52a063','8bbc5b','cbe881'),
 'tea': ('214f3c','376238','597e3c','78a041','a4c146','cee66f'),
 'pink':('863543','aa475d','d36275','f98791','ffb5ac','ffe5ca'),
 'jade':('17414e','205452','216963','3a8a6c','74ae68','92ca6c'),
 'red': ('722c35','9f3631','bf4927','e7662a','fc8d37','ffb857'),
 'gold':('793b20','984c26','c86d28','ea9a31','fbc349','ffe487')
}

def canopy(x,y,z,r,p,L=0,dim=0):
    # Retain the original wind, growth and blossom draws on the map RNG,
    # while each new leaf fan grows from its own local seed. This keeps all
    # later trees, stones, petal drifts and props fixed across detail levels.
    q=pick([6,7,8]) if L<2 else 6
    rr(-1.,1.)
    yr=r*rr(.46,.79)
    zr=r*rr(.62,.91)
    for _ in range(3*q):rng.random()
    if L>=2:
        for _ in range(q):ri(2,4)
    else:
        for _ in range(q):rng.random()
        ri(0,1)
        for _ in range(q):
            ri(1,2)
            if L==0 and ri(0,1):
                for _ in range(3):
                    rng.random()
                    rng.random()
                    ri(3,5)
        if L==0:
            for _ in range(7):
                ri(0,q-1)
                for _ in range(3):rng.random()
                ri(3,5)
    key=next(k for k,v in palettes.items() if v==p)
    near=79<z<891 and -45<x<1375
    if not near:
        detail=-1 if L>=2 else 0
    elif L>=2 and z>716:
        # The last two ranks of the south wood become the *near* plane
        # when looking up the bridle path from the ferry.
        detail=1
    elif L==0:
        detail=3
    elif L==1:
        detail=2 if (y<56 or key in ('gold','pink','red')) and r>12 else 1
    else:
        detail=0 if z<128 or z>706 or r<12 else 1
    orchard.crown(m,x,y,z,r,yr,zr,key,detail,dim)

def tree(name,x,z,height,pal,L=0):
    if name:m.group('hide_'+name)
    p=palettes[pal]
    H=height
    r=H*rr(.33,.49)
    a=(x,0,z)
    b=(x+rr(-1,1)*H*.046,H*.28,z+rr(-.05,.06)*H)
    c=plus(b,(rr(-.055,.066)*H,H*.25,rr(-.026,.022)*H))
    if L<2:
        for _ in range(4):rng.random()
    if 96<z<780 and -44<x<1360:
        orchard.trunk(m,a,b,c,H*.059,pal)
    else:
        m.tube(a,b,H*.059,WOOD,7,H*.041,'wood')
        m.tube(b,c,H*.042,'633634',6,H*.027,'wood')
    for j in range(6 if L<2 else 4):
        t=rr(-.19,.19)+j*2.4
        span=r*rr(.41,.76)*(1-j*.063)
        v=(x+span*cos(t),H*(.525+.052*j)+rr(-4,5),z+sin(t)*span*.89)
        e=(x+.77*span*cos(t),v[1]-.126*H,z+sin(t)*span*.73)
        u=lerp(b,c,min(1.,j*.25))
        if L<2:
            m.tube(u,e,H*.022,WOOD,6,H*.014,'wood')
            m.tube(e,v,H*.015,TEAK,5,H*.009,'wood')
        rad=r*rr(.42,.72)
        canopy(*v,rad,p,L,1 if j<2 else 0)
        if L<2:
            for k in (-1,1):
                X,Y,Z=plus(v,(cos(t+k)*rad*.74,rr(-.15,.38)*rad,sin(t+k)*rad*.72))
                canopy(X,Y,Z,rad*rr(.38,.68),p,min(L+1,2))
    canopy(x,H*.835,z,r*.72,p,L)
    if L==0:
        for i in range(13):
            t=rr(0,TAU)
            d=rr(.46,.86)*r
            canopy(x+cos(t)*d,H*rr(.62,.87),z+sin(t)*d*.81,r*rr(.18,.32),p,1)
        if pal in ('pink','red','gold'):
            for _ in range(86):
                X,Z=x+rr(-r*1.13,r*1.38),z+rr(-r*.43,r*1.27)
                if sides(Z)[0]<X<sides(Z)[1]:continue
                disk(X,rr(.57,.7),Z,rr(.59,1.87),rr(.39,.89),p[ri(2,5)],4,'solid',.3)

def bamboo(x,z,H,n=8):
    # Jointed stalks and fan-shaped leaf sprays.
    for j in range(n):
        root=(x+rr(-21,21),0,z+rr(-15,15))
        top=plus(root,(rr(-18,18),H*rr(.65,1.12),rr(-9,7)))
        m.tube(root,top,rr(1,1.65),pick(['688f3f','91a446','488452']),5,.71,'wood')
        for k in range(7):
            t=(k+1)*.125
            p=lerp(root,top,t)
            m.tube(p,lerp(root,top,t+.009),1.34,'476640',5,None,'wood')
            if k<2 or ri(0,4)==0:continue
            s=(-1)**(k+j)
            q=plus(p,(s*rr(10,25),rr(5,13),rr(-8,8)))
            rod(p,q,.72,'6e8442',mat='leaf')
            if k%2==0:orchard.bamboo_spray(m,p,q)
            for l in range(7):
                U=lerp(p,q,rr(.24,1))
                V=plus(U,(s*rr(3,14),rr(-10,5),rr(-7,6)))
                pennant(U,V,rr(.8,1.96),pick(['26634b','538d42','4e9b55','8caf4a','aac950']),'leaf')

def bush(x,z,r,pal='tea'):
    p=palettes[pal]
    canopy(x,r*.36,z,r*.83,p,1,1)
    for j in range(5):
        a=j*TAU/5
        canopy(x+r*.6*cos(a),r*rr(.22,.59),z+r*.48*sin(a),r*rr(.33,.59),p,1)

def grass(x,z,h,flower=False):
    colours=['fff1af','ffd32e','ff8658','fff4e5','e499aa']
    for j in range(ri(5,8)):
        a=j*2.42
        U=(x+rr(-2,2),.18,z+rr(-1.8,1.8))
        V=(U[0]+h*cos(a)*.56,h*rr(.52,1.1),U[2]+h*sin(a)*.56)
        pennant(U,V,h*.157,pick(['48934e','64a143','8db459','b6cb59','809536']),'grass')
    if flower:
        c=pick(colours)
        for i in range(ri(1,3)):
            X,Z=x+rr(-4,4),z+rr(-2,2)
            y=h*rr(.78,1.46)
            m.tri((X-.54,0,Z),(X+.54,0,Z),(X+.12,y,Z),'528543','grass')
            for j in range(5):
                a=TAU*j*.2
                pennant((X,y,Z),(X+2*cos(a),y+.86,Z+1.86*sin(a)),.72,c,'grass')
            m.tri((X-.8,y+.8,Z),(X+.85,y+1,Z),(X,y+.88,Z+1),'ffbc3e','grass')
    orchard.meadow(m,x,z,h,flower,colours.index(c) if flower else 0)

def cliff(x,z,r,h,y=-3):
    layers=[(0,1),(.46,.89),(.82,.76),(1,.55)]
    c=pick(['696e67','66736f','637875','636b71','777b6b','75776b'])
    start=rr(0,1)
    off=rr(-.29,.26)*r
    for k,(t,w) in enumerate(layers):
        row=ring(x+off*t,y+h*t,z,r*w,r*w*.72,8,start+t*.35)
        row=[(a+rr(-r*.11,r*.11),b+rr(-.08,.04)*h,d+rr(-r*.08,r*.08)) for a,b,d in row]
        if k:
            for j in range(8):
                color=mix(c,'495a51',.39) if k==1 else mix(c,'a8ad7d',.28*k-.35)
                m.quad(prev[j-1],prev[j],row[j],row[j-1],tint(color,rr(.81,1.1)),'stone')
        if k==3:orchard.cliff_vines(m,prev,row,x,z,r)
        prev=row
    m.face(row,pick(['778247','638545','658151','78945e']),'stone')

def forest():
    m.group('mountains')
    for j in range(4):
        for x in range(-535,1930,103):
            z=-451+115*j+rr(-23,26)
            a,b=sides(z)
            if a-61<x<b+61:continue
            cliff(x,z,rr(80,159),rr(140,284)-j*37)
    for a,b in [(-505,410),(761,1811)]:
        for x in range(a,b,121):
            cliff(x,933,rr(86,134),rr(79,126))
    for x in (-292,-122,1522,1730):
        for z in range(-62,936,104):
            if abs(z-351)>91:cliff(x,z,rr(82,144),rr(62,175))
    m.group('northwoods')
    for z in (-69,12,72):
        for x in range(-145,1452,52):
            if 473<x<711:continue
            tree('',x+rr(-16,13),z+rr(-16,18),rr(94,161),pick(['pine','jade','jade','mint','tea','pine','gold']),2 if z<60 else 1)
    m.group('framing_copses')
    for x in (-211,-117,-33,1390,1473,1580):
        for z in range(108,793,67):
            if abs(z-370)>71:
                tree('',x+rr(-9,9),z+rr(-15,15),rr(89,162),pick(['jade','pine','mint','tea']),2)
    for k in range(2):
        m.group('hide_south_grove'+str(k))
        for x in range(-83,1420,51):
            if 446<x<778:continue
            tree('',x+rr(-12,11),742+69*k+(41 if 170<x<500 else 0)+rr(-25,24),rr(64,123),pick(['jade','pine','tea','mint','gold']),2)
    for j,(x,z,h,pal) in enumerate([
            (53,193,147,'pine'),(147,141,138,'mint'),(414,143,118,'jade'),
            (107,260,123,'pink'),(58,262,81,'mint'),(439,238,93,'gold'),
            (803,217,114,'pink'),(1065,232,104,'jade'),(1262,193,126,'tea'),
            (1329,246,119,'red'),(754,102,119,'mint'),(61,519,84,'gold'),
            (242,595,81,'tea'),(461,577,85,'gold'),(458,506,70,'pine'),
            (1259,583,98,'mint'),(1032,705,83,'red'),(1307,536,72,'gold'),
            (147,741,120,'pine'),(865,674,69,'tea'),(366,735,110,'mint'),
            (724,682,78,'gold'),(1171,92,157,'pink'),(475,79,148,'pine')]):
        tree('orchard_%02d'%j,x,z,h,pal,0 if j<11 or j in [13,15] else 1)
    m.group('hide_bamboo')
    for X,Z,H,n in [(32,278,120,6),(106,174,145,8),(476,169,127,10),
                    (726,137,116,7),(780,125,138,9),(1090,174,142,7),
                    (358,688,97,6),(809,662,89,5),(1283,458,88,5)]:
        bamboo(X,Z,H,n)
    m.group('hedgerows')
    for X,Z,R in [(61,269,21),(156,194,27),(132,244,21),(140,264,15),(31,332,25),
                  (455,215,21),(487,212,13),(805,222,10),(818,294,13),(763,290,12),
                  (1022,269,13),(1071,261,21),(1263,254,15),(1278,296,18),
                  (1311,296,21),(68,434,26),(147,449,15),(429,512,17),(488,499,36),
                  (437,476,12),(925,454,14),(981,457,17),(1092,455,12),(1258,524,18)]:
        bush(X,Z,R,pick(['mint','pine','tea']))
    for X,Z in [(52,269),(389,204),(441,176),(456,206),(732,226),
                (826,129),(1055,176),(1092,208),(1250,173),(1277,244),
                (100,501),(464,631),(1274,578),(35,455),(72,469),(461,498)]:
        cliff(X,Z,rr(22,35)*(.60 if X==732 else 1),rr(25,61))
    m.group('bank_and_meadow')
    for z in range(-41,799,13):
        for s,X in zip((-1,1),sides(z)):
            for _ in range(2):
                if not 323<z<417:grass(X+s*rr(2,8),z+rr(-4,6),rr(4,12),ri(0,5)==0)
            if not 141<z<662 and ri(0,3)==0:bush(X+s*9,z,rr(7,12),'tea')
    for _ in range(225):
        x=rr(22,1364)
        if 472<x<748:continue
        z=(rr(295,333) if ri(0,1) else rr(421,446))+sin(x*.024)*5
        if 214<x<338 and z<345 or 887<x<998 and z<340:continue
        for i in range(ri(2,5)):
            grass(x+rr(-6,6),z+rr(-5,6),rr(3,10),i==0 and ri(0,3)==1)
    for X,Z in [(85,278),(120,299),(169,263),(345,231),(379,278),(469,289),
                (724,311),(848,314),(855,274),(1034,300),(1222,304),(804,514),
                (749,522),(441,455),(506,507),(931,452),(1313,434)]:
        for _ in range(18):
            grass(X+rr(-16,16),Z+rr(-9,8),rr(6,12),ri(0,1))


# --------------------- homes, workshops, harvest ---------------------------
def fence(a,b,z,h=24):
    N=ceil((b-a)/12)
    for i in range(N+1):
        X=a+(b-a)*i/N
        Y=h*rr(.83,1.)
        if i%4==0 or i==N:
            tim(X,(h+3)*.5,z,4.4,h+3,4.3,WOOD)
            tim(X,h+3,z,5,2,5,TEAK)
            for d in (5,h*.64):tim(X,d,z,4.9,1.1,4.6,'d39648')
        else:
            v=rr(-.5,.7)
            rod((X,.1,z),(X+v,Y,z),3.27,pick(['8f502e','a86032','9a5937']))
            col(X+v,Y,z,2.7,2,'d3a361',.12,5)
    for y in (6,h*.68):
        tim((a+b)*.5,y,z-1.4,b-a,2.92,2.6,WOOD)
        tim((a+b)*.5,y+1.47,z-1.4,b-a,.58,2.7,'c67e41')

def pot(x,z,h=14,flowers=True,c='af5835'):
    # Glazed earthenware belly, base, extended lip and dark inner mouth.
    scale=h/14.
    for lo,hi,u,v,color in ((0,1.9,5.4,5.5,DARK),(1.9,6.5,5.5,8.7,c),(6.5,10,8.7,8.1,c),
                            (10,12,8.1,6.3,mix(c,IVORY,.23)),(12,13.7,6.3,6.56,c),
                            (13.7,14.6,7.18,7.14,mix(c,IVORY,.36))):
        col(x,lo*scale,z,(hi-lo)*scale,u*scale,color,v*scale,10,'solid')
    disk(x,14.71*scale,z,6*scale,6*scale,DARK)
    if not flowers:return
    p=pick(['gold','pink','red'])
    for i in range(12):
        a=TAU*i/12
        X,Z=x+sin(a)*rr(3,9)*scale,z+cos(a)*rr(3,8)*scale
        Y=h+rr(5,14)
        pennant((x,h,z),(X,Y,Z),2.6,pick(['387840','4d8c45','849f32','a7bd40']),'leaf')
        if i%2==0:
            for j in range(5):
                b=j*TAU/5
                pennant((X,Y,Z),(X+cos(b)*3,Y+1.12,Z+sin(b)*2.8),1.13,palettes[p][ri(3,5)],'leaf')
            bulb(X,Y+.96,Z,1.,'ffcf52')

def crate(x,z,y=0,w=24):
    tim(x,y+w*.34,z,w,w*.68,w*.78,'95502d')
    for i in (-1,1):
        tim(x+i*w*.46,y+w*.34,z,1.9,w*.69,w*.84,TEAK)
        tim(x,y+w*.34+i*w*.299,z,w,2,w*.85,'cd8345')
    rod((x-w*.41,y+1,z+w*.42),(x+w*.44,y+w*.6,z+w*.42),2.63,TEAK)
    for i in (-1,0,1):tim(x+i*w*.26,y+w*.68,z,1,w*.07,w*.7,WOOD)

def racks(x,z):
    for s in (-1,1):
        for k in (-1,1):
            rod((x+s*19,0,z+k*12),(x+s*19,35,z+k*3),2.,TEAK)
    for i in range(3):
        Y=12+i*10
        Z=z+10-i*8
        tim(x,Y-1,Z,45,2.5,14.4,'a96c31')
        for s in (-1,1):tim(x,Y+1,Z+6.9*s,47,1.9,1.69,'d6a554')
        for j in range(24):
            X=x-20+j*1.71
            tim(X,Y,Z,1.53,.7,13.6,pick(['d09b4a','c88a42','d69c41']))
            for k in range(3):
                p=(X,Y+.48,Z+rr(-4.2,4.3))
                q=plus(p,(rr(-3,3),rr(.66,2.6),rr(-2,3)))
                pennant(p,q,rr(.63,1.43),pick(['598841','d09432','dfb834','9cba41','779b35','8b9b42']) if i else 'edd378','leaf')
                if k==0 and i:bulb(*q,.71,pick(['fff5ba','ffcb4f','a3b842']),n=4)

def direction_sign():
    m.group('hide_East_waymark')
    x,z=1153,319
    brick(x,0,z,4.9,4,5.4,GRAY)
    tim(x,28,z,3,54,3.4,WOOD)
    tim(x,49,z+1,30,12,3,TEAK)
    m.box(x,49,z+2.75,27.7,9.9,.61,'deb06b')
    tim(x,49,z+3.3,17,1.86,.72,MAROON)
    for s in (-1,1):
        rod((x+9,49,z+3.3),(x+4,49+3.48*s,z+3.3),1.41,MAROON)
        bulb(x+s*12.2,49,z+3.5,.6,WOOD)
    post(1184,319,75,1)
    for a in [1138,1163,1193]:grass(a,319,rr(6,11),True)
    # Outside the map, twin village gateposts and a red tassel knot.
    for s in (-1,1):
        Z=375+68*s
        brick(1359,0,Z,10,6,11,STONE)
        col(1359,6,Z,79,4.9,RED,4,10)
        for y in (13,70):col(1359,y,Z,3,5.3,BRASS)
        bracket(1359,75,Z)
        lantern(1349,78,Z,.94)
    for Y,W,C in [(77,5,WOOD),(81,3,TEAK),(86,4,RED)]:
        tim(1359,Y,375,14,W,166,C)
    roof(1359,90,375,51,181,21,tile_jade,.61,False,True)

def scarecrow(x,z):
    col(x,0,z,45,1.6,TEAK)
    rod((x-16,34,z),(x+16,34,z),2,'d2a456')
    # Indigo patched robe with a straw fringe and a tied sash.
    for s in (-1,1):
        m.tube((x+s*4,33,z),(x+s*12,30,z),3.83,'395866',7,4.89)
        for j in range(3):
            t=(x+s*12,31+j*1.6,z)
            rod(t,plus(t,(s*rr(4,8),rr(-3,2),.7)),.8,'eeb449')
    col(x,19,z,15,9,'396268',5.9)
    col(x,26,z,2,7.7,MAROON,7.4)
    for j in range(8):
        a=j*TAU/8
        p=(x+cos(a)*7,20,z+sin(a)*7)
        rod(p,plus(p,(rr(-1,1),rr(-5,-3),1)),1.1,'e6b957')
    bulb(x,40,z,5.9,'ebb758',n=8)
    for s in (-1,1):bulb(x+2.2*s,40,z+5.1,.74,DARK)
    col(x,44,z,2,12.6,'c48131',11.8,12)
    col(x,46,z,8,11.8,'e8b447',1,12)
    col(x,36,z,2.8,6.12,RED)
    pennant((x+2,36,z),(x+18,30,z+2),2.86,RED,'leaf')

def fields():
    m.group('autumn_rice')
    # Flooded plots with separate dark earthen levees and rows of bowed ears.
    for k in range(3):
        x,z=838+k*126,486
        m.box(x+61,-.31,z+83,123,1.56,174,'99704a','stone')
        for s in (-1,1):
            m.box(x+61+s*60,1.4,z+83,4.3,4,174,'998445','stone')
            m.box(x+61,1.4,z+83+s*86,123,4,5,'a18542','stone')
        for j in range(13):
            X=x+j*8.82+8
            m.box(X,.68,z+82,7.6,1.9,165,'bd8e33','grass')
            for i in range(25):
                Z=z+2+i*6.68
                V=rr(11,19)+2.6*sin(X*.12+Z*.037)
                for _ in range(3):
                    a=(X+rr(-3.6,3.6),1,Z+rr(-3,3))
                    b=plus(a,(rr(-6,6),V*rr(.7,1),rr(-6,6)))
                    pennant(a,b,rr(1.22,2.25),pick(['d0a236','c79b39','d8af3c','e0ad24','eda534','a8a938']),'grass')
                p=(X+rr(-2,2),1,Z+rr(-2.6,3))
                q=plus(p,(rr(1,5),V,rr(1,4)))
                pennant(p,q,1.29,'d6aa3e','grass')
                for s in (-1,1):
                    tip=plus(q,(s*rr(3,6),rr(-4,-2),rr(-2,3)))
                    grains=pick(['ffca4b','ffde71','fcdc65','eaa03f'])
                    pennant(q,tip,rr(1.83,2.62),grains,'grass',.86)
                    pennant(lerp(q,tip,.26),plus(tip,(s*1.4,-3,.76)),1.2,mix(grains,'ffa836',.47),'grass')
    for x in (951,1102):scarecrow(x,541)
    for x,z in ((921,451),(1154,450)):
        crate(x,z,0,22)
        for j in range(9):
            bulb(x+rr(-8,8),15.7+rr(-1,1.4),z+rr(-5,5),2.3,pick(['e49b33','e8832a','db6a2e']))
    pot(1188,457,13,False,'3c7170')
    m.group('root_vegetables')
    for z in (516,596):
        for i in range(4):
            Z=z+i*15
            brick(340,-.1,Z,68,3.6,8.6,'895132',12,.97)
            for j in range(10):
                X=282+j*12.77
                bulb(X,4,Z,3.15,'f1812a')
                for k in range(7):
                    a=k*2.4
                    pennant((X,5,Z),(X+sin(a)*6.6,rr(7,13),Z+cos(a)*6.4),2.53,
                            pick(['518439','87b63f','48843d','9cc757']),'leaf')
        fence(264,413,z-12,12)

def yard():
    m.group('Ahe_yard')
    fence(102,181,217)
    fence(354,494,221)
    for x,z,h in ((176,214,12),(210,216,15),(224,224,9),(323,217,11),(342,220,14),(352,214,11)):
        pot(x,z,h,True,pick(['558688','c06534','9c4931']))
    m.group('Ahe_racks')
    racks(370,251)
    m.group('Ahe_yard')
    crate(417,217,0,21)
    pot(397,218,13,False,'618388')
    # Split logs and planks stacked beside the medicine racks.
    for i in range(3):
        for j in range(4-i):
            X=126+8*j+4*i
            Y=4+i*7
            m.tube((X,Y,210),(X,Y,231),3.89,WOOD,8,None,'wood')
            m.tube((X,Y,231),(X,Y,231.56),3.37,'d39b57',8,None,'wood')
    m.group('hide_Lamplight')
    post(201,311,76,1)
    m.group('Courtyard_walls')
    fence(727,861,286,20)
    fence(1001,1099,274)
    fence(106,239,482,19)
    for x,z in ((125,622),(175,628),(186,633),(1131,252),(1237,245),(1035,261),(888,251)):
        pot(x,z,ri(10,17))
    crate(1210,253,0,18)
    pot(1209,243,16,False,'59878a')
    # A pinched bell and a pair of gold charms on the pavilion fence.
    for x in (750,839,1086):
        col(x,16,285 if x<900 else 274,4,2.76,GOLD,1.56,6,'gold')
    direction_sign()
    fields()



def wild_edges():
    # Irregular moss and stepping stones on both secluded fishing paths.
    m.group('Stream_fringes')
    for a,b,rad in [(731,228,16),(805,224,9),(1066,209,15),(1265,248,15),
                    (389,198,17),(448,180,23),(65,254,23),(438,478,10),
                    (493,502,17),(452,605,22),(459,526,17),(106,264,16)]:
        disk(a,.111,b,rad*1.36,rad*1.2,'85a64e',11,'solid',.22)
        disk(a,.119,b,rad*1.18,rad,'67823f',8,'solid',.19)
        for i in range(18):
            t=rr(.14,3.2)
            X,Z=a+cos(t)*rad*rr(.41,1.18),b+sin(t)*rad*rr(.51,1.15)
            if i%4:grass(X,Z,rr(2.7,8.5),i%5==0)
            else:pebble(X,Z,rr(3.,6.4),.14,pick(['778254','6d795f','84936f','97a279']))
    for X,Z in [(439,179),(1280,286),(445,463),(76,312),(269,478),(232,471),
                (475,531),(475,632),(793,637),(817,572),(1106,440),(774,480),
                (765,583),(138,472),(1081,242),(1088,264),(852,265),(818,249),
                (737,167),(705,195),(489,226),(730,226),(1259,325)]:
        for _ in range(18):
            grass(X+rr(-22,25),Z+rr(-11,13),rr(2.2,7.4),ri(0,7)==0)
    # Broken stone verges no higher than the ankle of the travelling hero.
    for a,b in [(164,359),(445,385),(813,380),(1049,358),(1203,390),(552,493),(733,544)]:
        for _ in range(13):
            X,Z=a+rr(-45,45),b+rr(-16,16)
            if sides(Z)[0]-11<X<sides(Z)[1]+11:continue
            brick(X,.28,Z,rr(2,7),rr(.42,1.2),rr(1.5,4.25),pick(['c0b08c','d5be91','d4bb84']),6,.84,'stone',.24)
    for X,Z in [(125,307),(959,328),(385,326),(849,308),(952,409),(857,247),
                (1174,294),(419,348),(501,564),(102,376),(957,318)]:
        pal=palettes['pink' if X<151 or 799<X<960 else 'gold']
        for _ in range(46):
            a,b=X+rr(-48,46),Z+rr(-18,28)
            disk(a,rr(1.13,1.36),b,rr(.4,1.36),rr(.32,.95),pal[ri(2,5)],4,'solid',.23)
    for _ in range(530):
        X,Z=rr(48,1330),rr(191,625)
        A,B=sides(Z)
        if A-12<X<B+12:continue
        for _ in range(4):
            x,z=X+rr(-12,12),Z+rr(-6,6)
            disk(x,rr(.115,.134),z,rr(.7,3.6),rr(.7,2.7),
                 pick(['66953e','7ea843','85a246','b9c765','c4c563','83984c']),5,'solid',.26)
    for X,Z,H in [(24,330,41),(503,478,16),(737,215,8),(739,281,13),
                  (1099,179,31),(1267,534,18),(819,627,18),(124,702,52)]:
        cliff(X,Z,H*.74,H)
    for X,Z in [(394,473),(999,478),(112,282),(730,253),(851,272),(1099,226),(1282,312)]:
        for i in range(12):grass(X+rr(-15,16),Z+rr(-8,8),rr(4,11),i%4==1)

def mill_works():
    # A raised, stone-lined channel runs from a rustic header tank tucked
    # behind the maple into the flume. The posts and sluice gate meet it.
    m.group('Millhouse')
    x,z=476,185
    for i in (0,1,2):
        m.box(x,2.5+i*5,z,60-i*2,5,63-i*2,'968f78','stone')
    tim(x,43,z,53,57,54,WOOD)
    for s in (-1,1):
        for i in range(8):
            tim(x+s*27,18+i*7.2,z,2.5,6.95,53,pick([WOOD,TEAK,'884729']))
            tim(x+24-i*6.8,43,z+s*27,6.42,54,2.45,pick([WOOD,'975433','a35834']))
        for k in (-1,1):tim(x+s*25,44,z+k*26,4.2,61,4.8,WOOD)
        tim(x,44+s*22,z+28,56,3.2,3.7,BRASS)
    tim(x,73,z,57,4.7,57,TEAK)
    roof(x,78,z,76,76,26,tile_jade,.32,False,True)
    for side in (-1,1):
        tim(486+side*6,85,228,2.4,6,51,TEAK)
        tim(486+side*6,73,223,2.8,22,2.8,WOOD)
        rod((486+6*side,51,212),(486+6*side,81,244),4.37,WOOD)
        tim(486+side*7,84,242,2.1,6.1,2,WOOD)
    tim(486,81,227,13.2,2.8,54,WOOD)
    m.box(486,84.2,228,10,1.9,53,'569f9f','water')
    tim(474,49,214,23,20,2,DARK)
    for i in range(5):tim(464+i*5,49,216,1.3,20,1.4,'b07643')
    lantern(498,68,218,.67)
    # Spring source and a short two-level cascade to the north.
    m.group('Header_falls')
    for X,Z,w,h in [(534,18,69,57),(637,20,61,49),(580,-14,71,49),
                    (572,9,46,36),(510,47,42,37),(633,41,56,27),
                    (516,52,21,21),(650,64,26,26)]:
        cliff(X,Z,w,h,-14)
        for _ in range(3):
            canopy(X+rr(-14,14),h-13,Z+rr(-5,6),w*rr(.22,.43),palettes['jade'],1)
    for level in (0,1):
        x,z,y,width=(569,15,38,29) if not level else (570,49,11,43)
        for j in range(14):
            X=x+j*width/14
            Z=z+rr(-3,3)
            a=(X,y,Z)
            for k in range(1,6):
                b=(X+rr(-1,1),y-k*k*.965,Z+3*k)
                rod(a,b,width*.088,pick(['5fbabd','96d6cf','63b5b5','63abad']),2.47,'falls')
                a=b
            m.ell(a[0],a[1]-.2,a[2],rr(3,7),rr(1.8,4.7),rr(5,8),'bce9d6',5,3,'water')
    m.box(589,10,40,48,3,28,'51b7a7','water')


# ----------------- three terraces around the bridge hollow -----------------
# Ground follows the same fields as river/portraits/terrain.gd. Foundation
# stones, rigid frames and stair treads are laid after the terrain is lifted.
def terrace_y(x,z):
    import numpy as np
    def ramp(v):return np.clip(v,0.,1.)
    west=ramp((356.-z)/80.)*ramp((463.-x)/100.)
    east=ramp((364.-z)/90.)*ramp((x-765.)/112.)
    south=ramp((z-459.)/112.)*ramp((453.-x)/88.)
    return 21.6*np.maximum(west,east)+15.*south

def meadow_edge(s,y,z,L,R):
    """Split the bed at the folds of the village terraces. Subdivide only
    sloping corner patches so their bilinear blend follows the foot mesh."""
    xs=([-580,363,365]+list(range(377,453,12))+[453,463] if s<0
        else [1860,877]+list(range(865,765,-12))+[765])
    zs=[y]+[k for k in (274.,276.,356.,364.,459.,571.) if y<k<z]+[z]
    for v,w in zip(zs,zs[1:]):
        P=[(x,0,v) for x in xs]+[(L+(R-L)*(v-y)/(z-y),0,v)]
        Q=[(x,0,w) for x in xs]+[(L+(R-L)*(w-y)/(z-y),0,w)]
        for i in range(1,len(P)):
            m.quad(P[i-1],P[i],Q[i],Q[i-1],'9dbf60')

def lift_banks():
    import numpy as np
    fixed={'hide_Moon_well':7.3,'hide_South':15.,'hide_Lamplight':12.2,
           'Ahe_racks':21.,'hide_Ahe':21.6,'hide_Dyer':21.6,'hide_Wangshan_Pavilion':21.6}
    for (group,kind),batch in m.parts.items():
        p=np.frombuffer(batch.pts,dtype='<f4').reshape(-1,3)
        if group in fixed:
            p[:,1]+=fixed[group]
        elif group not in ('mountains','wheel'):
            p[:,1]+=terrace_y(p[:,0],p[:,2])
    for lamp in m.lights:lamp[1]+=float(terrace_y(lamp[0],lamp[2]))
    # Stone skirt beneath the rigid well and the rear of the potter's house.
    m.group('Well_curb')
    for k in range(2):
        for i in range(16):
            a=(i+k*.5)*TAU/16.
            m.box(425+22*sin(a),1.7+3.7*k,306+21*cos(a),8.7,3.65,6.4,
                  pick(['827e70','646961','9b967f']),-a,'stone')
    disk(425,7.65,306,24,22,'938574',16,'stone')
    m.box(108,10.7,578,142,9,94,'747468','stone')
    m.box(370,17,251,50,8,37,'88735c','stone')
    m.box(370,21,251,52,1.6,39,'bcb388','stone')

def flag(x,y,z,w,d,h,c,scar=True):
    # Broad sandstone flags, chipped edges, darker vertical face, worn lip.
    w,d=w*.5,d*.5
    t=min(w,d)
    a,b,f,g=[rr(.09,.45)*t for _ in range(4)]
    shape=[(-w+a,-d),(w-b,-d),(w,-d+b),(w,d-f),(w-f,d),(-w+g,d),(-w,d-g),(-w,-d+a)]
    top=[(x+u,y,z+v) for u,v in shape]
    m.face(top,c,'stone')
    for i in range(8):
        p,q=top[i-1],top[i]
        m.quad(p,q,plus(q,(0,-h,0)),plus(p,(0,-h,0)),tint(c,rr(.54,.81)),'stone')
    if scar:
        m.quad((x-w+g,y+.03,z+d),(x+w-f,y+.03,z+d),(x+w-f-1,y+.03,z+d-.55),
               (x-w+g+.5,y+.03,z+d-.47),mix(c,'fff6d0',.44),'stone')
        u=x+rr(-w*.7,w*.7)
        if ri(0,2)==0:
            m.tri((u,y+.07,z+d),(u+rr(.5,1.5),y+.07,z+d),
                  (u+rr(-2,3),y+.07,z+rr(-.4,.7)*d),tint(c,.64),'stone')
        for _ in range(ri(1,4)):
            disk(x+rr(-.72,.72)*w,y+rr(.04,.09),z+rr(-.6,.6)*d,
                 rr(.5,.2*w),rr(.25,.22*d),tint(c,rr(.84,1.13)),5,'stone',.34)

def stone_light(x,y,z,s=1):
    # Hexagonal path light with open sides, knotted cap and seedpod.
    for h,a,b,l,c in ((0,7.4,6.8,3,'686d62'),(3,5.9,5.2,2,'959578'),(5,3.9,3,9,'777b6d'),
                       (14,4.2,6.6,2,'888876'),(16,6.6,6.6,1.5,'b9b291'),
                       (27,8.4,8,1.7,'394e51'),(28.7,8.4,3.7,4.3,'537376'),
                       (33,3.5,2.7,2,GRAY),(35,2.1,.4,2.9,BRASS)):
        col(x,y+h*s,z,l*s,a*s,c,b*s,6,'stone')
    col(x,y+17*s,z,10*s,4.55*s,'ffba53',n=6,mat='glow')
    for p in ring(x,y+17*s,z,5.1*s,5.1*s,6):col(*p,10*s,.52*s,'69523e',n=4)
    for h in (18,25):col(x,y+h*s,z,.9*s,4.8*s,BRASS,n=6)
    bulb(x,y+36*s,z,1.75*s,'faca65','gold')
    m.light(x,y+22*s,z,'ffab51',42*s,.61)

def steps(x,z,n,step,width):
    m.group('stone_flight')
    rise=21.6/n
    for j in range(n):
        Z=z+step*(j+.5)
        Y=21.6-rise*j+.45
        half=width*.5+2.7*(j/n)**3
        seam=[-half,rr(-7,7),half] if j%2 else [-half,rr(-22,-12),rr(11,20),half]
        m.box(x,Y-2,Z,half*2,2.4,step,'827767','stone')
        for a,b in zip(seam,seam[1:]):
            flag(x+(a+b)/2,Y+rr(-.08,.09),Z,(b-a)-.37,step-.13,rise+1.1,
                 pick(['b9b7a0','d2bd99','b4ae94','c8bd9e','c0baa5']))
        for s in (-1,1):
            X=x+s*(half+3.8)
            flag(X,Y+2.3,Z,6.71,step-.25,6,pick(['85877b','949578','9a9b81','898e80']))
            for k in range(3):
                a,b=X+s*rr(3,10),Z+rr(-step*.47,step*.47)
                brick(a,Y-3,b,rr(1.6,4.5),rr(3,4.6),rr(1.1,3.1),
                      pick(['919556','808c4e','788b5b','a3a966']),6,.76,'stone',.22)
            for k in range(4):
                u,v=X+s*rr(4,10),Z+rr(-4,4)
                pennant((u,Y-2,v),(u+rr(-4,4),Y+rr(2,6),v+rr(-4,4)),1.25,pick(['7ca342','a4b946','588542']))
            for k in range(ri(2,5)):
                X1=X-s*rr(6,14)
                disk(X1,Y+.23,Z+rr(-step*.34,step*.34),rr(.5,1.5),rr(.4,1.1),
                     pick(['f9dd89','d89136','ffa093','edb843','ef7d5e']),5,'solid',.35)
            if j==0:
                stone_light(X+s*4,Y-1.4,Z-1,.75)
            if j==n-1:
                flag(X,Y+4,Z,9,10,7,GRAY)
                flag(X,Y+5.7,Z,10,11,1.8,'bcaf88')
                col(X,Y+5.7,Z,3.1,3.6,'968865',2.9,6,'stone')

def terrace_wall(x1,x2,z,y,height):
    # Dry joints and trailing thyme, with a thicker cap course.
    n=ceil((x2-x1)/16)
    h=height/3
    for k in range(3):
        widths=[x1]+[x1+(x2-x1)*(i+rr(-.1,.1)+(.35 if k%2 else 0))/n for i in range(1,n)]+[x2]
        for a,b in zip(widths,widths[1:]):
            X=(a+b)/2
            flag(X,y+(k+1)*h,z-k*.37+rr(-.65,.65),b-a-.22,9,h-.15,
                 pick(['8c8f7c','787e75','858474','a29d81','74786d','9b9279']),False)
            if k==2:
                flag(X,y+height+1.9,z-.6,b-a-.4,11,1.92,pick(['aaa68b','adad8e','98a079']))
                if ri(0,1):
                    for j in range(5):
                        U=X+rr(-5,5)
                        V=y+height+rr(1.9,3.2)
                        disk(U,V,z+rr(-4,3),rr(1.6,4.4),rr(1,3),pick(['657938','84a244','a0bd45']),6,'grass',.22)
                        pennant((U,V,z+3.6),(U+rr(-3,3),V-rr(3,10),z+6.9),2.26,
                                pick(['68913c','4c8041','91ac3b']))

def stone_ways():
    m.group('land_Slate')
    # Pavers trail off into sand from each end of the red bridge, then pick
    # up again on the opposite bank. Gaps expose the clay below.
    for a,b in ((90,509),(719,1310)):
        for j in range(3):
            X=a+rr(-6,21)
            while X<b-10:
                w=rr(13,23)
                X+=w*.5
                Z=373+4*sin(X*.038)+3*cos(X*.024)+11*(j-1)+rr(-1.4,1.4)
                if X<505 or X>725:
                    strength=max(0,1-min(abs(X-510),abs(X-720),abs(X-955),abs(X-268))*.013)
                    if rr(0,1)<strength*.76+(.18 if j==1 else .045):
                        flag(X,rr(.57,1.3),Z,w-.5,rr(7.4,10.8),1.9,
                             pick(['cbb692','bab397','c8b186','c9ba99','bba588']))
                    else:
                        for i in range(3):
                            brick(X+rr(-6,6),.19,Z+rr(-3,3),rr(1,4),.38,rr(1,2.8),
                                  pick(['ccaf80','cab184','d6bc88']),6,.85,'stone',.25)
                X+=w*.5+rr(.3,1.3)
    for X,Z in [(266,248),(265,263)]:
        for s in (-1,1):
            flag(X+s*15,22.9,Z,28.7,13,3,pick(['b3b3a1','d6c5a8','cdbb99']))
    steps(268,276,10,8,60)
    steps(952,274,9,10,66)
    steps(1125,274,9,10,36)
    for X in (1124,1141,1158,1175):
        flag(X,22.74,265,16.6,15.5,2,'c1b39a')
    m.group('hide_Mosswall')
    for a,b,z,y,h in [(97,172,271,15,18),(305,388,272,15,15),(737,861,283,0,9),
                      (866,908,279,12,18),(991,1103,279,12,19),(1212,1255,273,15,14),
                      (265,420,498,1,12),(96,224,485,1,12)]:
        if a==737:
            for j in range(6):
                u=a+j*20
                terrace_wall(u,u+20,z,float(terrace_y(u,z))-4,h)
        else:terrace_wall(a,b,z,y,h)



# ------------------------ old towpath and spring ---------------------------
towpath=[(508,407),(528,425),(550,444),(567,472),(575,506),
         (566,531),(543,565),(534,598),(530,624)]
spring_lane=[(691,309),(681,280),(696,251),(676,215),(671,184),(678,143)]
garden_lane=[(275,422),(252,476),(245,516),(229,541),(208,575),(218,616),
             (236,646),(269,671),(330,673),(395,670),(416,677),(475,674),
             (508,655),(530,624)]

def footpath(path,r,colour):
    # The continuous underpainting is fanned at the bends so thin gaps never
    # reveal the grassy substrate. Slate, broken chips and moss break the line.
    m.group('land_Laneways')
    for i,((x,z),(u,v)) in enumerate(zip(path,path[1:])):
        length=hypot(x-u,z-v)
        ax,az=(u-x)/length,(v-z)/length
        n=ceil(length/10.9)
        for j in range(n):
            h=(j+.5)/n
            X=x+(u-x)*h
            Z=z+(v-z)*h
            t=r*rr(.94,1.14)
            disk(X,.243+rr(0,.041),Z,t,t,pick(colour),9,'solid',.12)
            for s in (-1,1):
                dx=t*rr(.71,.97)*s
                a,b=X-az*dx,Z+ax*dx
                for k in range(2):
                    disk(a+rr(-3,3),rr(.31,.41),b+rr(-3,3),rr(.7,3.1),rr(.6,2.25),pick(['a6ac4f','9f9956','b5a964','98aa52']),6,'solid',.27)
                if ri(0,3)==0:grass(a,b,rr(3,7),ri(0,4)==2)
                if ri(0,4)==1:brick(a,.2,b,rr(1.8,4.2),rr(1,3),rr(1.2,2.6),'828361',6,.88,'stone',.18)
            if ri(0,4):
                shift=rr(-r*.31,r*.31)
                a,b=X-az*shift,Z+ax*shift
                brick(a,.25,b,rr(.53,.84)*r,rr(.65,1.15),rr(3.7,6.2),
                      pick(['c6bb96','afa589','a5a088','c3af8d','b8ab85']),7,.91,'stone',.14)
                disk(a,1.44,b,1.7,1.1,'d7c9a0',4,'stone',.24)

def prayer_cord(p,q,dip,number,colors):
    prior=p
    for j in range(1,number+1):
        a=j/number
        end=plus(lerp(p,q,a),(0,-sin(a*pi)*dip,0))
        rod(prior,end,.66,'c89c5d')
        if j<number:
            x,y,z=end
            tim(x,y-1,z,.98,3,.83,'884433')
            tip=rr(6,13)
            c=pick(colors)
            for k in range(3):
                h=tip*k/3
                X=x+sin(h*.37)*.73
                U=x+sin((h+tip/3)*.37)*.73
                Z=z+h*.42
                V=z+(h+tip/3)*.42
                m.quad((X-1.62,y-h,Z),(X+1.62,y-h,Z),(U+1.61,y-h-tip/3,V),(U-1.61,y-h-tip/3,V),c,'leaf')
            tim(x+.55,y-3,z+1.88,1.2,1,.46,'ffdc75')
        prior=end

def spring():
    m.group('Listening_Spring')
    # A lantern shrine facing the broken basalt crest. Four jade petals
    # flank the gilded bronze mirror, reflected by the pool on its left.
    x,z=677,104
    for X,Z,w,h in [(690,55,58,53),(655,81,26,25),(727,78,29,53),(666,69,33,16)]:
        cliff(X,Z,w,h)
        for k in range(3):
            canopy(X+rr(-12,14),h-5,Z+rr(-8,8),rr(11,18),palettes['jade'],1)
    for j in range(3):
        flag(x,2.7*(j+1),z+6,52-5*j,47-5*j,3,pick(['797d70','a29479','877e67']))
    for s in (-1,1):
        for t in (-1,1):
            X,Z=x+15*s,z+10*t
            col(X,7,Z,29,2.13,MAROON)
            for y,c in [(9,BRASS),(31,GOLD)]:col(X,y,Z,2.29,2.5,c,n=6,mat='gold')
            tim(X,35,Z,7,3,6,RED)
        lantern(x+s*19,35,z+13,.54,True)
    tim(x,22,z-7,30,27,2,DARK)
    tim(x,37,z,44,4,30,RED)
    tim(x,39,z,48,1.4,32,BRASS)
    roof(x,41,z,62,53,15,tile_jade,.44,True,True)
    col(x,56,z,4,3,BRASS,1.4,8,'gold')
    bulb(x,62,z,2.7,GOLD,'gold')
    for Z,r,c,mat in ((0,10.3,'7b4635','wood'),(1.5,9.6,GOLD,'gold'),(3,8.1,'226764','solid'),
                      (4.3,6.6,'4abbb2','glow'),(5.6,2.9,'ffdf87','glow')):
        m.tube((x,22,z+Z-2),(x,22,z+Z),r,c,16,None,mat)
    for i in range(8):
        a=i*TAU/8
        bulb(x+sin(a)*8.7,22+cos(a)*8.7,z+3.9,.85,GOLD,'gold',5)
    m.light(x,22,z+8,'67eadd',65,1.1)
    for X,Z in [(656,131),(699,132)]:stone_light(X,0,Z,.73)
    for X,Z in [(648,109),(702,114),(708,149)]:
        bush(X,Z,10,'tea')
        for k in range(11):grass(X+rr(-12,9),Z+rr(-4,13),rr(6,10),True)
    prayer_cord((659,35,111),(625,27,58),12,8,['ef4e32','f68c44','fbc864','be3221'])
    prayer_cord((695,36,114),(726,59,137),12,7,['fb6239','e94331','ffa64a'])
    for X,Z in [(650,195),(708,239),(673,277)]:
        stone_light(X,0,Z,.71)
    # Recut the falls in front of the undercut rock. Blue-grey in the recess,
    # sea green at the lip, streaks of white foam at the three splash pools.
    for X,Z,w,h in [(545,12,52,94),(631,17,38,103),(590,-23,74,123),
                    (546,62,24,43),(624,58,25,36),(528,42,24,66)]:
        cliff(X,Z,w,h,-15)
        for j in range(2):
            canopy(X+rr(-16,16),h-17,Z+rr(-11,11),rr(13,24),palettes[pick(['mint','jade','pine'])],1)
    for X,Z,w,h,Y in ((576,18,28,28,53),(607,16,24,29,54),(570,40,21,32,24),
                      (621,41,26,49,10),(572,58,21,38,-11),(618,57,19,43,-12)):
        cliff(X,Z,w,h,Y)
        canopy(X,Y+h-1,Z+3,w*.62,palettes['jade'],1)
        if X>600:
            for j in range(4):
                a=(X+rr(-7,4),Y+h+1,Z+9)
                for k in range(4):
                    b=plus(a,(rr(-2,2),-4,1.4))
                    rod(a,b,.6,'557643')
                    pennant(a,plus(b,(rr(-4,4),.4,1.8)),1.83,pick(['7b9e3f','588c40','94b246']),'leaf')
                    a=b
    for X,Z,Y,width,drop in [(578,27,76,27,43),(566,48,34,39,23),(566,68,11,48,23)]:
        m.box(X+width/2,Y-1,Z-5,width+8,2,15,'58c8bd','water')
        def edge(i,j):
            t=j/5.
            wave=.56*cos(i*1.71+j*.79)+.9*sin(i*.92)
            return (X+i*width/20+t*(i-10)*.24,Y-drop*t**1.85,Z+j*3.61+wave)
        for k in range(20):
            base=pick(['4e999b','459394','54afae','7fcbcc','8fcfc3'])
            prev=edge(k,0)
            for j in range(1,6):
                nxt=edge(k,j)
                m.quad(prev,edge(k+1,j-1),edge(k+1,j),nxt,mix(base,'bfeede',.35 if j in (1,5) else .08),'falls')
                if k%4==1:
                    rod(plus(prev,(0,0,.26)),plus(nxt,(0,0,.26)),.42,'b6dbd4',.64,'falls')
                prev=nxt
            m.ell(*prev,rr(3,6),rr(2,5),rr(4,6),'bce9dd',6,3,'water')
        for k in range(22):
            bulb(X+rr(-2,width+2),Y-drop+rr(.6,5),Z+rr(16,21),rr(.5,1.9),'d4f4e8','water',5)
    for X,Z in [(541,91),(607,109),(566,131),(637,167),(585,216)]:
        lotus(X,Z)
    for X,Z in [(638,93),(635,118),(621,97),(540,115),(545,126),(526,104)]:
        reed(X,Z,rr(9,20))
    # A breathing pocket on the way to the grotto, between two trees.
    m.group('hide_River_Screens')
    bamboo(744,175,97,8)
    for x,z in ((777,235),(752,265),(787,275)):
        bush(x,z,13,'tea')
        for k in range(9):grass(x+rr(-11,13),z+rr(-10,10),rr(5,12),True)
    prayer_cord((728,31,233),(795,54,217),13,10,['ede1af','d14e32','de4229','db8633'])
    m.group('hide_Spring_gate')
    for j in range(6):
        U=697+sin(j*.75)*6
        Z=153+j*8
        col(U,0,Z,rr(9,15),1.8,TEAK,1.56,5)
        if j:rod(last,(U,8,Z),1.4,'bc904d')
        last=(U,8,Z)

def coil(x,y,z,r,n=4):
    for k in range(n):
        row=ring(x,y+k*.86,z,r,r*.83,10,k*.19)
        for i in range(10):rod(row[i-1],row[i],.92,pick(['c59755','a87b43','d6a657']))

def fishing_skiff(x,z):
    m.group('hide_Sedge_boat')
    # Raised prow, plank strakes meeting a pointed stem at either end.
    for side in (-1,1):
        def side_at(a,k):
            width=3+14*(1-abs(a)**2.98)
            return (x+side*(width-3+k*.75),-14+2.65*k+8*abs(a)**4,z+a*51)
        for j in range(-8,8):
            u=j/8
            v=(j+1)/8
            for k,c in enumerate(('523439','80402d','915130','ae713b','713432')):
                m.quad(side_at(u,k),side_at(v,k),side_at(v,k+1),side_at(u,k+1),
                       tint(c,rr(.89,1.11)),'wood')
            rod(side_at(u,5),side_at(v,5),1.55,'e4a04f')
            rod(side_at(u,3),side_at(v,3),.94,'e5b060')
            if side==1:
                P=side_at(u,3)
                Q=side_at(v,3)
                m.quad(P,Q,(2*x-Q[0],Q[1],Q[2]),(2*x-P[0],P[1],P[2]),pick([WOOD,'b87943','945634']),'wood')
                tim(x,P[1]+.36,P[2],2*(P[0]-x),.83,1.1,'bb7941')
        tim(x,1.16,z+side*51,7.2,10,3.4,MAROON)
        tim(x,6.36,z+side*51,10,1.37,4.8,BRASS)
        tim(x,-1.6,z+side*30,30,1.9,5.4,TEAK)
    # Bent bamboo hoops supporting alternating woven reed panels.
    for j in range(8):
        Z=z-24+j*5.6
        for i in range(14):
            def arch(k,d,up=0):
                a=k*pi/14
                return (x+cos(a)*(17+up),-1.86+sin(a)*(26+up),Z+d)
            c=pick(['a36936','c08642','b57638','cc9348','d6964d'])
            m.quad(arch(i,0),arch(i,5.6),arch(i+1,5.6),arch(i+1,0),c,'wood')
            rod(arch(i,0,.37),arch(i,5.6,.37),.54,'edb462')
            rod(arch(i,0,.77),arch(i+1,0,.77),1.56,WOOD if j%2==0 else '984c32')
            if j==7:rod(arch(i,5.6,.67),arch(i+1,5.6,.67),2.1,'784231')
    for s in (-1,1):
        tim(x+s*16.8,5.6,z-1.5,1.8,1.87,49,BRASS)
    rod((x+11,-4,z+24),(x+13,27,z+26),2.44,TEAK)
    tim(x+17,25,z+26,14,1.41,1.76,WOOD)
    lantern(x+21,25,z+26,.78,True)
    rod((x+4,-.34,z+32),(x+40,-10,z+18),1.71,'dd9d58')
    rod((x+36,-8,z+20),(x+46,-12,z+15),4.9,TEAK,1.33)
    coil(x-4,-4,z+36,5.6)

def old_pier():
    m.group('hide_Old_ferry')
    for j in range(10):
        X=546+j*5.44
        tim(X,.34,624,5.32,2.46,36+rr(-1.5,2),
            pick(['925732','a26137','b47344','945535','b57645']))
        for Z in (609,639):bulb(X,1.59,Z,.64,'654138','solid',4)
    for Z in (604,644):
        tim(573,-1,Z,62,3,3,WOOD)
        for X in (547,574,599):
            col(X,-17,Z,rr(26,31),2.8,WOOD,2.5,7)
            for y in (4.6,6.25):col(X,y,Z,1.18,2.95,'ce9856')
        for j in range(16):
            X=547+j*52/16
            U=547+(j+1)*52/16
            rod((X,6-4.2*abs(sin(j*pi/8)),Z),(U,6-4.2*abs(sin((j+1)*pi/8)),Z),.92,'b48958')
    post(545,603,53,1,True)
    coil(557,2.2,632,5.1)
    crate(578,615,1.6,12)
    fishing_skiff(617,611)
    rod((599,5,644),(616,5,661),.82,'ebc684')
    rod((600,4,604),(617,5,561),.78,'c9954c')
    # Fishing nets stretched on a pair of poles beside the landing.
    m.group('hide_Salt_nets')
    for X in (476,514):
        rod((X,0,590),(X+3,36,588),2.2,TEAK)
        col(X+2,28,588,3,1.9,'efb74a')
    def net(i,j):
        s=i/10
        return (478+s*38,31-6*sin(s*pi)-j*3.6,588+j*.88)
    for i in range(11):
        for j in range(7):
            if i:rod(net(i-1,j),net(i,j),.32 if j else 1.12,'c9a776')
            if j:rod(net(i,j-1),net(i,j),.26,'daae7a')
        if not i%2:bulb(*net(i,0),1.51,RED if i%4 else IVORY)
    for X,Z in ((510,599),(485,596),(491,632)):
        pot(X,Z,rr(9,14),False,pick(['6c5840','2c6769','ca753a']))
    for X,Z in ((584,576),(566,652),(585,661),(653,586),(661,656)):
        reed(X,Z,rr(12,19))
    for X,Z in [(588,556),(641,542),(582,685),(656,662)]:lotus(X,Z)
    for X,Z in [(521,545),(499,568),(482,649),(538,472)]:
        for i in range(21):grass(X+rr(-15,15),Z+rr(-11,9),rr(4,11),i%4==0)
    for X,Z in [(534,690),(463,701),(502,500)]:bamboo(X,Z,rr(63,92),5)
    # Low fence and a solitary lamp point south at the road junction.
    stone_light(550,0,492,.68)
    for j in range(7):
        P=(sides(437+j*12)[0]-3,-1,437+j*12)
        col(*P,11,1.21,'8b6036')
        if j:
            for y in (4,8):rod(plus(Q,(0,y,0)),plus(P,(0,y,0)),1.23,'ac783c')
        Q=P



# --------------------- medicine field & paddy channel ----------------------
def irrigation():
    # A shallow stream crosses the ford. Its dam is kept below ankle height,
    # with a broad plank crossing between two tie posts on the main approach.
    m.group('hide_Paddy_weir')
    def channel(x):return 503+2.1*sin(x*.085)
    for x in range(706,840,5):
        h,k=channel(x),channel(x+5)
        for a,b,y,c in ((-15,15,.75,'519599'),(-11,11,.85,'53afac'),(-6,8,.98,'6bc6ba')):
            m.quad((x,y,h+a),(x+5,y,k+a),(x+5,y,k+b),(x,y,h+b),c,'water')
        for j in range(4):
            z=h+rr(-12,12)
            m.quad((x,1.2,z),(x+rr(1,6),1.2,z-.4),(x+rr(3,6),1.2,z+.14),
                   (x+2,1.2,z+.54),pick(['ebf4ca','a2d8bf','8ecbb9','579999']),'water')
        if 743<x<795:continue
        for s in (-1,1):
            Z=h+14*s+rr(-1.13,1.01)
            c=pick(['768469','858665','909279','70817a','989074'])
            brick(x,.36,Z,rr(3.6,6.),rr(1.,3.9),rr(2.1,4.5),c,6,.68,'stone',.18)
            if ri(0,2)==0:grass(x,Z+2.5*s,rr(4,9),ri(0,1)==1)
        if x%3==1:
            brick(x,0,h+rr(-4,4),rr(3.,6.),rr(1.55,2.3),rr(3.2,6.3),'949e8b',6,.78,'stone',.19)
    # Spill through the cut in the river bank.
    for i in range(7):
        a=(707,1,493+3*i)
        for j in range(1,6):
            b=(707-j*2.9,1-.53*j*j,493+3*i+rr(-.36,.34))
            rod(a,b,3.36,pick(['8bc9bf','72bbbb','a5dac3','7bc9c1']),2.38,'falls')
            a=b
        m.ell(*a,6,rr(1.8,4),3.9,'c4ead5',6,3,'water')
    for i in range(12):
        t=i/11
        z=479+4*t*11
        y=.18+1.71*sin(t*pi)
        tim(770,y,z,44+rr(-1.4,1),1.92,3.85,pick(['b17747','965934','a46339','c2804c']))
        for x in (753,787):
            bulb(x,y+1,z,.54,'493631',n=4)
            if i%3==1:tim(x+rr(-3,4),y+1.03,z,5.92,.15,.45,'dba05b')
    for X in (748,792):
        for z in (479,501,523):
            col(X,-1,z,17,1.54,'704534',1.33,6)
            col(X,13,z,2,1.95,'d1a456')
            col(X,16,z,.7,1.73,'ce9150')
        for z in (479,501):
            for s in (5,11):
                rod((X,s,z),(X,s,z+22),1.62,'a47743')
        rod((X,5,479),(X,11,501),1.1,'c19c4c')
        rod((X,11,501),(X,5,523),1.1,'c19c4c')
    # Sluice set into a small earthwork with removable boards and lifting bar.
    for x in (824,833):
        for z in (492,513):
            col(x,0,z,27,1.9,WOOD)
            for y in (4,20):col(x,y,z,1.6,2.2,BRASS)
        tim(x,23,502,3,2,31,TEAK)
        rod((x,12,492),(x,22,500),1.98,TEAK)
        rod((x,12,513),(x,22,505),1.98,TEAK)
    for y in (5,8.2,11.4):tim(829,y,503,2.82,3.1,22,pick(['895b3d','aa623a','ad7747']))
    rod((829,26,490),(829,26,516),2.8,TEAK)
    for z in (498,508):col(829,11,z,15,.82,'e4ac5e')
    for X,Z in ((825,481),(817,523),(722,484),(729,536),(820,558)):
        for j in range(11):grass(X+rr(-7,11),Z+rr(-3,5),rr(4,11),j%4==1)
    # A narrow lateral above the field, behind the herb beds. Alternating
    # wet seams between rows pick up the same moving highlights.
    m.group('land_Runnels')
    for j in range(3):
        X=838+j*126
        for i in range(1,13):
            a=X+i*8.82+3.58
            m.box(a,1.41,568,1.88,.18,161,pick(['588b78','769469','6e9e81']),'water')
        for i in range(11):
            a=X+6+i*11
            flag(a,4.44,481,10.8,5.48,4.1,pick(['b19d5a','acaa55','9b9648','89954c']),False)
        for i in range(15):
            z=490+i*11
            flag(X-1,4.56,z,6,10.8,4.5,pick(['9b8d49','adb652','98a54a','89904f']),False)
        m.box(X+61,.55,476,121,.87,6,'649786','water')
        for i in range(22):disk(X+rr(1,120),1.17,rr(474,478),rr(.62,4.62),rr(.12,.61),'96d6aa',5,'water')

def herb_bed():
    m.group('hide_Herb_garden')
    # Left-hand beds hold purple spikes and silver leaves. Orange calendula
    # and white stars gather around the bamboo fan trellis on the right.
    for side,x in [(-1,1009),(1,1065)]:
        m.box(x,.53,457,27,2.3,32,'704837','stone')
        for s in (-1,1):
            tim(x+s*14,2,457,1.9,4.4,33,TEAK)
            tim(x,2,457+s*16,28,4.4,1.9,TEAK)
            for k in (-1,1):
                col(x+s*14,0,457+k*16,7,1.52,WOOD,n=6)
        for i in range(3):
            for j in range(4):
                X=x+(i-1)*8+rr(-1,1)
                Z=445+j*8+rr(-1,1)
                H=rr(9,17)+j*.77
                p=(X,1.5,Z)
                brick(X,1.6,Z,4.61,1.6,4.7,'905333',7,.79)
                q=plus(p,(rr(-3,3),H,rr(-3,3)))
                rod(p,q,.62,'55764c',mat='grass')
                for k in range(8):
                    a=k*2.3
                    end=(X+cos(a)*5,rr(4,12),Z+sin(a)*5)
                    pennant(lerp(p,q,rr(.09,.36)),end,rr(1.6,2.71),
                            pick((['629e81','49856e','83bba1','b1cf97'] if side<0 else ['488e52','b1ba48','6a9d41','9fb94a'])),'leaf')
                if side<0:
                    for k in range(5):
                        u=plus(q,(sin(3*k),k*1.19-2,cos(3*k)))
                        bulb(*u,1.62-k*.139,pick(['c583cc','8765b7','cdb5df','986ccd']),'leaf',5)
                else:
                    c=pick(['f8e3a5','ffc330','e87d2a','ffede0'])
                    for k in range(6):
                        a=k*pi/3
                        pennant(q,plus(q,(3.36*sin(a),1.63,3.36*cos(a))),1.34,c,'leaf')
                    bulb(*plus(q,(0,1,0)),1.46,'f49a24','leaf',5)
        for s in (-1,1):
            rod((x+s*12,3,472),(x-s*8,32,471),1.02,'a28a4a')
            rod((x+s*6,3,472),(x-s*14,32,471),1.02,'b4a156')
        for y in (19,26):tim(x,y,472,29,.93,1.1,'d9ba6d')
    # Small medicine sign and water dipper. The gap leads to the playable
    # garden, keeping the entry interaction at (1037,425) unobstructed.
    post(1081,442,47,-1)
    tim(1081,23,444,15,17,1.7,WOOD)
    tim(1081,23,445,12.8,14.7,.78,'2d7164')
    for i in (-1,1):
        rod((1081,18,446),(1081+i*3.7,27,446),1.29,'ffdb7b')
        m.ell(1081+i*2.94,25,446,1.43,2.39,.56,'ffda76',6,3)
    bulb(1081,19,446,1.86,'ffcf65','gold')
    for X in (1012,1063):
        for j in range(4):grass(X+rr(-15,15),rr(434,442),rr(3,7),True)
    for X in (902,954,1114,1168,1201):
        z=461+rr(-1,2)
        for j in range(2):
            a=X+j*12
            col(a,0,z,18,1.65,TEAK,n=6)
            col(a,13,z,2,2,'dfb153')
        for y in (6,14):tim(X+6,y,z,22,1.4,1.5,'b17a43')
    for X,Z in ((884,443),(1214,460),(896,473)):
        for j in range(5):
            P=(X+rr(-4,4),0,Z+rr(-4,4))
            q=plus(P,(rr(-6,6),rr(15,24),rr(-4,4)))
            rod(P,q,rr(2.3,3.8),pick(['be8735','eabe53','cc963f']),mat='grass')
        col(X,10,Z,2.4,5,DARK,n=7)
    m.group('hide_Windbreak')
    bamboo(861,462,66,6)
    bamboo(1232,478,88,7)
    tree('plum_shade',944,468,69,'pink',1)
    tree('grain_shade',1248,465,91,'tea',1)
    tree('kitchen_shade',372,474,71,'jade',1)
    tree('dusk_crown',105,448,92,'pine',1)
    m.group('hide_Windbreak')
    for X,Z in ((395,463),(442,522),(492,531),(475,666),(176,654),(202,669),
                (517,677),(820,567),(1180,688),(852,451),(135,419),(187,465)):
        for j in range(15):grass(X+rr(-22,17),Z+rr(-9,10),rr(4.1,11.4),j%3==0)
        bush(X,Z,rr(7,14),pick(['tea','pine','mint']))
    for x,z in ((158,461),(425,456),(934,441),(1222,447)):
        for _ in range(77):
            c=pick(['f49e82','ee7a52','ffa933','edae45','f4bf5b'] if x!=934 else ['ffdad3','ed947d','f58d90','f8cf9f'])
            disk(x+rr(-44,48),rr(.28,.48),z+rr(-37,24),rr(.5,1.64),rr(.43,1.4),c,5,'grass',.27)



# --------------------- street-facing architecture --------------------------
def vessel(x,y,z,h,c):
    # A wheel-thrown jar with a kiln-black foot, glazed shoulder and a pale lip.
    for r,v,a,b,color in [(2,2.8,0,1,'553934'),(2.8,4.7,1,3,c),(4.7,4.6,3,6,c),
                          (4.6,2,6,8,mix(c,'fcdaa2',.28)),(2,2,8,9.6,c),
                          (2,2.56,9.6,10,mix(c,'fff1d7',.48))]:
        col(x,y+a*h/10,z,h*(b-a)/10,h*r/10,color,h*v/10,8,'solid')
    disk(x,y+h+.07,z,h*.187,h*.187,'403638',8)
    for v in (.48,.56):col(x,y+h*v,z,.56,h*.476,'efd296',n=8,mat='solid')

def curtain(x,y,z,w,h,c,trim):
    # Two folds with a tied, scalloped hem. Creases are modeled in the cloth.
    def p(i,t):
        return (x+(i/8.-.5)*w+.56*sin(4*t),
                y-t*(h+1.35*abs(i/4.-1)),
                z+.78*sin(i*2.12)+.56*sin(3*t)+1.03*t)
    for i in range(8):
        for u,v,colr in [(0,.11,c),(.11,.16,trim),(.16,.8,c),(.8,.87,trim),(.87,1,c)]:
            m.quad(p(i,u),p(i+1,u),p(i+1,v),p(i,v),tint(colr,.91+sin(i*2.)*.11),'leaf')
        rod(p(i,1),plus(p(i,1),(0,-1.7,.33)),.46,trim,mat='leaf')
    for a in (-1,1):
        for b in (-1,1):
            rod((x,y-h*.46+b*w*.208,z+2.48),(x+a*w*.2,y-h*.46,z+2.48),.81,trim,mat='leaf')

def chime(x,y,z):
    col(x,y-9,z,10,.35,'682e2f')
    bulb(x,y-8,z,1.24,GOLD,'gold')
    col(x,y-14,z,4,2.5,BRASS,1.5,7,'gold')
    col(x,y-15,z,1,3.1,GOLD,2.87,7,'gold')
    bulb(x,y-16,z,.74,IVORY,'gold')
    rod((x,y-16,z),(x+1,y-22,z+.53),.53,'b53226',mat='leaf')
    m.quad((x,y-22,z),(x+2,y-22,z),(x+2.9,y-28,z+1),(x+1,y-28,z+1),'dc452d','leaf')

def crest_fish(x,y,z,s,kit):
    # A pair of ceramic brook carp on the ridge. One turns into the wind,
    # the other looks over the courtyard. White eye, gold iris, forked tail.
    m.ell(x,y+5.1,z,7.3,5.1,3.6,kit[2],9,4,'roof')
    m.ell(x+s*5.4,y+4.6,z,4.6,4.3,3.9,kit[3],8,4,'roof')
    m.ell(x+s*9.3,y+3.45,z,2,1.32,2.74,BRASS,6,3,'gold')
    for i in (-1,1):
        bulb(x+s*6.1,y+5.92,z+i*3.47,1.42,IVORY,'gold')
        bulb(x+s*6.4,y+6.1,z+i*4.53,.81,kit[0],'roof')
        pennant((x+s*2,y+5,z+i*2.7),(x-s*5,y+2,z+i*4.7),1.48,GOLD,'gold')
        for k in range(3):bulb(x-s*1.85*k,y+6.76,z+i*(3.1-.24*k),.53,'a9c7b4','gold',5)
    m.tube((x-s*4,y+6,z),(x-s*10,y+11,z),3.5,kit[2],7,1.68,'roof')
    for i in (-1,1):
        m.tri((x-s*10,y+9,z),(x-s*10,y+15,z),(x-s*(11+i*6),y+16+i*1.6,z),kit[3],'roof')
        rod((x-s*10,y+10,z),(x-s*(11+i*6),y+16+i*1.6,z),1.24,GOLD,mat='gold')

def facade(group,x,z,w,d,kit,colour,home=False):
    m.group(group)
    H=46 if home else 39
    a,b=(w+41)*.5,(d+40)*.5
    center=z-d*.5
    # Gold-brown tails under the eave and a repeated teal cloud scroll.
    for i in range(-6,7):
        X=x+i*w*.076
        tim(X,65.3,z+10,3,2.2,14,TEAK)
        tim(X,65.4,z+17,2.84,2.4,1.18,BRASS)
        if i%2==0:
            for s in (-1,1):
                rod((X,64,z+14),(X+4*s,61,z+14),1.32,tint(colour,1.15))
                rod((X+s*4,61,z+14),(X+6*s,63,z+14),.95,GOLD)
    for s in (-1,1):
        chime(x+s*(a-3),71+H*.3,z+19)
        crest_fish(x+s*a*.48,76.6+H,center,s,kit)
        # Glazed end medallions and a pair of paper couplets. Recessed ridge
        # step, colored inlay and nails give the sill a visible profile.
        X=x+s*(w*.144)
        tim(X,35,z+6,4,37,1.3,'bc3c2d')
        for j in range(8):
            Y=21+j*4
            tim(X+.29*sin(j),Y,z+6.83,1.75,.53,.24,GOLD)
            tim(X+.51*cos(j),Y+.53,z+6.85,.42,1.74,.24,GOLD)
        for i in range(9):
            a1=x+s*(w*.19+i*w*.03)
            tim(a1,12,z+6,2.9,3.1,.65,TEAK)
            bulb(a1,12,z+6.43,.41,BRASS,'gold',5)
    # Tiles broken into rows of different age. Short marks follow the true
    # bilinear hip in world space, sitting flush against each curved course.
    for i in range(67):
        t=rr(.19,.984)
        u=rr(-.78,.78)
        X=x+u*(.615+.385*t)*a
        Z=center+b*t
        Y=72+H*(1-t)**1.82+H*.33*abs((X-x)/a)**5.2*(.46+.54*t*t)
        c=pick([mix(kit[2],kit[4],.48),mix(kit[2],kit[0],.46),mix(kit[2],kit[1],.75)])
        m.tri((X-1.1,Y+.36,Z),(X+1.2,Y+.36,Z),(X+.39,Y+.36+H*(1-t)*.032,Z-1.48),c,'roof')
    if home:
        # Layers in the recessed shop front give the door a real threshold.
        for s in (-1,1):
            for j in range(4):
                tim(x+s*(16-j*1.23),31,z+3.91,1.08,34-j*.78,.56,
                    mix('9c5b39','422831',j*.28))
            tim(x+s*13.27,33,z+4.45,6.82,1.56,.64,'945333')
            for j in range(4):
                tim(x+s*14.1,24+2.6*j,z+4.57,5,.47,.74,'de9a47')
        tim(x,13,z+4.1,24,1.06,1.33,'995231')
        tim(x,47,z+8,39,1.32,1.72,BRASS)
        for i in range(3):curtain(x+(i-1)*11.7,47,z+8.41,11.26,11+1.89*(i!=1),colour,'e8c372')
        tim(x,9.11,z+8.48,33,.98,4.1,RED)
        tim(x,9.68,z+9.28,32,.29,.71,GOLD)
        # Strings of drying bitter fruit, reed basket and a tied broom.
        for s in (-1,1):
            for k in range(3):
                A=x+s*(49+k*3.31)
                col(A,33,z+8.31,26,.33,'be895e')
                for j in range(5-k):
                    m.ell(A+sin(j*2),53-j*3.68,z+8.31,1.3,2.1,1.59,
                          pick(['c94221','ee5b23','da972c','ae6327']),6,3,'solid')
        rod((x-76,6,z+16),(x-69,42,z+7),1.26,'dca76a')
        m.tube((x-76,.7,z+17),(x-74,13,z+14),5,'cb9044',7,1.78,'grass')
        col(x-74.3,9.5,z+14.66,1.6,3,RED)
        vessel(x+95,0,z+16,15,'764931')
    else:
        for i in range(-1,2):
            curtain(x+i*9,53,z+8,8.7,14 if i else 15.8,colour,'ffc976')
        for s in (-1,1):
            for v in (-1,1):
                rod((x,22+v*4,z+5.51),(x+s*4,22,z+5.51),1.2,GOLD)
    # Thin courses of exposed plaster run beneath each gable.
    for s in (-1,1):
        for i in (0,1):
            Z=z-d*(.25+.5*i)
            X=x+s*(w*.5+.72)
            tim(X,35,Z,1.6,18,d*.235,WOOD)
            m.box(X+s*1.1,35,Z,1.3,15,d*.206,'d9a460')
            for j in range(-2,3):tim(X+s*1.9,35,Z+j*d*.035,.95,15,1.22,MAROON)

def households():
    facade('hide_Ahe',268,205,155,99,tile_blue,'246b66',True)
    facade('hide_Dyer',1175,234,122,81,tile_blue,'345989')
    facade('hide_South',108,619,132,83,tile_jade,'ad482d')
    m.group('hide_Dyer')
    for i in range(5):
        X=1217+i*12
        H=52-i*1.4
        if i in (0,4):
            rod((X,H,247),(X,0,247),2.2,WOOD)
            col(X,H,247,2,2.47,BRASS,n=6)
        if i<4:
            rod((X,H,247),(X+12,H-1.4,247),1.21,'ae854e')
            curtain(X+5.96,H,247,11.73,rr(22,37),['295e76','2e7b77','bb6352','6d5183'][i],'e3d290')
    m.group('hide_South')
    for i in range(4):
        X=52+i*11
        vessel(X,0,641,rr(12,17),pick(['bb6537','558a85','693633']))
    m.group('hide_Wangshan_Pavilion')
    for i in range(-3,4):
        curtain(951+10*i,66,247,9.84,10+.52*abs(i),'bb4732' if i%2 else 'b23621','f1c566')
    for s in (-1,1):
        lantern(951+s*38,61,191,.81,True)
        chime(951+s*70,84,264)
        for i in range(4):
            X=951+s*(33+6.8*i)
            tim(X,43,158,6.56,34,1.15,'e0b07b' if i%2 else 'efc188')
            tim(X+3.2,43,159,.67,36,1.45,WOOD)
            tim(X,29,159,7,2,1.45,TEAK)
    for k in range(15):
        a,b=k*TAU/15,(k+1)*TAU/15
        rod((951+24*cos(a),39+23*sin(a),161),(951+24*cos(b),39+23*sin(b),161),2.58,BRASS)
    for X,Z in ((942,196),(961,196),(957,207)):vessel(X,27,Z,4.31,'548b75')
    bulb(951,34.3,201,1.71,BRASS,'gold')
    # A wooden counter for jars in the mill and an open cup by the well.
    m.group('Millhouse')
    tim(470,28,218,34,2.68,8.5,TEAK)
    for X in (459,471,483):vessel(X,29,218,rr(6,11),'bf7541')
    m.group('hide_Moon_well')
    vessel(403,6,311,8.8,'975937')
    coil(410,20,318,4,2)



def courtyard():
    # A vine-covered trellis marks the turning between the crops. The posts
    # straddle, but never narrow, the 23-pixel path through the north opening.
    m.group('hide_Bean_arbour')
    for s in (-1,1):
        for t in (-1,1):
            X,Z=252+18*s,482+9*t
            flag(X,3,Z,6,6,4,'807862',False)
            col(X,0,Z,63,1.79,'775036',1.52,6)
            for y in (8,57):col(X,y,Z,2.3,2.31,'d4ab64',n=6)
            rod((X,50,Z),(X-s*9,62,Z),1.72,'905a38')
        tim(X,63,482,2.82,3.24,31,TEAK)
    for j in range(6):
        z=470+j*5
        tim(252,65,z,50,1.5,1.4,pick(['af9047','d8a960','bf9b58']))
        for i in range(9):
            X=rr(230,274)
            h=rr(65,68)
            pennant((X,65,z),(X+rr(-6,6),h,z+rr(3,9)),rr(1.9,4.32),
                    pick(['638735','88aa41','6a9134','90bb43','50783f']),'leaf')
            if i%4==0:
                rod((X,65,z),(X+1,58,z+.6),.42,'9c9c3f',mat='leaf')
                for a in range(4):
                    bulb(X+sin(2*a),61-a*1.44,z+.77,1.78-.21*a,
                         pick(['9774ab','794e96','a16eac','c592bb']),'leaf',5)
    for x in (232,272):
        for j in range(3):
            a=(x+rr(-1,2),1,471+j*9)
            for k in range(10):
                b=plus(a,(rr(-2,2),6.5,rr(-1,1)))
                rod(a,b,.81,'65743d',mat='leaf')
                pennant(a,plus(b,(rr(-5,6),1.02,rr(-4,4))),2.43,pick(['84ad47','4d8644','a2ba45']),'leaf')
                a=b
    lantern(232,62,471,.67)
    lantern(272,62,471,.67)
    # Reed mats and stone edging at the fields, leaving the wedges of grass
    # on both sides of the new loop easy to read in the low camera.
    m.group('hide_Harvest_shade')
    for x in (301,332):
        tim(x,10,468,2,21,2,TEAK)
        rod((x,16,468),(x,0,481),2.11,'815742')
    for j in range(9):
        X=298+j*4.5
        rod((X,3,481),(X,20,468),4.22,'bf8b4a',1.22)
        for k in range(6):
            t=rr(.11,.96)
            bulb(X+rr(-1,1),3.4+17*t,482-13*t,1.4,pick(['d35227','db8022','ba3820']),n=5)
    rod((298,21,468),(334,21,468),2.81,'dda962')
    for j in range(21):
        X=273+j*6.32
        brick(X,.43,652,rr(2.42,4.61),rr(1.4,3.1),rr(2.3,3.18),pick(['788254','979670','837750']),6,.73,'stone',.28)
        if j%3==0:grass(X,649,rr(5,9),True)
    stone_light(255,0,646,.7)
    # A few rope-bound bamboo screens give the otherwise open meadow a
    # foreground sill. More distant clusters are deliberately kept low.
    for x,z,w in ((59,435,98),(303,707,78),(413,705,70),(851,253,28)):
        for j in range(w//6):
            X=x+j*6
            col(X,0,z,rr(15,22),1.31,pick(['a48b42','848638','c29849']),1.2,5)
        for y in (4,12):rod((x,y,z+1),(x+w-5,y,z+1),1.32,'ad8240')
    m.group('hide_Wishing_strings')
    prayer_cord((112,66,263),(201,67,311),21,12,['d84726','f6aa51','ffc76b','f25f28'])
    for X,Z in [(149,240),(165,251),(189,229),(327,245),(351,255),(407,176),
                (847,247),(867,232),(844,174),(1077,191),(113,446),
                (493,710),(165,694),(381,733),(426,745),(1150,654)]:
        for i in range(13):grass(X+rr(-15,15),Z+rr(-9,9),rr(3.3,9.8),i%3==0)
    for X,Z in [(131,189),(387,175),(851,176),(859,224),(455,195),(504,722),(491,748)]:
        bamboo(X,Z,rr(56,84),4)
    # Scatter petals carried from the flowering trees into the side lanes.
    pal=['f9b286','ed9280','f3c8a2','ebaa47','facf64']
    for x,z,angle in ((174,310,-.2),(199,332,.3),(891,321,.37),(849,284,.13),(282,439,-.3),(460,574,-.45)):
        for _ in range(78):
            dx=rr(-34,34)
            u=x+dx
            v=z+dx*angle+rr(-11,11)
            disk(u,rr(.41,.56),v,rr(.31,1.16),rr(.53,1.52),pick(pal),4,'grass',.17)

def backwoods():
    m.group('Winding_shore')
    # The far bend is concealed by the spring's sandstone escarpment even at
    # oblique camera angles. A red crown breaks the cool green silhouette.
    for X,Z,R,H in [(671,-36,68,103),(690,-115,112,134),(589,-96,99,169),(516,-52,77,121)]:
        cliff(X,Z,R,H)
        for j in range(4):
            canopy(X+rr(-26,23),H+rr(-11,1),Z+rr(-18,13),rr(22,36),palettes['jade'],1)
    for X,Z,H,C in [(656,24,154,'pine'),(558,12,137,'red'),(711,42,150,'mint')]:
        tree('',X,Z,H,C,1)
    m.group('hide_Southern_wood')
    for X in range(22,541,36):
        Z=rr(732,763)
        cliff(X,Z,rr(13,31),rr(14,34))
        bush(X+8,Z-14,rr(14,24),pick(['jade','tea','pine','mint']))
    for X in range(166,561,34):
        Z=rr(794,836)
        canopy(X,rr(33,47),Z,rr(23,44),palettes[pick(['pine','jade','tea'])],1)
        if X>414:bamboo(X,Z-42,rr(63,91),4)
    for X,Z in [(540,731),(563,803),(533,767),(685,744),(679,777),(712,819)]:
        cliff(X,Z,rr(14,26),rr(17,43),-12)
        bush(X+rr(-7,7),Z,rr(12,26),'tea')


def build():
    ground()
    roads()
    house('hide_Ahe',268,205,155,99,tile_blue,True)
    pavilion()
    well()
    mill()
    bridge()
    house('hide_South',108,619,132,83,tile_jade)
    house('hide_Dyer',1175,234,122,81,tile_blue)
    forest()
    yard()
    wild_edges()
    mill_works()
    footpath(towpath,9,('bdab6d','b3aa61','a7a962'))
    footpath(spring_lane,11,('9a9e62','adb06b','96a966'))
    footpath(garden_lane,13,('c5b46f','c7ae68','b2ac58'))
    footpath([(427,675),(425,623),(429,572),(445,548),(492,548),(523,562),(548,565)],
             11,('b1a86e','beab73','9aa353'))
    spring()
    old_pier()
    irrigation()
    herb_bed()
    households()
    courtyard()
    backwoods()
    orchard.village_gardens(m)
    lift_banks()
    stone_ways()
    import brushwork,sys
    brushwork.hamlet(sys.modules[__name__])
    import horizons
    horizons.hamlet(sys.modules[__name__])
    m.save('village')

if __name__=='__main__':
    build()
