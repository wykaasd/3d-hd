"""Blender 4.5+ | blender -b --factory-startup -P blender/trails.py

The five places are batched by craft and location. Distances are metres in
Godot space (X east, Y up, Z south). The two layout files remain read-only.
Vertex pigment is sRGB artist input. UV0 follows the workpiece and UV1.x
selects the material finish. No generated textures or character geometry.
"""
import bpy
from pathlib import Path
from mathutils import Vector
from math import cos, sin, tau, pi, ceil, sqrt
import json
import random

ROOT = Path(__file__).resolve().parents[1]
def document(name):
    return json.loads((ROOT / 'trails' / name).read_text('utf8'))

farm, port, mill = document('world.json'), document('wharf/world.json'), document('mill.json')
rand = random.Random(64189)
R, choose = rand.uniform, rand.choice
X, Y, Z = [Vector(p) for p in ((1,0,0),(0,1,0),(0,0,1))]
def P(x,y,z):
    return Vector((x,y,z))
def axis(p):
    return (p.x,-p.z,p.y)
def tint(h,k=1):
    if isinstance(h,str):
        h = [int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple(min(1,x*k) for x in h)
def cross(a):
    return X*cos(a)+Z*sin(a)

WOOD, STONE, EARTH, BRASS, PAPER, SILK, LEAF, GRASS, PETAL, WATER = range(10)
CEDAR, TEA, EDGE, CUT, CORK = '975f40','704231','593425','bd885a','d9b481'
RED, INK, GOLD, JADE, ROPE = 'b6432b','283d41','dda04b','36736f','c3a068'
MOSS, SLATE, LIGHT, COAL = '78835b','8b8b7c','b8b49c','62655c'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.unit_settings.scale_length=1
paint=bpy.data.materials.new("Mineral and lacquer")
paint.use_nodes=True
paint.use_backface_culling=False
ink=paint.node_tree.nodes.new('ShaderNodeVertexColor')
ink.layer_name='Pigment'
ink.location=(-420,195)
brush=paint.node_tree.nodes.get('Principled BSDF')
paint.node_tree.links.new(ink.outputs['Color'],brush.inputs['Base Color'])
brush.inputs['Roughness'].default_value=.85
groups={}
export=[]
class Batch:
    def __init__(self, name, pivot=None):
        self.name,self.pivot=name,pivot
        self.v,self.f,self.colors,self.uv,self.finish=[],[],[],[],[]
    def face(self, pts, c, kind=WOOD, normal=None, uv=None):
        pts=list(pts)
        n=(pts[1]-pts[0]).cross(pts[-1]-pts[0])
        if n.length_squared<1e-15:return
        if normal is not None and n.dot(normal)<0:
            pts.reverse()
            if uv is not None:uv=list(reversed(uv))
            n=-n
        if uv is None:
            d=max((b-a for a,b in zip(pts,pts[1:]+[pts[0]])),key=lambda p:p.length_squared).normalized()
            v=n.normalized().cross(d)
            seed=(pts[0].x*1.43+pts[0].y*.82+pts[0].z*3.01)%1
            uv=[((p-pts[0]).dot(d)*.74+seed,(p-pts[0]).dot(v)*.74+seed) for p in pts]
        self.f.append(tuple(range(len(self.v),len(self.v)+len(pts))))
        self.v.extend(pts)
        self.uv.extend(uv)
        self.finish.extend([(kind,.5)]*len(pts))
        self.colors.extend([(*tint(c),1)]*len(pts))
    def finish_object(self, ship=True):
        name=self.name
        if not self.v:raise ValueError(name)
        center=self.pivot
        if center is None:
            center=P(*[round((max(v[i] for v in self.v)+min(v[i] for v in self.v))*.5,2) for i in range(3)])
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata([axis(p-center) for p in self.v],[],self.f)
        mesh.update()
        mesh.materials.append(paint)
        colors=mesh.color_attributes.new(name='Pigment',type='BYTE_COLOR',domain='POINT')
        colors.data.foreach_set('color_srgb',[f for c in self.colors for f in c])
        mesh.color_attributes.active_color=colors
        for key,uv in [('Fibre',self.uv),('Finish',self.finish)]:
            layer=mesh.uv_layers.new(name=key)
            layer.data.foreach_set('uv',[f for pair in uv for f in pair])
        mesh.uv_layers.active_index=0
        obj=bpy.data.objects.new(name,mesh)
        obj.location=axis(center)
        group=name.split('_')[0]
        if group not in groups:
            collection=bpy.data.collections.new(group)
            scene.collection.children.link(collection)
            groups[group]=collection
        groups[group].objects.link(obj)
        if ship:
            export.append(obj)
            obj.select_set(True)
        else:
            obj.display_type='WIRE'
            obj.hide_render=True
        return obj

def beam(a,b,w,h,c,kind=WOOD,up=Y,edge=0.):
    # Octagonal cut edges retain thin highlights at game scale.
    d=(b-a).normalized()
    if abs(d.dot(up))>.98:up=Z if abs(d.z)<.98 else X
    u=d.cross(up).normalized()
    v=u.cross(d).normalized()
    w*=.5
    h*=.5
    e=min(edge,w*.6,h*.6)
    ring=[(-w+e,-h),(w-e,-h),(w,-h+e),(w,h-e),(w-e,h),(-w+e,h),(-w,h-e),(-w,-h+e)] if e else [(-w,-h),(w,-h),(w,h),(-w,h)]
    points=[x*u+y*v for x,y in ring]
    for i,p in enumerate(points):
        q=points[i-1]
        B.face([a+q,b+q,b+p,a+p],tint(c,1.09 if edge and i%2==0 else 1.),kind,p+q)
    for p,n in [(a,-d),(b,d)]:
        B.face([p+q for q in points],tint(c,.93),kind,n)

def box(p,w,h,l,c,kind=WOOD,edge=0):
    beam(p-X*w*.5,p+X*w*.5,l,h,c,kind,edge=edge)

def post(a,b,r,c,n=8,kind=WOOD,r2=None,turn=0):
    d=(b-a).normalized()
    u=d.cross(X if abs(d.x)<.8 else Y).normalized()
    v=d.cross(u)
    r2=r if r2 is None else r2
    ring=[u*cos(i*tau/n+turn)+v*sin(i*tau/n+turn) for i in range(n)]
    for i,p in enumerate(ring):
        q=ring[i-1]
        B.face([a+q*r,b+q*r2,b+p*r2,a+p*r],c,kind,p+q)
    for p,s,n in [(a,r,-d),(b,r2,d)]:
        if s>0:B.face([p+q*s for q in ring],tint(c,1.06),kind,n)

def pebble(p,w,h,l,c,kind=STONE,n=6):
    d=R(0,.7)
    r=[(X*cos(i*tau/n+d)*w+Z*sin(i*tau/n+d)*l)*R(.78,1.19) for i in range(n)]
    lo=[p+a*.74-Y*h*.43 for a in r]
    mid=[p+a+Y*R(0,.19)*h for a in r]
    top=[p+a*R(.47,.81)+Y*h*R(.8,.98) for a in r]
    for below,above in [(lo,mid),(mid,top)]:
        for i in range(n):
            B.face([below[i-1],below[i],above[i],above[i-1]],tint(c,R(.86,1.06)),kind,r[i-1]+r[i])
    B.face(top,tint(c,1.06),kind,Y)
    B.face(lo,tint(c,.76),kind,-Y)

def cord(a,b,sag,r=.017,col=ROPE,steps=8):
    def point(t):return a.lerp(b,t)-Y*(4*t*(1.-t)*sag)
    for i in range(steps):post(point(i/steps),point((i+1)/steps),r,col,5)
    return point

def lamp(p,r=.23,shade=RED):
    # Oiled silk bell, fluted paper, two metal collars, fringe.
    post(p-Y*r*1.18,p-Y*r*.82,r*.56,INK,8,BRASS)
    post(p+Y*r*.86,p+Y*r*1.19,r*.59,INK,8,BRASS)
    for t in [-.93,.9]:post(p+Y*r*t,p+Y*r*(t+.11),r*.68,GOLD,8,BRASS)
    for t,u,v,w in [(-.87,-.52,.59,.9),(-.52,.46,.9,.92),(.46,.96,.92,.57)]:
        post(p+Y*r*t,p+Y*r*u,r*v,shade,12,PAPER,r*w)
    for a in range(0,12,2):
        v=cross(a*tau/12)
        post(p+v*r*.91-Y*r*.55,p+v*r*.93+Y*r*.49,.011,tint(shade,.77),4,SILK)
    post(p-Y*r*1.18,p-Y*r*1.62,.019,GOLD,5,BRASS)
    post(p-Y*r*1.59,p-Y*r*2.19,.031,RED,7,SILK,.064)

def pillar(p,h,r=.087,rich=False):
    post(p-Y*.23,p+Y*h,r,TEA,8)
    for t in [h-.24,h-.16,h-.09]:post(p+Y*t,p+Y*(t+.039),r*1.15,ROPE,8)
    post(p+Y*h,p+Y*(h+.084),r*1.26,INK if rich else CUT,8,BRASS)
    if rich:
        post(p+Y*(h+.084),p+Y*(h+.158),r*.99,GOLD,8,BRASS,.042)

def railing(a,b,rich=False,low=False,count=None,hemp=False):
    count=count or max(1,round((b-a).length/1.54))
    height=.55 if low else .84
    for i in range(count+1):
        p=a.lerp(b,i/count)
        pillar(p,height,.078,rich)
        if i>0:
            q=a.lerp(b,(i-1)/count)
            if hemp:
                cord(q+Y*(height-.15),p+Y*(height-.15),.145,.024)
                continue
            beam(q+Y*(height-.13),p+Y*(height-.13),.11,.105,CEDAR if not rich else RED,edge=.017)
            beam(q+Y*.22,p+Y*.22,.078,.076,TEA)
            if not low:
                for j in range(1,4):
                    v=p.lerp(q,j/4.)
                    beam(v+Y*.21,v+Y*(height-.115),.056,.054,CUT if rich else CEDAR)
                if rich:
                    k=q.lerp(p,.5)+Y*.46
                    for s in (1,-1):
                        for t in (1,-1):
                            beam(k+(q-p)*.21*s,k+Y*.216*t,.045,.04,GOLD,BRASS)

def deck(f,along='x',tone=CEDAR,stairs=False):
    along=f.get('axis',along)
    a=along=='x'
    start,end=f[along],f[along.upper()]
    other='z' if a else 'x'
    left,right=f[other],f[other.upper()]
    thick=.119
    n=round((end-start)/(.346 if stairs else .259))
    dy=f.get('end',f['y'])-f['y']
    def pos(t,v,h=0):
        u=start+(end-start)*t
        y=f['y']+t*dy+h
        return P(u,y,v) if a else P(v,y,u)
    # Dark rebates prevent pinholes when the camera grazes a plank joint.
    beam(pos(0,(left+right)/2,-thick),pos(1,(left+right)/2,-thick),right-left-.07,.114,EDGE)
    for i in range(n):
        t=(i+.5)/n
        w=(end-start)/n
        h=-.5*thick
        col=tint(tone,R(.88,1.135))
        if stairs:
            beam(pos(t,left,h),pos(t,right,h),w+.002,thick+.035,tint(SLATE,R(.91,1.16)),STONE,edge=.008)
            beam(pos(i/n,left,-.088),pos(i/n,right,-.088),.046,.144,COAL,STONE)
        else:
            # Rise follows the long axis of the bridge, across the plank.
            p,q=pos(t,left,h),pos(t,right,h)
            v=(pos(1,left)-pos(0,left)).normalized()
            up=(Y-v*Y.dot(v)).normalized()
            beam(p,q,w*sqrt(1.+(dy/(end-start))**2)-.009,thick,col,up=up,edge=.007)
        if i%2==0:
            for side in [left+.122,right-.122]:
                p=pos(t,side,.008 if stairs else -.002)
                post(p,p+Y*.012,.021,INK,6,BRASS)
    for side in [left+.14,right-.14]:
        beam(pos(0,side,-.218),pos(1,side,-.218),.18,.216,TEA,edge=.016)
        for i in range(ceil((end-start)/2.05)+1):
            t=.055+.89*i/ceil((end-start)/2.05)
            tip=pos(t,side,-.21)
            post(P(tip.x,-.83,tip.z),tip,.116,TEA)
            post(tip-Y*.24,tip-Y*.19,.13,ROPE,8)
            if tip.y>.75:
                d=-1 if t>.5 else 1
                beam(tip-Y*.69,tip+(X if a else Z)*.79*d,.114,.114,CEDAR)

def footpath(f,grey=False):
    along=f.get('axis','x' if f['X']-f['x']>f['Z']-f['z'] else 'z')
    other='z' if along=='x' else 'x'
    a,b=f[along],f[along.upper()]
    left,right=f[other],f[other.upper()]
    center=(left+right)*.5
    def point(t,v,h=0):
        u=a+(b-a)*t
        y=f['y']+t*(f.get('end',f['y'])-f['y'])+.006+h
        return P(u,y,v) if along=='x' else P(v,y,u)
    color='ac9e78' if grey else 'c29660'
    base=[point(0,left),point(1,left),point(1,right),point(0,right)]
    for j,p in enumerate(base):
        q=base[j-1]
        B.face([p,q,q-Y*.29,p-Y*.29],'97724a',EARTH,(p+q)*.5-point(.5,center))
    B.face(base,color,EARTH,Y)
    n=ceil((b-a)/.49)
    for i in range(n):
        t=(i+.5)/n
        shift=sin(t*4.+a)*.16+R(-.08,.08)
        p=point(t,center+shift)
        tilt=point(1,center)-point(0,center)
        if grey or (i%3!=0 and abs(tilt.y)<.05):
            w=R(.31,.57) if grey else R(.20,.43)
            stones=[]
            for j in range(7):
                angle=j*tau/7
                stones.append(point(t+cos(angle)*.485/n*R(.67,1.01),center+shift+w*sin(angle)*R(.74,1.1),.012))
            B.face(stones,choose([LIGHT,'baa888','b3aa8f','9b987f'] if grey else ['cbab7c','d2a978','d7b682']),STONE,Y)
            for j,s in enumerate(stones):
                v=stones[j-1]
                B.face([s,v,v-Y*.019,s-Y*.019],'836944',STONE,(s+v)*.5-p)
        for side in [-1,1]:
            edge=side*(right-left)*.5+center
            q=point(t,edge-side*.03)
            if i%2!=0:
                pebble(q-Y*.027,R(.11,.24),R(.041,.093),R(.13,.26),choose([MOSS,SLATE,'969056']))
            for _ in range(4):
                q=point(t+R(-.37,.37)/n,edge-side*R(.1,.58))
                r=R(.015,.072)
                pebble(q,r,.013,r*.73,choose(['967a52','aa8858','a69167','c9b284']),STONE,5)

def tuft(p,scale=1,reed=False):
    for i in range(7 if reed else 5):
        v=cross(R(0,tau))
        d=v.cross(Y)
        h=R(.19,.45)*scale
        a=p+v*R(.01,.094)
        b=a+Y*h*.57+v*h*.24
        c=a+Y*h*.84+v*h*.62
        tone=choose(['829442','687e39','afac5b','538050'] if reed else ['87903d','7f9145','a5aa52','89a547'])
        w=d*min(.047,h*.126)
        B.face([a-w*.5,a+w*.5,b+w,b-w],tint(tone,.85),LEAF,v)
        B.face([b-w,b+w,c],tint(tone,1.17),LEAF,Y)
    if reed and R(0,1)<.53:
        a=p+Y*R(.46,.92)+cross(R(0,tau))*.145
        post(p,a,.012,MOSS,4,LEAF)
        post(a-Y*.04,a+Y*.123,.034,'9c542e',6,PETAL,.023)
    elif not reed and R(0,1)<.34:
        for j in range(3):
            p0=p+cross(R(0,tau))*.1+Y*.22*scale
            box(p0,.052,.051,.045,choose(['ffe5ad','e7c042','f8f1be']),PETAL)

def sign(p,side=1):
    post(p-Y*.15,p+Y*1.31,.073,TEA,7)
    box(p+Y*1.27,.204,.11,.19,CUT,edge=.021)
    beam(p+Y*1.06-X*(side*.32),p+Y*1.06+X*(side*.53),.158,.31,TEA,edge=.023)
    d=X*side
    # Inlay the little split-leaf emblem seen on the field markers.
    q=p+Y*1.06+Z*.085
    for v in [-1,1]:
        beam(q-d*.20+Y*(.086*v),q,.021,.038,GOLD,BRASS)
        beam(q+d*.14+Y*(.086*v),q+d*.31,.022,.043,CORK,BRASS)
    post(p+Y*.78,p+Y*.861,.086,RED,8,SILK)
    beam(p+Y*.83+Z*.068,p+Y*.41+Z*.1+X*.06,.065,.022,RED,SILK,up=Z)

def basket(p,s=.28):
    post(p,p+Y*s*1.28,s*.76,'ac7b42',12,WOOD,s)
    for i in range(5):
        a=p+Y*s*(.12+i*.28)
        post(a,a+Y*.033,s*(.83+.047*i),ROPE,12)
    post(p+Y*s*1.27,p+Y*s*1.32,s*.93,TEA,12)
    for i in range(9):
        v=cross(i*6.28/9)
        post(p+v*s*.78,p+v*s+Y*s*1.2,.015,CORK,4)

# Road and the older pier tops are alignment witnesses. They stay OUT of GLB.
B=Batch("Reference_MainSurfaces")
for f in farm['floors'][:1]+port['floors'][:4]:
    B.face([P(x,f['y'],z) for x,z in [(f['x'],f['z']),(f['x'],f['Z']),(f['X'],f['Z']),(f['X'],f['z'])]],SLATE,STONE,Y)
B.finish_object(False)

F=farm['floors']
B=Batch("Fields_CartTrack")
for i in (1,2,3,7,8,9,10,11,16,17,18):
    footpath(F[i],i in [10,11,16,18])
for x,z,side in [(24.67,.01,1),(47.63,.025,-1),(48.46,5.78,1),(67.91,5.59,-1)]:
    sign(P(x,.09,z),side)
    for _ in range(3):tuft(P(x+R(-.14,.14),.092,z+R(-.13,.13)),R(.74,1.23))
for x,z,z2 in [(24.81,-4.95,-.82),(26.84,-4.52,-1.73),(45.35,-4.81,-1.56),(47.55,-3.71,-.47),(65.44,7.4,10.75),(67.83,7.02,11.32)]:
    railing(P(x,.13,z),P(x,.13,z2),low=True,hemp=True)
    for _ in range(11):tuft(P(x+R(-.18,.24),.112,R(z,z2)))
B.finish_object()

B=Batch("Wind_Stair")
for i in [4,5,6]:deck(F[i],tone='ab774b' if i!=5 else CUT,stairs=i==4)
for z in [-7.12,-5.18]:
    for a,b,h,g in [(28.68,32.41,.21,1.55),(37.69,42.18,1.55,.19)]:
        railing(P(a,h,z),P(b,g,z),rich=z<-6.,low=z>-6)
railing(P(32.51,1.55,-7.79),P(37.56,1.55,-7.79),rich=True,count=4)
for a,b in [(32.51,33.78),(36.61,37.56)]:
    railing(P(a,1.55,-4.76),P(b,1.55,-4.76),low=True,hemp=True)
# The tower is supported by two crossed trestles with a shingled crown.
B.finish_object()
B=Batch("Wind_Capstan")
cx=34.55
for z in (-8.89,-9.65):
    for s in (-1,1):
        a=P(cx+s*.96,.09,z)
        b=P(cx+s*.26,3.69,z)
        post(a-Y*.23,a+Y*.34,.30,SLATE,8,STONE,.217)
        beam(a,b,.233,.254,TEA,edge=.024)
        beam(a+Y*.55,b-X*s*.71-Y*.74,.161,.144,CEDAR)
        post(a+Y*.41-X*s*.084,a+Y*.53-X*s*.105,.188,INK,8,BRASS)
    for h in [1.06,2.18,3.17,3.68]:
        box(P(cx,h,z),2.34-h*.39,.141,.185,CUT,edge=.014)
for s in [-1,1]:
    beam(P(cx+s*.81,.85,-8.89),P(cx+s*.38,3.39,-9.69),.137,.145,CEDAR)
    for j in range(5):
        h=4.12-j*.133
        beam(P(cx+s*(.024+j*.16),h,-10.25),P(cx+s*(.024+j*.16),h,-8.81),.295,.116,choose(['315959','35625f','284448']),edge=.017)
    post(P(cx+s*.73,3.54,-8.72),P(cx+s*.73,3.54,-10.34),.065,GOLD,7,BRASS)
post(P(cx,4.19,-10.37),P(cx,4.19,-8.72),.103,TEA,8)
post(P(cx,3.59,-9.68),P(cx,5.67,-9.68),.046,CUT)
for i in range(7):
    def flag(j,v):
        return P(cx+j*.205,5.58+.08*sin(j*1.2)-v*.37*(1.-j/8)-j*.024,-9.66+.08*sin(j*.9))
    B.face([flag(i,0),flag(i+1,0),flag(i+1,1),flag(i,1)],GOLD if i==1 else RED,SILK,Z)
hub=P(cx,3.47,-8.53)
post(hub-Z*1.81,hub+Z*.24,.161,INK,10,BRASS)
for x in [32.55,37.55]:
    p=P(x,1.55,-7.73)
    pillar(p,2.49,.084,True)
    beam(p+Y*2.32-Z*.13,p+Y*2.32+Z*.53,.097,.09,TEA)
    post(p+Y*2.32+Z*.42,p+Y*2.07+Z*.42,.018,ROPE,5)
    lamp(p+Y*1.82+Z*.42,.214,'e98135')
basket(P(37.22,1.56,-7.24),.23)
B.finish_object()

B=Batch("Wind_Rotor",hub)
for i in range(8):
    u=X*cos(tau*i/8)+Y*sin(tau*i/8)
    v=-X*sin(tau*i/8)+Y*cos(tau*i/8)
    def sail(t,w):
        # Pleated half-open rice-paper sails, swept back by wind.
        return hub+u*(.53+1.865*t)+v*((-.15-.23*t)+w*(.205+.62*t)) + Z*(.052+.114*w-.058*sin(w*pi)+.023*t)
    beam(hub+u*.178,hub+u*2.45-v*.39,.057,.071,TEA,up=Z,edge=.009)
    for j in range(5):
        a,b=[0.,.14,.65,.81,.935,1.][j:j+2]
        for k in range(4):
            pts=[sail(t,w) for t,w in [(a,k*.25),(b,k*.25),(b,(k+1)*.25),(a,(k+1)*.25)]]
            dye=['c45e36','edd49c','ffe7ac',JADE,'d69244'][j]
            B.face(pts,tint(dye,1.-k*.031),SILK,Z)
        for w in [0,1]:
            post(sail(a,w),sail(b,w),.022,TEA if w==0 else CUT,5)
        if j in (0,2,4):
            beam(sail(b,0)+Z*.007,sail(b,1)+Z*.007,.035,.042,CEDAR,up=Z)
    beam(hub+u*.55+Z*.019,hub+u*.91+v*.192+Z*.09,.042,.044,CEDAR,up=Z)
    post(sail(.41,.41)+Z*.033,sail(.41,.41)+Z*.04,.082,RED,8,SILK)
    post(hub+u*.365+Z*.117,hub+u*.365+Z*.155,.031,GOLD,7,BRASS)
for d,e,r,c in [(-.091,.114,.424,TEA),(.114,.165,.334,GOLD),(.165,.238,.287,RED),(.238,.279,.19,INK),(.279,.35,.125,GOLD)]:
    post(hub+Z*d,hub+Z*e,r,c,12,BRASS)
B.finish_object()

# The pond has a separate, rippling material and a low churned stone margin.
rim=[P(x,.137,z) for x,z in farm['solids'][-1]['outline']]
lake=P(57.28,.137,9.52)
B=Batch("Lotus_Pool")
for i,p in enumerate(rim):
    B.face([lake,rim[i-1],p],'477f76',WATER,Y)
B.finish_object()

def lotus(p,r,bloom=False):
    # Cups with a cleft, two planes of radial folds and a bent stalk.
    turn=R(0,tau)
    center=p+Y*.017
    col=choose(['539062','649449','448970','8d9d47','477956'])
    edge=[]
    for i in range(12):
        a=turn+i*tau/12
        edge.append(p+cross(a)*r*R(.9,1.04)+Y*R(.023,.049))
        if i:
            B.face([center,edge[-1],edge[-2]],tint(col,R(.86,1.11)),LEAF,Y)
    if not bloom:return
    stem=p+Y*R(.23,.45)+X*.083
    post(p-Y*.1,stem,.014,MOSS,5,LEAF)
    for n,s,h,base,color in [(8,.14,.104,.00,'e58593'),(6,.098,.119,.037,'f7b2b3'),(5,.061,.096,.062,'ffd6c7')]:
        for j in range(n):
            u=cross(turn+j*tau/n)
            v=u.cross(Y)
            a=stem+Y*base
            p1=a+u*s*.72+Y*.033
            p2=a+u*s+Y*h
            low=p1+Y*.022
            for sign in [1,-1]:
                f=p1+v*.047*sign
                B.face([a,f,low],color,PETAL,Y)
                B.face([low,f,p2],tint(color,1.14),PETAL,Y)
    post(stem+Y*.078,stem+Y*.151,.043,'ffc74d',7,PETAL,.063)

B=Batch("Lotus_Reeds")
def clear(p,d=.06):
    for f in F[10:]:
        if f['x']-d<p.x<f['X']+d and f['z']-d<p.z<f['Z']+d:return False
    return True
for i,p in enumerate(rim):
    prev=rim[i-1]
    count=max(1,ceil((p-prev).length/.42))
    for j in range(count):
        q=p.lerp(prev,j/count)
        if not clear(q,.21) or (q.z<7.3 and abs(q.x-58.9)<.52):continue
        pebble(q-Y*.081,R(.21,.5),R(.12,.32),R(.22,.43),choose([MOSS,LIGHT,SLATE,COAL]))
        if R(0,1)<.74:tuft(q+cross(R(0,tau))*.175,R(.8,1.88),True)
for i in range(179):
    a=choose(range(len(rim)))
    q=lake.lerp(rim[a].lerp(rim[a-1],R(0,1)),sqrt(R(0,.91)))
    if q.z<7.94 and abs(q.x-58.85)<.42:continue
    if clear(q,.21) and (q.z<9.2 or q.x<54 or q.x>59.5):
        lotus(q,R(.105,.286),i%6==0)
for x,z in [(53.27,7.32),(57.55,10.11),(56.3,9.87),(59.83,9.89),(60.5,13.28)]:
    lotus(P(x,.158,z),.239,True)
B.finish_object()

B=Batch("Lotus_PlungingBridge")
for i in (12,13,14,15):deck(F[i],'z' if i==13 else 'x',tone='a17451')
for a,b in [((50.71,.21,7.94),(53.99,.52,7.94)),((55.77,.52,7.94),(55.77,.52,10.61)),
            ((58.65,.52,10.92),(63.31,.2,10.92)),((53.52,.52,10.82),(53.52,.52,13.16))]:
    railing(P(*a),P(*b),hemp=True)
for a,b in [((50.84,.22,9.56),(53.9,.515,9.56)),((58.68,.52,12.76),(63.22,.21,12.76)),
            ((53.59,.52,13.16),(55.01,.52,13.16)),((57.19,.52,13.16),(58.53,.52,13.16))]:
    railing(P(*a),P(*b),low=True,hemp=True)
for x,z in [(54.12,7.96),(57.67,10.83),(63.22,12.8)]:
    p=P(x,.52 if x<60 else .21,z)
    pillar(p,1.62,.079,True)
    beam(p+Y*1.52-X*.09,p+Y*1.52+X*.36,.08,.066,TEA)
    lamp(p+Y*1.21+X*.28,.166,'f5b763')
basket(P(53.93,.52,12.78),.218)
B.finish_object()

B=Batch("Mill_Landing")
deck(mill,'x',TEA)
railing(P(.31,.064,-.173),P(2.77,.064,-.173),low=True,hemp=True)
railing(P(2.77,.064,1.39),P(.85,.064,1.39),low=True,hemp=True)
basket(P(2.47,.074,.15),.209)
# A wooden water scoop and the rope ring on the outer end of the dock.
p=P(2.42,.072,1.11)
for j in range(3):
    for i in range(12):
        a=p+Y*j*.036
        post(a+cross(i*tau/12)*.15,a+cross((i+1)*tau/12)*.15,.028,ROPE,6)
beam(p-X*.46+Y*.066,p+X*.12+Y*.139,.047,.052,CUT)
post(p-X*.474+Y*.027,p-X*.474+Y*.113,.084,CORK,8,WOOD,.123)
B.finish_object()

B=Batch("Port_Quay")
for i,f in enumerate(port['floors'][4:]):
    deck(f,tone='a06a48' if i<3 else '945b41')
for x,z,outer in [(172,73.66,1.077),(182,74.64,1.125),(192,72.72,1.077)]:
    for s in [-1,1]:
        u=x+s*outer
        railing(P(u,.19,z+.06),P(u,.62,77.39),hemp=True)
for z in [77.6,79.72]:
    for a,b in [(173.23,179.41),(184.6,190.73)]:
        railing(P(a,.62,z),P(b,.62,z),low=z>79,rich=z<79,hemp=z>79)
for x in [170.96,193.04]:railing(P(x,.62,77.63),P(x,.62,79.69),hemp=True)
for x in [179.61,184.39]:railing(P(x,.62,79.93),P(x,.62,81.59),low=True,hemp=True)
# Brass compass rose inlaid into the planks of the landing.
p=P(182,.629,79.77)
for i in range(16):
    a=p+cross(tau*i/16)*1.12
    b=p+cross(tau*(i+1)/16)*1.12
    post(a,b,.025,GOLD,5,BRASS)
    d=cross(tau*(i+.5)/16)
    for e,c in [(a,'d3ab6a'),(b,'9f7744')]:
        B.face([p,e.lerp(p,.63),p+d*(1.04 if i%2 else .713)],c,BRASS,Y)
for x,z in [(171.33,79.28),(192.71,77.97),(179.98,81.13)]:
    basket(P(x,.631,z),.27)
B.finish_object()

B=Batch("Port_Festival")
for x in [171.05,179.88,184.12,192.95]:
    inside=175<x<190
    p=P(x,.62,77.71)
    h=3.69 if inside else 3.35
    s=(1 if x<182 else -1)*(1 if inside else -1)
    pillar(p,h,.094,True)
    beam(p+Y*(h-.38)-X*.28*s,p+Y*(h-.38)+X*.61*s,.107,.10,RED,edge=.018)
    beam(p+Y*(h-.95),p+Y*(h-.38)+X*.44*s,.065,.075,TEA)
    post(p+Y*(h-.38)+X*.53*s,p+Y*(h-.6)+X*.53*s,.016,ROPE,5)
    lamp(p+Y*(h-.97)+X*.53*s,.287,'d9582c')
    for i in range(3):
        a=p+Y*(.61+i*.33)
        post(a,a+Y*.056,.108,GOLD,8,BRASS)
for a,b in [(171.05,179.88),(184.12,192.95)]:
    wire=cord(P(a,3.89 if a<175 else 4.21,77.71),P(b,3.89 if b>190 else 4.21,77.71),.641,.021,EDGE,24)
    for i in range(1,8):
        t=.18+(i-1)*.64/6.
        p=wire(t)
        h=.23 if i%2 else .184
        post(p,p-Y*.194,.014,ROPE,5)
        lamp(p-Y*(.131+h),h,'d83b23' if i%2 else 'f6b444')
for x in [179.68,184.32]:
    p=P(x,.62,81.55)
    s=-1 if x<182 else 1
    pillar(p,1.84,.081,True)
    beam(p+Y*1.71-X*.09*s,p+Y*1.71+X*.48*s,.076,.074,TEA)
    lamp(p+Y*1.34+X*.405*s,.244)
B.finish_object()

# Bronze moon instrument. The eye of the ring frames the far span and the
# pavilion on the other side of the gorge. No walkable surface behind it.
B=Batch("Cliff_MoonDial")
o=P(201,33.01,-164.48)
for s in [-1,1]:
    p=P(201+s*1.47,31.08,-164.48)
    for y,r,c in [(-.38,.475,COAL),(.09,.426,SLATE),(.23,.353,LIGHT),(.78,.34,COAL),(.92,.345,JADE)]:
        post(p+Y*y,p+Y*(y+(.52 if y<0 or y==.23 else .16)),r,c,8,STONE,r*.91,pi/8)
    beam(p+Y*.79,p+Y*2.65,.236,.235,INK,BRASS,edge=.029)
    beam(p+Y*1.24+X*.16*s,p+Y*2.48+X*.836*s,.114,.103,JADE,BRASS)
    post(p+Y*2.52,p+Y*2.77,.177,GOLD,8,BRASS,.035)
    beam(p+Y*2.48,p+Y*2.48+X*1.04*s,.135,.111,INK,BRASS,edge=.019)
    k=p+Y*2.422+X*.98*s
    post(k,k-Y*.51,.016,GOLD,5,BRASS)
    post(k-Y*.41,k-Y*.593,.064,GOLD,8,BRASS,.141)
    post(k-Y*.564,k-Y*.614,.153,'f2c074',8,BRASS)
    for i in [-1,0,1]:
        a=k+X*.053*i-Y*.615
        b=a-Y*(.39 if i else .73)+X*R(-.09,.09)
        beam(a,b,.022,.068,RED,SILK,up=X)
    lamp(p+Y*.584+Z*.37,.139,'e89a4d')
def moon(t,r,depth=0):
    return o+X*cos(t*tau)*r+Y*sin(t*tau)*r+Z*depth
for i in range(48):
    t,u=i/48,(i+1)/48
    for r,w,d,c in [(1.403,.152,0,JADE),(1.49,.046,.039,GOLD),(1.32,.049,.039,GOLD)]:
        beam(moon(t,r,d),moon(u,r,d),w,w*1.26,c,BRASS,up=Z)
    beam(moon(t,1.36,.103),moon(t,1.43 if i%4 else 1.51,.103),.031 if i%4 else .068,.025,GOLD,BRASS,up=Z)
    if i%6==0:
        post(moon(t,1.408,.11),moon(t,1.408,.165),.083,RED,8,BRASS,.059)
post(o+Y*1.227+Z*.11,o+Y*1.227+Z*.251,.146,GOLD,10,BRASS)
for i in range(10):
    post(moon(i/10,.169,.26)+Y*1.22,moon((i+1)/10,.169,.26)+Y*1.22,.022,CORK,6,BRASS)
for x in [200.17,201,201.83]:
    box(P(x,31.106,-164.81),.795,.131,.31,SLATE,STONE,.021)
B.finish_object()


# The old field mesh ends at |z|=16. Tuck sod under the old edge and roll
# two different grassy banks out to the painted horizon, broken by coppices.
B=Batch("Fields_Hedgebanks")
for side in (-1,1):
    def slope(t,i):
        x=17.8+i*.91+.117*sin(i*4.34+t*1.96)
        depth=abs(t)*.89
        z0=(11.6 if side==1 else 7.87)+1.14*sin(x*.81)+.49*cos(x*2.58)
        if side==1:z0=min(13.86,z0+max(0.,1.-abs(x-56.)/12.)*2.34)
        z=z0+depth+.16*sin(i*2.82+depth)
        steep=min(1.,depth*(.32 if side==1 else .199))
        y=-.076+steep*(.37+.13*cos(x*.76)+.116*sin(z*.72)+.065*cos(x*.43+depth))
        y+=max(0.,z-18.)*(.021+.015*cos(x*.29+side)+.025*sin(x*.6+z*.2))
        y-=max(0.,depth-11.)**2*.029
        return P(x,y,z*side)
    for i in range(69):
        for j in range(23):
            x=i*.91+18.
            p,q,r,s=slope(j,i),slope(j,i+1),slope(j+1,i+1),slope(j+1,i)
            tint0=.945+.073*cos(x*.77)+.045*sin(r.x*.57+r.z*.43)+R(-.015,.015)
            col=tint('747f48' if side==1 else '8c8748',tint0)
            B.face([p,q,r],col,GRASS,Y)
            B.face([r,s,p],col,GRASS,Y)
B.finish_object()
B=Batch("Fields_Wildflowers")
for side in [-1,1]:
    for i in range(142):
        x=R(22.3,72.6)
        if side==1:
            z=10.66+R(-.37,.66)
            if 50.18<x<65.16:z=14.03+R(-.25,1.02)
        else:z=-7.68+R(-.42,.48)
        if any(f['x']-.085<x<f['X']+.085 and f['z']-.08<z<f['Z']+.08 for f in F[1:]):continue
        p=P(x,.0,z)
        scale=R(.65,1.67)
        tuft(p,scale,side>0 and 50<x<64)
        if i%5==0:pebble(p,.31*scale,.114*scale,.237*scale,choose([MOSS,'848a55',SLATE]))
for i in range(117):
    x=R(23.6,68.3)
    if x<43:
        z=R(-5.04,-4.46)
        y=.108
    elif x>46:
        z=R(6.24,7.03) if x<50 or x>65 else R(13.99,14.37)
        y=.028 if z>12 else .093
    else:continue
    if any(f['x']-.065<x<f['X']+.065 and f['z']-.04<z<f['Z']+.04 for f in F[1:]):continue
    tuft(P(x,y,z),R(.83,1.81))
# Low fieldstone edging hides the regular extrusion of old crop beds.
for start,end,z,y in [(24.37,28.33,-7.38,.07),(32.58,37.74,-4.43,.09),
                       (42.34,47.68,-7.36,.06),(40.18,50.35,10.69,.06),
                       (48.27,50.56,10.21,.07),(67.73,72.4,10.73,.06)]:
    for j in range(int((end-start)*2.65)):
        p=P(start+j*.39,y,z+R(-.119,.119))
        pebble(p,R(.174,.34),R(.161,.267),R(.169,.307),choose([MOSS,'948960',SLATE,'92916c']))
for x,z in [(28.6,-8.8),(41.7,-9.1),(43.1,-9.68),(32.77,-9.04),(50.47,12.38),(59.91,14.81),(64.76,13.43)]:
    for i in range(14):
        p=P(x,0,z)+cross(i*2.377)*R(.1,1.18)
        if i<4:
            scale=R(.62,1.48)
            pebble(p,.52*scale,.46*scale,.47*scale,choose([MOSS,SLATE,COAL]))
        else:tuft(p,R(1.06,2.12))
B.finish_object()

bpy.context.view_layer.objects.active=export[0]
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.shading.type='SOLID'
            space.shading.color_type='VERTEX'
            space.region_3d.view_distance=27.
            space.region_3d.view_location=axis(P(36,1,-5.5))
bpy.ops.wm.save_as_mainfile(filepath=str(ROOT/'blender'/'trails.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(ROOT/'models'/'trails.glb'),export_format='GLB',use_selection=True,
    export_texcoords=True,export_normals=True,export_vertex_color='ACTIVE',export_all_vertex_colors=True,
    export_materials='EXPORT',export_animations=False,export_cameras=False,export_lights=False,export_yup=True)
print("QX: exported",len(export),"groups;",sum(len(obj.data.polygons) for obj in export),"faces")
