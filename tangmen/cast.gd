extends Node3D

# The four figures face the south entrance. The path along x=164 stays open.
const CAST := {
	"tang": {
		"title": "宗主·唐明伟", "point": Vector2(162.75,-157.25), "yaw": .12, "height": 1.86
	},
	"tan": {
		"title": "大师兄·谭祥贵", "point": Vector2(160.75,-155.75), "yaw": .48, "height": 1.74
	},
	"gu": {
		"title": "二师兄·顾嘉诚", "point": Vector2(165.75,-156.75), "yaw": -.27, "height": 1.8
	},
	"bo": {
		"title": "三师妹·谭博之", "point": Vector2(168.25,-154.75), "yaw": -.56, "height": 1.7
	}
}

var members := {}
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

func _make(id:String,at:Vector3):
	var entry:Dictionary=CAST[id]
	var actor:=Node3D.new()
	actor.name=id
	actor.position=at
	actor.rotation.y=entry.yaw
	add_child(actor)
	var figure:=preload("res://people/figure.gd").new()
	actor.add_child(figure)
	figure.setup(id,entry.title.get_slice("·",1),entry.height)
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
	members[id]={"root":actor,"figure":figure,"label":title}

func tick(eye:Vector3, feet:Vector3, wide:bool, delta:float, clean:bool):
	for id in members:
		var actor:Dictionary=members[id]
		var label:Label3D=actor.label
		var nearby:bool=not wide and feet.distance_squared_to(actor.root.position)<18.*18.
		label.visible=nearby and not clean and eye.distance_squared_to(label.global_position)<31.*31.
		if label.visible:
			label.pixel_size=clampf(eye.distance_to(label.global_position)*.00037,.0033,.0081)
		if nearby:actor.figure.animate(delta,Vector2.DOWN,0)
