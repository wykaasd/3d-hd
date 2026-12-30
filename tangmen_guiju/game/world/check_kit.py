"""Offline model audit. Relates the packed triangles, not the original city
coordinates, to swept grid bodies in all maps. Requires Python 3 and numpy.
All output goes to stdout. --list for component details.
"""
from pathlib import Path
import json
import numpy as np
import sys

root=Path(__file__).resolve().parent
atlas=json.loads((root/'index.json').read_text(encoding='utf-8'))['maps']
sets=json.loads((root/'sets.json').read_text(encoding='utf-8'))
kit=(root/'kit'/'valley.glb').read_bytes()
size=int.from_bytes(kit[12:16],'little')
doc=json.loads(kit[20:20+size])
binary=memoryview(kit)[28+size:]
def read(which):
    a=doc['accessors'][which]
    v=doc['bufferViews'][a['bufferView']]
    kind={5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']]
    return np.frombuffer(binary,dtype=kind,offset=v.get('byteOffset',0)+a.get('byteOffset',0),count=a['count']*({'SCALAR':1,'VEC3':3}[a['type']])).reshape(-1,3)
meshes={}
for node in doc['nodes']:
    face=doc['meshes'][node['mesh']]['primitives'][0]
    meshes[node['name']]=(read(face['attributes']['POSITION']),read(face['indices']))

def transform(part):
    name,x,z,y,scale,yaw,what,motion,align=part
    vertices,faces=meshes[name]
    a,b=vertices.min(0),vertices.max(0)
    center=(a+b)*.5;center[1]=a[1]
    if align in ('local','pivot','stem'):center[:]=0.
    co=np.cos(np.radians(yaw));si=np.sin(np.radians(yaw))
    return ((vertices-center)*scale)@np.array([[co,0,-si],[0,1,0],[si,0,co]])+np.array([x,y,z]),faces

def segments(n,m):
    terrain=np.array(m['grid'])
    heights={(x+1,z+1): np.array([x*3.,(h-1)*2.4,z*3.]) for z,row in enumerate(terrain) for x,h in enumerate(row) if h}
    wires=[]
    for (x,z),p in heights.items():
        for r in ((x+1,z),(x,z+1)):
            if r in heights and heights[r][1]==p[1]:wires.append([p,heights[r]])
    for a,b,k in m['stairs']:
        if n==6 and '识海' in k:continue
        wires.append([heights[tuple(a)],heights[tuple(b)]])
    return np.array(wires)

def sat(tri,lo,hi):
    # Triangle/AABB separating-axis test. First reject X, Y, Z.
    mask=np.all((tri.max(1)>lo)&(tri.min(1)<hi),axis=1)
    if not mask.any():return 0
    center=(lo+hi)*.5
    ext=(hi-lo)*.5
    points=tri[mask]-center
    sides=np.roll(points,-1,axis=1)-points
    axes=[np.cross(sides[:,0],sides[:,1])]+[np.cross(sides[:,i],ax) for i in range(3) for ax in np.eye(3)]
    hit=np.ones(points.shape[0],dtype=bool)
    for axis in axes:
        dots=np.einsum('ntm,nm->nt',points,axis)
        span=np.abs(axis)@ext
        hit&=(dots.min(1)<=span+1.e-6)&(dots.max(1)>=-span-1.e-6)
        if not hit.any():return 0
    return int(hit.sum())

def run():
    total=0
    for n,m in enumerate(atlas,1):
        parts=sets[str(n)]['parts']
        tested=0;bad=0
        edges=segments(n,m)
        radius=.29 if n==5 else .33
        low=edges.min(1)+np.array([-radius,.055,-radius])
        high=edges.max(1)+np.array([radius,1.81,radius])
        for i,part in enumerate(parts):
            vertices,faces=transform(part)
            mn=vertices.min(0)
            mx=vertices.max(0)
            possible=np.nonzero(np.all((mx>low)&(mn<high),axis=1))[0]
            if not len(possible): continue
            tri=vertices[faces]
            offenders=[]
            for j in possible:
                p,q=edges[j]
                t=tri
                lo=low[j].copy()
                hi=high[j].copy()
                if p[1]!=q[1]:
                    # Transform a ramp into a horizontal swept body in sheared coordinates.
                    axis=0 if p[0]!=q[0] else 2
                    slope=(q[1]-p[1])/(q[axis]-p[axis])
                    t=t.copy()
                    t[:,:,1]-=(np.clip(t[:,:,axis],min(p[axis],q[axis]),max(p[axis],q[axis]))-p[axis])*slope
                    lo[1],hi[1]=p[1]+.055,p[1]+1.81
                hits=sat(t,lo,hi)
                tested+=1
                if hits:offenders.append((p,q,hits))
            if offenders:
                bad+=1
                if '--list' in sys.argv:
                    print(f"{n}:{i} {part[0]} {part[6]} ({part[1]},{part[2]})",';'.join(f'{a[0]:g},{a[2]:g}->{b[0]:g},{b[2]:g} [{hits}]' for a,b,hits in offenders[:3]))
        print(f"MAP {n} parts={len(parts)} central_lanes={len(edges)} near_pairs={tested} overlaps={bad}")
        total+=bad
    if total:sys.exit(1)
if __name__=='__main__':run()
