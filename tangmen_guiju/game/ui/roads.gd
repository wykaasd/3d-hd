extends Control
const Tour=preload("res://world/journey.gd")
const Roads=preload("res://world/passages.gd")
const PLATES: Array[Texture2D]=[
    preload("res://ui/regions/1.png"),preload("res://ui/regions/2.png"),
    preload("res://ui/regions/3.png"),preload("res://ui/regions/4.png"),
    preload("res://ui/regions/5.png"),preload("res://ui/regions/6.png")]
const CENTRES:=[Vector2(212,241),Vector2(568,481),Vector2(924,241),
        Vector2(568,241),Vector2(568,716),Vector2(924,716)]
const GOLD:=Color("e3bb71")
const IVORY:=Color("fff1ce")
const MINT:=Color("95edcb")
const SHADOW:=Color("11282bec")
const PAPER:=Color("f4e7c8")
const INK:=Color("243637")
const PALE:=Color("b9cec6")
const VERMILION:=Color("ab402b")
const JADE:=Color("11635b")
var brush:=SystemFont.new()
var text:=SystemFont.new()
var tour:=Tour.new()
var chart:=false
var selected:=1
var point:="N"
var hits:={}
var hover:=""
var note:=""
var timer:=0.
var preview:=false
var clean:=false
var passage:={}
var speaker
signal shortcut(code:int)
signal local_map
signal pause
signal paper

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    text.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC","SimHei"])
    brush.font_names=PackedStringArray(["KaiTi","STKaiti","Noto Serif SC","SimSun","Microsoft YaHei UI"])
    tour.notice.connect(show_note)
    tour.arrived.connect(func(place:String):show_note("已到达　"+place))
    tour.crossed.connect(func(n:int,_fx:String):show_note("步入　"+Roads.NAMES[n-1]))
    hide()

func _input(event:InputEvent) -> void:
    if not preview or not visible:return
    if mouse(event):return
    if event is InputEventKey and event.pressed and not event.echo:
        if tour.field.wide and event.keycode==KEY_N:shortcut.emit(KEY_B)
        if tour.field.wide or not key(event.keycode):shortcut.emit(event.keycode)

func clear() -> void:
    chart=false
    clean=false
    hover=""
    timer=0.
    passage={}
    speaker=null
    hits.clear()
    tour.bind(null)
    hide()

func show_note(message:String) -> void:
    note=message
    timer=2.05

func _select(n:int) -> void:
    selected=n
    point=Roads.DEFAULT_STOP[n-1]
    if tour.goal_map==n and not tour.goal.is_empty():point=tour.goal

func toggle_chart() -> void:
    chart=not chart
    tour.end_talk()
    if chart:_select(tour.field.map_number)
    hits.clear()
    hover=""
    paper.emit()
    queue_redraw()

func _choose(key:String) -> void:
    match key.get_slice(":",0):
        "map":_select(int(key.get_slice(":",1)))
        "point":point=key.get_slice(":",1)
        "go":
            if tour.go(selected,point):toggle_chart()
        "chart":toggle_chart()
        "home":
            if chart:toggle_chart()
            tour.home()
        "gate":tour.pass_gate()
        "talk":tour.talk()
        "stop":tour.stop()
        "local":local_map.emit()
        "pause":pause.emit()
    queue_redraw()

func key(k:int) -> bool:
    if not visible or not is_instance_valid(tour.field):return false
    if k==KEY_N:
        if clean and preview:shortcut.emit(KEY_H)
        toggle_chart()
        return true
    if chart:
        var letters:Array=tour.field.index.maps[selected-1].points.keys()
        match k:
            KEY_ESCAPE:toggle_chart()
            KEY_G:
                if not tour.standalone:_choose("home")
            KEY_LEFT,KEY_A:_select(posmod(selected-2,6)+1)
            KEY_RIGHT,KEY_D:_select(posmod(selected,6)+1)
            KEY_UP,KEY_W:point=letters[posmod(letters.find(point)-1,letters.size())]
            KEY_DOWN,KEY_S:point=letters[(letters.find(point)+1)%letters.size()]
            KEY_ENTER,KEY_KP_ENTER,KEY_E,KEY_SPACE:_choose("go")
            _:
                if k>=KEY_1 and k<=KEY_6:_select(k-KEY_0)
        queue_redraw()
        return true
    if tour.talking:
        if k in [KEY_C,KEY_ESCAPE,KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:tour.end_talk()
        return true
    if k==KEY_C:
        tour.talk()
        return true
    if k==KEY_F:
        tour.pass_gate()
        return true
    if not tour.active:return false
    if k==KEY_ESCAPE and tour.leg!="":
        tour.stop()
        return true
    if k==KEY_G and not tour.standalone:
        tour.home()
        return true
    if k in [KEY_ENTER,KEY_KP_ENTER,KEY_E]:
        if not passage.is_empty():tour.pass_gate()
        elif speaker:tour.talk()
        else:toggle_chart()
        return true
    return false

func mouse(e:InputEvent) -> bool:
    if not visible or clean or not e is InputEventMouse:return false
    var hit:=""
    for rect:Rect2 in hits:
        if rect.has_point(e.position):hit=hits[rect]
    if e is InputEventMouseMotion and hover!=hit:
        hover=hit
        queue_redraw()
    if e is InputEventMouseButton and e.pressed:
        if e.button_index==MOUSE_BUTTON_LEFT and hit!="":
            _choose(hit)
            return true
        if e.button_index==MOUSE_BUTTON_RIGHT and (chart or tour.talking or tour.leg!=""):
            return key(KEY_ESCAPE)
        if chart and e.button_index in [MOUSE_BUTTON_WHEEL_DOWN,MOUSE_BUTTON_WHEEL_UP]:
            return key(KEY_DOWN if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else KEY_UP)
    return chart or tour.talking!=null or not hit.is_empty()

func refresh(dt:float) -> void:
    if not visible or not is_instance_valid(tour.field):return
    timer=maxf(timer-dt,0.)
    if not chart:
        passage=Roads.nearby(tour.field)
        speaker=tour.field.stage.people.nearest() if tour.field.stage else null
    queue_redraw()

func _draw() -> void:
    hits.clear()
    if not is_instance_valid(tour.field) or (clean and not chart):return
    if chart:_atlas()
    else:_hud()

func _write(at:Vector2,word:String,size:int,colour:Color,span:float=-1.,serif:=false,centred:=false) -> void:
    var font:Font=brush if serif else text
    var align:=HORIZONTAL_ALIGNMENT_CENTER if centred else HORIZONTAL_ALIGNMENT_LEFT
    draw_string(font,at,word,align,span,size,colour)

func _button(r:Rect2,id:String,word:String,lit:=false) -> void:
    var focus:=hover==id
    draw_rect(r,Color("207966") if focus else (JADE if lit else SHADOW))
    draw_rect(r.grow(-2.),MINT if focus else Color("c99f5cad"),false,1.)
    _write(r.position+Vector2(0,r.size.y*.5+7),word,19,IVORY,r.size.x,false,true)
    hits[r]=id

func _diamond(p:Vector2,s:float,colour:Color) -> void:
    draw_colored_polygon(PackedVector2Array([p+Vector2.LEFT*s,p+Vector2.UP*s,
        p+Vector2.RIGHT*s,p+Vector2.DOWN*s]),colour)

func _atlas() -> void:
    var field:=tour.field
    var points:Dictionary=field.index.maps[selected-1].points
    draw_rect(Rect2(0,0,1600,900),Color("091a20e5"))
    draw_rect(Rect2(30,25,1540,850),Color("17383ab5"))
    draw_rect(Rect2(37,32,1526,836),Color("be9d5e"),false,1.)
    draw_rect(Rect2(46,41,1508,818),Color("cda76048"),false,1.)
    draw_rect(Rect2(77,64,42,55),VERMILION)
    draw_rect(Rect2(81,68,34,47),PAPER,false,1.)
    _write(Vector2(77,103),"唐",29,IVORY,42,true,true)
    _write(Vector2(140,109),"宗门舆图",47,IVORY,-1,true)
    _write(Vector2(373,104),"所在　"+Roads.NAMES[field.map_number-1],22,MINT)
    _write(Vector2(719,102),"选择地界，再选一处落脚点",19,PALE)
    draw_line(Vector2(76,139),Vector2(1067,139),Color("bc975570"),1.)
    var route:=Roads.itinerary(field.map_number,selected)
    var travel:=[]
    for edge in route:travel.append(edge.name)
    for edge in Roads.ROADS:
        var a:Vector2=CENTRES[edge[0]-1]
        var b:Vector2=CENTRES[edge[2]-1]
        var d:=a.direction_to(b)
        var mid:=(a+b)*.5
        var hue:Color=GOLD if edge[4] in travel else Color("91b3a5")
        draw_line(a,b,Color("081c24"),7.,true)
        if edge[4] in travel:draw_line(a,b,hue,3.5,true)
        else:draw_dashed_line(a,b,hue,2.,9.,true,true)
        var width:=float(edge[4].length()*17+16)
        draw_rect(Rect2(mid-Vector2(width*.5,15),Vector2(width,30)),Color("122a2e"))
        _write(mid+Vector2(-width*.5,6),edge[4],17,hue,width,false,true)
        for s in [-1.,1.]:
            if absf(d.y)>.3:_diamond(mid+d*s*33.,4.5,hue)
    for i in 6:
        var key:="map:"+str(i+1)
        var centre:Vector2=CENTRES[i]
        var area:=Rect2(centre-Vector2(118.,73.),Vector2(236,146))
        var lit:=i+1==selected
        var here:=i+1==field.map_number
        var outline:Color=GOLD if lit else (MINT if here or hover==key else Color("718a78"))
        if lit:draw_rect(area.grow(7.),Color("e3bb7157"))
        draw_rect(area.grow(3.),outline)
        draw_rect(area,Color("352d25") if lit else Color("0b2529"))
        draw_texture_rect(PLATES[i],Rect2(area.position+Vector2(4,4),Vector2(228,92)),false)
        draw_rect(Rect2(area.position+Vector2(9,9),Vector2(31,31)),VERMILION if lit else SHADOW)
        _write(area.position+Vector2(9,32),str(i+1),19,IVORY,31,false,true)
        if here:
            draw_rect(Rect2(area.position+Vector2(154,9),Vector2(73,31)),JADE)
            _write(area.position+Vector2(154,31),"所在",16,IVORY,73,false,true)
        _write(area.position+Vector2(0,130),Roads.NAMES[i],26,GOLD if lit else IVORY,236,true,true)
        hits[area]=key
    _write(Vector2(86,569),"此行",24,GOLD,-1,true)
    draw_line(Vector2(150,561),Vector2(375,561),Color("b59358a4"),1.)
    _write(Vector2(86,617),Roads.NAMES[selected-1],31,IVORY,-1,true)
    _write(Vector2(86,653),point+"　"+str(points[point].label),21,MINT,312)
    var instructions:="沿本图步行" if route.is_empty() else "先到"+str(field.terrain.info.points[route[0].gate].label)
    _write(Vector2(86,693),instructions,19,IVORY,328)
    _write(Vector2(86,725)," → ".join(travel),18,PALE,342)
    if not tour.standalone:_button(Rect2(86,755,246,45),"home","G　循路回到主线")
    draw_rect(Rect2(1100,58,438,780),PAPER)
    draw_rect(Rect2(1106,64,426,768),Color("bc995f"),false,1.)
    _write(Vector2(1135,111),Roads.NAMES[selected-1],33,INK,-1,true)
    _button(Rect2(1407,77,104,41),"chart","返回 N")
    draw_line(Vector2(1130,136),Vector2(1506,136),Color("bba577"),1.)
    var exits:={}
    for route_out in Roads.exits(selected):exits[route_out.gate]=Roads.label(route_out)
    var index:=0
    var height:=minf(38.,576./points.size())
    for k in points:
        var id:="point:"+str(k)
        var item:=Rect2(1123,149+index*height,392,height-1.)
        var focus:bool=k==point
        var colour:=IVORY if focus else INK
        if focus or id==hover:draw_rect(item,JADE if focus else Color("d9cdab"))
        _write(item.position+Vector2(9,height*.5+7),k,19,GOLD if focus else VERMILION,28,true,true)
        _write(item.position+Vector2(47,height*.5+7),str(points[k].label),18,colour,189)
        if exits.has(k):
            _write(item.position+Vector2(230,height*.5+6),"往 "+exits[k],16,IVORY if focus else JADE,161)
        hits[item]=id
        index+=1
    _button(Rect2(1126,754,387,58),"go","循路前往　 Enter",true)
    _write(Vector2(79,841),"1–6 选地界　　 ↑ ↓ 选地标　　 Enter 出发　　 WASD 接管移动　　 Esc 收起",18,PALE)

func _hud() -> void:
    var field:=tour.field
    if tour.active and not field.wide:
        var place:String=Roads.NAMES[field.map_number-1]
        draw_rect(Rect2(28,26,286,64),SHADOW)
        draw_rect(Rect2(30,28,282,60),Color("bc985f99"),false,1.)
        draw_rect(Rect2(40,37,50,42),VERMILION)
        _write(Vector2(40,65),"游",27,IVORY,50,true,true)
        _write(Vector2(106,68),place,28,IVORY,205,true)
        if not preview:
            if not tour.standalone:_button(Rect2(1001,26,154,52),"home","G　返回主线")
            _button(Rect2(1166,26,147,52),"chart","N　宗门图",true)
            _button(Rect2(1323,26,108,52),"local","B　俯看")
            _button(Rect2(1441,26,124,52),"pause","Esc　题屏" if tour.standalone else "Esc　暂停")
        if tour.leg!="":
            var next:String=field.terrain.info.points[tour.leg].label
            var line:="前往　"+tour.goal_label()
            if not tour.roads.is_empty():line+="　·　经 "+next
            draw_rect(Rect2(28,101,478,45),SHADOW)
            _diamond(Vector2(51,123),6.,GOLD)
            _write(Vector2(70,130),line,19,IVORY,435)
            _button(Rect2(28,152,161,41),"stop","Esc　停步")
        if not preview:
            draw_rect(Rect2(0,852,1600,48),SHADOW)
            var keys:="WASD 走动　　 Shift 疾行　　 C 交谈　　 F 过门或乘船　　 N 跨图寻路　　 B 本地图"
            _write(Vector2(0,883),keys,19,IVORY,1600,false,true)
    if field.wide:return
    if tour.active and not tour.talking and tour.leg.is_empty() and passage.is_empty():
        _signpost()
    if tour.talking:
        var d:=tour.talking
        draw_rect(Rect2(277,702,1046,126),SHADOW)
        draw_rect(Rect2(282,707,1036,116),GOLD,false,1.)
        _write(Vector2(312,750),d.who,26,GOLD,-1,true)
        _write(Vector2(312,795),d.line,21,IVORY,985)
        _button(Rect2(1142,718,151,42),"talk","C　告辞")
        return
    var y:=765. if tour.active else 433.
    if timer>0.:
        var width:=text.get_string_size(note,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+52
        draw_rect(Rect2(800-width*.5,173,width,47),SHADOW)
        _write(Vector2(800-width*.5,204),note,20,IVORY,width,false,true)
    if not passage.is_empty():
        _button(Rect2(28,y,268,48),"gate","F　"+("前往 " if not passage.has("inner") else "")+Roads.label(passage),true)
        y-=55.
    if speaker:
        _button(Rect2(28,y,268,48),"talk","C　与"+speaker.who+"交谈")

# Only show the nearest gate while approaching on foot. At the threshold
# this small overhead sign gives way to the actionable F button.
func _signpost() -> void:
    var field:=tour.field
    if not field.stage:return
    var camera:=field.stage.cam
    var distance:=12.
    var door:={}
    var pos:=Vector3.ZERO
    for exit in Roads.exits(field.map_number):
        var at:=field.terrain.target(exit.gate)
        var d:=field.point.distance_to(at)
        if d>=distance or camera.is_position_behind(at):continue
        distance=d
        door=exit
        pos=at
    if door.is_empty():return
    var p:=camera.unproject_position(pos+Vector3.UP*3.3)
    if p.x<121. or p.x>1479. or p.y<131. or p.y>692.:return
    if absf(p.x-800.)<103. and p.y>365.:return
    var legend:="往 "+Roads.label(door)
    var w:=text.get_string_size(legend,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+36.
    var box:=Rect2(p-Vector2(w*.5,49),Vector2(w,37))
    draw_rect(box,SHADOW)
    draw_rect(box.grow(-1.),GOLD,false,1.)
    _write(p-Vector2(w*.5,24.),legend,19,IVORY,w,false,true)
    _diamond(p-Vector2(0,6),5.,GOLD)
