extends RefCounted
## A sloping upstream bed, a curved lip and then free fall at the same exit
## velocity. The sheet's second coordinate measures flight time in seconds.
const EDGE=15.73
const G=9.81
const FALL=preload("res://luoxia/fall.gdshader")
const SPRAY=preload("res://yunxiu/droplets.gdshader")
var spray:=ShaderMaterial.new()
var drops:MultiMeshInstance3D
var body:MeshInstance3D
var _offset:=0

func build(ridge,water:ShaderMaterial)->void:
	water.shader=FALL
	water.set_shader_parameter("flat_pass",OS.get_environment("QX_MATERIALS")=="flat")
	water.set_shader_parameter("clay",OS.get_environment("QX_MATERIALS")=="clay")
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Several fingers leave the brow separately, with air and exposed
	# wet stone visible between their edges.
	stream(st,Vector3(133.811,27.632,-139.245),3.31,1.553,.101,0.,1.74)
	stream(st,Vector3(135.944,27.648,-139.209),.918,1.516,.46,.23,2.02)
	stream(st,Vector3(131.823,27.618,-139.463),.675,1.818,-.27,.31,1.67)
	stream(st,Vector3(133.234,27.646,-139.172),.842,1.78,-.136,.82,2.016)
	stream(st,Vector3(134.775,27.661,-139.353),.392,2.135,.218,.68,1.916)
	stream(st,Vector3(130.32,23.178,-137.715),1.395,1.54,.143,.127,1.066)
	stream(st,Vector3(129.469,23.131,-137.876),.407,1.41,-.041,.494,.788)
	# Thin aerated side jets. Phase differs from the thick interior.
	for row in [[132.144,1.868,-.271],[132.743,1.926,-.076],[133.675,2.069,.057],
			[134.011,1.856,.211],[135.613,1.921,.04],[136.248,1.828,.234]]:
		stream(st,Vector3(row[0],27.664,-139.276),.119,row[1],row[2],.92,1.31)
	st.generate_normals()
	body=ridge.instance("Waterfall",st.commit(),water)
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.extra_cull_margin=.68
	body.layers=2
	spray.shader=SPRAY
	var quad:=QuadMesh.new()
	quad.size=Vector2.ONE
	var batch:=MultiMesh.new()
	batch.mesh=quad
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.instance_count=287
	var rng:=RandomNumberGenerator.new()
	rng.seed=67431
	for i in batch.instance_count:
		var x:=rng.randf_range(131.489,136.704) if i<232 else rng.randf_range(129.172,131.193)
		var p:=Vector3(x,15.808,rng.randf_range(-137.311,-136.342))
		batch.set_instance_transform(i,Transform3D(Basis(),p))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	drops=MultiMeshInstance3D.new()
	drops.name="FoamSpray"
	drops.multimesh=batch
	drops.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	drops.material_override=spray
	drops.extra_cull_margin=3.
	drops.layers=2
	ridge.add_child(drops)

func stream(st:SurfaceTool,start:Vector3,width:float,speed:float,drift:float,air:float,bed:float)->void:
	var nx:=maxi(3,ceili(width*8.))
	var ny:=42
	var duration:=sqrt(2.*(start.y-EDGE)/G)
	var base:=0
	# Independent indexed strips in one draw. The back edge is embedded
	# slightly in the rock. Extend the stream below water to close the seam.
	for j in range(-7,ny+1):
		var t:=float(j)/ny
		var secs:=t*duration
		var forward:=speed*secs if j>=0 else bed*float(j)/7.
		var y:=start.y-.5*G*pow(maxf(0.,secs),2.)+minf(0.,float(j))*.006
		for i in range(nx+1):
			var u:=float(i)/nx
			var d:=u-.5
			var phase:float=cos(u*2.18*width+.428*start.x)
			var rib:float=sin(u*7.95*width+start.x)*.5+.32*sin(u*13.21*width)
			var expansion:=1.+maxf(0.,t*t)*.212+.037*phase
			var x:=start.x+width*d*expansion+drift*maxf(secs,0.)
			var z:=start.z+forward+.134*phase+.098*minf(width,1.)*rib-.106*d*d
			var h:=y+.016*phase+.035*rib
			st.set_uv(Vector2(u,secs))
			st.set_uv2(Vector2(d*width+start.x,duration))
			st.set_color(Color(air,clampf(width*.39,0.,1.),.5+.41*rib,1.))
			st.add_vertex(Vector3(x,h,z))
			if i>0 and j> -7:
				for k in [base-nx-2,base-nx-1,base,base-nx-2,base,base-1]:
					st.add_index(_offset+k)
			base+=1
	# SurfaceTool.add_index addresses the whole surface, not a single strip.
	_offset+=base

func step(at:Vector3,night:float,wide:bool)->void:
	drops.visible=not wide and at.distance_squared_to(Vector3(134,18,-136))<1048.
	if drops.visible:spray.set_shader_parameter("night",night)
