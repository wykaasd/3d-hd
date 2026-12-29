"""Tianzhu, the tide above the clouds. Rebuild from project root with
python tools/diorama/ruins.py. All artwork is procedural, in world pixels.
The collision grid, 2D fallback and 3D model share the same ground plan.
"""
from pathlib import Path
from math import sin, cos, tau, pi, sqrt, atan2, hypot, ceil
from random import Random
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import gaussian_filter, label
from craft import Model, hexcol
import sys

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT/'pixel'
sys.path.insert(0,str(ROOT/'river'/'ruins'))
import geology
W,H = 1312,944
def target(model):
    """Bind the reusable temple architecture to the scene being built."""
    global m,box,beam,tube,ell,quad,tri
    m=model
    box,beam,tube,ell,quad,tri=m.box,m.beam,m.tube,m.ell,m.quad,m.tri
target(Model())
rng=Random(5088)
u,roll,rand,pick=rng.uniform,rng.random,rng.randint,rng.choice
def clamp(f):return min(1.,max(0.,f))
def rgb(c):return hexcol(c) if isinstance(c,str) else c
def tint(c,f):return tuple(min(255,int(v*f)) for v in rgb(c))
def mix(a,b,f):return tuple(int(v+(w-v)*f) for v,w in zip(rgb(a),rgb(b)))
def lerp(a,b,t):return tuple(v+(w-v)*t for v,w in zip(a,b))
def base(z):
    return (18*clamp((800-z)/42)+26*clamp((606-z)/52)
           +22*clamp((418-z)/44)+24*clamp((266-z)/50))

# Five levels. The wall and bridge seams all fall on horizontal landings.
# Each entry is x, z, x-radius, z-radius, yaw of the mosaics.
plots={
    'gate':(660,848,112,74,0), 'post':(438,831,85,55,.13),
    'school':(660,670,110,80,0), 'west':(282,646,118,82,.1), 'east':(1038,646,118,82,-.1),
    'bell':(660,483,134,78,0), 'archive':(948,469,122,74,0),
    'grove':(343,487,85,70,-.3), 'cache_a':(114,407,62,53,.26),
    'cache_b':(1182,381,77,59,-.07), 'whale':(420,308,105,75,.26),
    'court':(660,321,76,49,.19),'eastgate':(920,312,73,53,-.1),
    'heart':(660,126,157,101,0), 'cache_c':(924,126,66,52,-.14)
}
# Bridges use internal landing endpoints. A tier change is a flight of steps.
spans=[
 ((660,895),(660,927),62,'oak'), ((498,841),(586,841),52,'oak'),
 ((660,810),(660,727),86,'steps'),((660,623),(660,540),76,'steps'),
 ((588,663),(356,663),64,'jade'),((732,663),(967,663),64,'jade'),
 ((311,605),(334,531),59,'steps'),((1015,603),(969,506),64,'steps'),
 ((397,490),(571,490),69,'oak'),((744,490),(868,490),64,'jade'),
 ((214,621),(116,434),41,'rope'),((157,421),(293,478),47,'rope'),
 ((1111,623),(1188,410),42,'rope'),((1151,411),(1024,475),46,'rope'),
 ((377,452),(411,345),55,'steps'),((941,433),(923,347),54,'steps'),
 ((490,322),(616,322),53,'broken'),((702,322),(872,322),46,'broken'),
 ((660,294),(660,194),68,'broken'),((920,279),(923,157),37,'rope'),
 ((758,133),(883,133),40,'broken')
]
blocked=[
 (660,455,56,25),(438,801,44,20),(946,443,68,27),
 (282,621,30,20),(1038,621,30,20),(660,72,94,17),
 (114,391,20,12),(1182,361,20,12),(924,115,20,12),
 (350,471,27,27),(423,276,40,19),(909,301,15,15),
 (600,802,12,12),(720,802,12,12),(569,871,8,8),
 (589,645,15,20),(731,646,15,20), (551,114,16,20),(769,114,16,20), (569,91,9,12),(751,91,9,12)
]
def contour(key,t,v=1):
    x,z,a,b,r=plots[key]
    s=1+.019*sin(7*t+r*10)+.024*sin(5*t+r*4)
    return x+a*cos(t)*v*s,z+b*sin(t)*v*s
def outline(key,v=1):
    return [contour(key,tau*i/32,v) for i in range(32)]
def mask():
    walk=Image.new("L",(W,H))
    d=ImageDraw.Draw(walk)
    for key in plots:d.polygon(outline(key,.78),fill=255)
    for a,b,w,_ in spans:
        d.line([a,b],fill=255,width=w-17)
        for x,z in (a,b):
            r=(w-17)*.45
            d.ellipse((x-r,z-r,x+r,z+r),fill=255)
    for x,z,w,l in blocked:d.rectangle((x-w,z-l,x+w,z+l),fill=0)
    # AStarGrid2D samples every six pixels. Snap collision to cell centres so
    # adjacent accepted points never straddle a one-pixel clipped corner.
    yy,xx=np.mgrid[:H,:W]
    walk=Image.fromarray(np.asarray(walk)[np.minimum(H-1,(yy+3)//6*6),np.minimum(W-1,(xx+3)//6*6)])
    components,_=label(np.asarray(walk))
    walk=Image.fromarray((components==components[858,660]).astype('uint8')*255)
    if __name__=='__main__' and '--geometry' not in sys.argv:walk.save(OUT/'ruins_walk.png')
    return np.asarray(walk)
walk=None

def sky():
    # Layered ink wash for the 2D edition. The walkable islands are overdrawn later.
    nr=np.random.default_rng(1404)
    z,x=np.mgrid[:H,:W]
    def field(radius):
        v=gaussian_filter(nr.normal(size=(H,W)),(radius,radius*2))
        return v/v.std()
    n=.65*field(18)+.3*field(6)+.21*field(2)+.6*np.sin(.016*z+.004*x+np.sin(.021*x)*.5)
    out=np.array(['1c2147','202b57','30416a','3d5478','4f718a','598b9f','7ba8b6','b8dbd8'])
    v=np.clip((n*1.72+2.7).astype(int),0,len(out)-1)
    a=np.array([hexcol(k) for k in out],dtype=np.uint8)[v]
    img=Image.fromarray(a,'RGB')
    d=ImageDraw.Draw(img)
    rr=Random(1404)
    for i in range(1300):
        x,z=rr.randrange(W),rr.randrange(H)
        c=rr.choice(['#87c4d4','#b6e9e2','#edd78b','#91bbe6'])
        if i%23==0:
            d.line([x-2,z,x+2,z],c)
            d.line([x,z-3,x,z+3],c)
        else:d.point((x,z),c)
    return img




# Ink-blue slate with greenish capstones and orange inlaid copper.
oss='364359'; brass='eeb464'; gold='ffd890'; green='7cf8d8'
wood='823c32'; plum='462d39'; rock='4c6272'; pale='b5c5b7'
def blocked_at(x,z,r=0):
    return any(0<=x+dx<W and 0<=z+dz<H and walk[int(z+dz),int(x+dx)] for dx,dz in
               ((0,0),(r,0),(-r,0),(0,r),(0,-r)))
def circle(x,y,z,r,w,c,mat='gold',n=48,start=0,end=tau,b=1):
    def pt(t,r): return (x+r*cos(t),y,z+b*r*sin(t))
    for j in range(n):
        t=start+(end-start)*j/n
        s=t+(end-start)/n
        quad(pt(t,r),pt(s,r),pt(s,r+w),pt(t,r+w),c,mat)
def disc(x,z,r,h=0,n=12):
    # A star compass with cut brass petals; repeated more sparsely at the landings.
    y=base(z)+h+.75
    for k in range(2*n):
        a=pi*k/n
        shape=[]
        for t,l in ((a-pi/n*.78,.27),(a,.9 if k%2==0 else .56),(a+pi/n*.78,.27),(a,.08)):
            shape.append((x+r*l*cos(t),y,z+r*l*sin(t)))
        tri(*shape[:3],brass if k%2==0 else '80bbb7','gold')
        tri(shape[0],shape[2],shape[3],'72928b','gold')
        if k%2==0:
            circle(x,y+.1,z,r*.91,r*.054,gold,'gold',5,a-.145,a+.145)
    circle(x,y+.2,z,r*.26,.8,green,'glow')
    circle(x,y+.18,z,r,1.3,brass)
    circle(x,y+.2,z,r+3,.8,'505b64')
    circle(x,y+.24,z,r+5,.5,pale)
def boulder(x,y,z,a,b,d,c,material='stone'):
    s=rand(5,7)
    v=[(x+a*cos(k*tau/s)*u(.7,1.2),z+d*sin(k*tau/s)*u(.7,1.2)) for k in range(s)]
    cap=[(x+(X-x)*.78,y+b*u(.64,1.),z+(Z-z)*.78) for X,Z in v]
    under=[(X,y-b*.34,Z) for X,Z in v]
    if b>43 and m.current in ('land_ranges','land_skyline'):
        # Keep the concealing peak and the original foothold at its summit.
        for _ in range(2*s):roll()
        detail=0 if m.current=='land_skyline' or y==-204 else 1
        if y==-160:
            # Near peaks weather to a sloping crown. A blunt rock shoulder
            # carries the roots and shrine, with a sharper point to one side.
            if a>22:detail=2
            rim=min(1.,1.36*a/b)
            cap=[(X,(y+b)+(Y-y-b)*rim,Z) for X,Y,Z in cap]
        profiles=[under,[(X,y+b*.39,Z) for X,Z in v],cap]
        geology.strata(m,x,z,profiles,c,detail,True,False)
        if detail:
            for i in range(s):
                geology.facet(m,[cap[i-1],cap[i],(x,y+b,z)],c,[1.08,.88,1.31])
        return
    if b==34 and m.current.startswith('land_'):
        # Preserve all choices of walkable top tiles, lamps and buildings.
        for _ in range(2*s):roll()
        geology.pendants(m,x,y,z,a,d,c)
        return
    if max(a,b)>7.:material='cliff'
    for i in range(s):
        geology.facet(m,[under[i-1],under[i],cap[i],cap[i-1]],tint(c,u(.68,1.)),[.55,.64,1.04,1.14],material)
        tri(cap[i-1],cap[i],(x,y+b,z),tint(c,u(.98,1.18)),material)
    if b>=28:geology.breakstone(m,x,y,z,under,cap,c,.21)
def crystal(x,y,z,s,c=green):
    top=(x+u(-.1,.1)*s,y+s,z)
    bottom=(x,y-.37*s,z)
    for i in range(5):
        a=i*tau/5
        b=a+tau/5
        p=(x+.2*s*cos(a),y+.26*s,z+.2*s*sin(a))
        q=(x+.2*s*cos(b),y+.26*s,z+.2*s*sin(b))
        tri(p,q,top,tint(c,u(.48,1)), 'glow')
        tri(p,q,bottom,tint(c,u(.25,.63)), 'gold')
def tuft(x,y,z,r=1,orange=False):
    for i in range(rand(5,10)):
        t=u(0,tau)
        c=pick(('cfa85c','f0be66','b87544','ff9756') if orange else ('3e7a65','558771','70a187','8fb36a','b4c17f'))
        a=u(.8,2)*r
        p=x+cos(t)*a
        q=z+sin(t)*a
        tip=(p+cos(t)*u(3,6)*r,y+u(3,9)*r,q+sin(t)*u(1,4)*r)
        tri((p-a,y,q),(p+a,y,q),tip,c,'grass')
        if i==0 and roll()<.4:ell(*tip,r,r*.6,r,gold,5,2,'glow')
def island(key):
    x,z,w,d,phase=plots[key]
    n=32
    m.group('land_'+key)
    def p(k,r,h=0):
        X,Z=contour(key,k*tau/n,r)
        return (X,base(Z)+h,Z)
    natural=key in ['grove','cache_a','cache_c','cache_b','eastgate']
    slate='7d9892' if not natural else '71917d'
    dark='495969' if not natural else '425e64'
    # Basalt ledges taper towards a shadowed, pointed keel.
    rings=[[p(k,dist,h) for k in range(n)] for dist,h in ((.60,-73),(.93,-15),(.993,-.48))]
    geology.strata(m,x,z,rings,dark,2,True,False,True)
    for k in range(n):
        kw=u(.96,1.04)
        a,b=p(k,.993),p(k+1,.993)
        c,e=p(k,.83),p(k+1,.83)
        tri((x,base(z)-17,z),p(k,1,-.4),p(k+1,1,-.4),dark,'stone')
        # Floating columnar rock veins under the masonry.
        geology.facet(m,[p(k+1,.60,-73),p(k,.60,-73),(x,base(z)-132,z)],tint(oss,u(.65,.85)),[1.11,1.06,.42])
        X,Y,Z=p(k,u(.86,.99),-47)
        if k%3==0 or roll()<.33:
            boulder(X,Y,Z,w*.125,34,d*.125,tint(rock,u(.74,1.1)))
            if roll()<.31:crystal(X,Y-22,Z,-u(24,64),'57d5d1')
        X,Y,Z=p(k,u(.85,.96),-15)
        boulder(X,Y,Z,10,u(7,14),10,tint(rock,u(.65,.98)))
        for h0,h1,col in [(-2,-1,brass),(-5,-2,'405365'),(-6.4,-5,'819693')]:
            quad(p(k,1,h0),p(k+1,1,h0),p(k+1,1,h1),p(k,1,h1),col,'gold' if h0==-2 else 'stone')
        for j in range(4):
            s=j*.2+.05
            lo,hi=s+.002,s+.198
            p1=p(k+.013,lo);p2=p(k+.987,lo)
            p3=p(k+.987,hi);p4=p(k+.013,hi)
            col=tint(slate,u(.85,1.1)) if j<3 else tint(dark,u(1.03,1.3))
            quad(p1,p2,p3,p4,col,'stone')
            if j>1 and roll()<.28:
                for i in range(rand(2,5)):
                    X,Y,Z=p(k+u(.13,.88),u(lo,hi),.17)
                    a=u(.3,1.7)
                    tri((X,Y,Z),(X,Y,Z+a),(X+a*1.9,Y,Z-a*.3),tint(col,u(.68,1.25)),'stone')
        lo=.85
        edge=tint('9fac9e' if not natural else '789583',u(.74,1.2))
        quad(p(k+.01,lo,.2),p(k+.99,lo,.2),p(k+.99,1,.2),p(k+.01,1,.2),edge,'stone')
        for r,c in [(.82,'94aeab'),(.845,brass),(.68,'e3bd71')]:
            quad(p(k,r,.24),p(k+1,r,.24),p(k+1,r+.009,.24),p(k,r+.009,.24),c,'gold')
        for j in range(4):
            X,Y,Z=p(k+roll(),u(.8,1),.04)
            if blocked_at(X,Z,5):continue
            if roll()<.24:
                q=u(3,8)
                boulder(X,Y-.7,Z,q,u(1.4,5),q*.75,pick(('88978b','687e77','799986')))
            else:tuft(X,Y,Z,u(.45,1.16),key in ['east','archive','post','gate'])
    tube((x,base(z)-3,z),(x,base(z)+.08,z),min(w,d)*.15,slate,n=16,mat='stone')
    if key in ['school','heart','court','gate','bell']:
        disc(x,z if key!='bell' else 512,min(w,d)*(.34 if key=='bell' else .54))
    # Chipped off talus beneath the islands.
    for i in range(21):
        m.group('drift_'+str(i%3))
        X,Y,Z=p(u(0,32),u(1,1.6),u(-94,-22))
        if blocked_at(X,Z,8):continue
        s=u(2,12)
        boulder(X,Y,Z,s,s*u(.4,1.8),s*.8,pick((oss,'546783','315575')))
        if i%4==0:crystal(X,Y+s,Z,s*1.2)
def span(a,b,width,style):
    x,z=a
    dx,dz=b[0]-x,b[1]-z
    length=hypot(dx,dz)
    ux,uz=dx/length,dz/length
    rope=style in ['oak','rope']
    broken=style=='broken'
    W=width*.5
    def pt(t,side,h):
        X=x+ux*t-uz*side
        Z=z+uz*t+ux*side
        return (X,base(Z)+h,Z)
    m.group('land_bridges')
    count=ceil(length/(9 if rope or style=='steps' else 16))
    size=length/count
    for i in range(count):
        sep=1.1 if broken else .32
        start=i*size+sep
        end=(i+1)*size-sep
        offset=u(-1,1) if broken else 0
        r=W+u(-2,3) if rope or broken else W
        color=tint('a56c4e' if rope else '899ca0',u(.78,1.13))
        top=[pt(t,r*s+offset,.36) for t,s in ((start,-1),(start,1),(end,1),(end,-1))]
        low=[(p[0],p[1]-(4 if rope else 8),p[2]) for p in top]
        m.shell(top,low,color,'wood' if rope else 'stone')
        # Step nosing, nailheads, and running ward lines.
        for sign in [-1,1]:
            for off,c,w in [(r-3,brass,.8),(r-6,plum if rope else '48667c',2.)]:
                quad(pt(start,off*sign,.48),pt(start,(off+w)*sign,.48),
                     pt(end,(off+w)*sign,.48),pt(end,off*sign,.48),c,'gold')
            if rope:
                X,Y,Z=pt((start+end)/2,(r-5)*sign,.53)
                box(X,Y,Z,1.5,.33,1.5,'533936')
            else:
                quad(pt(start,(r-9)*sign,.42),pt(start,0,.42),pt(start+.7,0,.42),pt(start+.7,(r-9)*sign,.42),'c1c7b7','stone')
        if broken:
            quad(pt(start,-1,.53),pt(start,1,.53),pt(end,1,.53),pt(end,-1,.53),green,'glow')
            if i%2==0:
                X,Y,Z=pt((start+end)/2,u(-6,6),-7)
                crystal(X,Y,Z,-u(10,24),'66cabd')
    if broken:return
    m.group('hide_rail')
    for s in (-1,1):
        last=None
        k=ceil(length/37)
        for j in range(k+1):
            d=length*j/k
            r=s*(W-2)
            X,Y,Z=pt(d,r,.4)
            # Posts should not obstruct the promenade at a bridge junction.
            if blocked_at(X,Z,0):last=None;continue
            h=19 if rope else 14
            box(X,Y+h/2,Z,4,h,4,wood if rope else '405473',0,'wood' if rope else 'stone')
            box(X,Y+h,Z,5.1,2,5.1,brass,0,'gold')
            ell(X,Y+h+2,Z,1.45,2.5,1.45,gold,6,3,'glow')
            if last is not None:
                for lift in (h*.5,h*.93):
                    prev=pt(last,r,lift)
                    for i in range(1,7):
                        cur=pt(last+(d-last)*i/6,r,lift-(3.3 if rope else 0)*sin(i*pi/6))
                        beam(prev,cur,1.12 if rope else 1.72,'d6aa78' if rope else '72969c',mat='wood')
                        prev=cur
            last=d


# Calligraphic plaques are geometry too. No external texture or font required at runtime.
def plaque(x,y,z,text,h):
    from PIL import ImageFont
    font=next((p for p in [Path('C:/Windows/Fonts/simkai.ttf'),Path('C:/Windows/Fonts/msyhbd.ttc'),Path('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc')] if p.is_file()),None)
    w=h*len(text)+7
    box(x,y,z,w+3,h+6,3,brass,'gold')
    box(x,y,z+1.2,w+1,h+4,2,'1e374c','wood')
    if not font:return
    s=21
    f=ImageFont.truetype(str(font),s)
    a=Image.new("L",(s*len(text)+6,s+4))
    d=ImageDraw.Draw(a)
    bounds=d.textbbox((0,0),text,font=f)
    d.text(((a.width-bounds[2]-bounds[0])//2,(a.height-bounds[3]-bounds[1])//2),text,font=f,fill=255,stroke_width=0)
    ar=np.asarray(a)>62
    r=h/s
    for j in range(len(ar)):
        changes=np.flatnonzero(np.diff(np.r_[False,ar[j],False]))
        for l,v in changes.reshape(-1,2):
            X=x+(l-a.width/2)*r
            Y=y+(a.height/2-j)*r
            Z=z+2.3
            quad((X,Y,Z),(X+(v-l)*r,Y,Z),(X+(v-l)*r,Y-r,Z),(X,Y-r,Z),gold,'glow')
def lantern(x,y,z,r=5,c='ff9b49',light=False):
    ell(x,y,z,r,r*1.35,r,c,10,5,'glow')
    for s in (-1,1):
        tube((x,y+s*r*1.12,z),(x,y+s*r*1.46,z),r*.59,plum,8,mat='wood')
        tube((x,y+s*r*1.05,z),(x,y+s*r*1.18,z),r*.67,gold,8,mat='gold')
    for i in range(6):
        a=i*pi/3
        p=(x+r*cos(a),y,z+r*sin(a))
        for s in (-1,1):beam(p,(x+r*.62*cos(a),y+s*r*1.12,z+r*.62*sin(a)),.36,wood)
    for i in range(4):
        beam((x,y-1.37*r,z),(x+u(-1.2,1.2),y-2.51*r,z+u(-.7,.7)),.8,'cb4931')
    if light:m.light(x,y,z,c,63,.85)
def cap(x,y,z,w,d,h,bright=True):
    # Curved hip roof; every rib follows a lifted corner and the ridge cap.
    top=max(1,w-d*.85)
    for side in (1,-1):
        for end in (False,True):
            n=round((d if end else w)/3)
            def p(a,t):
                k=abs(a)**3
                Y=y+h*((1-t)**1.93+.29*k*t**2)
                if end:return x+side*(top+(w-top)*t),Y,z+a*d*t
                return x+a*(top+(w-top)*t),Y,z+side*d*t
            for i in range(n):
                a=2*i/n-1
                b=2*(i+1)/n-1
                c=pick(['293c54','314661','314a60','324863','3e5873'])
                for j in range(4):
                    s,t=j/4,(j+1)/4
                    quad(p(a,t),p(b,t),p(b,s),p(a,s),c,'roof')
                    beam(p(a,s),p(a,t),1 if i!=0 else 2.1,'456079' if i else brass,mat='roof')
                A=p(a,1);B=p(b,1)
                beam(A,B,2.8,brass if bright else '587e8c',mat='gold')
                aa=(A[0],A[1]-3.,A[2])
                bb=(B[0],B[1]-3.,B[2])
                beam(aa,bb,4.,wood,mat='wood')
                beam((aa[0],aa[1]-.85,aa[2]),(bb[0],bb[1]-.85,bb[2]),1.85,'9c372c')
                if i%2==0:ell(*A,1.7,1.7,1.7,'4e7382',6,3,'roof')
            if not end:
                for s in (-1,1):
                    a=p(s,1)
                    tip=(a[0]+s*5,a[1]+8,a[2]+side*4)
                    beam(a,tip,2.8,brass,mat='gold')
                    crystal(*tip,5.5,gold)
                    if side>0:
                        beam(a,(a[0],a[1]-8,a[2]),.7,'522632')
                        lantern(a[0],a[1]-13,a[2],3.4)
    box(x,y+h,z,2*top+8,4,4,'486274','roof')
    box(x,y+h+2,z,2*top+8,1.3,4,brass,'gold')
    for s in (-1,1):
        beam((x+s*top,y+h,z),(x+s*(top+8),y+h+7,z),3.2,brass,mat='gold')
        ell(x+s*(top+8),y+h+8,z,1.7,1.7,1.7,gold,6,3,'glow')
def column(x,y,z,h,r=5):
    tube((x,y,z),(x,y+h,z),r,'a84432',10,mat='wood')
    for yy,hh,rad,c in [(0,3,1.65,oss),(3,4,1.36,'789497'),(7,2,1.23,brass),(9,4,1.1,plum),(13,1,1.15,brass),
                        (h-14,2,1.09,brass),(h-12,6,1.24,'2d656a'),(h-6,4,1.35,brass)]:
        tube((x,y+yy,z),(x,y+yy+hh,z),rad*r,c,8,mat='gold' if c==brass else 'solid')
    for i in (-1,1):
        beam((x,y+h-14,z),(x+i*r*3.5,y+h-1,z),4.2,wood,mat='wood')
        box(x+i*r*2.1,y+h-4,z,6,4,6,'55958a','wood')
def hall(x,z,w,d,h,title,kind):
    y=base(z)
    m.group('hide_'+kind)
    box(x,y+2,z,w*2+18,5,d*2+20,'789297','stone')
    box(x,y+5,z,w*2+10,2,d*2+12,'8d5340','wood')
    box(x,y+6,z,w*2+8,1.3,d*2+10,brass,'gold')
    for i in range(3):box(x,y+1.1+i*.8,z+d+12-4*i,w*1.3,1.8+i*1.6,4.2,'9baea4','stone')
    for s in (-1,1):
        for t in (-1,1):column(x+s*w,y+6,z+t*d,h,4 if kind!='bell' else 6)
        box(x,y+6+h,z+s*d,w*2+16,8,8,wood,'wood')
        box(x,y+4+h,z+s*d,w*2+17,1.8,9,brass,'gold')
        if kind!='bell':
            box(x+s*w,y+h/2+4,z,4,h-7,d*2,'643f3b','wood')
            box(x,y+h/2+4,z-d,w*2,h-6,4,wood,'wood')
            box(x+s*w*.66,y+h/2+4,z+d*.62,w*.49,h*.69,3,'ffa764','glow')
            for j in range(7):box(x+s*w*.66,y+h*(.23+j*.1)+4,z+d*.62+2,w*.5,.86,1.3,'603137','wood')
            for j in range(6):box(x+s*w*(.42+.095*j),y+h/2+4,z+d*.62+2.2,1.23,h*.7,1.3,'603137','wood')
            column(x+s*.4*w,y+6,z+d*.61,h,3.15)
            box(x+s*w*.2,y+(h-7)/2+6,z+d*.54,w*.38,h-7,4,'914236','wood')
            for j in range(3):box(x+s*w*.2,y+10+j*(h-12)/2,z+d*.54+2.5,w*.38,2,2,plum,'wood')
            ell(x+s*4,y+23,z+d*.54+4,2,2,2,brass,6,3,'gold')
    cap(x,y+h+8,z,w+18,d+19,19 if kind=='post' else 26)
    if kind=='archive':
        box(x,y+h+22,z,w*1.57,28,d*1.52,'864438','wood')
        for j in range(-7,8):
            box(x+j*w*.094,y+h+27,z+d*.78,w*.065,11,2,'ffbf75','glow')
        cap(x,y+h+40,z,w-1,d+10,24)
    plaque(x,y+h+2,z+d+21,title,13 if kind!='bell' else 15)
    for s in [-1,1]:
        beam((x+s*(w-9),y+h,z+d+5),(x+s*(w-9),y+h-10,z+d+5),.9,plum)
        lantern(x+s*(w-9),y+h-14,z+d+5,5.7,'ff9249',True)
def trunk(x,y,z,w=1):
    box(x,y+5*w,z,26*w,10*w,14*w,'873d2b','wood')
    box(x,y+11*w,z,27*w,4*w,15*w,'cf6938','wood')
    for i in (-1,1):
        box(x+i*8*w,y+7*w,z,2*w,14*w,15.4*w,brass,'gold')
        box(x,y+(7+5*i)*w,z,27*w,1*w,15.2*w,brass,'gold')
    box(x,y+8*w,z+7.8*w,5*w,5*w,1.2*w,gold,'gold')
    ell(x,y+7.6*w,z+8.6*w,1*w,1.5*w,1*w,oss,6,2)
def bookcase(x,z,w=26):
    y=base(z)
    box(x,y+16,z,w,32,9,plum,'wood')
    for i in range(5):
        box(x,y+1+i*8,z,w+2,1.7,12,'aa6141','wood')
        if i==4:break
        for j in range(4):
            c=pick(('ffc670','92b1a3','7aabc6','be5d39'))
            box(x+w*(-.36+.24*j),y+5+i*8,z+4,w*.23,6,3,c,'wood')
            box(x+w*(-.36+.24*j),y+5+i*8,z+5.8,w*.14,1.4,.7,'fff0c4')
def gate():
    m.group('hide_portal')
    x,z=660,802
    for s in (-1,1):
        column(x+s*60,0,z,79,6.2)
        column(x+s*96,0,z+10,53,4.2)
        box(x+s*81,52,z+5,39,7,8,'ac4335','wood')
        cap(x+s*83,58,z+5,22,14,10)
        for i in range(4):
            beam((x+s*(69+i*6),7,z),(x+s*(69+i*6),51,z+8),3,'9a3f30',mat='wood')
        beam((x+s*42,79,z),(x+s*42,58,z),1.5,plum)
        lantern(x+s*42,55,z,7,'ff7038',True)
        beam((x+s*60,68,z),(x+s*36,77,z),4.5,'6a9077',mat='wood')
    for h,c in [(65,wood),(77,'b9422f'),(82,'4a8382')]:
        box(x,h,z,146,6,9,c,'wood')
        box(x,h+2,z,146,1.4,10,brass,'gold')
    cap(x,84,z,79,24,22)
    plaque(x,77,z+26,'归雁门',18)
    for s in (-1,1):
        X=x+74*s
        for i in range(3):box(X,2+i*4,840,27-i*4,4,24-i*4,('496073','819995','beba94')[i],'stone')
        boulder(X,16,840,8,13,7,rock)
        crystal(X,24,840,18,'7fd1c8')
def oracle():
    x=660
    z=455
    y=base(z)
    hall(x,z,52,20,86,'镇山钟','bell')
    for a,b,r,q,c in [(68,78,7,7,brass),(64,68,10,7,'83572d'),(56,64,21,12,brass),
                      (29,56,23,21,'81583e'),(16,29,27,23,'93673b'),(12,16,29,27,brass)]:
        tube((x,y+a,z),(x,y+b,z),r,c,24,q,'gold')
    for h,r,c,d in [(12,30,brass,3),(17,27,oss,1),(23,26,gold,1.7),(30,24,brass,2),(45,23,brass,1.5),(54,23,brass,2),(58,22,'ecc878',1.5)]:
        tube((x,y+h,z),(x,y+h+d,z),r,c,24,mat='gold')
    for i in range(20):
        a=tau*i/20
        X,Z=x+22*cos(a),z+22*sin(a)
        for j in range(3):ell(X,y+48+j*2.3,Z,1.16,1.16,1.16,brass,6,3,'gold')
        if i%2==0:ell(X,y+37,Z,3.3,5.1,3.3,'659b8c',6,3,'gold')
        if i%5==0:
            beam((X,y+32,Z),(x+26*cos(a),y+15,z+26*sin(a)),2,brass,mat='gold')
    ell(x,y+10,z,4.5,6,4.5,'613935',9,4,'gold')
    m.group("hide_signal_bell")
    for h in [17,29,44]:tube((x,y+h,z),(x,y+h+1.5,z),28 if h==17 else 24,'a7f6f4',24,mat='glow')
    circle(x,y+.8,512,31,1.4,green,'glow')
def terminal_lamp(key):
    x,z=plots[key][0],621
    y=base(z)
    c='6efbf2' if key=='west' else 'ffa738'
    m.group('hide_beacons')
    for h,r,q in [(0,23,'576a75'),(4,21,'8fa295'),(8,18,brass),(12,15,'305261'),(16,17,brass),(20,21,oss)]:
        tube((x,y+h,z),(x,y+h+4,z),r,q,8,mat='gold' if q==brass else 'stone')
    ell(x,y+36,z,13,17,13,tint(c,.56),10,5,'glow')
    for i in range(8):
        a=tau*i/8
        X,Z=x+17*cos(a),z+17*sin(a)
        column(X,y+22,Z,33,1.45)
        beam((X,y+23,Z),(x+26*cos(a),y+35,z+26*sin(a)),2,brass,mat='gold')
        crystal(x+26*cos(a),y+35,z+26*sin(a),6,c)
    cap(x,y+55,z,24,24,16)
    crystal(x,y+73,z,22,c)
    for s in (-1,1):
        beam((x+s*20,y+48,z),(x+s*23,y+25,z),.6,plum)
        lantern(x+s*23,y+21,z,3.5,c)
    m.light(x,y+38,z+17,c,89,1.4)
    m.group('hide_signal_'+key)
    ell(x,y+36,z,15.5,17,15.5,c,12,5,'glow')
    for i in range(8):
        a=tau*i/8
        crystal(x+32*cos(a),y,z+32*sin(a),9,c)
    circle(x,y+.53,z,31,1,c,'glow')


def ferry(x,z,y,s=1,moored=True):
    # A gilded shuttle with two swept side blades and a cloth awning.
    m.group('hide_boats' if moored else 'drift_1')
    def p(X,Y,Z):return x+X*s,y+Y*s,z+Z*s
    for sign in (-1,1):
        def plank(t,k):
            return p(t*56,12*t*t-10+k*11,sign*((14+k*5)*(1-abs(t)**3)+2))
        for i in range(18):
            t=i/9-1
            q=t+1/9
            quad(plank(t,0),plank(t,1),plank(q,1),plank(q,0),tint('974731',1.-(i%2)*.06),'wood')
            beam(plank(t,1),plank(q,1),s*1.9,brass,mat='gold')
            quad(plank(t,1),plank(q,1),p(q*56,12*q*q+1,0),p(t*56,12*t*t+1,0),'b87c46','wood')
        beam(p(41,9,10*sign),p(56,21,sign*5),s*3,wood,mat='wood')
        beam(p(56,21,sign*5),p(66,24,sign*3),s*4,brass,mat='gold')
        crystal(*p(65,25,sign*3),s*6,green)
        for j in range(3):
            tri(p(-21+11*j,-2,sign*13),p(-33+8*j,1,sign*37),p(4+j*8,2,sign*16),pick(('548a88','699a8a','c9a16e')),'gold')
        for x0 in (-22,12):beam(p(x0,3,sign*12),p(x0,29,sign*12),s*1.8,wood,mat='wood')
    for j in range(10):
        def cloth(t,f):return p(20*t-6,24+10*sin(pi*f)+2.1*t*t,34*(f-.5))
        quad(cloth(-1,j/10),cloth(-1,(j+1)/10),cloth(1,(j+1)/10),cloth(1,j/10),'f3bc79' if j%2 else 'c84134','wood')
        for k in (-1,1):beam(cloth(k,j/10),cloth(k,(j+1)/10),s*1.5,brass)
    beam(p(-41,9,3),p(-41,40,3),s*1.8,wood)
    lantern(*p(-41,39,3),5.4*s,'ff9455')
    quad(p(-41,32,3),p(-41,25,3),p(-61,27,4),p(-64,35,4),'bf4438','leaf')
    if moored:
        for k in (-1,1):
            X,Y,Z=p(32*k,5,14)
            X1,Y1,Z1=p(35*k,-5,30)
            beam((X,Y,Z),(X1,Y1,Z1),1.3,'d2a577')
            tube((X1,Y1-8,Z1),(X1,Y1+6,Z1),2.7,wood,8,mat='wood')
def whale():
    m.group('hide_whale')
    # Slabs of basalt form the ribs. The belly grades into fine whalebone grooves.
    slices=[(141,83,155,3,3),(155,57,178,7,7),(163,41,188,11,13),(193,31,202,22,21),
            (226,36,211,34,31),(252,39,218,40,39),(280,41,232,45,46),(313,42,241,42,43),
            (335,44,247,34,35),(353,43,251,21,22),(362,38,252,8,10),(365,36,253,2,2)]
    colors=['354d68','3c5972','406481','507589','779899','bcc2ab','e7d3a6','eed7b5']
    def shape(j,a,f=1):
        x,y,z,b,r=slices[j]
        return x,66+y+b*cos(a)*f,z+r*sin(a)*f
    for j in range(len(slices)-1):
        for k in range(28):
            t=tau*k/28
            q=t+tau/28
            idx=int((1-cos((t+q)/2))*3.92)
            color=tint(colors[idx],u(.92,1.07))
            quad(shape(j,t),shape(j+1,t),shape(j+1,q),shape(j,q),color,'stone')
            if idx>=5 or k==8:
                beam(shape(j,t,1.005),shape(j+1,t,1.005),.94 if k!=8 else 2.2,'c9ab80' if k!=8 else '416e72')
            if j in [1,4,6]:
                beam(shape(j,t,1.01),shape(j,q,1.01),2.5,brass,mat='gold')
                beam(shape(j,t,1.045),shape(j,q,1.045),.74,green,mat='glow')
    for s in (1,-1):
        # Huge lunate flukes, blade-shaped fins and engraved ventral lines.
        fins=[[(141,148,152),(123,151,150+35*s),(129,166,150+69*s),(154,146,150+46*s),(158,127,179)],
              [(240,101,217+s*27),(190,88,207+s*73),(165,86,210+s*123),(221,107,211+s*96),(262,114,223+s*36)]]
        for fin in fins:
            mid=lerp(fin[0],fin[2],.48)
            mid=(mid[0]+8,mid[1]+5,mid[2])
            for i in range(5):
                tri(fin[i-1],fin[i],mid,tint('416a80',u(.77,1.3)),'stone')
                beam(fin[i-1],fin[i],1.4,brass,mat='gold')
                beam(lerp(fin[i-1],mid,.27),lerp(fin[i],mid,.27),1.35,green,mat='glow')
        for i in range(3):
            a=shape(7+i,1.83*s,1.008)
            b=shape(8+i,1.83*s,1.008)
            beam(a,b,1.5,oss)
        a=shape(7,1.52*s)
        X,Y,Z=a
        ell(X,Y,Z,9,8,7,brass,12,5,'gold')
        ell(X+1,Y+1,Z+s*3.2,7.4,6,6,'142e4c',12,5)
        ell(X+2,Y+1,Z+s*6.2,4.7,4.4,4,green,12,5,'glow')
        ell(X+3,Y+1,Z+s*9.4,2,2.7,1.5,'16485a',8)
        ell(X+4,Y+3,Z+s*10,1,1,1,'f7ffe3',6,3,'glow')
        for i in range(5):
            a=shape(6,1.28*s-i*.17*s,1.021)
            b=lerp(shape(6,1.24*s-i*.17*s,1.02),shape(7,1.24*s-i*.17*s,1.02),.48)
            beam(a,b,1.7,gold,mat='gold')
        for j in range(3,8):
            for k in range(6):
                a=shape(j,u(.22,1.1)*s,1.012)
                size=u(.65,1.7)
                ell(*a,size,size*.7,size,'ddddd2' if k==0 else '78cfcd',6,2,'glow')
    for i in range(11):
        x,y,z,_,_=slices[i]
        Y=shape(i,0)[1]
        crystal(x,Y-3,z,u(9,23),pick(('63f5e4','6ee4f0','94efe2')))
    ferry(425,263,72,.86)
def halo():
    m.group('hide_tide_gate')
    x,z=660,65
    y=base(z)+65
    def p(a,r,d=0):return x+r*cos(a),y+r*sin(a),z+d
    for i in range(96):
        a=tau*i/96
        b=a+tau/96
        if i not in [5,6,23,24,25,26,27,38,39,54,68,69,88]:
            for r0,r1,c,h in [(66,71,'294358',7),(71,78,'537f8e',8),(78,84,'395373',9),(84,86,brass,9)]:
                v=[p(a+.002,r0,h),p(b-.002,r0,h),p(b-.002,r1,h),p(a+.002,r1,h)]
                m.shell(v,[(X,Y,Z-h*2) for X,Y,Z in v],tint(c,u(.9,1.1)),'stone')
            beam(p(a,68,7.8),p(b,68,7.8),1.5,green,mat='glow')
            beam(p(a,82,9.3),p(b,82,9.3),1.,brass,mat='gold')
            beam(p(a,77,9.2),p(a,74,9.2),1.3,brass,mat='gold')
            if i%8==0:
                ell(*p(a,74,10),6,6,4,brass,8,4,'gold')
                ell(*p(a,74,13),3.7,3.7,3,green,8,4,'glow')
        else:
            m.group('drift_'+str(i%3))
            boulder(*p(a,86+u(-7,13),u(-28,8)),u(3,7),u(4,11),5,'7589a0')
            m.group('hide_tide_gate')
        if i%16<12:beam(p(a,56,4),p(b,56,4),1.65,green,mat='glow')
        if i%3==0:ell(*p(a,49,1),1,1,1,'fff9bd',5,2,'glow')
    m.light(x,y,z+32,'6ffbdd',140,1.4)
    # Swirling inner glyph, not a solid portal. The river remains visible through it.
    for i in range(8):
        a=i*pi/4
        t=a+pi/4
        tri(p(a,0,8),p(a,13,7),p(t-.16,44 if i%2 else 33,3),'6cd9cc','glow')
        tri(p(a,0,8),p(t-.16,44 if i%2 else 33,3),p(t,9,8),'367794','glow')
    ell(x,y,z+9,10,10,6,'fff0be',12,6,'glow')
    for s in (-1,1):
        for j in range(3):
            X=x+s*(89+14*j)
            Z=z+29+18*j
            Y=base(Z)
            h=[110,61,36][j]
            box(X,Y+h/2,Z,15,h,17,'344965','stone')
            for k in [6,h*.55,h-5]:
                box(X,Y+k,Z,17,3,19,brass,'gold')
            box(X,Y+h/2,Z+8.8,1.9,h-6,1.4,green,'glow')
            crystal(X,Y+h,Z,26,green)
        for j in range(5):
            X=x+s*(50+j*10)
            Z=110+16*j
            Y=base(Z)
            box(X,Y+3,Z,10,6,10,'586977','stone')
            crystal(X,Y+6,Z,10,gold)
def detail():
    hall(438,798,40,13,65,'云中信驿','post')
    hall(948,437,62,19,63,'司音阁','archive')
    m.group("hide_stacks")
    for s in [-1,1]:
        bookcase(948+47*s,463,22)
        for j in range(4):
            X=948+s*(33+u(0,6));Y=45+2*j
            tube((X-6,Y,470),(X+6,Y,470),1.2,pick(('ffcc75','d7b88e','e8ce93')),7)
        mailbox(438+s*42,827,s)
        # Timber practice racks on the round training court.
        x,z=660+s*71,642
        y=base(z)
        for q in [-1,1]:
            box(x+q*12,y+14,z,3,28,3,wood,'wood')
            box(x,y+14+q*8,z,30,3,4,wood,'wood')
        for j in range(5):
            X=x-9+4*j
            beam((X,y+1,z+2),(X+4,y+38,z+2),1.4,'ebbd78',mat='wood')
            crystal(X+4,y+38,z+2,7,'c5dcce')
            tri((X+3,y+33,z+3),(X+4,y+38,z+3),(X+10,y+35,z+5),'de4839','leaf')
        for j in range(3):
            X=660+s*(88-4*j)
            Z=684+j*9
            Y=base(Z)
            tube((X,Y,Z),(X,Y+6,Z),3,wood,8,mat='wood')
            tube((X,Y+6,Z),(X,Y+7,Z),3.4,brass,8,mat='gold')
    for key in ['cache_a','cache_b','cache_c']:
        X,Z=plots[key][:2]
        Z={'cache_a':391,'cache_b':361,'cache_c':115}[key]
        m.group('hide_signal_'+key)
        trunk(X,base(Z),Z)
        crystal(X,base(Z)+19,Z,8,gold)
    m.group("hide_banners")
    for x,z in [(581,637),(739,637),(574,475),(746,475),(550,126),(770,126),(399,834),(477,834),(242,623),(322,623),(998,623),(1078,623)]:
        y=base(z)
        h=rand(39,52)
        tube((x,y,z),(x,y+h,z),1.45,wood,7,mat='wood')
        crystal(x,y+h,z,7,brass)
        beam((x-7,y+h-2,z),(x+7,y+h-2,z),1.87,brass,mat='gold')
        for j in range(6):
            def flag(t,s):return x+s+3.5*sin(t*.7),y+h-3-t*4,z+2*sin(t*.8)
            quad(flag(j,-5),flag(j,5),flag(j+1,5),flag(j+1,-5),'c7392b' if j!=4 else 'f6b457','leaf')


def tree(x,y,z,s,palette):
    m.group('hide_boughs')
    colors={'teal':['15494f','286973','3a8981','69ada0','91c8a2'],
            'gold':['97532c','c86424','df9c37','f8bf40','ffe283'],
            'ice':['3b6c8f','5a9ca2','82c3ba','a3dccc','d2f7d7'],
            'red':['703138','a73226','c14624','fa622c','ffa84a']}[palette]
    lean=u(-9,9)*s
    pt=(x,y-1,z)
    for j in range(4):
        nxt=(x+lean*(j+1)/4+u(-2,2)*s,y+s*(j+1)*10,z+u(-3,3)*s)
        tube(pt,nxt,(4.6-.8*j)*s,'523737',7,(4.1-.9*j)*s,'wood')
        for i in range(2):
            a=(j*2+i)*2.4
            l=u(11,27)*s
            start=lerp(pt,nxt,.55)
            tip=(start[0]+l*cos(a),start[1]+s*u(11,23),start[2]+l*sin(a))
            joint=(start[0]+l*cos(a)*.7,start[1]+s*u(3,7),start[2]+l*sin(a)*.73)
            tube(start,joint,1.9*s,'4d3339',6,1.4*s,'wood')
            tube(joint,tip,1.4*s,'5b3934',5,.58*s,'wood')
            X,Y,Z=tip
            r=u(11,17)*s
            # Preserve all random placements downstream, including the lanterns.
            for k in range(3):
                roll()
                roll()
                rand(k,min(4,k+2))
                roll()
            for k in range(17):
                for _ in range(6):roll()
                pick(colors[2:])
            geology.mountain_crown(m,X,Y,Z,r,r*.93,palette,True,palette in ('ice','teal'),int(j>=2))
            if roll()<.15 and s>1:
                beam((X,Y,Z),(X,Y-11*s,Z),.48,wood)
                lantern(X,Y-12*s,Z,2.8)
        pt=nxt
def plants():
    for key,(x,z,w,d,phase) in plots.items():
        palette= {'post':'red','west':'ice','east':'gold','cache_b':'red','cache_a':'ice','gate':'gold','archive':'red','heart':'ice'}.get(key,'teal')
        for j in range(8):
            X,Z=contour(key,j*pi/4+u(-.18,.18),u(.8,.96))
            if blocked_at(X,Z,8):continue
            if key=='heart' and Z>118:continue
            if key in ('east','west','archive','post','gate','bell','whale','court','school','grove','cache_b') and Z<z+14 and abs(X-x)>w*.48 and roll()<.67:
                tree(X,base(Z)-1,Z,u(.78,1.41),palette if roll()<.8 else 'teal')
            else:
                m.group('hide_underbrush')
                for j in range(7):
                    R=u(3,8)
                    a=u(-7,7)
                    b=u(-7,7)
                    ell(X+a,base(Z+b)+R*.41,Z+b,R*1.35,R*.78,R,pick(('385855','608765','3e765e','638962','547b51')),6,3,'leaf')
    tree(351,44,472,1.68,'red')
    tree(910,66,298,1.31,'gold')
    tree(175,18,659,1.27,'ice')
    tree(1143,18,652,1.12,'gold')
    tree(572,0,875,.92,'red')
    tree(757,0,849,1.16,'gold')
    tree(808,90,101,1.32,'ice')
    tree(510,90,127,1.62,'teal')
def waterfall(x,y,z,w):
    m.group('land_waterfall')
    n=round(w/3)
    for i in range(n):
        def p(j,t):
            return (x+(j/n-.5)*w+t*w*.07*sin(.5*j),y-240*t*t,z+28*t+3*sin(.5*j))
        color=pick(('62d5de','89e9e4','337f9f','48a8bd','72e6eb'))
        for k in range(9):
            a,b=k/9,(k+1)/9
            quad(p(i,a),p(i+1,a),p(i+1,b),p(i,b),tint(color,1.-.45*b),'falls')
        if roll()<.3:beam(p(i,.06),p(i,.19),.64,'a4fff7',mat='glow')
def outcrops():
    m.group('land_celadon')
    quad((-1800,-168,-1800),(3000,-168,-1800),(3000,-168,2000),(-1800,-168,2000),'425388','solid')
    # Ranges of lapis pillars emerge through the star river below the paths.
    for i in range(165):
        x,z=u(-500,1800),u(-940,1190)
        radius=u(13,60)
        if 0<x<W and 0<z<H:
            if blocked_at(x,z,24):continue
            h=u(-148,-72)
        else:h=u(-116,64 if z<-140 else 28)
        m.group('land_ranges')
        boulder(x,-204,z,radius,204+h,radius*1.2,pick(('2a4261','425d75','3c5a72','4d7793')))
    for i,(x,h,z,r,c) in enumerate([(69,73,610,50,'ice'),(1291,43,486,42,'red'),(598,124,-126,89,'teal'),
                                (866,112,-123,59,'gold'),(195,73,801,61,'teal'),(984,32,890,73,'gold'),
                                (34,103,145,71,'gold'),(1118,88,71,64,'teal'),(759,22,823,32,'red'),
                                (381,103,37,48,'ice'),(585,4,302,44,'gold'),(788,0,643,35,'gold')]):
        if blocked_at(x,z,18):continue
        m.group('land_ranges')
        cuts={mat:len(m.parts[m.current,mat].pts) for mat in ('cliff','leaf','grass')}
        for j in range(7):
            X=x+u(-r*.75,r*.75)
            Z=z+u(-r*.65,r*.65)
            w=u(r*.3,r*.7)
            Y=h-u(6,55)
            boulder(X,-160,Z,w,Y+160,w,tint('325775',u(.72,1.21)))
        boulder(x,-160,z,r*.7,h+161,r*.7,'395874')
        if i%3!=1:
            # A V-shaped chute on this isolated outcrop. Leave the fissure
            # wider than the water so its two banks read in silhouette.
            for mat,start in cuts.items():
                part=m.parts[m.current,mat]
                points=np.frombuffer(part.pts,dtype='<f4',offset=start*4).reshape(-1,3)
                X,Y,Z=points.T
                bed=z-4.+.085*(h-Y)
                t=np.clip((1.15*r-abs(X-x))/(.59*r),0.,1.)
                Z-=np.maximum(Z-bed,0.)*t
                del X,Y,Z,points
        geology.summit(m,x,h,z,r,i%3!=1)
        if i%3!=1:
            waterfall(x,h,z,r*.69)
            tree(x-r*.27,h-3,z-.12*r,.89,c)
        else:
            m.group('hide_pavilions')
            for k in range(3):
                w=r*(.33-k*.056)
                box(x,h+22*k+8,z,w,18,w,'693b38','wood')
                box(x,h+22*k+11,z,w+1,7,w+1,'ffce75','glow')
                cap(x,h+22*k+14,z,w,w,9,False)
    for x,y,z,w in [(340,44,544,17),(573,44,540,29),(1010,44,532,19),(492,66,362,15),(776,90,184,24),(539,90,181,21),(1248,50,411,21)]:
        waterfall(x,y,z,w)
    for i in range(800):
        x,z=u(-180,1490),u(-330,1030)
        y=u(-134,130)
        if blocked_at(x,z):continue
        r=u(.41,1.3)
        m.group('drift_'+str(i%3))
        c=pick((green,'80cbf9','ffdd8a','ffeecc'))
        ell(x,y,z,r,r*.96,r,c,5,2,'glow')
        if i%17==0:
            beam((x,y-3*r,z),(x,y+3*r,z),.9,c,mat='glow')
            beam((x-2*r,y,z),(x+2*r,y,z),.67,c,mat='glow')
    for i in range(31):
        x,z=u(10,1250),u(-280,970)
        y=u(0,121)
        if blocked_at(x,z,35):continue
        m.group('drift_'+str(i%3))
        lantern(x,y,z,u(2.3,4.3),'ffaf69')
def horizons():
    """Deep layers of freestanding spires beyond the north ledge."""
    m.group('land_skyline')
    for layer,z in enumerate([-1310,-938,-641]):
        x=-1070
        while x<2375:
            r=u(56,187)
            x+=r*u(.73,1.16)
            Z=z+u(-84,84)
            # Reserve a valley for the orbiting ring and the morning star.
            y=u(38,231)-layer*14-101*clamp(1-abs(x-685)/308)
            c=['8cb7ce','6a95af','466b8a'][layer]
            for k in range(3):
                X=x+r*(k-1)*.57
                h=y+u(-45,31)-57*abs(k-1)
                boulder(X,-211,Z+u(-32,46),r*u(.47,.79),max(32,h+211),r*.83,tint(c,u(.88,1.14)))
                if layer==2 and k==1:
                    boulder(X+r*.36,-212,Z+64,r*.41,max(24,(h+212)*.74),r*.51,tint(c,u(.81,.97)))

def build():
    for key in plots:island(key)
    for row in spans:span(*row)
    gate()
    detail()
    oracle()
    for key in ('east','west'):terminal_lamp(key)
    whale()
    halo()
    plants()
    outcrops()
    ferry(752,939,-4,1.08,False)
    ferry(157,516,-11,.39,False)
    ferry(1106,258,53,.52,False)

    trimmings()
    horizons()
    geology.gardens(sys.modules[__name__])
    m.group('hide_mooring')
    # Two slack lines tether the bobbing shuttle to the southern landing.
    for dx,dz in [(0,0),(-2,7)]:
        a=(688+dx,6.,914+dz)
        b=(708+dx,-1.,928+dz)
        t=lerp(a,b,.45)
        v=(t[0],t[1]-2.8,t[2])
        beam(a,v,1.,'c69459')
        beam(v,b,1.,'c69459')

def mailbox(x,z,sign):
    # Cedar post box, sealed envelopes and a white homing bird.
    box(x,11,z,6,22,5,wood,'wood')
    box(x,2,z,12,4,10,oss,'stone')
    box(x,23,z,14,13,11,'ad3b27','wood')
    box(x,24,z+5.7,11,2.5,.7,'2a2030')
    box(x,30,z,17,3,14,'3a5d72','roof')
    box(x,28,z,16,1,13,brass,'gold')
    box(x+2,23,z+7,6.3,4,2,'ffebbb')
    ell(x+2,23,z+8,1,1,.7,'b74132',6,3)
    ell(x,36,z,5,3.8,2.8,'e9e9d9',8,4)
    ell(x-4*sign,40,z,2.6,2.6,2.5,'653e32',7,4)
    ell(x-5*sign,40,z+2,.5,.5,.5,'f5d882',5,2)
    tri((x-6*sign,40,z),(x-6*sign,39,z),(x-10*sign,39,z),gold)
    tri((x-2*sign,38,z+3),(x,34,z+3),(x+10*sign,37,z+2),'64728b')
    for i in [-1,1]:beam((x+i,33,z),(x+i,31,z+.5),.66,brass)

def trimmings():
    m.group('hide_votives')
    for key in ('west','east'):
        x,z,w,d,a=plots[key]
        y=base(z)
        sign=-1 if key=='west' else 1
        # White night orchids at the western enclosure, copper shutters in the east.
        for k in range(9):
            X=x+sign*(45+6*cos(k*.38))
            Z=z-37+k*8
            h=15+6*cos(k*.87)
            tube((X,y,Z),(X,y+h,Z),1.37,'814632',6,mat='wood')
            tube((X,y+h-2,Z),(X,y+h,Z),1.52,brass,6,mat='gold')
            if k>0:beam(prev,(X,y+12,Z),1.84,wood)
            prev=(X,y+12,Z)
            if key=='west':
                for j in range(3):
                    px=X+sign*u(3,12)
                    pz=Z+u(-3,3)
                    py=y+u(0,3)
                    tuft(px,py,pz,1.)
                    for g in range(3):
                        q=(px+u(-1,1),py+u(6,13),pz+u(-2,2))
                        beam((px,py,pz),q,.44,'477152')
                        ell(*q,1.25,.87,1.25,'d3ffff',5,3,'glow')
            elif k:
                box(X,y+12,Z-4,1.21,11,7.1,'8c5234','wood')
                for t in range(3):box(X-.55,y+9+t*3.2,Z-4,1,1.1,6,'ecd190','wood')
    # Fan-shaped fallen ginkgo leaves and stone dust along the rim, placed with
    # a private RNG so an extra leaf won't relocate the trees in another region.
    rr=Random(716)
    m.group('land_leaves')
    for key,(x,z,w,d,r) in plots.items():
        palette=('dab071','d79041','f2c55a','b8753f') if key in ('archive','east','gate','post','cache_b','grove') else ('7dad93','499178','99af8c','6c8e90')
        for k in range(12):
            t=rr.random()*tau
            for j in range(18):
                X,Z=contour(key,rr.gauss(t,.16),rr.uniform(.51,.99))
                a=rr.random()*tau
                s=rr.uniform(.36,1.7)
                Y=base(Z)+.72
                c=rr.choice(palette)
                tri((X,Y,Z),(X+s*cos(a),Y+.12,Z+s*sin(a)),(X+s*cos(a+.76),Y,Z+s*sin(a+.76)),c,'leaf')
    # Hanging talismans and old silks under the red knot on the practice bridge.
    m.group("hide_talismans")
    for x0,x1,z in [(359,582,693),(738,961,693),(405,564,523)]:
        for i in range(29):
            x=x0+(x1-x0)*i/28.
            y=base(z)-6.-8*sin(pi*i/7)
            if i:beam(prev,(x,y,z),.86,'e6b87b')
            prev=(x,y,z)
            if i%7==0:
                beam((x,base(z),z),prev,.8,wood)
                lantern(x,y-5,z,3.6,'ffb35c')
            elif i%2:
                h=rr.uniform(5,12)
                quad((x-1,y,z),(x+2,y,z),(x+4,y-h,z+1),(x+1,y-h,z+1),rr.choice(('c54634','e5ba73','d48349')),'leaf')
    # Pollinator lights above the temples.
    for j in range(5):
        m.group('drift_'+str(j%3))
        for k in range(16):
            x=288+u(-61,63) if j<2 else 1032+u(-58,64) if j<4 else 660+u(-100,100)
            z=646+u(-41,53) if j<4 else 120+u(-52,56)
            y=base(z)+u(3,46)
            r=u(.38,1.2)
            ell(x,y,z,r*.7,r,r*.7,'fdde8d' if j in (2,3) else '93ffe9',5,2,'glow')
    # A training mark on the stone, and the scuffs of generations of apprentices.
    m.group('land_marks')
    for i in range(75):
        x=u(623,697)
        z=u(653,715)
        y=base(z)+.99
        tri((x,y,z),(x+1,y,z+u(-1,1)),(x+u(2,8),y,z+u(-3,3)),pick(('829389','67808b','bcc4ae')),'stone')
    # Keep a few empty mooring posts in the vanished harbour.
    m.group("hide_mooring")
    for i in (-1,1):
        for j in range(3):
            x=660+i*(69+j*8)
            z=195-j*7
            y=base(z)
            tube((x,y,z),(x,y+10+j*3,z),3.3,wood,8,mat='wood')
            tube((x,y+6+j*3,z),(x,y+8+j*3,z),3.6,'ddad60',8)
            if j:beam(prev,(x,y+8+j*3,z),1.65,'e6be7a')
            prev=(x,y+8+j*3,z)
    # Lanterns along the outbound pier.
    for sign in (-1,1):
        x,z=660+sign*30,916
        tube((x,0,z),(x,33,z),1.65,wood,8,mat='wood')
        beam((x-sign*4,32,z),(x+sign*11,32,z),2.2,wood)
        lantern(x+sign*8,24,z,4.2)

def raster(vtx,faces,colors,image,zbuffer):
    # Batched barycentric rasterisation, one pixel per game unit. A real depth
    # test preserves thin inlaid stripes and prevents long triangles poking
    # through neighbouring roofs when several terraces overlap in projection.
    v=vtx[faces]
    x0=np.maximum(np.floor(v[:,:,0].min(axis=1)),0).astype(int)
    y0=np.maximum(np.floor(v[:,:,1].min(axis=1)),0).astype(int)
    x1=np.minimum(np.ceil(v[:,:,0].max(axis=1)),W).astype(int)
    y1=np.minimum(np.ceil(v[:,:,1].max(axis=1)),H).astype(int)
    widths=np.maximum(x1-x0,0)
    counts=widths*np.maximum(y1-y0,0)
    end=np.cumsum(counts)
    start=0
    while start<len(v):
        until=int(np.searchsorted(end,(0 if not start else end[start-1])+450000,side='right'))
        until=max(start+1,until)
        idx=np.repeat(np.arange(start,until),counts[start:until])
        j=np.arange(len(idx))-(end[idx]-counts[idx])+(0 if not start else end[start-1])
        x=x0[idx]+j%widths[idx]
        y=y0[idx]+j//widths[idx]
        start=until
        ax,ay,az=v[idx,0].T
        bx,by,bz=v[idx,1].T
        cx,cy,cz=v[idx,2].T
        det=(by-cy)*(ax-cx)+(cx-bx)*(ay-cy)
        live=np.abs(det)>1e-6
        det[~live]=1.
        u=((by-cy)*(x+.5-cx)+(cx-bx)*(y+.5-cy))/det
        w=((cy-ay)*(x+.5-cx)+(ax-cx)*(y+.5-cy))/det
        f=1.-u-w
        live&=(u>=-.0001)&(w>=-.0001)&(f>=-.0001)
        iz=y[live]*W+x[live]
        depth=(az*u+bz*w+cz*f)[live]
        np.maximum.at(zbuffer,iz,depth)
        front=zbuffer[iz]<=depth
        image[iz[front]]=colors[idx[live][front]]

def paint():
    # Render the 2D edition in a parallel, map-aligned camera. Local elevation is
    # subtracted so the same 6px grid drives mouse navigation in both editions.
    img=sky()
    target=np.array(img).reshape(-1,3)
    zbuffer=np.full(W*H,-5000.)
    for (group,kind),batch in m.parts.items():
        if group=='land_celadon' or group.startswith('hide_signal_'):continue
        pos=np.frombuffer(batch.pts,dtype='<f4').reshape(-1,3)
        fi=np.frombuffer(batch.counts,dtype='<i4')
        ids=np.cumsum(fi)-fi
        X,Y,Z=pos.T
        lift=np.clip(800-Z,0,42)*3/7+np.clip(606-Z,0,52)*.5+np.clip(418-Z,0,44)*.5+np.clip(266-Z,0,50)*.48
        v=Y-lift
        depth=v+.67*Z
        px=X
        py=Z-.64*v
        normal=np.cross(pos[ids+2]-pos[ids],pos[ids+1]-pos[ids])
        normal/=np.maximum(np.linalg.norm(normal,axis=1)[:,None],1e-8)
        incidence=np.sum(normal*np.array([-.412,.818,.396]),axis=1)
        c=np.frombuffer(batch.colors,dtype='u1').reshape(-1,3)[ids].astype(float)
        if kind=='glow':
            c=c*1.22
        elif kind=='falls':c=c*.96
        else:
            illumination=.67+.41*np.abs(incidence)
            c=c*illumination[:,None]
            c=c*np.array([.99,1,1.07])+np.array([1,1,3])
        alpha=np.minimum(np.maximum((-np.minimum.reduceat(v,ids)-21)*.007,0),.84)[:,None]
        c=(1.-alpha)*c+alpha*np.array([42,76,108])
        cols=np.repeat(np.clip(c,0,255).astype('u1'),fi-2,axis=0)
        faces=np.frombuffer(batch.faces,dtype='<i4').reshape(-1,3)
        raster(np.stack((px,py,depth),axis=1),faces,cols,target,zbuffer)
    values=target.reshape(H,W,3).astype(np.float32)
    depth=zbuffer.reshape(H,W)
    # Occlusion on the low side of silhouettes, especially under eaves.
    shade=np.zeros((H,W))
    for dx,dy in [(1,0),(-1,0),(0,1),(0,-1),(3,2),(-3,2),(0,-3),(0,-8)]:
        gap=np.roll(depth,(dy,dx),axis=(0,1))-depth
        shade+=np.clip((gap-4)*.05,0,1)
    values*=1.-np.clip(shade[:,:,None]*.087*(depth[:,:,None]>-5000),0,.44)
    nr=np.random.default_rng(4053)
    noise=nr.normal(0,1.8,size=(H,W))+.7*nr.normal(0,1.4,size=(H//2,W//2)).repeat(2,axis=0).repeat(2,axis=1)
    values=np.clip(values+noise[:,:,None],0,255).astype('uint8')
    # The foreshortened calligraphy would otherwise be just 7 pixels tall.
    # Restore the four signs at the pixel edition's native reading size.
    from PIL import ImageFont
    img=Image.fromarray(values)
    font_path=next((p for p in [Path('C:/Windows/Fonts/simkai.ttf'),Path('C:/Windows/Fonts/msyhbd.ttc'),Path('/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc')] if p.is_file()),None)
    if font_path:
        d=ImageDraw.Draw(img)
        for x,z,name,w in [(660,779,'归雁门',35),(438,790,'云中信驿',34),(660,440,'镇山钟',29),(948,436,'司音阁',26)]:
            font=ImageFont.truetype(str(font_path),15)
            d.rectangle((x-w,z-10,x+w,z+10),'#243850','#eeb55c')
            d.line((x-w+2,z+9,x+w-2,z+9),'#92692c')
            d.text((x,z+1),name,anchor='mm',font=font,fill='#ffe199')
    img.save(OUT/'ruins.png')
if __name__=='__main__':
    walk=mask()
    build()
    m.save('ruins')
    if '--geometry' not in sys.argv:paint()
