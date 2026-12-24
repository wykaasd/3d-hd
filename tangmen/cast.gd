extends Node3D

# The four figures face the south entrance. The path along x=164 stays open.
const CAST := {
	"tang": {
		"model": preload("res://models/tangmen/tang_mingwei.glb"),
		"title": "宗主·唐明伟", "point": Vector2(162.75,-157.25), "yaw": .12, "height": 1.86
	},
	"tan": {
		"model": preload("res://models/tangmen/tan_xianggui.glb"),
		"title": "大师兄·谭祥贵", "point": Vector2(160.75,-155.75), "yaw": .48, "height": 1.74
	},
	"gu": {
		"model": preload("res://models/tangmen/gu_jiacheng.glb"),
		"title": "二师兄·顾嘉诚", "point": Vector2(165.75,-156.75), "yaw": -.27, "height": 1.8
	},
	"bo": {
		"model": preload("res://models/tangmen/tan_bozhi.glb"),
		"title": "三师妹·谭博之", "point": Vector2(168.25,-154.75), "yaw": -.56, "height": 1.7
	}
}
const JOINTS := ["chest","head","upper_arm.L","upper_arm.R","forearm.L","forearm.R"]

var members := {}
var materials := {}
var shadow := StandardMaterial3D.new()
var font := SystemFont.new()

func build(ridge):
	font.font_names=PackedStringArray(["Microsoft YaHei","Noto Sans CJK SC","KaiTi"])
	var ink:=GradientTexture2D.new()
	ink.fill=GradientTexture2D.FILL_RADIAL
	ink.fill_from=Vector2(.5,.5)
	ink.fill_to=Vector2(1,.5)
	ink.width=48
	ink.height=48
	ink.gradient=Gradient.new()
	ink.gradient.colors=PackedColorArray([Color(.07,.025,.02,.52),Color(.07,.025,.02,0.)])
	shadow.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_texture=ink
	for id in CAST:
		var point:Vector2=CAST[id].point
		ridge.terrain.reserve(point,.40,true)
		_make(id,Vector3(point.x,ridge.surface(point)+.017,point.y))

func _pigments(figure:Node3D):
	# Override instances only, leaving the imported mesh materials intact.
	for node in figure.find_children("*","MeshInstance3D",true,false):
		for i in node.mesh.get_surface_count():
			var mat:=node.mesh.surface_get_material(i) as StandardMaterial3D
			if not mat or not mat.vertex_color_use_as_albedo: continue
			if not materials.has(mat):
				var pigment:=ShaderMaterial.new()
				pigment.shader=preload("res://tangmen/pigment.gdshader")
				pigment.set_shader_parameter("rough",mat.roughness)
				pigment.set_shader_parameter("metal",mat.metallic)
				materials[mat]=pigment
			node.set_surface_override_material(i,materials[mat])

func _make(id:String,at:Vector3):
	var entry:Dictionary=CAST[id]
	var actor:=Node3D.new()
	actor.name=id
	actor.position=at
	actor.rotation.y=entry.yaw
	add_child(actor)
	var figure:Node3D=entry.model.instantiate()
	actor.add_child(figure)
	if id=="bo": figure.scale*=1.04
	_pigments(figure)
	# Express chest, head and arm motion in character space despite glTF joint roll.
	var rig:Skeleton3D=figure.find_children("*","Skeleton3D",true,false)[0]
	var joints:={}
	for bone in JOINTS:
		var i:=rig.find_bone(bone)
		var global_rest:=rig.get_bone_global_rest(i).basis.get_rotation_quaternion()
		var local_rest:=rig.get_bone_rest(i).basis.get_rotation_quaternion()
		joints[bone]=[i,local_rest*global_rest.inverse(),global_rest]
	var title:=Label3D.new()
	title.name="Name"
	title.text=entry.title
	title.position.y=entry.height+.259
	title.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	title.font=font
	title.font_size=40
	title.pixel_size=.007
	title.outline_size=9
	title.outline_modulate=Color("331f19")
	title.modulate=Color("fff0c6")
	title.shaded=false
	title.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	title.layers=2
	title.visible=false
	actor.add_child(title)
	var shade:=MeshInstance3D.new()
	shade.name="Shadow"
	var plane:=PlaneMesh.new()
	plane.size=Vector2(1.15,.71)
	shade.mesh=plane
	shade.position.y=.022
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.material_override=shadow
	actor.add_child(shade)
	members[id]={"root":actor,"rig":rig,"bones":joints,"label":title,
		"phase":fposmod(id.hash()*.01,TAU),"time":0.0}
	_idle(members[id])

func tick(eye:Vector3, feet:Vector3, wide:bool, delta:float, clean:bool):
	for id in members:
		var actor:Dictionary=members[id]
		var label:Label3D=actor.label
		var nearby:bool=not wide and feet.distance_squared_to(actor.root.position)<18.*18.
		label.visible=nearby and not clean and eye.distance_squared_to(label.global_position)<31.*31.
		if label.visible:
			label.pixel_size=clampf(eye.distance_to(label.global_position)*.00037,.0033,.0081)
		if nearby:
			actor.time+=delta
			_idle(actor)

func _bend(actor:Dictionary,bone:String,pitch:float,yaw:=0.,roll:=0.):
	var b:Array=actor.bones[bone]
	var local:=Quaternion.from_euler(Vector3(pitch,yaw,roll))
	actor.rig.set_bone_pose_rotation(b[0],b[1]*local*b[2])

func _idle(actor:Dictionary):
	var breath:=sin(actor.time*2.36+actor.phase)
	_bend(actor,"chest",.017*breath,0.,.01*breath)
	_bend(actor,"head",.011*breath,.035*sin(actor.time*1.2+actor.phase),-.0026*breath)
	_bend(actor,"upper_arm.L",0.,0.,-.042)
	_bend(actor,"upper_arm.R",0.,0.,.042)
	_bend(actor,"forearm.L",-.093+.02*breath)
	_bend(actor,"forearm.R",-.093+.02*breath)
