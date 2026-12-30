extends SceneTree
# Standalone scene review. Uses Field's actual camera, lights and collision
# without loading the story host, opening a player save or advancing a day.
const Field = preload("res://world/field.gd")
const SCENES := [[1,"A","山门"],[1,"L","崖顶"],[2,"A","谷口"],[2,"O","药院"],[2,"F","瀑布"]]
const HOURS := ["晨","","暮","夜"]
const NAMES := ["清晨","白昼","黄昏","夜间"]
var world:=Field.new()
var strip:=ColorRect.new()
var hint:=Label.new()
var last:={}
var current:=0
var hour:=0

func _initialize() -> void:
    call_deferred("_open")

func _open() -> void:
    root.title="唐门诡局 · 山门与药院"
    root.add_child(world)
    var overlay:=CanvasLayer.new()
    root.add_child(overlay)
    strip.color=Color("172e30dc")
    overlay.add_child(strip)
    strip.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    strip.offset_top=-58.
    strip.add_child(hint)
    hint.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    hint.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
    hint.add_theme_font_size_override("font_size",24)
    hint.add_theme_color_override("font_color",Color("fff1ce"))
    var face:=SystemFont.new()
    face.font_names=PackedStringArray(["Microsoft YaHei","PingFang SC","Noto Sans CJK SC"])
    hint.add_theme_font_override("font",face)
    _visit(0)

func _visit(index: int) -> void:
    current=index
    world.enter_map(SCENES[current][0],SCENES[current][1])
    _light()

func _light() -> void:
    world.set_stage(SCENES[current][1],[],HOURS[hour],"")
    hint.text="%s · %s　　1 山门　2 崖顶　3 谷口　4 药院　5 瀑布　　 WASD 走动　T 换时辰　H 隐藏提示　Esc 退出"%[SCENES[current][2],NAMES[hour]]

func _pressed(key: int) -> bool:
    var down:=Input.is_key_pressed(key)
    var edge:bool=down and not last.get(key,false)
    last[key]=down
    return edge

func _process(dt: float) -> bool:
    if not world.is_inside_tree(): return false
    if _pressed(KEY_ESCAPE): return true
    for i in SCENES.size():
        if _pressed(KEY_1+i): _visit(i)
    if _pressed(KEY_T):
        hour=(hour+1)%HOURS.size()
        _light()
    if _pressed(KEY_H): strip.visible=not strip.visible
    var dx:=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
    var dz:=int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
    world.drive(Vector2(dx,dz),dt,Input.is_key_pressed(KEY_SHIFT))
    return false
