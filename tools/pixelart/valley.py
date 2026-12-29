"""Native pixel scenery and foot masks for Qingxi and Qinghe.
Run with Python 3, Pillow and NumPy. All geometry, colours and tile details
are generated here, with no source images and no interpolation pass.
"""
from pathlib import Path
import math
import random
from functools import lru_cache
from PIL import Image, ImageDraw
import numpy as np

DEST = Path(__file__).resolve().parents[2] / "pixel"
W, H = 1280, 704
RI=random.randint
R=random.random
C=random.choice
sin,cos,pi=math.sin,math.cos,math.pi
DARK="273747"
WARM="522e35"
GOLD="f8c257"
GLOW="ffe6a1"

@lru_cache(None)
def col(s):
    return tuple(bytes.fromhex(s)) if isinstance(s,str) else s

def line(x,y,u,v,c,t=1):
    d.line((int(x),int(y),int(u),int(v)),col(c),t)

def rect(x,y,u,v,c):
    d.rectangle((int(x),int(y),int(u),int(v)),col(c))

def dot(x,y,c):
    d.point((int(x),int(y)),col(c))

def poly(p,c):
    d.polygon(p,col(c))

def e(x,y,w,h,c):
    d.ellipse((int(x-w),int(y-h),int(x+w),int(y+h)),col(c))

def path(pts,c,w=1):
    d.line(pts,col(c),w)

def solid(x,y,u,v):
    terrain.rectangle((int(x),int(y)-24,int(u),int(v)),0)

def block(x,y,w,h):
    terrain.ellipse((int(x-w),int(y-h)-21,int(x+w),int(y+h)),0)

def seed(k):
    random.seed(k)

def noise(scale,salt):
    g=np.random.default_rng(salt).random((H//scale+2,W//scale+2))
    x,y=np.meshgrid(np.arange(W)/scale,np.arange(H)/scale)
    i,j=x.astype(int),y.astype(int)
    f,b=x-i,y-j
    return (g[j,i]*(1-f)+g[j,i+1]*f)*(1-b)+(g[j+1,i]*(1-f)+g[j+1,i+1]*f)*b

def begin(town):
    global im,d,walk,terrain
    k=2928 if town else 1417
    seed(k)
    n=1.6*noise(100,k)+1.1*noise(41,k+4)+.63*noise(13,k+11)+.43*noise(7,k+44)+.24*noise(3,k+1)+.1*noise(1,k+9)
    y,x=np.mgrid[:H,:W]
    n=n-.55*np.minimum(1,np.maximum(0, np.abs(y-345)-220)/130.)
    palette=['32655c','427b5c','59925a','77a957','91b655','abc35f','bacd65','c7d372']
    px=np.asarray([col(h) for h in palette],dtype='uint8')[np.digitize(n,[.8,1.03,1.35,1.66,1.98,2.31,2.63])]
    im=Image.fromarray(px)
    d=ImageDraw.Draw(im,'RGBA')
    walk=Image.new('L',(W,H),0)
    terrain=ImageDraw.Draw(walk)
    terrain.rectangle((30,38,W-31,H-35),255)
    for _ in range(7500):
        x,y=RI(0,W),RI(0,H)
        c=C(['75a758aa','608c557e','c4d568aa','d8dd6a95'])
        for _ in range(RI(1,4)):
            line(x,y,x+RI(1,7),y,c)
            x+=RI(-3,5)
            y+=1
    for _ in range(1700):grass(RI(0,W),RI(0,H))

def grass(x,y,gold=False):
    for _ in range(RI(3,8)):
        h=RI(2,6)
        a=x+RI(-5,4)
        b=y+RI(-2,2)
        u=a+RI(-2,2)
        line(a,b,u,b-h,"729944" if gold else C(["538e50","4c8c55","629b4c"]))
        line(a+1,b-1,u+1,b-h,C(["f9d453","ebc552"]) if gold else C(["c8d960","b9d35e","90bc50"]))

def wildflowers(x,y,w=18,h=8,c=None):
    c=c or C(['ffb599','fff2bf','ffa67f','ffee71','fd989e','e2baf3'])
    for _ in range(RI(4,10)):
        a,b=x+RI(-w,w),y+RI(-h,h)
        grass(a,b)
        line(a,b,a+1,b-6,'477a52')
        line(a+1,b-6,a+4,b-6,'97754a')
        rect(a+1,b-8,a+3,b-7,c)
        line(a,b-7,a+4,b-7,c)
        dot(a+2,b-7,'ef9b3e')
        dot(a+1,b-8,'fff6c0')

def road(pts,w,stone=False):
    field=Image.new('1',(W,H))
    own=ImageDraw.Draw(field)
    own.line(pts,1,w)
    k=w+int(pts[0][1])+len(pts)
    yy,xx=np.mgrid[:H,:W]
    dx=(noise(31,k)*12+noise(7,k+1)*9+noise(2,k+2)*6-13).astype(int)
    dy=(noise(23,k+5)*13+noise(7,k+8)*7+noise(2,k+9)*6-13).astype(int)
    m=np.asarray(field)[(yy+dy).clip(0,H-1),(xx+dx).clip(0,W-1)]
    p=noise(24,k+6)*.53+noise(8,k+31)*.26+noise(3,k+41)*.14+noise(1,k)*.07
    palette=['ac8863','c8996c','d9a873','e2b77b','edc888','efd191','f1d997','fae1a4']
    tags=np.digitize(p,[.05,.1,.19,.28,.52,.7,.82])
    art=np.asarray(im).copy()
    art[m]=np.array([col(t) for t in palette],dtype=np.uint8)[tags[m]]
    im.paste(Image.fromarray(art))
    for i in range(int(np.sum(m)/120)):
        x,y=RI(1,W-2),RI(1,H-2)
        if not m[y,x]:continue
        line(x,y,x+RI(1,4),y,'bd855f')
        line(x,y-1,x+RI(1,3),y-1,'fae09f')
    rim=m & (~np.roll(m,-2,axis=0) | ~np.roll(m,2,axis=0) | ~np.roll(m,-2,axis=1) | ~np.roll(m,2,axis=1))
    edge=np.argwhere(rim)
    for _ in range(len(edge)//20):
        y,x=C(edge)
        grass(int(x),int(y))

def stepping(x,y,w=19,h=10,kind=0):
    p=C([('826b56','a99871','d6bf8d','e4d39b'),('9e7859','c4a475','e2c48f','f3dc9a')]) if kind==0 else ('646760','939983','b6bba0','d4d4ae')
    def patch(v,c):
        poly([(x+3,y+v),(x+w-4,y+v),(x+w,y+v+3),(x+w-2,y+v+h-2),(x+w-9,y+h+v),(x+3,y+v+h-1),(x,y+v+3)],c)
    patch(2,p[0]);patch(1,p[1]);patch(0,p[2])
    line(x+4,y,x+w-4,y,p[3])
    line(x+1,y+3,x+3,y+1,p[3])
    line(x+w-8,y+h-2,x+w-3,y+h-3,p[1])
    if R()<.58:line(x+4,y+3,x+7,y+3,p[3])

def shadow(x,y,w,h):
    e(x+4,y+3,w+3,h+1,'25384d3b')
    e(x+1,y,w,h,'1f344955')

def rock(x,y,w,h):
    shadow(x,y,w,4)
    ts=RI(2,6)
    base=[(x-w,y-3),(x-w+1,y-h//2),(x-w//2,y-h),(x+2,y-h-1),(x+w-3,y-h*2//3),(x+w,y-ts),(x+w//2,y+1),(x-w//3,y)]
    poly(base,'3a5153')
    poly([(x-w+1,y-4),(x-w+2,y-h//2),(x-w//2,y-h+1),(x+2,y-h),(x+w-5,y-h*2//3),(x+w-1,y-5),(x+w//2,y-2),(x-w//3,y-1)],'667677')
    poly([(x-1,y-2),(x-w//4,y-h//2),(x+3,y-h+1),(x+w-5,y-h*2//3),(x+w-2,y-6),(x+w//2,y-3)],'4e6164')
    poly([(x-w+1,y-h//2),(x-w//2,y-h+1),(x+1,y-h),(x+w-5,y-h*2//3),(x-2,y-h//2+1)],'95a395')
    path([(x-w+1,y-h//2),(x-w//2,y-h+1),(x+1,y-h)],'c6c09d')
    for j in range(w//2):
        a,b=x+RI(-w//2,w//4),y-RI(h//2,h-1)
        line(a,b,a+RI(1,4),b,C(['a9b07d','9baf77','6e8c72','c8bd8b']))

TREES={
 'pine':['173846','1e4951','226059','2b7651','3e9754','66af58','99c45c','e0e470'],
 'mint':['143845','1c5457','246c61','30895d','5eb65c','91c858','c4e06f','f5e883'],
 'teal':['182e46','144353','1d5551','236d5a','29845a','4e9c59','8cba5b','cde673'],
 'gold':['51333c','81382d','9f472c','c46729','e88c22','f4b12d','ffda5e','fff29a'],
 'pink':['542d48','80374e','ab3b54','d95365','ea7681','f89388','ffb2a3','ffe6bf'],
 'sage':['204044','295340','406e41','608a42','85af41','afd245','cee358','ece979'],
 'red':['643246','8e3834','b0492c','d85628','ed7125','f78e39','fea543','ffdb6a']
}

def cluster(x,y,w,h,colors,k=3):
    # Graduated leaf masses; individual branches break up their silhouette.
    c=colors
    rim=c[max(0,k-3)]
    e(x,y+1,w,h,rim)
    lobes=[]
    for a in range(15):
        t=a*pi/7.5
        u=int((w-3)*cos(t)*RI(8,11)/10)
        v=int((h-2)*sin(t)*RI(8,11)/10)
        size=RI(max(3,w//7),max(4,w//3))
        e(x+u,y+v+2,size,size*.69,rim)
        lobes.append((u,v,size))
    e(x-1,y-2,w,h-1,c[k])
    for u,v,size in lobes:
        idx=min(6,max(0,k-int((u+2*v)/w)-1))
        e(x+u,y+v-1,size,size*.64,c[idx])
        e(x+u-1,y+v-3,size-1,max(size*.6-1,1),c[min(7,idx+1)])
    for _ in range(max(12,w*h//5)):
        a=R()*pi*2
        dist=R()**.62
        u=x+int(w*cos(a)*dist)
        v=y+int(h*sin(a)*dist)
        idx=max(1,min(7,k+int((x-u)*.7/w+(y-v)*1.8/h)+C([0,0,1,1,2,-1])))
        tw=RI(1,4)
        if tw>2:
            line(u-1,v+1,u+tw,v+1,c[idx-1])
            line(u,v-1,u+tw-2,v-1,c[idx])
        line(u,v,u+tw,v,c[idx])
        if R()<.24:dot(u,v-1,c[min(7,idx+1)])

def bush(x,y,r,kind='mint',mask=True):
    c=TREES[kind]
    shadow(x,y,r,5)
    if mask:block(x,y-r//2,r,r//2)
    for dx,dz in [(0,.53),(-.61,.38),(.62,.33),(-.16,.72)]:
        cluster(int(x+dx*r),int(y-dz*r),max(int(r*.45),5),max(int(r*.32),4),c,4 if dz>.4 else 3)

def tree(x,y,r,kind='pine',sx=0):
    c=TREES[kind]
    h=int(r*1.69)
    cx=x+sx
    shadow(x+9,y,int(r*.71),int(r*.24))
    e(x+22,y-14,r+10,int(r*.63),'25454b48')
    e(x+24,y-8,r-2,int(r*.47),'203e4b35')
    for n in range(7):
        e(x+sin(n*3.713)*r*1.05+18,y+cos(n*3.713)*r*.55-9,r*.26,r*.16,'21484d2c')
    block(x,y-9,16,17)
    block(cx,y-h,r+3,int(r*.85))
    # Trunk, bark and roots.
    for i in [-1,1]:
        for x1 in (6,12):
            line(x+i*2,y-15,x+i*x1,y+3,'472f31',5)
            line(x+i*2-1,y-13,x+i*x1-1,y+1,'976141',2)
    for w,clr,off in [(16,'3e3330',0),(13,'6e4140',-1),(6,'a96642',-4),(2,'c28052',-6)]:
        path([(x+off,y),(x-2+off,y-18),(x+4+off,y-33),(cx+off,y-h)],clr,w)
    for k in [-1,1]:
        roots=[(x,y-18),(x+4*k,y-23),(cx+16*k,y-int(h*.39)),(cx+22*k,y-h//2),(cx+k*22,y-h+11)]
        path(roots,'442936',8)
        path([(a-1,b) for a,b in roots],'773a2f',5)
        path([(a-2,b) for a,b in roots],'b6693d',2)
        tx,ty=roots[2]
        path([(tx,ty),(tx+10*k,ty-4),(tx+17*k,ty-12)],'653836',4)
        path([(tx-1,ty-1),(tx+10*k,ty-6),(tx+17*k,ty-14)],'9b5736',2)
        path([(x+6*k,y-1),(x+8*k,y-10),(x+5*k,y-16)],'623638',4)
    for dx,dy,ra,l in [(.46,.14,.60,2),(-.46,.01,.59,3),(0,.34,.62,2),(.42,-.31,.48,3),(-.19,-.48,.57,4),(-.62,-.08,.44,4),(.1,-.03,.53,3),(.54,.22,.37,3),(-.43,.39,.47,4),(.11,.49,.34,3),(.3,-.43,.37,4),(-.23,-.22,.47,5),(-.1,-.68,.39,5)]:
        jitter=sin(x*.97+y*.26+dy+dx*3.6+ra)
        splat=.86+jitter*.14
        crown=dx*(1.+.27*dy) if kind in ('pine','teal','sage') else dx
        tx,ty=cx+int(r*crown+r*jitter*.069),y-h+int(r*dy+jitter*r*.12)
        cluster(tx,ty,int(r*ra*splat),int(r*ra*splat*.79),c,max(1,l-1))
        _det=random.getstate()
        for q in range(5):
            dx2=RI(-16,16)*r/50.
            dy2=RI(-10,10)*r/50.
            if q==0:dy2-=7
            leaf=RI(5,12)
            cluster(tx+int(dx2),ty+int(dy2),leaf,max(4,leaf//2),c,min(6,max(2,l+RI(-1,1))))
        random.setstate(_det)
    for i in range(40):
        a=R()*2*pi
        u=cx+cos(a)*r*1.15
        v=y-h+sin(a)*r*.88
        line(u,v,u+RI(1,3),v,c[C([2,3,5,6])])
    if kind in ('gold','pink','red'):
        for _ in range(53):
            u=x+RI(-r-8,r+35)
            v=y+RI(-9,25)
            line(u,v,u+RI(1,3),v,c[RI(3,6)])
            if R()<.34:dot(u,v-1,c[7])
    for side in (-1,1):grass(x+side*10,y+1)

def bamboo(x,y,h,w=34):
    shadow(x,y,w,8)
    block(x,y-h//2,w,h//2)
    for off in range(-w,w,9):
        u=x+off
        v=y+RI(-5,4)
        slope=RI(-12,12)
        ht=int(h*R()*.46+h*.54)
        line(u,v,u+slope,v-ht,'234f4b',5)
        line(u-1,v,u+slope-1,v-ht,'50834a',3)
        line(u-2,v,u+slope-2,v-ht,'a7bd55')
        for j in range(16,ht,17):
            m=u+int(j*slope/ht)
            line(m-2,v-j,m+2,v-j,'203f3e',2)
            line(m-2,v-j-1,m+1,v-j-1,'92b752')
        for j in (ht,ht-25,ht-52):
            if j<20:continue
            tx=u+int(j*slope/ht)
            for side in (-1,1):
                px=tx+RI(4,18)*side
                py=v-j-RI(4,14)
                line(tx,v-j,px,py,'346748')
                for _ in range(7):
                    u2=px+RI(6,19)*side
                    v2=py+RI(-7,14)
                    poly([(px,py),(u2,v2),((px+u2)/2,(py+v2)/2-3)],C(['23604e','3b8752','85bb4d','5aa54f','287447']))


def beam(x,y,u,v,w=5,red=False):
    pal=('522638','91392c','cf4f2f','ea8350') if red else ('492d33','784437','a76744','cd8c56')
    for a,c in enumerate(pal):
        side=(w-a*2>1)
        if not side and a>1:break
        line(x-a//2,y-a//2,u-a//2,v-a//2,c,max(1,w-a*2))

def fence(x1,x2,y,brown=True):
    if x2<=x1:return
    solid(x1-4,y-2,x2+4,y+2)
    shadow((x1+x2)//2,y+1,(x2-x1)//2,5)
    for z in (7,18):
        beam(x1,y-z,x2,y-z,5)
        line(x1,y-z-2,x2,y-z-2,'ddb067')
    for x in range(x1,x2,7):
        if (x//7)%4:beam(x,y-22,x+RI(-1,1),y-2,3)
    for x in [*range(x1,x2,27),x2]:
        beam(x,y-29,x,y,7)
        rect(x-3,y-30,x+2,y-28,'d6a363')
        line(x-2,y-29,x+2,y-29,'ffe385')
        line(x-3,y-20,x+2,y-18,'edbd64')
        line(x-3,y-17,x+2,y-19,'ad7643')
        grass(x+5,y+2)

def lamp(x,y,s=1.,tassels=True):
    w=max(4,int(8*s))
    h=max(5,int(10*s))
    if tassels:
        for j in (-1,0,1):
            line(x+j,y+h+2,x+j,y+h+10+(1 if j==0 else 0),['b43229','f25c22','b53b31'][j])
    e(x,y,w,h,'632336')
    e(x,y,w-1,h-1,'ac2b2b')
    e(x-1,y-1,w-2,h-2,'ed4127')
    for off in (-.45,0.,.45):
        a=int(x+off*w)
        path([(a-1,y-h+2),(a-2,y-1),(a,y+h-2)],'ff9e35' if off<.1 else 'd93120')
        if off<.1:line(a-1,y-h+3,a-1,y+h-4,'ffb944')
    line(x-w+2,y-3,x-2,y-3,'ffe982')
    for z in (y-h-1,y+h-1):
        rect(x-w//2,z,x+w//2,z+2,'672c32')
        line(x-w//2+1,z+1,x+w//2-1,z+1,'f8b443')
    dot(x,y+h+4,'ffb443')

def post(x,y,height=48,s=1.):
    shadow(x,y,10,3)
    solid(x-5,y-2,x+6,y+2)
    beam(x,y,x,y-height,7)
    beam(x-8,y-height+3,x+20,y-height+3,6)
    beam(x+1,y-height+16,x+15,y-height+3,5)
    line(x+16,y-height+4,x+16,y-height+13,DARK)
    lamp(x+16,y-height+21,s)
    base(x,y,7)

def base(x,y,r=9):
    rect(x-r,y-7,x+r,y,'37414e')
    rect(x-r+1,y-6,x+r-1,y-1,'65716b')
    rect(x-r+2,y-6,x+1,y-2,'909983')
    rect(x-r-1,y-8,x+r+1,y-6,'46535c')
    rect(x-r,y-8,x+r-1,y-7,'bdb997')

def pillar(x,y,h,w=12,red=False):
    r=w//2
    colors=('542c37','8f3027','c44126','ef6c37','fea658') if red else ('462e34','623b33','82432e','aa603d','c47f48')
    rect(x-r-1,y-h,x+r+1,y,colors[0])
    rect(x-r,y-h,x+r,y,colors[1])
    rect(x-r,y-h,x+r-3,y,colors[2])
    rect(x-r+2,y-h,x-r+4,y,colors[3])
    line(x-r+2,y-h,x-r+2,y,colors[4])
    base(x,y,r+3)
    for h1 in [h-7,14]:
        rect(x-r-1,y-h1-2,x+r+1,y-h1+1,'6f3c36')
        rect(x-r,y-h1-1,x+r,y-h1,'ce8443')
        line(x-r,y-h1-1,x+1,y-h1-1,'fbc75f')
        dot(x,y-h1,GLOW)

def lattice(l,y,w,h,lit=True):
    rect(l-3,y-2,l+w+3,y+h+3,'4f3134')
    rect(l,y,l+w,y+h,'e2b868' if lit else '42736e')
    rect(l,y,l+w,y+h//3,'bd7c43' if lit else '314a53')
    rect(l,y+h//2,l+w,y+h-1,'ffdb86' if lit else '75a99b')
    for i in range(0,w+1,6):
        line(l+i-1,y,l+i-1,y+h,'916244' if lit else '38524e')
        line(l+i,y,l+i,y+h,'663832')
    for i in [2,7,h-7,h-2,h//2]:line(l,y+i,l+w,y+i,'773e31')
    for edge in (l-1,l+w):
        line(edge,y,edge,y+h,'64302f',3)
    for j in (y-2,y+h+2):
        line(l-4,j,l+w+4,j,'643032',4)
        line(l-4,j-1,l+w+3,j-1,'c07b4a')
    for yy in (y+4,y+h-5):
        for a in range(l+3,l+w,12):dot(a,yy,'ffedb1' if lit else '9cc491')

def screen(x,y,w,h,opened=False):
    l=x-w//2
    rect(l-4,y-h-2,l+w+4,y+1,'452934')
    if opened:
        rect(l+1,y-h+3,l+w-1,y-2,'2e2936')
        rect(l+4,y-h+12,l+w-4,y-10,'282838')
        for z in range(6):line(l+2+z,y-9+z,l+w-5-z,y-9+z,'593334')
        for edge,sign in [(l,-1),(l+w,1)]:
            x1=edge+9*sign
            rect(min(edge,x1),y-h,max(edge,x1),y-2,'945031')
            beam(x1,y-h,x1,y,3)
            for i in range(3,h-1,5):line(x1,y-i,edge,y-i,'422a37',2)
            line(edge,y-h,edge,y-1,'38243c',2)
        return
    for i in range(l,l+w,7):
        rect(i,y-h,i+6,y-2,'8e4c33')
        line(i,y-h,i,y-2,'633333',2)
        line(i+1,y-h,i+1,y-2,'af6741')
    for z in (y-5,y-25):beam(l,y if z==0 else z,l+w,z)
    lattice(l+3,y-h+2,w-6,h-32,False)
    beam(x,y-h,x,y,3)
    for sign in (-1,1):
        e(x+sign*5,y-18,3,4,'622d2a')
        e(x+sign*5,y-19,2,2,'e2a63d')
        dot(x+sign*5,y-20,'fff4b2')

def stairs(x,y,w,n=4):
    for i in range(n):
        j=y+i*5
        r=w//2+i*3
        rect(x-r-1,j,x+r+1,j+6,'5e5751')
        rect(x-r,j,x+r,j+4,'877969')
        rect(x-r,j,x+r,j+2,'c0af8e')
        line(x-r,j+2,x+r,j+2,'e9cc99')
        line(x-r+RI(4,18),j+3,x-r+22,j+3,'b39972')
        line(x+9,j,x+9,j+2,'82736b')
        line(x-20,j,x-20,j+1,'967d62')

ROOFS={
 'blue':['1e2a3a','223447','284459','33586a','407282','588a8f','83b0a9','b2d8bf'],
 'jade':['192e3a','1e4046','205454','24665e','318374','52a389','9bcda2','cbecad'],
 'gray':['263342','303745','354456','4e5b69','657280','77878b','94a59b','c5cabb'],
 'rust':['552d3b','652f35','88392f','a4472e','c76431','d7883b','eca84a','ffda78']
}

def roof(cx,y,w,h,kind='blue',corner=15,shrine=0):
    c=ROOFS[kind]
    r=w//2
    def offset(u,v):
        # upturned hip eaves
        return int(-corner*(abs(u)**4)*(.62+.38*v))
    def pt(u,v):
        return (cx+int(u*r*(.685+.315*v)), y-h+int(h*v)+offset(u,v))
    def row(v,dy=0):
        return [(xx,yy+dy) for xx,yy in [pt(i/48,v) for i in range(-48,49)]]
    # Bracket beams under the eaves
    for u in range(-85,86,7):
        xx,yy=pt(u/100,1)
        beam(xx-4,yy+10,xx+4,yy+10,4,True)
        rect(xx-2,yy+5,xx+2,yy+9,'673631')
        dot(xx,yy+10,GOLD)
    path(row(1,5),'4a2a33',9)
    path(row(1,7),'ae572c',3)
    path(row(1,6),'f2af49' if shrine else 'd88848')
    n=max(14,int(w/5.7))
    for j in range(max(3,h//8)):
        start=j/max(3,h//8)
        end=(j+1)/max(3,h//8)
        for i in range(n):
            u,v=2*i/n-1,2*(i+1)/n-1
            a,b,m,f=pt(u,start),pt(v,start),pt(v,end),pt(u,end)
            t=max(1,min(5,3+RI(0,1)+int(start*1.1)-int(1.55*max(0,u))))
            poly([a,b,m,f],c[t])
            path([a,f,m],c[t-1])
            path([(a[0]+1,a[1]),(f[0]+1,f[1]-1)],c[t+1])
            if i%3==0:line(f[0]+2,f[1]-1,m[0]-1,m[1]-1,c[t+1])
    # hip ridges
    for side in (-1,1):
        a,b=pt(side*.98,0),pt(side,1)
        path([a,b],c[1],5)
        path([(a[0]-1,a[1]),(b[0]-1,b[1])],c[6],2)
    path(row(1,1),c[0],5)
    path(row(1,-1),c[5])
    for i in range(n):
        x,z=pt(2*i/n-1,1)
        e(x,z+2,2,2,c[1])
        e(x-1,z+1,1,1,c[5])
        dot(x-1,z,c[7] if i%3 else c[6])
    path(row(0),c[1],8)
    path(row(0,-1),c[4],5)
    path(row(0,-3),c[6],2)
    for side in (-1,1):
        for u,v in [(side,1),(side,0)]:
            x,z=pt(u,v)
            gold='f5ba51' if shrine else c[6]
            wing=[(x-9*side,z+1),(x+2*side,z-1),(x+7*side,z-5),(x+9*side,z-13)]
            path(wing,c[0],5)
            path([(a,b-1) for a,b in wing],gold,2)
            path([(x+3*side,z-8),(x,z-12),(x-4*side,z-11),(x-3*side,z-8)],c[2],3)
            line(x-4*side,z-13,x+side,z-12,gold)
        if shrine:
            x,z=pt(.93*side,1)
            line(x,z+3,x,z+13,'7f392b')
            e(x,z+12,3,4,'d58536')
            rect(x-3,z+14,x+3,z+15,GOLD)
            line(x,z+15,x,z+21,'b73228',2)
    if shrine:
        for x,z in row(.05)[::7]:
            rect(x-1,z-3,x+2,z,GOLD)
        path(row(1,4),GOLD)

def house(x,y,w=184,tile='blue',op=True,rich=0):
    r=w//2
    h=74 if not rich else 83
    solid(x-r-6,y-h-50,x+r+6,y+3)
    solid(x-r-14,y-h+2,x+r+14,y-h+23)
    lattice_shade(x,y,r)
    shadow(x+6,y,r+14,9)
    # Front veranda, plaster, half-timber frames.
    rect(x-r-4,y-h-8,x+r+4,y,'472b32')
    rect(x-r,y-h-3,x+r,y-12,'dec79a')
    rect(x-r,y-h-1,x+r,y-h+28,'af946f')
    for b in range(x-r+3,x+r,15):
        for k in range(3):
            a=RI(y-h+26,y-15)
            line(b,a,b+RI(2,8),a,C(['caae7f','e9d4a3']))
    for a in range(x-r,x+r,7):
        rect(a,y-23,a+6,y-11,'84462e')
        line(a,y-23,a,y-11,'502e32')
        line(a+1,y-21,a+1,y-11,'ad6943')
    for a in range(y-11,y+1,4):
        line(x-r-6,a,x+r+6,a,'713c32',4)
        line(x-r-6,a-1,x+r+6,a-1,'bd7950',2)
    for s in (-1,1):
        a=x+s*((r+32)//2)
        win=max(20,((r-46)//6)*6)
        lattice(a-win//2,y-h+24,win,h-50,s<0)
    screen(x,y-8,38,h-24,op)
    for a in (x-r+3,x-29,x+29,x+r-3):
        pillar(a,y,h,11,rich)
    for m in (-1,1):
        a=x+(r-17)*m
        line(a,y-h+2,a,y-h+22,'632c35')
        lamp(a,y-h+27,.97 if rich else .8)
    beam(x-r-8,y-h+12,x+r+9,y-h+12,9,rich)
    for m in (-1,1):
        for u in [x-r+3,x-29,x+29,x+r-3]:
            beam(u+m*9,y-h+10,u+m*3,y-h+19,4,rich)
    if op:stairs(x,y+1,56,3)
    if rich:plaque(x,y-h+16)
    roof(x,y-h+2,w+42,60,tile,18,rich)

def plaque(x,y):
    rect(x-21,y-8,x+21,y+8,'5a2931')
    rect(x-20,y-7,x+20,y+7,'d68f43')
    rect(x-19,y-6,x+19,y+6,'233e48')
    for z in (-12,0,12):
        j=x+z
        poly([(j-5,y),(j,y-4),(j+5,y),(j,y+4)],'c08a41')
        poly([(j-3,y),(j,y-2),(j+3,y),(j,y+2)],'314a50')
        dot(j,y,'fce59c')
        if z==0:line(j,y-1,j,y+1,GLOW)


def fish(x,y,c='ef663a'):
    e(x+1,y+3,9,3,'15465688')
    poly([(x+7,y),(x+13,y-3),(x+12,y+1),(x+13,y+4)],'ffb45ea9')
    e(x,y,7,3,c+'c7')
    e(x-3,y-1,2,1,'ffe49def')
    line(x+2,y-2,x+2,y+1,'f9e6c2c7')
    dot(x-5,y,DARK)

def lily(x,y,flower=False):
    for _ in range(RI(4,9)):
        a,b=x+RI(-15,15),y+RI(-9,9)
        z=RI(3,7)
        e(a,b+1,z,int(z*.63)+1,'256456')
        e(a,b,z,int(z*.63),C(['60a550','8bc255','7aaf5d']))
        line(a,b,a+z-1,b+1,'387852')
        line(a-z//2,b-z//2,a+1,b-z//2,'ccda71')
    if flower:
        e(x,y,6,3,'356a56')
        for u,v in [(-4,-4),(3,-4),(0,-6),(-2,-2),(2,-2)]:
            e(x+u,y+v,2,3,'f58188')
            line(x+u-1,y+v-1,x+u,y+v-3,'ffdbbd',2)
        e(x,y-3,2,1,'ffd75e')

def creek():
    top=np.arange(H)
    mid=615+np.sin((top-375)*.012)*32
    side=65+np.sin((top-375)*.043)*4+np.cos((top-375)*.019)*6
    lfts,rghts=mid-side,mid+side
    for a in [lfts,rghts]:
        a+=np.interp(top,top[::6],[RI(-4,4) for _ in top[::6]])
    for j in range(H):
        left,right=int(lfts[j]),int(rghts[j])
        terrain.line((left-2,j,right+2,j),0)
        line(left,j,right,j,'278b9b')
        for x,k in [(left,1),(right,-1)]:
            for dx,c in [(34,'319ba6'),(23,'46aeb3'),(15,'5fbab1'),(7,'8bceae'),(3,'b7d49b')]:
                line(x,j,x+k*(dx+RI(-1,1)),j,c)
            line(x,j,x-5*k,j,'496d57')
            if R()<.83:dot(x-4*k,j,'718c59')
    for i in range(1150):
        y=RI(1,H-2)
        x=RI(int(lfts[y])+5,int(rghts[y])-15)
        v=RI(2,18)
        line(x,y,x+v,y,C(['69c9ccaa','acf4db9e','216e9156','60cdc94b']))
        if i%5==0:line(x-4,y-2,x+8,y-2,'f3f3b5b2')
    for j in range(50):
        x,y=int(mid[j*14])+RI(-32,32),j*14
        e(x,y,RI(1,5),RI(1,3),'57888955')
    for s in [-1,1]:
        for j in range(1,H,8):
            a,b=(lfts if s<0 else rghts)[j]+s*4,j
            if 329<b<424:continue
            if RI(0,6)>1:
                rock(int(a),b,RI(6,17),RI(7,15))
                line(a-s*4,b,a-s*8,b,'dbf7d4')
            if R()<.78:grass(int(a)+s*13,b)
    for j in range(10):
        y=RI(5,680)
        a=mid[y]+C([-42,41])
        lily(int(a),y,j%3==0)
    for n in (52,282,312,470,487,646):
        fish(int(mid[n])+RI(-17,13),n,C(['f78943','f1c684','c55e2f']))

def watermill(x,y):
    # Only the base and water trough are static. A second surface contains
    # twelve poses over one tooth, so the spokes stay sharp while rotating.
    global d
    solid(x-42,y-42,x+41,y+40)
    e(x,y+36,41,10,'26454f8f')
    for k in (-20,-10):
        beam(x-14,y,x+k,y+31,7)
        beam(x+3,y,x+k,y+32,5)
    for a in (x-64,x-38):beam(a,y-2,a,y+22,6)
    for j in (0,9):beam(x-72,y-4+j,x+8,y-4+j,6)
    line(x-71,y,x+11,y,'338697',3)
    line(x-66,y,x+9,y,'8ddec9')
    for a in range(-67,0,13):
        line(x+a,y-4,x+a,y+6,'b68654',2)
        line(x+a+2,y-4,x+a+2,y+6,'834834')
    for _ in range(14):
        a,b=x+RI(-29,29),y+RI(33,42)
        line(a,b,a+RI(2,8),b,'d9facc')
    world=d
    separate=Image.new("RGBA",(96*12,96))
    d=ImageDraw.Draw(separate,'RGBA')
    for frame in range(12):
        x,y=frame*96+48,48
        def pt(a,r,dx=0,dy=0):
            return (round(x+r*cos(a)+dx),round(y+r*sin(a)+dy))
        for off in (-4,0):
            for j in range(12):
                a=(j+frame/12)*pi/6
                for k,c,t in [(0,'482e33',6),(.043,'885039',3),(.03,'be7847',2)]:
                    line(x+off,y,*pt(a+k,36,off),c,t)
            for r,c,w in [(37,'3c2a32',5),(35,'894331',3),(33,'d9884e',2),(31,'613833',1)]:
                d.ellipse((x-r+off,y-r,x+r+off,y+r),None,col(c),w)
        for j in range(12):
            a=(j+frame/12)*pi/6
            blade=[pt(a-.065,31),pt(a+.07,32),pt(a+.1,40),pt(a-.08,41)]
            poly(blade,'593134')
            path(blade+[blade[0]],'472831')
            poly([pt(a-.04,32),pt(a+.04,32),pt(a+.074,39),pt(a-.055,39)],'a6613c')
            line(*pt(a-.05,39),*pt(a+.08,38),'e49b63',2)
            e(*pt(a,35),1,1,'e5b361')
            dot(*pt(a,35),'533234')
        for r,c in ((10,'4b3236'),(8,'ce8147'),(6,'7d3c31'),(4,'dc8f44'),(3,'512838')):e(x,y,r,r,c)
        dot(x-1,y-1,'fff3b8')
        for i in range(15):
            u=(i*23+frame*3)%12/12
            bx=x+13+int(u*15)+i%4
            by=y+35-int(30*u*(1.-u))+i%6
            line(bx,by,bx+2,by,'c5f7d7')
            line(x+i-14+int(u*18),y+38+i%5,x+i-12+int(u*18),y+38+i%5,'e2fce1')
    separate.save(DEST/'village_wheel.png')
    d=world

def bridge(x,y):
    w,h=99,36
    def sy(i):
        return y+int(12*(i/w)**2)-4
    for i in range(-w,w+1):
        yy=sy(i)
        xx=x+i
        if abs(i)<74:
            line(xx,yy+h,xx,yy+h+22,'203e46a6')
        line(xx,yy-h,xx,yy+h+10,'683738')
        line(xx,yy-h,xx,yy+h+7,'954b32')
        line(xx,yy-h,xx,yy+h+2,'512d32')
        c= '885032' if i%11==0 else 'f8d08c' if i%11==1 else C(['cb824a','d89a5d','dc985f','e6a965'])
        line(xx,yy-h,xx,yy+h,c)
        if i%11 not in [1,0]:
            for z in (1,2,3):
                j=RI(-h,h-17)
                line(xx,yy+j,xx,yy+j+RI(2,13),C(['a26444bb','f8c7759c']))
        if i%11==6:
            for j in (-h+5,h-6):rect(xx,yy+j,xx+1,yy+j+1,'885333')
    terrain.rectangle((x-w-1,y-31,x+w+1,y+22),255)
    for s in [-1,1]:
        for i in range(-96,97,12):
            xx,yy=x+i,sy(i)+h*s
            beam(xx,yy-16,xx,yy,5,True)
        for shift in (2,15):
            for offset,c,th in [(0,'632836',5),(-1,'c4452c',3),(-2,'f89049',1)]:
                path([(x+i,sy(i)+h*s-shift+offset) for i in range(-96,97)],c,th)
        for i in range(-96,97,24):
            xx,yy=x+i,sy(i)+h*s
            beam(xx,yy-24,xx,yy+1,8,True)
            rect(xx-4,yy-27,xx+3,yy-23,'793032')
            line(xx-4,yy-26,xx+3,yy-26,'efb24d',2)
            line(xx-4,yy-26,xx,yy-26,GLOW)
            e(xx,yy-29,3,3,'a86f38')
            e(xx-1,yy-30,2,2,GOLD)
    for i in (-96,96):post(x+i,y-32,61)
    # The deck joins both paths. Do not let foot positions clip rails.
    solid(x-91,y+37,x+91,y+43)
    terrain.rectangle((x-99,y-30,x+99,y+20),255)

def pot(x,y,kind='clay',leaves=True):
    colors= ('5a3938','a44b34','d58242','f3b769') if kind=='clay' else ('304454','4a797b','70bbaa','afdba2')
    shadow(x,y,11,3)
    e(x,y-8,10,9,colors[0])
    e(x-1,y-8,8,8,colors[1])
    e(x-3,y-9,5,6,colors[2])
    line(x-6,y-8,x+6,y-8,colors[3])
    e(x,y-15,9,4,colors[0])
    e(x-1,y-16,8,3,colors[3])
    e(x,y-16,6,2,'452f32')
    if leaves:
        for _ in range(14):
            u,v=x+RI(-14,14),y-RI(23,31)
            path([(x,y-16),((u+x)//2,v+1),(u,v+1)],C(['2b7153','338654','77a843']),3)
            line((u+x)//2,v,u,v,'a1c753')
        for _ in range(7):
            a,b=x+RI(-8,8),y-RI(23,34)
            e(a,b,2,2,C(['ef7854','ffb898','fff2a0']))
            dot(a,b,GOLD)
    block(x,y-5,10,6)

def chest(x,y,w=24,h=19):
    block(x,y-h//2,w//2,h//2)
    shadow(x,y,w//2+1,4)
    l=x-w//2
    rect(l-1,y-h-2,l+w,y,'593433')
    rect(l,y-h+6,l+w-1,y-2,'9c5434')
    rect(l,y-h-1,l+w-1,y-h+4,'cf8750')
    for i in range(1,w-3,6):
        line(l+i,y-h,l+i,y-h+4,'eda05d')
        line(l+i,y-h+7,l+i,y-2,'723b35')
    for i in (l+1,l+w-4):
        rect(i,y-h,i+1,y-2,'643438')
        dot(i,y-3,GOLD)
    line(l,y-h,l+w-1,y-h,'efb869')
    line(l+2,y-3,l+w-4,y-h+8,'aa6746',3)
    line(l+2,y-4,l+w-4,y-h+7,'d18347')

def medicine(x,y):
    solid(x-24,y-15,x+25,y+1)
    shadow(x,y,25,6)
    for z in [-19,19]:beam(x+z,y-18,x+z,y,5)
    for j in range(2):
        b=y-18+11*j
        rect(x-24,b-7,x+24,b+1,'563536')
        rect(x-22,b-6,x+22,b-1,'c57d42')
        line(x-24,b-6,x+24,b-6,'f6b163')
        line(x-24,b,x+24,b,'f9b368')
        for _ in range(45):
            a=x+RI(-20,20)
            line(a,b-RI(3,8),a+RI(-3,3),b-1,C(['6c883b','b8b243','89a146'] if j else ['de7731','f5bd43','fae574']))

def well(x,y):
    solid(x-24,y-20,x+24,y+5)
    shadow(x,y,23,6)
    for j in range(3):
        z=y-j*5-6
        e(x,z,23,12,'454750')
        e(x,z-1,22,11,'747979')
        for i in range(-2,2):
            a=i*10+4*(j%2)
            if abs(a)<=21:line(x+a,z+int(10*math.sqrt(1-(a/22)**2)),x+a,z+3,'414459')
        e(x,z-3,21,11,'b6bba0')
    e(x,y-19,16,7,'263843')
    e(x,y-18,12,4,'278591')
    for off in (-19,19):beam(x+off,y-55,x+off,y-14,6)
    beam(x-24,y-35,x+27,y-35,5)
    beam(x+27,y-34,x+27,y-27,4)
    rect(x-3,y-39,x+3,y-31,'dbaa61')
    line(x,y-35,x,y-18,'7e4937')
    roof(x,y-49,62,21,'gray',7)

def rice(x,y,w=372,h=178):
    solid(x-5,y-1,x+w+5,y+h)
    rect(x-9,y-6,x+w+9,y+h+4,'a87e42')
    for k in range(0,w-5,55):
        rect(x+k,y-4,x+k+47,y+h,'b89e48')
        rect(x+k+51,y,x+k+53,y+h,'816c42')
        for a in range(0,h-2,6):
            for b in range(0,50,3):
                u=x+k+b+RI(-1,2);v=y+a+RI(-2,3)
                shade=int(2*sin((k+b)*.04-a*.12))
                line(u,v,u+3,v-12,'a35b2f',2)
                line(u,v,u-2,v-8,'b3792e')
                line(u,v-4,u+5,v-13,C(['e7aa2f','e9b936','d69525']))
                line(u+3,v-11,u+7,v-8,'ffc53a')
                e(u+6,v-9,2,1,['edaa2d','fed844','ffec80'][1+shade])
                if R()<.6:dot(u+4,v-12,'ffef9b')
    fence(x-8,x+w+6,y+h+4)
    for _ in range(40):grass(RI(x,x+w),y+h+RI(0,9))
    # Straw scarecrow
    for a in [x+121,x+270]:
        b=y+51
        beam(a,b-47,a,b,5)
        beam(a-21,b-29,a+21,b-29,5)
        poly([(a-6,b-34),(a+6,b-34),(a+11,b-11),(a-13,b-11)],'407a7e')
        e(a,b-37,8,7,'e2a75c')
        line(a-7,b-30,a+13,b-27,'ca4224',3)
        for z in (-2,2):dot(a+z,b-36,DARK)
        poly([(a-15,b-39),(a,b-51),(a+15,b-39)],'9d5e36')
        poly([(a-12,b-40),(a-1,b-50),(a+12,b-40)],'ffe072')
        line(a-13,b-39,a+13,b-39,'a36b39',2)

def pavilion(x,y,w=139,pal='jade'):
    w=w//2
    solid(x-w-7,y-158,x+w+7,y)
    lattice_shade(x,y,w)
    shadow(x,y,w+12,8)
    rect(x-w-4,y-39,x+w+4,y,'753a33')
    for z in range(-38,-5,4):line(x-w-3,y+z,x+w+3,y+z,'c57846',3)
    for off in (-1,1):
        for a in [w-16,w//2]:pillar(x+a*off,y-34,52,9,True)
        pillar(x+off*(w-4),y-2,72,11,True)
    for j in range(-w+4,w,11):beam(x+j,y-38,x+j,y-52,5,True)
    for j in (-38,-52):beam(x-w+8,y+j,x+w-8,y+j,5,True)
    stairs(x,y,65)
    for z in (-1,1):
        p=x+z*(w-18)
        line(p,y-61,p,y-43,'492e31')
        lamp(p,y-38)
        path([(x+z*6,y-70),(p,y-54),(x+z*w,y-62)],'bd3f31',4)
        path([(x+z*6,y-69),(p,y-53),(x+z*w,y-61)],'ffd265')
    roof(x,y-68,w*2+52,43,pal,23,1)
    roof(x,y-104,int(w*1.65),26,pal,14,1)
    poly([(x-44,y-135),(x,y-158),(x+44,y-135)],ROOFS[pal][3])
    for j in range(-36,39,6):line(x,y-157,x+j,y-135,ROOFS[pal][5])
    for z in [-157,-165,-170]:e(x,y+z,4,4,GOLD)
    line(x,y-159,x,y-180,GOLD,2)
    plaque(x,y-58)


def patch(x,y,w=123,h=52):
    solid(x-4,y,x+w+4,y+h+1)
    rect(x-3,y-4,x+w+2,y+h+2,'6d5136')
    rect(x,y-3,x+w,y+h,'98613d')
    for j in range(y,y+h,13):
        for a in range(x+7,x+w-4,13):
            b=j+RI(-1,1)
            e(a,b,7,3,'713f2e')
            if RI(1,8)!=1:
                for n in [-3,0,3]:
                    e(a+n,b-3+int(abs(n)/2),3,4,'356349')
                    line(a+n-2,b-4,a+n+2,b-6,'92b84b',3)
                    dot(a+n+1,b-5,'b7d44d')
                if j>y+24:e(a,b,2,3,'f36d32')
    for u in (x-3,x+w+3):beam(u,y-2,u,y+h,4)

def copses(start,end,y,n,rr=(35,60),dy=8):
    for i in range(n):
        x=int(start+(end-start)*(i+.5)/n)+RI(-8,8)
        tree(x,y+RI(-dy,dy),RI(*rr),C(['teal','pine','pine','mint','sage','pine','gold']),RI(-7,7))

def arrow(x,y,way=1):
    shadow(x,y,13,3)
    solid(x-5,y-14,x+5,y+2)
    beam(x,y,x,y-37,6)
    rect(x-15,y-35,x+15,y-19,'4f3134')
    rect(x-14,y-34,x+14,y-21,'a6643b')
    rect(x-13,y-33,x+13,y-23,'ebb86b')
    line(x-14,y-34,x+13,y-34,'ffdf93')
    line(x-10,y-26,x+10,y-26,'774331',2)
    path([(x+4*way,y-31),(x+10*way,y-26),(x+4*way,y-22)],'623630',2)
    dot(x-13,y-23,'663932')
    dot(x+13,y-23,'663932')
    for k in [-5,8]:grass(x+k,y+1)

def lattice_shade(x,y,w):
    poly([(x-w-4,y-12),(x+w+10,y-10),(x+w+31,y+4),(x+w+17,y+10),(x-w+12,y+11)],'38253943')
    poly([(x-w-8,y-6),(x+w+3,y-4),(x+w+22,y+2),(x+w+7,y+6),(x-w+7,y+6)],'3a344d44')

def east_rail(x,y):
    for delta in (-1,1):
        path([(x+delta*52,y-91),(x+delta*59,y+8)],'41445b',10)
        path([(x+delta*51,y-91),(x+delta*58,y+7)],'9e9480',8)
        path([(x+delta*48,y-91),(x+delta*55,y+7)],'cab795',3)
        for offset in (33,69):
            a=x+delta*(52+offset//18)
            u=y-91+offset
            line(a-5,u,a+4,u,'585665')
            line(a-4,u+1,a+4,u+1,'d5ca9d')

def pennant(x,y,drift=1):
    # Brocaded silk trailing from the tower brackets.
    for j in range(17):
        dy=int(13*cos(j*.32))
        xx=x+int(cos(j*.32)*2)
        a=(xx+j,y)
        b=(xx+j,y+43+dy)
        if j in (0,16):tone='692b35'
        elif j in (1,3,13,15):tone='e8a34a'
        elif j<9:tone='bd3229'
        else:tone='9b252b'
        line(*a,*b,tone)
        dot(xx+j,y+39+dy,GOLD)
    u=x+6
    v=y+14
    path([(u,v-8),(u+5,v),(u,v+8),(u-5,v),(u,v-8)],GOLD)
    e(u,v,2,2,GLOW)

def fog_shadow(x,y,w,h):
    # Pixel-cut pools of cool light and fragmented leaf shadows.
    st=random.getstate()
    seed((x<<4)+y)
    for _ in range(10):
        a=x+RI(-w,w)
        b=y+RI(-h,h)
        t=RI(5,15)
        e(a,b,t,t//2,'1836520e')
        for _ in range(5):
            v=a+RI(-11,11)
            q=b+RI(-7,7)
            e(v,q,RI(2,8),RI(1,4),'29455c0f')
    random.setstate(st)

def trail_petals(x,y,pal='gold'):
    st=random.getstate()
    seed(x*y)
    for _ in range(36):
        a,b=x+RI(-28,64),y+RI(-20,13)
        t=TREES[pal][RI(4,6)]
        line(a-1,b+1,a+2,b+1,'8c52335c')
        line(a,b,a+2,b,t)
        if R()<.56:dot(a+1,b-1,TREES[pal][7])
    random.setstate(st)

def village_lanes():
    # All widths are in foot-mask pixels. A loop skirts the vegetable beds.
    # A second branch returns to the old ferry through the maple grove.
    lanes=[([(279,421),(253,476),(245,516),(229,541),(206,575),(212,616),
             (236,646),(269,671),(330,673),(395,670),(416,677),(475,674),
             (508,655),(530,624)],23),
           ([(427,675),(425,623),(429,572),(445,548),(492,548),(523,562),(548,565)],21)]
    # Clear pockets previously isolated under the southwestern cottage and
    # trees. The loop opens a route around them, never through them.
    terrain.rectangle((0,472,501,H-1),0)
    for route,width in lanes:
        terrain.line(route,fill=255,width=width,joint='curve')
    terrain.rectangle((534,615,587,635),255)
    for route,width in lanes+[
        ([(516,418),(549,444),(572,485),(573,518),(547,563),(527,620)],16),
        ([(681,286),(691,256),(672,198),(678,135)],16)]:
        path(route,'5e783e',width+11)
        path(route,'a2a64c',width+7)
        path(route,'bca961',width+3)
        path(route,'ceaf70',width)
        for (x,y),(u,v) in zip(route,route[1:]):
            t=math.hypot(u-x,v-y)
            for i in range(0,int(t),3):
                X,Y=int(x+(u-x)*i/t),int(y+(v-y)*i/t)
                a=RI(-width//2,width//2)
                s=X+int((v-y)*a/t)
                k=Y-int((u-x)*a/t)
                line(s,k,s+RI(1,3),k,C(['f7d58a','ddc680','b89f68','b4a05d']))
                if i%15==0:stepping(X-6,Y-3,13,7,1)
                if i%9==0:
                    a=(width//2+4)*C([-1,1])
                    grass(X+int((v-y)*a/t),Y-int((u-x)*a/t))
    for x,y,w,n in [(268,278,58,10),(952,290,64,9),(1119,285,26,9)]:
        for i in range(n):
            Y=y+i*7
            r=w//2+i//4
            rect(x-r,Y,x+r,Y+6,'6f685a')
            rect(x-r,Y,x+r,Y+4,C(['c7b695','c8b289','c7c2a4','d9bc92']))
            line(x-r,Y+4,x+r,Y+4,'f1dda2')
            k=x+RI(-8,8)
            line(k,Y,k,Y+5,'918576')
            for s in (-1,1):
                a=x+s*(r+2)
                rect(a-3,Y-1,a+3,Y+6,'5d655d')
                rect(a-2,Y-1,a+2,Y+3,'b5ad84')
                if RI(0,1):grass(a+5*s,Y+3)
    # Shrine, prayer ribbons and a stepping-stone path through the bamboo.
    stairs(677,122,34,3)
    rect(658,91,696,121,'503338')
    for x in (660,694):beam(x,88,x,122,6,True)
    for r,c in ((11,WARM),(10,GOLD),(8,'216368'),(6,'66e0c7'),(2,'fff4a4')):
        e(677,109,r,r,c)
    roof(677,87,64,16,'jade',7,1)
    for x in (655,699):lamp(x,103,.49)
    for i in range(12):
        x=702+i*6
        y=int(198+14*sin(i*pi/11))
        if i:
            line(X,Y,x,y,'8b6441')
            line(x,y,x-2,y+RI(6,13),C(['ec442b','ffa32b','ffea7a']),2)
        X,Y=x,y
    # Landing piers, rope, hull and curved reed canopy.
    for x in range(541,597,5):
        y=RI(606,608)
        rect(x,y,x+4,y+33,'653731')
        rect(x,y,x+3,y+31,C(['b17749','ba6f3c','a46840']))
        line(x,y,x,y+31,'da9955')
    for y in (606,641):
        for x in (544,568,594):
            beam(x,y-9,x,y+2,5)
            e(x,y-9,3,2,'e49247')
    beam(544,560,544,604,6)
    beam(541,565,560,565,4)
    lamp(556,575,.7)
    e(618,614,17,49,'184f55')
    for i in range(85):
        w=int(4+13*(1-abs(i-42)**3/42**3))
        y=568+i
        line(616-w,y,616+w,y,'512d33')
        line(617-w,y,615+w,y,'d3934f')
        line(619-w,y,613+w,y,'7c4833' if i%6 else 'ca763c')
    for i in range(46):
        for j in range(-17,18):
            y=583+i-int(16*math.sqrt(1-(j/17)**2))
            dot(616+j,y,'613534' if i%6==0 else 'dda05a' if j%4==0 else 'a46336')
    lamp(635,604,.54)
    beam(621,635,652,621,4)
    # A shallow irrigation race and low plank crossing.
    rect(711,489,837,517,'756543')
    rect(711,493,837,513,'52aba1')
    for i in range(130):
        x,y=RI(711,831),RI(495,511)
        line(x,y,x+RI(1,6),y,C(['419296','7fdbb9','f8f7ad']))
    for y in range(484,521,4):
        beam(747,y,789,y,5)
        line(747,y-1,789,y-1,'d49a4a')
    for x in (748,789):
        for y in (484,501,521):beam(x,y-14,x,y,5)
        beam(x,474,x,509,4)
    for x in (1004,1051):
        rect(x,442,x+21,474,'7b4f34')
        for i in range(4):
            for a in range(3):
                u,v=x+a*8+2,446+i*8
                grass(u,v)
                e(u,v-4,2,2,C(['a975bf','f49994','f5e6ad']))
                dot(u,v-5,'ffe9a9')

def village():
    begin(False)
    road([(48,371),(123,377),(278,375),(419,387),(595,375),(719,373),(814,383),(965,367),(1118,381),(1300,375)],101)
    road([(265,160),(265,328),(313,380)],88)
    road([(104,330),(170,330),(216,282),(311,282),(398,317),(442,336),(485,384)],61)
    road([(108,306),(123,350),(150,427),(232,517),(273,540)],70)
    road([(806,364),(783,416),(764,471),(783,535),(790,668)],54)
    road([(935,215),(951,318),(920,373)],82)
    for _ in range(56):
        a=RI(69,1223);b=RI(359,404)
        if not 480<a<750:stepping(a,b,RI(11,26),RI(5,12))
    for x,y,w,h in [(149,275,62,27),(393,273,56,21),(476,328,21,14),(740,304,28,11),(1041,310,72,27),(1203,282,37,13),(124,431,71,21),(432,422,42,17),(802,431,65,16)]:
        fog_shadow(x,y,w,h)
    for x,y,pal in [(145,284,'pink'),(438,310,'gold'),(834,308,'pink'),(788,467,'gold'),(1137,406,'gold')]:
        trail_petals(x,y,pal)
    for i in range(7):
        stepping(252+RI(-8,3),242+i*15,RI(18,28),11,1)
        stepping(280+RI(-8,3),249+i*15,RI(18,25),11,1)
    for i in range(5):
        stepping(934+RI(-3,8),276+i*18,27,12,1)
        stepping(969+RI(-8,0),290+i*18,23,10,1)
    for _ in range(37):
        x=RI(23,1252);v=RI(0,1)
        if 474<x<740:continue
        wildflowers(x,RI(423,440) if v else RI(307,329))
    creek()
    for x1,x2,num in [(0,516,11),(750,1290,12)]:
        copses(x1,x2,64,num,(41,72))
        copses(x1,x2,106,num-2,(41,66))
    for j in [-10,38,113]:
        bamboo(j,235,175)
        bamboo(j,185,141)
    bamboo(500,195,142,33)
    bamboo(752,211,223,35)
    bamboo(1089,162,137,28)
    for x,y,r,k in [(46,207,76,'teal'),(124,205,54,'mint'),(422,159,61,'teal'),(1144,192,71,'teal'),(1234,207,69,'mint')]:
        tree(x,y,r,k)
    fence(88,176,241)
    fence(361,495,236)
    house(268,224,184,'gray')
    for x,y in [(158,229),(216,224),(321,223),(336,232),(222,232)]:
        pot(x,y)
    medicine(374,242)
    medicine(369,269)
    tree(108,284,72,'pink')
    bush(135,283,28)
    bush(76,286,22,'sage')
    bamboo(2,341,157,25)
    bush(33,313,27)
    for x,y,w,h in [(42,329,24,24),(61,307,16,16),(121,320,12,13),(722,280,25,30),(750,271,24,17),(721,305,18,17)]:
        rock(x,y,w,h)
    for x in (167,199,338):
        wildflowers(x,250,11,6)
    for u,b in [(41,477),(459,235),(729,248),(818,315),(1161,268)]:
        bush(u,b,21,'mint')
    tree(438,266,50,'gold')
    well(425,328)
    pot(455,328,'blue',False)
    for x,y in [(469,264),(527,319),(470,183)]:
        bush(x,y,18)
    watermill(551,263)
    house(1180,254,141,'blue',False)
    pot(1130,264)
    pot(1234,261)
    chest(1211,278)
    fence(991,1100,284)
    post(1183,328,65)
    pavilion(953,263,141)
    for z in (858,1029):
        rock(z,261,22,21)
        bush(z,269,20)
    tree(805,240,56,'pink')
    tree(1069,265,50,'pine')
    fence(728,861,301)
    for x,y in [(760,317),(854,308),(1048,315),(1230,299)]:
        wildflowers(x,y)
    # Reed beds, golden paddy, vegetable garden.
    rice(838,496,372,149)
    for x in (921,1154):chest(x,472,29,22)
    for x in (942,985,1091):bush(x,468,17)
    pot(1188,465,'blue',False)
    for z in range(5):bush(1254+RI(-12,9),479+42*z,29)
    tree(1271,568,52,'teal')
    patch(274,512,122,64)
    patch(282,602,129,55)
    fence(219,254,497)
    fence(265,410,497)
    house(112,558,148,'blue',False)
    tree(9,534,56,'gold')
    def replant(fn,old,new):
        # Keep the canopy seed stream and original collision outside the
        # orchard. Redraw the relocated trees without perturbing that stream.
        global d,terrain
        pen,mask=d,terrain
        d=ImageDraw.Draw(Image.new('RGB',(W,H)),'RGBA')
        fn(*old)
        restore=random.getstate()
        d,terrain=pen,ImageDraw.Draw(walk.copy())
        fn(*new)
        terrain=mask
        random.setstate(restore)
    replant(tree,(235,590,48,'pine'),(266,605,32,'pine'))
    for x,y in [(36,568),(53,572),(177,561),(215,592)]:
        pot(x,y)
    for x,y in [(438,557),(411,479),(497,529),(486,459)]:
        bush(x,y,18)
    replant(tree,(492,608,60,'gold'),(475,530,40,'gold'))
    post(201,320,49,.71)
    for i in range(13):
        x=RI(728,769)
        y=RI(487,675)
        wildflowers(x,y,9,5)
    for a,b in [(40,428),(78,406),(441,679),(1174,695),(826,641)]:
        bamboo(a,b,91,19)
    replant(copses,(-8,482,723,10,(38,53),12),(-8,482,817,10,(37,48),7))
    copses(725,1334,740,12,(39,51),7)
    bridge(615,375)
    arrow(1153,332)
    for k in range(10):
        y=29+62*k
        mid=615+sin((y-375)*.012)*32
        if not 208<y<431:
            for s in (-1,1):
                x=int(mid+(RI(80,92)*s))
                if k%2 or s==1:wildflowers(x,y,7,6)
                else:bush(x,y,12,'sage')
    for k in range(6):bush(707+RI(-4,5),72+24*k,RI(11,21),'pine')
    for u,b in [(339,128),(449,183),(741,188),(861,159),(1183,144),(370,486),(231,652),(1132,502)]:
        fog_shadow(u,b,27,19)
    for x,y in [(89,308),(127,300),(475,414),(793,254),(784,264),(995,323)]:
        trail_petals(x,y,'pink' if x not in (475,) else 'gold')
    terrain.rectangle((1195,346,W-8,398),255)
    village_lanes()
    finish('village',[(268,244),(245,261),(304,258),(268,280),(615,375),(955,293),(1248,375),
                      (391,352),(508,404),(802,460),(977,304),(916,321),(1190,375),(268,282),
                      (672,162),(530,624),(1037,425),(252,475),(232,539),(212,614),(328,673),
                      (429,572),(492,548),(475,674),(791,539),(155,385),(1155,285)])

def finish(name,check):
    # Replicate the game's six-pixel grid. Prune isolated specks and
    # alleys narrower than the protagonist's stance. A click in these
    # regions would have no route from the main street.
    from collections import deque
    cells=np.asarray(walk)>0
    def grid(start):
        x=(start[0]+3)//6*6
        y=(start[1]+3)//6*6
        reached=set([(x,y)])
        queue=deque(reached)
        while queue:
            x,y=queue.popleft()
            for a,b in [(x-6,y),(x+6,y),(x,y+6),(x,y-6)]:
                if (a,b) in reached or not (0<=a<W and 0<=b<H) or not cells[b,a]:continue
                if any(not cells[y+(b-y)*k//6,x+(a-x)*k//6] for k in range(1,6)):continue
                reached.add((a,b))
                queue.append((a,b))
        return reached
    reachable=np.zeros_like(cells)
    for x,y in grid(check[0]):
        reachable[y-5:y+6,x-5:x+6]=True
    cells&=reachable
    def spread(a,k):
        # Dilate or erode with an 11 by 11 square.
        x=k.reduce([np.roll(a,i,axis=1) for i in range(-5,6)])
        return k.reduce([np.roll(x,i,axis=0) for i in range(-5,6)])
    cells&=spread(spread(cells,np.minimum),np.maximum)
    main=grid(check[0])
    reachable[:]=False
    for x,y in main:
        reachable[y-5:y+6,x-5:x+6]=True
    cells&=reachable
    fail=[p for p in check if not cells[p[1],p[0]] or min((p[0]-x)**2+(p[1]-y)**2 for x,y in main)>36]
    print(name,len(main),'grid points, blocked:',fail)
    assert not fail
    im.save(DEST/(name+'.png'))
    Image.fromarray(np.uint8(cells)*255).save(DEST/(name+'_walk.png'))

def paving(x,y,w,h,grey=0):
    sets=[
        ['837e72','a19786','c6b795','d7c6a4','e8dab4','e8d8aa','decea5','e8d4ab','e2c9a6'],
        ['6e7979','92968c','a9aa96','c5be9f','dfd8b0','d2caa8','c5c0a7','ccc6a9','d2c7ad'],
        ['515e6a','696f78','8a958f','99a69d','bfc3a5','aaaFA0','9fa59a','B0B2A1','B1B4A0'],
    ]
    c=sets[grey]
    rect(x,y,x+w,y+h,c[1])
    bh=13 if not grey else 16
    for j,b in enumerate(range(y,y+h,bh)):
        a=x
        while a<x+w:
            l=RI(29,39) if (a>x or not j%2) else RI(14,23)
            if a+l>x+w-11:l=x+w-a
            v=b+bh-1 if b+bh<y+h else y+h
            u=a+l-1
            color=C(c[5:])
            rect(a,b,u,v,c[2])
            rect(a+1,b+1,u,v-1,color)
            line(a+1,b+1,u-2,b+1,c[4])
            line(a+1,b+1,a+1,v-2,c[3])
            line(a+1,v-1,u-2,v-1,c[3])
            rect(a+1,b+1,a+2,b+2,c[3])
            for n in range(RI(1,3)):
                q,t=RI(a+4,max(a+4,u-8)),RI(b+2,max(b+2,v-3))
                line(q,t,min(q+RI(1,6),u-3),t,c[C([2,3,4])]+'a0')
            if R()<.062:
                path([(a+3,b+1),(a+2,b+4),(a+7,b+6),(a+6,b+8)],c[2])
            if R()<.081:
                line(a+3,v-1,a+RI(4,8),v-1,'b3ac76')
            a+=l

def border(x,y,w,h,grout='857f69',trim='e7d495'):
    for i,c in [(0,grout),(1,trim),(3,grout),(6,grout),(8,trim),(9,grout)]:
        d.rectangle((x+i,y+i,x+w-i,y+h-i),None,col(c))
    for m in (-1,1):
        for n in (-1,1):
            a=x+10 if m>0 else x+w-10
            b=y+10 if n>0 else y+h-10
            for k,c in ((0,grout),(1,trim)):
                path([(a+k*m,b),(a+16*m,b),(a+16*m,b+16*n),(a+5*m,b+16*n),(a+5*m,b+6*n),(a+10*m,b+6*n),(a+10*m,b+10*n)],c)

def parapet(x1,x2,y):
    solid(x1,y-8,x2,y+1)
    rect(x1,y-8,x2,y,'535566')
    rect(x1,y-8,x2-2,y-3,'9e9686')
    for j in range(x1,x2-4,11):
        rect(j,y-21,j+7,y-6,'54586a')
        rect(j+1,y-19,j+5,y-7,'ada893')
        line(j+3,y-15,j+3,y-10,'7f8377')
    rect(x1-3,y-27,x2+2,y-19,'535366')
    rect(x1-3,y-26,x2+1,y-21,'c6b595')
    line(x1-3,y-26,x2+1,y-26,'eee0b2')
    line(x1-3,y-22,x2+1,y-22,'a0907c')
    for i in [*range(x1,x2,32),x2]:
        base(i,y+2,6)
        rect(i-4,y-31,i+4,y-6,'555c67')
        rect(i-3,y-30,i+3,y-6,'8c9089')
        rect(i-3,y-29,i,y-8,'b8b699')
        rect(i-6,y-33,i+6,y-30,'64616a')
        rect(i-5,y-33,i+4,y-32,'e1cba4')
        e(i,y-37,4,5,'67716d')
        e(i-1,y-38,3,4,'b5af91')
        dot(i-2,y-40,'f2ddb3')

def crenels(x,y,w,h):
    solid(x,y-h,x+w,y)
    shadow(x+w//2,y,w//2,5)
    rect(x,y-h,x+w,y,'48575b')
    for j in range(h//9):
        l=x
        while l<x+w-3:
            u=min(l+RI(14,24),x+w)
            b=y-9*j
            rect(l+1,b-8,u-1,b-1,C(['697980','7b8281','928d7e']))
            line(l+1,b-8,u-2,b-8,'a5a389')
            l=u
    rect(x,y-h-6,x+w,y-h,'444657')
    line(x,y-h-5,x+w,y-h-5,'bebb9a',3)
    parapet(x,x+w,y-h-6)

def north_gate(x,y):
    # A walkable road nestled between the gatehouses.
    for n in range(11):
        j=y-47+n*7
        r=51+int(n*.7)
        rect(x-r,j,x+r,j+6,'827466')
        rect(x-r,j,x+r,j+4,'afa890')
        line(x-r,j+1,x+r,j+1,'cfbe9f',2)
        line(x-r,j+4,x+r,j+4,'edd6ae')
        for z in range(3):
            a=x+RI(-32,31)
            line(a,j,a,j+4,'716c63' if n%5==0 else 'a29479')
    for k in [-1,1]:
        a=x+k*132
        crenels(a-66,y+25,132,61)
        rect(a-51,y-106,a+51,y-40,'612333')
        for off in (-44,0,44):
            pillar(a+off,y-38,61,9,True)
        for off in (-41,5):lattice(a+off,y-83,35,31,True)
        roof(a,y-95,146,36,'jade',14,1)
        roof(a,y-131,115,34,'jade',16,1)
        p=x+k*74
        pillar(p,y+28,113,14,True)
        line(p-k*8,y-65,p-k*8,y-32,'5d3430',2)
        for j in range(3):lamp(p-k*8,y-51+18*j,.79,j==2)
        stone_lamp(p,y+45,False)

def garland(x1,y1,x2,y2,qty=5,deep=11):
    def co(t):
        return (int(x1+(x2-x1)*t),int(y1+(y2-y1)*t+deep*sin(pi*t)))
    path([co(n/32) for n in range(33)],'7a392d',2)
    path([(a,b-1) for a,b in [co(n/32) for n in range(33)]],'dda553')
    for n in range(1,qty+1):
        x,y=co(n/(qty+1))
        line(x,y,x,y+5,'523238')
        lamp(x,y+10,.71)

def stone_lamp(x,y,glow=True):
    solid(x-9,y-10,x+9,y+3)
    shadow(x+1,y,12,4)
    base(x,y,10)
    rect(x-6,y-32,x+6,y-8,'484456')
    rect(x-4,y-31,x+4,y-9,'928e7b')
    rect(x-4,y-31,x-2,y-9,'d1bd93')
    line(x,y-25,x,y-14,'766757')
    rect(x-11,y-32,x+11,y-28,'4b4856')
    rect(x-10,y-31,x+9,y-30,'a8a695')
    rect(x-7,y-49,x+7,y-33,'61404a')
    rect(x-5,y-48,x+5,y-34,'f6a137' if glow else '998876')
    if glow:
        e(x,y-40,17,15,'ffb43523')
        e(x,y-40,11,11,'ffc04e2a')
        e(x,y-40,4,6,'fff4a4')
    for side in (-1,1):line(x+side*3,y-47,x+side*3,y-33,'9c5034')
    poly([(x-13,y-48),(x,y-59),(x+13,y-48)],'535667')
    path([(x-11,y-49),(x,y-58),(x+8,y-51)],'8b8e83',2)
    line(x-14,y-49,x+13,y-49,'42374b',3)
    line(x-14,y-50,x+10,y-50,'d0b894')
    e(x,y-60,4,3,'8b754e')
    e(x-1,y-61,2,2,GOLD)

def altar(x,y):
    # The player stands in front of the step. The gem centre is (x, y).
    shadow(x,y+12,63,15)
    solid(x-47,y-3,x+47,y+21)
    for r,h,a,b in [(60,16,'52545c','8a918c'),(54,13,'52635e','c4ac73'),(47,10,'947043','426b67'),(41,7,'283f4d','37736d')]:
        e(x,y+h,r,r*.26,a)
        e(x,y+h-3,r,r*.26,b)
    for r,c in ((33,'d0b364'),(30,'825633'),(24,'75ccad'),(21,'f6c767')):
        d.ellipse((x-r,y+6-r*.24,x+r,y+6+r*.24),None,col(c))
    for n in range(12):
        a=n*pi/6
        u,v=x+cos(a)*40,y+5+sin(a)*10
        e(u,v,2,1,'f3c85e')
    for s in (-1,1):
        u=x+s*28
        base(u,y+6,9)
        rect(u-4,y-14,u+4,y,'254855')
        line(u-2,y-13,u-2,y-3,'63b59f',3)
        rect(u-6,y-17,u+6,y-13,'965236')
        line(u-6,y-17,u+5,y-17,'f3c75c',2)
        e(u,y-21,5,5,'679e7e')
        e(u-1,y-22,3,4,'93f5c3')
        e(u-2,y-23,1,2,'fff8b3')
    # Rigid bronze ring and balance needle.
    for r,c,w in [(29,'422a3a',3),(27,'af5c32',4),(26,'f7cb74',2),(24,'f1ae49',1),(22,'41465a',2)]:
        d.arc((x-r,y-r-13,x+r,y+r-13),178,363,col(c),w)
    for n in range(11):
        a=pi+n*pi/10
        u,v=x+cos(a)*25,y-13+sin(a)*25
        line(u,v,u+cos(a)*4,v+sin(a)*4,'ffc357',2)
    e(x,y-41,5,5,'855331')
    e(x,y-42,3,4,'ffe689')
    e(x,y-42,2,2,'297b71')
    e(x,y-4,20,18,'62ffd82c')
    e(x,y-4,13,14,'62ffd848')
    poly([(x,y-24),(x+12,y-10),(x,y+9),(x-12,y-10)],'183748')
    poly([(x,y-21),(x+10,y-10),(x,y+6),(x-10,y-10)],'2cc6a0')
    poly([(x,y-21),(x,y-7),(x-10,y-10)],'c6ffbc')
    poly([(x,y-7),(x+10,y-10),(x,y+6)],'257b78')
    path([(x,y-21),(x-4,y-10),(x,y+5)],'c2fff1')
    line(x-5,y-15,x-5,y-8,'fffacc')
    line(x-8,y-12,x-2,y-12,'fffacc')

def tower(x,y):
    # Diaper-patterned doors, painted corbels, three green glazed roofs.
    r=114
    solid(x-r,y-275,x+r,y+2)
    lattice_shade(x,y,r+12)
    shadow(x+14,y,r+14,14)
    rect(x-65,y-214,x+65,y-18,'5d2e39')
    for z,u,h in [(y-157,64,66),(y-95,83,62),(y-14,109,74)]:
        rect(x-u,z-h,x+u,z,'b3472e')
        rect(x-u,z-h,x+u,z-h+29,'7b282f')
        for i in range(x-u+5,x+u-24,32):
            lattice(i,z-h+19,24,h-35,True)
        for i in (x-u,x-u//2,x,x+u//2,x+u):
            pillar(i,z,h-2,9,True)
        if z==y-14:
            rect(x-38,z-h,x+38,z,'4b2631')
            screen(x,z-1,56,53,False)
            for side in (-1,1):
                pillar(x+side*35,z+5,h+1,12,True)
                lamp(x+side*53,z-38,1.29)
                lamp(x+side*94,z-38,.93)
            plaque(x,z-59)
        else:
            for off in range(-u,u,10):beam(x+off,z-2,x+off,z-18,5,True)
            for top in (1,17):beam(x-u,z-top,x+u,z-top,5,True)
            for k in (-1,1):lamp(x+k*(u-10),z-36,.75)
        roof(x,z-h+2,2*u+72,40,'jade',19,1)
    # Tile crowns overlap the footings and upper balcony.
    poly([(x-52,y-251),(x,y-278),(x+52,y-251)],ROOFS['jade'][3])
    for a in range(-48,51,6):line(x,y-278,x+a,y-252,'568d78',2)
    roof(x,y-219,193,32,'jade',17,1)
    line(x,y-282,x,y-251,GOLD,4)
    e(x,y-266,6,6,'f2bd4d')
    e(x-1,y-268,3,3,'ffeda0')
    stairs(x,y-13,90,4)
    for side in [-1,1]:
        parapet(x-130 if side<0 else x+66,x-66 if side<0 else x+130,y+3)
        stone_lamp(x+side*119,y+6)

def parasol(x,y,c='red'):
    pal=['74283a','bc3436','db4b32','fe6d43','ffa85f'] if c=='red' else ['15434d','156a68','2b8c78','54ad77','95ce86']
    shadow(x+10,y,32,9)
    solid(x-17,y-40,x+14,y)
    beam(x,y-66,x,y,5)
    base(x,y,7)
    u,v=x,y-54
    for j in range(16):
        a,b=j*pi/8,(j+1)*pi/8
        p=(u+36*cos(a),v+18*sin(a))
        z=(u+36*cos(b),v+18*sin(b))
        poly([(u,v-8),p,z],pal[RI(1,3)])
        line(u,v-8,*p,'f7ab5b')
        line(*p,*z,pal[0],3)
        line(p[0],p[1]-2,z[0],z[1]-2,pal[-1])
    e(u,v-9,5,3,'7e412d')
    e(u-1,v-10,3,2,'f9bf5e')

def stall(x,y,k=0):
    solid(x-47,y-57,x+46,y+2)
    lattice_shade(x,y,44)
    shadow(x+4,y,52,8)
    for u in (-44,44):
        path([(x+u,y-61),(x+u+8,y-46),(x+u,y-16)],'5e362f',3)
    # Trestles and counter
    for s in (-39,39):beam(x+s,y-61,x+s,y,6)
    rect(x-43,y-23,x+43,y-2,'55303a')
    for z in range(-39,42,8):beam(x+z,y-17,x+z,y-6,7)
    for z in [-20,-4]:beam(x-45,y+z,x+45,y+z,5)
    rect(x-45,y-29,x+45,y-18,'b9783f')
    line(x-44,y-19,x+45,y-19,'fbc778',2)
    for j in range(4):
        a=x-31+j*21
        if k in [0,2]:
            e(a,y-23,10,5,'684031')
            e(a,y-25,10,4,'d68742')
            p=[['c63c31','f76949','ff9e56'],['367b49','75ba40','d4e554'],['a65826','f98434','ffca4f'],['733955','944869','dc7aa0']][(k+j)%4]
            for n in range(9):
                z=a-6+6*(n%3)+RI(-1,1)
                b=y-34+(n//3)*4
                e(z,b,3,3,p[0])
                e(z-1,b-1,2,2,p[1])
                dot(z-1,b-2,p[2])
        elif k==1:
            pot(a,y-23,'clay' if j%2 else 'blue',False)
        else:
            g=C([('972f3c','f15f41'),('146466','69b993'),('aa6a38','ffb850')])
            for n in range(3):
                yy=y-26-n*6
                rect(a-8,yy,a+8,yy+5,g[0])
                rect(a-7,yy,a+7,yy+3,g[1])
                line(a+3,yy,a+3,yy+5,'ffd983',2)
                line(a-5,yy,a-5,yy+4,'ffe4ba')
    # Hand-stretched striped cover
    c=[('a32731','de4131','f6753b'),('166060','29877c','5ab78a'),('bb5227','df7931','ffc051'),('903444','c44658','ed7f7d')][k]
    for j in range(9):
        a=x-45+j*10
        hue=c if j%2==0 else ('b87951','ecbe80','f8da94')
        rect(a,y-69,a+10,y-47,hue[1])
        rect(a,y-67,a+6,y-51,hue[2])
        e(a+5,y-48,5,5,hue[0])
        e(a+5,y-50,5,4,hue[1])
        line(a,y-68,a,y-49,hue[0])
    beam(x-46,y-70,x+46,y-70,4)
    lamp(x-42,y-37,.56)


def shape_flag(x,y,h=85,tint='red'):
    pal=('852d3d','b63228','e1502e','ff8a4b') if tint=='red' else ('1d4350','236467','368374','5cac77')
    solid(x-5,y-38,x+6,y+1)
    beam(x,y,x,y-h,5)
    beam(x-6,y-h+5,x+19,y-h+5,5)
    base(x,y,7)
    e(x,y-h-2,3,5,GOLD)
    poly([(x+2,y-h+7),(x+18,y-h+7),(x+16,y-h+42),(x+9,y-h+56),(x+3,y-h+39)],pal[0])
    poly([(x+3,y-h+7),(x+16,y-h+7),(x+14,y-h+42),(x+9,y-h+54),(x+4,y-h+36)],pal[1])
    path([(x+4,y-h+7),(x+6,y-h+44),(x+9,y-h+51),(x+13,y-h+43),(x+15,y-h+7)],'ebad4f')
    line(x+8,y-h+8,x+9,y-h+45,pal[2],2)
    path([(x+9,y-h+15),(x+14,y-h+24),(x+9,y-h+32),(x+5,y-h+24),(x+9,y-h+15)],GOLD)
    line(x+9,y-h+21,x+9,y-h+27,'ffe082',2)

def pool(x,y,r):
    block(x,y,r+9,r*.51)
    for w,z,c in [(r+6,6,'635752'),(r+6,3,'929786'),(r+6,0,'d1bb95'),(r+2,0,'e2d2a2'),(r,0,'587271'),(r-2,1,'378389'),(r-6,1,'44a9a4')]:
        e(x,y+z,w,w*.42,c)
    for i in range(24):
        a=i*pi/12
        line(x+cos(a)*r,y+sin(a)*r*.42,x+cos(a)*(r+5),y+sin(a)*(r+5)*.42,'958877')
    for _ in range(126):
        a=R()*pi*2
        u=R()*(r-9)
        t,v=x+u*cos(a),y+u*.4*sin(a)
        line(t-2,v,t+RI(0,4),v,C(['4db6ae','7bd3be','addeba','328c97']))
    for n in range(3):lily(x+RI(-r+24,r-24),y+RI(-9,11),True)

def town():
    begin(True)
    # Warm travertine avenues and a cooler court.
    paving(-5,231,1291,310)
    paving(338,138,434,423,1)
    paving(-35,362,1351,104)
    paving(862,-4,133,389,1)
    # Sandstone trim runs the length of the market, turning north at the gate.
    for v in (351,361,458,466):
        for a,u in [(-4,340),(785,862 if v<365 else 1292),(996,1305)]:
            line(a,v,u,v,'918273',2)
            line(a,v+1,u,v+1,'f5d89f')
            for xx in range(a,u,32):
                rect(xx,v-2,xx+1,v+2,'b8a37f')
    for x in (862,994):
        line(x,149,x,363,'948371',3)
        line(x+1,149,x+1,362,'f6dd9f')
    paving(334,251,461,279,1)
    border(339,252,449,271)
    border(380,276,376,236,'908975','e5ce96')
    for r,q in [(143,'a49d84'),(141,'e6d59f'),(133,'938a71'),(132,'e2cd99'),(116,'a5a58e'),(114,'ead7a0'),(100,'b1ac93')]:
        d.ellipse((568-r,395-r*.64,568+r,395+r*.64),None,col(q),1)
    for n in range(16):
        a=n*pi/8
        x=568+int(136*cos(a))
        y=395+int(87*sin(a))
        e(x,y,6,4,'9b805a')
        e(x,y,5,3,'d9b96b')
        e(x,y,3,2,'b1945c')
        dot(x,y,'efdab7')
        line(x-3,y-2,x,y-3,'fbeba8')
    for s in [-1,1]:
        for n in range(5):
            x=568+s*(60+n*10)
            v=395
            path([(x,v-3),(x+s*5,v),(x,v+3)],'a09e83',2)
    # Base rosette in the paving is deliberately quiet under moving actors.
    e(568,395,37,21,'8678531f')
    for n in range(8):
        a=n*pi/4
        u,v=cos(a),sin(a)*.63
        p=(568+u*32,395+v*32)
        q=(568+u*12+v*12,395+v*12-u*5)
        b=(568+u*12-v*12,395+v*12+u*5)
        path([(568,395),q,p,b,(568,395)],'a69470')
    e(568,395,6,4,'ebce80')
    e(568,395,4,2,'a48e59')
    for u,v,n in [(0,472,11),(664,819,3),(1014,1300,8)]:
        copses(u,v,52,n,(45,62))
        copses(u,v,117,n,(43,63))
    for x in [11,263,335,763,1073,1243]:
        bamboo(x,165,145,28)
    for x in [201,372,752,1080]:
        tree(x,154,65,C(['pink','gold','teal']))
    crenels(0,174,446,57)
    crenels(708,174,153,57)
    crenels(1003,172,290,54)
    north_gate(928,132)
    east_rail(928,150)
    tower(568,283)
    for off in (-110,97):pennant(568+off,201)
    for s in [-1,1]:
        a=568+s*164
        tree(a,269,50,'pink' if s<0 else 'gold')
        bush(a-7,272,23,'sage')
        bush(a+17,265,15,'mint')
        parapet(a-32,a+30,300)
        stone_lamp(568+s*156,310)
        shape_flag(568+s*125,332,94)
    for x,y,w,k in [(110,235,163,'blue'),(283,250,122,'rust'),(1101,251,145,'blue'),(1248,239,110,'gray')]:
        house(x,y,w,k,False,True)
    tree(16,309,57,'gold')
    tree(1010,246,43,'red')
    tree(1271,285,41,'mint')
    for a in (104,205,290,1060,1152):pot(a,269,'blue')
    for a in (58,214,263,329,1213):chest(a,261)
    for a in [267,1258]:post(a,345,68)
    for x,y,k in [(128,313,0),(290,315,1),(1089,316,3),(1200,319,2)]:
        stall(x,y,k)
    garland(56,196,203,198,5,14)
    garland(208,207,332,214,4,10)
    garland(1030,201,1175,205,6,12)
    garland(1154,222,1266,213,4,8)
    garland(356,212,436,216,3,11)
    garland(698,191,790,218,4,11)
    for x,y in [(34,323),(200,317),(337,338),(1020,302),(1268,307)]:
        pot(x,y)
        chest(x+17,y+4,18,17)
    shape_flag(57,328,103,'teal')
    shape_flag(984,301,90,'red')
    shape_flag(855,298,80,'teal')
    post(805,330,68)
    for u,b in [(425,307),(724,296),(1094,316),(317,321),(79,326),(997,282),(867,148)]:
        fog_shadow(u,b,33,14)
    trail_petals(327,353,'pink')
    trail_petals(897,203)
    trail_petals(789,365)
    trail_petals(1044,447,'pink')
    # Shrine at the nucleus of the court and ritual banners.
    altar(568,313)
    stone_lamp(401,470)
    stone_lamp(734,470)
    for x in (365,759):
        shape_flag(x,503,78,'teal')
        pot(x+11,510)
    for a in [17,43,112,285,338,408,470,710,883,1082,1200,1241]:
        bush(a,554+RI(-7,9),19,'mint')
    for a in (217,992,707):parasol(a,533,'red')
    for a in (100,875,1183):parasol(a,539,'mint')
    for x,y,k in [(155,532,2),(294,555,3),(848,551,0),(1097,550,1),(1213,553,3)]:
        stall(x,y,k)
    for x,y in [(42,559),(114,576),(240,550),(346,534),(852,544),(981,561),(1169,566)]:pot(x,y)
    pool(568,578,97)
    fence(400,463,576)
    fence(669,776,576)
    for a,j,k in [(46,612,'mint'),(378,681,'gold'),(766,686,'teal'),(969,633,'pink'),(1245,636,'red')]:
        tree(a,j,56,k)
        bush(a+12,j+11,25)
    for a in (160,431,698,1102):bamboo(a,689,124,30)
    for x,y,w,k in [(70,805,240,'gray'),(308,771,190,'jade'),(870,786,192,'rust'),(1156,800,216,'blue')]:
        house(x,y,w,k,False,True)
    copses(414,745,728,8,(39,51))
    for x,y,w,h in [(536,640,23,15),(582,660,21,17),(634,651,13,9)]:
        rock(x,y,w,h)
        wildflowers(x,y+3)
    for a,j in [(223,423),(804,442),(1167,456),(551,542),(978,411),(52,439)]:trail_petals(a,j,'pink' if j%2==0 else 'gold')
    for a,j in [(422,540),(761,511),(1212,514),(37,474)]:fog_shadow(a,j,27,8)
    for u,v,tint in [(404,315,'pink'),(733,323,'gold'),(998,283,'red'),(411,492,'gold'),(127,365,'gold'),(1059,558,'pink'),(573,293,'pink')]:
        for n in range(50):
            x=u+RI(-43,54)
            y=v+RI(-15,23)
            line(x,y,x+RI(0,2),y,TREES[tint][RI(4,7)])
    terrain.rectangle((7,378,72,442),255)
    terrain.rectangle((868,7,987,82),255)
    finish('town',[(32,409),(620,352),(524,401),(568,365),(420,483),(928,49),(236,357),(809,435),(1000,357),(678,391),(639,438),(492,445),(83,409),(928,98)])

if __name__=='__main__':
    village()
    # The rebuilt town includes the lower waterfront and both walk masks.
    from waterward_map import layout
    layout()
