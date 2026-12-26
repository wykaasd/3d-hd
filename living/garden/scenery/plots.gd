extends Node3D
const Brush=preload("res://living/garden/scenery/brush.gd")
const Plant=preload("res://living/garden/scenery/crops.gd")
const SOIL=preload("res://living/garden/scenery/soil.gdshader")
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const N=22
var garden
var land
var dirt=[]
var veggies=[]
var cursor
var states=[]
var clods=FastNoiseLite.new()
var half_step:float

# Both sides of each plot sample identical vertices at the seam. Interior
# programmatic relief can therefore change without opening a crack.
func point(origin:Vector3,x:float,z:float,dug:bool)->Vector3:
	var p=origin+Vector3(x,0,z)
	var dx=half_step-absf(x)
	var dz=half_step-absf(z)
	var warp=clods.get_noise_2d(p.x,p.z)
	var wobble=clods.get_noise_2d(p.z+70,p.x)
	var swell=clods.get_noise_2d(p.x*.36,p.z*.36)
	var pit=clods.get_noise_2d(p.x*2.4,p.z*2.4)
	var end=land.STEP*3.-absf(p.x-land.GARDEN.x)
	var bank=land.STEP*1.5-absf(p.z-land.GARDEN.z)
	var slant=smoothstep(.0,.128,dx)*smoothstep(.0,.195,dz)
	var mound=.062+.083*smoothstep(.0,.27,dz)+.021*smoothstep(.0,.163,dx)
	var wave=z*24.2+1.2*warp+.62
	var relief=.016*sin(wave)+.009*sin(p.x*6.2+wave*.6) if dug else -.027
	var lift=mound+slant*relief+.025*swell+.013*wobble+.017*pit
	var lip=1.-smoothstep(0.,.24,minf(end,bank))
	var rx=signf(p.x-land.GARDEN.x)*(1.-smoothstep(0.,.124,end))*(.095+.091*warp)
	var rz=signf(p.z-land.GARDEN.z)*(1.-smoothstep(0.,.124,bank))*(.123+.101*wobble)
	return Vector3(x+.046*warp+rx,lerpf(lift,-.033,lip),z+.053*wobble+rz)

func mound(index,loose):
	var node=Node3D.new()
	add_child(node)
	node.position=land.plot(index)
	var b=Brush.new()
	var last=[]
	for iz in N+1:
		var line=[]
		for ix in N+1:
			var x=half_step*(2.*ix/N-1.)
			var z=half_step*(2.*iz/N-1.)
			var p=point(node.position,x,z,loose)
			if ix>0 and iz>0:
				b.quad(last[ix-1],last[ix],p,line[ix-1],Color.WHITE)
			line.append(p)
		last=line
	var mat=ShaderMaterial.new()
	mat.shader=SOIL
	mat.set_shader_parameter("dug",1. if loose else 0.)
	b.bake(node,false,mat)
	_details(node,index,loose)
	return node

func _details(node,index,loose):
	var b=Brush.new()
	b.rng.seed=index*61+5
	for k in (36 if loose else 16):
		var q=point(node.position,b.span(-.723,.723),b.span(-.71,.71),loose)
		var radius=b.span(.015,.059)
		var c=b.choose([Color("68462c"),Color("ad7a47"),Color("805532"),Color("6d432a"),Color("805c3d")])
		if k%6==1:
			var a=b.span(-.74,.54)
			var v=X.rotated(Y,a)*b.span(.05,.112)
			b.tri(q-v+Y*.003,q+v,q+Z*.014+Y*.013,Color("bc9058"))
		else:
			b.lump(q-Y*.006,Vector3(radius,radius*.62,radius*.77),c,5,.26)
	if not loose:
		for k in 13:
			var p=point(node.position,b.span(-.614,.614),b.span(-.572,.576),false)
			var size=b.span(.109,.321)
			for j in 8:
				var ray=X.rotated(Y,j*2.38+k)
				var tangent=ray.cross(Y)*b.span(.009,.031)
				var root=p+ray*.03-Y*.029
				var tip=root+(Y*b.span(.48,1.28)+ray*b.span(.36,.93))*size
				var middle=root.lerp(tip,.55)+Y*size*.16
				var col=b.choose([Color("686822"),Color("777e2d"),Color("a69037"),Color("738036"),Color("b4a35a")])
				b.quad(root+tangent*.5,root-tangent*.5,middle-tangent,middle+tangent,col.darkened(.28),Z)
				b.tri(middle+tangent,middle-tangent,tip,col,Z)
	var garnish=b.bake(node,false)
	garnish.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED

func _edges():
	var b=Brush.new()
	b.rng.seed=1977
	for side in [-1,1]:
		for axis in [X,Z]:
			var w=3.*land.STEP if axis==Z else 1.5*land.STEP
			var d=3.*land.STEP if axis==X else 1.5*land.STEP
			var along=axis.cross(Y)
			for j in int(w*43):
				var p=land.GARDEN+axis*side*(d+b.span(.018,.224))+along*b.span(-w,w)
				var radius=b.span(.019,.101)
				var c=b.choose([Color("865833"),Color("b79166"),Color("ad8661"),Color("8a6c48"),Color("ceab71")])
				b.lump(p,Vector3(radius,.5*radius,radius*.62),c,5,.24)
				if j%9==0:
					for k in 6:
						var root=p+X.rotated(Y,k*1.047)*.058
						var tip=root+Vector3(b.span(-.126,.126),b.span(.062,.18),b.span(-.057,.091))
						b.tri(root-X*.016,root+X*.016,tip,b.choose([Color("969335"),Color("777335"),Color("c69948")]),Z)
	b.bake(self,false)

func build(l,f):
	land=l
	garden=f
	half_step=land.STEP*.5
	clods.seed=501
	clods.frequency=2.13
	for i in f.COUNT:
		var plant=Plant.new()
		add_child(plant)
		plant.position=land.plot(i)+Y*.163
		veggies.append(plant)
		dirt.append(null)
		states.append(-1)
		refresh(i)
	_edges()
	var b=Brush.new()
	for side in [-1,1]:
		for sign_x in [-1,1]:
			var p=Vector3(.735*sign_x,.222,.735*side)
			b.beam(p,p-X*sign_x*.405,.038,.014,Color.WHITE)
			b.beam(p,p-Z*side*.405,.038,.014,Color.WHITE)
			b.rod(p-Y*.015,p+Y*.015,.051,.048,Color.WHITE,4)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color=Color("ffe8a6")
	cursor=b.bake(self,false,m)
	cursor.visible=false

func refresh(i):
	var b=garden.beds[i]
	if states[i]!=int(b.loose):
		if dirt[i]!=null:dirt[i].queue_free()
		dirt[i]=mound(i,b.loose)
		states[i]=int(b.loose)
	var material=dirt[i].get_child(0).material_override
	material.set_shader_parameter("damp",1. if b.wet else 0.)
	material.set_shader_parameter("planted",.4+.2*garden.stage(i) if b.crop>=0 else 0.)
	dirt[i].get_child(1).material_override.albedo_color=Color("948d87") if b.wet else Color("ece8df")
	veggies[i].visible=b.crop>=0
	if b.crop>=0:veggies[i].setup(b.crop,garden.stage(i),i)

func focus_cell(i,t):
	cursor.visible=i>=0
	if i>=0:cursor.position=land.plot(i)+Y*(.017+.009*sin(t*4.0))
