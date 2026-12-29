"""Relief castings, hanging paintings and resist-dyed silk for Qinghe.
Call build(eastbank) once, after its cloth, shop rooms and bells are present.
All drawings share the mesh and visibility group of the original surface.
"""
from math import pi,tau,cos,sin
from random import Random
from bisect import bisect_right
import numpy as np
from brushwork import Brush, step, chain, line

BONE='f3dfb1'
GOLD='d7a455'
PALE='ffe19b'
JADE='397272'
DARK='233b40'
VERM='bc4530'
INK='1e3340'
CLOUD='c8dac9'
SEAL='b63226'

class Resist(Brush):
    # The printed layer shares the wind deformation of its silk ground.
    def wash(self,points,c,depth=.1,mat='silk'):
        super().wash(points,c,depth,'silk')

def cloth(m,group):
    """Map brush coordinates to the actual triangles of each hanging.
    Eastbank gives every cloth its own length and phase. Recover the cloth
    faces before adding the art so no random state must be reproduced.
    """
    part=m.parts[group,'silk']
    xyz=np.frombuffer(part.pts,dtype='<f4').reshape(-1,3).copy()
    # The 48 draped quads are followed by the selvedges and the fringes.
    levels=(0.,.12,.32,.61,.83,.854,.91,.944,1.)
    starts=np.flatnonzero((abs(xyz[1:,0]-xyz[:-1,0])>2.98)&
                         (abs(xyz[1:,0]-xyz[:-1,0])<3.76)&
                         (abs(xyz[1:,1]-xyz[:-1,1])<.0001))
    last=-1
    for start in starts:
        if start<last or start+192>len(xyz):continue
        grid=xyz[start:start+192].reshape(6,8,4,3).tolist()
        if abs(grid[0][0][0][1]-grid[5][0][0][1])>.01:continue
        if grid[0][0][0][1]-grid[0][-1][-1][1]<20:continue
        last=start+192
        def project(u,v,e):
            # Reuse the same diagonal as the fan in craft.Batch.
            a=max(.01,min(5.99,3+.3*u))
            b=max(.015,min(.99,.433-v/41.))
            j=bisect_right(levels,b)-1
            t=(b-levels[j])/(levels[j+1]-levels[j])
            i=int(a)
            f=a-i
            A,B,C,D=grid[i][j]
            if f>=t:q=[x+f*(y-x)+t*(z-y) for x,y,z in zip(A,B,C)]
            else:q=[x+t*(y-x)+f*(z-y) for x,y,z in zip(A,D,C)]
            return q[0],q[1],q[2]+.29+e
        yield Resist(m,project)

def carp(b,d,orange,phase):
    # Two fish circle a pearl. A broad belly turns to a tapering forked tail.
    a='dd582f' if orange else '85c5ba'
    c='ffb867' if orange else 'fff0bc'
    def pt(x,y):return d*x,d*y
    body=[(-.8,9.3,.23),(-2.1,9.,1.26),(-3.52,7.1,2.),(-4.38,4.6,2.57),
          (-4.55,1.91,2.36),(-4.29,-.44,1.81),(-3.61,-2.46,1.11),(-2.5,-4.11,.49)]
    for j,((x,y,w),(u,v,r)) in enumerate(zip(body,body[1:])):
        b.wash([pt(x-w,y),pt(x,y),pt(u,v),pt(u-r,v)],a,.27)
        b.wash([pt(x,y),pt(x+w,y),pt(u+r,v),pt(u,v)],c,.27)
    for side in [-1,1]:
        u,v=pt(-2.5,-4.)
        b.leaf(u,v,d*(1.2+2.8*side),d*(-4.6-side),1.3,a,c,.24)
        u,v=pt(-4.,5.)
        b.leaf(u,v,3.41*d*side,-3.51*d,1.22,a,c,.2)
    b.stroke([pt(-5,7),pt(-3.83,5.9),pt(-2.,5.7)],.5,BONE,.41)
    b.dot(*pt(-2.39,7.92),.81,.73,INK,.57,8)
    b.dot(*pt(-2.19,8.11),.29,.31,PALE,.64,6)
    for j in range(4):
        x,y=pt(-4.42+.26*sin(j+phase),3.85-j*1.32)
        b.stroke([(x-d,y),(x,y-.61*d),(x+d,y)],.45,BONE if orange else JADE,.49)
    b.stroke([pt(-.74,9.21),pt(1.,10.3),pt(2.8,10.23)],.43,PALE,.42)
    b.arc(*pt(-.1,12.),1.03,0,tau,.36,'dfdec5',.3)
    b.dot(*pt(2.1,13.3),.43,.45,CLOUD,.34,6)

def dyes(m):
    for row,group in enumerate(['hide_lid0']+['hide_dyeRack'+str(j) for j in range(4)]):
        m.group(group)
        for j,b in enumerate(cloth(m,group)):
            phase=j*.71+.31*row
            for k in range(3):
                path=[(i-8,-11.7-k*1.46+.69*sin(i*.67+phase+k*.54)) for i in range(17)]
                b.stroke(path,.56,BONE if k==0 else 'a6d0ba',.13+k*.037,.29)
            for d in (-1,1):
                b.stroke([(d*8.41,14.),(d*8.41,5.),(d*8.41,-3.),(d*8.41,-10.)],.26,'e6b979',.14)
            if row==0 or (row+j)%3!=0:
                carp(b,1,j%2==0,phase)
                carp(b,-1,j%2==1,phase)
                b.dot(0,0,1.08,.94,PALE,.37)
            else:
                # Alternate a stem of lotus and a small dragonfly with carp.
                b.stroke([(-1,-12),(1,-6),(-1,-1),(0,4)],.94,CLOUD,.24)
                for i in [2,-2,1,-1,0]:
                    b.leaf(i*.91,1.,i*2.71,8.4-2.6*abs(i),2.22,'e58a6c',BONE,.41-abs(i)*.07)
                for d in [-1,1]:
                    b.leaf(.34,-6.,d*6.8,2.86,2.71,'6fb6a2',CLOUD,.32)
                    b.leaf(1,11.,d*5.4,1.65,.81,PALE,BONE,.32)
                b.stroke([(1.,12.4),(1.,9.4)],.64,JADE,.4)

def pine(b,x,y,s,d):
    def pt(u,v):return x+u*d*s,y+v*s
    b.stroke([pt(*p) for p in [(0,0),(.36,2.),(-.3,3.1),(1.,5.),(.7,8.)]],.76*s,DARK,.47)
    for j in range(5):
        k=(-1)**j
        w=3.32-.38*j
        h=2.51+j*1.13
        b.stroke([pt(.3,h),pt(k*w,h+.73),pt(k*w*.94,h+1.51)],.45*s,INK,.43)
        for i in range(4):
            a,q=pt(k*(.44+w*i/3),h+.9+.28*sin(i*1.43))
            b.dot(a,q,s*(1.17-.12*j),s*.61,'234249' if i%2 else '3a5953',.61+i*.021,7)

def scroll(m,x,y,z,w,h,index):
    """Three framed panels form one river passage, seen at different hours."""
    for polarity in [-1,1]:
        m.tube((x-.55*w,y+polarity*h*.5,z),(x+.55*w,y+polarity*h*.5,z),1.03,'502c28',7,None,'wood')
        for side in (-1,1):
            m.ell(x+side*.56*w,y+polarity*h*.5,z,1.13,1.43,1.42,GOLD,7,3,'gold')
    m.box(x,y,z,w,h,.46,'c8a16a',mat='solid')
    m.box(x,y,z+.3,w-1.4,h-1.6,.41,'f0ddaf' if index!=2 else 'c5d1ba',mat='solid')
    b=Brush(m,lambda u,v,e:(x+u,y+v,z+.62+e))
    seed=Random(872+index)
    H=h/2-2
    W=w/2-1.3
    sun=(W*.41 if index!=1 else -W*.47,H*.61)
    b.dot(*sun,3.33,3.33,'ce5932' if index==0 else 'f9daa0',.09,20)
    for j,col in enumerate(['95a896','6f9485','456e69','2d5155']):
        prev=None
        for i in range(35):
            a=i*(2*W/34)-W
            top=H*(.35-.21*j+.17*sin(i*.33+index+j*1.74)+.079*sin(i*.91+j)+seed.uniform(-.05,.05))
            bottom=-H*(.41+.109*j)
            if prev:
                px,py=prev
                b.wash([(px,bottom),(a,bottom),(a,top),(px,py)],col,.13+j*.07)
                if i%3==1:
                    b.stroke([prev,(a,top),(a+.13,top-2.45)],.32,'b5c5a1',.16+j*.07)
            prev=a,top
    b.wash([(-W,-H),(W,-H),(W,-H*.54),(-W,-H*.54)],'709896',.4)
    for _ in range(17):
        a=seed.uniform(-W,W-4.)
        h0=seed.uniform(-H,-H*.52)
        b.stroke([(a,h0),(a+seed.uniform(2.,4.),h0+.11)],.37,BONE,.45)
    for j in range(3):
        xx=W*(-.68+.15*j)*(1 if index!=1 else -1)
        pine(b,xx,-H*.65,1.35-.21*j,1 if index<2 else -1)
    # Square seals, distant geese, hull and a single cream sail.
    xx=W*(.22 if index!=1 else -.16)
    yy=-H*.73
    b.wash([(xx-3.,yy),(xx-2.,yy-1),(xx+1.84,yy-1),(xx+3.17,yy+.24)],INK,.59)
    b.wash([(xx-1.93,yy+.48),(xx+.41,yy+.46),(xx+.37,yy+4.3)],BONE,.61)
    b.stroke([(xx+.41,yy),(xx+.41,yy+5.15)],.27,DARK,.67)
    for j in range(3):
        x0=3.14*j-5.8
        y0=H*(.6+.12*sin(j+index))
        b.stroke([(x0-1.7,y0+.94),(x0,y0),(x0+1.65,y0+.89)],.42,INK,.69)
    b.wash([(W-3,H-1),(W-.52,H-1),(W-.52,H-4.2),(W-3,H-4.2)],SEAL,.53)
    b.stroke([(W-2.37,H-3.72),(W-2.37,H-1.53),(W-1.3,H-2.38)],.28,BONE,.61)

def bookshop(m):
    m.group('hide_room_body1')
    for d in (-1,0,1):
        scroll(m,2028+d*34,50.,106.,31. if d==0 else 24.,42. if d==0 else 34.,d+1)
    # A half-finished ink wash, brush rack and a whet stone at the desk.
    for d in (-1,1):
        m.tube((2043+10*d,25.64,103.),(2043+10*d,25.64,117.),.66,'634230',7,None,'wood')
    for i in range(5):
        path=[(2037.+j,25.5+.032*i,111.-i+2.*sin(j*.66+.61*i)) for j in range(13)]
        chain(m,path,.31,'253c39',.06,'solid',4)
    m.box(2020,25.44,110,11.,1.82,7.,INK,mat='slate')
    m.ell(2020,26.2,110,4.2,.44,2.46,'1e1d2a',8,3,'solid')
    for i in range(4):
        a=2019.+2.61*i,25.2,113.
        b=step(a,4.,2.,-9.)
        chain(m,[a,b],.46,GOLD,.38,'wood')
        chain(m,[b,step(b,1.2,.55,-2.42)],.67,INK,.06,'solid')
    m.group('hide_lid1')
    for i in [-1,1]:scroll(m,2028+i*69.,36.,229.,26.,29.,i+1)

def mask(b):
    # Two eyebrows curl over the bronze pupils. Interlocking half-masks
    # are reflected about the central nose ridge.
    for d in (-1,1):
        def trace(points,w,col,depth):
            b.stroke([(d*x,y) for x,y in points],w,col,depth,w*.93,'gold')
        upper=[(.22,3.7),(2.,4.98),(5.72,4.98),(7.7,3.8),(7.7,2.),(6.2,2.),(6.2,3.4),(4.88,3.4)]
        lower=[(1.8,-.2),(3.6,-1.4),(6.,-1.4),(8.,.23),(8.,-3.3),(5.,-3.3),(5.,-2.37)]
        for path in (upper,lower):
            trace(path,1.37,'263c36',.32)
            trace(path,.71,PALE,.53)
        b.dot(3.6*d,1.,2.22,1.81,'18343a',.43,11)
        b.dot(3.6*d,1.,1.52,1.18,GOLD,.51,10)
        b.dot(3.6*d,1.,.74,.71,'3e4b3e',.59,8)
        trace([(.1,-2),(1.4,-3.72),(3.,-3.72),(3.,-2.33)],.86,GOLD,.66)
    b.wash([(0,4.42),(-1.12,1.8),(0,-3.1),(1.12,1.8)],PALE,.65,'gold')

def bell_foundry(m):
    m.group('hide_copperHall')
    for i,x in enumerate((2297.,2510.,2672.)):
        def shell(u,v,e):
            # Use the true distance to each flat of the 14-sided bell.
            phi=u/16.
            y=27.65+v
            r=18.-3.96*(y-14.)/26.
            if y<14:r=21.
            elif 19.<=y<=21.:r=19.
            elif 34.<=y<=36.:r=16.
            r*=cos(pi/14)/cos(phi%(tau/14)-pi/14)
            return x+(r+.23+e)*sin(phi),y,305.+(r+.23+e)*cos(phi)
        b=Brush(m,shell)
        mask(b)
        for side in (-1,1):
            for k in range(3):
                center=side*(10.8+5.7*k)
                for s in (-1,1):
                    p=center,3.2*s
                    b.arc(*p,1.8,.13,1.73*pi,.72,'214337',.37)
                    b.arc(*p,1.41,.25,1.64*pi,.47,GOLD,.51)
            # Ribbed bronze cheeks and bail on the beam.
            q=x+side*3.,44.,305.
            chain(m,[q,step(q,x=side*5,y=1.),step(q,x=side*7.,y=5.),
                     step(q,x=side*4.,y=9.),step(q,y=6.)],1.43,'b78a4d',1.1)
            for k in range(3):
                m.box(x+side*(23+k*2.4),65.,305.,1.33,7.71,7.84,'ad7034',mat='gold')
            m.ell(x+side*30.,65.,309.,1.84,1.89,1.19,PALE,8,3,'gold')
        for j in range(13):
            # An incised key-fret frieze on the lip.
            a=-23.4+j*3.6
            path=[(a,-14.4),(a+2.9,-14.4),(a+2.9,-17.5),(a,-17.5),
                  (a,-15.9),(a+1.83,-15.9)]
            b.stroke(path,.81,'623b22',.24,.78)
            b.stroke([(p,q+.19) for p,q in path],.38,PALE,.37,.41,'gold')
        b=Brush(m,lambda u,v,e:(x+u,65.+v,308.6+e))
        for j in range(9):
            a=(j-4)*4.76
            path=[(a-2,0),(a,2.39),(a+2,0),(a,-2.39),(a-2,0)]
            b.stroke(path,.67,'d7a95d',.28,.67,'gold')
            b.dot(a,0.,.73,.69,JADE,.33,6)
    # Street windows carry small patinated examples of the workshop die.
    m.group('hide_lid2')
    for side in (-1,1):
        x=2510.+side*72.
        for z,r,c in ((226.,12.41,'60422b'),(227.3,11.4,GOLD),(228.,10.3,'376466')):
            m.tube((x,34,z),(x,34,z+1.34),r,c,18,None,'gold')
        b=Brush(m,lambda u,v,e:(x+u,34.+v,229.56+e))
        mask(b)
        for j in range(4):
            a=j*pi*.5
            m.ell(x+10.74*cos(a),34.+10.74*sin(a),229.38,.77,.77,.54,PALE,6,3,'gold')

def build(e):
    m=e.m
    previous=m.current
    dyes(m)
    bookshop(m)
    bell_foundry(m)
    m.group(previous)
