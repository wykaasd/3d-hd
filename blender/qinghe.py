import bpy, math, random, json
from pathlib import Path
from math import pi, sin, cos
from mathutils import Vector

random.seed(1845)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version=0
root=Path(__file__).resolve().parents[1]
layout=json.loads((root/"layout.json").read_text(encoding="utf-8"))
groups={}
section="Quay"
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

def light(left,up,depth,size=1):
    def loc(level):
        return point(left,up+level*size,depth)
    beam(loc(-.61),loc(.54),.022*size,gold)
    for top,base,wide,narrow in [(-.33,-.39,.15,.15),(-.2,-.33,.225,.125),(.17,-.2,.225,.225),(.32,.17,.13,.225),(.39,.32,.145,.145)]:
        beam(loc(base),loc(top),narrow*size,"e9471c" if wide>.15 or narrow>.15 else gold,10,wide*size)
    for level in [-.22,.21]:
        beam(loc(level),loc(level+.028),.224*size,"ffb23e",10)
    beam(loc(-.78),loc(-.41),.044*size,red,6,.015*size)

def tiled(left,up,depth,width,span,rise):
    for side in (-1,1):
        def roof(fraction,run):
            return point(left+fraction*width/2,up+rise*run**1.66+.39*abs(fraction)**4*(1-run*.54),depth+side*span*.5*(1-run))
        count=int(width*4.6)
        for index in range(count):
            start=-1+index*2/count
            end=-1+(index+1)*2/count
            for strip in range(4):
                lower=strip/4
                upper=(strip+1)/4
                row=[roof(start,lower),roof(end,lower),roof(end,upper),roof(start,upper)]
                face(row if side>0 else row[::-1],random.choice([tile,"324851","31454b"]))
                if index%2==0 or index==count-1:
                    beam(row[0],row[3],.038,ridge,5)
            beam(roof(start,0),roof(end,0),.095,ink,6)
            beam(roof(start,0)+point(0,-.125,0),roof(end,0)+point(0,-.125,0),.052,cedar,6)
        beam(roof(-1,1),roof(1,1),.118,tile)
        for end in (-1,1):
            beam(roof(end,0),roof(end,0)+point(end*.27,.31,side*.16),.098,ridge,6,.016)

def house(left,depth,width,floors,tone):
    base=.19
    height=base+3.22*floors
    box(left,base+.17,depth-2.34,width+.22,.38,5.04,ash)
    box(left,height/2+.1,depth-2.4,width-.14,height-.18,4.7,ivory)
    for tier in range(floors):
        bottom=base+tier*3.22
        facade=depth+.06
        box(left,bottom+1.62,facade,width,2.75,.11,cedar)
        for band in [.23,.43,2.64,2.89,3.14]:
            box(left,bottom+band,facade+.06,width+.17,.106,.21,ink)
        for index in range(5):
            across=left+(index-2)*width/5
            panel=width/5
            box(across,bottom+1.64,facade+.09,panel-.16,1.82,.11,"edb96e" if tier or index in [0,4] else "9f6741")
            if tier or abs(index-2)>0:
                for slot in range(5):
                    box(across+panel*(slot-2)/5.6,bottom+1.64,facade+.174,.044,1.85,.064,ink)
                for bar in [1.1,1.34,2.08,2.32]:
                    box(across,bottom+bar,facade+.195,panel-.12,.052,.085,ink)
            else:
                box(across,bottom+1.46,facade+.16,panel-.1,2.24,.09,"251820")
        for index in range(6):
            across=left+width*(index/5-.5)
            post(across,bottom,facade+.26,3.22,.103,tone)
            post(across,bottom,facade+.26,.31,.153,ash)
            box(across,bottom+3,facade+.25,.31,.26,.57,ink)
        if tier:
            box(left,bottom+.06,depth+.58,width+.23,.18,1.32,cedar)
            for index in range(21):
                box(left+(index-10)*width/20,bottom+.46,depth+1.19,.057,.77,.065,tone)
            box(left,bottom+.81,depth+1.19,width+.16,.09,.15,ink)
        if tier<floors-1:
            tiled(left,bottom+2.96,depth-.12,width+.52,2.78,.62)
    tiled(left,height+.03,depth-2.3,width+.87,6.96,1.48)
    for side in [-1,1]:
        wall=left+side*(width/2-.04)
        for spacing in [-4.7,-2.35,-.1]:
            box(wall,height/2,depth+spacing,.14,height,.16,cedar)
        for tier in range(floors):
            floor=base+3.22*tier
            for band in [.45,2.77,3.13]:
                box(wall,floor+band,depth-2.37,.16,.115,4.84,ink)
            for pane in [-3.46,-1.18]:
                box(wall,floor+1.72,depth+pane,.12,1.28,1.34,teal)
                for bar in range(-3,4):
                    box(wall+side*.072,floor+1.72,depth+pane+bar*.197,.13,1.31,.06,cedar)
                for level in [1.03,1.48,2.33]:
                    box(wall+side*.092,floor+level,depth+pane,.19,.1,1.46,cedar)
        face([point(wall,height,depth-5.15),point(wall,height,depth+.54),point(wall,height+1.49,depth-2.3)],ivory)
        for back in [-5.08,.48]:
            beam(point(wall,height,depth+back),point(wall,height+1.45,depth-2.3),.13,cedar)
        box(wall,height+.6,depth-2.31,.21,1.5,.14,cedar)
    for tier in range(floors):
        floor=base+3.22*tier
        rear=depth-4.76
        for level in [.32,2.8,3.12]:
            box(left,floor+level,rear,width,.13,.18,cedar)
        for offset in [-.48,-.16,.16,.48]:
            box(left+width*offset,floor+1.6,rear,.137,3.2,.19,ink)
        for offset in [-.31,0,.31]:
            mid=left+width*offset
            box(mid,floor+1.73,rear,1.43,1.44,.11,"c99c5c" if tier else teal)
            for bar in range(-4,5):
                box(mid+bar*.16,floor+1.73,rear-.07,.051,1.46,.07,ink)
            for level in [1.0,1.42,2.42]:
                box(mid,floor+level,rear-.13,1.62,.082,.21,cedar)
    for level in range(3):
        box(left,.23+level*.096,depth+.57-level*.11,2.14-level*.17,.135,.49,["8e877e","b9aa94","989383"][level])
    if tone==red:
        for index in range(11):
            across=left+(index-5)*width*.083
            light(across,5.74-.31*cos(index*.63),depth+1.31,.83)
    elif tone==teal:
        for index in range(14):
            across=left+(index-6.5)*width*.065
            box(across,5.62,depth+1.2,width*.064,1.08,.051,teal)
            box(across,5.21,depth+1.23,width*.064,.047,.024,gold)
    box(left,2.8,depth+1.19,2.71,.79,.68,gold)
    box(left,2.8,depth+1.54,2.61,.68,.08,ink)
    for side in (-1,1):
        light(left+side*(width*.5-.53),2.49,depth+.94)

section="SevenStoreys"
center=133
def tower(radius,angle,up):
    return point(center+radius*sin(angle),up,-11.2+radius*cos(angle))
for level in range(4):
    post(center,.18+level*.215,-11.2,.22,6.48-level*.34,ash if level%2==0 else "c2bb9f")
for tier in range(7):
    base=1.04+tier*4.28
    radius=4.79-tier*.37
    top=base+3.27
    for side in range(8):
        angle=side*pi/4
        def edge(out,offset,height):
            return tower(out/cos(pi/8),angle-pi/8,height).lerp(tower(out/cos(pi/8),angle+pi/8,height),offset)
        def wall(out,low,high,color,start=0,end=1):
            face([edge(out,start,low),edge(out,end,low),edge(out,end,high),edge(out,start,high)],color)
        wall(radius,base,top,red)
        wall(radius+.02,base+.47,top-.44,"673422")
        for window in range(4):
            start=window/4+.02
            wall(radius+.05,base+.84,top-.72,"ffca78" if (side+window+tier)%4 else "ea9240",start,start+.205)
            for col in range(4):
                offset=start+col*.056
                wall(radius+.07,base+.84,top-.72,ink,offset,offset+.014)
        for shift in [1.17,2.22]:
            wall(radius+.08,base+shift,base+shift+.09,ink)
        if not tier and side==0:
            wall(radius+.1,base,top-.25,ink,.23,.77)
            wall(radius+.11,base+.05,top-.39,"571d1a",.25,.75)
            wall(radius+.13,base+.03,top-.38,gold,.495,.505)
        for offset in [0,.5]:
            if offset and not tier and side==0: continue
            beam(edge(radius+.15,offset,base),edge(radius+.15,offset,top),.135,red)
            for band in [.15,2.71,3.03]:
                beam(edge(radius+.15,offset,base+band),edge(radius+.15,offset,base+band+.1),.163,gold)
        for height,tint,wide in [(base,ink,.16),(base+.14,gold,.056),(top-.25,teal,.15),(top,cedar,.18)]:
            beam(edge(radius+.17,0,height),edge(radius+.17,1,height),wide,tint)
        if tier:
            for offset in range(9):
                beam(edge(radius+.43,offset/9,base),edge(radius+.43,offset/9,base+.61),.045,red,5)
            beam(edge(radius+.43,0,base+.6),edge(radius+.43,1,base+.6),.075,gold)
        def roof(offset,run):
            inner=radius-.61 if tier<6 else .09
            rise=1.17 if tier<6 else 3.25
            return edge((radius+1.35)*(1-run)+inner*run,offset,top+rise*run**1.68+.75*abs(offset*2-1)**3*(1-run)**2)
        for slot in range(16):
            first=slot/16
            last=(slot+1)/16
            for band in range(5):
                lower=band/5
                upper=(band+1)/5
                outer=roof(first,lower)
                inner=roof(first,upper)
                face([outer,roof(last,lower),roof(last,upper),inner],tile if slot%2 else "334d57")
                if slot%2==0:
                    beam(outer,inner,.082 if not slot else .036,ridge if slot else gold,5)
            beam(roof(first,0),roof(last,0),.074,gold,6)
            beam(roof(first,0)+point(0,-.14,0),roof(last,0)+point(0,-.14,0),.1,teal)
        horn=roof(0,0)
        beam(horn,horn+point(0,.49,0),.118,gold,8,.01)
        beam(horn,horn-point(0,.58,0),.025,gold)
        beam(horn-point(0,.84,0),horn-point(0,.58,0),.13,gold,8,.046)
        if side in (0,1,7):
            anchor=edge(radius+.4,.13,top-.62)
            light(anchor.x,anchor.z,-anchor.y,.84)
post(center,32.4,-11.2,3.54,.134,gold)
for level in range(6):
    post(center,33+level*.39,-11.2,.18,.63-level*.077,gold)
box(center,3.56,-5.57,2.6,.82,.76,gold)
box(center,3.56,-5.18,2.49,.72,.12,teal)

section="WestGate"
for side in [-1,1]:
    for distance in [2.15,4.19]:
        left=103.63+side*distance
        tall=4.98 if distance<3 else 3.74
        post(left,.18,-.72,tall,.222,red)
        post(left,.18,-.72,.66,.395,ash)
        for up in [.88,2.99,tall-.39]:
            post(left,up,-.72,.092,.246,gold)
        box(left,tall,-.72,.86,.21,1.13,teal)
    across=103.63+side*3.15
    tiled(across,3.94,-.72,2.72,2.62,.88)
    box(across,3.47,-.72,2.3,.58,.35,teal)
    light(across,2.54,.03,1.08)
    light(103.63+side*1.65,3.36,.32,1.24)
    beam(point(103.63+side*2.1,3.12,-.72),point(103.63+side*1.12,4.26,-.72),.132,cedar)
box(103.63,4.54,-.72,5.14,1.09,.32,teal)
for up in [4,4.91,5.14]:
    box(103.63,up,-.72,5.55,.12,.63,gold if up==4.91 else red)
box(103.63,4.5,-.35,2.76,.98,.28,gold)
box(103.63,4.5,-.18,2.61,.86,.16,ink)
tiled(103.63,5.27,-.72,6.41,3.53,1.24)
section="Bridge"
def height(left):
    return .19+.85*max(0,1-((left-94)/5)**2)
for index in range(40):
    left=89+index*.25
    up=height(left+.125)
    box(left+.125,up-.22,3,.25,.44,5,random.choice(["bdb499","b6af9c","acac9e"]))
    for depth in [.58,5.42]:
        box(left+.125,up-.44,depth,.255,.89,.29,ash)
        if index%5==0:
            for level in [.39,.69]:
                beam(point(left,height(left)+level,depth),point(left+1.25,height(left+1.25)+level,depth),.067,"9d9482")
for index in range(9):
    left=89+index*1.25
    for depth in [.58,5.42]:
        post(left,height(left),depth,.91,.125,ash)
        post(left,height(left)+.85,depth,.12,.16,ivory)
        if index in [0,8]:
            post(left,.95,depth,1.73,.077,ink)
            light(left,2.33,depth,.93)
for left in [90,98]:
    box(left,-1.2,3,1.89,2.72,4.95,ash)
def stall(left,depth,tone,fruit):
    box(left,.61,depth,3.1,.86,1.09,cedar)
    for index in range(12):
        box(left+(index-5.5)*.25,.65,depth+.557,.22,.77,.045,"8f5735")
    box(left,1.07,depth,3.36,.14,1.34,ink)
    for side in [-1,1]:
        post(left+side*1.47,0,depth-.29,2.78,.072,cedar)
    for index in range(13):
        start=left-1.75+index*.27
        color=tone if index%3 else ("925139" if tone=="ae3d27" else "b4824e")
        face([point(start,2.41,depth+.84),point(start+.28,2.41,depth+.84),point(start+.28,2.91,depth-.76),point(start,2.91,depth-.76)],color)
        box(start+.136,2.321,depth+.84,.271,.22,.05,color)
        box(start+.136,2.247,depth+.872,.27,.032,.02,"f7c278")
    for index in range(3):
        post(left+index-1,1.15,depth,.137,.447,"cc924b")
        for piece in range(13):
            post(left+index-1+random.uniform(-.27,.27),1.26+random.uniform(0,.12),depth+random.uniform(-.22,.22),.17,.128,fruit if index!=1 else "edab48")

for index,(shade,stories) in enumerate([(cedar,1),(red,2),(teal,2),(ink,1)]):
    section="House"+str(index)
    house(0,2.35,layout["widths"][index],stories,shade)
for index,(tone,fruit) in enumerate([(teal,"87ad55"),("ae3d27","d74426"),("36567b","dab06b"),("ba823c","95622a")]):
    section="Stand"+str(index)
    stall(0,0,tone,fruit)
section="Lamp"
post(0,.19,0,.4,.45,ash)
post(0,.59,0,3.47,.148,ink)
post(0,3.74,0,.26,.35,teal)
light(0,4.55,0,1.21)
post(0,5.1,0,.23,.44,tile)
section="Festival"
for side in (-1,1):
    post(side*4.6,.19,0,5.53,.108,cedar)
    post(side*4.6,.19,0,.48,.23,ash)
    for level in (4.81,5.18,5.66):
        post(side*4.6,level,0,.08,.17,gold)
def sag(distance):
    return 4.64+.94*(distance/4.6)**2
for step in range(-8,8):
    beam(point(step*.575,sag(step*.575),0),point((step+1)*.575,sag((step+1)*.575),0),.026,ink,6)
for index in range(-3,4):
    light(index*1.15,sag(index*1.15)-.4,0,.87 if index%2 else 1.06)
section="Cargo"
for left,depth,up in [(-.45,0,.19),(.45,.05,.19),(.41,.03,.97)]:
    box(left,up+.38,depth,.82,.76,.8,"985832")
    for side in (-1,1):
        for level in (.07,.68):
            box(left,up+level,depth+.406*side,.84,.09,.035,"d0924e")
            box(left+.418*side,up+level,depth,.03,.09,.82,"d0924e")
        for offset in (-.34,.34):
            box(left+offset,up+.38,depth+.416*side,.077,.74,.045,"c37b3b")
        beam(point(left-.31,up+.12,depth+.43*side),point(left+.31,up+.64,depth+.43*side),.055,"b97a43",4)
for left in (-.42,.27):
    post(left,.19,.86,.72,.323,cedar)
    for level in (.24,.7,.86):
        post(left,level,.86,.044,.342,ink)
    post(left,.886,.86,.033,.28,"cf935c")
section="Banner"
post(0,.19,0,4.25,.062,cedar)
post(0,.19,0,.41,.22,ash)
beam(point(-.19,4.22,0),point(1.37,4.22,0),.059,ink)
for offset in [.24,.41,.58,.75,.92,1.09]:
    base=1.85+abs(.665-offset)*.69
    end=.12*sin(offset*6)
    face([point(offset-.085,4.21,0),point(offset+.085,4.21,0),point(offset+.085,base,end),point(offset-.085,base,end)],"b72c18")
    box(offset,base+.08,end,.164,.115,.042,gold)
    box(offset,4.02,0,.16,.083,.042,gold)
light(1.32,3.92,0,.48)
section="Parapet"
for offset in [-1,1]:
    post(offset,.19,0,.89,.113,ash)
    post(offset,1.08,0,.08,.152,ivory)
box(0,.84,0,2,.092,.136,cedar)
box(0,.46,0,2,.079,.1,cedar)
section="Wall"
box(0,1,0,3,2,.39,ivory)
box(0,.38,0,3.03,.56,.49,ash)
box(0,2.09,0,3.14,.21,.58,tile)
for step in range(-8,9):
    beam(point(step*.18,2.21,-.31),point(step*.18,2.21,.31),.047,ridge)
section="Barge"
box(0,.04,0,5.28,.39,1.59,cedar)
for side in [-1,1]:
    box(0,.28,side*.79,5.56,.31,.15,ink)
    beam(point(side*2.61,.12,0),point(side*3.26,.48,0),.27,cedar,8,.08)
    for count in range(-4,5):
        box(count*.31,.82,side*.65,.058,.93,.061,cedar)
box(0,.78,0,2.59,1,1.27,"cc985a")
tiled(0,1.21,0,3.16,1.9,.31)
light(-1.25,.94,.69,.43)
def jar(left,base,depth,size,color):
    for bottom,top,lower,upper,tint in [(0,.45,.21,.32,color),(.45,.59,.32,.19,color),(.59,.7,.19,.16,color),(.7,.75,.19,.19,gold),(.75,.79,.21,.21,red)]:
        beam(point(left,base+size*bottom,depth),point(left,base+size*top,depth),lower*size,tint,10,upper*size)
    post(left,base+.79*size,depth,.038,.14*size,ink)

def table(left,depth,width,span):
    for side in [-1,1]:
        for end in [-1,1]:
            box(left+side*(width/2-.1),.58,depth+end*(span/2-.1),.089,.78,.089,cedar)
        box(left,.8,depth+side*(span/2-.1),width,.12,.08,ink)
    for row in range(5):
        box(left,.97,depth+(row-2)*span*.2,width,.104,span*.196,random.choice(["ab683b","a75e35","88502f"]))

section="Teahouse"
table(0,0,1.65,.88)
for side in [-1,1]:
    box(0,.58,side*.79,1.34,.11,.33,"9c6239")
    for end in [-1,1]:
        box(.48*end,.37,side*.79,.17,.42,.22,cedar)
        post(.45*end,1.023,.3*side,.115,.067,ivory)
        post(.45*end,1.14,.3*side,.006,.054,"78402a")
jar(0,1.03,0,.56,"34636a")
post(-.44,1.03,0,.041,.178,ivory)
post(-.44,1.072,0,.026,.139,"d77b2b")

section="Wine"
for across,depth,size in [(-.57,-.27,1.45),(.37,-.24,1.69),(.04,.48,1.13),(.73,.52,.87),(-.59,.45,.82)]:
    jar(across,.19,depth,size,"572a23" if size>1 else "365754")
    box(across,.19+.42*size,depth+.314*size,.225*size,.213*size,.025,"c63b23")

section="Remedies"
table(0,0,2.87,1.01)
for index in range(3):
    across=(index-1)*.96
    post(across,1.02,0,.14,.456,"d89b51")
    post(across,1.16,0,.012,.421,"81442d")
    for sample in range(43):
        angle=sample*2.39996
        radius=.056*math.sqrt(sample)
        center=point(across+cos(angle)*radius,1.2+random.uniform(0,.048),sin(angle)*radius)
        beam(center,center+point(.077*cos(sample),.048,.12*sin(sample)),.052,random.choice([["697230","a7b550"],["e0aa51","edcb7d"],["b43d23","e4782d"]][index]),5,.014)
for offset in (-1.27,1.27):
    post(offset,.19,-.5,2.36,.04,"b47732")
beam(point(-1.3,2.45,-.5),point(1.3,2.45,-.5),.039,cedar)
for across in [-1,-.64,.12,.53,1.02]:
    for offset in [-.12,0,.12]:
        beam(point(across,2.44,-.5),point(across+offset,1.96+random.uniform(-.14,.06),-.44),.025,random.choice(["556b33","98a53c","bd823d"]),6,.087)

section="Steamer"
table(0,0,2.2,1.04)
for side in [-.53,.53]:
    top=1.03
    for layer in range(3 if side>0 else 1):
        post(side,top,0,.23,.429,"cb884b")
        post(side,top+.16,0,.035,.438,"ffcf71")
        post(side,top+.22,0,.025,.44,cedar)
        top+=.244
    for index in range(7):
        radius=.246 if index else 0
        center=point(side+radius*cos(index*pi/3),top,radius*sin(index*pi/3))
        beam(center,center+point(0,.094,0),.095,"f2cea0",8,.108)
        beam(center+point(0,.094,0),center+point(0,.162,0),.108,"fff2c8",8,.021)

section="Parasol"
post(0,.19,0,3.55,.045,cedar)
post(0,.19,0,.24,.214,ash)
for index in range(24):
    def spoke(step,radius):
        angle=step*pi/12
        return point(radius*cos(angle),3.56-.147*radius-.089*radius*radius,radius*sin(angle))
    for start,end in [(0,.63),(.63,1.43),(1.43,1.49),(1.49,1.66)]:
        face([spoke(index,start),spoke(index+1,start),spoke(index+1,end),spoke(index,end)],"f3c56e" if start==1.43 else ["b73825","d14927","bf3f24"][index%3])
        beam(spoke(index,start),spoke(index,end),.016,"f1a253",4)
post(0,3.56,0,.15,.078,gold)

section="Handcart"
box(0,.82,0,1.59,.17,2.37,cedar)
for side in [-1,1]:
    for row in range(3):
        box(.77*side,.94+row*.14,0,.073,.13,2.35,"ac6c3a")
    beam(point(.54*side,.76,-1.1),point(.54*side,.46,2.35),.08,ink)
    def rim(index):
        return point(.923*side,.86+.67*sin(index*pi/8),.67*cos(index*pi/8))
    for index in range(16):
        beam(rim(index),rim(index+1),.062,ink,5)
        if index%2==0: beam(point(.923*side,.86,0),rim(index),.049,"bd8445",5)
    for row in range(3):
        jar(.34*side,.92,(row-1)*.71,1.1,random.choice(["845132","364e50"]))

section="Garden"
for layer in range(42):
    across=random.uniform(-1.24,1.24)
    depth=random.uniform(-.52,.52)
    tall=random.uniform(.18,.68)
    base=point(across,.19,depth)
    for leaf in range(6):
        angle=leaf*pi/3+layer
        ray=point(cos(angle),0,sin(angle))
        tangent=point(-sin(angle),0,cos(angle))
        mid=base+ray*.13+point(0,tall*.74,0)
        face([base,mid-tangent*.092,base+ray*.32+point(0,tall,0),mid+tangent*.092],random.choice(["365540","637638","97a638","778b34","bbaf3c"]))
    if layer%3==0:
        beam(base,base+point(0,tall+.14,0),.014,"517233",4)
        for angle in range(5):
            center=base+point(0,tall+.12,0)
            beam(center,center+point(.075*cos(angle*1.256),.043,.075*sin(angle*1.256)),.026,"ffda73" if layer%2 else "fb9159",4,.051)

for variant,cloth in enumerate(["813421","246269","445477","b67736"]):
    section="Awning"+str(variant)
    for index in range(9):
        left=(index-4)*.345
        face([point(left-.174,2.48,0),point(left+.174,2.48,0),point(left+.174,2.15,1.14),point(left-.174,2.15,1.14)],cloth)
        box(left,2.03,1.13,.342,.24,.039,cloth)
        box(left,1.94,1.152,.342,.025,.01,"f6c57c")
        if index%3==1:
            box(left,2.061,1.154,.091,.086,.012,"f6c57c")
    for side in [-1,1]:
        post(1.46*side,.19,1.11,1.99,.044,cedar)
        beam(point(1.46*side,2.13,1.12),point(1.46*side,2.55,0),.045,cedar)
        light(1.31*side,1.81,1.11,.54)

mat=bpy.data.materials.new("Mineral colors")
mat.use_nodes=True
mat.use_backface_culling=False
shader=mat.node_tree.nodes.get("Principled BSDF")
shader.inputs["Roughness"].default_value=.89
node=mat.node_tree.nodes.new('ShaderNodeVertexColor')
node.layer_name="Paint"
mat.node_tree.links.new(node.outputs["Color"],shader.inputs["Base Color"])
for name,(vertices,faces,colors) in groups.items():
    origins={"SevenStoreys":(133,.19,-11.2),"WestGate":(103.63,.19,-.72),"Bridge":(94,.19,3),"Barge":(0,0,0)}
    pivot=point(*origins.get(name,(0,.19,0)))
    vertices=[vertex-pivot for vertex in vertices]
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    paint=mesh.color_attributes.new(name="Paint",type='BYTE_COLOR',domain='POINT')
    paint.data.foreach_set("color",[component for tint in colors for component in tint])
    model=bpy.data.objects.new(name,mesh)
    model.location.x=16*list(groups).index(name)
    bpy.context.collection.objects.link(model)
    mesh.materials.append(mat)
    print(name,len(faces))
bpy.ops.wm.save_as_mainfile(filepath=str(root/"blender/quarters.blend"))
bpy.ops.export_scene.gltf(filepath=str(root/"models/quarters.glb"),export_format='GLB',export_apply=True)
