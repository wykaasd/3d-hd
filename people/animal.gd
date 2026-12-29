extends Node3D
## The original 96 × 72 sprites have four facings, four actions, eight frames.
const CROWN := {"ox":60.,"hen":57.,"chick":55.,"rooster":65.}
var figure := Sprite3D.new()
var code := ""
var height := 1.
var _age := 0.
var _mode := 0
var _ink := ShaderMaterial.new()

func setup(kind: String, stature: float) -> void:
	code=kind
	height=stature*.78 if kind=="ox" else stature
	figure.name="Ink"
	figure.texture=load("res://art/"+code+".png")
	figure.hframes=8
	figure.vframes=16
	figure.offset.y=34.
	figure.pixel_size=height/CROWN[code]
	figure.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	figure.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	figure.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	_ink.shader=preload("res://people/ink/pixel.gdshader")
	_ink.set_shader_parameter("sheet",figure.texture)
	_ink.set_shader_parameter("cell",Vector2(96,72))
	figure.material_override=_ink
	add_child(figure)
	_age=posmod(get_instance_id(),171)*.087
	animate(0.,Vector2.RIGHT,0)

func animate(delta:float,heading:Vector2,mode:int) -> void:
	if heading.length_squared()>.0001:rotation.y=atan2(heading.x,heading.y)
	_mode=mode
	_age+=delta*(.72 if code=="ox" else 1.32)

func _process(_delta:float) -> void:
	if not is_visible_in_tree():return
	var lens:=get_viewport().get_camera_3d()
	if not lens:return
	var angle:=global_rotation.y-lens.global_rotation.y
	figure.rotation.y=-angle
	var face:=posmod(roundi(angle*2./PI),4)
	figure.frame=face*32+_mode*8+floori(_age*(11. if _mode==1 else 5.))%8
	_ink.set_shader_parameter("moon",lens.get_meta("ink_night",0.))
