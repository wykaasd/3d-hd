extends Node3D

const SHALE=Color("52616a")
const STONE=Color("859297")
const BRASS=Color("c59759")
const EAVES=Color("354752")
const RED=Color("904631")
var surface=SurfaceTool.new()
var stone_shader=ShaderMaterial.new()
var traveller=MeshInstance3D.new()
var rider=preload("res://people/figure.gd").new()
var trail=MeshInstance3D.new()
var ribbon=ImmediateMesh.new()

func panel(first,second,third,last,paint):
	var normal=(second-first).cross(third-first).normalized()
	var sun=normal.dot(Vector3(-.83,.52,-.18))
	var tone=paint.lerp(Color("ffe3a0"),maxf(0.,sun)*.51).darkened(maxf(0.,-sun)*.34)
	surface.set_color(tone)
	for point in [first,second,third,first,third,last]: surface.add_vertex(point)

func block(center,width,height,depth,paint):
	var right=Vector3.RIGHT*width*.5
	var up=Vector3.UP*height*.5
	var front=center+Vector3.BACK*depth*.5
	var back=center-Vector3.BACK*depth*.5
	panel(front-right-up,front+right-up,front+right+up,front-right+up,paint)
	panel(back-right-up,front-right-up,front-right+up,back-right+up,paint)
	panel(front+right-up,back+right-up,back+right+up,front+right+up,paint)
	panel(front-right+up,front+right+up,back+right+up,back-right+up,paint)
	panel(front-right-up,back-right-up,back+right-up,front+right-up,paint)

func roof_point(across,depth):
	var corner=pow(absf(across),4.)
	return Vector3(across*(1.85+.75*depth),4.01+.42*pow(1.-depth,2.)+.31*corner*(.36+.64*depth),depth*.73)

func _ready():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in 38:
		var step=Vector3(0,-.08-index*.052,.12+index*.155)
		block(step,2.34,.14,.166,STONE if index%3 else SHALE)
		for side in [-1,1]:
			var offset=step+Vector3(side*1.21,.03,0)
			block(offset,.21,.24,.166,SHALE)
			if index%6==0:
				block(offset,.16,.92,.16,STONE)
				block(offset+Vector3.UP*.42,.23,.09,.23,BRASS)
				block(offset+Vector3.UP*.54,.12,.16,.12,EAVES)
	block(Vector3(0,-.22,0),3.95,.48,1.22,SHALE)
	for side in [-1,1]:
		var base=Vector3(side*1.36,0,0)
		block(base+Vector3.UP*1.97,.42,4.05,.54,SHALE)
		block(base+Vector3(0,1.85,.282),.29,2.4,.04,STONE)
		block(base+Vector3(0,1.85,.31),.19,2.29,.025,EAVES)
		for ring in [[.1,.8,.25,STONE],[.27,.73,.08,BRASS],[.42,.61,.23,SHALE],[.59,.54,.1,STONE],[.7,.5,.04,BRASS],[2.91,.49,.06,BRASS],[3.07,.63,.16,STONE],[3.44,.77,.1,BRASS],[3.73,.64,.2,RED],[3.91,.98,.14,SHALE]]:
			block(base+Vector3.UP*ring[0],ring[1],ring[2],ring[1]+.08,ring[3])
		for band in 7:
			var badge=base+Vector3(0,1.11+band*.27,.335)
			for edge in [-1,1]:
				var slope=Vector3(edge*.061,.075,0)
				var tip=Vector3.UP*.15
				panel(badge,badge+slope,badge+tip,badge+slope*.66+tip*.17,BRASS)
			block(badge+Vector3.UP*.208,.015,.102,.016,BRASS)
		for tier in 4:
			block(base+Vector3.UP*(3.55+tier*.11),.68+tier*.29,.07,.77+tier*.13,RED if tier%2 else SHALE)
		for tier in 18:
			var ratio=tier/17.
			var tip=Vector3(side*(1.8+.38*ratio),4.48+.39*ratio*ratio,0)
			block(tip,.118-.082*ratio,.088,.19-.14*ratio,EAVES)
			block(tip+Vector3.UP*.042,.056,.02,.21-.14*ratio,BRASS)
		for drop in 2:
			var anchor=Vector3(side*(2.44-.17*drop),4.06,.6)
			block(anchor,.016,.43,.02,BRASS)
			block(anchor-Vector3.UP*.21,.076,.09,.08,BRASS)
			block(anchor-Vector3.UP*.39,.033,.28,.036,RED)
	for beam in [[3.24,4.19,.19,SHALE],[3.35,4.28,.041,BRASS],[3.65,3.26,.36,RED],[3.91,4.79,.145,EAVES],[4.45,3.84,.1,EAVES],[4.51,3.98,.027,BRASS]]:
		block(Vector3.UP*beam[0],beam[1],beam[2],.37 if beam[0]<4. else .16,beam[3])
	for index in 23: block(Vector3((index-11)*.136,3.61,.205),.027,.43,.045,BRASS)
	block(Vector3(0,3.61,.35),1.1,.48,.11,BRASS)
	block(Vector3(0,3.61,.42),1.04,.41,.057,EAVES)
	for index in 80:
		var left=index/40.-1.
		var right=left+.025
		for row in 7:
			var near_depth=row/7.
			var far_depth=near_depth+1./7.
			panel(roof_point(left,near_depth),roof_point(left,far_depth),roof_point(right,far_depth),roof_point(right,near_depth),SHALE if index%3==0 else EAVES)
		var edge=roof_point(left,1.)
		var next=roof_point(right,1.)
		panel(edge,edge-Vector3.UP*.061,next-Vector3.UP*.061,next,BRASS)
		block(edge-Vector3.UP*.054,.056,.067,.04,SHALE)
	var arch=MeshInstance3D.new()
	arch.mesh=surface.commit()
	stone_shader.shader=preload("res://gate_stone.gdshader")
	arch.material_override=stone_shader
	add_child(arch)
	arch.rotation.y=-.18
	var plaque=Label3D.new()
	plaque.text="太　虚"
	var font=SystemFont.new()
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	plaque.font=font
	plaque.font_size=62
	plaque.pixel_size=.0043
	plaque.modulate=Color("ffe4a1")
	plaque.outline_size=0
	plaque.position=Vector3(0,3.61,.46)
	arch.add_child(plaque)
	build_rider()

func build_rider():
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Leave the luminous blade and wake in the original flight coordinates.
	panel(Vector3(-.04,.29,.03),Vector3(-.42,.26,.01),Vector3(-.27,.224,.01),Vector3(.01,.24,.03),RED)
	block(Vector3(-.046,-.006,0),.93,.023,.055,Color("d2faff"))
	block(Vector3(-.34,-.005,0),.023,.09,.06,BRASS)
	traveller.mesh=surface.commit()
	var cloak=StandardMaterial3D.new()
	cloak.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cloak.vertex_color_use_as_albedo=true
	cloak.cull_mode=BaseMaterial3D.CULL_DISABLED
	traveller.material_override=cloak
	add_child(traveller)
	traveller.add_child(rider)
	rider.setup("rider","御剑人",.42)
	rider.position=Vector3(-.05,.006,0.)
	rider.rotation.y=PI*.5
	trail.mesh=ribbon
	var light=StandardMaterial3D.new()
	light.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	light.vertex_color_use_as_albedo=true
	light.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	light.cull_mode=BaseMaterial3D.CULL_DISABLED
	trail.material_override=light
	add_child(trail)

func flight(progress):
	return Vector3(-5.7+9.1*progress,.3+progress*2.31+.25*sin(progress*TAU),5.65-progress*9.)

func animate(seconds,tint):
	stone_shader.set_shader_parameter("tint",tint)
	var progress=clampf((seconds-1.68)/4.1,0.,1.)
	traveller.position=flight(progress)
	traveller.rotation.y=.78
	traveller.rotation.z=.165+.121*cos(progress*TAU)
	traveller.scale=Vector3.ONE*(1.-smoothstep(.72,1.,progress))
	traveller.visible=progress>0. and progress<1.
	ribbon.clear_surfaces()
	if not traveller.visible:return
	rider.bend("chest",.17+.08*cos(seconds*3.))
	rider.bend("head",-.13)
	rider.bend("upper_arm.L",-.63,0.,.39)
	rider.bend("upper_arm.R",.54,0.,-.24)
	rider.bend("thigh.L",-.19)
	rider.bend("thigh.R",.19)
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for sample in 26:
		var fade=sample/25.
		var center=flight(progress-.25*fade)
		ribbon.surface_set_color(Color(.8,1.,1.,(1.-fade)*.95*(1.-smoothstep(.72,1.,progress))))
		ribbon.surface_add_vertex(center+Vector3.UP*.016)
		ribbon.surface_add_vertex(center-Vector3.UP*.016)
	ribbon.surface_end()
