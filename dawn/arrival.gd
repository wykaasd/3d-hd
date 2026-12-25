extends CanvasLayer

var age=0.
var home: Transform3D
var game
var cover=ColorRect.new()
var caption=Label.new()

func _ready():
	game=get_parent()
	home=game.camera.global_transform
	game.ui.hide()
	layer=20
	cover.color=Color("081b23")
	add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.text="第一章　·　过桥要数人"
	caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_override("font",game.ui.font)
	caption.add_theme_font_size_override("font_size",31)
	caption.add_theme_color_override("font_color",Color("ffd995"))
	add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_process(0.)

func _process(delta):
	age+=delta
	var distance_left=1.-smoothstep(.18,3.6,age)
	cover.modulate.a=1.-smoothstep(.35,2.28,age)
	caption.modulate.a=1.-smoothstep(.24,1.44,age)
	game.camera.global_position=home.origin+Vector3(4.86,3.15,2.22)*distance_left
	game.camera.look_at(game.target+Vector3(2.65,0.,.06)*distance_left)
	if age>=3.6:finish()

func finish():
	set_process(false)
	game.camera.global_transform=home
	game.ui.show()
	game.arriving=false
	queue_free()

func _input(event):
	if (event is InputEventKey and event.pressed and not event.echo) or (event is InputEventMouseButton and event.pressed):
		get_viewport().set_input_as_handled()
		finish()
