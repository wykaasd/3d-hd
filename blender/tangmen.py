"""唐门 · Luoxia Ridge character kit. Blender 5.3 and bpy, no external textures.
Run blender -b -t 6 --python blender/tangmen.py. Units below are centimetres.
The cast use the same rest axes (-Y forward), joint names and pigment shaders.
"""
from pathlib import Path
from collections import defaultdict
from functools import lru_cache
from math import pi, tau, sin, cos, exp, sqrt, copysign
import sys
import bpy
from mathutils import Vector as V

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
sys.path.insert(0, str(HERE))
from tangmen_rig import bind

NAMES = [('tang_mingwei','唐明伟','宗主',1.015),('tan_xianggui','谭祥贵','大师兄',.950),
         ('gu_jiacheng','顾嘉诚','二师兄',.98),('tan_bozhi','谭博之','三师妹',.902)]
# Surcoat, shadow, braid, facing, cord, jade, undercoat, lining, hair, highlight
Palettes = [
 ('203557','15223C','E9BC67','F5E5C4','9F332A','55C8AB','334E77','B37B3D','201C22','493433'),
 ('1D474A','14232F','E9B35F','DBCCAA','D86C29','6BC6AF','2A6464','497A72','1B1B23','383039'),
 ('E5E5D8','153747','C8974C','FFF1D2','267975','66DBC4','33767B','8CA9A9','211922','523537'),
 ('8EBCCF','222C4A','F1BE6D','FFF1CF','C03C3F','50C9AD','B43940','3C6480','251A21','543334')]
SILK,SKIN,HAIR,BRASS,ENAMEL,INK = range(6)
SPECS = [('绢 • Silk',.69,0),('陶 • Skin',.63,0),('发 • Hair',.46,.04),
         ('金 • Gilt',.33,.64),('玉 • Glaze',.28,.11),('墨 • Ink',.58,0)]
SIDE = ((-1,'.R'),(1,'.L'))
DARK = '10141E'
LEATHER = '412936'
GILT = 'FFDC90'
TERRACOTTA = 'A94D3B'
@lru_cache(None)
def lin(color):
    if not isinstance(color,str): return color
    return tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(color))+(1.,)
def fade(a,b,t):
    return tuple(x+(y-x)*t for x,y in zip(lin(a),lin(b)))
def clamp(v,lo=0,hi=1):
    return max(lo,min(hi,v))
def spow(x,power):
    return copysign(abs(x)**power,x)
def front(x,ex=2.):
    return max(.0001,1.-abs(clamp(x,-1,1))**ex)**(1/ex)
def interp(rows,x):
    if x<=rows[0][0]: return rows[0][1:]
    for a,b in zip(rows,rows[1:]):
        if x<=b[0]:
            t=(x-a[0])/(b[0]-a[0])
            return tuple(u+(v-u)*t for u,v in zip(a[1:],b[1:]))
    return rows[-1][1:]
def smooth(rows,n=3):
    """Cubic sampling for loose hair strands, hems, ribbons and pipes."""
    out=[]
    for i in range(len(rows)-1):
        a,b,c,d=rows[max(0,i-1)],rows[i],rows[i+1],rows[min(len(rows)-1,i+2)]
        for j in range(n):
            t=j/n
            out.append(tuple(q+.5*t*(r-p+t*(2*p-5*q+4*r-s+t*(3*(q-r)+s-p))) for p,q,r,s in zip(a,b,c,d)))
    return out+[rows[-1]]
def materials():
    for label,rough,metal in SPECS:
        m=bpy.data.materials.new(label)
        if not m.node_tree: m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs['Roughness'].default_value=rough
        bs.inputs['Metallic'].default_value=metal
        if metal==0: bs.inputs['Specular IOR Level'].default_value=.26
        c=m.node_tree.nodes.new("ShaderNodeVertexColor")
        c.layer_name='Pigment'
        c.location=(-300,160)
        m.node_tree.links.new(c.outputs['Color'],bs.inputs['Base Color'])
        m.use_backface_culling=False
        mats.append(m)

class Part:
    def __init__(self,label,bone):
        self.label=label
        self.bone=bone
        self.verts=[]
        self.faces=[]
        self.colors=[]
        self.mats=[]
    def finish(self):
        if not self.verts: return
        name=artist+' · '+self.label
        m=bpy.data.meshes.new(name)
        m.from_pydata(self.verts,[],self.faces)
        m.update()
        ids=sorted(set(self.mats))
        for mat in ids: m.materials.append(mats[mat])
        m.polygons.foreach_set('material_index',[ids.index(i) for i in self.mats])
        m.polygons.foreach_set('use_smooth',[True]*len(self.faces))
        colors=m.color_attributes.new('Pigment','BYTE_COLOR','POINT')
        colors.data.foreach_set('color',[c for rgb in self.colors for c in rgb])
        m.color_attributes.active_color=colors
        obj=bpy.data.objects.new(name,m)
        bpy.context.collection.objects.link(obj)
        groups[self.bone].append(obj)
        obj['part']=self.label
    def grid(self,rows,color,m=SILK,loop=True,caps=True,flip=False):
        start=len(self.verts)
        n=len(rows[0])
        for i,row in enumerate(rows):
            for j,pos in enumerate(row):
                self.verts.append(tuple(c*scale for c in pos))
                self.colors.append(lin(color(pos,i,j) if callable(color) else color))
        for k in range(len(rows)-1):
            pos=start+k*n
            for j in range(n if loop else n-1):
                f=(pos+j,pos+(j+1)%n,pos+(j+1)%n+n,pos+j+n)
                self.faces.append(f[::-1] if flip else f)
                self.mats.append(m)
        if loop and caps:
            self.faces.extend([tuple(range(start+n-1,start-1,-1)),tuple(range(start+n*(len(rows)-1),start+n*len(rows)))])
            self.mats.extend([m,m])
    def orb(self,p,r,c,m=SILK,n=16,l=10,tilt=0):
        x,y,z=p
        a,b,d=r
        rows=[]
        for i in range(l+1):
            v=(i/l-.5)*(pi-.018)
            row=[]
            for j in range(n):
                t=tau*j/n
                sx=a*sin(t)*cos(v)
                sz=d*sin(v)
                row.append((x+sx*cos(tilt)-sz*sin(tilt),y-b*cos(t)*cos(v),z+sx*sin(tilt)+sz*cos(tilt)))
            rows.append(row)
        self.grid(rows,c,m)
    def lathe(self,rows,c,m=SILK,n=24,ex=2,pleat=0,waves=9,slope=0):
        rings=[]
        for i,(z,rx,ry,x,y) in enumerate(rows):
            ring=[]
            for j in range(n):
                t=j*tau/n
                f=1+pleat*(.70*cos(waves*t)+.30*cos(2*waves*t+.3))
                ring.append((x+rx*spow(sin(t),2/ex)*f,y-ry*spow(cos(t),2/ex)*f,z+slope*sin(t)))
            rings.append(ring)
        self.grid(rings,c,m)
    def tube(self,pts,r,c,m=SILK,n=8,steps=1,normal=None,flat=1,closed=False):
        controls=[(*p,float(r[i] if isinstance(r,(list,tuple)) else r)) for i,p in enumerate(pts)]
        path=smooth(controls,steps) if steps>1 else controls
        vec=[V(p[:3]) for p in path]
        rows=[]
        other=None
        for k,pos in enumerate(vec):
            axis=(vec[(k+1)%len(vec) if closed else min(k+1,len(vec)-1)]-vec[k-1 if k or closed else 0]).normalized()
            v=V(normal) if normal else (other if other is not None else axis.orthogonal())
            q=v-axis*v.dot(axis)
            if q.length<.02: q=axis.orthogonal()
            q.normalize()
            other=q
            w=q.cross(axis)
            rr=max(.012,path[k][3])
            rows.append([tuple(pos+rr*(w*cos(tau*j/n)+q*flat*sin(tau*j/n))) for j in range(n)])
        if closed: rows.append(rows[0])
        self.grid(rows,c,m,caps=not closed)
    def patch(self,fn,n,k,c,m=SILK,flip=False):
        self.grid([[fn(j/n,i/k) for j in range(n+1)] for i in range(k+1)],c,m,False,False,flip)

def part(label,bone='head'):
    global g
    if g: g.finish()
    g=Part(label,bone) if label else None

def diamond(x,y,z,w,h,metal,gem,angle=0):
    def p(a,b,d):
        return (x+a*cos(angle)-b*sin(angle),y-d,z+b*cos(angle)+a*sin(angle))
    pts=[p(0,h,0),p(w,0,0),p(0,-h,0),p(-w,0,0)]
    g.tube(pts,min(.31,w*.19),metal,BRASS,n=6,closed=True)
    g.orb(p(0,0,.1),(w*.64,.51,h*.52),gem,ENAMEL,12,6,angle)
def knot(x,y,z,sz,cord):
    for i in range(4):
        t=i*pi/2
        def p(a,b):
            return x+sz*(a*cos(t)-b*sin(t)),y,z+sz*(a*sin(t)+b*cos(t))
        g.tube([p(.15,-.05),p(1.1,-.4),p(1.5,0),p(1.1,.4),p(.12,.05)],.15*sz,cord,SILK,n=6,steps=3)
    g.orb((x,y-.3,z),(.55*sz,.32*sz,.55*sz),gold,BRASS,10,6)
def tassel(x,y,z,le,rad,cord):
    g.lathe([(z-le,rad,rad,x+.8,y-.6),(z-le+.35,rad,rad,x+.8,y-.6),(z-1.2,rad*.50,rad*.50,x,y),(z,.4,.4,x,y)],cord,SILK,n=18,pleat=.085,waves=6)
    g.lathe([(z-2.5,rad*.7,rad*.7,x,y),(z-1.1,rad*.74,rad*.74,x,y),(z-.65,rad*.55,rad*.55,x,y)],gold,BRASS,n=12)
    g.orb((x,y,z+.05),(.85,.85,.85),jade,ENAMEL,10,6)

def face_params(width=1., chin=1., tone=None):
    global profile,skin,expn,eyes,head_w
    head_w=[1.0,1.058,.969,.976][who]*width
    expn=[2.32,2.34,2.36,2.38][who]
    skin=tone or ['EFC09B','EDB996','EFB79D','F2BD9F'][who]
    jaw=[1.005,1.067,.937,.969][who]*chin
    profile=smooth([(127,2,3,-4.2),(127.85,5.8,7.8,-4.6),(130.2,11.2*jaw,12.9,-2.65),
                 (135.5,15.9*jaw,16.55,-.45),(141.2,18.96*head_w,18.4,.52),
                 (148.4,20.05*head_w,19,1),(156,20.25*head_w,19.55,1.4),
                 (163,19*head_w,18.9,1.5),(169.2,15*head_w,15.9,1.65),
                 (173.2,8*head_w,9,1.8),(174.1,1,1,1.8)],4)
    eyes=[145.8,145.65,145.65,145.5][who]
def bump(x,z,a,b,wx,wz):
    return exp(-((x-a)/wx)**2-((z-b)/wz)**2)
def fy(x,z):
    rx,ry,y=interp(profile,z)
    yy=y-ry*front(x/rx,expn)
    yy-=2.28*bump(x,z,0,140.8,2.22,1.74)+1.24*bump(x,z,0,143.65,1.62,4.45)
    yy-=.72*bump(abs(x),z,1.85,140.5,1.15,.75)+.4*bump(abs(x),z,10.9,141.5,5,3.5)
    yy-=.57*bump(x,z,0,136.1,5.4,1.5)
    return yy

def face(width=1., chin=1., tone=None, **options):
    face_params(width,chin,tone)
    part('面部 · Face')
    rows=[]
    for z,rx,ry,y in profile:
        pts=[]
        for j in range(96):
            # Densify in front of the nose
            t=(j-48)*tau/96
            t=t-.54*sin(t)
            x=rx*spow(sin(t),2/expn)
            pts.append((x,fy(x,z) if cos(t)>0 else y-ry*spow(cos(t),2/expn),z))
        rows.append(pts)
    def flush(p,i,j):
        x,y,z=p
        v=abs(x)
        red=clamp(.57*bump(v,z,11.7,141,4.75,2.6)+.48*bump(v,z,0,140,2.4,1.8)+.43*bump(v,z,8.4,147.2,6,2)+.23*bump(v,z,0,135.7,4,1.26))
        return fade(skin,'D96959',red if y<0 else 0)
    g.grid(rows,flush,SKIN)
    for s,_ in SIDE:
        x=s*19.4*head_w
        g.orb((x,0,141.9),(3.35,2.94,5.06),skin,SKIN,16,9,-s*.17)
        g.orb((x+s*1.1,-2.15,142.2),(1.62,.91,2.93),'CE7257',SKIN,14,8,-s*.22)
        g.orb((x+s*.85,-2.55,141.16),(1.09,.76,1.32),skin,SKIN,12,7)
        # Small nasal wings and nostril accents
        g.tube([(s*a,fy(s*a,z)-.07,z) for a,z in [(1,140),(1.48,140.1),(1.99,140.09),(2.37,140.31)]],[.045,.145,.126,.025],'A85240',INK,6,2)
    expression(**options)

def expression(glasses=None, smile=None, arch=0., gaze=1.):
    part('眼眉 · Eyes')
    for s,_ in SIDE:
        ex=[8.25,8.55,8.23,8.68][who]*s
        ew=[4.63,4.86,5.09,5.23][who]
        eh=[1.93,2.33,1.99,3.16][who]*gaze
        tilt=[.12,.15,.49,.39][who]
        z0=eyes
        def eyelid(u,top=True):
            h=max(.001,1-u*u)**.75
            return z0+tilt*u+eh*h*(1 if top else -.86)+.14*sin(u*pi)
        def project(dx,z,grow):
            x=ex+s*dx
            return (x,fy(x,z)-.32-.87*max(0,1-(dx/ew)**2-((z-z0)/eh)**2)-grow,z)
        def lid(u,v,k=0):
            u=2*u-1
            z=eyelid(u,False)*(1-v)+eyelid(u,True)*v
            return project(ew*u,z,k)
        g.patch(lid,20,7,lambda p,i,j:fade('FFF6DE','CC8975',.30*(i/7)**4+.13*abs(j/10-1)),SKIN,flip=s<0)
        iris=[1.86,2.08,1.94,2.81][who]*gaze
        def pupil(dx,z,rr,k):
            def irispoint(u,v):
                t=(u*2-1)
                h=sqrt(max(.0001,1.-t*t))*rr
                x=dx+t*rr
                bot=max(eyelid(x/ew,False)+.04,z-h)
                top=min(eyelid(x/ew,True)-.08,z+h)
                return project(x,(1-v)*bot+v*top,k)
            return irispoint
        xc=-.48
        zc=z0+.12
        g.patch(pupil(xc,zc,iris,.096),16,8,'211520',ENAMEL,flip=s<0)
        g.patch(pupil(xc,zc,iris*.825,.15),14,7,lambda p,i,j: fade('B96A31','241720',clamp(i/5)),ENAMEL,flip=s<0)
        g.patch(pupil(xc,zc+.14,iris*.62,.216),12,6,'130F17',ENAMEL,flip=s<0)
        for offset,w,z in [(-s*.33,.19,.35),(s*.23,.09,-.51)]:
            r=iris*w
            g.orb(project(xc+offset*iris,zc+z*iris,.28),(r,r*.45,r),'FFFBDF',ENAMEL,10,5)
        for up in (False,True):
            path=[]
            radii=[]
            for j in range(17):
                u=j/8-1
                z=eyelid(u,up)
                path.append(project(u*ew,z,.19))
                radii.append((.07+.19*(u+1)+.29*(1-u*u))*(.95 if up else .37))
            if up:
                x=ex+s*(ew+(.95 if who!=3 else 1.55))
                z=z0+tilt+(.42 if who!=3 else 1.28)
                path.append((x,fy(x,z)-.42,z))
                radii.append(.02)
            g.tube(path,radii,'22131B' if up else '894133',INK,7)
        # Brows vary independently from the rims
        brow_h=[5.44,6.21,5.99,6.05][who]
        da=[.43,.9,.86,.37][who]+arch
        brow=[(3.2,brow_h-da),(5.4,brow_h+.12),(9.4,brow_h+.5),(12.5,brow_h-.05),(14.8,brow_h-1.31+da)]
        points=[(s*x,fy(s*x,z0+dz)-.35,z0+dz) for x,dz in brow]
        g.tube(points,[.19,.84,.91,.62,.02],hair,INK,n=8,steps=3,normal=(0,-1,0),flat=.5)
    part('神情 · Smile')
    width=[4.56,5.39,4.58,5.06][who]
    heights=[.13,1.07,.72,-.53]
    if smile is not None: heights[who]=smile
    gape=[.07,1.95,.09,.08][who]
    def lip(u,v):
        x=(u-.5)*width*2
        z=135.58+heights[who]*(x/width)**2-.096*cos(x*1.2)+v*(1-(x/width)**2)
        return (x,fy(x,z)-.21,z)
    g.tube([lip(i/16,-gape-.4) for i in range(17)],[.04+.41*sin(pi*i/16) for i in range(17)],'D87E69',SKIN,8)
    if who==1:
        g.patch(lambda u,v:lip(u,-gape*v),16,4,'58252B',INK,True)
        def teeth(u,v):
            x,y,z=lip(.105+.79*u,-.63*v)
            return (x,y-.14,z)
        g.patch(teeth,14,2,'FFF1D2',SKIN,True)
    g.tube([lip(i/16,0) for i in range(17)],[.055+.235*sin(pi*i/16)**.48 for i in range(17)],'742F2E',INK,8)
    for s,_ in SIDE:
        p=lip(.5+s*.48,0)
        g.orb(p,(.33,.25,.31),'944636',INK,8,5)
    if (who!=3 if glasses is None else glasses): spectacles()

def spectacles():
    part('镜架 · Spectacles')
    w,h,r,th=[(6.72,3.82,.56,.257),(6.8,6.01,.86,.375),(7.47,6.3,.56,.344)][who]
    span=w+[1.67,1.55,1.69][who]
    color=['6B4730','423841','523036'][who]
    def frame(x,z):
        return (x,-21.55+3.38*(abs(x)/16)**2,z)
    z0=eyes-[.24,.91,1.13][who]
    for s,_ in SIDE:
        ps=[]
        for j in range(48):
            t=tau*j/48
            v=spow(sin(t),r)
            ps.append(frame(s*(span+w*spow(cos(t),r)*(1+.06*v)),z0+h*v))
        g.tube(ps,th,color,BRASS,8,closed=True)
        g.tube(ps[24:42],th*1.02,['B5844D','7F7471','9A6446'][who],BRASS,8)
        hinge=frame(s*(span+w),z0+1.4)
        g.tube([hinge,(s*18,-16,z0+1.6),(s*20.3,-5,146.5),(s*20,2.79,145.2)],.29,color,BRASS,7,steps=3)
        g.orb(hinge,(.91,.41,.52),gold,BRASS,10,6)
    a=span-w
    g.tube([frame(x,z0+1.25+.84*(1-(x/a)**2)) for x in [-a-.14,-a/2,0,a/2,a+.14]],.295,gold if who!=1 else color,BRASS,8,steps=2)


def locks(points,weights,depth=.58,normal=(0,-1,0),shine=True):
    # Sculpted clumps with a narrow secondary ribbon highlight.
    path=smooth([(*p,w) for p,w in zip(points,weights)],4)
    def tint(p,i,j):
        return fade(hair,hair_hi,(.32+.34*sin(i*pi/(len(path)-1)))*(.5+.5*cos(tau*(j-3)/10))**2)
    g.tube([p[:3] for p in path],[p[3] for p in path],tint,HAIR,10,normal=normal,flat=depth)
    if not shine: return
    line=[]
    for i,row in enumerate(path[1:-1],1):
        axis=(V(path[i+1][:3])-V(path[i-1][:3])).normalized()
        v=V(normal)
        q=(v-axis*v.dot(axis)).normalized()
        r=q.cross(axis)
        line.append(tuple(V(row[:3])+row[3]*(q*(depth*.958)+r*.31)))
    g.tube(line,[.025+.12*sin(pi*k/(len(line)-1)) for k in range(len(line))],fade(hair,hair_hi,.92),HAIR,5)

def hairstyle():
    part('发冠 · Crown')
    # Varied length at temples and nape; low back volume on the second disciple.
    rows=[]
    for k in range(18):
        row=[]
        for j in range(56):
            t=tau*j/56
            frontness=cos(t)
            edge=1.085+.618*(1-frontness)+.040*cos(5*t)+.027*sin(4*t)
            if who==1: edge+=.14
            if who==2: edge+=.04
            v=edge*(1-k/17)+.018
            f=1+.003*cos(11*t+v)+.005*sin(6*t-2*v)
            row.append((head_w*22.85*spow(sin(t),.81)*sin(v)*f,1.6-(22.08+.69*cos(t))*spow(cos(t),.81)*sin(v)*f,151.35+26.24*cos(v)))
        rows.append(row)
    g.grid(rows,hair,HAIR)
    # Comb lines over the back and side of the skull
    for s,_ in SIDE:
        for k in range(7):
            t1=s*(1.16+k*.306)
            end=1.41+.462*(1.-cos(t1))+(who==2)*.06
            path=[]
            for j in range(6):
                t=t1+.26*(1-j/5)
                v=.22+(end-.22)*j/5
                path.append((head_w*22.41*spow(sin(t),.83)*sin(v),1.94-22.82*spow(cos(t),.835)*sin(v),151.56+26.45*cos(v)))
            locks(path,[1.36,3.58,4.41,3.81,2.87,.06],.51,(sin(t1),-cos(t1),.18),k%2==1)
    part('额发 · Fringe')
    if who==0:
        locks([(6,-6,175),(3,-14,172),(-5,-18.6,168),(-13,-17.1,160.5),(-19,-11,152),(-20,-7,147)],
              [2.,4.75,5.54,4.15,2.12,.105],.7)
        locks([(7,-7,174.4),(-3,-11.4,174.3),(-12,-13.5,168.4),(-19.6,-10.87,158.3),(-21,-6,151)],
              [2,4.45,4.55,3.83,.09],.62)
        locks([(6.6,-14,170.3),(-2.4,-19.6,165.6),(-9,-19.3,160.4),(-14.4,-16.7,153.7)],
              [1.02,2.9,2,.03],.6)
        locks([(7,-9,173),(11.5,-14.2,169),(15,-14,162.2),(19,-10.5,154),(20,-6,147.6)],
              [2.44,4.2,3.95,2.64,.07],.68)
        locks([(7,-5,175),(14,-9,170.6),(19,-10,164.8),(21.8,-4,156.2),(21.3,-1.3,149.5)],
              [1.8,3.75,3.7,2.3,.04],.65)
        for s,_ in SIDE:
            locks([(s*19,-6,159),(s*20.15,-5,151.4),(s*19.65,-4.5,143.1)],[2.5,2.37,.055],.79)
        # A narrow gilt clasp, tucked into the side part
        for j in range(2):
            g.tube([(17+j*.55,-16+j*.2,161-j*1.4),(20+j*.4,-13,162.5-j*1.4),(21.5,-10,163.8-j*1.4)],.27,gold,BRASS,7,steps=3)
    elif who==1:
        # Cropped, irregular bangs
        for i in range(-5,6):
            x=i*3.9
            u=abs(i)/5
            top=(x*.45-.2,-6,177-3*u)
            end=[148.3,153,155.5,153.85,155.5,154.4,156,155,157.1,153.5,149.2][i+5]
            y=-21.1+10.*u**3.1
            locks([top,(x*.79-1,-14+4*u,171.8-u*2),(x-1,y+.23,163-u*3),
                   (x+.12,y-.45,(end+161-u*3)/2),(x+.51+1.35*sin(i*3.5),y-.24,end-1)],
                  [1.05,3.33,3.22,1.93,.055],.65,shine=i%2==0)
        for i in (-1,0,1):
            locks([(i*4,-9,174),(i*5,-5.3,177.8),(i*6+3,-2.4,179.5-i*i)],[2.2,1.38,.05],.67)
    elif who==2:
        for s,_ in SIDE:
            # Layered wolf cut, flaring away from the collar
            for k in range(5):
                t=k*.37
                xx=s*(21*cos(t)+1.7)
                y=2.25+16*sin(t)
                low=[129.1,122.5,119.6,117.2,118.8][k]+s*1.2
                locks([(xx*.7,y*.59,169),(xx-.35*s,y,150),(xx*.95,y+1.3,138),(xx*1.08,y+2.5,low+4),
                       (xx*1.29+s*1.77,y-1.6,low+1.9*k%3)],
                      [3,6.92,5.3,4.05,.05],.82,(s*.77,.62 if k>0 else -.4,0),k%2==0)
            locks([(s*.86,-10,174),(s*9,-16.5,169),(s*14.86,-17.9,158),
                   (s*17.69,-17.34,146),(s*18.4,-15.53,138.6),(s*15.33,-14.37,134.82)],
                  [1.1,4.8,4.35,3.88,1.8,.04],.74)
            locks([(s*2,-8.8,174),(s*10.2,-11,172),(s*18.45,-14,162.8),
                   (s*20.3,-13.7,149),(s*21.9,-11.8,141),(s*(25.6-s),-10.3,138.9)],
                  [2.,5.3,5.45,4.4,2.75,.07],.72)
            locks([(s*3,-3,175),(s*16,-5.5,171),(s*21.42,-5.3,160),
                   (s*22.5,-5,147.4),(s*25.8,-7.6,139.1),(s*25.3,-9,134.2+s)],
                  [1.5,4.9,4.15,3.63,2.69,.045],.84)
            locks([(s*.6,-11,173),(s*8,-17.4,166),(s*13.63,-19.9,153),
                   (s*(15.2-.63*s),-20.26,140.1+s*2.46)],[.5,1.5,1.07,.08],.8)
        for i in range(2):
            locks([(-3+i*4,-5,175),(2+i*3,-4.4,179+i),(10+i*2,-2,179-i),(15+i*3,-1,175)],
                  [.61,.55,.34,.05],.45)
    else:
        # Swept curls, open forehead, small individual flyaways
        for s,_ in SIDE:
            delta=-1.4 if s==-1 else .46
            locks([(-3,-9.7,170),(s*6.5,-15.7,172.3),(s*14,-18.5,169+delta),
                   (s*17.6,-17.76,160+delta),(s*17.2,-17.15,152.5+delta),(s*14.7,-16.2,149.4+delta)],
                  [1.4,4.45,5.21,4.32,2.13,.07],.91)
            locks([(-3,-5,173),(s*8,-9.5,176.1),(s*18.46,-12,172+delta),(s*22.72,-10.4,164+delta),
                   (s*22,-9.8,156),(s*24.54,-10,151.35),(s*29.7,-8.6,152.67)],
                  [2.3,5,5.6,4.87,4.4,2.7,.08],.91)
            locks([(s*16,-8,168),(s*21.3,-9,155.3),(s*21,-8.34,145.3),(s*19.75,-7.72,137.9)],
                  [3.,3.65,1.53,.03],.6)
            locks([(s*16,-3,171),(s*23.7,-1,162.6),(s*24.2,1.1,154.5),(s*29.1,.7,154.45)],
                  [2.4,3.88,2.74,.08],.68)
        locks([(-4,-9.3,170),(-4,-11.2,178.5),(1,-9.3,180.7),(8.35,-6.6,176.6)],
              [1.63,3.22,1.45,.05],.67)
        locks([(-5,-10,172),(-10,-16,175),(-18,-19.3,168),(-20,-18.6,158)],
              [2.05,2.64,2.87,.08],.68)
        part('海棠簪 · Blossom')
        for s,_ in SIDE:
            g.orb((s*20.21,-3.18,137.75),(.78,.72,.76),gold,BRASS,10,6)
            g.tube([(s*20.23,-3.18,137.63),(s*20.2,-3.42,134.47)],.131,gold,BRASS,6)
            g.orb((s*20.2,-3.49,133.87),(.78,.69,1.51),jade,ENAMEL,10,6)
        g.tube([(18.56,-13.51,161),(23.7,-12.87,164.68),(29.61,-8.62,170.63)],.35,gold,BRASS,n=8,steps=3)
        g.orb((29.6,-8.62,170.65),(1.12,.77,1.12),jade,ENAMEL,12,7)
        for x,y,z,r in [(22.5,-15,162.27,2.23),(26.31,-12.56,166,1.39)]:
            for j in range(5):
                a=tau*j/5
                g.orb((x+sin(a)*r,y,z+cos(a)*r),(.76*r,.47*r,r*1.17),accent,SILK,12,7,-a)
            g.orb((x,y-.81,z),(r*.51,r*.48,r*.51),GILT,BRASS,12,7)
        for j in range(2):
            x=24.1+j*1.84
            z=147.8+j*3.5
            g.tube([(23.5,-14.3,162.31),(x,-15.33,155.41),(x,-15.05,z)],.123,gold,BRASS,n=6,steps=3)
            g.orb((x,-15.15,z),(.68,.63,.97),jade,ENAMEL,10,6)



def robe(length=None, seal=True):
    global torso, bulk, hem
    bulk=[1.02,1.095,.94,.874][who]
    hem=length or [17.,53.,34.,49.][who]
    part('交领 · Jacket','chest')
    g.lathe([(111,7.95,7.86,0,0),(121,7.31,7.32,0,0),(126,7.,6.36,0,0),(135,8.19,7.7,0,0)],skin,SKIN)
    torso=[(78,17.4,12.21),(87,16.9,11.86),(90,17.4,12.65),(95,18.58,12.89),
          (102,20.6,13.54),(111,22.02,13.71),(116.5,21.55,12.81),(119,19.9,11.95),
          (121.2,14.5,10.14),(122.45,9.56,8.35),(123,8.4,7.88)]
    g.lathe([(z,w*bulk,d*bulk,0,0) for z,w,d in torso],main,SILK,40,ex=2.25)
    # Facing bands run on the fabric surface and wrap around the nape.
    def chest_y(x,z):
        w,d=interp(torso,z)
        return -d*bulk*front(x/(bulk*w),2.25)
    def panel(path,color,extra,edge=False,trimcolor=None):
        # Path rows: left edge, right edge and height.
        def pt(u,v,h=0):
            z=path[0][0]+v*(path[-1][0]-path[0][0])
            left,right=interp(path,z)
            x=(left+(right-left)*u)*bulk
            return x,chest_y(x,z)-extra-h-.14*sin(pi*u),z
        g.patch(pt,10,24,color)
        if edge:
            for u in (.035,.965):
                g.tube([pt(u,i/32,.13) for i in range(33)],.205,trimcolor or gold,BRASS if trimcolor is None else SILK,6)
    g.lathe([(119,10.35,9.38,0,0),(123,9.7,8.47,0,0),(126.5,8.42,7.67,0,.2),(126.93,7.45,7.2,0,.2)],ivory,SILK,36)
    for h,w,c in [(125.64,.45,trim),(126.18,.34,gold)]:
        g.lathe([(z,8.76-(z-125.64)*.31,7.99-(z-125.64)*.28,0,.16) for z in (h,h+w)],c,BRASS if c==gold else SILK,36)
    panel([(87,10,15.5),(96,2.1,14),(108,-3.9,12.54),(118,-8.75,9),(122,-6.8,6.8)],ivory,.5)
    panel([(90.0,10.4,14.39),(96,6.27,11.76),(103,.41,6.4),(112,-6.2,.26),(121,-10.5,-5.5),(122,-7.61,-5.95)],under,.89,True,trim)
    panel([(89.6,8.48,13.4),(93,6.44,11.23),(108,-4.3,-.17),(119,-8.21,-4.57),(122,-7.8,-5.85)],ivory,1.21)
    panel([(89,-14.35,-8.72),(100,-10.9,-3.26),(112,-2.0,4.9),(121,5.4,11.1),(122,5.56,8.6)],navy,1.46,True)
    panel([(89,-10.5,-8.44),(103,-3.33,-1.13),(113,4.4,6.9),(121,8.2,10.64),(122,7.1,8.3)],under if who==3 else trim,1.67)
    panel([(86,-15.54,-13.27),(105,-4.7,-2.15),(117,3.8,6.68),(122,6.4,7.9)],ivory,1.83)
    # Fine echo line from the lapel to the belt. The master wears a second coat.
    if who in (0,2):
        for s,_ in SIDE:
            trail=[(87,6.,11.2),(100,9.08,14.7),(111,10.6,16.64),(119,9.12,14.45),(121,7.7,10.51)]
            path=[(z,(a if s>0 else -b),(b if s>0 else -a)) for z,a,b in trail]
            panel(path,under if who==0 else main,2.,True,trim if who==2 else gold)
            panel([(z,a+.76,b-.76) for z,a,b in path],navy if who==0 else under,2.16)
            for i in range(5):
                z=93.7+i*5.26
                a,b=interp(path,z)
                x=(a+b)*.5*bulk
                diamond(x,chest_y(x,z)-2.65,z,.84,1.74,gold,trim if who==0 else ivory,-.19*s)
        if who==0:
            diamond(.08,-15.64,113.6,2.23,3.59,gold,accent,.58)
    if who==1:
        part('围巾 · Cowl','chest')
        g.lathe([(110,12,13,0,0),(114,19,15,0,.55),(120,20,15.78,0,1),
                 (125.3,15.6,12.6,0,1.2),(126.5,10.28,10.55,0,.94)],navy,SILK,44,slope=1.24)
        for k in range(3):
            g.tube([(-16.32,-4.2,118.4+k*1.1),(-12,-12.25,116.75+k*2.6),(-6.2,-15.7,113.1+k*2.93),
                    (3,-16.27,112.46+k*2.66),(13,-13.56,116.55+k*2.39),(16.42,-4.56,119.21+k*1.46)],
                   [.2,1.75,2.15,2.12,1.65,.44],fade(navy,under,k*.12),SILK,10,steps=3)
        g.tube([(-16.8,-6,118.5),(-11.5,-14,115.4),(-5.84,-17.06,111.93),(4,-17.66,111.6),
                (13.4,-14.4,115.5),(16.82,-4.56,119.22)],.41,accent,SILK,n=7,steps=4)
        # Hood behind, derived from the reference's folded collar
        g.orb((0,10.66,111.3),(18.9,8.57,14.16),navy,SILK,28,14)
        knot(10.6,-16.2,114.3,2.04,accent)
        for i in range(2):
            x=10.4+i*2.62
            g.tube([(10.53,-15.49,114.2),(x,-15.61,109.48),(x-1,-14.77,104.78+i*2.47)],.32,accent,SILK,7,steps=3)
            g.orb((x-1,-14.77,104.78+i*2.47),(.51,.51,.99),gold,BRASS,10,6)
    if who==3:
        # Cropped shoulder cape with a narrow contrast edge
        part('云肩 · Capelet','chest')
        for s,_ in SIDE:
            def capep(u,v):
                angle=(.24+u*2.905)*s
                a=10.7+v**.83*21.0
                d=10.15+v**.84*10.25
                return (a*sin(angle),-d*cos(angle)+2*v,123.21-v*13.4-1.34*sin(u*tau*2.52)*v**3+.87*cos(angle))
            g.patch(capep,38,5,main,flip=s>0)
            for v,c,r in [(1,navy,.86),(.892,gold,.29),(.805,ivory,.25)]:
                g.tube([capep(j/40,v) for j in range(41)],r,c,BRASS if c==gold else SILK,n=7)
            for u in (.078,.11):
                x,y,z=capep(u,.64)
                g.orb((x,y-1,z),(.4,.27,.4),GILT,BRASS,8,5)
        g.tube([(2.9,-16.5,116.5),(2.9,-17.7,114.57),(2.9,-17.9,112.9)],.31,accent,SILK,7,2)
        knot(2.9,-16.25,116.7,2.4,accent)
        tassel(2.9,-17.9,112.97,8.71,1.12,accent)

    if seal: back_badge()

def back_badge():
    part('唐门 · Seal','chest')
    # Seal viewed from behind. Left on the viewer's screen is +X here.
    z=[106,110.6,106,101.6][who]
    y=[14.4,19.1,13.4,12.17][who]
    r=[7.32,6.64,6.52,5.81][who]
    g.orb((0,y,z),(r+.31,1.07,r+.31),navy,SILK,n=28,l=10)
    for rad,w,c in [(1,.31,gold),(.88,.16,trim)]:
        g.tube([(rad*r*cos(tau*i/28),y+.61,z+rad*r*sin(tau*i/28)) for i in range(28)],w,c,BRASS,6,closed=True)
    strokes=[[(.47,.03),(.53,.12)],[(.14,.19),(.91,.19)],[(.19,.19),(.19,.58),(.15,.81),(.052,.961)],
             [(.333,.31),(.811,.31),(.811,.587),(.319,.587)],[(.229,.45),(.932,.45)],[(.538,.2),(.538,.676)],
             [(.34,.967),(.34,.721),(.809,.721),(.809,.967)],[(.357,.938),(.819,.938)]]
    for stroke in strokes:
        pts=[((.5-x)*r*1.21,y+1.11,z+(.5-h)*r*1.23) for x,h in stroke]
        g.tube(pts,.036*r,GILT,BRASS,7)
    if who==1: return
    for s,_ in SIDE:
        g.tube([(s*r*.6,y+.06,z-r*.97),(s*r,y-1,z-r*.47),
                (s*(r+4.71),y-2.21,z+.7),(s*(r+3.66),y-1.95,z+1.85),(s*(r+2.4),y-1.38,z+1.16)],
               [.14,.42,.37,.32,.035],trim,SILK,n=6,steps=3)

def lower_coat():
    part('衣摆 · Pleated robe','pelvis')
    wide=[30.7,25.6,31.6,30][who]
    depth=[22.6,17.87,21.8,21.35][who]
    folds=[10,8,10,14][who]
    def hem_point(u,v,offset=0):
        t=u*tau
        f=(1.-v)
        r=1.+f*(.046*cos(t*folds)+.018*cos(t*folds*2+.11))
        w=(17.5*bulk+(wide-17.5*bulk)*f**.87)*r
        d=(12.07*bulk+(depth-12.07*bulk)*f**.84)*r
        swing=(1.1*cos(folds*t)+.34*cos(4*t+.71)+[.95,2.61,1.92,1.78][who]*sin(t+.38))*f
        return (sin(t)*(w+offset),-cos(t)*(d+offset)+1.15*f,hem+(85-hem)*v+swing)
    # Narrow piped bands follow the actual folds.
    def gown(start,end,c,off,material=SILK):
        g.grid([[hem_point(j/84,start+(end-start)*i/8,off) for j in range(84)] for i in range(9)],c,material,caps=False)
    def piping(z,h,c,off,material):
        g.grid([[hem_point(j/84,(z+i*h)/(85-hem),off) for j in range(84)] for i in range(2)],c,material,caps=False)
    gown(0,1,under if who!=0 else main,.01)
    piping(.05,[5.52,3.9,5.2,4.8][who],navy,.33,SILK)
    piping(.15,.68,gold,.57,BRASS)
    piping(3.08,.6,trim if who!=3 else ivory,.64,SILK)
    piping(5.45,.57,gold,.51,BRASS)
    # Vertical fabric stripes between borders
    for k in range(folds):
        u=(k+.5)/folds
        g.tube([hem_point(u,.082+i*.10,.27) for i in range(10)],.118,trim if who!=0 else under,SILK,n=5)
    # Side panels drape further out at the bottom, leaving the pleated front visible.
    for s,_ in SIDE:
        a=[.056,.088,.083,.105][who]
        c=navy if who==0 else main
        def side(u,v,off=.81):
            t=a*(1-v)+.007*v+u*(.503-a*(1-v)-.007*v)
            p=hem_point(t*s,v,off)
            return (p[0],p[1],p[2]+(1-v)*(3.84+1.81*cos(u*tau)+(who==2)*10*(1-u)**4+(who==3)*7.4))
        g.patch(side,48,8,c,flip=s<0)
        for v,r,color in [(0,.51,navy),(.028,.34,gold),(.077,.22,trim)]:
            g.tube([side(j/48,v,.979) for j in range(49)],r,color,BRASS if color==gold else SILK,n=6)
        for u,r,col in [(0,.62,trim if who!=0 else under),(.012,.29,gold)]:
            g.tube([side(u,j/12,1.16) for j in range(13)],r,col,BRASS if col==gold else SILK,n=6)
        if who in (0,2):
            # Motif repeated on each panel of the long coat
            for i in range(4):
                v=(.242 if who==0 else .302)+i*.137
                for sign in (1,-1):
                    g.tube([side(.065,v-.042,1.08),side(.065+.017*sign,v,1.07),side(.065,v+.042,1.08)],.2,trim if who==2 else gold,BRASS,n=6)
        if who in (0,2):
            # Subtle rising cloud embroidery on the hem, mirrored at the back.
            for back in (False,True):
                def plume(u,v):
                    return side(.484-u if back else u,v+(0.07 if who==2 else 0),1.04)
                g.tube([plume(u,v) for u,v in [(.022,.147),(.075,.194),(.102,.157),(.088,.131),(.068,.137),(.08,.155)]],
                       [.04,.41,.31,.27,.22,.03],trim if who==2 else gold,BRASS,n=6,steps=4)
                g.tube([plume(u,v) for u,v in [(.097,.182),(.125,.227),(.16,.252),(.184,.247)]],
                       [.16,.4,.33,.026],trim,SILK,n=6,steps=4)
    # Embroidered front fall and shaded underside
    if who in (0,3):
        def tab(u,v):
            x=(2*u-1)*(5.44+1.8*(1-v))
            return (x-.44*(1-v),-12.41*bulk-(depth-12.41*bulk)*(1-v)**.82-2.34,hem+2.8+v*(80-hem)+abs(u-.5)*(1-v)*8)
        g.patch(tab,8,12,under if who==0 else navy)
        for u in (.061,.939):
            g.tube([tab(u,j/13) for j in range(14)],.25,gold,BRASS,6)
        for v in (.05,.10):
            g.tube([tab(j/18,v) for j in range(19)],.21,gold,BRASS,6)
        x,y,z=tab(.5,.27)
        diamond(x,y-.47,z,3.8,5.81,gold,jade if who==0 else accent)
        for k in range(3):
            g.orb((x,y-.19,z+7.6+1.83*k),(.5,.4,.5),gold,BRASS,8,5)
    # Close hem under the skirt in matching shade
    g.grid([[hem_point(j/84,0,0) for j in range(84)],[(16*sin(tau*j/84),-11*cos(tau*j/84),hem+9) for j in range(84)]],navy,SILK,caps=False,flip=True)

def belt(pouches=True):
    part('束带 · Sash','pelvis')
    def ring(h0,h1,r,c,m=SILK):
        g.lathe([(z,(18.71+r)*bulk,(14.21+r)*bulk,0,-.15) for z in [h0,h0+.27,h1-.27,h1]],c,m,40,ex=2.17)
    ring(79,91,.21,navy)
    ring(80.1,89.3,.72,accent if who in (1,3) else under)
    ring(81.12,87.5,1.05,LEATHER if who==1 else navy)
    for z in (81.14,87.2,89.17,79.22):
        ring(z,z+.62,1.17,gold if z<88 and z>81 else trim,BRASS)
    y=-15.91*bulk
    for i in range(12):
        t=i*tau/12
        x,z=20.31*bulk*sin(t),84.47
        yy=y*cos(t)
        g.orb((x,yy,z),(.92,.96,.92),gold,BRASS,10,6)
    g.orb((0,y-.48,84.83),(5.75,1.48,4.87),gold,BRASS,20,10)
    g.orb((0,y-1.43,84.85),(4.83,.96,3.97),navy,SILK,20,10)
    diamond(0,y-2.6,84.83,4.55,3.86,GILT,accent if who==1 else jade)
    # Diagonal trim, bow and two individual woven tails.
    side=[-1,1,-1,1][who]
    x=side*12*bulk
    for i in range(2):
        z0=84-i*1.8
        g.tube([(side*18.7*bulk,4,z0),(side*18.77*bulk,-5,z0+1.44),
                (x,-14.38*bulk,z0),(side*7.7,-16.12*bulk,z0-4.78),
                (0,y-1.12,z0-2.1)],[.43,.48,.54,.36,.22],gold if i else accent,SILK,n=7,steps=3)
        length=[[37,24],[15,22],[35,41],[19,26]][who][i]
        if not pouches: length=min(length,79-hem-i*3)
        def ribbon(u,v):
            return x+side*(1.22*i+(u-.5)*(3.85-i)+v*((7+3.38*i)*v+2.19*sin(4*v+i))), -15.9*bulk-2.7*v+i*.66+.39*sin(v*6), 84-length*v+(u-.5)*2.61
        g.patch(ribbon,4,13,accent if i==0 else trim,flip=side>0)
        for v in (.86,.92):
            g.tube([ribbon(0,v),ribbon(1,v)],.26,gold,BRASS,6)
    knot(x,-15.87*bulk,83.56,2.11,accent)
    g.tube([(x,-15.73*bulk,83.7),(x-side*2.3,-18,79),(x-side*1.16,-19.28,74.66)],.294,gold,BRASS,6,steps=3)
    x-=side*1.16
    g.orb((x,-19.33,73.27),(2.16,.88,2.61),jade,ENAMEL,14,8)
    diamond(x,-20.14,73.23,1.31,1.9,GILT,navy)
    tassel(x,-19.34,70.43,11.8,1.49,accent)
    # A small field case for the senior and medicine tubes for the second disciple.
    if pouches and who in (1,2):
        xx=-side*17.41
        if who==1:
            g.lathe([(70.12,4,3,xx,-10.5),(71,6.35,4.3,xx,-10.5),(80,6,4.15,xx,-10.5),(82.3,5.11,3.7,xx,-10.5)],'804431',SILK,20,ex=3.3)
            g.lathe([(75,6.24,4.55,xx,-10.87),(77,6.5,4.94,xx,-10.87),(82,6.2,4.31,xx,-10.87),(83.12,5.34,3.58,xx,-10.49)],'A86338',SILK,20,ex=3.3)
            diamond(xx,-15.93,76.55,1.65,2.58,gold,navy)
        else:
            for i in range(3):
                xp=xx+i*2.53-2.18
                for lo,hi,r,c in [(68,81,1.22,LEATHER),(79.1,81.1,1.32,gold),(70.7,73.5,1.35,accent)]:
                    g.tube([(xp+(81-z)*.24,-10.83,z+i*.8) for z in [lo,hi]],r,c,BRASS if c==gold else SILK,n=10)


def limb_coords(s):
    a=[1,1.06,.975,.936][who]
    return (s*19.5*a,0,111.3),(s*27.8*a,-1.9,91.5),(s*32.67*a,-7.4,73),(s*32.82*a,-9.78,60.03)

def arms(s,L,bracers=False):
    sh,el,wr,hand=limb_coords(s)
    zf=[.99,1.05,.935,.877][who]
    def loft(rows,c,mat=SILK):
        g.lathe([(z,a*zf,d*zf,x*s,y) for z,a,d,x,y in rows],c,mat,28,pleat=.011,waves=6)
    def bands(a,b,x,y,z,r,c,m):
        loft([(z-a,r,r+.73,x,y),(z+b,r,r+.73,x-.18,y+.14)],c,m)
    sw,ew,ww=abs(sh[0]),abs(el[0]),abs(wr[0])
    part('披袖 · Upper sleeve'+L,'upper_arm'+L)
    cap=.72 if who in (1,3) else 1.
    loft([(87.8,8.53,9.7,ew+.38,-2.29),(90,9.23,9.65,ew,-2),
          (93.3,9.04,9.96,ew-.33,-1.6),(94.2,9.78,10.26,ew-.62,-1.56),
          (97.2,9.72,10.01,ew-1,-.84),(104,10.22,11.51,sw+3.84,-.1),
          (111,10.14*cap,11.14*cap,sw+2.08,0),(115.8,8.52*cap,9.64*cap,sw+.6,.1),
          (118,6.58*cap,8*cap,sw-.91,.2),(119.51,3.57*cap,5.14*cap,sw-2.4,.23)],main if who!=1 else under)
    bands(.54,.6,ew-1.0,-1.0,96.5,10.05,trim,SILK)
    if who==1:
        # Offset lamellae and paired gold buttons
        for k in range(2):
            x=sw+2.69+k*1.82
            z=109.48-5.66*k
            loft([(z-1.7,10.53,11.43,x,-.18),(z-1.35,10.87,11.8,x,-.18),
                  (z+4,10.2,11.68,x-1.81,-.1),(z+7.47,8.21,10.15,x-2.88,0),(z+9.19,7.6,8.53,x-3.7,0),(z+10.71,4.28,5.12,x-5,0)],navy if k==0 else main)
            bands(.62,.38,x,-.21,z-1.36,11.05,gold,BRASS)
            g.orb((s*x,-12.21*zf,z+1),(.76,.7,.76),gold,BRASS,10,6)
    part('护臂 · Bracer'+L,'forearm'+L)
    loft([(70.98,4.67,4.86,ww,-7.72),(74,5.11,5.,ww,-6.97),(84.1,7.19,7.59,ew+2,-4.43),
          (89.6,7.64,8.41,ew+.45,-2.34),(93.41,7.55,7.83,ew-.47,-1.12)],navy)
    if who in (0,2) and not bracers:
        # Bell sleeves with a contrasting doubled cuff and piped edging
        rw=[10.14,0,9.14,0][who]
        cm=ww-(2.73 if who==0 else 2.53)
        loft([(70.5,rw-.58,rw+2.09,cm,-5.14),(71.4,rw+.12,rw+2.89,cm,-5),
              (79.1,rw-.09,rw+2.52,cm-.21,-4.3),(88.41,9.5,10.5,ew+.12,-2.15),
              (94.08,8.58,9.48,ew-.71,-1.63)],main)
        for z,h,c in [(70.81,6.34,navy),(71.1,.74,gold),(76.4,.7,gold),(78.32,.52,trim)]:
            loft([(z,rw+.68,rw+3.53,cm,-5.03),(z+h,rw+.68,rw+3.53,cm,-5.04)],c,BRASS if c==gold else SILK)
        diamond(s*cm,-5.1-(rw+3.55)*zf,74.23,1.62,2.08,gold,jade)
    else:
        for i in range(3):
            z=74+i*5
            x=ww-.96*i
            loft([(z,5.97+i*.81,6.26+i*.85,x,-7+1.14*i),
                  (z+3.2,6.33+i*.82,7.04+i*.79,x-.82,-6+1.14*i)],
                 LEATHER if who==1 else under)
            bands(.23,.57,x,-7+1.14*i,z,6.17+i*.8,gold,BRASS)
        diamond(s*(ww-1.3),-13.53,81.3,2.27,3.21,gold,jade if who==3 else accent,s*.23)
    bands(.57,.57,ww,-7.61,71.28,4.86,ivory,SILK)
    part('手 · Hand'+L,'hand'+L)
    r=zf
    x=s*ww
    # Softly closed fists with short overlapping knuckles and an opposed thumb.
    g.orb((x,-8.62,67.35),(4.36*r,5.19*r,6.94*r),skin,SKIN,18,11,s*.03)
    g.orb((x,-7.7,71.99),(3.94*r,4.19*r,4.91*r),skin,SKIN,16,8)
    for j in range(4):
        g.orb((x-s*(.07+j*.08),-12.05+j*2.15*r,64.07+j*.11),
              ((3.33+.32*sin(j))*r,1.57*r,(3.53+.32*sin(j)-j*.21)*r),skin,SKIN,12,7,s*.42)
    g.orb((x-2.78*s,-12.5,66.93),(2.48*r,2.55*r,3.89*r),skin,SKIN,14,9,-s*.45)

def legs(s,L):
    ax=11.24*s
    part('灯笼裤 · Trousers'+L,'thigh'+L)
    g.lathe([(35.13,7.1,7.4,10.87*s,-.92),(40.67,8.9,9.5,10.76*s,-.77),
             (43,10.67,10.8,10.67*s,-.6),(46.3,10.22,10.81,10.52*s,-.6),
             (51.8,9.95,10.57,10.19*s,0),(67,9.19,10.23,9.19*s,0),(78.01,9.09,10.03,8.88*s,0)],
            navy,SILK,22,pleat=.033,waves=6)
    part('绑腿 · Gaiters'+L,'shin'+L)
    g.lathe([(7.66,6.67,6.73,ax,.41),(14,6.02,6.35,ax,.25),(22.4,6.97,7.2,ax,.08),
             (32.5,7.89,8.31,ax,-.1),(40.89,8.1,8.66,ax,-.51)],navy if who!=1 else LEATHER,SILK,22)
    for z,r,c,h in [(11.78,6.98,trim,1.44),(14.26,6.57,gold,.74),(32,8.01,main,6.48),(36.8,8.44,trim,2.14),(39.1,8.25,gold,.67)]:
        g.lathe([(z,r,r+.67,ax,-.18),(z+h,r+.24,r+.89,ax,-.18)],c,BRASS if c==gold else SILK,22)
    if who in (1,3):
        for idx in range(3):
            arr=[]
            for i in range(21):
                t=i*tau/20
                z=16.34+5.2*idx+2.32*sin(t)*s*(-1)**idx
                w=6.48+(z-14)*.094
                arr.append((ax+w*sin(t),-.19-(w+.33)*cos(t),z))
            g.tube(arr,.72,trim if who==1 else ivory,SILK,6)
        diamond(ax,-9.2,35.95,2.1,2.45,gold,accent)
    part('云履 · Boots'+L,'foot'+L)
    for rows,c in [([(0,7.35,12.67),(1.41,7.81,13.56),(2.77,7.81,13.43)],DARK),
                   ([(2.41,7.87,13.48),(3.65,7.96,13.51)],ivory if who!=1 else trim)]:
        g.lathe([(z,w,d,ax+.62*s,-5.23) for z,w,d in rows],c,SILK,24,ex=2.68)
    g.lathe([(3.55,7.89,13.54,ax+.62*s,-5.18),(6.12,7.89,13.39,ax+.63*s,-5.11),
             (8.7,7.36,11.96,ax+.58*s,-4.91),(10.48,6.5,8.82,ax+.36*s,-1.64),
             (14.12,6.1,6.64,ax,.22)],navy if who!=1 else LEATHER,SILK,24,ex=2.56)
    g.tube([(ax+s*x,y,z) for x,y,z in [(-6,-11,8.45),(-4.2,-14,9.16),(.8,-16,9.53),(5.57,-14,9.16),(7.1,-11,8.45)]],
           [.13,.46,.57,.46,.13],trim,SILK,6,steps=3)

def joints():
    pts=dict(pelvis=(0,0,74),chest=(0,0,92),neck=(0,0,119),head=(0,0,130),crown=(0,0,172))
    for s,L in SIDE:
        for k,p in zip(('shoulder','elbow','wrist','hand'),limb_coords(s)):
            pts[k+L]=p
        for k,p in zip(('hip','knee','ankle','toe'),[(s*9,0,74),(s*10.8,-.8,40),(s*11.24,0,9),(s*11.75,-16,5)]):
            pts[k+L]=p
    return {k:tuple(v*scale for v in pos) for k,pos in pts.items()}

def weighting(obj,point,bone):
    x,y,z=point/scale
    s=bone[-2:]
    def mix(first,second,w):
        t=round(clamp(w),3)
        return {first:1-t,second:t}
    if bone=='chest':
        if z<103: return mix('pelvis','chest',(z-88)/15)
        if z>=122 and obj['part'].endswith('Jacket'): return mix('chest','neck',.7*(z-122)/10)
    if bone.startswith(('forearm','upper_arm')) and 85<=z<=98:
        return mix('forearm'+s,'upper_arm'+s,(z-85)/13)
    if bone.startswith(('shin.','thigh.')) and 35<=z<=47:
        return mix('shin'+s,'thigh'+s,(z-35)/12)
    if bone=='pelvis' and z<70 and 'robe' in obj['part']:
        # Full length cloth follows the near leg, softened at the front overlap.
        w=clamp((70-z)/24)*.66
        t=clamp(.5+x/19)
        return {'pelvis':1-w,'thigh.L':round(w*t,3),'thigh.R':round(w*(1-t),3)}
    return None

def assemble():
    face()
    hairstyle()
    robe()
    lower_coat()
    belt()
    for side,suffix in SIDE:
        arms(side,suffix)
        legs(side,suffix)
    part(None)


def studio():
    # Render-only seamless warm paper sweep and a soft three-light setup.
    sc=bpy.context.scene
    lights=bpy.data.collections.new('画室 · Studio')
    sc.collection.children.link(lights)
    def shot_item(obj):
        for c in list(obj.users_collection): c.objects.unlink(obj)
        lights.objects.link(obj)
    sc.world=bpy.data.worlds.new('Warm ivory')
    sc.world.color=(.44,.40,.38)
    sc.render.engine='CYCLES'
    sc.cycles.samples=28
    sc.cycles.use_denoising=True
    sc.cycles.max_bounces=4
    sc.render.resolution_x=2560
    sc.render.resolution_y=1440
    sc.render.resolution_percentage=100
    sc.view_settings.view_transform='AgX'
    sc.view_settings.look='AgX - Medium High Contrast'
    def aim_at(ob):
        ob.rotation_euler=(V((0,0,.93))-ob.location).to_track_quat('-Z','Y').to_euler()
    for idx,(p,watts,size,col) in enumerate([((-2.63,-3.2,4.45),335,3.1,(1,.89,.78)),
                                               ((2.76,-3.23,2.2),152,2.7,(.78,.89,1)),
                                               ((1.32,1.17,3.83),490,2.52,(1,.88,.66))]):
        bpy.ops.object.light_add(type='AREA',location=p)
        lamp=bpy.context.object
        lamp.name=['左主光','右补光','背光'][idx]
        lamp.data.energy=watts
        lamp.data.shape='DISK'
        lamp.data.size=size
        lamp.data.color=col
        aim_at(lamp)
        shot_item(lamp)
    bpy.ops.object.camera_add(location=(0,-7,1.88))
    sc.camera=bpy.context.object
    sc.camera.name='唐门 · 四人'
    aim_at(sc.camera)
    sc.camera.data.type='ORTHO'
    sc.camera.data.ortho_scale=3.85
    shot_item(sc.camera)
    m=bpy.data.meshes.new('Studio sweep')
    profile=[(-6,-.0001),(.68,-.0001)]+[(.68+sin(k*pi/24),1-cos(k*pi/24)-.0001) for k in range(1,13)]+[(1.68,6)]
    m.from_pydata([(x,y,z) for y,z in profile for x in (-8,8)],[],[(i,i+1,i+3,i+2) for i in range(0,2*len(profile)-2,2)])
    m.polygons.foreach_set('use_smooth',[True]*len(m.polygons))
    obj=bpy.data.objects.new('绢纸 · Backdrop',m)
    lights.objects.link(obj)
    mat=bpy.data.materials.new('纸 · Rice paper')
    if not mat.node_tree: mat.use_nodes=True
    bs=mat.node_tree.nodes.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=lin('D4C3AC')
    bs.inputs['Roughness'].default_value=1.
    m.materials.append(mat)
    lights.hide_viewport=True


if __name__ == '__main__':
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    mats=[]
    materials()
    g=None
    for who,(name,artist,role,ratio) in enumerate(NAMES):
        main,navy,gold,ivory,accent,jade,under,trim,hair,hair_hi=Palettes[who]
        groups=defaultdict(list)
        scale=.01*ratio


        assemble()
        rig=bind(name,groups,joints(),weighting)
        rig['姓名']=artist
        rig['门派']='唐门'
        rig['身份']=role
        model_dir=ROOT/'models'/'tangmen'
        model_dir.mkdir(exist_ok=True,parents=True)
        parts=[o for meshes in groups.values() for o in meshes]
        print(name, len(parts), 'parts', sum(len(o.data.loop_triangles) for o in parts),'triangles',flush=True)
        bpy.ops.export_scene.gltf(filepath=str(model_dir/(name+'.glb')),export_format='GLB',
                                  use_selection=True,export_skins=True,export_animations=False,
                                  export_vertex_color='MATERIAL',export_extras=True,export_materials='EXPORT')
        stage=bpy.data.collections.new(role+' · '+artist)
        bpy.context.scene.collection.children.link(stage)
        for obj in [rig]+parts:
            for coll in list(obj.users_collection): coll.objects.unlink(obj)
            stage.objects.link(obj)
        rig.location.x=(who-1.5)*.94
        rig.hide_render=False
        rig.data.show_names=False
        bpy.context.view_layer.update()
    studio()
    bpy.ops.object.select_all(action='DESELECT')
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            from mathutils import Euler
            space=area.spaces.active
            space.clip_start=.001
            space.overlay.show_overlays=False
            space.shading.type='SOLID'
            space.shading.color_type='VERTEX'
            space.shading.light='STUDIO'
            space.shading.show_cavity=True
            space.shading.cavity_type='WORLD'
            space.region_3d.view_rotation=Euler((1.469,0,0)).to_quaternion()
            space.region_3d.view_location=(0,0,.939)
            space.region_3d.view_distance=3.13
            space.region_3d.view_perspective='ORTHO'
    bpy.context.scene.unit_settings.system='METRIC'
    bpy.ops.wm.save_as_mainfile(filepath=str(HERE/'tangmen.blend'),compress=True)
