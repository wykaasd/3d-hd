extends RefCounted

# The stone beds and treads occupy exactly the same rectangles as the
# collision surfaces. Leave the original pavilion and the east bridge intact.
const BEDS := [
    Rect2(34.5,7.5,9.,18.), Rect2(58.5,13.5,9.,12.),
    Rect2(43.5,19.5,15.,4.5),
    Rect2(43.5,24.,3.,1.5), Rect2(55.5,24.,3.,1.5)
]
const STAIR := Rect2(46.5,24.,9.,3.)
const LANDING := Rect2(46.5,27.,9.,1.5)
const POST := Color("863823")
const INK := Color("3a201b")
const ASH := Color("918877")
const GOLD := Color("d09a44")
const SLATE := Color("485263")
const COURT := 4.8
const WOOD := 5
const STONE := 17

static func floors() -> Array:
    var shapes := []
    for area: Rect2 in BEDS+[STAIR,LANDING]:
        var slab := {"x":area.position.x,"X":area.end.x,"z":area.position.y,"Z":area.end.y,
            "y":COURT,"thickness":.45,"axis":""}
        if area==LANDING: slab.y=2.4
        if area==STAIR:
            slab.axis="z"
            slab.end=2.4
        shapes.append(slab)
    shapes.append({"x":31.5,"X":34.5,"z":22.5,"Z":25.5,"y":2.4,"end":4.8,"axis":"x","thickness":.48})
    shapes.append({"x":10.5,"X":22.5,"z":21.,"Z":24.,"y":4.8,"end":2.4,"axis":"z","thickness":.42})
    shapes.append({"x":10.5,"X":22.5,"z":19.5,"Z":21.,"y":4.8,"axis":"","thickness":.42})
    return shapes

static func open_lane(shape: Dictionary) -> bool:
    var label: String=shape.get("name","")
    var mid := Vector2((shape.x+shape.X)*.5,(shape.z+shape.Z)*.5)
    if label in ["笋头望柱","横栏"]:
        if absf(mid.y-13.32)<.1 and mid.x>=58.5 and mid.x<67.5: return true
        return (absf(mid.y-19.26)<.1 and absf(mid.x-51.)<7.) or (absf(mid.y-28.77)<.1 and absf(mid.x-51.)<4.62)
    if label in ["慈竹","剑叶","竹节","竹林·直竿","竹林·节","竹梢·披针叶"]:
        return Rect2(10.,18.,13.,7.).has_point(mid) or Rect2(33.6,6.5,34.8,19.7).has_point(mid) or STAIR.grow(1.).has_point(mid) or Rect2(30.7,21.8,4.,4.4).has_point(mid)
    return false

static func footprints() -> Array:
    var shapes := []
    # Bell, rack, training poles and standards are between the grid lanes.
    for item in [[37.5,10.5,.86],[64.5,16.5,.94],[64.5,19.5,.94],[48.92,23.33,.19],[53.08,23.33,.19],
                 [40.5,16.5,.32],[40.5,19.5,.32],[40.5,22.5,.32]]:
        shapes.append({"x":item[0]-item[2],"X":item[0]+item[2],"z":item[1]-item[2],"Z":item[1]+item[2],
            "y":4.78,"top":6.98})
    return shapes

static func build(bank) -> void:
    for area: Rect2 in BEDS+[LANDING]:
        var y:=2.4 if area==LANDING else COURT
        var p:=Vector3(area.get_center().x,y,area.get_center().y)
        var patch=bank._patch(p)
        patch.beam(p-Vector3.UP*.24,Vector3(area.size.x,.48,area.size.y),Color("87857b"),0)
    var steps=bank._patch(Vector3(51,3.6,25.5))
    for i in 12:
        var height:=2.4+(i+.5)*.2
        var centre:=Vector3(51.,height,26.875-.25*i)
        steps.beam(centre-Vector3.UP*.22,Vector3(9.,.44,.25),ASH,STONE)
        steps.beam(centre+Vector3(0.,-.032,.12),Vector3(9.,.061,.044),Color("c6b78b"),STONE)
    for x in [46.39,55.61]:
        for i in 6:
            steps.beam(Vector3(x,2.88+i*.4,26.75-i*.5),Vector3(.26,.68,.5),ASH,STONE)
    # After opening the centre bay, the rail resumes on both sides.
    for x in [40.7,61.76]:
        var p=bank._patch(Vector3(x,3.,28.77))
        for y in [2.7,3.10]:
            p.beam(Vector3(x,y,28.77),Vector3(11.93,.088,.12),INK)

    for y in [5.1,5.5]:
        bank._patch(Vector3(70.,y,13.)).beam(Vector3(70.45,y,13.32),Vector3(5.89,.08,.115),INK)
    var west=bank._patch(Vector3(33.,3.6,24.))
    for i in 12:
        var step:=Vector3(31.625+i*.25,2.5+i*.2,24.)
        west.beam(step-Vector3.UP*.21,Vector3(.25,.42,3.),ASH,STONE)
        west.beam(step+Vector3(-.12,-.032,0.),Vector3(.04,.064,3.),Color("baa985"),STONE)
    for slab in [[51.,7.24,-3.3,29.,10.2],[51.,4.78,4.25,29.,6.46],
            [34.45,5.64,3.2,8.,7.2],[67.55,5.64,3.2,8.,7.2],
            [16.5,4.80,15.1,21.,8.8],[2.62,3.56,19.2,6.45,6.42],
            [30.28,3.56,19.2,6.45,6.42],[1.29,2.4,33.8,6.73,11.72]]:
        var top:=Vector3(slab[0],slab[1],slab[2])
        var height:=top.y+4.32
        var plinth=bank._patch(top)
        plinth.beam(top-Vector3.UP*height*.5,Vector3(slab[3],height,slab[4]),Color("726958"),11)
        plinth.beam(top-Vector3.UP*.11,Vector3(slab[3]+.42,.21,slab[4]+.34),ASH,STONE)

    var hall=bank._patch(Vector3(16.5,4.8,21.))
    hall.beam(Vector3(16.5,4.57,20.25),Vector3(12.,.46,1.5),ASH,0)
    for i in 12:
        var p:=Vector3(16.5,2.5+.2*i,23.875-.25*i)
        hall.beam(p-Vector3.UP*.36,Vector3(12.,.72,.25),ASH,STONE)
        hall.beam(p+Vector3(0,-.032,.12),Vector3(12.,.064,.044),Color("c6b78b"),STONE)
        for dx in [-1.,1.]:
            hall.beam(p+Vector3(6.12*dx,.04,0.),Vector3(.26,.48,.25),ASH,STONE)
    for pos in [Vector3(64.5,4.8,16.5),Vector3(64.5,4.8,19.5)]:
        _arms(bank,pos)
    for z in [16.5,19.5,22.5]:
        var at:=Vector3(40.5,4.8,z)
        var pad=bank._patch(at)
        pad.beam(at+Vector3.UP*.15,Vector3(.57,.3,.58),ASH,STONE)
        pad.beam(at+Vector3.UP*1.07,Vector3(.34,1.76,.35),Color("a5522a"))
        for y in [.54,1.65,1.83]:
            pad.beam(at+Vector3.UP*y,Vector3(.37,.1,.38),INK)
        for y in [.86,1.35]:
            pad.beam(at+Vector3(.24,y,0.),Vector3(.83,.145,.145),Color("c67d42"))
        pad.beam(at+Vector3(0.,1.16,0.),Vector3(.145,.145,1.12),POST)
        bank.contacts.stamp(at,Vector2(.42,.42),.76,.39)
    _inlay(bank)
    _gate(bank)

static func _arms(bank,at:Vector3) -> void:
    var rack=bank._patch(at)
    for signum in [-1.,1.]:
        var end:Vector3=at+Vector3(.86*signum,0,0)
        rack.beam(end+Vector3.UP*.09,Vector3(.19,.18,.86),INK)
        rack.beam(end+Vector3.UP*.7,Vector3(.127,1.4,.127),POST)
        rack.beam(end+Vector3.UP*1.43,Vector3(.17,.15,.17),GOLD,6)
    for h in [.29,1.03]:
        rack.beam(at+Vector3.UP*h,Vector3(2.,.15,.16),INK)
        rack.beam(at+Vector3.UP*(h+.082),Vector3(2.,.045,.17),GOLD,6)
    for i in 5:
        var root:=at+Vector3((i-2)*.31,0.,.133)
        rack.beam(root+Vector3.UP*.85,Vector3(.067,1.7,.065),Color("873824"))
        rack.beam(root+Vector3.UP*1.59,Vector3(.11,.17,.1),Color("c73620"))
        rack.beam(root+Vector3.UP*1.72,Vector3(.19,.066,.095),GOLD,6)
        var tip:=root+Vector3.UP*1.73
        rack.triangle(tip-Vector3.RIGHT*.075,tip+Vector3.RIGHT*.075,tip+Vector3.UP*.38,Color("c4dcdc"),17,Vector3.BACK)
    bank.contacts.stamp(at,Vector2(.94,.4),.87,.42)

static func _inlay(bank) -> void:
    var c:=Vector3(51,4.815,18.)
    var p=bank._patch(c)
    # Eight facets form the inlaid practice circle. No emissive spell here.
    for band in [[3.67,3.83,INK],[3.33,3.52,Color("b8914c")],[3.12,3.22,INK],[1.13,1.27,Color("8e693e")]]:
        for i in 8:
            var a:=Vector3.RIGHT.rotated(Vector3.UP,(i+.5)*TAU/8.)
            var b:=a.rotated(Vector3.UP,TAU/8.)
            p.panel(c+a*band[0],c+a*band[1],c+b*band[1],c+b*band[0],band[2],STONE,Vector3.UP)
    for x in [42.,60.]:
        for z in [14.1,22.7]:
            var at:=Vector3(x,4.815,z)
            p.beam(at,Vector3(7.1,.018,.084),INK,STONE)
            for dx in [-3.43,3.43]:
                p.beam(at+Vector3(dx,0,.077),Vector3(.17,.02,.26),GOLD,STONE)
    for x in [34.72,67.28]:
        var fence=bank._patch(Vector3(x,4.8,18.))
        for i in 5:
            var at:=Vector3(x,4.8,13.72+2.18*i)
            fence.beam(at+Vector3.UP*.5,Vector3(.18,1.,.18),INK)
            fence.beam(at+Vector3.UP*1.,Vector3(.225,.12,.225),GOLD,6)
        for y in [5.11,5.56]:
            fence.beam(Vector3(x,y,18.08),Vector3(.14,.115,8.87),POST)

static func _gate(bank) -> void:
    var threshold:=Vector3(7.5,0.,52.5)
    var p=bank._patch(threshold)
    for s in [-1.,1.]:
        var lamp:=threshold+Vector3(2.65*s,4.22,.47)
        p.beam(lamp+Vector3.UP*.43,Vector3(.055,.49,.071),INK)
        bank._lantern(p,lamp,.78)
        bank.lantern_lights.append(lamp+Vector3.BACK*.16)
        var edge:=threshold+Vector3(4.9*s,3.22,.27)
        p.beam(edge+Vector3.UP*1.77,Vector3(1.53,.094,.12),INK)
        p.beam(edge,Vector3(1.15,3.48,.067),Color("183e41"))
        for dx in [-.48,.48]: p.beam(edge+Vector3(dx,0,.047),Vector3(.05,3.48,.034),GOLD,6)
        for y in [-1.61,-1.46,1.55]: p.beam(edge+Vector3(0,y,.047),Vector3(.99,.051,.034),GOLD,6)
        var crest:=edge+Vector3(0.,.48,.066)
        for i in 4:
            var a:=Vector3.UP.rotated(Vector3.BACK,PI*.5*i)
            var b:=a.rotated(Vector3.BACK,PI*.5)
            p.panel(crest+a*.28,crest+a*.39,crest+b*.39,crest+b*.28,GOLD,6,Vector3.BACK)
        p.beam(crest,Vector3(.12,.12,.022),GOLD,6)
        for dx in [-.18,.0,.18]:
            p.beam(edge+Vector3(dx,-.42,.062),Vector3(.047,.62-absf(dx),.023),GOLD,6)
