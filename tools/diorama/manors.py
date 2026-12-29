"""Build the town interiors without touching the dialogue data or the street map.
Examples: python -B tools/diorama/manors.py ground 0 2 12
          python -B tools/diorama/manors.py all
"""
from pathlib import Path
from scipy.ndimage import shift,gaussian_filter
import json,sys
import numpy as np
from craft import Model,DEST
import bake_surface as lighting,tenements as homes,residences as rooms

INDEX=DEST/'manors.json'
TYPES=['unit','loft','court']
def cast(sx,sz):
    def trace(grid,origin,cell):
        # Follow the same ray used by the window projection and the volumetric
        # pass. The modelled backing of the transom is an emitter, not a blocker.
        cov=grid.copy()
        z=origin[2]+np.arange(grid.shape[1])*cell
        cov[:,z< -97,:]=0.
        trans=np.ones_like(grid)
        for y in range(len(grid)-2,-1,-1):
            trans[y]=shift(trans[y+1]*(1.-cov[y+1]),(sz,sx),order=1,mode='constant',cval=1.,prefilter=False)
        ambient=gaussian_filter(trans,(2.15,3.3,3.3))
        v=np.stack([trans,ambient],axis=-1)
        return (np.rint(np.clip(v,0.,1.)*63.)*4).astype('u1').tobytes()
    return trace
def scene(j,k):
    m=Model()
    r=rooms.ROOMS[j]
    if k==0:
        opts=homes.build(m,j,r,rooms.TINTS[r['theme']])
    elif k==1:
        import lofts
        opts=lofts.build(m,j)
    else:
        import courts
        opts=courts.build(m,j)
    name='rooms/'+TYPES[k]+'%02d'%j
    if k!=2:
        m.group('eclipse')
        m.box(0,-24,0,1820,.6,1480,'0b111d','solid')
    m.save(name)
    # Window size, position and angle are authoring parameters in house space.
    wall=opts.get('window','bay')
    d=opts.get('opening',1 if j%2 else -1)
    sx=d*(.69+.084*((j+2*k)%5))
    sz=1.42+.117*(j%4)
    centre={'moon':(-25,24,0,32)[j%4],'slit':d*92,'river':d*63,'shelves':d*51,'brick':12 if j%2 else -79}.get(wall,d*78)
    if wall in ['brick','moon']:sx=(centre/115.+.64*d)*.9
    opts['window_ray']=[sx,sz,centre*.04,{'slit':.97,'river':1.93,'moon':1.52,'brick':1.23,'drape':1.42}.get(wall,1.64)]
    opts['shutter']={'moon':1,'brick':2,'river':3,'slit':4,'drape':5}.get(wall,0)
    lighting.GRIDS[name]=((-224,-24,-160),(140,100,48),3.2) if k!=2 else ((-306,-27,-247),(144,120,48),4.25)
    lighting.bake(name,cast(sx,-sz) if k!=2 else None)
    return opts
def bake(mode,ids):
    (DEST/'rooms').mkdir(exist_ok=True)
    survey=json.loads(INDEX.read_text('utf8')) if INDEX.exists() else {}
    for k,keys in enumerate([set(range(46)),homes.UP,homes.YARD]):
        if mode not in ('all',['ground','loft','court'][k]):continue
        for j in sorted(keys & set(ids)):
            survey[str(j+6+k*100)]=scene(j,k)
    tmp=INDEX.with_suffix('.pending')
    tmp.write_text(json.dumps(survey,ensure_ascii=False,indent=1,sort_keys=True),'utf8')
    tmp.replace(INDEX)
if __name__=='__main__':
    mode=sys.argv[1] if len(sys.argv)>1 else 'all'
    assert mode in ('ground','loft','court','all')
    bake(mode,list(map(int,sys.argv[2:])) or range(46))
