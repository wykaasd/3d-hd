extends RefCounted

# Batch a static layer into a single, flat-shaded vertex colour mesh.
var verts=PackedVector3Array()
var normals=PackedVector3Array()
var colors=PackedColorArray()
var rng=RandomNumberGenerator.new()
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK

func span(a,b):
	return rng.randf_range(a,b)
func choose(a):
	return a[rng.randi_range(0,a.size()-1)]
func tone(c,k):
	return Color(c.r*k,c.g*k,c.b*k)

func tri(a,b,c,tint,out=Y):
	var n=(c-a).cross(b-a).normalized()
	if n.dot(out)<0:
		n=-n
		verts.push_back(a);verts.push_back(c);verts.push_back(b)
	else:
		verts.push_back(a);verts.push_back(b);verts.push_back(c)
	for i in 3:
		normals.push_back(n)
		colors.push_back(tint)

func quad(a,b,c,d,tint,out=Y):
	tri(a,b,c,tint,out)
	tri(a,c,d,tint,out)

func beam(a,b,width,depth,tint):
	if a.distance_squared_to(b)<.00001:return
	var v=(b-a).normalized()
	var dir=Y if abs(v.y)<.999 else Z
	var r=v.cross(dir).normalized()*width*.5
	var u=v.cross(r).normalized()*depth*.5
	for s in [-1,1]:
		quad(a+s*u-r,b+s*u-r,b+s*u+r,a+s*u+r,tint,s*u)
		quad(a+s*r-u,b+s*r-u,b+s*r+u,a+s*r+u,tint,s*r)
	quad(a-r-u,a+r-u,a+r+u,a-r+u,tint,-v)
	quad(b-r-u,b+r-u,b+r+u,b-r+u,tint,v)

func box(p,size,tint):
	beam(p-X*size.x*.5,p+X*size.x*.5,size.z,size.y,tint)

func rod(a,b,ra,rb,tint,steps=7):
	var v=(b-a).normalized()
	var u=v.cross(Y if abs(v.y)<.99 else Z).normalized()
	var w=v.cross(u)
	var last=u
	for i in range(1,steps+1):
		var f=i*TAU/steps
		var axis=u*cos(f)+w*sin(f)
		var side=axis+last
		var col=tone(tint,1.0 if i%2==0 else .96)
		if rb>.0001:
			quad(a+last*ra,b+last*rb,b+axis*rb,a+axis*ra,col,side)
			tri(b,b+last*rb,b+axis*rb,tint,v)
		else:
			tri(a+last*ra,b,a+axis*ra,col,side)
		if ra>0:tri(a,a+axis*ra,a+last*ra,tint,-v)
		last=axis

func lump(p,s,tint,steps=7,rough=.11):
	var top=p+Y*s.y
	var bottom=p-Y*s.y
	var prev=[]
	var first=[]
	var start=span(-PI,PI)
	for i in steps+1:
		var f=start+TAU*i/steps
		var r=1+span(-rough,rough)
		var edge=Vector3(cos(f),span(-rough,rough),sin(f))
		var edge2=Vector3(cos(f+.27),span(-rough,rough),sin(f+.27))
		var row=[p+s*(edge*.81*r-Y*.48),p+s*(edge2*r+Y*.21),p+s*(edge*.69*r+Y*.75)]
		if i==0:first=row
		elif i==steps:row=first
		if i>0:
			tri(bottom,prev[0],row[0],tone(tint,.79),edge-Y)
			quad(prev[0],prev[1],row[1],row[0],tone(tint,span(.84,.99)),edge)
			quad(prev[1],prev[2],row[2],row[1],tone(tint,span(.96,1.06)),edge+Y*.6)
			tri(top,row[2],prev[2],tone(tint,span(1,1.09)),Y)
		prev=row

func bake(host,shadow=true,mat=null):
	var mesh=ArrayMesh.new()
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=verts
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var obj=MeshInstance3D.new()
	if mat==null:
		mat=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.roughness=1.
		mat.specular_mode=BaseMaterial3D.SPECULAR_DISABLED
		mat.albedo_color=Color(.9,.9,.9)
	obj.mesh=mesh
	obj.material_override=mat
	if not shadow:obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	host.add_child(obj)
	return obj
