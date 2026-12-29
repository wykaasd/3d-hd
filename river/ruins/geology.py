"""Rock strata, sheltered cliff plants and erosion debris.

Coordinates are in the same world pixels as craft.py. All extra draws come
from a local Random at the feature's position. Nothing here consumes the
story map's random stream, changes its height field or edits a collision map.
"""
from math import sin,cos,pi,tau,hypot
from random import Random
from craft import hexcol
import numpy as np

def facet(model,points,color,weights,material='cliff'):
    # craft stores a per-vertex byte array, so the darker stone along the
    # fracture/intersection can be painted on the actual wall vertices.
    batch=model.parts[model.current,material]
    batch.emit(points,color)
    c=hexcol(color) if isinstance(color,str) else color
    batch.colors[-3*len(points):]=bytes(max(0,min(255,int(k*v))) for k in weights for v in c)

def mix(c,d,f):
    a,b=rgb(c),rgb(d)
    return tuple(int(v+f*(w-v)) for v,w in zip(a,b))
def rgb(c):return hexcol(c) if isinstance(c,str) else c
def tint(c,k):return tuple(min(255,int(v*k)) for v in rgb(c))
def move(a,x=0,y=0,z=0):return a[0]+x,a[1]+y,a[2]+z
def between(a,b,k):return tuple(x+(y-x)*k for x,y in zip(a,b))
def stream(x,y,z):
    return Random(835749 ^ int(x*7529) ^ int(z*12973) ^ int(y*4331))

# Cooler hues at the summit. Highlights are sparse so the lamps and hero
# remain the brightest shapes even at grazing angles.
FERN=('254f46','386845','4a8445','6a9849','8aae55','b5c969')
IVY=('214742','2d6659','47885f','6c9e5b','8faa65','adc477')
CLOUD=('233f51','215956','367972','549780','7cbaa0','acd2a7')

def vine(m,p,rng,height,k,cool=False):
    f,pick=rng.uniform,rng.choice
    col=CLOUD if cool else pick((IVY,FERN))
    n=max(4,int(height/(3.1*k)))
    x,y,z=p
    phase=f(0,tau)
    sway=f(-.075,.075)
    prev=p
    for i in range(n):
        t=(i+1)/n
        stem=(x+(sin(t*8+phase)+t*height*sway)*k,y-height*t,z+t*k*2.6)
        facet(m,[move(prev,x=-.42*k),move(prev,x=.4*k),move(stem,x=.28*k),move(stem,x=-.27*k)],
              col[0],[.91,.98,1.,.92],'leaf')
        a=k*f(1.2,2.6)*(1.-.32*t)
        if i%2:a=-a
        leaf=between(prev,stem,f(.04,.4))
        tip=move(leaf,x=a*1.31,y=-abs(a),z=1.62*k)
        mid=between(leaf,tip,.5)
        left,right=move(mid,y=abs(a)*.48,x=a*.31,z=-.32*k),move(mid,y=-abs(a)*.57,x=-a*.38,z=.3*k)
        col_id=pick((1,2,2,3,3,4))
        facet(m,[leaf,left,tip],col[col_id],[.78,1.,1.24],'leaf')
        m.tri(tip,right,leaf,col[col_id-1],'leaf')
        prev=stem

def fern(m,p,rng,s,cool=False):
    f,pick=rng.uniform,rng.choice
    col=CLOUD if cool else pick((FERN,IVY))
    for i in range(7):
        t=i*2.4
        u,v=cos(t),sin(t)
        w=f(1.01,1.67)*s
        h=f(3.3,7.6)*s
        end=move(p,x=u*h*1.3,y=h*f(.55,1.),z=v*h*1.1)
        a=move(p,x=u*h*.47,y=h*.72,z=v*h*.45)
        l,r=move(a,x=v*w,z=-u*w),move(a,x=-v*w,z=u*w)
        facet(m,[p,r,end,l],col[pick([2,3,3,4])],[.47,.89,1.31,1.08],'grass')

def moss(m,p,rng,w,d,cool=False):
    # Overhanging furry edge. Geometry wraps around the top and goes a little
    # way down the front of the stone so there is no coplanar decal.
    f,pick=rng.uniform,rng.choice
    col=CLOUD if cool else pick((FERN,IVY))
    h=min(3.1,w*.26)
    angle=f(0,pi)
    top=move(p,y=h)
    rim=[]
    for i in range(8):
        a=i*tau/8+angle
        q=move(p,x=cos(a)*w*f(.83,1.2),y=h*f(-.44,.31),z=sin(a)*d*f(.85,1.18))
        rim.append(q)
    for i in range(8):
        a,b=rim[i-1],rim[i]
        c=col[pick((2,2,3,3,4))]
        facet(m,[top,a,b],c,[1.22,.87,1.0],'grass')
        if a[2]<p[2] and b[2]<p[2]:continue
        bottom=move(between(a,b,.33),y=-f(.6,1.5)*h,z=-d*.22)
        facet(m,[a,b,bottom],c,[.86,.79,.37],'grass')

def splinter(m,p,rng,rad,color,high=False):
    # A chipped shard has one bright edge and a dark flank. Use the same
    # silhouette for the smallest scree chips as the large plates they shed.
    f=rng.uniform
    a=f(.0,pi)
    X=(cos(a),sin(a))
    def pt(u,z,h):return move(p,(u*X[0]-z*X[1])*rad,h*rad,(u*X[1]+z*X[0])*rad)
    h=f(.49,.91) if high else f(.19,.51)
    v=[pt(-1,-.22,-.07),pt(.38,-.7,-.14),pt(1,.1,-.12),pt(.21,.81,-.13),pt(-.74,.46,-.06)]
    q=pt(-.12,-.14,h)
    t=pt(.47,.01,h*.79)
    facet(m,[q,t,v[1],v[0]],color,[1.24,1.07,.66,.68])
    facet(m,[q,t,v[3],v[4]],color,[1.23,1.01,.58,.72])
    m.tri(v[0],q,v[4],tint(color,.87),'cliff')
    m.tri(v[1],v[2],t,tint(color,.77),'cliff')
    m.tri(v[2],v[3],t,tint(color,.81),'cliff')

def shelf(m,p,rng,w,h,d,c,cool=False,grow=.6):
    """Project a worn ledge. The back embeds deep inside its parent rock."""
    f=rng.uniform
    s=f(-.13,.13)
    profile=[(-1,-.64),(-.82,.36),(-.57,.82),(.12,1.),(.78,.73),(1.,.11),(.86,-.71)]
    ridges=[(a*f(.92,1.12),b*f(.89,1.09)) for a,b in profile]
    def ring(a,b,c):
        return [move(p,x=w*t*a,y=h*(c+s*t+f(-.044,.044)),z=d*v*b) for t,v in ridges]
    low=ring(.89,.52,-.86)
    outer=ring(1.,1.,-.21)
    top=ring(.93,.83,0.)
    for j in range(1,7):
        facet(m,[low[j-1],low[j],outer[j],outer[j-1]],tint(c,f(.76,1.04)),[.48,.56,.98,.85])
        facet(m,[outer[j-1],outer[j],top[j],top[j-1]],tint(c,f(.84,1.1)),[.91,.85,1.25,1.21])
    m.face(top,tint(c,1.23),'cliff')
    if rng.random()<grow:
        center=move(p,z=d*.49,y=.2)
        moss(m,center,rng,w*f(.46,.84),d*.59,cool)
        if rng.random()<.55:fern(m,move(center,y=1.3),rng,f(.56,1.07),cool)
        if w>7 and rng.random()<.58:
            a=rng.randrange(2,5)
            vine(m,move(outer[a],z=.33),rng,f(8,27),f(.65,1.02),cool)
    elif w>7:
        splinter(m,move(p,z=d*.36,y=.1),rng,f(1.7,3.2),tint(c,1.15))


def shard(m,p,rng,w,h,d,c,cool=False,dip=None,lean=None,plant=0.):
    """An exposed slab, part embedded, with a wedge broken out of its nose.
    The top lies on the bedding plane; the two sides follow a second joint.
    Height and width are independent, so these also make good hanging spurs.
    """
    f=rng.uniform
    if dip is None:dip=f(-.55,.55)
    if lean is None:lean=f(-.28,.28)
    dip=max(-.49*h/w,min(.49*h/w,dip))
    drift=max(-.88*w,min(.88*w,lean*h))
    a=f(-.73,.18)
    b=f(.24,.85)
    cut=f(.38,.89)
    profile=[(-1.,-.83),(-.94,f(.12,.81)),(a,1.),(b,f(.69,1.09)),(1.,f(-.14,.48)),(.68,-.91)]
    low,top,rim=[],[],[]
    for i,(u,v) in enumerate(profile):
        bevel=f(.02,.14) if i!=2 else f(.14,.38)
        height=dip*w*u+d*v*f(-.22,-.04)
        top.append(move(p,x=w*u*(1.-bevel),y=height,z=d*v*(1.-bevel)))
        rim.append(move(p,x=w*u,y=height-min(h*.31,bevel*(d+w)*.65),z=d*v))
        t=f(.85,1.04)
        low.append(move(p,x=w*u*cut+drift*t,y=height-t*h,z=d*(v*f(.43,.93)-.17)))
    # Scratch through the stained crust on one edge. Keep other broad
    # faces quiet, with much darker vertex colours at the buried foot.
    k=rng.choice([1,2,3])
    for i in range(6):
        a,b=rim[i],rim[i-1]
        u,v=low[i],low[i-1]
        col=tint(c,f(.87,1.1))
        facet(m,[u,v,b,a],col,[.58,.48,.94,1.04])
        facet(m,[a,b,top[i-1],top[i]],col,[.94,.89,1.19,1.3])
        if i==k:
            edge=between(a,b,f(.27,.72))
            split=move(between(edge,between(u,v,.62),.64),z=.44)
            facet(m,[edge,move(edge,x=min(w*.18,2.6)),split],col,[.38,.54,.8])
            facet(m,[edge,split,move(split,x=-.7)],col,[1.22,.93,.98])
    m.face(top[::-1],mix(tint(c,1.24),'9cac8a' if not cool else '8fb3b5',.31),'cliff')
    m.face(low,tint(c,.65),'cliff')
    if rng.random()>=plant:return
    q=between(top[k],top[k+1],f(.25,.73))
    q=move(q,y=.24,z=-d*.25)
    s=min(1.3,w*.115)
    moss(m,q,rng,min(w*.67,7.1),min(d*.43,5.),cool)
    if rng.random()<.7:fern(m,q,rng,s*f(.62,1.17),cool)
    if rng.random()<.57:
        vine(m,move(rim[k+1],z=.35),rng,f(11.,38.),s*f(.68,1.08),cool)

def strata(m,x,z,rings,c,level=2,cool=False,cap=True,air=False):
    """Relief cut by steep joints and dipping fractures.

    Retain the original base and summit perimeter. Each vertical joint stays
    in the same rock mass over several levels, but a cross-cut can end inside
    a face. Only projecting slabs have a light lip and cast a dark contact.
    """
    first,last=rings[0],rings[-1]
    floors=[sum(v[1] for v in ring)/len(ring) for ring in rings]
    rng=stream(x,floors[0],z)
    pick,f,coin=rng.choice,rng.uniform,rng.random
    bottom,top=floors[0],floors[-1]
    height=top-bottom
    width=max(hypot(p[0]-x,p[2]-z) for p in first+last)
    n=len(first)
    if level==0:
        # A broken crown on a much longer flank. Keep distant ranges pale.
        low=first
        slant=f(-.34,.31)*width
        for t in (f(.49,.69),f(.8,.92),1.):
            row=[]
            for j,(a,b) in enumerate(zip(first,last)):
                dx=f(-.23,.13)*width
                ty=f(-.055,.095)*height
                dz=f(-.13,.09)*width
                row.append(move(between(a,b,t),x=dx+slant*t,y=ty,z=dz))
            for j in range(n):
                facet(m,[low[j-1],low[j],row[j],row[j-1]],tint(c,f(.87,1.07)),
                      [.74+.14*t,.68+.21*t,.89+.23*t,.97+.18*t])
            low=row
        peak=move((x,top,z),slant+f(-.31,.27)*width,f(.04,.18)*height,f(-.24,.24)*width)
        for i in range(n):facet(m,[low[i-1],low[i],peak],c,[.95,1.04,1.18])
        return

    scale=min(width*.18,16.,height*.19)
    if air:scale=min(10.,scale)
    # Adjacent crags share the direction of the fault. The twist tapers
    # back to zero at the walkable shelf and the tip of the floating island.
    dip=.31*sin(.014*x+.009*z)+.16*cos(.028*z)+f(-.15,.16)
    lean=f(-.33,.33) if air else .22*sin(.019*x)+f(-.12,.12)
    cycle=f(0,tau)
    warm='888679' if not cool else '70838d'
    cold='334f59' if not cool else '2b476b'
    stone=mix(c,cold,.11)
    columns=[]
    for i in range(n):
        gap=hypot(first[i][0]-first[i-1][0],first[i][2]-first[i-1][2])
        count=min(4,max(1,round(gap/22))) if level==2 and not air else 1
        for j in range(count):
            t=0. if j==0 else (j+f(-.23,.23))/count
            chain=[between(r[i-1],r[i],t) for r in rings]
            dx,dz=chain[0][0]-x,chain[0][2]-z
            mag=hypot(dx,dz) or 1.
            split=f(-1.21,-.63) if coin()<.26 else f(-.33,.88)
            columns.append((chain,dx/mag,dz/mag,split,f(.86,1.09)))
    n=len(columns)
    count=2 if air or level<2 else max(3,min(6,round(height/54)))
    # Sparse break elevations, each plane terminating at a different joint.
    ts=[0.]+[(k+f(-.23,.23))/count for k in range(1,count)]+[1.]
    low=[v[0][0] for v in columns]
    tone=[1.]*n
    for k,(a,b) in enumerate(zip(ts,ts[1:])):
        y=bottom+b*height
        q=1
        while q<len(floors)-1 and y>floors[q]:q+=1
        part=(y-floors[q-1])/max(.001,floors[q]-floors[q-1])
        row=[]
        weather=[]
        offset=f(-.6,.6)
        for i,(chain,u,v,joint,shade) in enumerate(columns):
            p=between(chain[q-1],chain[q],part)
            if b==1.:
                row.append(chain[-1])
                weather.append(1.)
                continue
            # Large coherent breaks carry through neighbouring segments.
            sx,sz=p[0]-x,p[2]-z
            twist=sin(cycle+.041*sx+.017*sz+offset)
            height_bias=(sx*dip+sz*.14+joint*scale*.33+twist*scale)
            bound=height*.22*sin(pi*b)
            dy=max(-bound,min(bound,height_bias))+f(-.07,.07)*height/count
            rise=max(low[i][1]+2.,min(chain[-1][1]-2.,p[1]+dy))
            radial=scale*(joint+twist*.66+f(-.26,.25))
            row.append((p[0]+u*radial+lean*scale*2.,rise,p[2]+v*radial))
            weather.append(.94+.13*joint)
        for i,(_,ux,uz,joint,shade) in enumerate(columns):
            A,B=low[i-1],low[i]
            C,D=row[i],row[i-1]
            front=uz+columns[i-1][2]>.06
            lit=.5+.5*sin(.039*C[0]-.014*C[1]+cycle)
            body=mix(stone,warm,.38*lit)
            c0=tint(body,shade*f(.94,1.04)*(.79+.21*b))
            c1=mix(c0,cold,.27 if B[1]<22. else .11)
            # Planes split diagonally instead of painting a dark belt around
            # each contour. The thickness of a broken seam tapers to zero.
            l,r=tone[i-1],tone[i]
            t,s=weather[i],weather[i-1]
            if not front or level==1:
                facet(m,[A,B,C,D],c0,[l*.86,r*.91,t,s])
                continue
            jointed=coin()<.41
            if jointed:
                # Cut into an edge without moving its neighbours. X and Y
                # stay barycentric, so even a deep chip cannot open a hole.
                P=between(B,C,f(.21,.74))
                Q=move(between(P,D,f(.15,.55)),z=-scale*f(.31,.64))
                facet(m,[A,B,Q],c1,[l*.91,r*.85,.76])
                facet(m,[B,C,Q],c0,[r*.92,t,.56])
                facet(m,[C,D,Q],c0,[t*1.1,s*1.07,.92])
                facet(m,[D,A,Q],c0,[s,l*.92,1.16])
            else:
                facet(m,[A,B,C],c1,[l*.89,r*.95,t])
                facet(m,[A,C,D],c0,[l*.91,t*1.03,s*1.07])
            if coin()<.44:
                # A vein crossing the joint. Its two roots coincide with
                # the mesh edge; a broken lower end stands slightly proud.
                U=move(between(A,D,f(.07,.34)),z=.17)
                V=move(between(A,D,f(.57,.97)),z=.24)
                W=move(between(U,V,.56),x=f(.64,1.95),z=.41)
                facet(m,[U,V,W],c1,[.83,.6,.38])
                m.tri(V,W,move(W,x=.53),tint(c0,1.24),'cliff')
            if coin()<.15 and uz>.1 and (cool or not 343<D[0]<605):
                loc=between(A,D,f(.34,.73))
                if not cool and loc[1]<1.:continue
                w=f(.74,1.71)*scale
                h=f(1.16,4.1)*scale
                shard(m,move(loc,z=-1.),rng,w,h,scale*f(.68,1.4),c0,cool,dip,lean,.37)
        low,tone=row,weather
    if cap:
        m.face(low,mix(stone,'629268' if not cool else '578391',.54),'cliff')

def breakstone(m,x,y,z,middle,cap,c,growth=0):
    """Small projecting facets under the crest of the original boulders."""
    rng=stream(x,y,z)
    f=rng.uniform
    n=len(middle)
    for i in range(n):
        a,b=middle[i-1],middle[i]
        A,B=cap[i-1],cap[i]
        if a[2]+b[2]<z*2 or rng.random()<.38:continue
        p=between(a,A,f(.22,.57))
        q=between(b,B,f(.22,.5))
        lip=move(between(p,q,f(.2,.8)),y=f(1.7,4.),z=f(.23,2.4))
        foot=move(lip,y=f(-3.8,-1.),z=-.55)
        m.tri(p,q,lip,tint(c,1.18),'cliff')
        m.tri(p,q,foot,tint(c,.61),'cliff')
        if rng.random()<growth*.61:
            moss(m,between(A,B,.46),rng,f(3.4,8.4),f(2.8,5.5))
            if rng.random()<.26:vine(m,lip,rng,f(8.4,22.),f(.58,.93))


def mountain_crown(m,x,y,z,r,depth,pal,near,needle=False,light=0):
    # Low asymmetric crowns for the windswept pine, with a fine fan along
    # the sunward rim. Reuse the same leaf language as the lowland towns.
    from orchard import crown
    key={'elm':'tea','maple':'red','copper':'red','ice':'jade','teal':'jade'}.get(pal,pal)
    quality=1 if near else 0
    h=r*(.53 if needle else .82)
    first=len(m.parts[m.current,'leaf'].colors)
    rng=stream(x,y,z)
    if near and pal in ('gold','maple','red','ice','teal','copper') and r>=15.3:
        quality=2
    crown(m,x,y,z,r*1.02,h,depth,key,quality,light)
    if near and r>=11.:
        phase=rng.uniform(0,tau)
        for i in range(3):
            a=phase+2.18*i
            w=r*rng.uniform(.41,.64)
            center=move((x,y,z),cos(a)*r*.63,h*rng.uniform(-.2,.59),sin(a)*depth*.61)
            crown(m,*center,w,h*.62,w*.83,key,0 if (quality>1 or i==0) else -1,light)
        crown(m,x-r*.14,y+h*.65,z-.12*r,r*.61,h*.59,depth*.57,key,0,light+1)
    if pal in ('ice','teal','copper'):
        # Keep the highland frost and autumn tones of these two regions.
        batch=m.parts[m.current,'leaf']
        colors=np.frombuffer(batch.colors,dtype='u1',offset=first).reshape((-1,3))
        tint={'teal':(.77,1.07,1.29),'ice':(1.19,1.24,1.52),'copper':(.97,.73,1.07)}[pal]
        offset={'teal':(0,3,11),'ice':(12,26,33),'copper':(5,-2,9)}[pal]
        colors[:]=np.clip(colors*tint+offset,0,255).astype('uint8')


def cliff_depth(model):
    """Sample the exposed face along +Z. Restrict decoration to rock actually
    visible from the lake, not the many hidden interior column surfaces."""
    triangles=[]
    for (group,mat),b in model.parts.items():
        if mat!='cliff':continue
        pts=np.frombuffer(b.pts,dtype='f4').reshape(-1,3)
        faces=np.frombuffer(b.faces,dtype='i4').reshape(-1,3)
        tri=pts[faces]
        triangles.append(tri[(tri[:,:,2].min(1)<318)&(tri[:,:,2].max(1)>12)&(tri[:,:,1].max(1)>4)])
    tris=np.concatenate(triangles)
    x0,y0,z0=tris[:,0].T
    x1,y1,z1=tris[:,1].T
    x2,y2,z2=tris[:,2].T
    den=(y1-y2)*(x0-x2)+(x2-x1)*(y0-y2)
    den=np.where(abs(den)<.0001,np.nan,den)
    U=(y1-y2)/den
    V=(x2-x1)/den
    S=(y2-y0)/den
    T=(x0-x2)/den
    def sample(x,y,limit):
        u=U*(x-x2)+V*(y-y2)
        v=S*(x-x2)+T*(y-y2)
        w=1.-u-v
        z=u*z0+v*z1+w*z2
        candidates=z[(u>=0)&(v>=0)&(w>=0)&(z<limit)]
        return float(candidates.max()) if len(candidates) else -100
    return sample

def old_pine(m,p,rng,scale):
    # Horizontal wind-flagged mountain pine. Root wedged into a split slab.
    from orchard import crown
    f=rng.uniform
    s=scale
    k=rng.choice((-1,1))*s
    a=move(p,3*k,9*s,8*s)
    b=move(p,14*k,15*s,10*s)
    c=move(p,16*k,26*s,11*s)
    d=move(p,23*k,32*s,10*s)
    for i,(q,t) in enumerate(zip((p,a,b,c),(a,b,c,d))):
        m.tube(q,t,(2.5-i*.42)*s,'45312e',5,(2.-i*.41)*s,'wood')
    for i in range(5):
        t=(i+.16)*.21
        start=between(a,b,t*2) if t<.5 else between(b,c,(t-.5)*2)
        side=1 if i%2==0 else -1
        route=f(7,15)
        knot=move(start,side*k*route,f(-1.,2.)*s,3.*s)
        end=move(knot,k*f(3.,7.)*side,s*f(3.,7.),s*3.)
        m.tube(start,knot,s*1.23,'503d33',5,s*.89,'wood')
        m.tube(knot,end,s*.9,'51452c',4,s*.44,'wood')
        crown(m,*end,s*11.,s*3.9,s*8.,'pine',0,0)
    crown(m,*d,s*13.,s*4.35,s*8.,'pine',1,1)

def colony(m,p,rng,r,cool=False):
    """A single patch of rooted ivy. Offshoots share a crooked woody stem."""
    f=rng.uniform
    sign=rng.choice([-1,1])
    q=p
    # Adhesion roots are close to the damp rock, shoots turn towards light.
    for i in range(6):
        a=i/6.
        tip=move(q,x=sign*r*f(.56,1.57),y=r*f(-2.74,-.82),z=r*f(-.37,.78))
        m.tube(q,tip,r*(.82-.47*a),'56472e' if not cool else '384653',4,r*(.71-.52*a),'wood')
        if i in (0,1,3,5):
            moss(m,tip,rng,f(2.51,5.38)*r,f(1.44,3.27)*r,cool)
            branch=move(tip,x=sign*f(-3.,4.)*r,y=-1.,z=r)
            m.beam(tip,branch,.46*r,'35422f',mat='wood')
            vine(m,branch,rng,f(10.,35.)*r,r*f(.68,1.03),cool)
            if i==1:fern(m,tip,rng,1.1*r,cool)
        q=tip

def pendants(m,x,y,z,w,d,c):
    """Basalt in an unsupported cliff breaks back towards the keel.
    Vary the joint lengths in families around each island, not in rings.
    """
    rng=stream(x,y,z)
    f=rng.uniform
    lean=.3*sin(.026*x+.015*z)
    dip=.56*cos(.036*x-.01*z)
    crown=(x,y+f(21.,31.),z)
    height=f(35.,60.)+14.*sin(.048*x+.039*z)
    shard(m,crown,rng,w*f(.73,1.15),height,d*1.1,c,True,dip,lean)
    # One edge is fretted away leaving a sliver that echoes the parent rock.
    if rng.random()<.61:
        q=move(crown,w*f(-.88,.91),-height*f(.24,.55),d*.42)
        shard(m,q,rng,w*f(.34,.66),height*f(.39,.83),d*.69,tint(c,1.23),True,dip,lean)
    if rng.random()<.28:
        toe=move(crown,lean*height*.78,-height*.87,d*.22)
        splinter(m,toe,rng,min(w,d)*.54,tint(c,.98),True)

def summit(m,x,y,z,r,water):
    """Expose the rock supporting a spring pine or a pagoda.
    The stream starts a little behind the rim and clears its front face.
    """
    rng=stream(x,y,z)
    f=rng.uniform
    edge=(x,y-2.,z-r*.22 if water else z)
    dip=f(-.09,.09)
    shard(m,edge,rng,r*.51,r*1.21,r*(.34 if water else .52),'4d7284',True,dip,.09)
    for side in (-1,1):
        base=move(edge,x=side*.39*r,y=f(-4.,1.),z=r*(.23 if water else .31))
        shard(m,base,rng,.18*r,r*.7,.23*r,'54777b',True,dip,.16*side,.94)
        for j in range(3):
            q=move(base,f(-.13,.13)*r,.24,f(-.14,.14)*r)
            splinter(m,q,rng,f(1.4,4.9),'6e9992',True)
        if water or side==1:
            colony(m,move(base,x=r*.06,y=1.,z=r*.15),rng,f(.73,1.17),True)
    if water:
        root=move(edge,x=-r*.27,z=.1*r)
        for i in range(4):
            a=i*tau/4
            q=move(root,cos(a)*r*.17,-1.,sin(a)*r*.17)
            t=move(q,x=cos(a)*r*.08,y=-5.,z=sin(a)*r*.07)
            m.tube(root,q,1.4,'503a36',5,1.,'wood')
            m.tube(q,t,1.,'503a36',5,.28,'wood')
            moss(m,q,rng,5.,3.7,True)
            fern(m,move(q,y=.5),rng,.85,True)

def gorge(r):
    m=r.m
    depth=cliff_depth(m)
    m.group('hide_cliff_spurs')
    rng=Random(57181)
    f,pick,coin=rng.uniform,rng.choice,rng.random
    colors=['557073','576965','52636a','46636a','6a7972','4d6462','5f7673','455d60']
    def test_spot(x,y):
        if 395<x<594 or 359<x<392:return None
        limit=295
        if x<247:limit=173 if 83<x<230 else 231
        if 921<x<1102:limit=182
        if 784<x<930:limit=246
        z=depth(x,y,limit)
        if z<42 or (x<262 and y<142):return None
        if y<124 and r.dist(x,z)<30:return None
        return (x,y,z)
    # The same dip links the eroded struts in each outcrop. Bare walls
    # between them are as important as the recesses where damp plants grow.
    patches=[(87,187,37),(184,237,69),(234,177,45),(304,135,56),(325,74,49),
             (625,117,62),(677,62,59),(771,157,63),(804,71,48),(837,36,61),
             (895,167,41),(990,191,51),(1133,99,88),(1203,182,53)]
    for index,(ox,oy,rad) in enumerate(patches):
        dip=.35*sin(.014*ox+.009*oy)+f(-.18,.18)
        lean=f(-.29,.31)
        warm=pick(('78766a','928878','6d8085','7f8680'))
        for i in range(10):
            x=ox+f(-rad,rad)
            y=oy+f(-rad*.54,rad*.69)+dip*(x-ox)
            p=test_spot(x,y)
            if p is None:continue
            w=f(6.,14.) if i%3 else f(15.,30.)
            h=f(14.,36.) if i%3 else f(28.,76.)
            d=min(21.,w*f(.66,1.09))
            c=mix(pick(colors),warm,f(.12,.48))
            shard(m,move(p,z=-1.),rng,w,h,d,c,False,dip,lean,.21)
            # A second fracture, recessed and offset down-dip.
            if not i%3:
                q=move(p,x=w*.44,y=-h*.23,z=d*.58)
                shard(m,q,rng,w*.67,h*.76,d*.62,tint(c,1.06),False,dip,lean,.14)
                for j in range(rng.randrange(2,5)):
                    k=f(-.48,.57)
                    l=move(p,x=w*k,y=dip*k*w-1.4,z=d*f(.14,.56))
                    splinter(m,l,rng,f(1.4,4.7),tint(c,1.01))
            if i%4==1 and index not in (2,4,8,11):
                q=move(p,z=d*.71,y=-d*.1)
                moss(m,q,rng,w*.55,d*.42)
                fern(m,q,rng,f(.72,1.13))
                colony(m,move(q,z=d*.18),rng,f(.67,1.24))
    for x,y,s in [(104,217,.73),(271,164,.92),(307,108,1.06),(612,101,.75),
                 (679,62,1.19),(726,144,1.07),(881,49,.67),(1141,173,1.15),(1188,115,.95)]:
        p=test_spot(x,y)
        if p is None:continue
        shard(m,p,rng,16.4*s,24.6*s,14.*s,pick(colors),plant=.86)
        old_pine(m,move(p,y=-1.7,z=s*4),rng,s)
    # The waterline is a different material break from a hillside fracture.
    # Use squat slabs with damp dark undersides and pale gravel at the foot.
    m.group('erosion_toes')
    for x in range(270,1190,9):
        if 354<x<588:continue
        y=f(2,6)
        p=test_spot(x,y)
        if not p:continue
        if r.dist(x,p[2]+12)<25:continue
        w=f(8,23)
        c=pick(colors)
        shard(m,move(p,y=f(0,9)),rng,w,f(13.,26.),w*f(.6,1.),c,plant=.32)
        for k in range(4):
            v=move(p,f(-w,w),.4-y,f(.53,1.63)*w)
            splinter(m,v,rng,f(2,8),c,True)
    # Small clumps, not a uniform scattering over the open footpath.
    m.group('bank_scree')
    for _ in range(3200):
        x=f(112.,1212.)
        z=f(314.,919.)
        if r.dist(x,z)<.88 or r.dist(x,z)>28 or r.reserved(x,z) or r.dry(x,z)<5:continue
        y=r.g(x,z)
        if abs(r.g(x+4,z)-y)>3. or abs(r.g(x,z+4)-y)>3.:continue
        p=(x,y-.46,z)
        c=pick(('6b695b','777b60','949171','777d76','939178','737b6b'))
        for k in range(4):
            a=x+f(-4,4)
            b=z+f(-5,5)
            splinter(m,(a,r.g(a,b)-.43,b),rng,f(1.2,4.8),c,True)
        if coin()<.72:fern(m,p,rng,f(.54,1.13))
        if coin()<.31:moss(m,p,rng,f(2.,5.6),f(1.6,4.3))

def gardens(r):
    """Plants colonise cracks under the paving and spill over the brink."""
    m=r.m
    m.group('hide_cascade_plants')
    rng=Random(89256)
    f,coin=rng.uniform,rng.random
    for key,(x,z,rx,rz,angle) in r.plots.items():
        for i in range(22):
            t=tau*(i+f(-.2,.2))/22
            X,Z=r.contour(key,t,.978)
            if r.blocked_at(X,Z,9) or coin()<.26:continue
            Y=r.base(Z)
            p=X,Y+.29,Z
            if coin()<.72:fern(m,p,rng,f(.71,1.43),True)
            if coin()<.78:moss(m,p,rng,f(2.2,5.7),f(1.62,3.8),True)
            if Z<z-8:continue
            if coin()<.36:continue
            q=move(p,4*cos(t),-6.6,4*sin(t))
            w=f(4.9,10.2)
            shard(m,q,rng,w,w*f(1.4,2.7),w*.84,'486478',True,plant=.38)
            if sin(t*3+angle*6)>.08:
                colony(m,move(q,z=w*.77),rng,f(.56,.94),True)

def carve_watercourse(model):
    """Maintain an open slot for the thin east cascade. The old backdrop
    projected through this stream and left only a vertical white fragment."""
    for (key,kind),part in model.parts.items():
        if key not in ('peaks_0','spray_crags','cliff_gardens'):continue
        if kind not in ('cliff','leaf','grass','stone'):continue
        points=np.frombuffer(part.pts,dtype='<f4').reshape(-1,3)
        x,y,z=points.T
        reach=np.clip((63.-abs(x-563.))/38.,0.,1.)
        weight=reach*reach*(3.-2.*reach)
        low=np.clip((y+6.)/35.,0.,1.)
        bank=264.-.098*y
        over=np.maximum(.0,z-bank)
        z-=over*weight*low*.91

def chisel(m):
    """Finish the two voids after placing the cliff plants so that leaves,
    stems and their attachment points follow the same exposed rock."""
    for (key,mat),part in m.parts.items():
        if key not in ('peaks_0','hide_cliff_spurs','spray_crags','hide_hollow_oak'):continue
        if mat not in ('cliff','leaf','grass','wood'):continue
        if key=='hide_hollow_oak' and mat not in ('cliff','grass'):continue
        points=np.frombuffer(part.pts,dtype='<f4').reshape(-1,3)
        x,y,z=points.T
        if key!='spray_crags':
            # The tiled eaves span 114 pixels, the prayer drum needs a
            # narrower alcove below. Exclude the driftwood and architecture.
            side=np.clip((119.-abs(x-156.))/58.,0.,1.)
            if key=='hide_hollow_oak':
                rise=np.clip((y-149.)/23.,0.,1.)
                side*=rise
            else:
                side*=np.clip((y-70.)/31.,0.,1.)
            dome=np.clip((y-211.)/48.,0.,1.)
            wall=141.+4.*np.cos(.13*x)+5.*np.sin(.112*y)+49.*dome
            if key=='hide_cliff_spurs':
                # Translate each clump with its ledge. Flattening all the
                # vertices at the cut plane would flatten the foliage too.
                z-=np.clip((z-60.)/90.,0.,1.)*72.*side
            else:
                z-=np.maximum(z-wall,0.)*.98*side
        if key!='hide_hollow_oak':
            # Leave the rising curtain clear of the backdrop even at the
            # eastern bend. The banks project forward lower down the cliff.
            side=np.clip((95.-abs(x-464.))/29.,0.,1.)
            side*=np.clip((y-31.)/53.,0.,1.)
            bed=227.+.225*np.maximum(199.-y,0.)+1.82*np.sin(.173*x)
            z-=np.maximum(z-bed,0.)*side
        del points,x,y,z

    # Natural buttress between the eastern corner eave and a pine root.
    m.group('hide_cliff_spurs')
    rng=Random(84019)
    for x,y,z,w,h,d in [(241,175,185,18,69,15),(227,152,172,14,47,18),
                        (252,166,190,13,56,16),(236,146,191,10,42,13)]:
        shard(m,(x,y,z),rng,w,h,d,'586c6e',False,.31,.16,.55)
        for _ in range(4):
            k=rng.uniform(-.64,.46)
            splinter(m,(x+w*k,y+k*w*.31-.41,z+2.),rng,rng.uniform(1.4,4.2),'687978')
    colony(m,(235.,172.,196.),rng,.91)

def spillway(m):
    """Anchor both curtains at a deeply shadowed notch in the stone."""
    m.group('spray_crags')
    rng=Random(51511)
    for x,y,z,w in [(562,156,242,15),(464,196,237,54)]:
        for side in (-1,1):
            toe=(x+side*(w+8),y-4,z+4.)
            shelf(m,toe,rng,13.,19.,13.,'445c62',False,.91)
            lip=move(toe,x=side*3,y=3,z=-1)
            moss(m,lip,rng,13.,8.)
            fern(m,move(lip,y=1),rng,.84)
            vine(m,move(toe,x=side*3,z=11.),rng,17.,.82)
        for j in range(3 if w<20 else 6):
            n=3 if w<20 else 6
            center=(x+2.*w*((j+.5)/n-.5),y+8.+rng.uniform(.2,2.),z)
            shelf(m,center,rng,2*w/n,8.,10.,'354848',False,.84)
    # Ragged wet shoulders mark the outlets and frame the plume.
    for x,y,z,w,d,tilt in [(355,173,241,17,14,.33),(395,183,235,10,12,-.41),
                           (403,190,232,11,13,.47),(530,195,235,14,18,-.46),
                           (539,171,240,12,15,.29),(590,166,241,17,18,-.34)]:
        p=x,y,z
        shard(m,p,rng,w,w*2.63,d,'4a6064',False,tilt,-tilt*.4,.69)
        if x in (355,530,590):
            colony(m,move(p,y=-1.,z=d*.78),rng,.97)
    for x,y,z in [(410,196,238),(474,204,236),(521,195,237),(378,174,238)]:
        q=x,y,z
        shard(m,q,rng,12.,15.,6.4,'32494d',False,.15,.12,.65)
        moss(m,move(q,z=1.7),rng,8.,5.4)
        fern(m,move(q,y=1.,z=1.4),rng,.94)
