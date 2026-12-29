"""Offline miniature scenery construction. Geometry is editable in native map units.
The file stores named batches of indexed triangles, normals and per-corner colours.
Regenerate using Python 3 with NumPy. Each section can be moved independently.
"""
from pathlib import Path
from math import sin, cos, tau, pi, sqrt
from functools import lru_cache
from collections import defaultdict
from array import array
from struct import pack
import numpy as np
import json, zlib
DEST=Path(__file__).resolve().parents[2]/'diorama'/'sets'
@lru_cache(None)
def hexcol(text):
    s=text.lstrip('#')
    if len(s)==3:s=''.join(a*2 for a in s)
    return tuple(bytes.fromhex(s[:6]))

def cross(u,v):
    a,b,c=u
    i,j,k=v
    return (b*k-c*j,c*i-a*k,a*j-b*i)

def unit(u):
    l=sqrt(sum(a*a for a in u)) or 1.
    return tuple(a/l for a in u)

def basis(a,b):
    d=unit(tuple(j-i for i,j in zip(a,b)))
    r=unit(cross(d,(0,1,0) if abs(d[1])<.9999 else (0,0,1)))
    return r,cross(d,r)

@lru_cache(None)
def wheel(n):
    return tuple((cos(tau*i/n),sin(tau*i/n)) for i in range(n))

@lru_cache(None)
def fan(n):
    return tuple(k for i in range(1,n-1) for k in (0,i,i+1))

def offset(p,r,h,x,y):
    return (p[0]+r[0]*x+h[0]*y,p[1]+r[1]*x+h[1]*y,p[2]+r[2]*x+h[2]*y)

class Batch:
    def __init__(self):
        self.pts=array('f')
        self.colors=bytearray()
        self.counts=array('i')
        self.faces=array('i')
    def emit(self,points,color):
        start=len(self.pts)//3
        n=len(points)
        if n<3:return
        if isinstance(color,str):color=hexcol(color)
        c=bytes(max(0,min(255,int(k))) for k in color[:3])
        for p in points:self.pts.extend(p)
        self.colors.extend(c*n)
        self.counts.append(n)
        self.faces.extend(start+k for k in fan(n))
    def data(self):
        pts=np.frombuffer(self.pts,dtype='<f4').reshape(-1,3)*np.float32(.04)
        counts=np.frombuffer(self.counts,dtype='<i4')
        ids=np.cumsum(counts)-counts
        normals=np.cross(pts[ids+2]-pts[ids],pts[ids+1]-pts[ids])
        lengths=np.linalg.norm(normals,axis=1)
        normals[lengths<1.e-10]=[0,1,0]
        normals/=np.where(lengths<1.e-10,1.,lengths)[:,None]
        normals=np.repeat(normals,counts,axis=0)
        tint=np.ones((len(pts),4),dtype='<f4')
        tint[:,:3]=np.frombuffer(self.colors,dtype='u1').reshape(-1,3)/np.float32(255.)
        return b''.join((pts.tobytes(),normals.tobytes(),tint.tobytes(),self.faces.tobytes()))

class Model:
    def __init__(self):
        self.parts=defaultdict(Batch)
        self.current='Base'
        self.lights=[]
    def group(self,name):
        self.current=name
    def light(self,x,y,z,c,r=80,power=1.):
        c=hexcol(c) if isinstance(c,str) else c
        self.lights.append([float(x),float(y),float(z),int(c[0]),int(c[1]),int(c[2]),float(r),float(power)])
    def face(self,points,c,mat='solid'):
        self.parts[self.current,mat].emit(points,c)
    def tri(self,a,b,d,c,mat='solid'):
        self.face((a,b,d),c,mat)
    def quad(self,a,b,d,e,c,mat='solid'):
        self.face((a,b,d,e),c,mat)
    def shell(self,a,b,c,mat):
        self.face(a,c,mat)
        self.face(b[::-1],c,mat)
        for i in range(len(a)):self.quad(a[i-1],b[i-1],b[i],a[i],c,mat)
    def box(self,x,y,z,w,h,d,c,yaw=0,mat='solid'):
        if isinstance(yaw,str):mat,yaw=yaw,0.
        co,si=cos(yaw),sin(yaw)
        coords=[(x+i*co-k*si,z+i*si+k*co) for i,k in ((-w/2,-d/2),(w/2,-d/2),(w/2,d/2),(-w/2,d/2))]
        self.shell([(u,y+h/2,v) for u,v in coords],[(u,y-h/2,v) for u,v in coords],c,mat)
    def beam(self,a,b,w,c,h=None,mat='solid'):
        if isinstance(h,str):mat,h=h,None
        if h is None:h=w
        u,v=basis(a,b)
        corners=[(-w/2,-h/2),(w/2,-h/2),(w/2,h/2),(-w/2,h/2)]
        self.shell([offset(a,u,v,i,j) for i,j in corners],[offset(b,u,v,i,j) for i,j in corners],c,mat)
    def tube(self,a,b,r,c,n=8,r2=None,mat='solid'):
        if isinstance(r2,str):mat,r2=r2,None
        if r2 is None:r2=r
        u,v=basis(a,b)
        A=[offset(a,u,v,i*r,j*r) for i,j in wheel(n)]
        B=[offset(b,u,v,i*r2,j*r2) for i,j in wheel(n)]
        if r and r2:self.shell(A,B,c,mat)
        else:
            if not r:A,b=B,a
            self.face(A,c,mat)
            for k in range(n):self.tri(A[k-1],b,A[k],c,mat)
    def ell(self,x,y,z,rx,ry,rz,c,n=8,rings=4,mat='solid'):
        if isinstance(rings,str):mat,rings=rings,4
        ring=None
        for j in range(1,max(2,rings)):
            ang=pi*j/rings
            size=sin(ang)
            now=[(x+rx*d*size,y+ry*cos(ang),z+rz*e*size) for d,e in wheel(n)]
            for k in range(n):
                if ring is None:self.tri((x,y+ry,z),now[k-1],now[k],c,mat)
                else:self.quad(ring[k-1],now[k-1],now[k],ring[k],c,mat)
            ring=now
        for k in range(n):self.tri((x,y-ry,z),ring[k],ring[k-1],c,mat)
    def save(self,name):
        DEST.mkdir(exist_ok=True,parents=True)
        head={'parts':[],'lights':self.lights,'version':1}
        total=0
        for (group,kind),b in self.parts.items():
            head['parts'].append([group,kind,len(b.pts)//3,len(b.faces)])
            total+=len(b.faces)//3
        text=json.dumps(head,ensure_ascii=True).encode('utf-8')
        final=DEST/(name+'.meshbin')
        tmp=final.with_suffix('.building')
        with tmp.open('wb') as f:
            f.write(pack('<I',len(text)))
            f.write(text)
            for b in self.parts.values():
                data=b.data()
                comp=zlib.compress(data,3)
                f.write(pack('<II',len(data),len(comp)))
                f.write(comp)
        tmp.replace(final)
        print(name,total,'triangles',len(self.parts),'batches',final.stat().st_size,'bytes')
