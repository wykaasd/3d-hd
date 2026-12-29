"""Luoxia Ridge — hand-placed diorama landmarks, seeded procedural scenery.
Python 3 with NumPy, Pillow, SciPy and craft.py. World Y is up, lake level is 0.
The original walk mask protects the paths. No painted map is used as a texture.
"""
from pathlib import Path
from functools import lru_cache
from math import sin,cos,tau,pi,sqrt,atan2,hypot,exp
from random import Random
from PIL import Image, ImageDraw
import numpy as np
from scipy.ndimage import distance_transform_edt as edt, gaussian_filter
from craft import Model
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'river'/'ruins'))
import passages, geology

ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'diorama'/'sets'
rng=Random(1531)
f,rand,pick,chance=rng.uniform,rng.randint,rng.choice,rng.random
m=Model()
box,tube,ell,beam,quad,tri=m.box,m.tube,m.ell,m.beam,m.quad,m.tri
@lru_cache(None)
def col(c):
    return tuple(bytes.fromhex(c)) if isinstance(c,str) else c

def mix(a,b,t=.5):
    a,b=col(a),col(b)
    t=min(1.,max(0.,t))
    return tuple(int(x+(y-x)*t) for x,y in zip(a,b))

def tint(c,k):
    return tuple(min(255,int(a*k)) for a in col(c))

def shift(p,x=0,y=0,z=0):
    return (p[0]+x,p[1]+y,p[2]+z)

def link(a,b,u):
    return tuple(x+(y-x)*u for x,y in zip(a,b))

def smooth(a,b,x):
    u=np.clip((x-a)/(b-a),0,1)
    return u*u*(3-2*u)

def sat(a,b,x):
    return min(1,max(0,(x-a)/(b-a)))

def pts(s):
    return [tuple(map(float,p.split(','))) for p in s.split()]

# Contours of the two banks, islets and branches of the trail.
shore=pts("""284,226 390,207 538,214 579,201 708,177 824,200 901,235 1105,181
1138,310 1085,358 1074,397 1034,423 1000,488 1031,540 1037,573 998,593 974,630
933,663 904,722 812,726 781,694 724,683 697,640 644,586 577,576 519,563 503,595
475,641 465,689 480,743 452,789 375,788 343,755 319,685 319,629 331,570 310,529
314,483 338,449 311,409 298,372 288,316 308,277""")
islands=[pts("721,398 742,366 790,350 813,329 856,327 891,357 916,354 928,379 896,409 886,438 854,450 828,433 788,435 761,416"),
         pts("557,489 593,462 630,477 621,495 594,512 572,501"),
         pts("721,599 753,586 767,591 768,611 749,627 726,621")]
trails=[pts("900,1300 900,884 877,840 833,813 786,805 713,775 664,744 634,693 606,672 552,654 517,649 475,645"),
        pts("326,645 275,641 233,609 216,577 224,531 243,477 238,443 222,408 242,376 308,374"),
        pts("874,840 954,827 988,802 1005,749 1050,715 1114,689 1153,648 1155,606 1130,552 1113,468 1088,462"),
        pts("223,406 194,382 145,383")]

# The elevation mesh spans 448 units beyond the four edges. Displacements fade
# out under the trail, leaving large, rugged shoulders on the outside slopes.
W,H,EXT,S=1312,944,448,4
NX,NZ=(W+2*EXT)//S+1,(H+2*EXT)//S+1
O=EXT//S
Z,X=np.mgrid[:NZ,:NX]*S-EXT
nj=np.random.default_rng(169)
def field(scale):
    a=gaussian_filter(nj.standard_normal((NZ,NX)),scale/S)
    return a/a.std()
n1,n2,n3,n4=field(7),field(19),field(51),field(96)
def shape(paths,holes=[],line=False):
    a=Image.new("L",(NX,NZ))
    dr=ImageDraw.Draw(a)
    points=lambda p:[(round((x+EXT)/S),round((z+EXT)/S)) for x,z in p]
    for p in paths:
        if line:dr.line(points(p),fill=1)
        else:dr.polygon(points(p),fill=1)
    for p in holes:dr.polygon(points(p),fill=0)
    return np.array(a)>0
walk=np.zeros((NZ,NX),bool)
walk[O:O+236,O:O+328]=np.asarray(Image.open(ROOT/'pixel'/'ridge_walk.png'))[::4,::4]>127
lane=edt(~shape(trails,line=True))*S
clear=(edt(~walk)-edt(walk))*S
# Keep the visible descent continuing beyond the south travel trigger.
clear=np.where(Z>942,np.minimum(clear,abs(X-900)-31.),clear)
# Keep the lake beneath the new elevated paths. Their clearance removes
# obstructing rocks and foliage but never converts water into a causeway.
new_trails=np.zeros_like(walk)
new_trails[O:O+236,O:O+328]=passages.walkway_grid()[::4,::4]
strand=edt(~new_trails)*S
lake=shape([shore],islands)
bank=(edt(~lake)-edt(lake))*S + 2.9*n1+3*n2
# Beneath the two free-standing bridges the terrain drops away to open water.
deck=((X>296)&(X<548)&(Z>=329)&(Z<=420))|((X>312)&(X<494)&(Z>=594)&(Z<=682))
bank=np.where(deck|((strand<39)&(X<1040)&(X>558)),bank,np.maximum(bank,11.-clear))
bank=np.where((X>=320)&(X<=464)&(Z>598)&(Z<684),np.minimum(bank,-12.),bank)
bank=np.where((X>=312)&(X<=551)&(Z>333)&(Z<414),np.minimum(bank,-15.),bank)
a=np.clip((Z-856)/80,0,1)
b=np.clip((568-Z)/56,0,1)
base=21.-13.*smooth(669,809,Z)-34.*a+(10.*smooth(617,472,Z)+22.*b)*smooth(595,490,X)
rough=2.9*n1+5.*n2+9.*n3
high=smooth(134,6,X)*174.+smooth(1200,1342,X)*156.+smooth(311,99,Z)*155.
high+=57.*smooth(54,146,clear)*smooth(0,114,bank)+rough
high*=smooth(1000,775,Z)
rise=smooth(13,88,clear)
# Tall cliffs are on the far bank. The south bank falls below the approach.
land=base+rise*(high-115.*smooth(877,1150,Z))+(.34*n1+.84*n2)*smooth(-10,29,clear)
land+=smooth(74,5,bank)*smooth(861,506,X)*smooth(525,395,Z)*smooth(10,55,clear)*12
land=np.maximum(land, np.where((X>780)&(X<890)&(Z>340)&(Z<430),15.,-150))
ease=smooth(-2,18,bank)
ground=land*ease + np.maximum(-10,bank-.9)*(1.-ease)
ground=np.where((bank>5)&(clear<2)&(~deck),base,ground)
# Cut into the bank beneath the southern boardwalk.
south_deck=passages.height(X,Z,'south')
deck_blend=(1.-smooth(21,38,strand))*smooth(787,745,Z)*smooth(540,606,Z)
ground-=deck_blend*np.maximum(0.,ground-south_deck+3.6)
plateau=1.-smooth(36,59,np.hypot(X-837,Z-393))
ground=ground*(1.-plateau)+plateau*43.
# Approach terraces meet the wood and stone thresholds exactly.
dockzone=(X>=267)&(X<=300)&(Z>=338)&(Z<=406)
ground=np.where(dockzone,52.6,ground)
for x in [300,500]:
    ground=np.where((abs(X-x)<13)&(Z>=609)&(Z<=677),20.2,ground)
stairspec=[(856,936,10,900,900,78),(512,568,7,234,218,78)]
for z0,z1,n,x0,x1,w in stairspec:
    center=x0+(x1-x0)*(Z-z0)/(z1-z0)
    zone=(abs(X-center)<w*.5)&(Z>=z0)&(Z<=z1)
    ground=np.where(zone,base-3.,ground)

# Conservative virtual surface around each walkway. The player and ray
# picker share these heights. The terrain below the trusses remains visible.
def elevated_surface(field,margin):
    west=(X<254)&(Z<354)
    lake=(X>=545)&(X<1080)&(Z<524)
    south=(X>693)&(X<918)&(Z>=524)&(Z<790)
    height=np.where(west,passages.height(X,Z,'west'),np.where(south,passages.height(X,Z,'south'),passages.height(X,Z,'lake')))
    return np.where((west|lake|south)&(strand<margin),height,field)
upper=elevated_surface(ground,65)
gap=smooth(40,19,strand)
ground=ground-gap*np.maximum(0.,ground-upper+5.)*smooth(0.,4.,abs(ground-upper))
# Ancient shrines descend from the western cliff face. The ledge in front
# remains flat enough to walk without clipping the camera through its ceiling.
for cx,cz,w,d,y in [(156,200,92,67,109),(1002,213,112,58,104)]:
    r=((X-cx)/w)**4+((Z-cz)/d)**4
    t=smooth(2.85,.99,r)
    ground=ground+(y-ground)*t*(strand>=10)

def archfloor(x):
    return 21.+15.*(1.-((x-400.)/100.)**2)
def archz(x):
    return 644.-10.*(1.-((x-400.)/100.)**2)
def sample(arr,x,z):
    px,pz=(x+EXT)/S,(z+EXT)/S
    i,j=int(px),int(pz)
    tx,tz=px-i,pz-j
    return float((arr[j,i]*(1-tx)+arr[j,i+1]*tx)*(1-tz)+(arr[j+1,i]*(1-tx)+arr[j+1,i+1]*tx)*tz)
def g(x,z):return sample(ground,x,z)
def dist(x,z):return sample(clear,x,z)
def dry(x,z):return sample(bank,x,z)
def road(x,z):return sample(lane,x,z)
def reserved(x,z):
    return (sample(strand,x,z)<28 or (76<x<261 and 110<z<264) or (884<x<1127 and 139<z<291) or 135<x<200 and 299<z<361 or 934<x<981 and 773<z<820 or
            (x-837)**2+(z-393)**2<50**2 or abs(x-900)<56 and 848<z<932)

def write_height():
    top=ground.copy()
    top=np.where((X>=293)&(X<=507)&(abs(Z-archz(X))<=38),archfloor(np.clip(X,300,500)),top)
    top=np.where((X>=264)&(X<=552)&(Z>=292)&(Z<=461),53.,top)
    for z0,z1,n,x0,x1,w in stairspec:
        center=x0+(x1-x0)*(Z-z0)/(z1-z0)
        top=np.where((abs(X-center)<=w*.5)&(Z>=z0)&(Z<=z1),base,top)
    top=elevated_surface(top,40)
    height=top[O:O+237,O:O+329].astype('<f4')
    assert height.shape==(237,329)
    height.tofile(OUT/'ridge.height')
    print('walking heights:',[(x,z,round(sample(top,x,z),1)) for x,z in [(900,922),(816,788),(542,641),(275,488),(224,355),(478,374),(1090,468),(962,825)]])
    slopes=[]
    for i in (0,1):
        inside=np.take(walk,range(top.shape[i]-1),axis=i)&(np.diff(walk.astype(int),axis=i)==0)
        slopes.append(abs(np.diff(top,axis=i))[inside].max())
    print('maximum walking elevation per cell:',round(max(slopes),2))
    assert max(slopes)<3


stone='5e6971 657675 728183 7b8f8e 7f8983 677d79 859080'.split()
um='2c3846'
dark='4a302b'
red='ac4631'
wood='81422e'
gold='de994e'
brass='f6c972'
def terrain():
    # Continuous mesh across concentric levels of detail.
    cols=[i for i in range(NX) if i%2==0 and (0<=i*S-EXT<=1328 or i%6==0 or i==NX-1)]
    rows=[i for i in range(NZ) if i%2==0 and (152<=i*S-EXT<=976 or i%6==0 or i==NZ-1)]
    grid={}
    for j in rows:
        for i in cols:
            x,z=float(X[j,i]),float(Z[j,i])
            skip=clear[j,i]<5
            r=0 if skip else 1.38
            grid[i,j]=(x+f(-r,r),float(ground[j,i]),z+f(-r,r))
    for j,l in zip(rows,rows[1:]):
        z=Z[j,0]
        for i,k in zip(cols,cols[1:]):
            x=X[j,i]
            m.group('land_%d_%d'%((x+EXT)//450,(z+EXT)//404))
            a,b,c,d=grid[i,j],grid[k,j],grid[k,l],grid[i,l]
            u,v=(j+l)//2,(i+k)//2
            slope=(max(p[1] for p in (a,b,c,d))-min(p[1] for p in (a,b,c,d)))/(b[0]-a[0])
            s=.45+.16*n3[u,v]+.12*n2[u,v]+.053*n1[u,v]
            tint1=mix("406d51","b9c555",s)
            color=mix(tint1,'2f6356',sat(10,55,clear[u,v])*.51)
            color=mix(color,'224851',sat(15,104,clear[u,v])*.37)
            if bank[u,v]<12:
                color=mix('49696a',color,sat(0,12,bank[u,v]))
            dirt=lane[u,v]+n1[u,v]*2.8+n2[u,v]*3.1
            if dirt<40 and clear[u,v]<13:
                path=mix("ae8656","ecd18b",.56+.24*n2[u,v]+.12*n1[u,v])
                path=mix(path,"ac8e56",sat(18,33,dirt)*.84)
                color=mix(color,path,sat(35,21,dirt))
            cliff=mix("364c5b","788478",.45+.24*n2[u,v]+.09*n1[u,v])
            color=mix(color,cliff,sat(.28,.96,slope))
            if clear[u,v]>20 and z<310:
                color=mix(color,"356363",.27)
            if (i+j)%4:a,b,c,d=b,c,d,a
            material='cliff' if slope>.58 and clear[u,v]>4 else 'stone'
            tri(a,b,c,tint(color,f(.97,1.03)),material)
            tri(c,d,a,tint(color,f(.97,1.03)),material)
    m.group('old_pilgrim_stones')
    for path in trails:
        for p,q in zip(path,path[1:]):
            dx,dz=q[0]-p[0],q[1]-p[1]
            length=hypot(dx,dz)
            dx/=length
            dz/=length
            for u in np.arange(0,length,12):
                if chance()<.24:continue
                for t in [f(-14,-5),f(4,15)]:
                    x,z=p[0]+u*dx+t*dz,p[1]+u*dz-t*dx
                    if z>974 or z<330 or not -10<=x<=1320:continue
                    if (z<408 and x>266) or (z>=602 and z<680 and 295<x<508) or 855<=z<=941 or (x<290 and 507<=z<=570):continue
                    radius=f(6,12)
                    count=rand(5,8)
                    rim=[]
                    for l in range(count):
                        angle=tau*(l+f(-.16,.16))/count
                        w=f(.8,1.12)*radius*cos(angle)
                        h=f(.8,1.2)*4.7*sin(angle)
                        xx,zz=x+w*dz+dx*h,z-w*dx+dz*h
                        rim.append((xx,g(xx,zz)+f(.4,1.05),zz))
                    color=pick("d8bf8d c5a976 d3b374 bda474 e1c990 ceb37e c2af82 b69d74 e1c590".split())
                    m.face(rim,color,'stone')
                    for i in range(len(rim)):
                        p1,p2=rim[i-1],rim[i]
                        if p2[0]-p1[0]<0:
                            quad(p1,p2,shift(p2,y=-1.8),shift(p1,y=-1.8),"926d4a","stone")
    for i in range(4900):
        x,z=f(110,1190),f(340,942)
        if road(x,z)>34 or dry(x,z)<8 or 852<z<=944 or (x<275 and 510<z<571):continue
        y=g(x,z)+.82
        w=f(.7,4)
        tri((x-w,y,z),(x+w,y+.1,z+f(0,1)),(x,y,z+f(1,2.6)),pick(['987453','f1cc86','b5925e','946d4a']),'grass')
    for z0,z1,n,x0,x1,w in stairspec:
        m.group('stairs_%d'%z0)
        dz=(z1-z0)/n
        for i in range(n):
            u=(i+.5)/n
            x,z=x0+(x1-x0)*u,z0+dz*(i+.5)
            y=sample(base,x,z)+.33
            for j in range(3):
                xx=x+(j-1)*w/3
                if j==0:left=xx
                box(xx,y-3.4,z,w/3-.21,6.8,dz+.05,pick(['b2ac8c','b7ad8a','a6a487','999d89']),mat='stone')
                box(xx,y-.33,z+dz/2,w/3-.5,.68,.75,'d5c697',mat='stone')
            for sign in [-1,1]:
                xx=x+sign*(w/2+2)
                box(xx,y-1.5,z,5.5,8,dz+.73,'707a68',mat='stone')
                if i%3==0:box(xx,y+2,z,6.4,2,dz+.3,'93a16d',mat='stone')

def polyrock(x,y,z,w,h,d,c=None,moss=0,n=7,hero=False):
    """Split, water-worn stone with a sloped fractured cap."""
    if c is None:c=pick(stone)
    a=f(0,pi)
    slope=f(-.17,.17)
    off=f(-.15,.15)
    sx,sz=f(-.2,.2)*w,f(-.17,.17)*d
    bottom=[]
    middle=[]
    cap=[]
    for i in range(n):
        t=a+tau*(i+f(-.16,.16))/n
        u,v=cos(t)*f(.81,1.15),sin(t)*f(.86,1.13)
        bottom.append((x+w*u*.84,y-h*.5,z+d*v*.84))
        middle.append((x+w*u,y+h*f(.18,.58),z+d*v))
        r=f(.55,.89)
        cap.append((x+w*r*u+sx,y+h*(.87+slope*u+off*v+f(-.025,.025)),z+d*r*v+sz))
    # A joint clips the front of large boulders. Keep modest stones and
    # the bearings of the temple stair unchanged. Use positional randomness
    # here so changing a chip cannot move the next trunk on the map.
    natural=m.current in ('granite_shelf','tumbled_shore','spray_crags','falls','cliff_gardens')
    if natural and max(w,h)>16. and min(w,d)>6.:
        local=geology.stream(x,y,z)
        angle=local.uniform(-.64,.64)
        nx,nz=sin(angle),cos(angle)
        offset=local.uniform(.57,.79)
        def cut(p,level):
            X,Y,Z=p
            side=(X-x)*nx/w+(Z-z)*nz/d
            excess=max(0.,side-offset+.09*level)
            return (X-excess*nx*w,Y,Z-excess*nz*d)
        middle=[cut(p,0.) for p in middle]
        cap=[cut(p,1.) for p in cap]
    material='cliff' if max(w,h)>6. else 'stone'
    for i in range(n):
        p,q,r,s=bottom[i-1],bottom[i],middle[i],middle[i-1]
        color=tint(c,f(.68,.92))
        geology.facet(m,[p,q,r,s],color,[.56,.62,.92,1.03],material)
        p,q=cap[i-1],cap[i]
        color=tint(c,f(.83,1.14))
        geology.facet(m,[s,r,q],color,[.78,.82,1.12],material)
        geology.facet(m,[s,q,p],tint(color,f(.87,1.1)),[.81,1.08,1.13],material)
        if moss and chance()<moss*.68:
            quad(p,q,link(q,r,f(.13,.5)),link(p,s,f(.05,.25)),pick(["6e904e","557b45","7d9b4c"]),'grass')
        if hero and chance()<.55:
            tri(link(s,p,.25),link(s,p,.29),link(r,q,.42),tint(color,.64),'stone')
    lichen=pick(['719c50','94af50','5b874b'])
    if natural:
        top=mix(c,lichen,moss*.76)
        m.face(cap,top,'grass' if moss>.76 else material)
    else:
        m.face(cap,mix(c,lichen,moss),'grass' if moss>.58 else 'stone')
    if hero or w>16. and h>30.:
        geology.breakstone(m,x,y,z,middle,cap,c,moss)
    return cap

def karst(x,z,w,h,d,base_y,far=False):
    """Fluted quartzite pillar, with paired joints and projecting terraces."""
    n=rand(8,12) if not far else rand(7,9)
    a=f(0,pi)
    sx,sz=f(-.19,.19)*w,f(-.16,.16)*d
    c=pick(['425f6c','44665f','496069','577073','537572','456363'])
    if far:c=mix(c,"91b8bd",sat(-24,-392,z)*.57)
    outline=[]
    for i in range(n):
        t=a+tau*(i+f(-.13,.13))/n
        outline.append((cos(t)*f(.8,1.17),sin(t)*f(.86,1.14),f(.75,1.1)))
    profiles=[]
    top_ratio=f(.26,.62)
    tiers=[(-.3,1.2),(.46,.9),(.75,.7),(.91,top_ratio+.12),(1.,top_ratio)]
    if not far:tiers=[(-.29,1.14),(.29,.95),(.56,.91),(.59,.94),(.69,.74),(.9,top_ratio+.1),(.96,top_ratio+.04),(1.,top_ratio)]
    for level,r in tiers:
        ring=[(x+k*w*r*f(.93,1.08)+sx*level,base_y+h*(level+f(-.021,.021)+.08*(v-.94)),z+v*d*r*f(.93,1.08)+sz*level) for k,v,t in outline]
        if profiles:
            # Preserve placement of downstream terrain, trails and architecture.
            for i in range(n):
                f(.93,1.1)
                f(.85,1.04)
                if not far:chance()
        profiles.append(ring)
    detail=0 if far else 2 if (0.<x<1330. and z>12.) or m.current=='spray_crags' else 1
    geology.strata(m,x,z,profiles,c,detail)

def cliffs():
    for row in range(4):
        m.group('peaks_%d'%row)
        for i in range(17):
            x=-419+i*139+f(-58,58)
            z=125-165*row+f(-38,35)
            w=f(75,139)
            h=f(136,268)+row*95
            if row==0 and (30<x<287 or 844<x<1168):z-=88
            karst(x,z,w,h,w*f(.58,1.26),g(max(-406,min(1720,x)),max(-396,z))*.43,row>=1)
    for sign in [-1,1]:
        m.group('escarpment_%d'%sign)
        for z in range(166,891,70):
            x=f(-78,8) if sign<0 else f(1326,1417)
            h=f(140,234)*sat(1010,524,z)
            karst(x,z,f(57,111),h,86,g(x,z)*.58)
            if z<658:karst(x+sign*173,z,f(99,175),f(190,325),134,110,True)
    m.group("granite_shelf")
    for i in range(1340):
        x,z=f(32,1280),f(178,916)
        c=dist(x,z)
        if c<21 or dry(x,z)<16 or reserved(x,z):continue
        if c<53 and chance()<.55:continue
        r=min(f(15,48),c*.53)
        if i>345:r*=f(.27,.7)
        y=g(x,z)
        polyrock(x,y-r*.48,z,r,f(1.,1.8)*r,r*f(.68,1.23),moss=f(.25,.89),hero=r>=25)
    m.group("tumbled_shore")
    for i in range(2850):
        x,z=f(271,1168),f(193,794)
        v=dry(x,z)
        if abs(v)>23 or dist(x,z)<9 or reserved(x,z):continue
        r=f(4,18) if chance()<.48 else f(1.4,6.)
        y=max(g(x,z),-r*.68)
        polyrock(x,y,z,r,max(2,r*f(.7,1.4)),r*f(.57,1.38),moss=.5 if v>3 else .04,n=6)
    for i in range(900):
        x,z=f(116,1210),f(308,949)
        if dist(x,z)>40 or dist(x,z)<4 or dry(x,z)<8:continue
        for j in range(rand(2,5)):
            u,v=x+f(-8,8),z+f(-6,6)
            r=f(1.6,6)
            ell(u,g(u,v)+r*.11,v,r,r*.6,r*.85,pick(stone),5,2,'stone')


# Colour families are ordered by ambient occlusion and leaf age. Branching
# trees and old pines share clumps but have quite different silhouettes.
PLANT={k:v.split() for k,v in {
 'pine':'163f42 175347 20604b 357d4b 63984d 8cb354 c7d565',
 'jade':'193b47 16534f 1e6753 358657 56a759 8fbe62 c9da77',
 'elm':'294439 3c603d 53753d 729839 94ac3f bfd156 e3dd64',
 'maple':'5a3132 8a3329 b64720 dc5b1c f77f1d f9a232 ffd45b',
 'gold':'6a3b2e 965329 b87923 dc9624 f5b325 ffd343 ffed81',
 'copper':'5b2831 802338 a53732 c44935 ec6341 fc914b fbc056',
 'moss':'2c5040 477241 678b42 86aa42 9db84f bfc956 dbe878'}.items()}
def spray(x,y,z,w,h,d,pal,value,n=7,extra=0,mat='leaf'):
    # Jagged double corona, shadowed undergrowth, needle/leaf flicks.
    c=PLANT[pal]
    a=f(0,tau)
    low=(x,y-h*.89,z)
    tip=(x+f(-.31,.31)*w,y+h,z+f(-.27,.27)*d)
    ring=[]
    for i in range(n):
        t=a+(i+f(-.13,.13))*tau/n
        ring.append((x+w*cos(t)*f(.8,1.1),y+h*f(-.39,.24),z+d*sin(t)*f(.82,1.15)))
    for i in range(n):
        p,q=ring[i-1],ring[i]
        tri(p,q,low,c[max(value-2,0)],mat)
        tri(q,p,tip,c[value+int(chance()<.22)],mat)
    for i in range(extra):
        t=f(0,tau)
        r=f(.24,.94)
        p=(x+w*cos(t)*r,y+h*(.99-r)+f(-.1,.23)*h,z+d*sin(t)*r)
        lw,lh=f(.12,.29)*w,f(.12,.35)*h
        color=c[min(6,value+rand(0,2))]
        tri(shift(p,x=-lw),shift(p,x=lw,y=lh*.33),shift(p,z=lh,y=lh*1.76),color,mat)
        if chance()<.4:tri(shift(p,z=-lw),shift(p,z=lw),shift(p,x=lw,y=lh*1.6),color,mat)

def canopy(x,y,z,r,pal,idx,close,pine):
    # Consume the old branching pattern exactly. The foliage sculptor has a
    # separate coordinate seed, keeping future trunks and plant beds in place.
    def sample_spray(n,extra):
        for _ in range(3+5*n):chance()
        for _ in range(extra):
            for _ in range(5):chance()
            rand(0,2)
            chance()
    sample_spray(9 if close else 7,0)
    n=rand(4,6) if close else 3
    chance()
    for i in range(n):
        chance()
        chance()
        pick([-1,0,0,0,1])
        chance()
        sample_spray(7 if close else 5,6 if close else 0)
        if close and i%2==0:sample_spray(6,2)
    sample_spray(7,4 if close else 0)
    geology.mountain_crown(m,x,y,z,r,.93*r,pal,close,pine,max(-1,min(1,idx-3)))

def tree(x,y,z,s,pal,close=True,pine=False):
    sx,sz=f(-.18,.18)*s,f(-.11,.09)*s
    bark=pick(['49372f','57372a','574334','4d3531','453431'])
    p0=(x,y-s*.09,z)
    p1=(x+sx*.27,y+s*.31,z+sz*.25)
    p2=(x+sx*1.13,y+s*.66,z+sz*.67)
    p3=(x+sx,y+s*.93,z+sz)
    tube(p0,p1,s*.068,bark,6,s*.041,'wood')
    tube(p1,p2,s*.046,bark,5,s*.027,'wood')
    tube(p2,p3,s*.03,bark,5,s*.014,'wood')
    if close:
        for i in range(4):
            angle=i*1.57+f(-.52,.52)
            root=shift(p0,x=cos(angle)*s*.165,z=sin(angle)*s*.165,y=s*.065)
            tube(link(p0,p1,.47),root,s*.047,bark,4,0,'wood')
    first=f(0,tau)
    n=rand(5,7) if close else rand(3,4)
    for i in range(n):
        t=i/n
        angle=first+i*2.4+f(-.51,.51)
        stem=link(p1,p2,t*1.5) if t<.67 else link(p2,p3,(t-.67)*1.6)
        w=s*(f(.2,.34)*(1.-.37*t))
        end=(stem[0]+cos(angle)*w,stem[1]+s*f(.073,.21),stem[2]+sin(angle)*w)
        val=rand(2,3) if t<.45 else rand(3,4)
        if close:
            knot=(stem[0]+cos(angle)*w*.64,stem[1]+s*f(-.02,.043),stem[2]+sin(angle)*w*.58)
            tube(stem,knot,s*.026,bark,5,s*.018,'wood')
            tube(knot,end,s*.019,bark,4,s*.011,'wood')
        else:tube(stem,end,s*.021,bark,4,s*.009,'wood')
        r=s*f(.185,.274)*(1.12 if pine else 1.)
        if not close:r*=1.23
        canopy(*end,r,pal,val,close,pine)
    canopy(*p3,s*f(.21,.29),pal,4 if chance()<.8 else 5,close,pine)

def crowded(x,z,h):
    for t in (.22,.41,.72,.92,1.08):
        v=z-t*h*1.3
        u=x-t*h*.21
        if dist(u,v)<h*.25+6 and g(x,z)+h*t>g(u,v)+14:return True
    return False

def forest():
    taken=[]
    # The reflected maples form a trail of colour between all three orchids.
    special=[(773,859,60,'maple'),(1016,849,64,'maple'),(847,753,64,'gold'),
        (613,624,71,'maple'),(527,705,64,'maple'),(283,561,64,'gold'),(150,551,66,'copper'),
        (176,448,69,'maple'),(275,319,69,'maple'),(90,366,75,'gold'),(355,261,76,'gold'),
        (907,407,75,'maple'),(754,392,89,'gold'),(1041,560,58,'maple'),(1090,628,75,'gold'),
        (1194,499,71,'maple'),(1031,748,57,'maple'),(1123,409,78,'maple'),(805,361,65,'copper'),
        (573,479,54,'maple'),(590,489,57,'gold'),(732,604,44,'maple'),(337,697,61,'gold')]
    n=0
    for x,z,h,pal in special:
        if dist(x,z)<6 or dry(x,z)<4 or reserved(x,z):continue
        m.group('hide_maple_%d'%n if crowded(x,z,h) else 'maples')
        # Offset foreground branches from the camera's line to the orchids.
        u,v,s={(527,705):(521,737,50),(283,561):(288,571,42),
               (1090,628):(1063,612,54)}.get((x,z),(x,z,h))
        tree(u,g(u,v),v,s,pal)
        taken.append((x,z))
        n+=1
    for x1 in range(-48,1397,51):
        for z1 in range(84,1052,49):
            x,z=x1+f(-19,19),z1+f(-18,18)
            c=dist(x,z)
            if c<31 or dry(x,z)<15 or (730<x<942 and 328<z<436) or reserved(x,z):continue
            if (x-457)**2+(z-251)**2<141**2:continue
            if any((x-u)**2+(z-v)**2<38**2 for u,v in taken):continue
            close=c<101 and x>74 and x<1269
            h=f(55,92) if close else f(61,115)
            if crowded(x,z,h):
                if chance()<.85:continue
                h*=.67
                m.group('hide_bough_%d'%n)
            else:m.group('trees_%d_%d'%(x//280,z//287))
            pal=pick(['pine','pine','jade','jade','elm','pine','elm','jade','pine','moss'])
            if chance()<.086:pal=pick(['gold','maple','copper'])
            tree(x,g(x,z),z,h,pal,close,pal in ['pine','jade'])
            n+=1
    m.group('shrubbery')
    for i in range(3300):
        x,z=f(80,1280),f(236,977)
        c=dist(x,z)
        if not 5<c<88 or dry(x,z)<4 or reserved(x,z):continue
        s=min(c*.86,f(7,22))
        pal=pick(['pine','jade','elm','moss'])
        spray(x,g(x,z)+s*.31,z,s,s*f(.57,1.03),s*.88,pal,rand(2,4),7,6,'leaf')
        if chance()<.7:
            spray(x+s*.46,g(x,z)+s*.58,z+s*.43,s*.6,s*.55,s*.64,pal,rand(3,4),6,4)
    print('trees:',n)

def tuft(x,y,z,h,pal='moss',n=6):
    a=f(0,tau)
    for i in range(n):
        t=a+tau*i/n
        u,v=cos(t),sin(t)
        p=(x+u*h*.27,y,z+v*h*.27)
        tip=shift(p,x=u*h*f(.14,.62),y=h*f(.61,1.21),z=v*h*.54)
        w=f(.06,.19)*h
        tri(shift(p,x=-v*w,z=u*w),shift(p,x=v*w,z=-u*w),tip,PLANT[pal][rand(2,5)],'grass')

def herbs():
    m.group('meadow')
    for i in range(11700):
        x,z=f(95,1214),f(275,952)
        c=dist(x,z)
        if not -6<c<58 or dry(x,z)<6 or road(x,z)<23 or reserved(x,z):continue
        y=g(x,z)
        h=f(4,11)
        tuft(x,y-.51,z,h,pick(['pine','jade','elm','moss','moss']))
        if chance()>.16:continue
        color=pick(['ffd347','fff5c3','ffe9ae','fff7ed','fe9f7d','fda08b','f7b53b','ffe5d3'])
        for j in range(rand(2,4)):
            u=x+f(-5,5)
            v=z+f(-5,5)
            bottom=g(u,v)
            tip=(u,bottom+f(4,6)+h*.64,v)
            tri((u-1,bottom,v),(u+1,bottom,v),tip,'518649','grass')
            ell(*tip,1.65,1.32,1.56,color,5,2,'grass')
    m.group('fallen_leaves')
    for i in range(1900):
        x,z=f(126,1211),f(307,935)
        if not 6<road(x,z)<42 or dry(x,z)<4 or (x<310 and 510<z<571) or z>850:continue
        u=f(1,3.8)
        y=g(x,z)+1.19
        quad((x-u,y,z),(x+.1,y+.16,z-u*.52),(x+u,y+.6,z-1),(x,y+.21,z+u*.37),pick(['e38a2e','ebaf3c','ce5d2d','ffce59','d29438','c67138']),'grass')


def ribbon(x,y,z,w,d,a,b,thickness,c,n=13,mat='water'):
    p=None
    for i in range(n+1):
        t=a+(b-a)*i/n
        size=1+thickness*sin(i*pi/n)
        q=((x+w*cos(t),y,z+d*sin(t)),(x+w*cos(t)*size,y+.14,z+d*sin(t)*size))
        if p:quad(p[0],q[0],q[1],p[1],c,mat)
        p=q

def lake_water():
    m.group("jade_lake")
    for x in range(256,1196,8):
        for z in range(136,820,8):
            depth=-dry(x+4,z+4)
            if depth<-18:continue
            c=mix('88d5ae','2eb0a7',sat(-2,28,depth))
            c=mix(c,'14859a',sat(30,103,depth))
            c=mix(c,'256d84',sat(115,238,depth)*.63)
            c=tint(c,1.+sample(n3,x,z)*.047+sample(n2,x,z)*.017+f(-.02,.02))
            quad((x,0,z),(x+8,0,z),(x+8,0,z+8),(x,0,z+8),c,"water")
    for i in range(1500):
        x,z=f(280,1100),f(205,770)
        if dry(x,z)>-4:continue
        w=f(3,13)
        c=pick(['81dbbf','65bfba','8dd8c0','5ad1c7','b2e7ca','6fc4bd'])
        tri((x,.28,z),(x+w,.29,z+f(-.7,.3)),(x+w*.7,.25,z+f(.4,1.3)),c,'water')
    # Flat lily pads with a notch, layered flowers and a reflected calyx.
    m.group("lotus")
    for x,z in [(518,712),(434,741),(392,519),(451,443),(616,390),(657,618),(822,701),(853,514),(984,397),(906,441),(386,579),(842,682),(426,702),(508,517),(766,531),(583,448)]:
        for j in range(12):
            u,v=x+f(-39,39),z+f(-20,20)
            if dry(u,v)>-7 or dist(u,v)<15:continue
            y=f(.6,1.5)
            w=f(3.7,10.1)
            a=f(0,tau)
            c=pick(['65ae62','5ea860','498959','95bf53','579858'])
            for k in range(10):
                def lp(t):
                    return (u+w*cos(t),y+.41+.37*sin(t),v+w*sin(t))
                tri((u,y,v),lp(a+5.73*k/10),lp(a+5.73*(k+1)/10),c,'grass')
            if j%4==0:
                tube((u,y,v),(u,y+5,v),.34,'589149',4)
                for k in range(8):
                    t=a+k*tau/8
                    b=(u+cos(t)*3,y+6,v+sin(t)*3)
                    quad((u,y+4,v),shift(b,x=-sin(t)*1.42,z=cos(t)*1.42),shift(b,y=2.5),shift(b,x=sin(t)*1.42,z=-cos(t)*1.42),
                         pick(['f9989b','ffafa7','fcd6c0']),'grass')
                ell(u,y+6.78,v,1.5,1.64,1.56,'ffdf76',5,2)

def cataracts():
    """A connected, gravity-curved stream between each pair of rock lips.
    Use separate random state for the broken edges, eddies and droplets."""
    noise=Random(632844)
    sample,choose,chance=noise.uniform,noise.choice,noise.random
    m.group('falls')
    foam=('abdcd9','93d7d6','83c8cb','bbe5d8','6bbac7')
    blue=('499eae','67b9bf','57a8b6','4696a9','79cacc','619fb8','61acb8')
    bands=(0.,.061,.15,.256,.39,.535,.69,.814,.90,.963,1.02)

    def flow(start,end,radius,radius_foot,depth=2.5,small=False):
        cx,cy,cz=start
        tx,ty,tz=end
        phase=sample(0.,tau)
        # Every neighbouring pair uses a common border. The parabolic drop
        # narrows in free fall before it fans apart at the receiving ledge.
        def point(t,a):
            t2=t*t
            y=cy-(cy-ty)*(.052*t+.948*t2)
            neck=1.-.139*sin(t*pi)
            s=phase+a*8.77
            width=(radius+(radius_foot-radius)*t2)*neck
            # Lift one bank of the notch, scallop the falling rim.
            crest=sin(a*2.97+phase)*2.07+sin(s*1.63)*.86
            lateral=(.77*sin(s+t*3.1)+.36*cos(4.61*s+t))*sin(pi*t)
            x=cx+(tx-cx)*t+a*width+lateral
            y+=crest*(1.-t)**3
            z=cz+(tz-cz)*(1.12*t-.12*t*t)+depth*(.83*sin(s+.58*t)+.23*sin(5.37*s-t))
            return x,y,z
        count=max(4,round(radius*.61))
        cuts=[-1.]+[-1+2*(i+sample(-.26,.26))/count for i in range(1,count)]+[1.]
        for j,(left,right) in enumerate(zip(cuts,cuts[1:])):
            c=choose(blue)
            if j in (0,count-1):c='56a2b2'
            if j%5==2:c='3d8da2'
            for i,(a,b) in enumerate(zip(bands,bands[1:])):
                points=(point(a,left),point(a,right),point(b,right),point(b,left))
                light=(1.24,1.34,1.17,.91,.91,.86,.94,1.02,1.12,1.19,1.31)
                q=light[i]
                e=light[i+1]
                geology.facet(m,points,c,[q,q*.91,e*.97,e],'falls')
                if i in (0,1,2):
                    p0,p1=points[0],points[1]
                    if i==0:
                        quad(p0,p1,shift(p1,z=-27,y=2.6),shift(p0,z=-27,y=2.6),'5fa8b6','falls')
                    # The exposed front of the lip catches a fine white riffle.
                    if i==1 and chance()<.77:
                        middle=shift(link(p0,p1,.57),y=.5,z=.72)
                        tri(shift(p0,y=.3,z=.72),shift(p1,y=.38,z=.71),shift(middle,z=sample(.82,2.34)),choose(foam),'falls')
            # Thin separate strands break the silhouette and allow the rear
            # stream to show through in the shadow channels below the rock.
            if small and j%3:continue
            first=sample(.02,.29)
            stop=sample(.53,1.)
            if chance()<.32:first=sample(.5,.68);stop=1.
            s=sample(left,right)
            w=sample(.24,.98)
            p=None
            for n in range(8):
                t=first+(stop-first)*n/7
                offset=2.6+sin(pi*t)*sample(2.2,3.2)
                v=point(t,s)
                W=w*(.06+sin(pi*n/7))
                A=shift(v,x=-W,z=offset)
                B=shift(v,x=W,z=offset+.14)
                if p:quad(p[0],p[1],B,A,'96d6d3' if j%2 else '84c7c7','falls')
                p=(A,B)
        for direction in (-1,1):
            for j in range(3):
                stop=sample(.48,.98)
                a=direction*(1.01+sample(.042,.17))
                p=point(.01,direction)
                width=sample(.21,.86)
                for i in range(1,8):
                    t=stop*i/7.
                    q=shift(point(t,direction+(a-direction)*t),z=1.+3*t)
                    quad(p,shift(p,x=width),shift(q,x=width*.72),q,choose(('6fbfc7','549bac','8ccac6')),'falls')
                    p=q
                for i in range(4):
                    v=shift(p,x=sample(-1.,1.),y=-sample(1.,12.))
                    tri(shift(v,x=-.4),shift(v,x=.4),shift(v,y=-sample(.75,2.8)),choose(foam),'falls')

    def spray_at(x,y,z,w,k,basin=False):
        # A broad sheet of foam, broken up by darker pockets. Each patch
        # follows a separate arc rather than a single concentric disk.
        if basin:
            for j in range(16):
                a=sample(.0,pi)
                rad=sample(7.,25.)
                ribbon(x+sample(-.3,.3)*w,y+.63+.017*j,z+2.,
                       w+rad,rad*.81,a,a+sample(.31,1.27),sample(.027,.14),
                       choose(['86c9c5','599fa8','8acbc5','5db7b4']),12)
        for j in range(max(5,int(w*1.41))):
            u=x+w*sample(-1.12,1.12)
            v=z+k*sample(-2.,7.9)
            h=y+k*sample(.32,2.67)
            R=k*sample(1.55,4.5)
            c=choose(foam)
            ell(u,h,v,R*1.44,R*sample(.47,.87),R,c,6,3,'falls')
            if j%2==1:
                ell(u+R,h+.61*R,v+.56*R,R*.57,R*.52,R*.61,'b9e2d8',5,2,'falls')
            if j%3==0:
                vx=k*sample(-8,8)
                vz=k*sample(4,13)
                rise=k*sample(5.,13.6)
                def place(t):
                    return (u+t*vx,y+4.*rise*t*(1.-t),v+t*vz)
                # Short tapering crown at takeoff and a scatter of droplets.
                a,b=place(.03),place(.22)
                tri(shift(a,x=-1.27*k),shift(a,x=1.4*k),b,choose(foam),'falls')
                for t in (.29,.36,.57,.73,.83):
                    A=shift(place(t),x=sample(-1.4,1.4),z=sample(-.81,.81))
                    r=k*sample(.18,.78)
                    tri(shift(A,x=-r),shift(A,x=r),shift(A,y=sample(1.13,2.9)*r,z=.65),choose(foam),'falls')
                    tri(shift(A,z=-r),shift(A,z=r),shift(A,y=2.*r,x=.5),choose(foam),'falls')

    def lip(x,y,z,w,d):
        # Discontinuous beds of darker wet stone cut the water into channels.
        for k in [-1,0,1]:
            X=x+k*w*.57
            h=sample(9.,18.)
            p=(X,y+sample(-1.2,1.),z)
            geology.shelf(m,p,noise,w*.73,h,d,choose(['354951','3f555a','3b5458','38595b']),False,0)
        for k in (-1,1):
            p=(x+k*w*1.02,y+sample(.25,2.1),z+d*.32)
            geology.shelf(m,p,noise,6.6,5.9,d*.48,'3f5353',False,.76)
        spray_at(x,y+1,z+d*.49,w*.79,.69)

    # The central fall is clear all the way down. Either shoulder runs
    # over a different level of the cliff and drops again in smaller sheets.
    flow((464,198,240),(465,-2,294),28.,32.,3.05)
    flow((424,194,239),(425,123,268),14.,15.)
    flow((503,191,239),(504,88,277),12.,14.)
    lip(424,122,267,18.,11.)
    lip(505,87,274,16.,12.)
    flow((422,123.,277),(417,-2,302),11.7,15.5)
    flow((439,122.5,275),(440,-1,299),3.1,4.7,1.75,True)
    flow((500,88.4,284),(502,-1,300),9.,12.)
    flow((516,87.6,281),(522,-2,306),3.9,5.1,1.37,True)
    # Slender cataracts flank the main wall. The eastern branch jumps a
    # tilted shelf and runs around a tooth of bare rock.
    flow((382,170,245),(372,-1,313),10.,12.,1.86)
    flow((562,155,246),(570,97,273),13.,11.,1.44)
    lip(569,96,272,14.,9.2)
    flow((564,97,279),(573,-2,301),5.9,7.2)
    flow((576,97,280),(588,-1,303),3.4,4.4,1.48,True)
    # Corners, exposed ledges and the lip profiles above the plunge pools.
    for x,y,z,r in [(397,191,238,13),(438,198,231,9),(490,194,235,6.5),(526,188,237,13),
                    (544,158,251,9),(582,153,248,12),(571,160,241,8),(369,169,245,8)]:
        geology.shelf(m,(x,y,z),noise,r,12.,12.,'375459',False,.84)
    for x,z,w in [(420,303,18.),(465,296,34.),(505,301,20.),(373,313,11.),(581,302,12.)]:
        spray_at(x,.0,z,w,1.18,True)

def waterfall():
    m.group("spray_crags")
    # A carved ledge with a long central chute and two smaller side channels.
    for x in range(294,696,32):
        z=224+f(-8,11)
        h=f(162,192)
        if 386<=x<=555:
            h=f(164,175)
            z-=13
        w=f(28,48)
        karst(x,z,w,h,f(25,43),-6)
        if x<388 or x>532:
            for j in range(4):
                u,v=x+f(-16,16),z+f(24,61)
                r=f(18,35)
                polyrock(u,-8,v,r,f(28,69),r*.75,moss=.61,hero=True)
                spray(u,8,v,r*.59,r*.57,r*.51,'pine',3)
    # Preserve the original draw count and choice domains before placing
    # shoreline trees, clouds and scenery later in the same random stream.
    m.group('falls')
    for width in (109,20,28):
        for _ in range(int(width/4.7)+2):
            chance()
            pick(range(7))
            for _ in range(8):chance()
        for _ in range(23):
            for _ in range(4):chance()
            pick(range(3))
        for i in range(int(width*1.23)):
            for _ in range(5):chance()
            pick(range(5))
            if i%2==0:
                for _ in range(3):chance()
    for x,z,h in [(324,294,45),(583,302,36),(617,251,71),(365,269,104)]:
        polyrock(x,-10,z,29,h+7,20,moss=.59)
        tree(x,h-17,z,56,'jade',True,True)


def hanging(x,y,z,s=1):
    # Pleated golden silk, bronzed finials, vertical ribs and a double tassel.
    for i in range(2):
        t=y+(-9 if i==0 else 9)*s
        tube((x,t-s,z),(x,t+s,z),s*3.82,um,9)
        tube((x,t-.38*s,z),(x,t+.38*s,z),s*4.06,gold,9,mat='gold')
    ell(x,y,z,6.8*s,9.26*s,6.8*s,'ff7531',12,5,'glow')
    for i in range(8):
        a=i*tau/8
        points=[]
        for k in range(6):
            b=(k/5.-.5)*2.38
            p=(x+cos(b)*cos(a)*s*6.94,y+sin(b)*s*9.45,z+cos(b)*sin(a)*s*6.94)
            if k>0:beam(q,p,.37*s,'af4620')
            q=p
    tube((x,y-10*s,z),(x,y-18*s,z),.75*s,'c33424',6,1.64*s)
    tube((x,y-10*s,z),(x,y-12*s,z),1.8*s,gold,6,mat='gold')

def lamp(x,y,z,s=1,light=False):
    def block(h,w,t,c):
        box(x,y+h*s,z,w*s,t*s,w*s,c,mat='stone')
    for h,w,t,c in [(-1,17,6,'44545e'),(3,14,3,'687776'),(6,11,3,'87917f'),(13,7,14,'65726f'),(20,13,3,'435960'),(23,16,3,'809078')]:
        block(h,w,t,c)
    box(x,y+29*s,z,10*s,11*s,10*s,'ffab42',mat='glow')
    for u in [-5,5]:
        for v in [-5,5]:
            box(x+u*s,y+29*s,z+v*s,1.6*s,11.6*s,1.6*s,'5d4d36')
        box(x,y+29*s,z+u*s,.73*s,11.2*s,1.35*s,'985127')
    block(35,16,2,um)
    block(36.3,19,1,'657978')
    for angle in [0,pi/2,pi,pi*1.5]:
        front=(x+cos(angle)*9.5*s,y+36.8*s,z+sin(angle)*9.5*s)
        top=(x+cos(angle)*3.7*s,y+42*s,z+sin(angle)*3.7*s)
        quad(shift(front,x=sin(angle)*9.5*s,z=-cos(angle)*9.5*s),shift(front,x=-sin(angle)*9.5*s,z=cos(angle)*9.5*s),
             shift(top,x=-sin(angle)*3.7*s,z=cos(angle)*3.7*s),shift(top,x=sin(angle)*3.7*s,z=-cos(angle)*3.7*s),
             '647d78','stone')
    block(42,7.5,1.4,'9eab87')
    ell(x,y+44.2*s,z,2.8*s,4.2*s,2.8*s,'6b7d76',7,4,'stone')
    if light:m.light(x,y+29*s,z,'ffaf53',53*s,1.58)

def bridge():
    m.group('moon_bridge')
    l,r=299.,501.
    # The cavity is open between two springers. Only the arch spans the stream.
    def soffit(x):
        return -5.+30.*sqrt(max(0,1.-((x-400)/80.)**2))
    def surface(x,u,h=0):
        return (x,archfloor(x)+h,archz(x)+u)
    for j in range(40):
        x=l+(r-l)*j/40
        u=x+(r-l)/40+.01
        for sign in [-1,1]:
            p=surface(x,sign*35.5)
            q=surface(u,sign*35.5)
            b=(x,soffit(x),p[2])
            d=(u,soffit(u),q[2])
            quad(p,q,d,b,tint('627675',f(.8,1.1)),'stone')
            beam(p,q,1.85,'a6ac8d',2.8,'stone')
        quad(b,d,shift(d,z=-71.),shift(b,z=-71.),'344952','stone')
        quad(p,q,shift(q,z=-71),shift(p,z=-71),'768379','stone')
    for i in range(28):
        def point(k,r,sign):
            a=pi*k/28.
            x=400+(80+r)*cos(a)
            return (x,-5+(30+r)*sin(a),archz(x)+sign*36.3)
        for sign in [-1,1]:
            a,b,d,e=point(i,0,sign),point(i+1,0,sign),point(i+1,7,sign),point(i,7,sign)
            quad(a,b,d,e,pick(['9a9d85','959983','a5a991','8b9d87']),'stone')
            beam(a,e,.49,'46585c')
            beam(d,e,.85,'c3c29f')
    # Staggered granite courses with narrow exposed joints.
    for j in range(6):
        x=299
        while x<501:
            span=f(15,26)
            u=min(501,x+span)
            if u-x<1:break
            color=pick(['aaac92','c1b895','b8b695','adad93','a6a992','b8b698'])
            a=surface(x,-34.4+j*11.5,.35)
            b=surface(u-.52,-34.4+j*11.5,.35)
            d=surface(u-.52,-23.4+j*11.5,.35)
            e=surface(x,-23.4+j*11.5,.35)
            quad(a,b,d,e,color,'stone')
            quad(d,e,shift(e,y=-.68),shift(d,y=-.68),'807f6c','stone')
            x=u
    for sign in [-1,1]:
        for i in range(11):
            x=l+(r-l)*i/10.
            y=archfloor(x)
            z=archz(x)+sign*(33.+(3 if sign>0 and i in [1,9] else 0))
            h=17.5 if sign<0 else 13.5
            if i:
                beam(shift(prev,y=2),shift((x,y,z),y=2),4.2,'788b82',mat='stone')
                beam(shift(prev,y=h-5),shift((x,y,z),y=h-5),2.7,'b4b99c',mat='stone')
            prev=(x,y,z)
            for k,w,t,c in [(2.,6.2,4.,'6f7c70'),(h*.5,4.4,h,'8a9582'),(h-1.,6.2,2.,'586f6a'),(h,6.,2.,'b7ba99')]:
                box(x,y+k,z,w,t,w,c,mat='stone')
            ell(x,y+h+2.2,z,2.5,3.8,2.5,'9fa783',7,3,'stone')
    for x in (300,500):
        for sign in [-1,1]:
            z=archz(x)+sign*41
            lamp(x,21,z,.84 if sign<0 else .68,sign<0)
            polyrock(x,-5,z,14.,26.,10.,moss=.38)

def dock():
    m.group("cedar_pier")
    for z in [344.,404.]:
        beam((271,47,z),(550,47,z),7.5,'65382a',6.,'wood')
        for i in range(8):
            x=279+i*37.5
            tube((x,-6,z),(x,52,z),4.65,'623626',9,mat='wood')
            tube((x,-4,z),(x,9,z),5.33,'384543',9,mat='stone')
            if i>0:beam((x,12,z),(x-35,46,z),3.5,'633b2b',mat='wood')
            if i<7:beam((x,13,z),(x+35,46,z),3.5,'8c4630',mat='wood')
            ribbon(x,.43,z,10,10,0,6.18,.11,'81dbc8')
    for i in range(30):
        x=270+i*9.3
        w=8.87
        z=f(373.85,374.4)
        c=pick(['b76d41','b57645','bd7949','c37a43','b16a36','c98952','aa673d'])
        box(x,50.82,z,w,4.33,68.+f(-.88,.84),c,mat='wood')
        box(x+w/2-.42,53.02,z,.5,.22,67.,'db9a5d',mat='wood')
        for j in range(rand(4,8)):
            u,v=x+f(-3.6,3.6),z+f(-23,23)
            tri((u,53.13,v),(u+f(-.26,.57),53.13,v+f(4,14)),(u+.36,53.13,v),tint(c,pick([.68,1.22])),'wood')
        for sign in [-1,1]:
            tube((x,53,z+29*sign),(x,53.43,z+29*sign),.85,'50453b',6,mat='gold')
    for sign in [-1,1]:
        z=374+sign*30.7
        for i in range(8):
            x=302+i*34.2
            h=23 if sign<0 else 14.
            if sign>0 and i in [5,6]:continue
            if sign<0 and i==2:continue
            box(x,53+h/2,z,6.6,h,6.6,'863924',mat='wood')
            for k,w,c in [(3.,7.,'554337'),(5.,7.,gold),(h-3.,7.,gold),(h,8.22,'58352e'),(h+1.5,7.3,'c67638')]:
                box(x,53+k,z,w,1.16,w,c,mat='gold' if c==gold else 'wood')
            if i==0 or (sign>0 and i==7) or (sign<0 and i==3):continue
            # Individual sagging ropes bound between the red posts.
            for level in [h*.42,h*.82]:
                for j in range(6):
                    def knot(u):
                        return (x-34.2*u,53+level-3.2*sin(u*pi),z)
                    beam(knot(j/6),knot((j+1)/6),1.47,'dba55a')
    for x in [302,405,541]:
        z=343.
        h=112.
        sign=1 if x<500 else -1
        box(x,81,z,4.6,62.,4.6,'783626',mat='wood')
        beam((x-5*sign,h,z),(x+22*sign,h+3,z),3.6,'933d29',mat='wood')
        beam((x,h-15,z),(x+13*sign,h,z),2.4,gold,mat='gold')
        for y in [74,95,108,112]:box(x,y,z,5.2,1.26,5.2,brass,mat='gold')
        xp=x+17*sign
        tube((xp,h+1,z),(xp,h-5,z),.75,um,5)
        hanging(xp,h-14,z,1.02)
        m.light(xp,h-15,z+3,'ff9b43',74,1.9)


def pavilion(cx,cy,cz,r,top=False,far=False):
    # Hexagonal open belvedere with a true doubly-curved, raised hip roof.
    # Tile lines converge toward the centre but hook up at the corners.
    def polar(theta,radius,h):
        return (cx+cos(theta)*radius,cy+h,cz+sin(theta)*radius)
    for rr,h,d,c in [(r*1.18,-3,14,'405565'),(r*1.23,4,2.1,'94a190'),(r*1.14,6,3,'805039'),(r*1.16,8,2,'cca168')]:
        tube((cx,cy+h-d/2,cz),(cx,cy+h+d/2,cz),rr,c,6)
    for i in range(6):
        a=i*pi/3
        p=polar(a,r*.86,8)
        q=polar(a+pi/3,r*.86,8)
        tube(p,shift(p,y=51),2.55,'a83423',8,mat='wood')
        for k in ([] if far else [2,5,35,42,49]):
            tube(shift(p,y=k-1),shift(p,y=k+1),3.05,red if k==2 else brass,8,mat='gold')
        for k,w,c in [(45.,5.,'883226'),(47.5,1.,brass),(50.,4.,'314d51'),(51.,1.25,gold)]:
            beam(shift(p,y=k),shift(q,y=k),w,c)
        if i!=1 and not far:
            beam(shift(p,y=13),shift(q,y=13),2.,red)
            beam(shift(p,y=5),shift(q,y=5),2.,red)
            for j in range(1,7):
                pole=link(p,q,j/7.)
                beam(pole,shift(pole,y=13),1.15,'b44026')
        if far:continue
        for j in range(4):
            end=polar(a,r*.95+j*3.7,49+j*2.7)
            beam(shift(p,y=32+j*4.),end,2.96,'b34a28' if j%2==0 else '657370')
        apex=polar(a,r*1.25,59)
        beam(shift(apex,y=6),shift(apex,y=-3),.81,'684431')
        hanging(*shift(apex,y=-9),.68)
    def roof(y,w,h):
        for side in range(6):
            a=side*pi/3
            def tile(t,u):
                radius=(1.-t)*4.+w*t
                pos=link(polar(a,radius,0),polar(a+pi/3,radius,0),u)
                lift=(1.-t)**1.9*h + t**4*(.07*w+.19*w*abs(2.*u-1.)**3)
                return shift(pos,y=y+lift)
            columns,rows=(5,3) if far else (13,6)
            for j in range(columns):
                u0,u1=j/columns,(j+1)/columns
                for k in range(rows):
                    t0,t1=k/rows,(k+1)/rows
                    p,q=tile(t0,u0),tile(t1,u0)
                    quad(p,q,tile(t1,u1),tile(t0,u1),pick(['304859','334e62','2c4559','294257','355765']),'roof')
                    if j==0:
                        beam(p,q,2.84,'547378',mat='roof')
                        beam(shift(p,y=1.62),shift(q,y=1.62),.97,'c99546',mat='gold')
                    elif k>=2 and not far:beam(p,q,.92,'507079',mat='roof')
                p,q=tile(1,u0),tile(1,u1)
                beam(p,q,2.88,'223e50',mat='roof')
                if far:continue
                beam(shift(p,y=-1.6),shift(q,y=-1.6),.9,brass,mat='gold')
                beam(shift(p,y=-3),shift(q,y=-3),1.88,red,mat='wood')
            hook=tile(1.,0)
            end=polar(a,w+5,hook[1]-cy+6.)
            beam(hook,end,2.14,'c49540',mat='gold')
            ell(*end,1.75,2.24,1.75,brass,6,3,'gold')
    roof(57,r*1.51,38)
    if top:
        tube((cx,cy+75,cz),(cx,cy+88,cz),r*.48,'923d2c',6)
        roof(83,r*.88,29)
    p=cy+(111 if top else 94)
    tube((cx,p-2,cz),(cx,p+20,cz),4.85,gold,8,0,'gold')
    for k,rr in [(1,6),(6,4.8),(11,2.26)]:
        ell(cx,p+k,cz,rr,rr*.85,rr,brass,8,4,'gold')

def handcart(x,z):
    y=g(x,z)
    for i in range(5):box(x,y+15,z-11+5*i,45,3.2,4.7,pick(['a5663c','915332','b0703c']),mat='wood')
    beam((x,y+11,z-21),(x,y+11,z+21),4,'75432c',mat='wood')
    for sign in [-1,1]:
        beam((x-18,y+13,z+sign*9),(x+52,y+3,z+sign*9),2.8,'81391f',mat='wood')
        a=(x,y+11,z+sign*16)
        for i in range(12):
            def spoke(k):
                t=k*tau/12.
                return shift(a,x=cos(t)*11.,y=sin(t)*11.)
            beam(a,spoke(i),1.5,'925331',mat='wood')
            beam(spoke(i),spoke(i+1),2.86,dark,mat='wood')
        tube(shift(a,z=-2.5),shift(a,z=2.5),3.2,'a67239',8,mat='gold')
        for i in range(3):
            box(x,y+17+3.55*i,z+sign*13,45,3.42,1.5,'a95e31',mat='wood')
        for side in [-1,1]:
            box(x+side*20,y+22,z+sign*13,2.4,14.,2.4,dark,mat='wood')
    for i in range(2):
        u=x+(-10 if i==0 else 10)
        tube((u,y+17,z),(u,y+32,z),7,'b57740',11,10,'wood')
        for h in [22,26,30,32]:
            tube((u,y+h,z),(u,y+h+1,z),7+(h-15)/5,'d79f52',11,mat='wood')
        for j in range(8):
            v=z+f(-6,6)
            w=u+f(-6,6)
            tuft(w,y+29,v,f(7,14),'moss',7)
            if j<3:ell(w,y+36,v,2.65,3.22,2.41,'ffcd7a',6,3,'grass')
    beam((x-21,y,z-11),(x-21,y+62,z-11),2.4,dark,'wood')
    beam((x-23,y+60,z-11),(x-1,y+62,z-11),2.1,gold,'gold')
    hanging(x-6,y+51,z-11,.84)

def ties_line(points):
    prev=None
    for x,z in points:
        y=g(x,z)
        top=(x,y+21,z)
        tube((x,y-5,z),top,2.5,'693728',7,mat='wood')
        tube(shift(top,y=-3),shift(top,y=-1),2.75,gold,7,mat='gold')
        if prev:
            def sag(u,offset=0):
                p=link(prev,top,u)
                return shift(p,y=-4.2*sin(pi*u)+offset)
            for i in range(6):
                p,q=sag(i/6,-4),sag((i+1)/6,-4)
                beam(p,q,1.18,'b57943')
                if i%2==0:
                    p,q=link(p,q,.1),link(p,q,.8)
                    u,v=shift(p,x=-2,y=-7,z=3),shift(q,x=-2,y=-7,z=3)
                    c=pick(['ba382d','d54b31','bd3521'])
                    quad(p,q,v,u,c,'leaf')
                    quad(u,v,shift(v,x=-4,y=-6,z=.5),shift(u,x=-4,y=-7,z=.5),c,'leaf')
                    beam(link(p,u,.29),link(q,v,.29),.58,brass)
        prev=top

def stone_record(x,z):
    y=g(x,z)
    for h,w,d,c in [(0,34,19,'475c60'),(4,29,16,'677972'),(7,25,13,'849788')]:
        box(x,y+h,z,w,4.7,d,c,mat='stone')
    box(x,y+24,z,21.5,37,11,'586e6e',mat='stone')
    box(x,y+24,z,17,32,12,'314d56',mat='stone')
    for h,w in [(42,26),(44,29),(46,25),(48,21),(50,17)]:
        box(x,y+h,z,w,2.,14+(w-21)/3,'88968b' if h==44 else '667875',mat='stone')
    for sign in [-1,1]:
        box(x+sign*8.9,y+25,z+6,.74,30,.8,brass,mat='gold')
        tri((x+sign*7,y+37,z+6.1),(x+sign*1,y+37,z+6.1),(x+sign*7,y+31,z+6.1),gold,'gold')
    def line(points):
        for (u,v),(a,b) in zip(points,points[1:]):
            beam((x+u,y+v,z+6.12),(x+a,y+b,z+6.12),.96,brass,mat='gold')
    line([(-5,20),(-5,15),(5,15),(5,20)])
    line([(0,15),(0,21)])
    line([(-5,27),(0,32),(5,27),(0,22),(-5,27)])
    ell(x,y+27,z+6.3,1.8,2.37,1.2,'4de6be',8,3,'glow')
    box(x,y+35,z+6.92,26,2.73,1.86,'b62c24','wood')
    for i in [0,1]:
        p=(x+11,y+35,z+8)
        for j in range(4):
            q=shift(p,x=2+sin(i+j)*4,y=-4+i,z=.63*j)
            beam(p,q,2.4,'c6432c' if i==0 else 'a52d18',.61,'leaf')
            p=q

def shrines():
    m.group('hide_cloud_pavilion')
    pavilion(837,43,393,33,True)
    m.group('herbalists')
    handcart(166,327)
    stone_record(955,790)
    lamp(917,g(917,782),782,1.03,True)
    for sign in [-1,1]:
        lamp(900+sign*49,g(900+sign*49,878),878,.89,True)
        lamp(900+sign*42,g(900+sign*42,925),925,.72)
    lamp(175,g(175,564),564,.71)
    lamp(296,g(296,526),526,.69)
    lamp(1071,g(1071,429),429,.86,True)
    lamp(703,g(703,710),710,.74)
    lamp(1064,g(1064,654),654,.73)
    for arr in [[(822,856),(817,875),(814,908)],[(961,865),(980,891),(1022,901)],
                [(625,629),(667,660),(688,685)],[(1075,645),(1105,617),(1090,583)],
                [(145,428),(165,444),(178,471)],[(927,756),(942,762),(962,736)]]:
        ties_line(arr)
    m.group('mountain_temple')
    for x,z,y in [(270,74,370),(618,-59,456),(1138,99,334)]:
        karst(x,z,76,y,84,-6)
        pavilion(x,y-9,z,36,True,True)


def ledges():
    # Pine saplings, epiphytes and thin hanging vines occupy the exposed
    # fractures around the cascades. They taper toward the mist at the base.
    m.group('cliff_gardens')
    for x,y,z,r in [(330,58,265,24),(309,109,266,26),(357,87,271,23),(377,128,267,24),(580,75,262,19),
                    (560,122,259,27),(596,115,264,22),(636,88,251,36),(637,36,286,21),
                    (136,164,278,30),(163,114,279,32),(195,139,264,24),(244,160,251,15),
                    (1099,104,270,30),(1079,73,261,27),(983,42,275,27),(1015,140,261,23)]:
        if sample(strand,x,z)<32:continue
        polyrock(x,y-r*.64,z,r*1.32,r*.81,r,'496268',.91)
        for i in range(5):
            u,v=x+f(-.87,.86)*r,z+f(.2,.76)*r
            s=f(.29,.57)*r
            spray(u,y,v,s,s*.7,s*.85,pick(['pine','jade','moss']),pick([2,3,3,4]),7,6)
            if chance()<.58:
                p=(u,y,z+r*.72)
                for _ in range(rand(4,11)):
                    q=shift(p,x=f(-2,2),y=-f(2,4),z=.72)
                    beam(p,q,.46,'2c5546',mat='leaf')
                    tri(q,shift(p,x=-1.4),shift(p,x=1.64,z=2),pick(["5c9550","87ad48","58793c"]),'leaf')
                    p=q
        if r>=24 and chance()<.7:tree(x,y-7,z,46.,'pine',False,True)
    m.group('lakeside_reeds')
    for i in range(510):
        x,z=f(315,1050),f(293,766)
        if not -12<dry(x,z)<4 or dist(x,z)<28:continue
        for j in range(4):
            u,v=x+f(-8,8),z+f(-6,6)
            h=f(7,16)
            tuft(u,max(-2.,g(u,v)-.8),v,h,pick(['elm','moss','jade']))
        for j in range(3):
            u,v=x+f(-6,6),z+f(-4,4)
            p=(u,f(13,21),v)
            beam((u,-1,v),p,.46,'618345',mat='grass')
            beam(p,shift(p,x=.42,y=4.5),1.26,'9e6139',mat='grass')
    for x,z,k in [(477,560,4),(616,426,3),(737,656,5),(888,566,3),(333,741,4)]:
        for i in range(k):
            u,v=x+f(-37,37),z+f(-23,23)
            if dry(u,v)>-19:continue
            angle=f(.12,.76)
            p=(u,.52,v)
            q=(u+11*cos(angle),.5,v+11*sin(angle))
            center=link(p,q,.46)
            c=pick(['ce5530','e88842','e37b32'])
            quad(p,shift(center,z=2.71),q,shift(center,z=-2.71),c,'water')
            tri(p,shift(p,x=-3.6,z=-4),shift(p,x=-4.6,z=.76),c,'water')
            tri(shift(center,z=-1),shift(center,z=1.53),link(p,q,.82),'ffdbb3','water')

def world():
    OUT.mkdir(parents=True,exist_ok=True)
    if '--geometry' not in sys.argv:write_height()
    terrain()
    cliffs()
    forest()
    herbs()
    lake_water()
    waterfall()
    bridge()
    dock()
    shrines()
    ledges()
    import upper
    upper.build(sys.modules[__name__])
    geology.carve_watercourse(m)
    geology.gorge(sys.modules[__name__])
    geology.chisel(m)
    geology.spillway(m)
    cataracts()
    m.save('ridge')

if __name__=='__main__':world()
