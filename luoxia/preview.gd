extends Node3D

# A self-contained asset viewer. The same Luoxia scene is used in the town.
var autumn:Dictionary={"spring":0.,"summer":0.,"snow":0.,"wet":0.,"darkness":0.}
# Map index, bearing, elevation, distance.
const STOPS=[
	[9,0.,.30,14.1], [10,-.6,.52,18.], [0,-.18,.4,13.],
	[1,.83,.39,23.], [2,-.72,.38,17.], [3,-1.08,.37,19.],
	[4,.87,.46,21.], [5,-.23,.33,21.], [6,-.98,.4,22.],
	[7,.17,.44,22.], [8,.72,.39,22.], [11,.1,.29,25.], [12,0.,.14,43.], [13,-.25,.22,45.], [14,-.12,.23,21.]
]
@onready var ridge=$Luoxia
@onready var camera:Camera3D=$Camera
@onready var caption:Label=$Guide/Caption
var center:Vector3
var feet:Vector3
var radius:float
var bearing:float
var tilt:float
var index:=0
var wide:=false
var close:=false
var clean:=false
var landscape:Environment
var stage=preload("res://yunxiu/stage.gd").new()
var film=preload("res://yunxiu/film.gd").new()
var reflected:=SubViewport.new()
var mirror:=Camera3D.new()

func _ready():
	landscape=film.attach(camera,$Sun)
	$Fill.light_energy=0.
	add_child(stage)
	stage.bind_ridge_preview()
	_light()
	reflected.size=Vector2i(512,288)
	reflected.handle_input_locally=false
	reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED
	add_child(reflected)
	mirror.cull_mask=1
	mirror.fov=camera.fov
	mirror.environment=landscape
	reflected.add_child(mirror)
	var font:=SystemFont.new()
	font.font_names=PackedStringArray(["KaiTi","STKaiti","Microsoft YaHei"])
	caption.add_theme_font_override("font",font)
	caption.add_theme_font_size_override("font_size",19)
	caption.add_theme_color_override("font_color",Color("ffe6b2"))
	var panel:=StyleBoxFlat.new()
	panel.bg_color=Color("172122dd")
	panel.border_color=Color("bda073")
	panel.border_width_left=3
	panel.content_margin_left=20
	caption.add_theme_stylebox_override("normal",panel)
	visit(0)

func _light()->void:
	var key:String=film.KEYS[film.manual] if film.manual else "forest"
	film.kit.set_look(key)
	autumn.snow=1. if key=="snow" else 0.
	autumn.wet=1. if key=="overcast" else 0.
	autumn.darkness=.94 if key in ["lantern","cavern"] else .4 if key=="snow" else 0.
	for lamp in ridge.lights:lamp.light_color=Color(film.kit.LOOKS[key][5])

func visit(place:int):
	index=posmod(place,STOPS.size())
	wide=false
	close=false
	var shot=STOPS[index]
	var site=ridge.districts[shot[0]] if shot[0]>=0 else ["栖云楼","",139,-187]
	bearing=shot[1]
	tilt=shot[2]
	radius=shot[3]
	feet=Vector3(site[2],ridge.surface(Vector2(site[2],site[3])),site[3])
	center=feet+Vector3.UP*1.65
	if index==0:
		center=Vector3(164.15,24.49,-155.91)
		feet=Vector3(164.,23.3,-152.)
	elif shot[0]==0: center.z-=3.2
	elif shot[0]==14: center.y+=2.3
	elif shot[0] in [12,13]:center.y+=7.8
	elif shot[0]==11:center.y+=2.
	_show(site[0])

func inspect_person(which:int):
	visit(0)
	var actors=ridge.residents
	var id=actors.CAST.keys()[which]
	var actor=actors.members[id]
	close=true
	feet=actor.root.position
	center=feet+Vector3.UP*(actors.CAST[id].height*.56)
	bearing=actor.root.rotation.y
	tilt=.11
	radius=4.4
	_show(actors.CAST[id].title)

func overview():
	wide=true
	close=false
	center=Vector3(165,21,-139)
	feet=Vector3(164,23.3,-154)
	tilt=.89
	bearing=.08
	radius=240.
	_show("全山")

func _show(title:String):
	$Sun.directional_shadow_max_distance=280 if wide else 60
	caption.text="落霞岭  /  "+title+"　　  ← → 换景　 0 全山　 1 唐门　 2–5 人物　 Ctrl+1–8 光照　 Ctrl+F 景深　 H 隐藏"
	_frame(0.)

func _frame(delta:float):
	camera.position=center+Vector3(sin(bearing)*cos(tilt),sin(tilt),cos(bearing)*cos(tilt))*radius
	if not wide:
		camera.position=ridge.clear_eye(center,camera.position)
	camera.look_at(center)
	film.kit.depth_enabled=film.bokeh and film.inspector.is_empty()
	film.kit.margin=.64 if close else 2.35
	var group:=[feet]
	if not close and not wide and index==0:
		for actor in ridge.residents.members.values():group.append(actor.root.position)
	film.kit.focus(group,1.8,wide,delta,0. if close else film.approach(feet))
	if wide:$Sun.directional_shadow_max_distance=295.
	var season:=Vector4(autumn.snow,autumn.wet,autumn.darkness,0.)
	stage.shade(season,feet,film.kit.LOOKS[film.kit.look][6])
	ridge.step(camera.position,feet,wide,delta,autumn,clean or close)
	reflected.render_target_update_mode=SubViewport.UPDATE_DISABLED
	ridge.reflection(reflected,mirror,camera.position,center,not wide and Vector2(feet.x,feet.z).distance_to(Vector2(166,-99))<28.)

func _process(delta):
	_frame(delta)

func _unhandled_input(event):
	if event is InputEventKey and event.pressed and not event.echo:
		if film.action(event):
			_light()
			return
		match event.keycode:
			KEY_LEFT: visit(index-1)
			KEY_RIGHT: visit(index+1)
			KEY_0: overview()
			KEY_1,KEY_HOME: visit(0)
			KEY_2,KEY_3,KEY_4,KEY_5: inspect_person(event.keycode-KEY_2)
			KEY_H:
				clean=not clean
				caption.visible=not clean
	elif event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
		bearing-=event.relative.x*.005
		tilt=clampf(tilt+event.relative.y*.004,.05,1.49)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var change=.9 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1./.9
			radius=clampf(radius*change,90. if wide else 1.7,325. if wide else 56.)
