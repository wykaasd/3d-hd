extends Control
const Tour=preload("res://world/journey.gd")
const Roads=preload("res://world/passages.gd")
const Layout=preload("res://world/layout.gd")
const LABELS:=[Vector2(41,64),Vector2(61,-10),Vector2(108,-181),
    Vector2(-45,-104),Vector2(209,-19),Vector2(214,-195)]
var panorama:=false
var tilt:=false
var drawn_goal:=""
var line_of_travel:=PackedVector2Array()
var metres:=0.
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
        if tour.field.wide and not chart and event.keycode==KEY_N:shortcut.emit(KEY_B)
        if (tour.field.wide and not chart) or not key(event.keycode):shortcut.emit(event.keycode)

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
    panorama=false
    tilt=false
    drawn_goal=""
    if chart:
        _select(tour.goal_map if tour.goal_map else tour.field.map_number)
        tour.field.aerial(90.,true)
    else:tour.field.overview(false)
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
        "panorama":key(KEY_H)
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
    if k==KEY_N or (k==KEY_B and chart):
        if clean and preview:shortcut.emit(KEY_H)
        toggle_chart()
        return true
    if chart:
        if k==KEY_H or (panorama and k==KEY_ESCAPE):
            panorama=not panorama
            tilt=false
            tour.field.aerial(90.,not panorama)
            queue_redraw()
            return true
        if panorama:
            if k==KEY_M:
                tilt=not tilt
                tour.field.aerial(55. if tilt else 90.)
            return true
        var letters:Array=tour.field.world.landmarks(selected).keys()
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
    if chart:
        if not panorama:_atlas()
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

func _project(p:Vector3) -> Vector2:
    return Layout.PANEL.get_center()+(Vector2(p.x,p.z)-Layout.BOUNDS.get_center())*(Layout.PANEL.size.y/Layout.BOUNDS.size.y)

func _route() -> void:
    var key:=str(selected)+point
    if key==drawn_goal:return
    drawn_goal=key
    var field:=tour.field
    var previous:=field.point
    metres=0.
    line_of_travel=PackedVector2Array([_project(previous)])
    for at in field.world.route_to(previous,selected,point):
        metres+=at.distance_to(previous)
        previous=at
        line_of_travel.append(_project(at))

func _atlas() -> void:
    var field:=tour.field
    var points:=field.world.landmarks(selected)
    var bezel:=Color("0b2226")
    var panel:=Layout.PANEL
    for band in [Rect2(0,0,1600,panel.position.y),Rect2(0,panel.end.y,1600,900-panel.end.y),
            Rect2(0,panel.position.y,panel.position.x,panel.size.y),Rect2(panel.end.x,panel.position.y,1600-panel.end.x,panel.size.y)]:
        draw_rect(band,bezel)
    draw_rect(panel,Color("071e242b"))
    draw_rect(panel.grow(4.),GOLD,false,1.5)
    draw_rect(Rect2(31,24,43,51),VERMILION)
    draw_rect(Rect2(34,27,37,45),GOLD,false,1.)
    _write(Vector2(31,60),"唐",28,IVORY,43,true,true)
    _write(Vector2(92,68),"宗门全图",44,IVORY,-1,true)
    var location:=field.world.lane_name(field.point)
    if location.is_empty():location=Roads.NAMES[field.map_number-1]
    _write(Vector2(310,60),"所在　"+location,21,MINT,271)
    _route()
    _write(Vector2(592,60),"路程　%d 米"%roundi(metres),20,IVORY,166)
    _button(Rect2(799,30,287,45),"panorama","H　纯净俯视　·　M 切换斜视")
    if line_of_travel.size()>1:
        draw_polyline(line_of_travel,Color("102221ed"),8.,true)
        draw_polyline(line_of_travel,Color("ffda75"),3.9,true)
    for i in 6:
        var key:="map:"+str(i+1)
        var centre:=_project(Vector3(LABELS[i].x,0,LABELS[i].y))
        var lit:=i+1==selected
        var width:=60.+float(Roads.NAMES[i].length())*21.
        var rect:=Rect2(centre-Vector2(width*.5,19),Vector2(width,38))
        draw_rect(rect,VERMILION if lit else SHADOW)
        draw_rect(rect.grow(-1.5),IVORY if hover==key or lit else GOLD,false,1.)
        _write(rect.position+Vector2(10,26),str(i+1),18,GOLD,23,true,true)
        _write(rect.position+Vector2(32,26),Roads.NAMES[i],20,IVORY,width-36.,true,true)
        hits[rect]=key
    var dest:=_project(field.address(point,selected))
    var here:=_project(field.point)
    _diamond(dest,15.,Color("241c18"))
    _diamond(dest,12.,Color("ffdf7e"))
    _diamond(dest,7.,VERMILION)
    draw_circle(here,9.5,Color("0c2d29"),true,-1,true)
    draw_circle(here,6.2,Color("80ffdc"),true,-1,true)
    draw_circle(here,14.,Color("9affdc"),false,1.6,true)
    var north:=Vector2(74.,155.)
    draw_circle(north,28.,SHADOW,true,-1,true)
    draw_circle(north,26.,GOLD,false,1.3,true)
    draw_colored_polygon(PackedVector2Array([north+Vector2(0,-22),north+Vector2(8,-4),north+Vector2(0,-8),north+Vector2(-8,-4)]),IVORY)
    _write(north+Vector2(-20,17),"北",16,IVORY,40,true,true)
    if not tour.standalone:_button(Rect2(51,765,211,45),"home","G　循路回到主线")
    draw_rect(Rect2(1100,58,438,780),PAPER)
    draw_rect(Rect2(1106,64,426,768),Color("bc995f"),false,1.)
    _write(Vector2(1135,111),Roads.NAMES[selected-1],33,INK,-1,true)
    _button(Rect2(1407,77,104,41),"chart","返回 N")
    draw_line(Vector2(1130,136),Vector2(1506,136),Color("bba577"),1.)
    var exits:=Roads.signposts(selected)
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
    _write(Vector2(39,873),"1–6 选地界　　 ↑ ↓ 选地标　　 Enter 出发　　 WASD 接管移动　　 H 收放标记　　 N 返回",18,PALE)

func _hud() -> void:
    var field:=tour.field
    if tour.active and not field.wide:
        var place:String=field.world.lane_name(field.point)
        if place.is_empty():place=Roads.NAMES[field.map_number-1]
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
            var length:=0.
            var previous:=field.point
            for waypoint in field.way:
                length+=waypoint.distance_to(previous)
                previous=waypoint
            var line:="前往　"+tour.goal_label()+"　·　余 %d 米"%ceili(length)
            draw_rect(Rect2(28,101,478,45),SHADOW)
            _diamond(Vector2(51,123),6.,GOLD)
            _write(Vector2(70,130),line,19,IVORY,435)
            _button(Rect2(28,152,161,41),"stop","Esc　停步")
        if not preview:
            draw_rect(Rect2(0,852,1600,48),SHADOW)
            var keys:="WASD 走动　　 Shift 疾行　　 C 交谈　　 F 沿路前往　　 N 宗门全图　　 B 本地俯瞰"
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
        var at:=field.address(exit.gate)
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
