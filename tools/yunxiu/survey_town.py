"""Immutable Qinghe placements plus a measured west market walk-through.
The planar western street can be certified with the rectangular blockout tools.
Sloped streets and the curved waterfront are verified in the real heightfield.
"""
from math import cos, sin, pi
from pathlib import Path
import json
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'blender/yunxiu/town'
OUT.mkdir(parents=True,exist_ok=True)
data=json.loads((ROOT/'layout.json').read_text(encoding='utf8'))
def save(name,content):
    (OUT/name).write_bytes((json.dumps(content,ensure_ascii=False,indent=1)+'\n').encode())
# Per-parcel uses. Keep the trading house, river sheds, schools and tea rooms
# distinct when their original footprints happen to be identical.
families=[
    {'Post':[0,9,16],'Reed':[3,21,38],'Loom':[12,48],'Garden':[7,24,26,28,35,36,40,50,59],
     'River':[42,45,53,55,57],'Theatre':[62]},
    {'Wine':[1,13],'Scroll':[4,27,33],'Forge':[5],'Pottery':[17],'Academy':[30,41],'Tea':[44,63]},
    {'Herbs':[2,61],'Silk':[11,14,43],'Guild':[15,19],'Overlook':[8,29,46,49,52],
     'Books':[31,37,58,60],'Court':[22,32,34,39]},
    {'Jewels':[6,10,18],'Home':[20,23,25],'Warehouse':[51,54,56],'Brew':[47]}]
kinds=['Tea','Produce','Cloth','Lantern','Kites','Bamboo','Paper','Cakes','Iron','Spices','Tea','Paper','Cakes',
       'Produce','Lantern','Kites','Fish','Spices','Fish','Bamboo']
lots=[]
for i,row in enumerate(data['houses']):
    x,z,rot,style,words=row
    keys=[key for key,indices in families[style].items() if i in indices]
    assert len(keys)==1
    lots.append({'n':i,'title':words,'point':[x,z],'turns':rot,'style':style,'model':'House'+str(style)+keys[0]})
stalls=[]
for i,(x,z,rot) in enumerate(data['stalls']):
    stalls.append({'n':i,'point':[x,z],'turns':rot,'model':'Stand'+kinds[i]})
save('parcels.json',dict(houses=lots,stalls=stalls,gates=data['gates'],tower=data['tower'],
    widths=data['widths'],bridges=data['bridges'],boats=data['boats']))
(ROOT/'yunxiu/parcels.json').write_bytes((OUT/'parcels.json').read_bytes())
solids=[]
def box(x,z,w,d,h,rot=0.,base=.19,kind='box',color='a0816a'):
    u,v=cos(-rot*pi/2),sin(-rot*pi/2)
    obj=dict(kind=kind,y=base,top=round(base+h,4),tint=color)
    if abs(rot-round(rot))<.00001:
        if int(rot)%2:w,d=d,w
        obj.update(dict(x=round(x-w/2,5),X=round(x+w/2,5),z=round(z-d/2,5),Z=round(z+d/2,5)))
        if kind=='house':
            obj.update(roof='gable',facing=['S','E','N','W'][round(rot)%4])
    else:
        obj.update(kind='box',outline=[[round(x+u*a*w/2-v*b*d/2,5),round(z+v*a*w/2+u*b*d/2,5)]for a,b in [(-1,-1),(-1,1),(1,1),(1,-1)]])
    solids.append(obj)
for x,z,rot,t,word in data['houses']:
    if not 100<x<161 or abs(z)>16.:continue
    box(x,z,data['widths'][t]+.78,6.1,8.25 if t in (1,2)else 5.03,rot,kind='house',color='c5a98a')
for x,z,rot in data['stalls']:
    if x<166 and abs(z)<15:box(x,z,4.08,2,2.72,rot,color='b46f43')
for s in [-4.19,-2.15,2.15,4.19]:
    box(105,3-s,1.12,1.12,4.19,color='923729')
box(105,3,3.77,9.61,2.58,base=4.04,color='344d61')
for s in [-1.,1.]:box(94,3+s*2.356,9.993,.192,.833,color='978c81')
floors=[dict(name='田东缓坡',x=78.6,X=80.,z=1.24,Z=5.32,y=0),
        dict(name='清河桥西岸',x=80.,X=87.,z=.5,Z=5.32,y=0,end=.19,type='ramp',axis='x'),
        dict(name='桥头茶寮',x=87.,X=89.,z=.5,Z=5.32,y=.19)]
def arch(x):return round(.19+1.36*(1.-((x-94.)/5)**2),5)
for i in range(16):
    x=89+10*i/16;end=x+.625
    floors.append(dict(name='清河桥'+str(i+1),type='ramp',axis='x',x=x,X=end,z=.5,Z=5.5,y=arch(x),end=arch(end),thickness=.259))
floors.append(dict(name='西市百铺街',x=99,X=163.1,z=-11.,Z=18.,y=.19))
solids.append(dict(kind='water',x=89.,X=99.,z=-12.,Z=18.,y=-.72,top=-.343,tint='447b80'))
sites=[['茶寮',84,3,.10857],['清河桥',94,3,1.55],['西门外',101,3,.19],['西市',114,3,.19],
    ['醉月楼',123,3,.19],['回春堂',136,2,.19],['云裳坊',135,10,.19],['竹器铺',146,4,.19],['墨香斋',156,1,.19]]
world=dict(version=1,name='清溪入城 · 西市与百铺街',player=dict(height=1.64,radius=.28,step=.29),floors=floors,
    solids=solids,spots=sites,camera=dict(pitch=30.36,distance=20.9,fov=35.,lift=1.42,ahead=1.55))
way=[[78.89,3,0],[80,3,0],[87,3,.19]]+[[89+i*.625,3,arch(89+i*.625)]for i in range(17)]
way.extend([[105,3,.19],[114,3,.19],[123,4,.19],[130,5,.19],[136,5,.19],[145,4,.19],[155,2,.19],[161,2,.19]])
routes=[way,list(reversed(way)),[[113,3,.19],[114.59,1.4,.19],[114.59,-1.97,.19],[113,-2,.19]],[[123,4,.19],[123,-1,.19]],[[136,4,.19],[136,.77,.19]],
    [[135,4,.19],[135,11,.19]],[[136,4,.19],[136,-3,.19,False]],[[94,3,1.55],[94,8,-.343,False]]]
save('world.json',world);save('routes.json',routes)
# Retain the original blockout line for mesh clearance. The game includes
# a hidden .43 m lamp reserve missed by the first survey (114.59 is inside).
# Test the centre of the real .63 m gap as a second, stricter walking pass.
walk=routes.copy()
walk[2]=[[113,3,.19],[114.255,1.4,.19],[114.255,-1.82,.19],[113,-2,.19]]
save('walk.json',walk)
print(len(lots),'homes',len({p['model'] for p in lots}),'variants,',len(stalls),'stands')
