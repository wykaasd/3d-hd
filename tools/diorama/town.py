"""Qinghe, a market town at the foot of the Mountain of Echoes.

Run python -B tools/diorama/town.py from the project root. All dimensions
are in the playable map's units. X points east, Z south, and Y is height.
Every visible structure is built from geometry, including the shop signs.
"""
from math import tau, pi, sin, cos, sqrt, ceil, hypot
from random import Random
import orchard
from eastbank import ink_sign
from craft import Model, hexcol

m = Model()
rng = Random(567313)
choose, uniform, ri = rng.choice, rng.uniform, rng.randint
B, Q, T, F = m.box, m.quad, m.tri, m.face
L, C, E = m.beam, m.tube, m.ell
GROUP = m.group
def sign_ink(x,y,z,width,height,text,color='ffcf72',back='174747'):
    ink_sign(m,x,y,z,width,height,text,color,back)
INK, INK2, OX, PLUM = "28263a", "323751", "703538", "4b2932"
RED, LAC, VERMILION, ROSE = "ad3930", "812526", "d55235", "e86149"
OAK, WOOD, OCHRE, HONEY = "754132", "a65c3a", "c67e41", "ebb966"
MOSS, SEA, JADE, CELADON = "1d4346", "226061", "2c8c80", "60b39d"
BRASS, GOLD, SUN, BUTTER = "b97931", "edb941", "ffda79", "fff1b0"
PAPER, SILK, SAND, STONE = "fff1c9", "f3d6a2", "c8ad83", "7b7f8b"
HERB, PINE, BUD = "5f8642", "2e684e", "b6c954"
ROOFS = {
    "king": ("125661", "257977", "49a690", "abd185"),
    "dusk": ("283d54", "385570", "58819a", "b9c4a3"),
    "reed": ("2b5259", "397270", "578f83", "9fc1a0"),
    "rust": ("843d32", "b4562f", "d77b45", "f9bc62"),
    "smoke": ("39394c", "515569", "76879b", "9baca6"),
}

def tint(c, d):
    return tuple(max(0,min(255,round(k+d))) for k in (hexcol(c) if isinstance(c,str) else c))

def shift(a, x=0, y=0, z=0):
    return (a[0]+x, a[1]+y, a[2]+z)

def pole(x,y,z,h,r,c,n=8,r2=None,mat="solid"):
    C((x,y,z),(x,y+h,z),r,c,n,r2,mat)

def circle(x,y,z,r,ry,c,n=20,mat="solid",rz=None):
    if rz is None:rz=r
    if ry:
        E(x,y,z,r,ry,rz,c,n,3,mat)
    else:
        F([(x+cos(i*tau/n)*r,y,z+sin(i*tau/n)*rz) for i in range(n)],c,mat)

def band(x,y,z,r,width,c,n=24,mat="solid",a0=0,arc=tau,aspect=1):
    def p(t,d):
        a=a0+t/n*arc
        return x+cos(a)*d,y,z+sin(a)*d*aspect
    for i in range(n):
        Q(p(i,r),p(i+1,r),p(i+1,r-width),p(i,r-width),c,mat)

def ring(x,y,z,r,width,c,n=32,mat="gold",a0=0,arc=tau):
    def p(t,d):
        a=a0+t/n*arc
        return x+cos(a)*d,y+sin(a)*d,z
    for i in range(n):
        Q(p(i,r),p(i+1,r),p(i+1,r-width),p(i,r-width),c,mat)

def strip(a,b,w,c,mat="solid"):
    # Raised face in the XY plane, rounded by ink dabs at calligraphic joins.
    dx,dy=b[0]-a[0],b[1]-a[1]
    k=.5*w/(hypot(dx,dy) or 1.)
    offset=lambda p,s:shift(p,-dy*k*s,dx*k*s)
    Q(offset(a,1),offset(b,1),offset(b,-1),offset(a,-1),c,mat)

def panel(x,y,z,w,h,c,mat="solid"):
    a,b=w*.5,h*.5
    Q((x-a,y-b,z),(x-a,y+b,z),(x+a,y+b,z),(x+a,y-b,z),c,mat)

# Small hand-lettered seals. Paired digits are pen positions on a 0..9 grid.
GLYPHS={
    "问":"1021 0209 30909989 2327 23737727",
    "仙":"3004 2229 6068 43489893",
    "塔":"1018 0323 0827 3191 4042 8082 6235 6295 4585 4749898747",
    "茶":"0191 3032 6062 4205 4295 2575 4549 3608 6688",
    "酒":"0112 0314 1609 3191 5154 7174 3339898333 5446 7486 3787",
    "布":"0181 5006 3438 25858878 4249",
    "清":"0112 0314 1609 3191 4282 3393 6063 4449 44848979 4686 4787",
    "河":"0112 0314 1609 3191 818969 3437676434",
    "镇":"1003 1121 0222 0424 121929 3191 6063 4383 4347 8387 4484 4585 3797 5739 7799",
    "山":"25288885 5158",
    "香":"7021 0292 4145 4205 4295 2529 25757929 2777",
    "绣":"100222 220424 0625 0827 8041 3292 6065 6235 6295 4585 5739 8577878979",
    "铺":"1003 1121 0222 0424 121929 3191 6069 4349 43838979 4585 4787 7081",
}

def letter(ch,x,y,z,s,c=SUN):
    if ch not in GLYPHS:
        from eastbank import ink
        ink(m,ch,x,y,z,s,c)
        return
    for path in GLYPHS.get(ch,GLYPHS["山"]).split():
        pts=[(x+(int(u)-4.5)*s*.109,y+(4.5-int(v))*s*.109,z) for u,v in zip(path[::2],path[1::2])]
        for a,b in zip(pts,pts[1:]):
            if a==b:continue
            strip(a,b,s*.085,c,"glow")

def plaque(text,x,y,z,w,h,bg=MOSS,vertical=False):
    B(x,y,z,w+2.4,h+2.4,3.5,OX,"wood")
    B(x,y,z+1.2,w+.6,h+.6,2.4,GOLD,"gold")
    B(x,y,z+2,w-1.7,h-1.7,1.5,bg,"wood")
    for a in (-1,1):
        for b in (-1,1):
            px=x+a*(w/2-1.4); py=y+b*(h/2-1.4)
            panel(px,py,z+2.84,3,2.2,BRASS,"gold")
            panel(px,py,z+2.93,1,1,SUN)
    s=min((h-4)/len(text),w-4) if vertical else min((w-4)/len(text),h-4)
    for i,ch in enumerate(text):
        d=(i-(len(text)-1)/2)*s*1.07
        letter(ch,x+(0 if vertical else d),y-(d if vertical else 0),z+3,s*.88)

def lamp(x,y,z,r=6,cloth="e03726",lit=False,tassel=True):
    # Lacquered caps around a ribbed paper lantern.
    for h in (-1,1):
        pole(x,y+h*r*1.04-r*.11,z,.19*r,.50*r,PLUM,8)
        pole(x,y+h*r*.89-r*.08,z,.15*r,.70*r,GOLD,8,mat="gold")
    pole(x,y-r*.86,z,r*.32,r*.64,cloth,10,r*.97,"glow")
    pole(x,y-r*.54,z,r*1.1,r*.97,cloth,10,r,"glow")
    pole(x,y+r*.56,z,r*.30,r,cloth,10,r*.64,"glow")
    for ang in (.71,1.58,2.45):
        u,v=cos(ang)*r,sin(ang)*r
        L((x+u,y-r*.57,z+v),(x+u,y+r*.56,z+v),r*.082,"ffa041","glow")
    if tassel:
        pole(x,y-1.56*r,z,.55*r,.36,SUN,4)
        pole(x,y-2.16*r,z,.68*r,r*.20,ROSE,5,r*.09)
        pole(x,y-1.61*r,z,.12*r,r*.19,GOLD,5,mat="gold")
    if lit:m.light(x,y,z+r+5,"ff9c47",r*9,.83)

def chime(x,y,z,h):
    pole(x,y-h,z,h,.31,OCHRE,4)
    pole(x,y-h-3,z,3,2.5,GOLD,7,.9,"gold")
    pole(x,y-h-3.5,z,.7,2.7,SUN,7,mat="gold")
    E(x,y-h-4.3,z,.87,1.2,.87,BRASS,5,2)
    T((x-.65,y-h-5,z),(x+.8,y-h-5,z),(x-1.35,y-h-10,z+.6),VERMILION,"leaf")

def ridge_tip(x,y,z,d,k):
    # Stylised chiwen at the spine ends.
    points=[(x,y,z),(x+4*d*k,y+3*k,z),(x+6*d*k,y+9*k,z),(x+2*d*k,y+13*k,z),(x-2*d*k,y+11*k,z)]
    for i in range(4):
        C(points[i],points[i+1],(3.3-i*.6)*k,GOLD,6,(2.7-i*.64)*k,"gold")
    E(x+5*d*k,y+9*k,z+2*k,.74*k,.74*k,.4*k,SUN,5,2,"glow")
    T((x+6*d*k,y+6*k,z),(x+8*d*k,y+2*k,z),(x+11*d*k,y+10*k,z),GOLD,"gold")

def roof(x,y,z,w,depth,rise,key="dusk",detail=1,flare=None):
    dark,mid,edge,accent=ROOFS[key]
    hw,hd=w*.5,depth*.5
    ridge=max(w*.12,hw-hd*.89)
    if flare is None:flare=min(hw*.24,rise*.50,23)
    royal=key=="king"
    trim=GOLD if royal else accent
    # Each slope is parameterised from the eave to the ridge. The cross
    # section is concave, and its ends sweep up into both diagonal hips.
    for side in range(4):
        front,sign=side%2==0,1 if side<2 else -1
        def p(u,t,h=0):
            half=hw-(hw-ridge)*t
            d=hd*(1.-t)
            a=x+(u*half if front else sign*half)
            b=z+(sign*d if front else u*d)
            v=rise*t*(.22+.78*t) + flare*abs(u)**4*(1.-t)**1.65
            return (a,y+v+h,b)
        close=detail>=1 and side in (0,1)
        n=int((w if front else depth)/(5.4 if close else 8.3 if detail else 13))
        n=max(7,n)
        steps=(0,.22,.44,.62,.78,.90,1.) if close else (0,.32,.61,.83,1.) if detail else (0,.38,.72,1.)
        for i in range(n):
            u,v=2*i/n-1,2*(i+1)/n-1
            tone=tint(mid,uniform(-11,10))
            for j,(s,t) in enumerate(zip(steps,steps[1:])):
                a,b,d,e=p(u,s),p(v,s),p(v,t),p(u,t)
                if not front and t==1:T(a,b,d,tone,"roof")
                else:Q(a,b,d,e,tone,"roof")
                if close and i and (front or j<4):
                    # A raised cap tile with a dark lip and a sunward bevel.
                    du=.36/n
                    f,g=p(u,s,.98),p(u,t,.98)
                    Q(p(u-du,s),f,g,p(u-du,t),tint(edge,-6),"roof")
                    Q(f,p(u+du,s),p(u+du,t),g,dark,"roof")
                if close and j in (0,2,4) and (front or j<4):
                    Q(p(u,s,.12),p(v,s,.12),p(v,s+.008,.12),p(u,s+.008,.12),tint(tone,-14),"roof")
            # Exposed tile ends, gabled soffits and two painted fascia bands.
            Q(p(u,0,.2),p(v,0,.2),p(v,0,-4.3),p(u,0,-4.3),dark,"roof")
            if detail:
                Q(p(u,-.004,-1.25),p(v,-.004,-1.25),p(v,-.004,-2.25),p(u,-.004,-2.25),trim,"gold")
                Q(p(u,-.001,-3.1),p(v,-.001,-3.1),p(v,-.001,-4.1),p(u,-.001,-4.1),OX,"wood")
            if close and front:
                a=p(u,0,.03)
                # Half-round ridge ends and pointed drip tiles below the pans.
                C(shift(a,0,-.12,-.54),shift(a,0,-.12,1.24),1.48,edge,7,1.27,"roof")
                ring(a[0],a[1]-.12,a[2]+1.31,1.14,.37,trim if royal else accent,7)
                panel(a[0],a[1]-.12,a[2]+1.33,.88,.88,GOLD if royal else edge,"gold")
                drop=p((u+v)*.5,0,-1.23)
                T(shift(drop,-1.26,.02,1.1),shift(drop,1.26,.02,1.1),shift(drop,0,-1.85,1.23),trim,"gold")
            Q(p(u,0,-4.3),p(v,0,-4.3),p(v,.34,-10.5),p(u,.34,-10.5),OX if i%2 else OAK,"wood")
        if not front:continue
        for d in (-1,1):
            hip=[p(d,t,.75) for t in steps]
            tip=shift(hip[0],5.6*d,6.8,5.6*sign)
            horn=shift(tip,3*d,5.9,2.8*sign)
            C(tip,horn,1.9,trim,5,.12,"gold")
            C(hip[0],tip,2.5,edge,6,1.9,"roof")
            for a,b in zip(hip,hip[1:]):
                L(a,b,3.45,dark,3.25,"roof")
                if detail:L(shift(a,y=1.65),shift(b,y=1.65),1.42,trim,1.04,"gold")
            if detail and sign>0:chime(*shift(hip[0],-1.5*d,-3,-1),7.0)
    # Continuous central spine with gilt end caps.
    B(x,y+rise+1.4,z,ridge*2+5,4.5,5.5,dark,"roof")
    B(x,y+rise+4,z,ridge*2+7,1.6,4.2,trim,"gold")
    if detail:
        for d in (-1,1):ridge_tip(x+d*(ridge+2),y+rise+3,z,d,1 if royal else .76)
        for d in range(-int(ridge//8),int(ridge//8)+1):
            B(x+d*8,y+rise+1.4,z+2.9,1.15,2.4,.7,trim,"gold")

def dougong(x,y,z,w):
    # Interleaved flying and transverse arms carry the overhanging rafters.
    B(x,y-6,z,w*.37,4.5,5.2,LAC,"wood")
    B(x,y-3,z,w*.65,2.35,6.6,JADE,"wood")
    B(x,y-2,z+3,w*.29,2.8,8.,OCHRE,"wood")
    B(x,y,z,w,2.,7.,OX,"wood")
    B(x,y+.2,z+3.6,w*.87,1.13,.65,SUN,"gold")
    for d in (-1,1):
        a=(x+d*1,y-5,z+2); b=(x+d*w*.38,y+1.4,z+2.8)
        L(a,b,2.35,RED,"wood")
        L(shift(a,z=1.28),shift(b,z=1.28),.65,GOLD,"gold")
        B(x+d*w*.4,y+1,z+3,2.9,2.,5,SEA,"wood")
    L((x,y-6,z+2),(x,y+3,z+13.5),3.5,OCHRE,2.4,"wood")
    B(x,y+3,z+13.5,4.5,3.35,2.5,RED,"wood")
    B(x,y+3,z+14.8,2.3,1.4,.5,GOLD,"gold")

def column(x,y,z,h,r=3.2,c=RED,detail=1):
    if detail==0:
        B(x,y+h*.5,z,r*1.7,h,r*1.7,c,"wood")
        return
    B(x,y+1.4,z,r*3.15,2.8,r*3.15,STONE,"stone")
    pole(x,y+2.75,z,4.2,r*1.47,"bcc0b3",8,r*1.17,"stone")
    pole(x,y+6.8,z,h-7,r,c,9,r*.89,"wood")
    for hh in (7.,h-9.2,h-3.):
        pole(x,y+hh,z,1.25,r*1.14,GOLD,8,mat="gold")
    pole(x,y+8.3,z,2.,r*1.04,LAC,8,mat="wood")
    B(x,y+h-.6,z,3*r,3.2,2.75*r,OX,"wood")

def stairs(x,z,w,h,n):
    for j in range(n):
        top=h*(n-j)/n
        zz=z+j*5.2+2.6
        B(x,top*.5,zz,w,top,5.2,"8b8980","stone")
        B(x,top-.57,zz,w+1.3,1.42,5.7,"dabd93","stone")
        for d in (-1,1):B(x+d*(w*.5+3),top*.5+.6,zz,5.2,top+1.4,5.2,"9b9281","stone")
    for d in (-1,1):
        L((x+d*(w*.5+3),h+2.8,z),(x+d*(w*.5+3),2.3,z+5.2*n),4.7,"dfc69f",2.5,"stone")

def lattice(x,y,z,w,h,kind=0,rich=False):
    # Bottom panels and alternating paper panes with a fitted fretwork edge.
    paper=("ffd693","9db2aa","eda55e","eaca8d")[kind]
    panel(x,y,z,w,h,PLUM,"wood")
    panel(x,y,z+.45,w-3,h-3,paper,"paper" if kind!=1 else "plaster")
    bays=max(2,round((w-3)/5.3))
    for k in range(1,bays):
        px=x+(k/bays-.5)*(w-3)
        panel(px,y,z+.86,1.1,h-2,OX,"wood")
    for hh in (-.31,.3):
        panel(x,y+h*hh,z+1,w-1,1.1,PLUM,"wood")
    for d in (-1,1):
        B(x+d*(w/2-.4),y,z+1.1,2.2,h+1.6,2.8,RED if rich else OX,"wood")
        B(x,y+d*(h/2-.3),z+1.2,w+2.,2.1,2.6,OCHRE,"wood")
        if rich:panel(x+d*(w/2-.4),y,z+2.6,.55,h,GOLD,"gold")
    if rich or w>24:
        for k in range(bays):
            px=x+((k+.5)/bays-.5)*(w-3)
            for d in (-1,1):
                panel(px,y+h*d*.395,z+1,.83,h*.16,OX,"wood")
        for j in (-1,1):panel(x,y+h*.085*j,z+.93,w-2,.98,PLUM,"wood")
        hh=min(h*.213,w*.22)
        points=[(x+u*hh,y+v*hh,z+2.06) for u,v in [(0,-1),(-1,0),(0,1),(1,0)]]
        F(points,OX,"wood")
        for a,b in zip(points[-1:]+points,points):strip(shift(a,z=.12),shift(b,z=.12),.88,GOLD,"gold")
        F([(x+(a-x)*.54,y+(b-y)*.54,k+.2) for a,b,k in points],RED if rich else OCHRE,"wood")
        panel(x,y,z+2.46,1.6,1.6,SUN,"gold")

def door(x,y,z,w,h,royal):
    B(x,y+h*.5,z,w+3,h,2,INK)
    for s in (-1,1):
        a=x+s*w*.245
        B(a,y+h*.485,z+1.4,w*.475,h*.97,2,LAC if royal else OX,"wood")
        lattice(a,y+h*.725,z+2.6,w*.41,h*.40,1,royal)
        for d in (-1,1):panel(a+d*w*.18,y+.253*h,z+2.68,1.4,h*.41,WOOD,"wood")
        for k in (.036,.47):panel(a,y+h*k,z+2.72,w*.424,1.26,BRASS,"gold")
        for j in range(3):
            for k in range(3):
                u=a+(j-1)*.116*w
                panel(u,y+h*(.133+.115*k),z+2.74,1.08,1.08,HONEY,"gold")
        E(x+4*s,y+h*.38,z+3.04,1.81,1.81,1.12,GOLD,6,3,"gold")
        ring(x+4*s,y+h*.342,z+4.,1.9,.55,GOLD,9)
    B(x,y+.95,z+3,w+4,1.9,5.1,BRASS,"gold")

def hall(x,z,y,w,depth,h,key,sign="",detail=1,upper=False):
    # z measures the south edge of the podium rather than the wall centre.
    royal=key=="king"
    post=RED if key not in ("dusk","smoke") else "973635"
    wall=("d99a63" if royal else "efd3a3")
    plinth=5. if upper else 10.5 if royal else 7.
    front=z-12 if not upper else z-7
    back=z-depth
    y0=y+plinth
    under=y0+h
    B(x,y+plinth*.45,z-depth*.5,w,plinth,depth,OX if upper else "88847b","wood" if upper else "slate")
    B(x,y0-.88,z-depth*.5,w+3,2.,depth+3,HONEY if upper else "d3bc99","wood" if upper else "stone")
    B(x,y0+h*.5,(front+back)*.5,w-8,h,front-back,wall,"plaster")
    B(x,y0+6.,(front+back)*.5,w-5,12,front-back+.8,RED if royal else OAK,"wood")
    B(x,y0+13.,(front+back)*.5,w-4,2.6,front-back+2.,OCHRE,"wood")
    top=under-9.
    n=5 if w>152 else 3
    bay=(w-12)/n
    if not upper and detail:stairs(x,z,bay+6,plinth,4 if royal else 3)
    for i in range(n):
        xx=x+(i-(n-1)*.5)*bay
        if not upper and i==n//2:
            door(x,y0,front+1,bay-5,h-11.5,royal and detail)
        elif detail:
            wh=h-18-(8 if upper else 12)
            lattice(xx,y0+wh*.5+(9 if upper else 14),front+.9,bay-6,wh,(2 if royal else i%4),royal)
            B(xx,y0+(6 if upper else 7),front+1.4,bay-5,8,2,LAC if royal else WOOD,"wood")
            panel(xx,y0+7,front+2.49,bay-8,5,BRASS,"wood")
            panel(xx,y0+7,front+2.64,bay-10,3,OX,"brocade")
        else:
            panel(xx,y0+h*.48,front+1,bay-6,h*.57,OX,"wood")
            for a in (-1,0,1):panel(xx+a*(bay*.23),y0+h*.48,front+1.5,bay*.18,h*.48,HONEY,"glow")
    for d in (-1,1):
        for j in range(4):
            zz=front-(j+.5)*(front-back)/4
            ww=(front-back)*.2
            B(x+d*(w*.5-3.3),y0+h*.51,zz,2.,h*.51,ww,PLUM,"wood")
            B(x+d*(w*.5-2.1),y0+h*.51,zz,.75,h*.43,ww*.84,SILK)
            for u in (-1,0,1):
                B(x+d*(w*.5-1.6),y0+h*.51,zz+u*ww*.22,.8,h*.43,1.24,OX,"wood")
            if detail:B(x+d*(w*.5-1.3),y0+h*.55,zz,1,1.4,ww,OX,"wood")
        for j in (0.,.5,.98):
            B(x+d*(w*.5-3),y0+h*.5,back+j*(front-back),5,h,5,post,"wood")
        B(x+d*(w*.5-2.6),top+3,(front+back)*.5,6,8,front-back+6,SEA if royal else PLUM,"wood")
    B(x,top+1.8,front+3,w,8,5,JADE if royal else SEA,"brocade")
    B(x,top-2.65,front+4,w+2,1.8,6,BRASS,"gold")
    B(x,top+6,front+4,w+2,3.,6,RED,"wood")
    B(x,under+.4,z-depth*.5,w+15,5,depth+13,OX,"wood")
    B(x,under+3.3,z-depth*.5,w+19,1.5,depth+16,OCHRE,"wood")
    for k in range(n+1):
        xx=x+(k-n*.5)*bay
        column(xx,y0,front+5,h-1.5,3.75 if royal else 3.1,post,detail)
        if detail:dougong(xx,under-.9,front+5.4,min(17.,bay*.66))
    if detail:
        for k in range(n):
            xx=x+(k-(n-1)*.5)*bay
            if royal:dougong(xx,under-.42,front+5.45,13.5)
            for u in (-.28,0,.28):
                B(xx+bay*u,under+3,front+12,1.8,1.8,15,BRASS,"wood")
        if sign:plaque(sign,x,top+.35,front+19.7,max(39,bay+5,len(sign)*17.5),19.5 if royal else 16,INK2 if royal else MOSS)
        positions=(-1.60,1.60,-.69,.69) if royal and not upper else (-.93,.93)
        for j,f in enumerate(positions):
            xx=x+bay*f
            zz=front+15.8
            r=7.4 if royal and not upper else 5.55
            L((xx,under+3,zz),(xx,under-12,zz),.71,BRASS,"gold")
            lamp(xx,under-15,zz,r,"d53420" if j<2 else "e85b28",lit=(royal and not upper and j<2))
    if upper:
        B(x,y0+11,z,w+4,2.4,2.3,RED,"wood")
        B(x,y0+4,z,w,1.7,2.3,OX,"wood")
        count=int(w//9)
        for i in range(count+1):
            xx=x+(i/count-.5)*w
            B(xx,y0+6,z,1.9,13,1.9,RED,"wood")
            if i%2==0:B(xx,y0+13,z,2,2,2,SUN,"gold")
    return under+6.

def tower():
    GROUP("WenxianPagoda")
    x,z=568,203
    base=0.
    for j,(w,depth,h,rise) in enumerate(((218,120,66,43),(162,88,46,36),(123,70,43,32),(86,57,39,34))):
        y=hall(x,z+depth*.5,base,w,depth,h,"king","问仙塔" if not j else "",1,j>0)
        roof(x,y,z,w+40,depth+37,rise,"king")
        base=y+rise*.58
        if j<3:
            B(x,base-5,z,w*.79,12.,depth*.80,SEA,"wood")
            B(x,base-2,z,w*.79+3,2.3,depth*.80+3,GOLD,"gold")
    roof_y=y+rise+3.
    pole(x,roof_y,z,42.,1.8,GOLD,8,.3,"gold")
    for i in range(5):
        p=8.-i*1.1
        pole(x,roof_y+3+i*4.9,z,3,p,BRASS,10,p*.48,"gold")
        pole(x,roof_y+3+i*4.9,z,.7,p,SUN,10,mat="gold")
    E(x,roof_y+33,z,4.6,6,4.6,GOLD,10,4,"gold")

def shop(name,x,z,w,depth,h,key,text="",detail=1,base=0.):
    GROUP(name)
    original=name in ("Teahouse","Bakery","Weavery","Brewery")
    e=hall(x,z,base,w,depth,h,key,"" if original else text,detail)
    roof(x,e,z-depth/2,w+28,depth+28,34 if w<160 else 41,key,detail)
    if detail and text:
        a=x+w*.36
        L((a,e-9,z-6),(a,e-9,z+22),1.55,BRASS,"wood")
        pole(a,e-17,z+21,8,.82,OX,5)
        plaque(text[:1],a,e-26,z+21,16,19,LAC)
        L((a,e-35,z+21),(a,e-41,z+21),1.65,GOLD,"gold")

def avenue(x0,z0,x1,z1,tile,size=(35.,17.5)):
    # Keep gaps shallow so that pale flags do not turn into a grid of black lines.
    tw,td=size
    B((x0+x1)/2,-.86,(z0+z1)/2,x1-x0,1.33,z1-z0,tint(tile,-52),"stone")
    for j in range(ceil((z1-z0)/td)):
        z=z0+j*td
        for i in range(-1,1+ceil((x1-x0)/tw)):
            start=x0+(i+.5*(j%2))*tw
            x=max(x0,start)
            w=min(x1,start+tw)-x
            d=min(td,z1-z)
            if w<1.1 or d<1:continue
            hue=tint(tile,uniform(-11,9))
            a=.39
            k=uniform(.43,1.82)
            yy=uniform(-.09,.09)
            F([(x+a,yy,z+a),(x+w-a,yy,z+a),(x+w-a,yy,z+d-k),
               (x+w-k,yy,z+d-a),(x+k,yy,z+d-a),(x+a,yy,z+d-k)],hue,"stone")
            Q((x+a,yy,z+a),(x+w-a,yy,z+a),(x+w-a,yy+.08,z+a+.76),(x+a,yy+.08,z+a+.76),tint(hue,13),"stone")
            if rng.random()<.22:
                u=x+w*.75
                T((u,.13,z+a),(u+1.1,.13,z+a),(u-2,.13,z+4),tint(hue,-37),"stone")
                T((u-2,.14,z+4),(u-1.56,.14,z+3.1),(u-5,.14,z+3),tint(hue,-25),"stone")

def ground():
    GROUP("QingheAvenues")
    B(384,-5.32,18,1970,10,1320,"779552","stone")
    avenue(-556,226,338,552,"c8ae90")
    avenue(338,226,790,552,"b8afa2",(31.,19.))
    avenue(790,226,1368,552,"c8ae90")
    avenue(846,-575,1008,226,"bdac91",(32.4,16.))
    avenue(986,552,1250,688,"c6b38e",(33.,16.))
    # Contrasting borders define pedestrian walks, drains and stair heads.
    for x in [338,790]:
        for d in [-1,1]:
            B(x+d*3.6,.09,373,1.35,.16,289,"817766","stone")
        B(x,.12,373,5.6,.19,289,"e7cc9e","stone")
    for x in [850,1004]:
        B(x,.14,-166,5,.32,783,"897965","stone")
        for d in [-1,1]:B(x+d*3.8,.14,-166,1.46,.32,783,"efd29b","stone")
    for x0,x1 in [(-531,332),(797,849),(1005,1795)]:
        for z in [334,459]:
            if z==459 and x0==797:continue
            for off,w,c in [(-5,1.75,"987e67"),(-2,4.3,"f1d6a2"),(1.24,1.35,"927961")]:
                B((x0+x1)*.5,.13,z+off,x1-x0,.22,w,c,"stone")
    for z in range(26,210,19):
        B(928,.24,z,142,.58,1.5,"b2a583","stone")
        B(928,.28,z-1.68,142,.58,1.36,"f3d299","stone")
        for x in (865,991):B(x,.6,z-8,7.,1.1,15.7,"b59e79","stone")
    # Octagonal court and inlaid double circle, with eight trigrams in brass.
    GROUP("TwelveHours")
    x,z=568,397
    for r,h,w,col in [(132,.17,9.4,"ada48d"),(130,.22,4.1,"dfc58d"),(126,.26,1.9,"8d7651"),
                    (119,.22,1.1,"958c73"),(111,.21,1.5,"b7a78c"),(87,.21,2.,"ad9d7f"),(85,.24,.8,"edd099")]:
        band(x,h,z,r,w,col,72,"stone",aspect=.82)
    for i in range(48):
        a=tau*i/48
        long=i%4==0
        X,Z=x+cos(a)*126,z+sin(a)*126*.82
        if long:
            circle(X,.31,Z,6.7,0,"877056",8,"stone")
            circle(X,.39,Z,5.4,0,"efd799",8,"gold")
            circle(X,.45,Z,3.9,0,"b88a4c",8,"gold")
            circle(X,.53,Z,2.5,0,"ffde90",4,"gold")
        else:
            B(X,.32,Z,4.5,.14,.98,"907651",a,"stone")
    for n in range(8):
        a=n*pi/4
        u,v=cos(a),sin(a)
        def p(along,across,h=.3):
            return x+u*along-v*across,h,z+(v*along+u*across)*.82
        T(p(8,0),p(26,-8),p(48,0),"ae9666","stone")
        T(p(8,0),p(26,8),p(48,0),"ebcf96","stone")
        Q(p(12,0,.36),p(25,4,.36),p(39,0,.36),p(25,-4,.36),"d1bf98","stone")
        T(p(51,0),p(61,2),p(69,0),"b5a07e","stone")
        T(p(51,0),p(61,-2),p(69,0),"ebcc90","stone")
        for b in range(3):
            d=94+4.7*b
            segs=[(-9,-1.8),(1.8,9)] if n&(1<<b) else [(-9,9)]
            for j,k in segs:
                Q(p(d,j),p(d,k),p(d+2.35,k),p(d+2.35,j),"998762","stone")
    circle(x,.47,z,9,0,"88765d",18,"stone")
    circle(x,.54,z,7.4,0,"ecd39c",16,"gold")
    circle(x,.59,z,5,0,"c69555",12,"gold")
    band(x,.64,z,3.5,1.3,SUN,8,"gold")

def standing_lamp(x,z,h=47,lit=False):
    B(x,1,z,17,2,17,"706a6e","stone")
    B(x,3,z,15,2.1,15,"c2b9a3","stone")
    B(x,h*.29,z,8,h*.46,8,"848288","stone")
    for d in (-1,1):
        panel(x+d*2.8,h*.28,z+4.2,.76,h*.34,"bca991","stone")
    B(x,h*.52,z,12,3.,12,"c5ad84","stone")
    B(x,h*.59,z,17,2.4,17,PLUM,"wood")
    B(x,h*.733,z,11,h*.248,11,"ffad42","glow")
    for a in (-1,1):
        for b in (-1,1):
            B(x+a*5.63,h*.734,z+b*5.63,1.6,h*.266,1.6,OX,"wood")
    B(x,h*.756,z,12.35,1.17,12.35,BRASS,"gold")
    B(x,h*.86,z,17.4,1.55,17.4,OX,"wood")
    B(x,h*.90,z,19.2,1.2,19.2,HONEY,"gold")
    pole(x,h*.912,z,h*.18,13.45,MOSS,4,.8,"roof")
    E(x,h*1.101,z,2.32,3.25,2.32,GOLD,6,3,"gold")
    if lit:m.light(x,h*.68,z+8,"ffb553",50,.58)

def banner(x,z,h,key="red",s=1):
    cloth,trim=(("bc3029","ffbc45") if key=="red" else ("195964","e4c16f"))
    B(x,2,z,10.6,4,10.6,"7b7b79","stone")
    B(x,4.4,z,9,1.4,9,"d7c9ae","stone")
    pole(x,4,z,h-4,1.65,OX,7,1.16,"wood")
    pole(x,h-6,z,6,1.49,BRASS,7,mat="gold")
    E(x,h+1.2,z,2.24,3.24,2.24,SUN,7,3,"gold")
    B(x+s*8,h-6,z,27,1.8,1.54,PLUM,"wood")
    for d in (-4,21):B(x+d*s,h-6,z,1.87,2.65,2.65,GOLD,"gold")
    def p(i,j,t=.0):
        return x+s*(3+i*15+1.2*j*j),h-7-j*(h*.60+8.*(1.-abs(i*2-1))*(j**7)),z+sin(i*tau+.61+j*5.)*1.02+t+j*j*2
    for jj in range(6):
        for ii in range(6):
            j,k=jj/6,(jj+1)/6
            u,v=ii/6,(ii+1)/6
            Q(p(u,j),p(v,j),p(v,k),p(u,k),tint(cloth,sin(ii*2.)*10.),"silk")
    for u in (.1,.86):
        for jj in range(5):
            j,k=jj/5,(jj+1)/5
            Q(p(u,j,.65),p(u+.05,j,.65),p(u+.05,k,.65),p(u,k,.65),trim,"leaf")
    a,b,c,d=p(.5,.10,1.4),p(.81,.29,1.4),p(.5,.5,1.4),p(.19,.29,1.4)
    for start,end in [(a,b),(b,c),(c,d),(d,a)]:
        strip(start,end,1.36,SUN,"leaf")
    L(p(.5,.22,1.5),p(.5,.74,1.5),.84,trim,"leaf")

def jade_platform():
    GROUP("ScaleOfBreaths")
    x,z=568,313
    # The base matches the old blocked area (95 x 48) at the north edge.
    def course(y,h,r,d,col,mat):
        now=[(x+cos(tau*j/20)*r,y,z+sin(tau*j/20)*d) for j in range(20)]
        m.shell([shift(a,y=h) for a in now],now,col,mat)
    course(.3,2.3,47,21.4,"776c6b","stone")
    course(2.6,2,45.5,20.6,"e0c492","stone")
    course(4.6,3.25,41,19.2,"385459","stone")
    course(7.85,1.2,42.8,19.7,BRASS,"gold")
    course(9.05,1.,42.6,19.2,GOLD,"gold")
    course(10.05,1.2,39,18.5,MOSS,"gold")
    band(x,11.45,z,35,1.1,CELADON,36,"glow",aspect=.46)
    band(x,11.52,z,28,.74,SUN,36,"gold",aspect=.44)
    for j in range(12):
        a=tau*(j+.5)/12
        xx=x+cos(a)*38.94
        zz=z+sin(a)*17.7
        B(xx,12.42,zz,3.14,2.66,2.56,GOLD,a,"gold")
        E(xx,14.2,zz,1.52,1.4,1.45,"85ffe7",5,2,"glow")
    # Paired standing arcs have separate front and back lips and raised markers.
    cy,cz=30,304
    for r,w,v,col,mt in [(37.5,6.,0.,OX,"wood"),(37.85,1.05,1.27,SUN,"gold"),(36.11,2.7,1.43,BRASS,"gold"),(33.,1.34,1.7,GOLD,"gold"),(30.,.74,1.91,"8affde","glow")]:
        ring(x,cy,cz+v,r,w,col,46,mt,-pi*.12,pi*1.24)
    for j in range(39):
        ang=-pi*.12+pi*1.24*j/38
        def pt(r,zz):
            return x+cos(ang)*r,cy+sin(ang)*r,cz+zz
        if j:
            a=ang-pi*1.24/38
            Q(pt(37.5,-1),pt(37.5,1.35),(x+37.5*cos(a),cy+37.5*sin(a),cz+1.35),(x+37.5*cos(a),cy+37.5*sin(a),cz-1),BRASS,"gold")
        L(pt(32,1.94),pt(38 if j%3==1 else 35,1.94),1.23 if j%3==1 else .68,SUN,"gold")
        if j%6==1:E(*pt(35,3.25),2.56,2.56,1.66,"85ffe5",6,3,"glow")
    for d in (-1,1):
        B(x+34*d,17.6,cz+1.5,8,12,8,INK2,"stone")
        B(x+34*d,22.4,cz+1.5,9,2,9,GOLD,"gold")
        B(x+34*d,14,cz+1.5,10,2,10,BRASS,"gold")
        C((x+27*d,13,z),(x+34*d,24,z-2),2.11,GOLD,6,1.38,"gold")
    E(x,68,cz,5.7,5.7,3.8,GOLD,9,4,"gold")
    E(x,68,cz+2.6,3.51,3.51,2.1,"95ffee",8,4,"glow")
    pole(x,11.2,z,4,18,SEA,14,14,"stone")
    pole(x,15.2,z,1.3,14,SUN,14,mat="gold")
    for j in range(10):
        a=tau*j/10
        def pt(r,h,delta=0):
            return (x+r*cos(a+delta),h,z+r*sin(a+delta))
        tip=pt(17,24)
        T(pt(9,16),pt(14,18,-.4),tip,JADE,"gold")
        T(pt(9,16),pt(14,18,.4),tip,"a3e1b9","gold")
        L(pt(14,18,-.4),tip,.90,GOLD,"gold")
    # A crystal cut in eight facets, with a luminous edge on the sunward side.
    top,foot=(x,58,z),(x,18,z)
    faces=[(x+14*cos(tau*i/8),37,z+11*sin(tau*i/8)) for i in range(8)]
    for j in range(8):
        a,b=faces[j],faces[(j+1)%8]
        T(a,b,top,["2ba99d","36c9b3","b3ffda","5bedd0"][j%4],"glow")
        T(a,b,foot,["12606c","1b967a","34d6c1","1f8893"][j%4],"glow")
        if j%2==0:
            L(a,foot,.71,"498d70","gold")
            L(a,top,.64,"dbffe4","glow")
    m.light(x,38,z+14,"68ffda",83,1.65)

def vase(x,y,z,r,clr=SEA,shape=0):
    # Turned body, unglazed rim, contrasting collar and hollow mouth.
    profiles=(
        ((0,.57),(.31,.80),(.98,1.01),(1.37,.74),(1.49,.88),(1.62,.85)),
        ((0,.67),(.86,.94),(1.14,.86),(1.42,.55),(1.62,.68),(1.76,.68)),
        ((0,.49),(.46,.75),(.97,.85),(1.42,.38),(2.01,.41),(2.12,.53)),
    )
    stack=profiles[shape]
    for i,((h,w),(k,v)) in enumerate(zip(stack,stack[1:])):
        lo,hi=y+r*h,y+r*k
        a=[(x+r*w*cos(tau*j/8),lo,z+r*w*sin(tau*j/8)) for j in range(8)]
        b=[(x+r*v*cos(tau*j/8),hi,z+r*v*sin(tau*j/8)) for j in range(8)]
        for j in range(8):Q(a[j-1],a[j],b[j],b[j-1],clr if i<4 else HONEY)
    height=y+r*stack[-1][0]
    circle(x,height+.1,z,r*(stack[-1][1]-.15),0,INK,8)
    band(x,height+.19,z,r*stack[-1][1],r*.11,HONEY,8,"gold")
    return height

def chest(x,y,z,w=17,turn=0):
    B(x,y+w*.364,z,w,w*.728,w*.85,OAK,turn,"wood")
    def at(u,v,ww,dd,h,hh,c):
        B(x+u*cos(turn)-v*sin(turn),y+h,z+u*sin(turn)+v*cos(turn),ww,hh,dd,c,turn,"wood")
    for d in (-1,1):
        for h in (.08,.70):at(0,0,w+1.9,w*.85+1.7,h*w,1.75,WOOD)
        at(d*w*.35,0,1.6,w*.85+2.,w*.395,w*.79,OX)
        at(0,d*.445*w,w,.62,w*.366,.68,OCHRE)

def canopy(x,y,z,rx,depth,col,front):
    # Scalloped fabric awning. Reverse its valance for south-edge stalls.
    stripe=rx*2/9.
    for i in range(9):
        left=x-rx+i*stripe
        right=left+stripe
        tone=col if not i%2 else SILK
        xmid=(left+right)/2
        for sign in (front,-front):
            length=depth if sign==front else 15
            drop=10 if sign==front else 5
            def p(u,t):
                swell=sin(pi*(u-left)/stripe)
                return u,y-drop*t**1.3-1.48*sin(t*pi)+.77*swell*sin(t*2.6),z+sign*t*length
            for a,b in ((0,.27),(.27,.57),(.57,.78),(.78,.85),(.85,.94),(.94,1.)):
                for x0,x1,light in ((left,xmid,-6),(xmid,right,7)):
                    color=tint(tone,light)
                    if a==.78 and sign==front:color=BRASS if i%2 else GOLD
                    Q(p(x0,a),p(x1,a),p(x1,b),p(x0,b),color,"silk")
                if sign==front:
                    Q(shift(p(left,a),y=.12),shift(p(left+.63,a),y=.12),shift(p(left+.63,b),y=.12),shift(p(left,b),y=.12),tint(tone,-34))
            if sign==front:
                yy=y-drop
                zz=z+sign*length
                F([(left,yy,zz),(right,yy,zz),(right,yy-4.1,zz+.48*sign),
                    (right-2,yy-6.2,zz+.53*sign),(xmid,yy-7,zz+.55*sign),
                    (left+2,yy-6.2,zz+.53*sign),(left,yy-4.1,zz+.48*sign)],tint(tone,-10),"silk")
                if i%2==0:
                    F([(xmid+u,yy-3+v,zz+.84*sign) for u,v in ((0,2.3),(2.,0),(0,-2.3),(-2.,0))],HONEY,"gold")
                    panel(xmid,yy-3,zz+1*sign,1.47,1.52,OX,"wood")
                    C((xmid,yy-6.6,zz+.58*sign),(xmid,yy-9.5,zz+.87*sign),.39,BRASS,5,.88,"silk")
    B(x,y+.42,z,rx*2+3.,1.58,1.9,BRASS,"wood")

def stall(n,x,z,goods,back=False):
    GROUP("hide_Stall_%02d"%n)
    s=-1 if back else 1
    palette=("c34b3b","277c77","e79037","8f4265")
    w=83.
    B(x,9,z,w,18,25,OX,"wood")
    for i in range(11):
        B(x+(i-5)*7.4,10,z,6.67,15,26,tint(WOOD,uniform(-10,10)),"wood")
    for h in (3,14.9,18.3):B(x,h,z,w+2,2.3,28.3,OCHRE if h==18.3 else PLUM,"wood")
    for a in (-1,1):
        for b in [-1,1]:
            xx=x+a*39; zz=z+b*11.
            post_h=(43 if back else 47) if b*s>0 else (48 if back else 53)
            B(xx,post_h*.5,zz,2.35,post_h,2.35,OX,"wood")
            if b*s>0:
                B(xx,29.,zz,2.8,1.5,2.8,HONEY,"gold")
                B(xx,44,zz,3.9,2.,3.9,OCHRE,"wood")
        L((x+a*38,37,z+11*s),(x+a*27,46,z+11*s),1.76,WOOD,"wood")
    B(x,45,z+s*11,w+5,2,3,OAK,"wood")
    canvas_y=56. if not back else 51.
    canopy(x,canvas_y,z-9*s,47,26,palette[goods],s)
    for a in (-1,1):
        B(x+a*39,canvas_y-6.,z-10*s,3.,11.,3.,OX,"wood")
        if not back:lamp(x+a*40,34.8,z+17.,3.25,"df4824",False,False)
    for u in (-30,-10,10,30):
        panel(x+u,9.6,z+13.2,15,8.8,OAK,"wood")
        panel(x+u,9.6,z+13.45,13.5,7.1,WOOD,"wood")
        panel(x+u,9.6,z+13.6,12.3,5.98,OX,"wood")
        for dx in (-4.6,4.6):
            panel(x+u+dx,9.6,z+13.75,.84,3.4,HONEY,"gold")
        for d in (-1,1):
            strip((x+u-d*2.,9.6,z+13.75),(x+u,9.6+d*1.86,z+13.75),.7,HONEY)
            strip((x+u,9.6+d*1.86,z+13.75),(x+u+d*2.,9.6,z+13.75),.7,HONEY)
    if goods in (0,2):
        fruit_colors=("ed6741","afca51","ffac33","c9657a","#feedbf") if not goods else ("fcc467","e36243","9aa84d","a85d89","ef8c32")
        for j,col in enumerate(fruit_colors):
            a=x+(j-2)*14.6
            B(a,21.6,z,14.4,3.9,19,WOOD,"wood")
            B(a,23.59,z,13.4,.46,17.,PLUM,"wood")
            for row in range(3):
                for k in range(3):
                    xx=a+(k-1)*4.34
                    yy=25.12+uniform(-.38,.52)
                    zz=z+(row-1)*4.7
                    E(xx,yy,zz,2.5,2.65,2.5,tint(col,uniform(-12,10)),5,3)
                    if k==0 or row==1:
                        T((xx,yy+2.13,zz),(xx-1,yy+3.49,zz+1.3),(xx-2.81,yy+2.4,zz-.22),HERB)
            E(a,28.,z,2.7,2.75,2.68,col,6,3)
    elif goods==1:
        for k,c in enumerate([SEA,RED,"6b5c4d",JADE]):
            u=x+(k-1.5)*18
            vase(u,19.6,z,7.9,c,k%2)
            panel(u,26.9,z+7.76,4,4.8,SILK)
        for i in range(6):vase(x+(i-2.5)*11.7,19.7,z+10.5*s,3.2,"c08d65" if i%2 else SAND,2)
    else:
        for j,c in enumerate([JADE,"bc3e38",SILK,"9685ae"]):
            a=x+(j-1.5)*18.
            for i in range(3):
                y=21.8+i*4.9
                B(a,y,z,16.5,4.7,18.4,tint(c,12*i),"solid")
                for d in (-1,1):B(a+d*4,y,z,1.2,4.9,19.,SILK if c!=SILK else GOLD,"solid")
    if not back:
        # Knotted banner hanging over one corner of the stall.
        plaque(("香","酒","茶","布")[goods],x+28.6,37.1,z+18.2,13.4,14.2,OX)
        for d in (-1,1):pole(x+28.6+d*4,42,z+18.2,5,.41,OAK,4)

def parasol(x,z,r,key=0):
    GROUP("hide_Parasol_%d"%int(x))
    top=r*.49+36
    c1,c2=(("b92f33","cf4d35"),(SEA,JADE),(RED,"ea6b39"))[key]
    pole(x,0,z,top+1,1.23,OAK,7,mat="wood")
    B(x,1.32,z,11,2.62,10,STONE,"stone")
    for j in range(16):
        def pt(i,d):
            a=tau*(i+j)/16
            return x+r*cos(a)*d,top-r*(.07*d+.27*d*d),z+r*sin(a)*d
        col=c1 if j%2 else c2
        T((x,top,z),pt(0,.38),pt(1,.38),col)
        Q(pt(0,.38),pt(1,.38),pt(1,1),pt(0,1),col)
        for u,v in ((0,.38),(.38,1)):
            L(shift(pt(0,u),y=.21),shift(pt(0,v),y=.21),.64,SILK)
        L(pt(0,1),pt(1,1),.95,HONEY,"wood")
        if not j%2:
            a=pt(0,1)
            T(shift(a,x=-1.6),shift(a,x=1.6),shift(a,y=-4),GOLD)
    pole(x,top-.25,z,1.4,4.29,BRASS,8,2.36,"gold")
    E(x,top+1.7,z,1.74,2.6,1.7,SUN,6,3,"gold")

def cord(a,b,n,slack=8,r=4.5):
    def p(t):return tuple(a[i]*(1-t)+b[i]*t-(slack*t*(1-t)*4 if i==1 else 0) for i in range(3))
    for j in range(n+1):
        start,end=p(j/(n+1)),p((j+1)/(n+1))
        L(start,end,.64,OX,"wood")
        if j!=n:
            L(end,shift(end,y=-4),.42,GOLD)
            lamp(*shift(end,y=-4-r),r,"da3427" if j%2==0 else "f18024")

def wall(x1,x2,z,h,depth=24,tiles=True):
    span=x2-x1
    B((x1+x2)/2,h*.5,z-depth/2-.7,span,h,depth,"686a72","stone")
    # Ashlar courses. The outermost cap is wide enough to cast a shadow.
    n=round(h/10)
    for j in range(n):
        a=x1-10*(j%2)
        while a<x2:
            w=uniform(20,32)
            aa,bb=max(x1,a),min(x2,a+w)
            if bb-aa>1.5:
                panel((aa+bb)/2,(j+.5)*h/n,z,bb-aa-.88,h/n-.89,tint("938f82",uniform(-14,14)),"stone")
            a+=w
    B((x1+x2)/2,h-.38,z-depth*.5,span+2,3.64,depth+3.1,"ccc2a6","stone")
    B((x1+x2)/2,h+1.85,z-depth*.5,span+3,1.9,depth+3.8,INK2,"roof")
    if tiles:
        for k in range(int(span/4.7)):
            xx=x1+2.3+k*4.7
            L((xx,h+2.56,z+2.74),(xx,h+7.1,z-depth*.56),4.21,tint("41656e",uniform(-15,15)),1.51,"roof")
        B((x1+x2)/2,h+7,z-depth*.56,span+2,2.64,3.55,SEA,"roof")

def gateway():
    # The arch stands just beyond the walk mask, so the approach stays open.
    GROUP("PassOfQinghe")
    x,z=928,-29
    for d in (-1,1):
        xx=x+d*69
        column(xx,0,z+11,94,5.,RED)
        column(xx,0,z-23,94,5.,RED)
        B(xx,85,z-5,11,8,58,OX,"wood")
        L((xx,62,z+9),(x+35*d,79,z+9),3.6,LAC,"wood")
        dougong(xx,89,z+15,24)
        lamp(xx-d*12,66,z+25,7.5,"db3e21")
        L((xx-d*12,76,z+25),(xx-d*12,90,z+25),.65,GOLD)
    for y,h,c in [(77,3,GOLD),(80,4,OX),(85,7,SEA),(89.5,3,OCHRE)]:
        B(x,y,z,162,h,34,c,"wood")
    for d in range(-3,4):
        dougong(x+d*19.,90,z+16,17.)
    plaque("清河镇",x,80,z+26,68,23,INK2)
    roof(x,95,z-3,195,73,31,"king")
    GROUP("NorthWall")
    wall(-530,817,150,58)
    wall(1039,1379,150,58)
    for j,(a,b) in enumerate([(688,817),(1039,1168)]):
        mid=(a+b)/2
        GROUP("WatchHouse_%d"%j)
        wall(a,b,153,62,107,False)
        top=hall(mid,149,62,b-a-5,108,47,"reed","",1,True)
        roof(mid,top,95,b-a+27,128,37,"reed")
        for d in (-1,1):
            xx=mid+d*(b-a)*.40
            B(xx,64,155,7,6,6,GOLD,"gold")
            B(xx,42,155,5,40,3,LAC,"wood")
        banner(mid,156,62,"red",-1 if j else 1)
        if j==0:cord((806,93,158),(810,66,76),4,5,4.)
        else:cord((1054,93,158),(1046,66,76),4,5,4.)
    GROUP("GateStreet")
    for xx in (832,1022):
        for zz in (79,120,166):
            standing_lamp(xx,zz,44,lit=(zz==79))

def fence(x1,x2,z,stone=True):
    c,d=("aeab9c","e8d9af") if stone else (OAK,WOOD)
    n=ceil((x2-x1)/22)
    for i in range(n+1):
        xx=x1+(x2-x1)*i/n
        B(xx,8,z,4.,16.,4.,c,"stone" if stone else "wood")
        B(xx,15,z,5.4,1.68,5.5,d)
        if stone:E(xx,17,z,2.1,3.2,2.1,c,5,2,"stone")
    for y in [5.,12.]:B((x1+x2)*.5,y,z,x2-x1,2.5,2.33,d)

LEAVES={
    "apricot":("8a3024","bf5023","e07b28","f4aa38","ffd263"),
    "maple":("722335","a33028","cf4830","ea6b31","ff9945"),
    "blossom":("902b4c","c54864","ec7590","ffabc0","ffd9c6"),
    "mint":("22473c","2b6650","47844e","76a653","bad466"),
    "willow":("385136","597036","799b48","9eb64a","d5d671"),
    "cedar":("1a3442","234855","2b6860","4e8771","84a968"),
}

def blade(x,y,z,u,v,h,w,col,mat="leaf"):
    k=w/(hypot(u,v)+.01)
    pt=(x+u*.48,y+h*.71,z+v*.48)
    a,b=shift(pt,-v*k,z=u*k),shift(pt,v*k,z=-u*k)
    T((x,y,z),a,b,tint(col,-8),mat)
    T(a,b,(x+u,y+h,z+v),col,mat)

def spray(x,y,z,r,count=14):
    if -50<x<2800 and 90<z<1042:
        local=orchard.seed(x,y,z,561)
        orchard.floor_rosette(m,x,y+.24,z,r*.87,local,'fern',15)
        if y<=1.:
            for j in range(4):
                u,v=cos(2.38*j)*r*.54,sin(2.38*j)*r*.49
                orchard.floor_rosette(m,x+u,y+.31,z+v,r*local.uniform(.39,.67),local,'sedge',9)
                if j%2:orchard.fern(m,(x+u,y+.25,z+v),j*2.38,r*.77,local)
    for j in range(count):
        a=uniform(0.,tau)
        k=uniform(.35,1.)*r
        blade(x,y,z,k*cos(a),k*sin(a),uniform(.21,1.10)*r,r*.14,choose([HERB,PINE,BUD,"6aa45a","8dac31"]),"grass")

def flowerpot(x,z,r=8,col=SEA,bloom="rose"):
    y=vase(x,.04,z,r,col)
    spray(x,y,z,r*1.27)
    for j in range(6):
        xx,zz=x+uniform(-.64,.64)*r,z+uniform(-.64,.64)*r
        h=y+uniform(.52,1.33)*r
        L((x,y,z),(xx,h,zz),.51,HERB,"grass")
        f="ffe59c" if j%3==0 else "fb8b87" if bloom=="rose" else "f19f2e"
        E(xx,h,zz,2.49,2.,2.49,f,6,2,"leaf")
        E(xx,h+1.4,zz,1.,.85,1.,GOLD,5,2)

def cluster(x,y,z,r,key,depth=1):
    # Keep layout RNG independent of the number of modeled leaves.
    # Each old branch took 3 samples and the prominent ones another 40.
    for j in range(7):
        for _ in range(3 if j<6 else 2):rng.random()
        if depth:
            for _ in range(4*4+2*3*4):rng.random()
    orchard.grove_tuft(m,x,y,z,r,key,depth)

def tree(x,z,h,r,key="mint",featured=True):
    # Slanting trunk, radial secondary branches and an asymmetrical crown.
    d=uniform(-.16,.16)
    base=(x,-1.6,z)
    elbow=(x+r*d,h*.32,z-r*.14)
    joint=(x-r*d,h*.58,z+r*.05)
    if 96<z<1050 and -45<x<2800:
        orchard.trunk(m,base,elbow,joint,r*.14,orchard.TOWN[key])
    else:
        C(base,elbow,r*.14,OAK,7,r*.095,"wood")
        C(elbow,joint,r*.11,OAK,7,r*.077,"wood")
    count=7 if featured else 4
    for j in range(count):
        t=tau*j/count+.36
        dx,dz=cos(t),sin(t)
        offset=r*uniform(.42,.76)
        top=h*(.57+.12*(j%3)) + r*.06*dx
        start=elbow if j%3==0 else joint
        fork=(x+offset*.71*dx,top-r*.4,z+offset*.58*dz)
        end=(x+offset*dx,top,z+offset*dz)
        C(start,fork,r*.071,OX,6,r*.049,"wood")
        C(fork,end,r*.054,WOOD,5,r*.021,"wood")
        cluster(*end,r*uniform(.42,.62),key,featured and j%2==0)
    cluster(x-r*.08,h-.38*r,z-r*.12,r*.67,key,featured)
    spray(x,.15,z,r*.51,11)

def bamboo(x,z,h,n=7):
    for j in range(n):
        a=uniform(0.,tau)
        k=uniform(0.,22.)
        hx,hz=x+cos(a)*k,z+sin(a)*k
        height=h*uniform(.65,1.17)
        qx,qz=uniform(-8.,8.),uniform(-5.,5.)
        p=lambda d:(hx+qx*d,d*height,hz+qz*d)
        C(p(0.),p(1.),1.23,choose([PINE,"719239","738549"]),5,.77,"wood")
        for j in range(1,6):
            b=p(j/6)
            pole(*b,1,1.31,"c6c874",5)
            if j>1:
                d=(-1)**j
                end=shift(b,uniform(6,15)*d,uniform(6,15),uniform(-5,5))
                L(b,end,.62,HERB,"leaf")
                orchard.bamboo_spray(m,b,end,.88)
                for k in range(5):
                    u=uniform(3,12)*d
                    blade(*end,u,uniform(-7,7),uniform(-8,7),uniform(.7,1.42),choose(["498443",PINE,BUD,"779a45"]))

def drift(x,z,r,key="blossom",n=52):
    pal=LEAVES[key]
    for j in range(n):
        a=uniform(0,tau)
        k=r*uniform(.12,1.)
        u,v=cos(a)*k,sin(a)*k*.55
        p=(x+u,uniform(.84,1.06),z+v)
        c=choose(pal[1:])
        s=uniform(.61,1.90)
        Q(shift(p,-s,0,.13*s),shift(p,y=.13*s,z=s*.54),shift(p,s*.93,.1,s*.15),shift(p,y=.05,z=-s*.61),c,"leaf")

def rock(x,z,w,h,c="6f7d76"):
    a=rng.random()
    E(x,h*.27,z,w,h*.8,w*.69,c,6,3,"stone")
    E(x-w*.1,h*.78,z,w*.63,h*.40,w*.49,tint(c,27),5,2,"stone")
    orchard.crown(m,x+w*.17,h*.62,z+w*.46,w*.49,h*.29,w*.29,'moss',
                  1 if -20<x<1340 and 90<z<1030 else -1)
    spray(x+w*.29,0,z+w*.39,min(w,h)*.75,10)

def pond():
    GROUP("PoolOfLotuses")
    x,z=568,588
    depth,width=.67,111
    circle(x,1.25,z,width,0,"347b71",48,"stone",width*depth)
    # Three bands of progressively lighter animated water toward the edge.
    circle(x,1.37,z,width-5,0,"3dada6",48,"water",(width-5)*depth)
    circle(x,1.55,z,width-13,0,"319f9b",48,"water",(width-13)*depth)
    circle(x,1.73,z,width-29,0,"248c8b",48,"water",(width-29)*depth)
    for j in range(36):
        a=(j+.5)*tau/36
        def p(r,t,h):
            return x+r*cos(a+t),h,z+depth*r*sin(a+t)
        pts=[p(radius,angle,5.1) for radius,angle in [(102,-.085),(112,-.085),(112,.085),(102,.085)]]
        m.shell(pts,[shift(k,y=-6.5) for k in pts],tint("bdb79b",uniform(-17,16)),"stone")
    for i in range(25):
        a=uniform(0,tau)
        rr=uniform(46,94)
        u=x+rr*cos(a)
        v=z+rr*depth*sin(a)
        r=uniform(4,8)
        circle(u,2.31+i*.04,v,r,0,choose(["72a343","b7c853","518b55"]),9,"leaf")
        if i%3==0:
            pole(u,2.4,v,7,.59,HERB,4)
            for j in range(7):
                dx,dz=cos(j*tau/7)*2.85,sin(j*tau/7)*2.85
                blade(u,8,v,dx*1.7,dz*1.7,4.5,1.99,"ffa8a8" if j%2 else "e66984","leaf")
                blade(u,8,v,dx,dz,5.8,1.19,"ffd7bd","leaf")
            E(u,12,v,1.5,1.9,1.5,"ffce66",6,2)
    for x,z in [(424,583),(644,592),(487,655),(644,652)]:
        rock(x,z,uniform(17,24),uniform(16,31))
        cluster(x+15,8,z+9,12,"willow")
    fence(376,452,568,False)
    fence(735,793,568,False)

def courtyard():
    GROUP("RitualStandards")
    for d in (-1,1):
        banner(568+125*d,322,81,"red",-d)
        standing_lamp(568+156*d,304,55,True)
        x=568+d*164
        fence(x-27,x+27,292)
        flowerpot(x-d*14,286,8,JADE)
        flowerpot(x+d*18,281,7,OX)
    GROUP("hide_LowerCourt")
    standing_lamp(401,459,40)
    standing_lamp(734,459,40)
    banner(366,490,61,"green",-1)
    banner(759,490,61,"green",1)
    for x,z in [(373,500),(766,498),(362,526),(765,536)]:
        flowerpot(x,z,7,RED)
    GROUP("CourtMotes")
    for x,z,r,key in [(418,324,61,"blossom"),(727,335,77,"apricot"),(414,483,51,"apricot"),
                    (680,481,61,"blossom"),(563,291,45,"blossom"),(571,523,47,"apricot")]:
        drift(x,z,r,key)
    for i,(x,key) in enumerate([(408,"blossom"),(727,"apricot")]):
        GROUP("hide_CourtTree%d"%i)
        tree(x,256,103,47,key)
        cluster(x+21,13,263,16,"mint")
        cluster(x-17,10,275,12,"willow")
        spray(x+11,0,284,15)

def market():
    shop("Teahouse",103,217,164,107,59,"dusk","茶")
    shop("Bakery",275,229,129,101,55,"rust","香铺")
    shop("Weavery",1103,230,145,95,57,"reed","绣铺")
    shop("Brewery",1262,217,119,94,52,"dusk","酒")
    for i,(x,z,g) in enumerate([(128,285,2),(290,286,0),(1089,288,3),(1200,292,1),
                                 (155,503,2),(294,521,3),(848,523,0),(1097,523,1),(1213,521,3)]):
        stall(i,x,z,g,i>=4)
    for i,(x,z,r) in enumerate([(214,511,27),(707,510,31),(990,484,25),(100,529,26),(1183,530,25)]):
        parasol(x,z,r,i%3)
    GROUP("hide_MarketFurnishings")
    for x,z in [(42,303),(210,300),(345,323),(1025,290),(1260,303),(89,514),(234,529),(844,533)]:
        flowerpot(x,z,8.,choose([OX,SEA,"9d6954"]))
        if x in (42,89,1260,844):chest(x+11,0,z-13,15,uniform(-.25,.25))
    for x,z in [(35,262),(253,255),(306,253),(1048,241),(1153,239),(1260,264)]:
        chest(x,.1,z,18)
        chest(x+18.,0,z+3,15,.17)
        vase(x-3,14,z,5.25,RED,1)
    for x,z in [(56,315),(856,278),(985,290),(1258,325)]:
        banner(x,z,74,"green" if x<900 else "red", 1 if x!=985 else -1)
    for x,z in [(268,340),(806,322),(1258,337)]:
        pole(x,0,z,58,1.35,OX,7,mat="wood")
        B(x+6,54,z,17,2,2,WOOD,"wood")
        L((x+12,54,z),(x+12,50,z),.58,GOLD)
        lamp(x+12,44,z,5.7,lit=(x<1200))
        B(x,1.75,z,9,3.5,9,"90877d","stone")
    for x,z in [(16,324),(193,485),(270,477),(819,497),(1148,477),(1217,473)]:
        spray(x,.2,z,11,10)
    for a,b,n in [((35,56,225),(180,56,231),6),((224,53,247),(324,53,245),4),
                  ((1037,54,244),(1160,54,242),5),((1210,50,233),(1304,50,234),4)]:
        cord(a,b,n,7.4,4.42)
    for x,z,r,key in [(102,383,57,"apricot"),(330,357,39,"blossom"),(1228,399,53,"apricot"),(229,450,37,"maple"),
                        (876,326,58,"maple"),(992,454,41,"blossom"),(737,375,41,"blossom"),(886,188,46,"apricot")]:
        drift(x,z,r,key)

def gardens():
    # Planted pockets correspond to the solid islands in town_walk.png.
    for n,(x,z,r,h,key) in enumerate([(14,272,49,108,"apricot"),(34,498,43,80,"mint"),
            (1000,174,29,76,"maple"),(1278,265,49,97,"mint"),(966,551,45,82,"blossom"),
            (1251,607,42,91,"maple"),(366,590,46,78,"apricot"),(885,589,39,79,"willow")]):
        GROUP("hide_Orchard_%d"%n)
        tree(x,z,h,r,key)
        for sign in (-1,1):
            cluster(x+sign*r*.53,9,z+sign*7,13,"mint",0)
        drift(x,z+21,58,key)
    GROUP("hide_PlumCourt")
    for x,z in [(755,244),(236,537),(480,546),(666,556),(1077,551),(1169,552),(770,195)]:
        flowerpot(x,z,7.4,RED)
    for x,z in [(458,577),(855,550),(998,669),(982,692),(167,587),(774,577),(1330,307),(-59,321),(1168,201),(782,168)]:
        bamboo(x,z,uniform(72,112),5)
    for x,z in [(1103,606),(795,155),(1023,242),(1327,462),(122,551),(727,542),(480,556),(429,585),(936,535)]:
        rock(x,z,15,21)
        cluster(x-7,5,z+8,11,"mint")
    fence(31,182,558,False)
    fence(262,342,559,False)
    # A bench and lane point out the accessible side garden.
    for x,z in [(968,640),(1209,657)]:
        B(x,10,z,48,2.76,11,WOOD,"wood")
        for d in (-1,1):B(x+d*19,4.5,z,4,9,7,OX,"wood")
    for x,z in [(979,653),(1102,657),(1246,587)]:standing_lamp(x,z,38)
    for i in range(170):
        x,z=uniform(-274,1540),uniform(551,762)
        if z>653 or 445<x<730 or 181<x<269 or (945<x<1250 and z<687):continue
        spray(x,-.5,z,uniform(6.,18.5),8)
    orchard.courtyard_gardens(m)

def environs():
    # Rooftops and layered forest keep every edge filled for wide shots.
    for i,(x,z) in enumerate([(-364,227),(-131,199),(-412,1150),(-146,1150)]):
        shop("hide_FarRoof_%d"%i,x,z,196,112,62,choose(["dusk","rust","reed","smoke"]),"",0)
    for j in range(3):
        GROUP("hide_Woods_%d"%j)
        for i in range(8):
            xx=uniform(-390,1505)
            zz=uniform(1180,1370) if j>2 else uniform(-192,101)
            if 810<xx<1036 and zz<200:continue
            if xx>875 and zz>500:zz=max(zz,864.)
            tree(xx,zz,uniform(74,149),uniform(38,74),choose(["mint","apricot","cedar","maple"]),False)
    GROUP("hide_SideGardens")
    for xx in (-256,-137,-65):
        for zz in (276,512):
            tree(xx,zz,106,56,choose(["cedar","mint","apricot","maple"]),False)
            rock(xx+49,zz+35,28,26)
    GROUP("NorthApproach")
    for j in range(12):
        x=uniform(323,1550)
        if 680<x<1145:continue
        z=uniform(-370,-98)
        w=uniform(58,120)
        h=uniform(78,180)
        E(x,0,z,w,h,w*.62,"49756a",9,5,"leaf")
    for d in (-1,1):
        for j in range(9):
            x=928+d*uniform(127,262)
            z=uniform(-462,-71)
            tree(x,z,uniform(65,136),uniform(38,54),choose(["cedar","mint","willow"]),False)
            rock(x,z,uniform(35,72),uniform(43,86))
    for k in range(64):
        xx=uniform(-327,1717)
        if 824<xx<1013:continue
        # The former north-eastern border now backs onto the dye shop.
        # Keep the random stream stable, but plant behind the new wall.
        cluster(xx,uniform(16,33),uniform(-45,110)-(104 if xx>1390 else 0),uniform(23,53),choose(["cedar","mint","willow"]),False)

if __name__=="__main__":
    ground()
    tower()
    jade_platform()
    courtyard()
    gateway()
    market()
    pond()
    gardens()
    environs()
    import sys
    from waterward import build
    build(sys.modules[__name__])
