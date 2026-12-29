"""A metre-based joinery kit for the Qingxi scenery. Points are in engine XYZ.
Use through Blender. Each part is real editable polygon geometry with physical UVs.
"""
import bpy
from math import sin,cos,pi,tau,sqrt,atan2,exp,floor,ceil,radians
from mathutils import Vector
from random import Random
from pathlib import Path
from collections import defaultdict
import json, sys, os

Here=Path(__file__).resolve().parent
Root=Here.parents[1]
Art=Root/'yunxiu/swatch'
Build=Path(os.environ.get('LOCALAPPDATA_QX',str(Here/'build')))
X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1));O=Vector((0,0,0))
def P(x,y,z):return Vector((x,y,z))
def axis(v):return (v.x,-v.z,v.y)
def project(a,b,n):return a.lerp(b,n)
def srgb(f):
    return f/12.92 if f<.04045 else ((f+.055)/1.055)**2.4
def rgba(h):
    if isinstance(h,(tuple,list)):return tuple(h[:3])+(1.,)
    if type(h) in (int,float):return (h,h,h,1)
    h=h.lstrip('#')
    return tuple(srgb(int(h[i:i+2],16)/255.) for i in (0,2,4))+(1.,)
def vary(h,q):return tuple(min(1.,v*q)for v in rgba(h)[:3])+(1.,)
def basis(a):
    return P(cos(a),0,sin(a)),Y,P(-sin(a),0,cos(a))
def ring(t):return X*cos(t)+Z*sin(t)
def slope(x):return .57*(1.-((x-3.5)/3.25)**2)
def safe(v,default):
    return v.normalized() if v.length_squared>1e-11 else default
def between(v,a,b):return min(1.,max(0.,(v-a)/(b-a)))

# Albedo names, UV repeat in metres. Swatches are neutral-valued so timber,
# plaster and slate can be modulated by the specified face colours.
SPAN=dict(Teak=2.8,Lacquer=2.35,Chalk=3.8,Ashlar=3.2,Shale=2.3,Fieldstone=2.5,
          Tile=1.6,Reed=1.8,Woven=1.85,Bronze=1.5,Paper=1.72,Silk=1.8,
          SilkLamp=1.55,Porcelain=1.65,Slab=2.9,Earth=4.,Grass=3.75,
          Cut=1.4,Window=1.2,Lozenge=1.55,Moss=1.8,Slate=2.65,Needles=2.6)
CLAY=False
MATS={}
TEX={}
PARTS=[]
def reset(gray=False):
    global CLAY
    CLAY=gray;MATS.clear();TEX.clear();PARTS.clear()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.preferences.filepaths.save_version=0
    bpy.context.scene.unit_settings.system='METRIC'
    bpy.context.scene.unit_settings.length_unit='METERS'
    bpy.context.scene.unit_settings.scale_length=1
    bpy.context.scene.render.engine='BLENDER_EEVEE'
    bpy.context.scene.view_settings.view_transform='Standard'

def material(k):
    key='Clay' if CLAY else k
    if key in MATS:return MATS[key]
    m=bpy.data.materials.new('Yx_'+key)
    m.use_nodes=True
    m.use_backface_culling=False
    p=m.node_tree.nodes.get('Principled BSDF')
    p.inputs['Roughness'].default_value=.93
    p.inputs['Specular IOR Level'].default_value=.18
    if CLAY:
        p.inputs['Base Color'].default_value=(.59,.61,.64,1)
        m.diffuse_color=(.59,.61,.64,1)
    else:
        tex=m.node_tree.nodes.new('ShaderNodeTexImage')
        tex.interpolation='Closest'
        tex.extension='REPEAT'
        tex.image=bpy.data.images.load(str(Art/(key+'.png')),check_existing=True)
        tex.image.pack()
        tex.location=(-570,370)
        # glTF's raw texture is multiplied by COLOR_0. Use a real colour
        # attribute node so Blender's material preview matches the export.
        tint=m.node_tree.nodes.new('ShaderNodeVertexColor')
        tint.layer_name='Tint';tint.location=(-570,10)
        times=m.node_tree.nodes.new('ShaderNodeMixRGB')
        times.blend_type='MULTIPLY';times.inputs[0].default_value=1.
        times.location=(-240,270)
        link=m.node_tree.links.new
        link(tex.outputs['Color'],times.inputs[1])
        link(tint.outputs['Color'],times.inputs[2])
        link(times.outputs[0],p.inputs['Base Color'])
        if k=='Needles':
            mask=m.node_tree.nodes.new('ShaderNodeMath')
            mask.operation='GREATER_THAN';mask.inputs[1].default_value=.41
            mask.location=(-230,-50)
            link(tex.outputs['Alpha'],mask.inputs[0]);link(mask.outputs[0],p.inputs['Alpha'])
        if k in ('SilkLamp','Window'):
            link(times.outputs[0],p.inputs['Emission Color'])
            p.inputs['Emission Strength'].default_value=.63 if k=='Window' else 1.7
        m['metres']=SPAN[k]; m['treatment']=k
    MATS[key]=m
    return m

class Part:
    """Local geometry, rotated around world up. Pivot separately suits animated rotors."""
    def __init__(self,name,origin=O,turn=0,pivot=None,folder='Village',scale=1.):
        self.name=name
        self.o=origin.copy();self.pivot=(pivot if pivot is not None else origin).copy()
        self.basis=basis(turn);self.scale=scale;self.folder=folder
        self.xyz=[];self.faces=[];self.fmat=[];self.uv=[];self.tints=[]
        self.rng=Random('qx-'+name)
        PARTS.append(self)
    def point(self,q):
        a,b,c=self.basis
        return self.o+(a*q.x+b*q.y+c*q.z)*self.scale
    def face(self,vs,mat,tint,normal=None,along=None,uv=None,shift=(0,0)):
        vs=list(vs)
        n=(vs[1]-vs[0]).cross(vs[2]-vs[0])
        if n.length_squared<1e-15:return
        if normal is not None and n.dot(normal)<0:
            vs.reverse();n.negate()
            if uv:uv=list(reversed(uv))
        if not uv:
            n.normalize()
            if along is None:
                along=Y.cross(n) if abs(n.y)<.72 else X
            tangent=safe(along-n*n.dot(along),safe(vs[1]-vs[0],X))
            second=n.cross(tangent)
            s=self.scale/SPAN[mat]
            uv=[(q.dot(tangent)*s+shift[0],q.dot(second)*s+shift[1])for q in vs]
        first=len(self.xyz)
        self.xyz.extend(axis(self.point(q)-self.pivot)for q in vs)
        self.faces.append(tuple(range(first,first+len(vs))))
        self.fmat.append(mat)
        self.uv.extend(uv)
        self.tints.extend([rgba(tint)]*len(vs))
    def plank(self,center,dims,mat='Teak',tint='ffffff',axes=(X,Y,Z),grain=None,fade=0.):
        a,b,c=[k*(size*.5) for k,size in zip(axes,dims)]
        if grain is None:grain=axes[max(range(3),key=lambda i:dims[i])]
        shift=(self.rng.random(),self.rng.random()) if mat in ('Lacquer','Teak','Shale','Reed','Fieldstone','Bronze','Slab','Chalk') else (0.,0.)
        for t,u,v in ((a,b,c),(b,c,a),(c,a,b)):
            for sign in (-1,1):
                m=center+t*sign
                co=vary(tint,1.-fade*(.5-.5*safe(t,Y).y*sign)) if fade else tint
                self.face((m-u-v,m+u-v,m+u+v,m-u+v),mat,co,t*sign,grain,shift=shift)
    def beam(self,a,b,w,d=None,mat='Teak',tint='82503b',up=Y):
        if (a-b).length_squared<1e-9:return
        axis=(b-a).normalized()
        if abs(axis.dot(up))>.995:up=Z if abs(axis.z)<.99 else X
        side=axis.cross(up).normalized();v=side.cross(axis)
        self.plank((a+b)*.5,((a-b).length,w,d or w),mat,tint,(axis,v,side),axis,.1)
    def rod(self,a,b,r,mat='Teak',tint='84583a',n=8,end=None,cap=True,turn=0.):
        v=b-a
        if v.length_squared<1e-10:return
        w=v.normalized()
        u=(Z if abs(w.y)>.95 else Y).cross(w).normalized();z=w.cross(u)
        rim=[u*cos(turn+i*tau/n)+z*sin(turn+i*tau/n) for i in range(n)]
        r2=r if end is None else max(.0006,end)
        ra=[a+i*r for i in rim];rb=[b+i*r2 for i in rim]
        for i in range(n):
            j=(i+1)%n
            self.face([ra[i],ra[j],rb[j],rb[i]],mat,tint,rim[i]+rim[j],w)
        if cap:
            self.face(ra,mat,tint,-w,u)
            self.face(rb,mat,tint,w,u)
    def lathe(self,base,sections,mat,tint,n=10):
        for i,((h,r),(y,t)) in enumerate(zip(sections,sections[1:])):
            col=tint[i%len(tint)] if isinstance(tint,list) else tint
            self.rod(base+Y*h,base+Y*y,r,mat,col,n,t,cap=i in (0,len(sections)-2))
    def poly(self,ring,bottom,top,mat,tint):
        lo=[p+Y*bottom for p in ring];hi=[p+Y*top for p in ring]
        self.face(hi,mat,tint,Y);self.face(lo,mat,tint,-Y)
        center=sum(ring,O.copy())/len(ring)
        for i,j in enumerate(ring):
            self.face([lo[i-1],lo[i],hi[i],hi[i-1]],mat,vary(tint,.8),j+ring[i-1]-2*center)
    def stone(self,p,w,h,d,mat='Slab',tint='9a9180',rough=.15,a=0.):
        u,_,v=basis(a)
        corners=((-1,-.77),(-.78,-1),(.86,-1),(1,-.72),(1,.83),(.83,1),(-.77,1),(-1,.7))
        vs=[p+u*.5*w*x*(1.-self.rng.random()*rough)+v*.5*d*z*(1.-self.rng.random()*rough)for x,z in corners]
        self.poly(vs,-h*.5,h*.5,mat,tint)
    def commit(self):
        from array import array
        if not self.xyz:return None
        me=bpy.data.meshes.new(self.name)
        me.from_pydata(self.xyz,[],self.faces)
        keys=list(dict.fromkeys(self.fmat))
        if CLAY:me.materials.append(material(keys[0]))
        else:
            for k in keys:me.materials.append(material(k))
            lookup={k:i for i,k in enumerate(keys)}
            me.polygons.foreach_set('material_index',array('i',(lookup[k]for k in self.fmat)))
            colors=me.color_attributes.new('Tint','FLOAT_COLOR','CORNER')
            colors.data.foreach_set("color",array("f",(v for c in self.tints for v in c)))
            me.color_attributes.active_color_index=0
        uv=me.uv_layers.new(name='SurfaceUV')
        uv.data.foreach_set('uv',array('f',(v for pair in self.uv for v in pair)))
        me.update()
        # Weld only vertices in the same object. UV islands and corner colours
        # stay separate across joins, so editing a rafter does not open cracks.
        import bmesh
        bm=bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.remove_doubles(bm,verts=list(bm.verts),dist=.000015)
        bm.to_mesh(me);bm.free();me.update()
        ob=bpy.data.objects.new(self.name,me)
        folder=bpy.data.collections.get(self.folder)
        if not folder:
            folder=bpy.data.collections.new(self.folder)
            bpy.context.scene.collection.children.link(folder)
        folder.objects.link(ob)
        ob.location=axis(self.pivot)
        ob.rotation_euler.z=getattr(self,'pivot_angle',0.)
        ob['source']='Qingxi / Yunxiu'
        ob['model_units']='metre'
        ob.select_set(True)
        return ob

def publish(zone,lookat=P(-3,1,0),radius=20.65,pitch=.522,turn=.17):
    from mathutils import Vector
    gray=Build/'中性模型'
    gray.mkdir(exist_ok=True,parents=True)
    native=gray if CLAY else Here
    dest=gray if CLAY else Root/'models'
    objects=[o for o in (p.commit()for p in PARTS)if o]
    bpy.context.view_layer.objects.active=objects[0]
    scene=bpy.context.scene
    camera_data=bpy.data.cameras.new('Game35')
    camera=bpy.data.objects.new('Camera_Frame',camera_data)
    scene.collection.objects.link(camera); scene.camera=camera
    scene.render.resolution_x=1280;scene.render.resolution_y=720
    camera_data.sensor_fit='VERTICAL';camera_data.sensor_height=24
    camera_data.lens=24/(2*math.tan(radians(35)*.5))
    eye=lookat+radius*(Y*sin(pitch)+(X*sin(turn)+Z*cos(turn))*cos(pitch))
    camera.location=axis(eye)
    camera.rotation_euler=(Vector(axis(lookat))-camera.location).to_track_quat('-Z','Y').to_euler()
    sun_data=bpy.data.lights.new('Sun','SUN');sun_data.energy=2.1
    sun=bpy.data.objects.new('Key',sun_data)
    scene.collection.objects.link(sun);sun.location=axis(eye+X*3)
    sun.rotation_euler=(.67,-.43,-.57)
    scene.world=bpy.data.worlds.new('Mist')
    scene.world.color=(.31,.36,.42)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                space=area.spaces.active
                space.shading.type='SOLID'
                space.shading.color_type='MATERIAL' if CLAY else 'VERTEX'
                space.shading.show_cavity=True
                space.shading.cavity_type='BOTH'
                space.region_3d.view_distance=radius*.81
                space.region_3d.view_location=axis(lookat)
                space.region_3d.view_rotation=camera.rotation_euler.to_quaternion()
    bpy.ops.wm.save_as_mainfile(filepath=str(native/(zone+'.blend')),compress=True)
    bpy.ops.export_scene.gltf(filepath=str(dest/(zone+'.glb')),export_format='GLB',
        use_selection=True,export_texcoords=True,export_normals=True,
        export_vertex_color='NONE' if CLAY else 'ACTIVE', export_all_vertex_colors=not CLAY,
        export_image_format='AUTO',export_materials='EXPORT',export_animations=False,
        export_cameras=False,export_lights=False,export_yup=True)
    print('YUNXIU',zone,'clay' if CLAY else 'textured',len(objects),'parts',len(MATS),'materials',
          sum(len(o.data.polygons)for o in objects),'faces')
import math
