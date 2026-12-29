"""Draw original seamless 128² surface fields for the miniature environments.
Layers store colour value, local coverage, relief and roughness plus derivatives.
No input images or third party content are used.
"""
from pathlib import Path
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
import struct
SIZE=128
rng=np.random.default_rng(215101)
z,x=np.indices((SIZE,SIZE),dtype='f')

def noise(k,l=None):
    small=rng.normal(size=(l or k,k))
    return map_coordinates(small,[z*len(small)/SIZE,x*k/SIZE],order=3,mode='grid-wrap').astype('f')
def bands(k=4):
    return noise(k)*.52+noise(k*2)*.30+noise(k*4)*.18+noise(k*8)*.11+noise(k*16)*.085
def saturate(v):return np.clip(v,0,1)
def smooth(a,b,v):
    q=saturate((v-a)/(b-a))
    return q*q*(3-2*q)
def levels(q,n=14):return np.round(n*q)/n
def repeat_cells(X,Z,k,l,jitter=.69):
    # Wrapped Worley cells. d2 - d1 gives the mineral seam width.
    a,b=rng.uniform(.5-jitter/2,.5+jitter/2,(2,l,k))
    col=rng.uniform(0,1,(l,k))
    X,Z=X*k/SIZE,Z*l/SIZE
    d,d2=np.full(x.shape,1e4),np.full(x.shape,1e4)
    picked=np.zeros_like(x)
    for i in [-1,0,1]:
        for j in [-1,0,1]:
            h=np.floor(X).astype(int)+i
            v=np.floor(Z).astype(int)+j
            ds=(h+a[v%l,h%k]-X)**2+(v+b[v%l,h%k]-Z)**2
            picked=np.where(ds<d,col[v%l,h%k],picked)
            d2=np.minimum(np.maximum(d,ds),d2)
            d=np.minimum(d,ds)
    return picked,np.sqrt(d2)-np.sqrt(d),np.sqrt(d)
maps=[]
def add(name,val,cover,relief,roughness,strength):
    # Keep lightly quantised edges and resample the bumps before taking normals.
    blur=gaussian_filter(saturate(relief),.58,mode='wrap')
    du=(np.roll(blur,1,1)-np.roll(blur,-1,1))*strength
    dv=(np.roll(blur,1,0)-np.roll(blur,-1,0))*strength
    q=np.sqrt(1.+du*du+dv*dv)
    a=np.stack([levels(saturate(val),40),saturate(cover),saturate(relief),saturate(roughness)],axis=-1)
    b=np.stack([.5+.5*du/q,.5+.5*dv/q,.5+.5/q,np.ones_like(q)],axis=-1)
    maps.append([name,np.rint(255*a).astype('u1'),np.rint(255*b).astype('u1')])

# Weathered wood, knots and long, tapering checks. X follows the plank.
grain=noise(3,50)*.48+noise(4,96)*.21
Y=z+noise(3)*.81+noise(4,12)*.33
knots=np.zeros_like(x)
for u,v,r in [(36,31,9),(91,77,12),(12,108,6),(119,8,5)]:
    dx,dz=(x-u+64)%128-64,(z-v+64)%128-64
    d=(dx/(1.65*r))**2+(dz/(.55*r))**2
    Y+=dz*2.5*np.exp(-d*.63)
    knots+=np.exp(-d*2.48)+np.exp(-d*.53)*np.cos(7*np.sqrt(d))
ridge=np.cos(Y*2*np.pi/5.12+noise(2,19)*1.07)
scar=smooth(.72,1.,ridge)*smooth(-.4,.6,noise(6,23))
wear=smooth(.41,1.3,bands(5)+.21*grain)
grain=grain*.33+.21*ridge-.35*scar-.52*knots+.15*bands()
add('wood',.53+.64*grain,wear,.55+.48*grain,.73-.19*wear-.11*grain,1.4)

# Stone slabs, with fine bedding planes and worn fractures.
fine=noise(65); weather=bands(5)
cell,edge,r=repeat_cells(x+weather*.91,z+1.3*bands(7),6,7,.96)
crack=(1.-smooth(.003,.047,edge))*smooth(.05,.46,weather+.36*cell)
pits=smooth(1.1,2.,noise(70))
shell=weather*.14+.05*noise(34)+.043*fine+.13*(cell-.5)-crack*.41-pits*.17
add('granite',.53+shell,smooth(.25,.97,bands()+.3*weather),.5+shell,.68+.17*weather,1.21)

# Glazed surface. The physical longitudinal rolls are already separate meshes.
oxidation=smooth(.14,.91,bands())
chips=smooth(.91,1.36,bands(12)+.18*noise(96))
mote=chips*.5+.3*noise(6,35)+.22*bands(4)+.09*noise(96)
add('ceramic',.52+.39*mote,oxidation,.52+.2*mote-.28*chips,.48+oxidation*.36,1.04)

# Slate wall. Tilted sediment runs horizontally across displaced rock cells.
dx=x+2.6*bands(5);dy=z+3.3*noise(2,3)+1.45*bands(6)
stone,gap,r=repeat_cells(dx,dy,4,10,.89)
joint=smooth(.009,.165,gap)
mid=smooth(.03,.48,gap)
streak=noise(3,43)+.46*noise(6,66)
mineral=map_coordinates(streak,[dy,dx],order=1,mode='grid-wrap')
base=.32*stone+.29*joint+.22*mid+.08*mineral+.16*weather+.08*fine+.08
hue=.37*stone+.18*joint+.13*mid+.06*mineral+.076*weather+.038*fine+.076
moss=smooth(-.17,.81,bands(5)+.3*noise(24)+.18*mineral-.17*stone)
add('shale',hue,moss,levels(base,22),.79+.09*mineral+.1*(1-stone),2.12)

# Foliage. Small tapered leaves cast a sharp shadow over a stippled underpaint.
sprig=.17*noise(7)+.09*noise(28)
leaf=np.zeros_like(x)
for j in range(1753):
    a,b=rng.integers(0,128,2)
    p=rng.uniform(1.7,4.4)
    ang=rng.uniform(-1.3,1.3)
    du,dv=np.meshgrid(np.arange(-5,6),np.arange(-5,6))
    U=(np.cos(ang)*du-np.sin(ang)*dv)/p
    V=(np.cos(ang)*dv+np.sin(ang)*du)/p
    h=1.-np.abs(V*1.87)-U*U
    ids=((b+dv)%128,(a+du)%128)
    shade=rng.uniform(.21,.97)
    leaf[ids]=np.where(h>0.,shade-.18*V,leaf[ids])
alpha=smooth(-.29,.16,sprig+.58*leaf-.21)
add('leaf',.31+.56*leaf+.53*sprig,alpha,.37+sprig*.68+.48*leaf,.9+sprig*.19,1.21)

# Dried plaster, lime deposits, hairline chips.
flaking=smooth(.31,.49,bands(4)+.18*noise(46))
wall=.5+.12*weather+.047*fine-.14*flaking-.2*crack
add('lime',wall,smooth(.41,1.,bands(3)),wall,.88+.08*fine,1.5)

# Warm beaten earth and flattened pebbles, fitted to bare lanes.
pebbles,e,d=repeat_cells(x,z,17,26,.91)
scatter=smooth(.37,.69,bands(4)+pebbles*.57)*(1.-smooth(.08,.32,d))
silt=.54+.11*bands(6)+.09*noise(56)+.21*scatter-.09*(1-smooth(.01,.1,e))
add('path',silt,smooth(.22,.92,weather+.2*noise(18)),silt+.26*scatter,.94-.17*scatter,1.69)
# Frequencies for shaped forest openings, wavelets and moving cloud light.
add('cloud',.5+.22*bands(3),.5+.23*bands(9),.5+.21*noise(4,22),.5+.22*noise(78),.6)
assert len(maps)==8
def artisan():
    """Independent, wrapping masks for plaster, carved friezes, silk and bamboo."""
    n=512
    v,u=np.indices((n,n),dtype='f')
    def field(w,h):
        return map_coordinates(rng.normal(size=(h,w)),[v*h/n,u*w/n],order=3,mode='grid-wrap')
    stains=.5+.16*field(24,4)+.108*field(88,14)+.042*field(216,72)+.027*field(380,330)
    # A four-petal plum rosette in a paired scroll with a double fillet.
    a,b=(u%128)-64,(v%128)-64
    d=np.hypot(a,b)
    angle=np.arctan2(b,a)
    pattern=np.minimum(abs(d-21-9*np.cos(4*angle)),abs(d-7))
    pattern=np.minimum(pattern,abs(abs(b)-49))
    pattern=np.minimum(pattern,abs(abs(b)-57)+3.)
    pattern=np.minimum(pattern,abs(abs(a)+abs(b)-45))
    pattern=np.minimum(pattern,abs(np.hypot(abs(a)-64,b)-22))
    fillet=1.-smooth(1.85,5.,pattern)
    # Interlocking scalloped wave brocade over a fine alternating weave.
    wave=np.zeros_like(u)
    for off in (0,1):
        y=(v+off*32)%64
        r=np.hypot((u+off*32)%64-32,y)
        arch=(1.-smooth(.8,2.8,abs(r%9-4.5)))*(1.-smooth(30.,38.,r))
        wave=np.maximum(wave,arch)
    silk=.26+.57*wave+.14*np.cos(u*np.pi*.5)*np.cos(v*np.pi*.5)+.08*field(92,15)
    # Thin tapering bamboo leaves projected through paper. Edges cross tile bounds.
    shade=np.zeros_like(u)
    def stroke(ax,ay,bx,by,radius,fade,leaf=False):
        dx,dy=bx-ax,by-ay
        x0=int(min(ax,bx)-radius-2)
        y0=int(min(ay,by)-radius-2)
        j,i=np.mgrid[y0:int(max(ay,by)+radius+3),x0:int(max(ax,bx)+radius+3)]
        t=np.clip(((i-ax)*dx+(j-ay)*dy)/(dx*dx+dy*dy+1e-4),0.,1.)
        r=radius*(np.sin(np.pi*t)**.72 if leaf else 1.)
        dist=np.hypot(i-ax-t*dx,j-ay-t*dy)
        at=(j%n,i%n)
        shade[at]=np.maximum(shade[at],fade*smooth(-.8,1.3,r-dist))
    for k in range(4):
        x0=rng.uniform(0,512)
        slope=rng.uniform(-.4,.38)
        for j in range(6):
            a=x0+j*85*slope
            b=j*85.
            stroke(a,b,a+84*slope,b+84,5.-.45*j,.78)
            s=(-1)**(k+j)
            cx=a+s*rng.uniform(38,68)
            cy=b+rng.uniform(12,38)
            stroke(a,b,cx,cy,1.8,.75)
            for i in range(6):
                ang=rng.uniform(-1.7,1.4)
                r=rng.uniform(27,79)
                stroke(cx,cy,cx+s*r*np.cos(ang),cy+r*np.sin(ang),rng.uniform(4,10),rng.uniform(.53,.98),True)
    paper=gaussian_filter(shade,3.,mode='wrap')
    return np.rint(255*saturate(np.stack((stains,fillet,silk,paper),axis=-1))).astype('u1')

def write():
    target=Path(__file__).resolve().parents[2]/'diorama'/'sets'/'materials.bin'
    with target.open('wb') as f:
        f.write(struct.pack('<III',1,SIZE,len(maps)))
        for i in [1,2]:
            for m in maps:f.write(m[i].tobytes())
    print('Original materials',','.join(m[0] for m in maps),target.stat().st_size)
    sheet=artisan()
    target.with_name('joinery.bin').write_bytes(sheet.tobytes())
    print('Joinery',sheet.shape,sheet.nbytes)
if __name__=='__main__':write()
