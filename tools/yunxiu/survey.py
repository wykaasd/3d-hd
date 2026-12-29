"""Measure the existing main map. This script never writes gameplay data."""
import json, math
from pathlib import Path
from statistics import mean
ROOT=Path(__file__).resolve().parents[2]
OUT=ROOT/'blender/yunxiu/village'
OUT.mkdir(parents=True,exist_ok=True)
read=lambda path:json.loads((ROOT/path).read_text(encoding='utf8'))
def save(name,data):
    (OUT/name).write_bytes((json.dumps(data,ensure_ascii=False,indent=1)+'\n').encode())
base=read('journey.json')
batches=[b['rows']for b in read('tools/geometry.json')['groups']if b['category']=='Village']
mill=read('trails/mill.json')
def length(v):return math.sqrt(sum(k*k for k in v))
def at(i):return [round(mean(r[j] for r in batches[i]),5) for j in (9,11,10)]
homes=[]
for n,i in enumerate([34,57,80,103,126,149]):
    r=batches[i][0]
    x,z,roof=at(i)
    homes.append(dict(station=n+1,x=x,z=z,roof=roof,width=round(length(r[:3]),4),angle=round(math.atan2(r[2],r[0]),5),flue=base['smoke'][1+n]))
save('anchors.json',dict(houses=homes,house=[-4,-2,0],flue=base['smoke'][0],well=at(176)[:2],mill=[.83,-1.68,1.08],rack=at(174)[:2],bridge=[.25,6.75,3.,.57],
                        cart=[28.5,.72],stack=[row[9:12] for i in [214,249]for row in batches[i]]))
floors=[];solids=[]
def floor(name,x,X,z,Z,y=0,**extra):
    floors.append(dict(name=name,x=x,X=X,z=z,Z=Z,y=y,**extra))
def block(x,X,z,Z,top,kind='box',y=0,**extra):
    solids.append(dict(x=x,X=X,z=z,Z=Z,y=y,top=top,kind=kind,**extra))
# End the low bank at the door slab: check-clearance follows the nearest
# surface. Do not layer the y=0 floor under the raised rooms.
floor('村西晒场',-9.58,-6.91,-6.88,7.63)
floor('西岸',-1.09,.25,-6.88,7.63)
floor('屋后',-6.91,-1.09,-6.88,-3.96)
floor('门外',-6.91,-1.09,1.61,7.63)
floor('左厢前',-6.91,-5.32,.86,1.61)
floor('右厢前',-2.68,-1.09,.86,1.61)
floor('家',-6.91,-1.09,-3.96,.86,.34,type='deck',tint='b08c6c')
floor('三级门阶',-5.32,-2.68,.86,1.61,.306,end=.045,axis='z',type='stairs')
floor('东岸',6.75,11.3,-6.88,7.63)
floor('古井边',11.3,15.6,-2.28,7.18)
floor('东出口',15.6,19.2,1.61,4.64)
floors.append(mill)
arch=lambda x:round(.57*(1-((x-3.5)/3.25)**2),6)
for i in range(8):
    x=.25+i*.8125
    floor('溪桥 %d'%(i+1),x,x+.8125,1.96,4.04,arch(x),end=arch(x+.8125),type='ramp',axis='x',thickness=.16,tint='a57b62')
block(.25,6.75,-14.4,14.4,-.41,'water',-1.1,tint='357e89')
block(-6.9,-6.72,-3.96,.21,2.6)
block(-1.28,-1.1,-3.96,.21,2.6)
block(-6.9,-1.1,-3.96,-3.79,2.6)
block(-6.8,-4.79,-.18,.13,2.5)
block(-3.21,-1.2,-.18,.13,2.5)
block(-6.7,-5.18,-3.73,-1.58,1.1)
block(-2.69,-1.25,-3.73,-2.21,1.15)
for i in [0,1,12,13,14,15,16,17,18,19,20,21,22,23]:
    x,X,z,Z=base['blocks'][i]
    if i==22:block(x,X,z,Z,4.2,'tree',crown='round',spread=2.4)
    else:block(x,X,z,Z,2.32 if i in [0,12,13] else .72 if i in [14,15,16,17] else 1.43)
for h in homes:
    x,z=h['x'],h['z']
    block(x-h['width']*.422,x+h['width']*.422,z-h['width']*.312,z+h['width']*.312,h['roof']+.45,'house',roof='gable')
A=[-3.48,2.66,0];B=[-4.,2.66,0];C=[-4.,-.6,.34];D=[-4.,-1.91,.34];M=[1.6,.7,mill['y']]
W=[13.62,1.81,0];L=[8.44,-1.41,0];E=[18.9,3,0]
span=[[.25+i*.8125,3,arch(.25+i*.8125)]for i in range(9)]
village=[A,[-1,3,0],*span,[8.44,3,0],[13.62,3,0],E]
dock=[A,[-.35,2.6,0],[-.35,.7,0],M]
home=[B,[-4,1.61,.045],[-4,.86,.306],C,D]
spots=[['门前',*A],['屋中',*D],['汲水台',*M],['溪桥',*span[4]],['古柳',*L],['石井',*W],['出村',*E]]
routes=[village,village[::-1],home,home[::-1],dock,dock[::-1],[[8.44,3,0],L],[[13.62,3,0],W],[A,[-8.27,2.76,0]],[[3.5,3,.57],[3.5,5,0,False]],[W,[13.62,.3,0,False]],[M,[3.22,.7,.065,False]]]
save('world.json',dict(version=1,name='云岫 · 青溪村',player=dict(height=1.64,radius=.28,step=.29),floors=floors,solids=solids,spots=spots,camera=dict(pitch=29.908,distance=20.65,fov=35,lift=.86,ahead=1.86,targets=[dict(spot="门前",label="门槛",at=[-4,.22,.75]),dict(spot="溪桥",label="水车",at=[.83,-1.32,1.57]),dict(spot="石井",label="井檐",at=[13.62,1.22,2.18])])))
save('routes.json',routes)
