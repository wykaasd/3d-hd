"""Tangmen's continuous mountain axis, switchback terraces and bridges."""
import sys
from pathlib import Path
from math import pi, sin, cos, tau
from random import Random
import bpy

HERE=Path(__file__).resolve().parent
sys.path.insert(0,str(HERE))
from tang_school import (beam, box, face, p, up, turned, disc, lantern, complete,
                         timber, ink, red, gold, brass, pale, grey, slate, balustrade)
from tang_gate import canopy, feather, INDIGO, PINE, JADE

rng=Random(116)
stone=['b3aa9b','b9b29f','b1ada1','aca99e','c4bcac','aca99b']

def floor(x0,z0,x1,z1,y,cols,rows):
    dx,dz=(x1-x0)/cols,(z1-z0)/rows
    box((x0+x1)/2,y-.165,(z0+z1)/2,x1-x0,.335,z1-z0,'696b68')
    for j in range(rows):
        for k in range(cols):
            x,z=x0+dx*(k+.5),z0+dz*(j+.5)
            face([p(x+a*(dx-.024),y+.016,z+b*(dz-.021)) for a,b in
                  [(-.5,.5),(.5,.5),(.5,-.5),(-.5,-.5)]],rng.choice(stone))

def parapet(a,b,count):
    for j in range(count+1):
        q=a.lerp(b,j/count)
        turned(q,[(0,.21,grey),(.22,.207,pale),(.25,.172,slate),(.93,.13,pale),
                  (1.04,.19,grey),(1.13,.184,pale),(1.21,.123,brass),(1.35,.028,gold)],6)
    for y,w,col in [(.21,.12,grey),(.73,.044,brass),(.86,.088,pale)]:
        beam(a+up*y,b+up*y,w,col,6)
    for j in range(count*3):
        q=a.lerp(b,(j+.5)/(count*3))
        beam(q+up*.25,q+up*.74,.048,pale,4)

def pillar(x,z,h):
    turned(p(x,0,z),[(0,.52,grey),(.35,.56,pale),(.49,.42,grey),(.56,.38,gold),
        (.77,.29,PINE),(.91,.28,brass),(h-.98,.18,red),(h-.88,.28,gold),
        (h-.7,.39,PINE),(h-.55,.52,brass),(h+.04,.39,'ffbd57'),
        (h+.1,.57,INDIGO),(h+.24,.61,PINE),(h+.47,.20,slate),
        (h+.55,.18,gold),(h+.84,.03,brass)],8)
    for k in range(4):
        d=p(cos(k*pi*.5),0,sin(k*pi*.5))
        beam(p(x,h-.5,z)+d*.49,p(x,h+.06,z)+d*.4,.04,brass)
        beam(p(x,h+.19,z)+d*.5,p(x,h+.52,z)+d*.79,.076,gold,5,.01)

def stair(tag,z,y,run,rise,w,n):
    dz,dy=run/n,rise/n
    for j in range(n):
        h=(j+1)*dy+.014
        at=-(j+.5)*dz
        box(0,h-.228,at,w,.456,dz+.002,'9a978a' if j%2 else 'b1ab9e')
        box(0,h-.028,at+dz*.5,w,.046,.032,pale)
        # Wide central procession runner with bronze edge binding.
        box(0,h-.17,at,2.72,.372,dz+.047,'84322a' if j%4 else '933b26')
        for s in [-1,1]:
            box(1.27*s,h-.14,at,.085,.316,dz+.051,gold)
            box(s*w*.5,h-.18,at,.48,.47,dz+.044,grey)
            if j%6==3:
                box(.85*s,h-.012,at,.27,.042,dz+.054,brass)
    for s in [-1,1]:
        a,b=p(s*w*.5,dy,0),p(s*w*.5,rise,-run)
        parapet(a,b,10 if n>30 else 6)
        for j in range(3):
            q=a.lerp(b,j*.5)
            turned(q,[(0,.31,grey),(1.21,.26,pale),(1.29,.32,brass),(1.37,.34,slate),
                      (1.88,.28,'ffb055'),(1.92,.42,INDIGO),(2.13,.17,PINE),(2.38,.01,gold)])
    complete(tag,164,z,y)

def span(name,x0,x1,z,y0,y1,width):
    start=p(0,0,0)
    end=p(x1-x0,y1-y0,0)
    n=round((x1-x0)*3.8)
    for j in range(n):
        a,b=start.lerp(end,j/n),start.lerp(end,(j+.987)/n)
        side=p(0,0,width*.5)
        top=up*.024
        face([a+side+top,b+side+top,b-side+top,a-side+top],rng.choice([timber,'905539','9c613b','714536']))
    for s in [-1,1]:
        v=p(0,0,s*(width*.5-.08))
        for k in [-.25,-.06,.83]:
            beam(start+v+up*k,end+v+up*k,.115 if k<0 else .08,timber if k<0 else red)
        beam(start+v+up*.72,end+v+up*.72,.035,gold)
        for j in range(7):
            q=start.lerp(end,j/6)+v
            turned(q,[(-.36,.115,PINE),(-.18,.12,ink),(.82,.096,red),
                      (.91,.129,gold),(1.04,.103,brass),(1.21,.02,PINE)])
            if j in [0,6] and not (name=="CloudBridge" and j==0):
                beam(q+up*1.2,q+up*3.3,.096,red)
                beam(q+up*3.3,q+up*3.3+p(0,0,.63*s),.075,brass)
                lantern(q+up*3.3+p(0,0,.56*s),1.1)
            if j in [1,5]:
                beam(q-up*.25,q-up*7,.28,timber,8)
                r=start.lerp(end,.47 if j==1 else .53)+v
                beam(q-up*3.1,r-up*.25,.19,red,6)
    complete(name,x0,z,y0)

def approach():
    floor(-18.,-4.5,-8.5,8.2,0,7,14)
    floor(8.5,-4.5,16.,8.2,0,6,14)
    for lo,hi in [(-17.8,-8.5),(8.5,15.8)]:
        for z in [-2.8,4.8]:
            box((lo+hi)*.5,.023,z,hi-lo,.008,.19,INDIGO)
            box((lo+hi)*.5,.029,z+.09,hi-lo,.009,.038,brass)
    for x in [-17.85,15.85]:
        parapet(p(x,0,-4.4),p(x,0,-1.),2)
        parapet(p(x,0,3.05),p(x,0,8.3),3)
        parapet(p(x,0,8.3),p(-11.98 if x<0 else 11.98,0,8.3),3)
    complete('OuterPaving',164,-154,23.3)
    for s in [-1,1]:
        # Side galleries stand on solid granite walls with inset grilles.
        box(0,-2.22,0,11.97,4.4,6.47,grey)
        for y in [-4.11,-3.79,-.36,-.15]:
            box(0,y,0,12,.16,6.61,pale if y<-.2 else slate)
        for j in range(5):
            x=(j-2)*2.22
            box(x,-2.03,3.258,1.94,2.72,.1,'45494a')
            box(x,-2.03,3.333,1.74,2.49,.07,INDIGO)
            for k in range(-2,3):
                box(x+k*.275,-2.03,3.4,.07,2.39,.09,brass)
            for k in [-1,1]:
                box(x,-2.03+k*.78,3.42,1.74,.08,.065,gold)
            if j%2==0:lantern(p(x,-.31,3.86),1.46)
        complete('WingBase'+str(s),164+12*s,-162.25,27.55)
        pillar(0,0,5.22)
        complete('ProcessionLamp'+str(s),164+s*6.5,-157.8,23.3)
    stair('Ascension',-158.5,23.3,10,12.5,10.,50)
    stair('UpperStair',-173.5,35.8,6.5,5,12.,26)
    floor(-12,-3.5,9,1.5,0,16,7)
    for s in [-1,1]:
        for z in [.86,-2.95]:
            box(0,.027,z,18,.016,.119,INDIGO)
        for x in [2.6,3.15]:
            box(s*x,.033,-1,.10,.015,4.9,gold if x<3 else INDIGO)
    complete('MidPaving',164,-170,35.8)
    for s in [-1,1]:
        pillar(0,0,5.9)
        complete('StairLamp'+str(s),164+s*7.22,-172.85,35.8)

def upper_court():
    floor(-17,-7,17,4,0,24,12)
    for s in [-1,1]:
        for z in [3.3,3.58]:
            box(0,.024,z*s,33.56,.011,.115,PINE if z>3.5 else brass)
        for x in [4.16,4.42,9.1,9.44]:
            box(s*x,.031,0,.16,.015,7.7,INDIGO if x in [4.16,9.44] else brass)
        parapet(p(s*6.51,0,3.87),p(s*16.8,0,3.87),6)
    for r,inner,c in [(3.15,2.87,INDIGO),(2.82,2.71,gold),(2.57,2.51,PINE),
                      (.74,.60,INDIGO),(.59,0,brass)]:
        disc(0,.038,0,r,c,inner)
    for j in range(16):
        a=j*tau/16
        v=p(sin(a),0,cos(a))
        cross=v.cross(up)
        for width,h,r1,r2,col in [(.286,.042,.79,2.44,brass),(.211,.048,.93,2.29,PINE),
                                  (.133,.054,1.32,2.02,JADE)]:
            pts=[v*r1,1.77*v+cross*width,v*r2,1.77*v-cross*width]
            face([q+up*h for q in pts],col)
    complete('InnerPaving',164,-184,40.8)
    for s in [-1,1]:
        pillar(0,0,4.88)
        complete('PalaceLamp'+str(s),164+s*7.94,-181.,40.8)
        # Small square incense pavilions mark the two corners.
        for x in [-1.42,1.42]:
            for z in [-1.42,1.42]:
                turned(p(x,0,z),[(0,.23,grey),(.29,.286,pale),(.39,.15,gold),
                                  (3.61,.14,red),(3.78,.24,brass),(4.06,.24,PINE)])
        canopy(4.10,2.61,2.61,.31,.31,2.46,1.16,16)
        turned(up*6.51,[(0,.29,PINE),(.37,.25,brass),(.61,.17,JADE),(1.29,.015,gold)])
        turned(p(0,0,0),[(0,.62,grey),(.34,.52,gold),(.65,.44,PINE),
                         (1.16,.81,brass),(1.49,.83,PINE),(1.65,.66,gold),(2.1,.056,INDIGO)])
        complete('Incense'+str(s),164+s*13.55,-187.8,40.8)

def build():
    from estate_palace import build_palace
    from estate_east import build_east
    from estate_west import build_west
    approach()
    upper_court()
    span('ForgeBridge',137,147,-153,27.6,23.3,3.8)
    span('TowerBridge',180,192,-184,40.8,43.8,4)
    span('CloudBridge',139,148,-186,43,40.8,3.2)
    build_palace()
    build_east()
    build_west()
    from estate_banners import build_banners
    from estate_disciples import build_disciples
    build_banners()
    build_disciples()
    for i,x in enumerate((114.75,123.8)):
        turned(p(0,0,0),[(0,.33,timber),(.08,.33,ink),(.44,.29,timber),
                        (.47,.31,brass),(.51,.24,slate),(.69,.18,ink)],8)
        box(0,.712,0,.94,.12,.394,'3d3c46')
        box(0,.805,0,.503,.068,.191,'ff8228')
        beam(p(-.47,.704,0),p(-.771,.75,0),.094,slate,6,.02)
        complete('Anvil'+str(i),x-.42,-152.92,27.60)
    bpy.context.view_layer.update()
    print('ESTATE',len(bpy.data.objects),'objects',sum(len(o.data.polygons) for o in bpy.data.objects),'faces')
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'estate.blend'),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(HERE.parent/'models'/'estate.glb'),
                export_format='GLB',export_apply=True,export_animations=False,export_vertex_color='MATERIAL')

if __name__=='__main__':
    build()
