extends RefCounted

# Coordinates in metres, measured from the middle of the threshold. +Z faces
# the path. Stone, glazed grey tiles and timber all use the bank's one mesh.
const STONE := 17
const TILE := 12
const WOOD := 5
const ASH := Color("bcb6a8")
const SAND := Color("d6ceba")
const SHADE := Color("827e75")
const SLATE := Color("47535a")
const RIDGE := Color("657175")
const BEAM := Color("4c3931")

static func build(bank, at: Vector3, scale_factor: float, inscribed: bool) -> void:
    var p = bank._patch(at)
    var start: int = p.vertices.size()
    for hand: int in [-1, 1]:
        _column(p, 3.0*hand, .534, 5.60)
        _column(p, 7.4*hand, .46, 6.0)
        _wing(p, hand)
    _tablet(p)
    _apron(p)
    _roof(p)
    # Bake just our own vertices. Other objects may already share this chunk.
    for i in range(start, p.vertices.size()):
        p.vertices[i] = at + p.vertices[i]*scale_factor
    if inscribed:
        var font := SystemFont.new()
        font.font_names = PackedStringArray(["KaiTi","STKaiti","LiSu","Kaiti SC","Noto Serif CJK TC","SimSun"])
        font.font_weight = 600
        var letters := Label3D.new()
        letters.name = "TangmenTablet"
        letters.font = font
        letters.font_size = 192
        letters.pixel_size = scale_factor*1.31/192.0
        letters.text = "門 唐"
        letters.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        letters.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        letters.position = at + Vector3(0, 7.1, .228)*scale_factor
        letters.outline_size = 3
        letters.outline_modulate = Color("652b20")
        letters.shaded = false
        letters.modulate = Color("602c21")
        letters.double_sided = false
        letters.no_depth_test = false
        letters.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        bank.add_child(letters)
        bank.buildings.inscriptions.append(letters)

static func _column(p, x: float, width: float, top: float) -> void:
    # The front courses project beyond the square shafts toward the path.
    p.beam(Vector3(x,.09,.22), Vector3(width+.56,.20,1.88), SHADE, STONE)
    p.beam(Vector3(x,.275,.14), Vector3(width+.43,.17,1.47), ASH, STONE)
    p.beam(Vector3(x,.52,.05), Vector3(width+.24,.32,1.02), ASH.darkened(.07), STONE)
    p.beam(Vector3(x,.75,0), Vector3(width+.33,.14,.98), SAND, STONE)
    p.beam(Vector3(x,.87,0), Vector3(width+.11,.10,width+.11), SHADE, STONE)
    p.beam(Vector3(x,(top+.92)*.5,0), Vector3(width,top-.92,width), ASH, STONE)

static func _wing(p, side: int) -> void:
    # Two freestanding crosspieces. There is air between them, not a wall.
    var x := 5.2*side
    p.beam(Vector3(x,5.15,0), Vector3(4.83,.24,.40), ASH, STONE)
    p.beam(Vector3(x,5.94,0), Vector3(5.00,.31,.56), SAND, STONE)
    p.beam(Vector3(x,6.155,0), Vector3(5.08,.12,.61), SHADE, STONE)
    for offset: float in [3.3,7.4]:
        var end := offset*side
        p.beam(Vector3(end,6.31,0), Vector3(.66,.21,.73), ASH, STONE)
        p.beam(Vector3(end,6.50,0), Vector3(.84,.17,.94), SAND, STONE)
        p.beam(Vector3(end,6.69,.08), Vector3(.51,.23,1.53), BEAM, WOOD)
    p.beam(Vector3(x,6.92,.36), Vector3(5.1,.28,.29), BEAM, WOOD)
    p.beam(Vector3(x,7.15,-.37), Vector3(4.96,.70,.24), BEAM, WOOD)
    for edge: int in [-1,1]:
        var a := _point(side,1,edge,0.)
        var b := _point(side,1,edge,1.)
        p.panel(a,b,b+Vector3.DOWN*.16,a+Vector3.DOWN*.16,SLATE,TILE,Vector3.RIGHT*edge)
    _slope(p, side, 1, 10)

static func _tablet(p) -> void:
    const MID := Vector3(0,7.1,0)
    p.beam(MID+Vector3(0,0,-.205), Vector3(6,3,.57), ASH, STONE)
    # Each section gives half width, half height and depth of a mitred frame.
    # The two returns recess the actual writing face by 26 centimetres.
    var sections := PackedVector3Array([
        Vector3(3,1.5,.08), Vector3(3,1.5,.405), Vector3(2.93,1.43,.47),
        Vector3(2.39,1.20,.47), Vector3(2.28,1.12,.335), Vector3(2.17,1.05,.335),
        Vector3(2.11,1.01,.411), Vector3(1.80,.895,.411), Vector3(1.70,.825,.21)])
    var tones := PackedColorArray([ASH,SAND,ASH,SHADE,ASH,SAND,ASH,SHADE])
    for i in range(sections.size()-1):
        var a := sections[i]
        var b := sections[i+1]
        for side: int in [-1,1]:
            var edge := Vector3(side,1,1)
            var foot := Vector3(side,-1,1)
            var far_edge := Vector3(-side,side,1)
            var near_edge := Vector3(side,side,1)
            var outward := Vector3(side*(b.z-a.z),0,a.x-b.x).normalized()
            p.panel(MID+edge*a,MID+foot*a,MID+foot*b,MID+edge*b,tones[i],STONE,outward)
            var upper := Vector3(0,maxf(0,side*(b.z-a.z)),a.y-b.y).normalized()
            if upper==Vector3.ZERO: upper=Vector3.UP
            p.panel(MID+far_edge*a,MID+near_edge*a,MID+near_edge*b,MID+far_edge*b,tones[i],STONE,upper)
    p.panel(Vector3(-1.70,6.275,.21),Vector3(1.70,6.275,.21),
        Vector3(1.70,7.925,.21),Vector3(-1.70,7.925,.21),Color("e0d4b9"),STONE,Vector3.BACK)

static func _apron(p) -> void:
    for side: int in [-1,1]:
        var x := 2.86*side
        p.beam(Vector3(x,5.475,0),Vector3(.93,.25,1.12),SAND,STONE)
        p.beam(Vector3(x,5.176,0),Vector3(.72,.35,.87),ASH,STONE)
        p.beam(Vector3(x,4.94,0),Vector3(.64,.13,.70),SHADE,STONE)
    p.beam(Vector3(0,5.53,0),Vector3(4.87,.14,.89),ASH,STONE)
    p.beam(Vector3(0,5.24,0),Vector3(5.07,.44,.48),SHADE,STONE)
    # Seven pointed recesses, with a short, shaded stone return at each lip.
    var arch := PackedVector2Array([Vector2(-.35,5.02),Vector2(-.25,5.02),
        Vector2(-.225,5.119),Vector2(-.125,5.21),Vector2(-.053,5.256),
        Vector2(0,5.36),Vector2(.053,5.256),Vector2(.125,5.21),
        Vector2(.225,5.119),Vector2(.25,5.02),Vector2(.35,5.02)])
    for i in 7:
        var x := (i-3)*.7
        for j in range(arch.size()-1):
            var a := Vector3(x+arch[j].x,arch[j].y,.36)
            var b := Vector3(x+arch[j+1].x,arch[j+1].y,.36)
            p.panel(a,b,Vector3(b.x,5.46,.36),Vector3(a.x,5.46,.36),ASH,STONE,Vector3.BACK)
            p.panel(a,b,b+Vector3.FORWARD*.12,a+Vector3.FORWARD*.12,SHADE.darkened(.24),STONE,Vector3.BACK)

# u follows an eave from left to right. t follows an individual tile course
# from its round end cap to the high edge. The main hip narrows to a 4.8 m ridge.
static func _point(wing: int, face: int, u: float, t: float) -> Vector3:
    var lift := pow(absf(u),6.0)
    if wing!=0:
        return Vector3(5.52*wing+2.47*u,7.18+.16*lift+.50*t,.99-1.79*t)
    var y := 8.68+.37*lift*(1.-t) + .98*t*(.65+.35*t)
    return Vector3(u*lerpf(4.32,2.40,t),y,1.38*(1.-t)*face)

static func _slope(p, wing: int, face: int, count: int) -> void:
    var outward := Vector3.BACK*face
    var fascia := Vector3.DOWN*.105
    for i in count:
        var u := 2.*i/count-1.
        var next := 2.*(i+1)/count-1.
        var a := _point(wing,face,u,0.)
        var b := _point(wing,face,next,0.)
        p.panel(a,b,b+fascia,a+fascia,SLATE.darkened(.24),TILE,outward)
        # Keep a dark edge below the row of rounded drip tiles.
        var lip := fascia+outward*.007
        var rim := lip+Vector3.DOWN*.043
        p.panel(a+lip,b+lip,b+rim,a+rim,Color("232832"),TILE,outward)
        var shelf := fascia-outward*.15
        p.panel(a+shelf,b+shelf,b+shelf*1.84,a+shelf*1.84,BEAM,WOOD,outward)
        for j in 3:
            var c := _point(wing,face,u,(j+1)/3.)
            var d := _point(wing,face,next,(j+1)/3.)
            var normal := (b-a).cross(c-a).normalized()*face
            p.panel(a,b,d,c,SLATE.darkened(.07*(j%2)),TILE,normal)
            a=c
            b=d
        var axis := (u+next)*.5
        var head := _point(wing,face,axis,0.)
        var start := head+outward*.055
        for j in 3:
            var end := _point(wing,face,axis,(j+1)/3.)
            _barrel(p,start,end,.069,.069 if wing!=0 else .058)
            start=end
        _disc(p,head+outward*.073,outward)
        if i%2==0:
            p.beam(head+Vector3.DOWN*.173-outward*.45,Vector3(.125,.15,.81),BEAM,WOOD)

static func _barrel(p, a: Vector3, b: Vector3, r0: float, r1: float) -> void:
    var side := (a-b).cross(Vector3.UP).normalized()
    var up := side.cross(a-b).normalized()
    var v := side
    for j in 4:
        var angle := (j+1)*PI*.25
        var w := side*cos(angle)+up*sin(angle)
        p.panel(a+v*r0,b+v*r1,b+w*r1,a+w*r0,RIDGE,TILE,(v+w).normalized())
        v=w

static func _disc(p, center: Vector3, outward: Vector3) -> void:
    var tangent := Vector3.UP.cross(outward)
    var a := tangent
    for j in 10:
        var t := (j+1)*TAU*.1
        var b := tangent*cos(t)+Vector3.UP*sin(t)
        var lip := center+outward*.011
        p.panel(center+a*.093,center+b*.093,lip+b*.071,lip+a*.071,RIDGE.lightened(.12),TILE,outward)
        p.triangle(lip,lip+a*.071,lip+b*.071,SLATE,TILE,outward)
        a=b

static func _roof(p) -> void:
    p.beam(Vector3(0,8.61,0),Vector3(6.79,.21,.94),BEAM,WOOD)
    for face: int in [-1,1]:
        p.beam(Vector3(0,8.47,.73*face),Vector3(7.02,.19,.26),BEAM,WOOD)
        _slope(p,0,face,17)
    for side: int in [-1,1]:
        p.beam(Vector3(2.89*side,8.33,0),Vector3(.54,.19,1.84),BEAM,WOOD)
        # Close the hip end with the same profile as the two sloping fields.
        var a := _point(0,1,side,0.)
        var b := _point(0,-1,side,0.)
        var normal := Vector3(.38*side,.92,0).normalized()
        p.panel(a,b,b+Vector3.DOWN*.105,a+Vector3.DOWN*.105,SLATE,TILE,Vector3.RIGHT*side)
        for i in range(-5,6):
            var z := .24*i
            var limit := 1.-absf(z)/1.38
            var rib := Vector3(a.x,a.y,z)
            _disc(p,rib+Vector3.RIGHT*.061*side,Vector3.RIGHT*side)
            for k in 3:
                var t := minf(limit,(k+1)/3.)
                var end := _point(0,1,side,t)
                end.z=z
                _barrel(p,rib,end,.067,.067)
                rib=end
                if t>=limit: break
        for j in 3:
            var c := _point(0,1,side,(j+1)/3.)
            var d := _point(0,-1,side,(j+1)/3.)
            if j==2: p.triangle(a,b,c,SLATE,TILE,normal)
            else: p.panel(a,b,d,c,SLATE,TILE,normal)
            _barrel(p,a,c,.109,.109)
            _barrel(p,b,d,.109,.109)
            a=c
            b=d
        _cloud(p,side)
    p.beam(Vector3(0,9.73,0),Vector3(4.8,.25,.32),SLATE,TILE)
    p.beam(Vector3(0,9.90,0),Vector3(4.8,.11,.39),RIDGE,TILE)

static func _cloud(p, side: int) -> void:
    # A single curled end to the ridge. Use a solid profile so the silhouette
    # also reads from the orthographic overhead camera.
    var spiral := PackedVector2Array([Vector2(2.26,9.78),Vector2(2.56,9.82),
        Vector2(2.76,9.97),Vector2(2.80,10.16),Vector2(2.69,10.31),
        Vector2(2.50,10.34),Vector2(2.38,10.23),Vector2(2.41,10.10),Vector2(2.53,10.09)])
    var a := Vector3(2.26*side,9.65,.15)
    var b := Vector3(2.26*side,9.91,.15)
    var depth := Vector3.FORWARD*.30
    for i in range(1,spiral.size()):
        var tangent := (spiral[mini(i+1,spiral.size()-1)]-spiral[i-1]).normalized()
        var width := lerpf(.13,.051,i/8.)
        var point := Vector3(spiral[i].x*side,spiral[i].y,.15)
        var offset := Vector3(-tangent.y*side,tangent.x,0.)*width
        var c := point-offset
        var d := point+offset
        p.panel(a,b,d,c,RIDGE,TILE,Vector3.BACK)
        p.panel(a+depth,b+depth,d+depth,c+depth,RIDGE,TILE,Vector3.FORWARD)
        p.panel(a,c,c+depth,a+depth,SLATE,TILE)
        p.panel(b,d,d+depth,b+depth,RIDGE,TILE)
        a=c
        b=d
    p.panel(a,b,b+depth,a+depth,SLATE,TILE)
