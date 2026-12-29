"""Hand-shaped leaf fans, bark, ferns and groundcover for the two river sets.
The palette bands run from cool underleaf to individually gilded sun flecks.
Each plant owns a deterministic local stream. Moving one never reseeds a set.
"""
from math import pi, sin, cos, sqrt, tau, hypot
from random import Random
from functools import lru_cache
from craft import hexcol

# The last step is reserved for buds and glints, not an entire face.
_PIGMENT={
    'pine':   '122f35 194739 286044 378551 5b9f51 91bf61 c0d678',
    'mint':   '103340 165147 297458 399766 67b361 9dd367 d9eb98',
    'jade':   '112f3f 183f48 215d57 2d7c60 509861 80b86a bee47d',
    'tea':    '214232 325c38 54813e 79a53e a4bd49 c6d756 e3eda1',
    'willow': '253f37 416137 688340 8ca442 aac445 c6dc5e ece990',
    'pink':   '611f43 993650 c45169 e67882 fda49b ffc9ae fff4cc',
    'gold':   '5d2e2a 8b4128 b15c22 d68721 eeac35 ffd153 fff69e',
    'red':    '602336 932e32 b83e21 dc5c22 f18532 ffb749 ffde87',
    'plum':   '5f2347 913150 bf4966 e67182 fc9aa0 fcc4ae fff2d7',
    'bark':   '33222f 452831 603632 78452e 99603b ad7741 c99259',
    'moss':   '233a36 305336 4b713b 728f3c 96b842 bfd052 e4e88b',
    'sedge':  '234236 32623a 588a40 76a94b 99c250 c7d76c f5eb94',
    'fern':   '123538 205745 387d47 549953 8abb51 b2d361 e4f590',
    'rush':   '283933 35533b 557344 7a9649 a3b54d cfd65b f5e987',
}
COLORS={k:tuple(hexcol(v) for v in row.split()) for k,row in _PIGMENT.items()}
TOWN={'blossom':'plum','apricot':'gold','maple':'red','mint':'mint','willow':'willow','cedar':'jade'}

@lru_cache(None)
def band(key,i):
    return COLORS[key][min(6,max(0,i))]

def seed(x,y,z,tag=0):
    return Random((round(x*31)*73856093 ^ round(y*51)*19349663 ^ round(z*83)*83492791 ^ tag) & 0xffffffff)

def add(p,x=0.,y=0.,z=0.):
    return p[0]+x,p[1]+y,p[2]+z

def along(a,b,t):
    return a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t,a[2]+(b[2]-a[2])*t

def offset(p,a,r,y=0.):
    return p[0]+r*cos(a),p[1]+y,p[2]+r*sin(a)

def facet(b,a,u,v,c,d,e):
    """One flat normal, a separate pigment at each corner for soft occlusion."""
    i=len(b.pts)//3
    b.pts.extend(a)
    b.pts.extend(u)
    b.pts.extend(v)
    b.colors.extend(c+d+e)
    b.counts.append(3)
    b.faces.extend((i,i+1,i+2))

def leaflet(b,p,angle,length,rise,w,key,low,high,fold=False):
    dx,dz=cos(angle),sin(angle)
    end=add(p,dx*length,rise,dz*length)
    mid=add(p,dx*.52*length,rise*.61+.32*w,dz*.52*length)
    a=add(mid,-w*dz,-.32*w,w*dx)
    v=add(mid,w*dz,.14*w,-w*dx)
    c=band(key,low)
    f=band(key,high)
    if fold:
        facet(b,p,a,end,c,band(key,high-1),f)
        facet(b,p,end,v,c,f,band(key,high))
    else:
        facet(b,add(p,-w*dz,-.25*w,w*dx),add(p,w*dz,.12*w,-w*dx),end,c,c,f)

def fan(b,p,angle,length,width,tilt,key,shade,rng,n=4):
    # A spray opens about a small common heart. The shaded bottom leaf
    # extends farther, so bare triangular outlines overlap like brush dots.
    for i in range(n):
        u=(i+.32)/(n-.28)
        a=angle+(u-.5)*2.48+rng.uniform(-.27,.27)
        h=tilt+length*rng.uniform(-.26,.36)
        tone=shade+(1 if i%3 else 0)
        leaflet(b,p,a,length*rng.uniform(.64,1.24),h,width*rng.uniform(.69,1.21),
                key,tone-1,min(5,tone+rng.randrange(2)),i%2==1)

def blossom(b,p,r,key,light,rng):
    # Three or four petals and a spot of amber pollen at the fold.
    theta=rng.random()*tau
    n=rng.randrange(3,5)
    for i in range(n):
        a=theta+i*tau/n
        v=offset(p,a,r*.82,r*.32)
        wide=.56*r
        facet(b,p,add(v,-wide*sin(a),0,wide*cos(a)),add(v,wide*sin(a),r*.16,-wide*cos(a)),
              band(key,light-1),band(key,light+1),band(key,light))
    q=add(p,y=.26*r,z=.15*r)
    facet(b,add(q,-.36*r),add(q,.29*r),add(q,0,.34*r,-.24*r),
          band('gold',4),band('gold',5),band('gold',6))

def crown(m,x,y,z,r,ry,rz,key,detail=1,shade=0):
    """One branch-tip, in the set's local coordinates.
    detail=0 for background, 1 medium, 2 near, 3 hero. -1 is a far silhouette.
    """
    rng=seed(x,y,z,133)
    u=rng.uniform
    b=m.parts[m.current,'leaf']
    n=(5,6,7,9,11)[detail+1]
    blossom_tree=key in ('pink','plum')
    evergreen=key in ('jade','pine')
    if evergreen:ry*=.88
    if key=='willow':ry*=.91
    phase=rng.random()*tau
    cool=rng.choice([0,0,1])-shade
    # Core is a shadowed wedge. The upper outline alternates short and long
    # ridges, each ending in a low fan. No radial line runs to the ground.
    apex=(x+u(-.21,.07)*r,y+ry*u(.78,.97),z-rz*.13)
    foot=(x+.11*r,y-ry*.71,z+.16*rz)
    edge=[]
    caps=[]
    for i in range(n):
        a=phase+tau/n*(i+u(-.18,.18))
        radius=u(.84,1.01)
        ridge=u(.45,.76)
        light=round(.71*cos(a+.44)) + cool
        px=cos(a)*r
        pz=sin(a)*rz
        point=(x+radius*px,y+u(-.31,.12)*ry,z+radius*pz)
        cap=(x+px*ridge,y+ry*u(.39,.78),z+pz*ridge)
        edge.append((point,a,light))
        caps.append(cap)
    for j,(p,a,light) in enumerate(edge):
        q,_,other=edge[j-1]
        v,w=caps[j],caps[j-1]
        c,d=band(key,1+light),band(key,1+other)
        facet(b,foot,p,q,band(key,0),c,d)
        if detail<0:
            facet(b,apex,q,p,band(key,4+cool),d,c)
            continue
        t=band(key,3+light)
        f=band(key,3+other)
        facet(b,p,v,q,c,t,d)
        facet(b,v,w,q,t,f,d)
        facet(b,apex,w,v,band(key,min(5,4+cool)),f,t)
        if detail==0 and j%2:continue
        # The underskirt overlaps the exposed inner triangle at each tip.
        size=min(9.4,max(2.7,r*(.33 if detail<2 else .26)))
        h=u(-.62,.12)*size
        if detail>0:
            o=along(p,v,.31)
            fan(b,o,a,size,size*.35,h,key,min(4,2+light),rng,4 if detail>=2 else 3)
        else:
            leaflet(b,p,a,size*.82,h,size*.36,key,1+light,3+light,True)
        if detail<1:continue
        if detail>=2 or j%3==0:
            o=along(q,v,u(.37,.57))
            o=add(o,.45*cos(a),.43,.45*sin(a))
            fan(b,o,a-.4,.83*size,size*.31,-.1*size,key,2+light,rng,3)
        # Tiny sunlit fans along the change of slope.
        if detail>=2 or j%2:
            o=along(v,apex,.07)
            fan(b,o,a,size*.89,size*.32,.18*size,key,3+light,rng,4)
        if detail==3 or detail==2 and j%2:
            o=add(along(v,w,u(.18,.78)),0,.13*size,.08*size)
            fan(b,o,a+.45,size*.84,size*.31,.22*size,key,3+light,rng,3)
    # A few points inside the cap diffuse the upper outline. Points on each
    # facet use its barycentric coordinates so the leaves touch their parent.
    amount=(0,0,3,9,18)[detail+1]
    for i in range(amount):
        j=rng.randrange(n)
        p,a,light=edge[j]
        q=caps[j]
        o=along(q,caps[j-1],u(.05,.94))
        if i%3:
            o=along(o,apex,u(.05,.86))
            colour=min(5,3+light+rng.randrange(2))
        else:
            o=along(o,edge[j-1][0],u(.17,.73))
            colour=2+light
        size=u(.095,.19)*min(29,r)
        if blossom_tree and i%3!=2:
            blossom(b,add(o,y=.38),min(size,2.6),key,min(5,colour+1),rng)
        else:
            fan(b,add(o,y=.26),a+u(-1.,1.),size,size*.37,size*.33,key,colour,rng,3)
    if key=='willow' and detail>=2 and y>25:
        for i,(o,a,light) in enumerate(edge):
            if i%2:continue
            willow(b,o,a,min(1.48*r,22.),light,rng)

def willow(b,o,a,length,light,rng):
    p=o
    h=length*rng.uniform(.55,1.12)/7
    for k in range(7):
        q=add(p,cos(a)*(.48-k*.092)+.48*sin(k*.63),-h,sin(a)*.53)
        facet(b,p,add(p,.38),q,band('willow',1),band('willow',2),band('willow',3))
        leaflet(b,p,a+(-1)**k*1.37,h*1.15,-h*1.69,.86,'willow',1+light,4+light,True)
        p=q

def grove_tuft(m,x,y,z,r,key,featured):
    key=TOWN[key]
    rng=seed(x,y,z,3231)
    u=rng.uniform
    near=75<z<1055 and -80<x<2816
    # A broad knot of branches, shaped by their shared azimuth. The lower
    # crown stays open, especially above the lanterns by the canal.
    if not near:
        crown(m,x,y,z,r*1.07,r*.87,r*.95,key,0,1)
        for i in range(4):
            a=i*2.37
            crown(m,x+.55*r*cos(a),y+r*(i*.17-.13),z+.51*r*sin(a),r*.69,r*.48,r*.63,key,-1)
        return
    crown(m,x,y,z,r*.86,r*.59,r*.75,key,0,1)
    for j in range(5):
        a=j*tau/5+u(-.26,.26)
        t=u(.45,.69)
        s=u(.46,.67)*r
        h=u(-.17,.28)
        # Front sprays catch the light. Small interior knots remain simple.
        d=1 if sin(a)<-.13 or r<14 else 2
        if not featured and j not in (1,2):d=1 if j!=4 else 0
        if featured and j==1:d=3
        crown(m,x+cos(a)*r*t,y+h*r,z+sin(a)*r*t,s,s*u(.72,.94),s*.82,key,d,int(h<0))
    crown(m,x-.12*r,y+.48*r,z-.06*r,r*.71,r*.49,r*.61,key,2 if r>13 else 1)

def trunk(m,base,elbow,neck,r,key):
    """Bent fluted trunk. The radius tapers, swells at the forks then
    splits into a spray of twigs. Flat flecks imitate cracks in the bark."""
    x,y,z=base
    rng=seed(x,y,z,392)
    u=rng.uniform
    b=m.parts[m.current,'wood']
    drift=rng.uniform(-.5,.5)*r
    phase=rng.random()*tau
    rings=[]
    pts=[(base,1.26),(along(base,elbow,.17),1.02),
         (add(along(base,elbow,.58),drift,0,-.16*r),.77),(elbow,.86),
         (along(elbow,neck,.46),.65),(neck,.54)]
    n=10
    for j,(origin,scale) in enumerate(pts):
        row=[]
        for i in range(n):
            angle=phase+(i+.23*sin(j*1.41+i*.21))*tau/n
            radius=r*scale*(1+.14*cos(i*2.94))*u(.91,1.09)
            v=offset(origin,angle,radius)
            light=(1 if cos(angle+.49)>.24 else 0)+(i%2)
            row.append((v,band('bark',1+light+int(j in (1,3)))))
        rings.append(row)
        if not j:continue
        prev=rings[j-1]
        for i in range(n):
            a,c=prev[i-1]
            d,f=prev[i]
            g,k=row[i-1]
            p,q=row[i]
            facet(b,a,d,p,c,f,q)
            facet(b,a,p,g,c,q,k)
            # Bark grooves are drawn on the outside of individual facets.
            if (a[2]+d[2])*.5 < origin[2]-.13*r:continue
            angle=phase+(i-.53)*tau/n
            for s in range(2):
                start=along(a,d,u(.2,.74))
                tip=along(start,p,u(.4,1.))
                point=along(start,d,.23)
                start=along(start,tip,.16*s)
                facet(b,offset(start,angle,.14),offset(point,angle,.14),offset(tip,angle,.14),
                      band('bark',1 if s else 5),band('bark',0 if s else 3),band('bark',2))
    # Root buttresses widen where they meet the ground. A thinner exposed
    # root and a satin green fern grow beside each of the foreground flutes.
    for i in range(6):
        angle=phase+i*tau/6+u(-.2,.2)
        top=offset(along(base,elbow,u(.17,.44)),angle,.49*r)
        root=offset((x,.19,z),angle,r*u(1.7,2.61))
        mid=offset(along(top,root,.52),angle+.74,.28*r)
        m.tube(top,mid,.44*r,band('bark',2),5,.31*r,'wood')
        m.tube(mid,root,.33*r,band('bark',3),5,.075*r,'wood')
        if i%2==0:
            fern(m,offset(root,angle,.45*r),angle+.55,r*1.15,rng)
    # A spiralling runner follows the damp side of the tree.
    p=base
    for j in range(12):
        angle=1.08+.084*j+sin(j*1.76)*.31
        a=along(base,elbow,.03+.047*j)
        q=offset(a,angle,(1.12-.042*j)*r)
        if j>0:
            facet(b,p,add(p,.58),q,band('moss',1),band('moss',2),band('moss',3))
            fan(m.parts[m.current,'grass'],p,angle+.99*(-1)**j,
                u(.25,.62)*r,r*.12,u(-.23,.33)*r,'fern',3,rng,3)
        p=q
    # Isolated new shoots reach below the main canopy, keeping the scene
    # legible under both cool night lighting and full afternoon sun.
    for j in range(3):
        a=phase+j*2.33
        p=along(elbow,neck,u(.05,.76))
        q=offset(p,a,r*u(1.47,2.91),r*u(.72,1.64))
        m.tube(p,q,.24*r,band('bark',2),5,.13*r,'wood')
        for i in (-1,1):
            end=offset(q,a+i*.47,r*u(.78,1.47),r*u(.32,1.27))
            m.tube(q,end,.136*r,band('bark',3),4,.02*r,'wood')
            fan(m.parts[m.current,'leaf'],end,a,r*.95,r*.27,r*.22,key,3,rng,5)

def fern(m,p,a,size,rng):
    """A tiny pinnate frond arches over the darker soil at a tree root."""
    b=m.parts[m.current,'grass']
    angle=a+rng.uniform(-.3,.3)
    prev=p
    for j in range(1,7):
        t=j/6
        q=offset(p,angle,t*size,size*(1.57*t-.92*t*t))
        facet(b,prev,offset(prev,angle+pi/2,.43),q,
              band('fern',1),band('fern',3),band('fern',4))
        length=(.53-.31*t)*size
        for s in (-1,1):
            leaflet(b,q,a+1.14*s,length,.11*size,.22*length,'fern',1+j//3,3+j//3,False)
        prev=q

def floor_rosette(m,x,y,z,r,rng,key='sedge',amount=9):
    # A low rosette in two heights with irregular pointed blades. The pale
    # corners are the actual growing tips of the blades.
    b=m.parts[m.current,'grass']
    origin=(x,y,z)
    for i in range(amount):
        a=2.397*i+rng.uniform(-.48,.48)
        stem=offset(origin,a,r*rng.uniform(.01,.22))
        h=r*rng.uniform(.2,.9)
        size=r*rng.uniform(.45,1.12)
        if i%3==0:h*=.41
        leaflet(b,stem,a,size,h,size*rng.uniform(.12,.25),key,1,rng.choice([3,4,4,5]),i%4==1)

def bloom(m,p,r,palette,rng):
    """A pinhead daisy on a tilted folded corolla."""
    b=m.parts[m.current,'grass']
    angle=rng.random()*tau
    for j in range(5):
        a=angle+j*tau/5
        q=offset(p,a,r,r*(.36-.43*sin(a)))
        w=.34*r
        facet(b,add(p,y=.29*r),add(q,-w*sin(a),0,w*cos(a)),add(q,w*sin(a),.16*r,-w*cos(a)),
              palette[0],palette[1],palette[2])
    q=add(p,y=.48*r)
    facet(b,add(q,-.38*r),add(q,.31*r),add(q,0,.36*r,-.28*r),
          band('gold',4),band('gold',5),band('gold',6))

BLOOMS=[tuple(hexcol(c) for c in cs.split()) for cs in (
    'e0a452 fce08f fff4c8','e78b25 f8c756 ffe79b','d34935 fa8758 ffd580',
    'cfcb9f ffedba fffbec','ca6079 f597a3 ffc8bd','795baf a47cca e0a7da')]

def meadow(m,x,z,h,flower,c):
    """Peak density is concentrated near the brows of hills. A second,
    lower rosette fills the spaces between taller clumps."""
    if not -53<x<1352 or not 94<z<749:return
    rng=seed(x,h,z,83181)
    u=rng.uniform
    size=min(9.6,max(3.7,h*1.27))
    key=rng.choice(['sedge','fern','rush','sedge'])
    o=(x,.26,z)
    b=m.parts[m.current,'grass']
    a=rng.random()*tau
    stem=offset(o,a,.24*size)
    # A deep central pair of blades fills the foot of the tuft.
    r=size*u(.46,.91)
    leaflet(b,stem,a+1.16,r*.81,r*.24,r*.26,key,1,3)
    leaflet(b,stem,a-1.96,r*.78,r*.19,r*.33,key,1,3)
    floor_rosette(m,*stem,size*.84,rng,key,7)
    if flower or rng.random()<.22:
        o2=offset(o,a+.73,u(.46,1.17)*r)
        floor_rosette(m,*o2,size*.55,rng,'fern',5)
        if flower:
            wind=rng.uniform(-.68,.69)
            end=add(o2,wind*size,h*u(1.,1.44),size*.22)
            facet(b,o2,add(o2,.72),end,band(key,1),band(key,2),band(key,4))
            bloom(m,end,u(1.47,2.31),BLOOMS[c],rng)
        elif size>6:fern(m,o2,a,size*.93,rng)
    if not flower and h>6 and rng.random()<.13:
        end=offset(o,a,.54*size,1.5*h)
        facet(b,o,add(o,.52),end,band('rush',2),band('rush',2),band('rush',5))
        for j in range(4):
            u0=along(o,end,.63+.09*j)
            leaflet(b,u0,a+1.16*(-1)**j,1.32,2.44,.63,'gold',3,6,True)

def bamboo_spray(m,p,q,size=1.):
    rng=seed(*q,654)
    b=m.parts[m.current,'leaf']
    a=0 if q[0]>p[0] else pi
    for j in range(3):
        start=along(p,q,.38+.29*j)
        for k in range(4):
            u=a+(-1 if k%2 else 1)*rng.uniform(.21,1.24)
            d=size*rng.uniform(5.2,11.2)
            h=size*rng.uniform(-6.37,2.68)
            leaflet(b,start,u,d,h,.91*size,'fern',1+j//2,3+j%2,k==0)
    for k in range(2):
        u=a+(-1)**k*.9
        end=offset(q,u,4.31,2.2)
        facet(b,q,add(q,y=.54),end,band('fern',1),band('fern',3),band('fern',2))
        leaflet(b,end,u,6.27,-8.25,.84,'sedge',2,4,True)

def trail(m,p,q,n,key,rng,petals=False):
    """A segmented vine following a stone face. Alternating heart-shaped
    leaves broaden near the root and taper into the terminal shoot."""
    b=m.parts[m.current,'grass']
    last=p
    a=rng.uniform(0,pi)
    for j in range(n):
        t=(j+1)/n
        w=1.28-.55*t
        v=add(along(p,q,t),1.42*sin(a+t*7.2),.11,.68*sin(t*pi))
        facet(b,last,add(last,.55),v,band(key,1),band(key,2),band(key,2))
        for sign in (-1,1):
            angle=pi*.5+sign*rng.uniform(.87,1.38)
            d=rng.uniform(2.2,3.73)*w
            c=2+rng.randrange(2)
            leaflet(b,v,angle,d,-1.6*w,d*.41,key,c-1,c+1,True)
        if petals and j in (0,2):
            bloom(m,add(v,1.1,.6,1.42),1.37,BLOOMS[4 if j==2 else 3],rng)
        last=v

def cliff_vines(m,low,top,x,z,r):
    """Mats take their positions from the actual exposed edge of each
    cliff course. Only front faces receive hanging tendrils."""
    if not -10<x<1330 or not 30<z<742 or r>72:return
    rng=seed(x,r,z,456)
    for i,p in enumerate(top):
        if p[2]<z or rng.random()<.26:continue
        u=top[i-1]
        o=along(u,p,rng.uniform(.28,.67))
        s=min(r*.29,7.2)
        key=rng.choice(['tea','moss','fern'])
        crown(m,*o,s,s*.42,s*.62,key,0)
        floor_rosette(m,*o,s*.87,rng,'moss',5)
        if rng.random()<.68:
            v=along(low[i-1],low[i],.55)
            start=add(o,0,.71,1.47)
            end=add(v,0,-2,3)
            trail(m,start,end,4,key,rng)
        elif p[2]>z:
            fern(m,add(o,y=.58),1.37,s*1.08,rng)

def border(m,x,y,z,extent,depth,hue='fern',blossoms=True):
    """A narrow patch of herbs. Use a group subject to camera cutaway for
    clusters by a foreground rail, and keep plants below the player's waist."""
    rng=seed(x,y,z,805)
    b=m.parts[m.current,'grass']
    u=rng.uniform
    n=max(2,round(extent/4.8))
    colour=BLOOMS[rng.choice([0,1,3,4,5])]
    step=extent/n
    for i in range(n):
        strength=.72+.31*sin(pi*(i+.5)/n)
        p=(x+step*(i+.5)-extent*.5+u(-1.4,1.4),y,z+u(-.38,.38)*depth)
        r=u(4.3,8.2)*strength
        key=rng.choice([hue,'sedge',hue,'moss'])
        floor_rosette(m,*p,r,rng,key,9)
        if i%3==0:fern(m,p,u(.32,2.8),r*.98,rng)
        if i%4==2:
            crown(m,*add(p,y=.47*r),r,r*.66,r*.76,hue,0)
        if blossoms and i%3:
            for j in range(2):
                end=add(p,u(-2.6,2.6),r*u(.92,1.56),u(-1.31,1.81))
                facet(b,p,add(p,.47),end,band(key,1),band(key,3),band(key,4))
                bloom(m,end,u(1.57,2.42),colour if j else BLOOMS[3],rng)

def courtyard_gardens(m):
    # Clusters tuck beneath the raised court's low rail and behind each
    # stone lamp. The centre and the stair approaches remain clear.
    m.group('hide_TeaTerrace')
    for x,y,z,span,depth in (
        (414,24.55,292,42,8),(715,24.55,292,43,8),
        (481,24.43,510,43,8),(640,24.4,510,40,8),
        (395,24.4,468,22,8),(734,24.4,466,18,8),
        (140,.41,548,44,10),(320,.45,549,38,12),(800,.52,556,45,8),
        (1310,.48,307,58,12),(883,.49,613,38,10),(993,.54,563,36,10),
        (1147,.48,544,43,10),(1187,.47,544,32,9),(341,.4,622,36,11),
        (1208,.65,661,46,9),(1237,.46,598,41,12),(1076,.56,664,42,7),
        (112,.53,658,54,8),(261,.5,959,36,9),(787,.45,989,69,11),
        (811,.4,942,61,9),(617,.55,948,27,8),(54,.47,940,54,10),
        (72,.46,316,24,5),(832,.54,275,21,5)):
        border(m,x,y,z,span,depth,'fern')
    # Lotus pond riparian flowers. Follow the ellipse without narrowing the
    # approach to the bench in the lower garden.
    for i in (0,1,4,5,8,9,10,11,15,17,19,22):
        a=i*tau/24
        x,z=568+118*cos(a),588+79*sin(a)
        if 397<x<744 and 536<z<663:
            border(m,x,.52,z,15,6,'mint',i%3!=0)
    for i in range(4):
        x=461+56*i
        trail(m,(x,25,523),(x-5,6,524),6,'fern',seed(x,0,524),i%2==1)
    # A small planting ledge on the watch house stair flanks.
    for X in (834,1024):
        border(m,X,39.5,165,24,7,'moss')
        for i in range(3):
            x=X-7+6*i
            trail(m,(x,42,175),(x+3,24+4*sin(x),179),5,'fern',seed(x,0,173),True)

def wet_edge(m,x,z):
    """The tree at the bridge abutment grows from a mossy spur of bank.
    Its rock toe continues below the waterline on both sides, including the
    low shelves underneath the two existing bushes."""
    rng=seed(x,0,z,871)
    u=rng.uniform
    p=(x,-23,z)
    w=min(38,29+.28*(z-675))
    old=[]
    n=13
    factor=[u(.87,1.13) for _ in range(n)]
    for k,(y,r) in enumerate([(-23,1.06),(-14,1.07),(-6,.96),(-1,.81)]):
        row=[]
        for j in range(n):
            a=tau*j/n
            t=r*factor[j]
            q=(p[0]+cos(a)*t*w,(y+u(-.9,.13)) if k!=3 else -.31,
               p[2]+sin(a)*t*24-3)
            row.append(q)
        if k:
            for j in range(n):
                color=rng.choice([('344752','4c5b58','50595a'),('677162','556b65','74806c'),
                                  ('798756','73804c','626d4e')][k-1])
                m.quad(old[j],old[j-1],row[j-1],row[j],color,'stone')
        old=row
    m.face(row,'738341','stone')
    for i,point in enumerate(row):
        if point[2]<z-4:continue
        a=i*tau/n
        # Long iris leaves emerge below the groundcover around the rim.
        o=along(point,(x,0,z),.09)
        floor_rosette(m,*o,7.2,rng,'fern',10)
        start=add(point,0,.23,1)
        trail(m,start,offset(start,a,7,-15.6),6,'fern',rng,i%3==1)
        r=u(4,8)
        crown(m,*add(point,y=-3),r,r*.66,r*.78,'moss',0)
        stem=offset(point,a,10.7,-21)
        for j in range(9):
            b=a+u(-1.71,1.71)
            leaflet(m.parts[m.current,'grass'],stem,b,u(2,9),u(9,18),.84,
                    'rush',1,rng.choice([3,4,5]),j%2==0)
        if i%2==0:
            top=add(stem,y=u(15,22))
            m.tri(stem,add(stem,x=.76),top,'649648','grass')
            bloom(m,top,2.56,BLOOMS[5],rng)
    border(m,x,.29,z+11,34,8,'fern',True)

def riparian(m):
    """Tufts and hanging strands along the quay between the landings."""
    m.group('hide_QuayHerbs')
    for x,z in ((613,692),(750,681),(296,683)):
        wet_edge(m,x,z)
    for x,span in ((64,52),(125,36),(347,23),(535,47),(794,57),(1027,31),
                   (1068,29),(1227,30),(1273,57)):
        border(m,x,.37,670,span,6,'fern')
        rng=seed(x,span,675)
        for j in range(int(span//8)):
            u=x+rng.uniform(-.45,.45)*span
            trail(m,(u,.67,678),(u+2,rng.uniform(-19,-10),680),5,'moss',rng,j%3==2)
    for x in (45,113,343,648,777,854,1035,1232,1281):
        border(m,x,.89,917,39,7,'sedge',x%2==0)
    for x in (136,217,364,492,598,728,814,991,1150,1228):
        border(m,x,.39,1020,61,11,'moss',False)

def village_gardens(m):
    m.group('hide_VillageGroundcover')
    for x,z,w,d in ((154,239,32,18),(115,243,40,16),(68,266,33,11),
                    (176,277,22,9),(210,229,29,7),(329,226,31,6),
                    (336,266,50,8),(390,249,18,7),(486,283,36,9),
                    (409,335,26,6),(467,310,21,8),(421,207,48,10),
                    (749,233,40,14),(795,241,30,14),(840,241,31,11),
                    (776,284,60,7),(818,301,34,11),(864,279,53,9),
                    (1033,267,59,9),(1078,290,44,10),(1234,274,38,11),
                    (1250,259,32,8),(1270,285,39,17),(999,300,30,9),
                    (384,459,33,12),(452,455,30,10),(438,499,37,14),
                    (508,515,33,16),(469,580,28,8),(505,648,15,11),
                    (820,451,47,11),(939,460,51,9),(1183,468,55,6),
                    (725,573,23,16),(827,597,13,33),(729,181,28,14),
                    (212,500,20,9),(263,595,21,21),(185,611,18,14),
                    (456,648,35,18),(406,694,39,8),(342,694,43,13),
                    (149,671,72,14),(686,193,26,7),(38,454,46,13)):
        border(m,x,.52,z,w,d,'fern',x%3!=0)
    for x,z in ((301,502),(383,502),(153,486),(121,486),(178,485)):
        trail(m,(x,11,z+1),(x+3,2.3,z+4),4,'fern',seed(x,0,z))
    # Fringe the waterline outside the footprints of the bridge and ferry.
    for x,z in ((547,123),(623,132),(601,485),(661,580),(604,719),(659,307)):
        rng=seed(x,0,z,593)
        for i in range(4):
            o=(x+rng.uniform(-5,6),-12.9,z+rng.uniform(-4,5))
            floor_rosette(m,*o,rng.uniform(8,13),rng,'rush',7)
