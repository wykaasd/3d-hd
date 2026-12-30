extends SceneTree
# Standalone scene review. Uses Field's actual camera, lights and collision
# without loading the story host, opening a player save or advancing a day.
const Field = preload("res://world/field.gd")
const SCENES := [
    [1,"A","山门"],[1,"L","崖顶"],[2,"A","谷口"],[2,"O","药院"],[2,"F","瀑布"],
    [3,"K","毒窑"],[4,"J","武堂"],[5,"A","药庐内室"],[6,"A","月圆血室"],[6,"K","识海"]]
const KEYS := [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_6,KEY_7,KEY_8,KEY_9,KEY_0]
const HOURS := ["晨","","暮","夜"]
const NAMES := ["清晨","白昼","黄昏","夜间"]
var world:=Field.new()
var strip:=ColorRect.new()
var hint:=Label.new()
var last:={}
var current:=0
var hour:=0
var wide:=false
var marks:=false

func _initialize() -> void:
    call_deferred("_open")

func _open() -> void:
    root.title="唐门诡局 · 六图取景"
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
    hint.add_theme_font_size_override("font_size",20)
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
    var fixed:=world.map_number>=5
    var fx: String=HOURS[hour]
    if world.map_number==3 and hour==0: fx="毒"
    if fixed: fx="夜" if current!=8 else "血"
    world.set_stage(SCENES[current][1],[],fx,"")
    world.overview(wide,false,marks)
    var name_:String=SCENES[current][2]
    if not fixed: name_+=" · "+("山瘴" if fx=="毒" else NAMES[hour])
    var toggle:="B 近景　M 地标" if wide else "B 俯看　WASD 走动"
    hint.text="%s　1 山门　2 崖顶　3 谷口　4 药院　5 瀑布　6 毒窑　7 武堂　8 药庐　9 血室　0 识海　%s%s　H 隐藏　Esc 退出"%[name_,toggle,"" if fixed else "　T 时辰"]

func _pressed(key: int) -> bool:
    var down:=Input.is_key_pressed(key)
    var edge:bool=down and not last.get(key,false)
    last[key]=down
    return edge

func _process(dt: float) -> bool:
    if not world.is_inside_tree(): return false
    if _pressed(KEY_ESCAPE): return true
    for i in SCENES.size():
        if _pressed(KEYS[i]): _visit(i)
    if _pressed(KEY_B):
        wide=not wide
        _light()
    if _pressed(KEY_M) and wide:
        marks=not marks
        _light()
    if _pressed(KEY_T) and world.map_number<5:
        hour=(hour+1)%HOURS.size()
        _light()
    if _pressed(KEY_H): strip.visible=not strip.visible
    var dx:=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
    var dz:=int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
    world.drive(Vector2(dx,dz),dt,Input.is_key_pressed(KEY_SHIFT))
    return false
