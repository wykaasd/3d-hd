extends RefCounted

# The local facade faces +Z. A quarter turn puts it on the east wall.
const EAST := Basis(Vector3.FORWARD, Vector3.UP, Vector3.RIGHT)
const TIMBER := Color("59382b")
const SASH := Color("895637")
const SHADE := Color("242321")
const SLATE := Color("3c4448")
const WOOD := 5
const STONE := 11
const TILE := 12
const LIME := 13
const RECESS := .18

static func _box(p, t: Transform3D, center: Vector3, size: Vector3, tint: Color, style := WOOD) -> void:
    # All wall frames are axis-aligned, including the rotated gable ends.
    p.beam(t*center, (t.basis*size).abs(), tint, style)

static func house(bank, at: Vector3, width: float, depth: float, facing_east: bool, white: bool) -> void:
    var p = bank._patch(at)
    p.wall_origin=at.y
    var t := Transform3D(EAST if facing_east else Basis.IDENTITY, at)
    var x := width*.5
    var z := depth*.5
    bank.contacts.stamp(at,Vector2(z,x) if facing_east else Vector2(x,z),1.45,.41)
    var reach := z+(.62 if white else .45)
    var eave := 3.1 if white else 2.45
    var peak := 4.55 if white else 3.48
    var ridge := peak-.15
    var edge := eave-.04
    var wall := lerpf(ridge, edge, z/reach)-.09
    var foot := .26 if white else .16
    var plaster := Color("e6e0cd") if white else Color("a07149")
    var finish := LIME if white else WOOD
    _box(p,t,Vector3(0,foot*.5-.11,0),Vector3(width+.28,foot+.22,depth+.28),Color("78776d"),STONE)
    # Keep the original footprint and eaves. Build the outer 18 cm of each
    # wall in panels around the openings, so the side returns are visible.
    _box(p,t,Vector3(0,(wall+foot)*.5,0),Vector3(width-2.*RECESS,wall-foot,depth-2.*RECESS),plaster,finish)
    var door_width := width*.2 if white else 1.06
    var door_height := 2.32 if white else 1.95
    var door_x := 0. if white else -width*.19
    var openings: Array[Rect2] = [Rect2(door_x-door_width*.5,foot,door_width,door_height)]
    if white:
        for bay in [-.8,-.4,.4,.8]:
            openings.append(Rect2(x*bay-width*.0775,.93,width*.155,1.46))
    else:
        openings.append(Rect2(width*.21-.455,1.005,.91,.81))
    var front := t.translated_local(Vector3(0,0,z))
    _wall(p,front,x,foot,wall,plaster,finish,openings)
    _box(p,t,Vector3(0,(wall+foot)*.5,-z+RECESS*.5),Vector3(width,wall-foot,RECESS),plaster,finish)
    for signum in [-1.,1.]:
        var s: float = signum
        var end := t*Transform3D(EAST if s>0. else EAST.transposed(),Vector3(x*s,0,0))
        var side_windows: Array[Rect2] = []
        if white: side_windows.append(Rect2(-.24*z-.44,1.11,.88,.88))
        _wall(p,end,z-RECESS,foot,wall,plaster,finish,side_windows)
        p.triangle(end*Vector3(-z,wall,0),end*Vector3(0,ridge-.09,0),
            end*Vector3(z,wall,0),plaster,finish,end.basis.z)
        _box(p,end,Vector3(0,wall-.15,.025),Vector3(depth+.14,.17,.13),TIMBER)
        if white:
            _window(p,end,0.,wall+.31,.54,.54,false,false)
            _window(p,end,-.24*z,1.55,.88,.88,false)
        _box(p,t,Vector3(0,wall-.15,z*s),Vector3(width+.21,.21,.21),TIMBER)
        _box(p,t,Vector3(0,wall-.29,(z+.02)*s),Vector3(width,.076,.098),SHADE)
        _box(p,t,Vector3(0,foot+.06,z*s),Vector3(width+.09,.12,.12),TIMBER)
        for column in [-1.,1.]:
            var cx: float = x*column
            _post(p,t,Vector3(cx,foot,z*s),wall-foot,.19)
            if white: _post(p,t,Vector3(cx*.6,foot,z*s),wall-foot,.14)
    _door(p,front,door_x,foot,door_width,door_height,2 if white else 1)
    for aperture in openings:
        if is_equal_approx(aperture.position.y,foot): continue
        var mid := aperture.get_center()
        _window(p,front,mid.x,mid.y,aperture.size.x,aperture.size.y,true)
    _roof(p,t,x+.1,z,reach,ridge,edge)
    p.wall_origin=INF

static func _wall(p,t:Transform3D,x:float,foot:float,top:float,tint:Color,style:int,openings:Array[Rect2]) -> void:
    var left := -x
    openings.sort_custom(func(a: Rect2,b: Rect2) -> bool: return a.position.x<b.position.x)
    for cut in openings:
        var gap := cut.position.x-left
        if gap>.001:
            _box(p,t,Vector3(left+gap*.5,(top+foot)*.5,-RECESS*.5),Vector3(gap,top-foot,RECESS),tint,style)
        for span in [Vector2(foot,cut.position.y),Vector2(cut.end.y,top)]:
            if span.y-span.x>.001:
                _box(p,t,Vector3(cut.get_center().x,(span.y+span.x)*.5,-RECESS*.5),
                    Vector3(cut.size.x,span.y-span.x,RECESS),tint,style)
        left=cut.end.x
    if left<x:
        _box(p,t,Vector3((left+x)*.5,(top+foot)*.5,-RECESS*.5),Vector3(x-left,top-foot,RECESS),tint,style)

static func _post(p,t:Transform3D,base:Vector3,h:float,width:float) -> void:
    _box(p,t,base+Vector3.UP*h*.5,Vector3(width,h,width),TIMBER)
    _box(p,t,base+Vector3.UP*.087,Vector3(width+.075,.174,width+.075),Color("6a685d"),STONE)
    _box(p,t,base+Vector3.UP*.203,Vector3(width+.045,.058,width+.045),Color("a9a48d"),STONE)

static func _door(p, t: Transform3D, x: float, foot: float, w: float, h: float, leaves: int) -> void:
    var frame := t.translated_local(Vector3(x,foot+h*.5,0))
    _box(p,frame,Vector3(0,0,.023-RECESS),Vector3(w,h,.055),SHADE)
    for s in [-1.,1.]:
        _box(p,frame,Vector3((w+.12)*.5*s,0,-.042),Vector3(.14,h+.02,.231),TIMBER)
        _box(p,frame,Vector3(0,h*.5*s,-.038),Vector3(w+.32,.135,.236),TIMBER)
    var span := w/leaves
    for i in leaves:
        var mid := (i+.5)*span-w*.5
        for j in 5:
            var shade := Color("805035").darkened(.043*((j+2*i)%3))
            _box(p,frame,Vector3(mid+span*(j-2)*.192,0,.069-RECESS),Vector3(span*.186,h-.09,.054),shade)
        for level in [-.36,.32]:
            _box(p,frame,Vector3(mid,h*level,.106-RECESS),Vector3(span*.967,.115,.056),TIMBER)

static func _window(p, t: Transform3D, x: float, y: float, w: float, h: float, grid: bool, inset:=true) -> void:
    var frame := t.translated_local(Vector3(x,y,0))
    var sash := frame.translated_local(Vector3.FORWARD*RECESS) if inset else frame
    _box(p,sash,Vector3(0,0,.021),Vector3(w,h,.048),SHADE)
    for s in [-1.,1.]:
        _box(p,frame,Vector3(w*.5*s,0,-.036),Vector3(.084,h,.218),TIMBER)
        _box(p,frame,Vector3(0,h*.5*s,-.031),Vector3(w+.12,.092,.23),TIMBER)
    if not grid: return
    var cols := maxi(3,roundi(w/.24))
    var rows := maxi(2,roundi(h/.28))
    for i in range(1,cols):
        _box(p,sash,Vector3(w*(float(i)/cols-.5),0,.06),Vector3(.044,h,.054),SASH)
    for i in range(1,rows):
        _box(p,sash,Vector3(0,h*(float(i)/rows-.5),.064),Vector3(w,.044,.056),SASH)

# A solid sloping plank for the roof bed and for the projecting rafters.
static func _slope(p, top: Vector3, toe: Vector3, half_span: Vector3, thickness: float, tint: Color, style: int) -> void:
    var drop := Vector3.DOWN*thickness
    var u := half_span.normalized()
    var outward := (toe-top).slide(Vector3.UP).normalized()
    p.panel(top-half_span,top+half_span,toe+half_span,toe-half_span,tint,style)
    p.panel(top-half_span+drop,top+half_span+drop,toe+half_span+drop,toe-half_span+drop,tint.darkened(.26),style)
    p.panel(toe-half_span,toe+half_span,toe+half_span+drop,toe-half_span+drop,tint,style,outward)
    for s in [-1.,1.]:
        var offset: Vector3 = half_span*s
        p.panel(top+offset,toe+offset,toe+offset+drop,top+offset+drop,tint,style,u*s)

static func _roof(p, t: Transform3D, x: float, z: float, reach: float, ridge: float, edge: float) -> void:
    var u := t.basis.x
    var top := t*Vector3(0,ridge,0)
    var count := roundi((2.*x-.16)/.19)
    var stride := (2.*x-.16)/count
    for signum in [-1.,1.]:
        var outward: Vector3 = t.basis.z*signum
        var toe := t.origin+outward*reach+Vector3.UP*edge
        _slope(p,top,toe,u*x,.105,SLATE,TILE)
        var fascia := toe+outward*.008-Vector3.UP*.093
        var drop := Vector3.DOWN*.043
        p.panel(fascia-u*x,fascia+u*x,fascia+u*x+drop,fascia-u*x+drop,Color("222630"),TILE,outward)
        var rows := roundi(reach/.31)
        for i in range(1,rows):
            var seam := top.lerp(toe,float(i)/rows)+Vector3.UP*.005
            var lip := (toe-top).normalized()*.024
            p.panel(seam-u*x,seam+u*x,seam+u*x+lip,seam-u*x+lip,SLATE.darkened(.29),TILE)
        for i in count+1:
            var shift := u*(stride*(i-count*.5))
            var tint := Color("586166").darkened(.035*((i*7)%5))
            _tile(p,top+shift,toe+shift,u,outward,tint)
            if i%2==0:
                var start := top.lerp(toe,(z-.09)/reach)+shift-Vector3.UP*.098
                var end := toe+shift+(top-toe)*(.085/reach)-Vector3.UP*.098
                _slope(p,start,end,u*.053,.115,TIMBER,WOOD)
    _box(p,t,Vector3(0,ridge+.046,0),Vector3(x*2.+.02,.208,.19),SLATE,TILE)

# Half-round cover tiles run down to round drip ends beyond the fascia.
static func _tile(p, top: Vector3, toe: Vector3, u: Vector3, outward: Vector3, tint: Color) -> void:
    var center := toe+outward*.024-Vector3.UP*.012
    var a := u*.062
    for i in range(1,9):
        var angle := i*TAU/8.
        var b := (u*cos(angle)+Vector3.UP*sin(angle))*.062
        if i<=4:
            p.panel(top+a,top+b,center+b,center+a,tint,TILE)
        p.triangle(center,center+a,center+b,tint.darkened(.14),TILE,outward)
        a=b

static func rack(bank, at: Vector3) -> void:
    var p = bank._patch(at)
    var wood := Color("92623c")
    bank.contacts.stamp(at,Vector2(.8,.8),.99,.23)
    for x in [-1.03,1.03]:
        for z in [-1.03,1.03]:
            bank.contacts.stamp(at+Vector3(x,0.,z),Vector2(.06,.06),.49,.55)
            p.beam(at+Vector3(x,.38,z),Vector3(.115,.98,.115),wood,WOOD)
        p.beam(at+Vector3(0,.79,x),Vector3(2.3,.13,.11),wood,WOOD)
        p.beam(at+Vector3(x,.42,0),Vector3(.065,.084,2.08),wood,WOOD)
    for col in range(-1,2):
        for side in [-.17,.17]:
            p.beam(at+Vector3(.73*col+side,.89,0),Vector3(.083,.085,2.3),wood,WOOD)
        for row in range(-1,2):
            _tray(p,at+Vector3(.73*col,.935,.73*row),col+row*3+4)

static func _tray(p, at: Vector3, index: int) -> void:
    var bamboo := Color("d5a461").darkened(.045*(index%3))
    var rim := Vector3.UP*.073
    var a := Vector3.RIGHT*.335
    for i in range(1,15):
        var b := Vector3.RIGHT.rotated(Vector3.UP,i*TAU/14.)*.335
        var out := (a+b).normalized()
        p.triangle(at,at+a,at+b,bamboo.darkened(.16),WOOD,Vector3.UP)
        p.panel(at+a,at+b,at+b+rim,at+a+rim,bamboo,WOOD,out)
        p.panel(at+a+rim,at+b+rim,at+b*.91+rim,at+a*.91+rim,bamboo.lightened(.12),WOOD,Vector3.UP)
        a=b
    for i in 9:
        var axis := Vector3.RIGHT.rotated(Vector3.UP,2.4*i+.89*index)
        var root := at+axis*(.035*(i%4))+Vector3.UP*.008
        var tip := root+axis*.15+Vector3.UP*(.025+.022*(i%3))
        var wing := axis.cross(Vector3.UP)*.049
        var green := Color("5f7136").lerp(Color("adb049"),float((index+i)%5)*.2)
        p.triangle(root-wing,root+wing,tip,green,7,Vector3.UP)
