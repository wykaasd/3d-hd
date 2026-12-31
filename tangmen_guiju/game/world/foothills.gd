extends RefCounted

const Gate = preload("res://world/stone_gate.gd")
const Grounds = preload("res://world/grounds.gd")
const Court = preload("res://world/hermitage.gd")
var rng := RandomNumberGenerator.new()
var bank

func build(banks) -> void:
    bank=banks
    preload("res://world/valley_road.gd").build(bank)
    rng.seed=778907
    if bank.land.number==1: _pass()
    else: _valley()

func _pass() -> void:
    Gate.build(bank,Grounds.GATE,1.,true)
    preload("res://world/court.gd").build(bank)
    _banner(Grounds.STANDARD)
    var notice:=Label3D.new()
    notice.text="招\n帖"
    var brush:=SystemFont.new()
    brush.font_names=PackedStringArray(["KaiTi","STKaiti","Noto Serif CJK SC","SimSun"])
    notice.font=brush
    notice.font_size=56
    notice.pixel_size=.0077
    notice.modulate=Color("512319")
    notice.outline_modulate=Color("5c2b1e")
    notice.outline_size=1
    notice.position=Vector3(4.78,1.04,59.37)
    bank._patch(notice.position).beam(Vector3(4.78,1.04,59.23),Vector3(.5,1.12,.035),Color("ede2ba"),13)
    bank.add_child(notice)
    bank.buildings.inscriptions.append(notice)
    var opening:=Grounds.PASSAGE
    var patch=bank._patch(Grounds.GATE)
    patch.beam(Vector3(7.5,-.16,51.),Vector3(opening.X-opening.x,.32,opening.Z-opening.z),Color.WHITE,14)
    # Continue the dirt track around the piers and towards the camera.
    for i in 66:
        var side: float = -1. if i%2 else 1.
        var p:=Vector3(7.5+side*rng.randf_range(5.9,10.3),-.08,rng.randf_range(47.,68.))
        if p.z<53. and p.x>11.:continue
        bank._tufts(p,rng.randf_range(.59,1.48),12)
        if i%3==0: bank._rock(p+Vector3.UP*rng.randf_range(.06,.66),rng.randf_range(.54,1.35),.76)
    for plot in [[-6.,1.3,47.,64.,-.14,26],[14.6,22.,53.9,65.,-.14,21],[-2.,4.,24.,46.,-.76,22],[6.,10.,46.94,49.,-.16,6],[3.,6.,19.,22.,-.8,5],[26.,29.,18.,21.,-.8,4],[69.,73.,4.,19.,-.66,12],[89.,94.,6.,24.,-.27,14]]:
        _grove(plot)
    for i in 14:
        var p:=Vector3(rng.randf_range(3.2,10.6),rng.randf_range(.21,1.88),rng.randf_range(46.5,48.7))
        bank._rock(p,1.38,.84)
        bank._tufts(p,.76,11)
    # The route bends to the east behind the portal. Sloping shoulders
    # hide the seam below the higher registration square.
    for i in 31:
        var p:=Vector3(rng.randf_range(1.,10.79),rng.randf_range(-.1,.37),rng.randf_range(47.8,48.85))
        bank._tufts(p,rng.randf_range(.55,1.24),16)
    for i in 124:
        var x:=rng.randf_range(-7.,.53) if i%2 else rng.randf_range(14.,22.4)
        var p:=Vector3(x,-.02,rng.randf_range(56.,72.))
        bank._tufts(p,rng.randf_range(.7,1.51),13)
    _stones(Vector3(7.5,0.,52.7))
    _stones(Vector3(81,4.8,6.1))

func _valley() -> void:
    preload("res://world/moon_gate.gd").build(bank)
    for row in Grounds.HOMES: Court.house(bank,row[0],row[1],row[2],row[3],row[4])
    for row in [
            [Vector3(69,4.8,1),11.7,6.,false,true],
            [Vector3(90.37,4.8,9),9.5,6.4,true,false],
            [Vector3(72,2.4,22.43),11.86,5.59,false,true],
            [Vector3(38.,2.4,4.8),6.48,5.59,false,false],
            [Vector3(11.8,0.,39.3),6.28,3.65,false,false],
            [Vector3(27.45,0.,41.),5.34,3.5,true,false]]:
        Court.house(bank,row[0],row[1],row[2],row[3],row[4])
        var at: Vector3=row[0]
        var depth: float=at.y-bank.floor_y+.02
        var size:=Vector3(row[2],depth,row[1]) if row[3] else Vector3(row[1],depth,row[2])
        bank._patch(at).beam(at-Vector3.UP*depth*.5,size,Color("746f64"),4)
    for p in [Vector3(42.,0.,39.),Vector3(54.,0.,45.)]:
        bank._patch(p).beam(p-Vector3.UP*.46,Vector3(3.02,.919,3.02),Color.WHITE,14)
    Court.rack(bank,Vector3(42.,0.,39.))
    Court.rack(bank,Vector3(54.,0.,45.))
    for plot in [[30.95,31.98,37.,50.,-.11,10],[25.,33.,54.1,56.5,-.14,8],[34.68,36.7,19.,30.,-.47,12],[37.5,43.4,31.72,32.4,-.02,6],[50.,56.,31.68,32.4,-.1,7],[58.,62.,18.,27.,-.85,17],[18.,27.3,7.,10.45,1.1,14],[1.,7.,12.,34.,-.3,10],[62.,84.,-4.,-2.7,2.,14]]:
        _grove(plot)
    for i in 34:
        var x:=rng.randf_range(49.5,58.)
        var z:=rng.randf_range(49.84,51.03)
        if i>=18:
            x=rng.randf_range(55.65,57.1)
            z=rng.randf_range(43.92,49.8)
        var p:=Vector3(x,rng.randf_range(-.42,.42),z)
        bank._rock(p,rng.randf_range(.57,1.26),rng.randf_range(.6,1.47))
        if i%3==0: bank._tufts(p,.68,11)
    for i in 41:
        var p:=Vector3(rng.randf_range(29.,42.),rng.randf_range(-.32,.28),rng.randf_range(49.74,51.27))
        bank._rock(p,.86,.87)
        bank._tufts(p,.46,12)
    # Keep the usable lane along the front of the herb beds clear.
    for x in [10.5,16.5,22.5,28.5]:
        for z in [13.49,28.5]:
            for i in 16:
                var p:=Vector3(x+rng.randf_range(-.41,.41),.1,z+rng.randf_range(-.88,.88))
                bank._tufts(p,rng.randf_range(.35,.88),10)
    _stones(Vector3(45.,0.,48.8))
    # Fracture the shoreline where the stream rounds the long house.
    for i in 28:
        var t:=i/27.
        var p:=Vector3(29.+8.6*t,rng.randf_range(-.25,.06),56.4-t*6.+.52*sin(12.9*t))
        bank._rock(p,rng.randf_range(.93,1.84),rng.randf_range(1.14,2.12))
        if i%2: bank._tufts(p+Vector3.UP*.03,rng.randf_range(.73,1.37),13)
    for i in 8:
        var p:=Vector3(49.83+rng.randf_range(.23,.82),rng.randf_range(-.41,-.08),55.72+i*.83)
        bank._rock(p,rng.randf_range(.62,1.34),.87)
        bank._tufts(p,.54,9)

func _stones(origin: Vector3) -> void:
    var patch=bank._patch(origin)
    for slab in [[-.19,-.71,1.03,.59],[.31,0.,1.25,.61],[-.22,.68,1.06,.53],[.13,1.34,.91,.47]]:
        var centre:=origin+Vector3(slab[0],-.058,slab[1])
        patch.beam(centre,Vector3(slab[2],.143,slab[3]),Color("ada592"),17)

func _grove(plot: Array) -> void:
    for i in plot[5]:
        var root:=Vector3(rng.randf_range(plot[0],plot[1]),plot[4],rng.randf_range(plot[2],plot[3]))
        var layout=preload("res://world/layout.gd")
        if layout.corridor(root+layout.origin(bank.land.number),2.38):continue
        var patch=bank._patch(root)
        var height:=rng.randf_range(6.2,13.8)
        var sway:=Vector3(rng.randf_range(-1.5,1.5),height,rng.randf_range(-.81,.81))
        var bark:=Color("475d34").lerp(Color("97a65a"),rng.randf())
        var width:=rng.randf_range(.053,.103)
        var nodes:=ceili(height/.87)
        for step in nodes:
            var f:=float(step)/nodes
            var p:=root+sway*f
            var q:=p+sway/nodes
            var r:=width*(1.-.48*f)
            for j in 5:
                var a:=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/5.)
                var b:=Vector3.RIGHT.rotated(Vector3.UP,(j+1)*TAU/5.)
                var normal:=(a+b).normalized()
                patch.panel(p+a*r,p+b*r,q+b*r,q+a*r,bark,15,normal)
                var ring:=Vector3.UP*.039
                patch.panel(p+a*r*1.17,p+b*r*1.17,p+b*r*1.17+ring,p+a*r*1.17+ring,bark.lightened(.25),15,normal)
            if f>.42 or (f>.18 and rng.randf()>.71):
                var dir:=Vector3.RIGHT.rotated(Vector3.UP,step*2.32+float(i))
                _spray(patch,p,dir,rng.randf_range(.74,1.87),bark)
        bank._tufts(root,.69,8)

func _spray(patch,p: Vector3,dir: Vector3,length: float,tint: Color) -> void:
    # At the lip of the waterfall, keep the bamboo on the rock side.
    # A twig seen end-on still needs a visible link back to its stalk.
    if p.z<10. and p.x>25. and p.x<29. and bank.land.number==2:
        dir=Vector3(-maxf(.52,absf(dir.x)),0.,dir.z).normalized()
    elif absf(dir.x)<.37:
        dir=Vector3(.55 if dir.x>0. else -.55,0.,dir.z).normalized()
    if bank.land.number==1 and p.x>86. and absf(p.z-21.)<4.:
        # The approach to the eastern ridge is a two-way patrol path.
        dir.z=absf(dir.z)*signf(p.z-21.)
    var side:=dir.cross(Vector3.UP)
    var end:=p+(dir+Vector3.UP*.46)*length
    var mid:=p.lerp(end,.54)+Vector3.UP*.19
    patch.panel(p-Vector3.UP*.034,mid-Vector3.UP*.02,mid+Vector3.UP*.02,p+Vector3.UP*.034,tint,15,Vector3.UP)
    patch.triangle(mid-Vector3.UP*.025,end,mid+Vector3.UP*.025,tint,15,Vector3.UP)
    patch.panel(p-side*.034,mid-side*.021,mid+side*.021,p+side*.034,tint,15,Vector3.UP)
    patch.triangle(mid-side*.021,end,mid+side*.021,tint,15,Vector3.UP)
    for j in 15:
        var u:=rng.randf_range(-.27,1.)
        var a:=mid.lerp(end,u) if u>=0. else mid.lerp(p,-u)
        var roll:=rng.randf_range(-1.38,1.38)
        var shoot:=(dir*cos(roll)+side*sin(roll))*length*rng.randf_range(.26,.62)
        var y:=Vector3.UP*length*rng.randf_range(.08,.36)
        var across:=shoot.cross(Vector3.UP)*.132
        var tip:=a+shoot-y
        var rib:=a+shoot*.41-Vector3.UP*(y.y*.23-.09)
        var leaf:=Color("345534").lerp(Color("a2b94d"),rng.randf()*.89)
        var normal:=(Vector3.UP+shoot).normalized()
        patch.triangle(a,rib-across,rib+across,leaf.darkened(.21),7,normal)
        # Pin the base of the leaf while letting its tip catch the wind.
        patch.uv[patch.uv.size()-3]=Vector2(7.,-1.)
        patch.triangle(rib+across,tip,rib-across,leaf,7,normal)

# The cliff marker uses a black crossbar, a forked tip and a long pale field.
func _banner(origin: Vector3) -> void:
    var p=bank._patch(origin)
    var ebony:=Color("2a2725")
    var silver:=Color("d7d4ca")
    var up:=Vector3.UP
    var front:=Vector3.BACK
    p.beam(origin+up*3.,Vector3(.097,6.1,.097),ebony)
    p.beam(origin+up*4.92,Vector3(2.14,.08,.09),ebony)
    p.triangle(origin+Vector3(-.09,6.,0.),origin+up*6.68,origin+Vector3(.09,6.,0.),ebony,6,front)
    for side in [-1.,1.]:
        var dir:Vector3=Vector3.RIGHT*side
        p.triangle(origin+up*5.79,origin+dir*.28+up*6.22,origin+dir*.21+up*5.83,ebony,6,front)
        var a:=origin+up*5.93
        var b:=origin+up*4.92+dir*.82
        p.panel(a,b,b+dir*.032,a+dir*.032,ebony,5,front)
        p.beam(origin+up*4.5+dir*.95,Vector3(.043,.87,.045),ebony)
        p.beam(origin+up*3.32+dir*.677+front*.106,Vector3(.063,2.86,.021),ebony)
    for i in 6:
        p.beam(origin+up*4.875+Vector3((i-2.5)*.245,0.,.043),Vector3(.066,.206,.075),ebony)
    p.beam(origin+up*4.61+front*.12,Vector3(1.40,.35,.034),ebony)
    p.beam(origin+up*3.18+front*.102,Vector3(1.29,2.52,.019),silver,13)
    p.triangle(origin+Vector3(-.645,1.92,.102),origin+Vector3(0,1.53,.102),origin+Vector3(.645,1.92,.102),silver,13,front)
    var crest:=origin+up*3.33+front*.127
    for i in 32:
        var a:=up.rotated(front,TAU*i/32.)
        var b:=up.rotated(front,TAU*(i+1)/32.)
        p.panel(crest+a*.49,crest+b*.49,crest+b*.43,crest+a*.43,ebony,5,front)
    var glyph:=Label3D.new()
    glyph.text="唐"
    glyph.font_size=80
    glyph.pixel_size=.009
    glyph.outline_size=1
    glyph.modulate=ebony
    glyph.position=crest+front*.011
    bank.add_child(glyph)
    bank.buildings.inscriptions.append(glyph)
