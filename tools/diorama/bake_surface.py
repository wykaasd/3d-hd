"""Bake the game's original meshes to local mapping frames and a voxel skylight field.
Coordinates in the binary volume are X, Z, Y-up. The two bands measure
near occlusion and the fraction of sky intercepted by a canopy or roof.
Only derived data live here. An unmatched mesh falls back to the base material.
"""
from pathlib import Path
import struct, sys, json, zlib
import numpy as np
from scipy.ndimage import gaussian_filter, uniform_filter

OUT=Path(__file__).resolve().parents[2]/'diorama'/'sets'
# Origin (native coordinates), width/depth/height in cells, edge size.
GRIDS={
 'village':((-96,-28,-100),(368,240,56),4.),
 'home':((-40,-18,-64),(240,176,56),3.),
 'town':((-80,-44,-100),(600,464,68),5.),
 'ridge':((-104,-45,-110),(304,240,92),5.),
 'ruins':((-88,-88,-84),(304,224,74),5.),
}
COVER={'leaf':.38,'wood':.91,'stone':.98,'cliff':1.,'roof':1.,'gold':.74,
        'solid':.82,'plaster':.96,'slate':.97,'brocade':.91,'silk':.62}
KINDS={'wood','roof','stone','solid','gold','plaster','slate','brocade','silk','paper','cliff'}
def frames(p,idx):
    # Preserve polygon-local axes. The craft writer emits an indexed fan for
    # each face. Two successive triangles sharing vertex 0 form a quad.
    local=np.zeros((len(p),2),np.float32)
    scale=np.zeros_like(local)
    start=idx[idx[:,1]==idx[:,0]+1,0]
    counts=np.diff(start,append=len(p))
    a=start[counts==4]
    if len(a):
        q=p[a[:,None]+np.arange(4)]
        u=.5*(np.linalg.norm(q[:,1]-q[:,0],axis=1)+np.linalg.norm(q[:,2]-q[:,3],axis=1))
        v=.5*(np.linalg.norm(q[:,3]-q[:,0],axis=1)+np.linalg.norm(q[:,2]-q[:,1],axis=1))
        measure=np.stack((u,v),axis=1)
        for j,uv in enumerate(((0.,0.),(1.,0.),(1.,1.),(0.,1.))):
            local[a+j]=uv
            scale[a+j]=measure
    return local.tobytes()+scale.tobytes()

def stamp(grid,points,weight):
    allpos=np.floor(points).astype(np.int32).reshape(-1,3)
    dims=np.array([grid.shape[2],grid.shape[0],grid.shape[1]])
    x,y,z=allpos[((allpos>=0)&(allpos<dims)).all(axis=1)].T
    grid[y,z,x]=np.maximum(grid[y,z,x],weight)

def raster(grid,pts,idx,weight):
    stamp(grid,pts,weight)
    # Splat interiors as well as vertices. A single long beam should not
    # perforate the occlusion under its entire length.
    a,b,c=(pts[idx[:,i]] for i in range(3))
    tri=np.stack([a,b,c],axis=1)
    lengths=np.linalg.norm(tri[:,[2,0,1]]-tri[:,[1,2,0]],axis=2)
    longest=lengths.max(axis=1)
    mask=longest>1.
    if not mask.any():return
    tri=tri[mask]
    lengths=lengths[mask]
    # Rotate to put the shortest side across the scanlines.
    j=lengths.argmin(axis=1)
    k=np.arange(len(j))
    start=tri[k,j]
    u,v=tri[k,(j+1)%3]-start,tri[k,(j+2)%3]-start
    rows=2**np.ceil(np.log2(np.clip(longest[mask]*1.35,1.,512.))).astype(int)
    cols=2**np.ceil(np.log2(np.clip(lengths.min(axis=1)*1.35,1.,512.))).astype(int)
    for side in np.unique(1024*rows+cols):
        n,m=divmod(int(side),1024)
        group=np.flatnonzero(1024*rows+cols==side)
        t=(np.arange(n,dtype='f')+.5)/n
        s=(np.arange(m,dtype='f')+.5)/m
        uu=(t[:,None]*(1-s[None,:])).reshape(1,-1,1)
        vv=(t[:,None]*s[None,:]).reshape(1,-1,1)
        limit=max(1,160000//(n*m))
        for i in range(0,len(group),limit):
            ids=group[i:i+limit]
            sample=start[ids,None]+uu*u[ids,None]+vv*v[ids,None]
            stamp(grid,sample,weight)

def sky(grid):
    # Trace the open upper hemisphere recursively through neighbouring slices.
    # Long distance filtering softens cast shadows without darkening open paths.
    roof=np.zeros_like(grid)
    for i in range(len(grid)-2,-1,-1):
        skyward=grid[i+1]+(1-grid[i+1])*roof[i+1]
        roof[i]=uniform_filter(skyward,3,mode='constant')*.983
    pad=gaussian_filter(grid,(.86,1.23,1.23),mode='constant')
    coarse=gaussian_filter(grid,(2.1,3.45,3.45),mode='constant')
    a=np.clip((.75*pad+.52*coarse-.086)*1.9,0,1)
    # Quantise the two smooth fields and interpolate them at runtime.
    vol=np.stack((a,roof),axis=-1)
    return (np.rint(vol*63)*4).astype('u1').tobytes()

def blob(dest,data):
    comp=zlib.compress(data,4)
    dest.write(struct.pack('<II',len(data),len(comp)))
    dest.write(comp)

def bake(key,extension=None):
    src=OUT/(key+'.meshbin')
    dest=OUT/(key+'.surface.bin')
    tmp=dest.with_suffix('.pending')
    offset,dims,cell=GRIDS[key]
    grid=np.zeros(dims[::-1],np.float32)
    origin=np.array(offset,dtype=np.float32)
    with src.open('rb') as g, tmp.open('wb') as f:
        size=struct.unpack('<I',g.read(4))[0]
        header=json.loads(g.read(size))
        f.write(struct.pack('<4sII3I4f',b'QXS3',src.stat().st_size,len(header['parts']),*dims,*offset,cell))
        crowns=np.zeros((dims[1],dims[0]),np.float32)
        lamps=np.zeros((dims[2]//2,dims[1]//2,dims[0]//2,2),np.float32)
        for name,mat,v,i in header['parts']:
            _,n=struct.unpack('<II',g.read(8))
            data=zlib.decompress(g.read(n))
            p=np.frombuffer(data,'<f4',v*3).reshape(-1,3)*25.
            idx=np.frombuffer(data,'<i4',i,v*40).reshape(-1,3)
            if mat in KINDS and v>=4:blob(f,frames(p,idx))
            else:f.write(bytes(8))
            if mat in ('glow','paper') and not name.startswith(('hide_signal_','hide_skiff_','drift_','hide_whale')):
                # Spread the radiance of each paper lantern and window into
                # the surrounding volume, including lamps with no point light.
                rgb=np.frombuffer(data,'<f4',v*4,v*24).reshape(-1,4)[:,:3]
                center=np.mean(p[idx],axis=1)
                side=p[idx[:,1:]]-p[idx[:,0,None]]
                area=np.linalg.norm(np.cross(side[:,0],side[:,1]),axis=1)*.5
                x,y,z=np.floor((center-origin)/cell*.5).astype(int).T
                ok=(x>=0)&(z>=0)&(y>=0)&(x<dims[0]//2)&(z<dims[1]//2)&(y<dims[2]//2)
                cool=(rgb[idx[:,0],2]>rgb[idx[:,0],0]).astype(int)
                np.add.at(lamps,(y[ok],z[ok],x[ok],cool[ok]),area[ok]/92.)
            if mat not in COVER or name in ('portico','wheel','hide_whale','hide_skiff_439','sleep_blanket','land_celadon','land_skyline','Forest') or name.startswith(('drift_','hide_signal_')):continue
            q=(p-origin)/cell
            if mat=='leaf':
                # Daylight broken by the upper crown. Low weeds and red cloth
                # do not belong in the projection on the ground.
                rgb=np.frombuffer(data,'<f4',v*4,v*24).reshape(-1,4)
                q2=q[(p[:,1]>38.)&(rgb[:,1]>.29*rgb[:,0])]
                xx,zz=np.floor(q2[:,[0,2]]).astype(int).T
                ok=(xx>=0)&(zz>=0)&(xx<dims[0])&(zz<dims[1])
                np.add.at(crowns,(zz[ok],xx[ok]),1.)
            raster(grid,q,idx,COVER[mat])
        blob(f,sky(grid))
        shade=np.clip(gaussian_filter(np.clip(crowns/14.,0.,1.),2.5)*1.48,0,1)
        blob(f,np.rint(shade*255).astype('u1').tobytes())
        lights=np.minimum(lamps,1.7)
        core=gaussian_filter(lights,(1.21,1.38,1.38,0.))*4.35
        bounce=gaussian_filter(lights,(3.1,3.8,3.8,0.))*7.1
        energy=1.-np.exp(-2.3*(core+bounce))
        blob(f,np.rint(energy*255).astype('u1').tobytes())
        if extension is not None:blob(f,extension(grid,origin,cell))
    tmp.replace(dest)
    print(key,'sky grid',dims,'batches',len(header['parts']),'bytes',dest.stat().st_size,flush=True)

if __name__=='__main__':
    for k in sys.argv[1:] or GRIDS:bake(k)
