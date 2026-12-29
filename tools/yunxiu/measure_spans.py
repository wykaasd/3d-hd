"""Orthogonal spans of the original Luoxia walkable heightfield.
The irregular, switchback paths use the engine sampling in survey_ridge.gd.
"""
import json
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/"blender/yunxiu/ridge"
OUT.mkdir(exist_ok=True,parents=True)
source=json.loads((ROOT/"luoxia.json").read_text(encoding="utf8"))
solids=[]
floors=[]
spots=[]
routes=[]
for i,location in [(2,"照枫湖"),(10,"听瀑栈道")]:
    route=source['routes'][i]
    (x,z,y),(X,Z,Y)=route['points']
    assert Y==y
    r=route['width']*.5
    if route['kind']=='arch':
        assert x==X
        lo=min(z,Z)
        def crown(a):return y+1.36*(1-((a+99.)/8.)**2)
        rail=(lo,lo+16)
        for j in range(16):
            a=lo+j
            floors.append(dict(name=location+str(j+1),x=x-r,X=x+r,z=a,Z=a+1,y=crown(a),end=crown(a+1),axis="z",type="ramp",thickness=.18))
        for t in [x-r,x+r-.137]:
            for j in range(16):
                h=crown(lo+j)
                solids.append(dict(kind='box',x=t,X=t+.137,z=lo+j,Z=lo+j+1,y=h,top=h+.866,tint='8e887e'))
        line=[[x,lo+j,crown(lo+j)] for j in range(1,16)]
    else:
        assert z==Z
        floors.append(dict(name=location,x=x,X=X,z=z-r,Z=z+r,y=y,type="bridge"))
        for t in [z-r,z+r-.131]:
            solids.append(dict(kind='box',x=x,X=X,z=t,Z=t+.131,y=y,top=y+.88,tint='835235'))
        line=[[x+.57,z,y],[134,z,y],[X-.57,z,y]]
    routes.extend([line,list(reversed(line))])
    for title,pt in zip(["入口","桥心","出口"],[line[0],line[len(line)//2],line[-1]]):
        spots.append([location+title]+pt)
    mid=line[len(line)//2]
    routes.append([mid,[mid[0]+(3 if i==2 else 0),mid[1]+(0 if i==2 else 3),mid[2],False]])
for x,z,w,d,y in source['pools'][:2]:
    solids.append(dict(kind='water',x=x-w,X=x+w,z=z-d,Z=z+d,y=y-.35,top=y,tint="457c94"))
# The broken end is intentionally impassable. Only the southern stub has a path.
floors.append(dict(name="断桥南段",x=208.55,X=211.45,z=-165,Z=-160,y=28.5,type="bridge"))
floors.append(dict(name="断桥北段",x=208.55,X=211.45,z=-179,Z=-174,y=28.5,type="bridge"))
routes.extend([[[210,-160.5,28.5],[210,-164.2,28.5]],[[210,-164.2,28.5],[210,-175,28.5,False]]])
spots.append(["南桥头",210,-162,28.5])
world=dict(version=1,name="落霞岭 · 古桥与栈道",player=dict(height=1.64,radius=.28,step=.29),
           floors=floors,spots=spots,solids=solids,camera=dict(pitch=25.61,distance=23.48,fov=35.,lift=2.24,ahead=1.55))
for n,obj in [('world',world),('routes',routes)]:
    (OUT/(n+'.json')).write_bytes((json.dumps(obj,ensure_ascii=False,indent=1)+'\n').encode())
