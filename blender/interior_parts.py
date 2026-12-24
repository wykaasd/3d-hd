import bpy, math, random, json
from pathlib import Path
from math import pi, sin, cos
from mathutils import Vector

random.seed(1845)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
root=Path(__file__).resolve().parents[1]

groups={}
section="Room"
cedar="693524"
red="a13720"
tile="263c48"
ridge="465e66"
gold="df9d48"
ash="aaa89b"
ivory="e6d3ae"
teal="216261"
ink="392528"

def point(left,up,depth):
    return Vector((left,-depth,up))

def face(points,color):
    vertices,faces,colors=groups.setdefault(section,([],[],[]))
    faces.append(list(range(len(vertices),len(vertices)+len(points))))
    vertices.extend(points)
    tint=tuple((int(color[index:index+2],16)/255)**2.2 for index in (0,2,4))+(1,)
    colors.extend([tint]*len(points))

def beam(start,end,radius,color,sides=8,tip=None):
    axis=(end-start).normalized()
    across=axis.orthogonal().normalized()
    other=axis.cross(across)
    circle=[across*cos(2*pi*step/sides)+other*sin(2*pi*step/sides) for step in range(sides)]
    base=[start+ray*radius for ray in circle]
    top=[end+ray*(radius if tip is None else tip) for ray in circle]
    face(base[::-1],color)
    face(top,color)
    for step in range(sides):
        face([base[step-1],base[step],top[step],top[step-1]],color)

def box(left,up,depth,width,height,span,color):
    corners=[point(left+width*side/2,up+height*tier/2,depth+span*offset/2) for tier in [-1,1] for side,offset in [(-1,1),(1,1),(1,-1),(-1,-1)]]
    face(corners[:4][::-1],color)
    face(corners[4:],color)
    for step in range(4):
        prev=(step-1)%4
        face([corners[prev],corners[step],corners[4+step],corners[4+prev]],color)

def post(left,base,depth,height,radius,color):
    beam(point(left,base,depth),point(left,base+height,depth),radius,color,12)


walnut="44232a"
lacquer="782f24"
bronze="b47a42"
brass="dfac5c"
jade="205051"
paper="ffe4a6"
ceramics=["3a7971","cddbc2","40718a","dc9d54","84342c","f1daab"]
timber=["90502e","965831","834025","7d422b","985635"]

def ring(left,high,depth,radius,bar,color):
    def spot(index):
        return point(left+cos(index*pi/32)*radius,high+sin(index*pi/32)*radius,depth)
    for index in range(64):
        beam(spot(index),spot(index+1),bar,color,6)

def pot(left,base,depth,size,tone):
    def level(amount):
        return point(left,base+size*amount,depth)
    for lower,upper,wide,narrow,paint in [(0,.09,.21,.23,ink),(.09,.5,.23,.345,tone),(.5,.64,.345,.32,tone),(.64,.73,.32,.205,tone),(.73,.81,.205,.205,bronze),(.81,.86,.236,.236,walnut),(.86,.93,.236,.08,lace),(.93,.99,.08,.08,bronze)]:
        beam(level(lower),level(upper),size*wide,paint,14,size*narrow)
    box(left,base+.455*size,depth+.328*size,.202*size,.265*size,.027*size,ivory)
    for shift in [-.051,.022,.078]:
        box(left,base+(.45+shift)*size,depth+.347*size,.093*size,.024*size,.018*size,walnut)

def lantern(left,high,depth,size):
    beam(point(left,high,depth),point(left,4.94,depth),.018,bronze)
    def level(amount):
        return point(left,high+size*amount,depth)
    for lower,upper,wide,narrow,color in [(-.56,-.43,.21,.21,ink),(-.43,-.28,.22,.325,gold),(-.28,.32,.325,.325,"ffd37c"),(.32,.46,.325,.2,gold),(.46,.55,.21,.21,ink)]:
        beam(level(lower),level(upper),wide*size,color,12,narrow*size)
    for index in range(8):
        angle=index*pi/4
        shift=point(cos(angle)*size*.323,0,sin(angle)*size*.323)
        beam(level(-.31)+shift,level(.34)+shift,.014,red,5)
    for band in [-.38,-.32,.32,.38]:
        beam(level(band),level(band+.023),.329*size,red,12)
    beam(level(-.58),level(-.84),.042,red,7,.065)

def herbs(left,base,depth,tone):
    post(left,base,depth,.147,.398,"975329")
    post(left,base+.135,depth,.043,.415,"e3b46b")
    post(left,base+.176,depth,.009,.38,"71412c")
    for sample in range(61):
        angle=sample*2.39996
        reach=.044*math.sqrt(sample)
        center=point(left+reach*cos(angle),base+.226+(.33-reach)*.23,depth+reach*sin(angle))
        beam(center,center+point(.054*cos(angle),.077,.065*sin(angle)),.052,random.choice(tone),5,.026)

def plant(left,depth,scale=1):
    pot(left,0,depth,.84*scale,"336464")
    for index in range(26):
        angle=2.4*index
        start=point(left,.67*scale,depth)
        axis=point(cos(angle),0,sin(angle))*scale
        normal=point(-sin(angle),0,cos(angle))*scale
        length=random.uniform(.36,1.26)*scale
        mid=start+axis*.24+point(0,length*.64,0)
        end=start+axis*random.uniform(.32,.85)+point(0,length,0)
        face([start,mid+normal*.096,end,mid-normal*.096],random.choice(["6a9538","569243","adc354","27563f"]))

def books(left,base,depth,count):
    for index in range(count):
        shift=random.uniform(-.057,.057)
        height=base+.088*index
        tint=random.choice([teal,"263251","6c2324","314051"])
        box(left+shift,height+.039,depth,.51,.066,.39,ivory)
        box(left+shift,height+.078,depth,.54,.024,.414,tint)
        box(left+shift-.19,height+.04,depth,.042,.083,.416,tint)

def table(left,depth,width,span):
    for side in [-1,1]:
        for end in [-1,1]:
            box(left+side*(width*.5-.135),.46,depth+end*(span*.5-.105),.108,.92,.108,walnut)
        box(left,.748,depth+side*(span*.5-.11),width-.14,.16,.073,cedar)
        box(left+side*(width*.5-.13),.29,depth,.094,.09,span-.14,walnut)
    box(left,.916,depth,width,.129,span,cedar)
    box(left,.98,depth,width+.08,.038,span+.05,bronze)

lace="602f22"
