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
var hud:=preload('res://ui/roads.gd').new()
var current:=0
var hour:=0
var wide:=false
var marks:=false

func _initialize() -> void:
    call_deferred("_open")

func _open() -> void:
    root.title="唐门诡局 · 全宗取景"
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
    hud.preview=true
    overlay.add_child(hud)
    hud.shortcut.connect(_shortcut)
    hud.tour.crossed.connect(_changed)
    _visit(0)

func _changed(_region:int,_fx:String) -> void:
    current=-1
    wide=false
    _strip()

func _visit(index: int) -> void:
    current=index
    hud.clear()
    hud.show()
    hud.clean=not strip.visible
    world.enter_map(SCENES[current][0],SCENES[current][1])
    hud.tour.bind(world)
    _light()

func _light() -> void:
    var fx: String=HOURS[hour]
    if world.map_number==3 and hour==0:fx="毒"
    if world.map_number>=5:fx="血" if world.map_number==6 and world.local_point().z>17. else "夜"
    hud.tour.hour=HOURS[hour]
    # A free visit to the soul room keeps the hero under direct control.
    world.set_stage(world.focus,[],fx,"")
    world.overview(wide,false,marks)
    _strip()

func _strip() -> void:
    var name_:String=SCENES[current][2] if current>=0 else hud.tour.Roads.NAMES[world.map_number-1]
    if world.map_number<5:name_+=" · "+("山瘴" if world.map_number==3 and hour==0 else NAMES[hour])
    var toggle:="B 近景　M 地标" if wide else "B 俯看　N 舆图　F 通行　C 交谈"
    hint.text="%s　1–0 取景　WASD 行走　%s%s　H 隐藏　Esc 退出"%[name_,toggle,"" if world.map_number>=5 else "　T 时辰"]

func _shortcut(key:int) -> void:
    if key==KEY_ESCAPE:quit()
    elif key in KEYS:_visit(KEYS.find(key))
    elif key==KEY_B:
        wide=not wide
        _light()
    elif key==KEY_M and wide:
        marks=not marks
        _light()
    elif key==KEY_T and world.map_number<5:
        hour=(hour+1)%HOURS.size()
        _light()
    elif key==KEY_H:
        strip.visible=not strip.visible
        hud.clean=not strip.visible

func _process(dt: float) -> bool:
    if not world.is_inside_tree():return false
    hud.refresh(dt)
    strip.visible=not hud.chart and not hud.clean
    if hud.chart or wide:return false
    var dx:=int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A))
    var dz:=int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))
    hud.tour.drive(Vector2(dx,dz),dt,Input.is_key_pressed(KEY_SHIFT))
    return false
