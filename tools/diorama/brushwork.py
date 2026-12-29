"""Gilt roof inlay, ceramic ridge sculpture and ink panels.

Call oldtown(town) after waterward's risers and hamlet(village) after the
banks are lifted. No global random draws. All ornaments stay in their
parent building batch so the close-up occlusion rules apply to them too.
"""
from math import sin, cos, tau, pi, hypot
from random import Random

INK='233245'; DARK='253438'; BRONZE='935830'; GOLD='dd9a3c'
LIGHT='ffd780'; SILK='ffe2ae'; JADE='51a496'; RED='b7372a'
SEA='26676b'; CREAM='f5ddb1'; LAC='722d29'; MINT='a4d4bb'

def step(p,x=0,y=0,z=0):
    return p[0]+x,p[1]+y,p[2]+z

def line(p,q,t):
    return tuple(a+(b-a)*t for a,b in zip(p,q))

class Brush:
    """Painted contours follow the actual curved tile surface."""
    def __init__(self,m,plane,scale=1,mirror=1):
        self.m,self.plane,self.scale,self.sign=m,plane,scale,mirror

    def at(self,p,depth):
        return self.plane(self.sign*p[0]*self.scale,p[1]*self.scale,depth)

    def wash(self,points,c,depth=.1,mat='solid'):
        self.m.face([self.at(p,depth) for p in points],c,mat)

    def dot(self,x,y,rx,ry,c,depth=.1,n=9):
        self.wash([(x+rx*cos(i*tau/n),y+ry*sin(i*tau/n)) for i in range(n)],c,depth)

    def stroke(self,points,width,c,depth=.2,end=None,mat='solid'):
        if end is None:end=width*.13
        for i,(p,q) in enumerate(zip(points,points[1:])):
            a,b=q[0]-p[0],q[1]-p[1]
            n=hypot(a,b)
            if n<.001:continue
            dx,dy=-b/n,a/n
            def pt(k,side):
                d=(i+k)/(len(points)-1)
                w=(width*(1-d)+end*d)*.5*side
                return p[0]+a*k+dx*w,p[1]+b*k+dy*w
            self.wash([pt(-.04,1),pt(-.04,-1),pt(1.05,-1),pt(1.05,1)],c,depth,mat)

    def leaf(self,x,y,dx,dy,w,c,h,depth=.21):
        d=hypot(dx,dy) or 1.
        u,v=-dy/d*w,dx/d*w
        a=x,y
        b=x+dx*.48+u*.23,y+dy*.48+v*.23
        tip=x+dx,y+dy
        l=x+dx*.44+u,y+dy*.44+v
        r=x+dx*.34-u*.63,y+dy*.34-v*.63
        self.wash([a,r,tip,b],c,depth)
        self.wash([a,b,tip,l],h,depth)

    def arc(self,x,y,r,start,end,w,c,depth=.26,thin=False):
        n=max(7,int(abs(end-start)*r*.63))
        pts=[(x+r*cos(start+(end-start)*i/n),y+r*sin(start+(end-start)*i/n)) for i in range(n+1)]
        self.stroke(pts,w,c,depth,.16 if thin else w,'gold')

def roof(m,x,y,z,w,d,h,lift,city=True,crest=.615,s=1,mirror=1,dy=0):
    """Local drawing origin is the middle of the front slope."""
    def pt(u,v,e):
        t=.5+(v+dy)/(d*.5)
        if city:
            ridge=max(w*.12,w*.5-d*.445)
            a=w*.5-(w*.5-ridge)*t
            height=h*t*(.22+.78*t)+lift*abs(u/a)**4*max(0.,1.-t)**1.65
        else:
            height=h*t**1.82+lift*abs(2*u/w)**5.2*(.46+.54*(1.-t)**2)
        return x+u,y+height+1.63+e,z+(1.-t)*d*.5
    return Brush(m,pt,s,mirror)

def flower(b,x,y,r,index):
    """Five chipped enamel petals and fine anthers on a dark ground."""
    rng=Random(index*1371)
    for i in range(5):
        a=i*tau/5+index*.47
        u,v=cos(a),sin(a)
        # Broken vermilion stud tip, slight variations in the seat and rim.
        h=r*rng.uniform(.81,1.19)
        d=.34+.014*i
        def p(t,k):
            return x+u*t*h-v*k*h,y+v*t*h+u*k*h
        for w,c,e in [(1.18,'713939',0.),(1.,'bc503e' if (i+index)%3 else 'd8725c',.025)]:
            b.wash([p(.07,.04),p(.42,.43*w),p(.82,.47*w),p(1.1*w,.21*w),
                    p(1.04*w,-.25*w),p(.84,-.46*w),p(.47,-.36*w)],c,d+e)
        b.stroke([p(1.04,.18),p(.85,.42),p(.53,.36)],.49,'f9ad80',.47)
        b.stroke([p(.02,0),p(.45,-.05)],.47,'6e3437',.48)
        b.dot(*p(.59,-.04),.31,.29,'eeb064',.54,5)
    b.dot(x,y,r*.33,r*.33,'752b28',.55)
    b.dot(x,y,r*.19,r*.19,'f1c68b',.62)

def sheaf(b):
    """Grain runs up both sides of the round wine seal."""
    for d in (-1,1):
        def p(t):
            return d*(1+31*t-9*t*t),-17+11*t+18*t*t
        b.stroke([p(k/12) for k in range(13)],1.36,'bd8043',.16,.42)
        for i in range(9):
            t=.31+.076*i
            u,v=p(t)
            k=7.2-i*.32
            b.leaf(u,v,-d*(k-2),k,1.58,'cc7e37','eaba68',.25)
            b.leaf(u,v,d*(k+.55),k*.56,1.33,'be7137','ecc673',.26)
        b.leaf(*p(.97),d*1.23,6.,1.83,GOLD,LIGHT,.28)
        b.stroke([(6*d,-13),(21*d,-16),(32*d,-10),(39*d,-11)],1.61,GOLD,.27)
    b.arc(0,1,10.,0,tau,.91,'e2b462')
    b.dot(0,1,8.8,8.8,'7c3831',.14,20)
    # A brush-painted wine flask in negative space.
    b.wash([(-3.6,-3),(-4.1,1),(-2.3,3),(-1.9,5),(2.,5),(2.41,3),(4.,.9),(3.4,-3)],'e4af5c',.36)
    b.stroke([(-2.5,5.4),(2.5,5.4)],1.53,CREAM,.41,1.5)
    b.stroke([(-3.,.2),(3.6,.2)],1.31,'974332',.41,1.28)

def sprig(b,kind='blossom'):
    """Knuckled plum or broad tea leaves, outlined in glazed ochre."""
    stem=[(-47,-12),(-38,-9),(-25,-9),(-17,-3),(-4,0),(8,8),(18,9),(28,14)]
    for path,w in [(stem,3.1),([(-25,-9),(-18,1),(-17,9),(-12,14)],1.7),
                    ([(-4,0),(3,-4),(17,-4),(24,0)],1.9),
                    ([(8,8),(9,14),(13,18)],1.3)]:
        b.stroke(path,w,'49312e',.06)
        b.stroke([(x,y+.71) for x,y in path],w*.49,'dda656',.19)
    for x,y,dx,dy in [(-16,-4,3,8),(-21,-6,-7,5),(-17,7,6,3),(-4,1,-6,8),(3,5,4,8),
                       (11,-4,8,-6),(6,-4,5,5),(22,11,1,7),(27,14,10,-2),(-34,-9,2,-5)]:
        b.leaf(x,y,dx,dy,1.92,SEA,MINT,.22)
    if kind=='tea':
        for x,y,dx,dy in [(-26,-9,-3,16),(-17,7,-9,8),(-12,0,4,12),(3,-3,6,-8),
                           (12,8,5,11),(20,10,13,1),(17,-4,9,5)]:
            b.leaf(x,y,dx,dy,3.16,'629770','d9c775',.29)
        return
    for j,(x,y,r) in enumerate([(-32,-7,3),(-17,7,4.1),(-10,1,4.6),(1,-2,2.6),(10,10,4.3),
                                (13,18,2.7),(20,-1,3.5),(28,14,2.7)]):
        flower(b,x,y,r*.94,j)

def lotus(b,n=1):
    for i in [3,-3,2,-2,1,-1,0]:
        a=i*.44
        x=sin(a)*20
        y=cos(a)*21
        c='e18b6a' if abs(i)>1 else 'f7be7f'
        b.leaf(i*1.35,-9,x,y,5.4,c,'ecc084',.41-abs(i)*.057)
        b.stroke([(i*1.35,-9),(i*1.35+x*.67,-9+y*.69)],.58,'924826',.45-abs(i)*.057)
    for d in (-1,1):
        b.stroke([(0,-11),(14*d,-9),(24*d,-3),(32*d,-3),(37*d,1)],1.56,LIGHT,.42)
        b.leaf(23*d,-4,12*d,-5,2.72,JADE,MINT,.3)
    b.dot(0,-8,3,3,GOLD,.52)
    if n>0:b.arc(0,1,16.,.14,pi-.14,.89,GOLD)

def current(b,sea):
    for j in range(3):
        h=-10+j*5
        pts=[(-38+i*3.5,h+sin(i*.58+j*.63)*1.73) for i in range(22)]
        b.stroke(pts,1.09,MINT if j%2 else GREEN,.06+j*.021,.14)
    if not sea:return
    for d in [-1,1]:
        # Paired fish curve into each other, each with a small forked tail.
        b.leaf(5*d,-3*d,-23*d,8*d,7.2,'d64938' if d>0 else '78bab0',
               'ffab52' if d>0 else CREAM,.32)
        b.leaf(4*d,-2*d,9*d,5*d,3.45,'d96454',LIGHT,.38)
        b.leaf(4*d,-2*d,5*d,-9*d,3.7,'d96454',SILK,.34)
        b.dot(-11*d,3*d,1.24,1.24,INK,.53)
        b.dot(-22*d,6*d,1.25,1.25,MINT,.23)
        b.arc(-26*d,8*d,2.3,0,tau,.5,SILK)

GREEN='70aa93'

def clouds(b,x,y,d,s=1):
    """Ruyi cloud with a tapered central curl and a thread of burnished gold."""
    path=[(0,0),(4,0),(6,1),(7,5),(10,7),(14,6),(15,4),(15,1),
          (13.8,.3),(11,1),(11.5,2.9),(13.1,2.5)]
    tail=[(14.4,3.6),(17,5),(20,4.4),(23,1),(28,.7),(35,-2)]
    for src in [path,tail,[(4,-2),(10,-1),(17,-2.6),(24,-3)]]:
        p=src
        for _ in range(2):
            p=[p[0]]+[line(a,q,u) for a,q in zip(p,p[1:]) for u in (.25,.75)]+[p[-1]]
        for k,c,h,w in [(0,'92572f',.16,2.14),(.51,'efbb65',.23,1.33)]:
            b.stroke([(x+d*u*s,y+(v+k)*s) for u,v in p],w*s,c,h)

def landscape(b,half,high,night=False,seed=319):
    """A sunlit mountain miniature with a cinnabar seal and distant boats."""
    rng=Random(seed)
    b.dot(.39*half,.5*high,.22*high,.22*high,'e86a40' if not night else LIGHT,.18,18)
    for j,c in enumerate(['9aafa0','5c8e89','326368','233d4e']):
        t=0
        cliffs=[]
        for i in range(18):
            x=half*(i/8.5-1)
            y=high*(.23-j*.18+.21*sin(x*.39+j*.92)+rng.uniform(-.15,.17))
            cliffs.append((x,y))
        for a,q in zip(cliffs,cliffs[1:]):
            b.wash([a,q,(q[0],-high),(a[0],-high)],c,.28+j*.13)
        b.stroke(cliffs,.54,CREAM,.35+j*.13)
    for j in range(7):
        x,y=rng.uniform(-.82,.7)*half,rng.uniform(-.94,-.64)*high
        b.stroke([(x,y),(x+1.4,y+.26),(x+4.3,y)],.51,'bad8b7',.83)
    for dx,dy in [(0,0),(4,2),(10,-1)]:
        b.stroke([(-9+dx,high*.58+dy),(-7+dx,high*.46+dy),(-4+dx,high*.59+dy)],.87,INK,.83)
    b.wash([(-half+2,high-2),(-half+5,high-2),(-half+5,high-5),(-half+2,high-5)],RED,.94)
def screen(m,x,y,z,w,h,ink,arched=False):
    """A framed enamel tablet with a shallow projecting eave."""
    m.box(x,y,z,w+3,h+2,3,BRONZE,mat='wood')
    m.box(x,y,z+1.64,w+1,h+.34,.68,GOLD,mat='gold')
    m.box(x,y,z+2.06,w,h,.54,CREAM if ink else SEA,mat='solid')
    if arched:
        for d in [-1,1]:
            a=x+d*(w/2+2)
            m.tube((a,y-h*.5-3,z),(a,y+h*.5+2,z),1.44,LAC,7,None,'wood')
            m.ell(a,y+h*.5+3,z,1.96,2.32,1.99,LIGHT,7,3,'gold')
            p0=None
            for j in range(10):
                u=j/9
                p=x+d*u*(w*.5+6),y+h*.5+1.37+3.*(1.-u)**3+3.4*u**6,z
                if p0:m.beam(p0,p,1.82,INK,6.,'roof')
                if p0:m.beam(step(p0,y=1.14),step(p,y=1.14),.81,GOLD,4.94,'gold')
                p0=p
    b=Brush(m,lambda u,v,e:(x+u,y+v,z+2.39+e),mirror=1 if int(x)%3 else -1)
    landscape(b,w*.5-1,h*.5-1,not ink,int(x*17))

def chain(m,path,r,c,end=None,mat='gold',n=6):
    end=r*.36 if end is None else end
    for j,(a,b) in enumerate(zip(path,path[1:])):
        k=(end-r)/(len(path)-1)
        m.tube(a,b,r+k*j,c,n,r+k*(j+1),mat)

def bell(m,p,s=1,silk=RED):
    x,y,z=p
    def q(t):return x,y-t*s,z
    for a,b,r,R,c,g in [(0,6,.39,.42,BRONZE,'gold'),(6,7,1.39,1.55,LIGHT,'gold'),
                        (7,10,1.12,2.74,SEA,'solid'),(10,11,3.,3.14,GOLD,'gold'),
                        (11,12,1.41,.69,BRONZE,'gold'),(12,18,.63,1.37,silk,'solid')]:
        m.tube(q(a),q(b),r*s,c,8,R*s,g)
    m.ell(*q(14),1.11*s,1.1*s,1.11*s,LIGHT,6,3,'gold')

def ceramic(m,p,kind,s=1):
    """Hand-thrown profile resting on a glazed, lead-flashed foot."""
    x,y,z=p
    def pt(u,h,v=0):return x+u*s,y+h*s,z+v*s
    def band(h,r,a,t,c,g='solid'):
        m.tube(pt(0,h),pt(0,a),r*s,c,14,t*s,g)
    band(-2,12.6,1.2,12.6,INK)
    band(1.2,12.71,2.37,11.2,GOLD,'gold')
    band(2.37,10.,4.,8.5,BRONZE)
    if kind=='tea':
        profile=[(4,6,SEA),(5,8,JADE),(9,11,JADE),(14,10,MINT),(17,7,SEA),
                 (17.8,8,LIGHT),(19.5,5.4,MINT),(20.8,1.47,SEA),(22,2.21,GOLD)]
        chain(m,[pt(-8,8),pt(-14,11),pt(-16,17),pt(-21,19)],3.48,JADE,.99,'solid',9)
        chain(m,[pt(7,14),pt(12,21),pt(18,21),pt(20,16),pt(17,11),pt(10,9)],1.6,GOLD,1.5)
        band(13.7,10.25,14.5,10.,GOLD,'gold')
        m.ell(*pt(0,22),2.4*s,2.23*s,2.3*s,GOLD,8,3,'gold')
    elif kind=='wine':
        profile=[(4,5,LAC),(5,8,RED),(8,10,'c5482b'),(14,10.41,'d66232'),
                (18,7.,'da6b32'),(20,3.8,RED),(21,3.42,BRONZE),(23,5.,'cb582e'),
                (26,6.2,'dc6932'),(29,5.48,'e48238'),(32,2.55,'ed944c'),
                (35,2.08,BRONZE),(36,3.24,GOLD),(37,2.78,LIGHT)]
        band(6.4,9.21,7.2,9.86,GOLD,'gold')
        band(19.4,5.2,21.4,4.88,SEA)
        chain(m,[pt(0,21,5),pt(-7,24,6),pt(-8,21,6),pt(-1,21,5),
                 pt(7,24,6),pt(8,21,6),pt(0,21,5)],.88,'e84a27',.94,'solid')
        for sign in [-1,1]:
            chain(m,[pt(0,20,5),pt(sign*8,17,8),pt(sign*14,14,6),pt(sign*17,9,5)],1.19,RED,.39,'solid')
        m.ell(*pt(0,21,6),1.8*s,1.8*s,1.62*s,LIGHT,7,3,'gold')
    elif kind=='kiln':
        profile=[(4,5,INK),(6,6.5,SEA),(11,9,CREAM),(15,9,'e2e3c9'),(19,5.1,CREAM),
                (23,3.16,JADE),(26,3.52,SEA),(27.6,5.8,'3a6268')]
        for j in range(4):
            a=j*1.7
            q=pt(5*cos(a),34+3*sin(a),3*sin(a))
            chain(m,[pt(0,24),q],.46,'4d6251',.36,'wood')
            m.ell(*q,2.58*s,2.45*s,2.4*s,RED if j%2 else LIGHT,6,3,'solid')
    else:
        profile=[(4,6,SEA),(6,6,GOLD),(7,10,BRONZE),(11,13,'548177'),
                 (15,13,'456462'),(15.8,14,GOLD),(17.3,14.4,LIGHT),
                 (18,11,SEA),(23,8,JADE),(25,4,GOLD),(26,1,LIGHT)]
        for d in [-1,1]:
            chain(m,[pt(11*d,11.),pt(17*d,13),pt(19*d,19),pt(15*d,19),pt(14*d,16)],1.41,GOLD,.97)
        m.ell(*pt(0,27),2.21*s,2.54*s,2.21*s,GOLD,7,3,'gold')
    for (a,r,_),(b,t,c) in zip(profile,profile[1:]):
        band(a,r,b,t,c,'gold' if c in (LIGHT,GOLD) else 'solid')
    for i in range(11):
        a=i*tau/11
        j=10.45 if kind=='wine' else 9.02 if kind=='kiln' else 13.01 if kind=='incense' else 10.82
        q=pt(j*cos(a),12 if kind!='tea' else 10.,j*sin(a))
        m.ell(*q,1.12*s,1.91*s,1.14*s,'335960' if kind=='kiln' else LIGHT,5,2,'gold')

def crane(m,p,d,s,lift=1):
    """A perched ceramic crane, wing feathers fanned in the round."""
    x,y,z=p
    def pt(u,h,v=0):return x+d*u*s,y+h*s,z+v*s
    def egg(u,h,v,r,q,t,c,mat='solid'):
        m.ell(*pt(u,h,v),r*s,q*s,t*s,c,9,4,mat)
    for a in [-1,1]:
        chain(m,[pt(2*a,-.6,a),pt(.9*a,5.,.8*a),pt(1.17*a,10.,.7*a)],.74*s,BRONZE,.54*s)
        chain(m,[pt(a*2-2,0.,a),pt(a*2+3,0.,a)],.54*s,GOLD)
    egg(-1,10,0,6.,3.5,3.3,CREAM)
    chain(m,[pt(2,10),pt(5.16,13),pt(4.7,17),pt(3.6,19),pt(4.2,22),pt(7.,23.)],
          2.3*s,CREAM,1.19*s,'solid',9)
    egg(7.3,23,0,2.6,2.2,2.,CREAM)
    egg(7.3,24.62,0,1.71,.9,1.38,'d5391f')
    chain(m,[pt(9,22.94),pt(16.41,21.76)],1.15*s,GOLD,0.)
    for side in (-1,1):
        egg(8.4,23,1.75*side,.46,.47,.54,INK)
        fan=[]
        for j in range(7):
            reach=7.+j*1.72
            height=10.5+lift*(16-j*2.)+.9*sin(j*1.3)
            a=pt(-1+j*.44,10.6,side)
            b=pt(-reach*.51,13.+lift*(4.-j*.6),side*5.7)
            tip=pt(-reach,height,side*(9.-j*.78))
            q=pt(-reach+1.,height-2.4,side*(7.4-j*.67))
            m.quad(a,b,tip,q,CREAM if j%2 else 'c5dbcc','solid')
            m.tri(a,q,b,'729a9a','solid')
            m.tri(q,tip,line(tip,b,.56),INK,'solid')
            if fan:
                u,v=fan[-1]
                m.quad(u,b,tip,v,'e8cf97' if j%2 else 'bfc6b8','solid')
                m.tri(u,b,pt(-1,11.,side*3.),'eadbbc','solid')
            fan.append((b,tip))
            chain(m,[b,tip],.34*s,'b58342',.13*s)
    for i in range(3):
        chain(m,[pt(-3,10,i-1),pt(-13-i*1.3,5.75+i*.63,(i-1)*3.)],1.36*s,INK,.36*s,'solid')

def arm(m,x,y,z,d,s=1):
    """Gilded cloud finial carrying a suspended chime."""
    p=(x,y,z)
    chain(m,[p,step(p,4*d*s,3*s),step(p,9*d*s,4*s),step(p,12*d*s,7*s),
             step(p,10*d*s,10*s),step(p,7*d*s,9*s)],1.74*s,GOLD,.71*s)
    m.ell(*step(p,8*d*s,8*s),1.54*s,1.47*s,1.56*s,MINT,7,3,'solid')
    bell(m,step(p,d*11*s,6*s,1.5*s),s)

def town_roof(m,x,y,z,w,d,h,key):
    lift=min(w*.12,h*.5,23.)
    # Keep the eave readable. Leave both ends of the scroll unpainted.
    b=roof(m,x,y,z,w,d,h,lift,True,s=min(w/175,d/110))
    if key=='tea':sprig(b,'tea')
    elif key=='incense':lotus(b)
    elif key=='wine':sheaf(b)
    elif key=='loom':current(b,True)
    elif key=='cloud':
        for side in [-1,1]:clouds(b,9*side,-9,side,.93)
    p=x,y+h+4.22,z
    if key in ('tea','wine','incense'):
        ceramic(m,p,key,.88 if key!='incense' else .81)
    for side in (-1,1):
        if x>1200 and side>0 or x<76 and side<0:continue
        q=x+side*(w*.5-3),y+lift,z+d*.5
        if key in ('tea','wine','incense'):arm(m,*q,side,.81)

def pagoda(m):
    m.group('WenxianPagoda')
    base=24.
    for j,(w,d,h,rise) in enumerate(((218,120,66,43),(162,88,46,36),(123,70,43,32),(86,57,39,34))):
        y=base+(5. if j else 10.5)+h+6.
        W,D=w+40.,d+37.
        lift=min(W*.12,rise*.5,23.)
        b=roof(m,568,y,203,W,D,rise,lift,True,s=W/195,dy=-D*.158)
        # Paired clouds, with enamel suns in the centre of each cornice.
        for sign in (-1,1):
            clouds(b,sign*12,0,sign,1.31)
            clouds(b,sign*46,3,sign,.68)
            p=(568+sign*W*.5,y+lift,203+D*.5)
            arm(m,*p,sign,1.-j*.083)
            if j>=2:
                m.ell(*step(p,x=-4*sign,y=.7),3.8,2.39,3.62,SEA,8,3,'solid')
                crane(m,step(p,x=-4*sign,y=2.3),-sign,.75 if j==3 else .59)
            # A jade and red suspended knot hanging from the golden spandrel.
            x=568+sign*(W*.5-12)
            anchor=(x,y-2+lift*(1.-24/W)**4,203+D*.5)
            chain(m,[anchor,step(anchor,y=-7)],.49,GOLD)
            knot=step(anchor,y=-10)
            for dy,c in [(0.,MINT),(-7.,RED)]:
                a=step(knot,y=dy)
                chain(m,[step(a,y=4),step(a,x=2.92),step(a,y=-4),step(a,x=-2.92),step(a,y=4)],.71,c,.63,'solid')
            bell(m,step(knot,y=-10.),.79)
        b.arc(0.,2.,7.8,-.22,pi+.22,.96,LIGHT)
        b.dot(0,2,4.61,4.61,BRONZE)
        b.dot(0,2,3.87,3.87,LIGHT,.33)
        b.stroke([(-14,-3),(-6,-2),(.21,-3),(4,-2.33),(13,-3)],1.4,MINT)
        base=y+rise*.58
    # Armillary sphere encircling the original finial.
    center=(568,y+rise+34,203)
    for k in (-1,1):
        def point(i):
            a=i*tau/36
            return step(center,13.*cos(a),13.*sin(a)*(.94 if k<0 else .46),k*5.*cos(a)+7*sin(a))
        for i in range(36):
            m.tube(point(i),point(i+1),.62,LIGHT,5,None,'gold')
            if (i+k)%9==0:m.ell(*point(i),1.43,1.41,1.4,JADE if i%2 else GOLD,7,3,'solid')

def oldtown(t):
    m=t.m
    group=m.current
    pagoda(m)
    for j,(x,w,d,key) in enumerate([(60,144,86,'tea'),(395,140,59,'wine'),(829,134,63,'incense')]):
        m.group('hide_river_house'+str(j))
        y=68. if j!=2 else 135.
        town_roof(m,x,y,632-d*.5,w+26,d+27,32.,key)
        if j==2:
            # Jade brackets on the lower awning of the double storey.
            for side in [-1,1]:
                q=x+side*(w-22)*.5,71.,643.
                arm(m,*q,side,.68)
            b=roof(m,x,68.,632-d*.5,w+22,d+22,25.,12.5,True,s=.82,dy=-15.)
            for side in [-1,1]:clouds(b,side*10,-2,side,1.62)
            # Over the upstairs central window. No overlap with the sign.
            screen(m,x,107.,624.45,23,15,True)
        # Painted rice paper in the outer panes, behind the red lanterns.
        bay=(w-12)/3.
        for side in [-1,1]:
            xx=x+side*bay
            screen(m,xx,29.5,624.,bay-12.,13.5,j!=1)
    m.group('hide_river_house3')
    b=roof(m,1294.,68.,599.,148.,93.,32.,16.,True,s=.73)
    current(b,True)
    # The old market already has fascia lettering and hanging signs.
    # Keep this dressing on its roof and inside the old town perimeter.
    for group_name,x,z,w,d,h,key in [('Teahouse',103,217,164,107,59,'cloud'),
        ('Bakery',275,229,129,101,55,'cloud'),('Weavery',1103,230,145,95,57,'loom'),
        ('Brewery',1262,217,119,94,52,'cloud')]:
        m.group(group_name)
        y=h+13
        rise=34 if w<160 else 41
        town_roof(m,x,y,z-d/2,w+28,d+28,rise,key)
        if x==275:
            # Ember-red glazed sunflower rosette on the bakery pediment.
            b=roof(m,x,y,z-d/2,w+28,d+28,rise,rise*.5,True,s=.66)
            for i in range(13):
                a=i*tau/13
                b.leaf(3*cos(a),3*sin(a),14*cos(a),14*sin(a),3.45,GOLD,LIGHT)
            b.dot(0,0,4,4,LAC,.35)
        if x==103:
            screen(m,x,y+rise+14.,z-d/2,44.,17.,True,True)
        elif x==1262:
            ceramic(m,(x,y+rise+4.,z-d/2),'wine',.53)
    m.group(group)

def swallow(m,x,y,z,d,scale):
    def pt(u,v,w=0):return x+u*d*scale,y+v*scale,z+w*scale
    m.ell(*pt(0,4),4*scale,2*scale,2.1*scale,INK,7,3,'solid')
    m.ell(*pt(3.4,5.6),1.81*scale,1.83*scale,1.8*scale,DARK,8,3,'solid')
    m.ell(*pt(1.9,3.2,1),2.54*scale,1.78*scale,1.4*scale,CREAM,7,3,'solid')
    chain(m,[pt(4.7,5.7),pt(7.4,6.1)],.61*scale,GOLD,0.)
    for side in (-1,1):
        chain(m,[pt(.8*side,0),pt(side,2.8)],.35*scale,BRONZE)
        m.ell(*pt(4.2,5.8,1.52*side),.31*scale,.31*scale,.31*scale,LIGHT,5,2,'gold')
        m.tri(pt(-2,4),pt(-4,5),pt(-11,3.5+side*2,side*4.3),'15273e','solid')
        m.tri(pt(2,4,side),pt(-4,5,side),pt(-6,11,side*8),'233447','solid')

def hamlet(v):
    m=v.m
    group=m.current
    for name,x,z,w,d,h,rise in [('hide_Ahe',268,205,155,99,21.6,46),
        ('hide_South',108,619,132,83,15.,39),('hide_Dyer',1175,234,122,81,21.6,39)]:
        m.group(name)
        y=72+h
        center=z-d*.5
        high=y+rise+6.4
        b=roof(m,x,y,center,w+41,d+40,rise,rise*.33,False,s=.91)
        if name=='hide_Ahe':
            # A red plum on the western slope with a handful of fallen petals.
            branch=roof(m,x-0.,y,center,w+41,d+40,rise,rise*.33,False,s=1.16,dy=-3.)
            sprig(branch)
            rng=Random(1764)
            for j in range(16):
                X=rng.uniform(-57.,62.)
                Y=rng.uniform(-28.,-17.)
                b.leaf(X,Y,rng.uniform(.94,2.1),1.51,.81,'cd714e','f8c9a6',.26)
            for side in [-1,1]:
                swallow(m,x+side*18.,high,center,-side,1.08)
                bell(m,(x+side*40.,y-3,z+20),.55,JADE)
            # Pale red silk knots, tied at the sill rather than the doorway.
            for side in [-1,1]:
                p=(x+side*w*.263,19+h,z+5.6)
                for i in [-1,1]:chain(m,[step(p,x=5*i),step(p,y=i*1.93),step(p,x=-5*i)],.7,RED)
                m.ell(*p,1.45,1.44,.9,LIGHT,6,3,'gold')
        elif name=='hide_Dyer':
            current(b,True)
            # The two open supports of a silk drying frame rest on the ridge.
            for s in [-1,1]:
                p=(x+s*22.,high-2,center)
                chain(m,[p,step(p,y=15)],1.13,BRONZE,1.02,'wood')
            chain(m,[(x-25,high+10,center),(x+25,high+10,center)],.89,BRONZE,.89,'wood')
            for i,c in enumerate(['2b636b','795586','4a7fa4','bc6958']):
                X=x+(i-1.5)*10
                for j in range(5):
                    def q(t,k):
                        return X+t*2.1,high+10.-k*(2.2+.24*i),center+k*1.82+sin(t*.94)*.37
                    for k in range(5):
                        m.quad(q(j-2.5,k),q(j-1.5,k),q(j-1.5,k+1),q(j-2.5,k+1),
                               c if k!=3 else LIGHT,'silk')
        else:
            ceramic(m,(x,high,center),'kiln',.74)
            for sign in (-1,1):clouds(b,sign*7,-8,sign,1.3)
            b.arc(0,4,10.,0,tau,1.24,GOLD)
            b.dot(0,4,8.1,8.1,'c95032',.16)
            b.leaf(-5,1,11,4,3.,LIGHT,CREAM,.37)
        # Two staggered dark cyan tails cast a narrow shadow onto the fascia.
        for sign in (-1,1):
            for k in range(4):
                xx=x+sign*(31+k*5.)
                p=xx,y-2.7,z+20.65
                m.tri(step(p,x=-1.8),step(p,x=1.8),step(p,y=-3.),JADE,'solid')
                m.ell(*step(p,y=-1.),.62,.73,.58,LIGHT,5,2,'gold')
    m.group('hide_Wangshan_Pavilion')
    # Gilt sun and a pair of perched white cranes, echoed by cloudwork.
    y=100.6
    for s in (-1,1):
        p=(951+s*75.,y+12.1,270.5)
        m.ell(*p,4.6,2.1,3.7,'285563',7,3,'roof')
        crane(m,step(p,y=1.41),-s,.87)
    b=roof(m,951,y,201,166,139,37,37*.47,False,s=.82,dy=-14.)
    for s in [-1,1]:clouds(b,s*15.,-3,s,1.56)
    b.arc(0,0,11.,-.45,pi+.62,1.42,LIGHT)
    b.dot(0.,0.,7.7,7.7,GOLD)
    b.dot(1.4,2.2,6.88,6.76,LIGHT,.22)
    # The mill is recognisable from across the brook by the carpenter's wheel.
    m.group('Millhouse')
    c=476,116,185
    for i in range(12):
        def pin(k,r):return step(c,r*cos(k*tau/12),r*sin(k*tau/12))
        m.beam(pin(i,11),pin(i+1,11),1.73,'a66036',2.8,'wood')
        m.beam(pin(i,2),pin(i,11),1.0,BRONZE,1.2,'wood')
        m.ell(*step(pin(i,11),z=1.48),.81,.81,.61,GOLD,5,2,'gold')
    m.tube(step(c,z=-2),step(c,z=2),3.16,GOLD,8,None,'gold')
    m.group(group)
