extends Node2D
## 根据实地图的格网、楼层、坡梯和地标绘制底图。进入院落时绘制一次。
## 脚印、角色和可交互印记由 ink.gd 在同一坐标系逐帧绘制。
const Realm = preload("res://world/realm.gd")
const Terrain = preload("res://world/terrain.gd")
const Ground = preload("res://ui/scroll_ground.gdshader")
const INK := Color("193c38")
const PARCHMENT := Color("f7e7c1")
const ROUGE := Color("a3442e")
const GOLD := Color("d4a556")
const ROUTES := {
    1:["ABCDEFGIM","IJA","IKL","KH","BQ","CONP","FNH"],
    2:["AOJCDM","OBIF","IGH","EFB","FNJO","OKL","KM"],
    3:["ABDEFGHIJKL","CBN","DM","MK"],
    4:["ABCD","DFGHJ","EI","DEMNKL","IH"],
    5:["ABCFGDILKMN","EG","BHMJ"],
    6:["ABEFJG","CH","CF","GDI","JKLMN"],
}
var level: Terrain
var floor_nodes:Dictionary
var rng := RandomNumberGenerator.new()
var backing := ColorRect.new()
var pigment := ShaderMaterial.new()
var origin := Vector2.ZERO
var cell := Vector2.ONE
var region := 0
var points := {}
var roads: Array[PackedVector2Array] = []
var pine: Color
var leaf: Color

func _ready() -> void:
    backing.size = Vector2(1600.,900.)
    backing.show_behind_parent = true
    backing.mouse_filter = Control.MOUSE_FILTER_IGNORE
    pigment.shader=Ground
    backing.material=pigment
    add_child(backing)

func project(world: Vector3) -> Vector2:
    return origin+Vector2(world.x,world.z)*cell/3.

# The inner stair joins two parts of one district on the world grid.
# Both insets should show it even though it is outside the original floor.
static func stair_links(info:Dictionary,n:int) -> Array:
    var links:Array=info.stairs.duplicate()
    if n==6:links.append([info.points.J.cell,info.points.K.cell])
    return links

func prepare(terrain:Terrain,world:Realm) -> void:
    if region==terrain.number: return
    level=terrain
    region=terrain.number
    floor_nodes=level.positions.duplicate()
    var lower := Vector2.INF
    var upper := -Vector2.INF
    for node in floor_nodes.values():
        var grid:=Vector2(node.x,node.z)/3.
        lower=lower.min(grid)
        upper=upper.max(grid)
    var span:=upper-lower
    cell = Vector2(1.,.83)*minf(1092./(span.x+1.),615./((span.y+1.)*.83))
    origin = Vector2(640.,478.)-(upper+lower)*cell*.5
    points.clear()
    for key in level.anchors: points[key]=project(level.target(key))
    roads.clear()
    var highway:={}
    for letters in ROUTES[region]:
        for i in range(1,letters.length()):
            var a:String=letters[i-1]
            var b:String=letters[i]
            var ids:=level.graph.get_id_path(level.anchors[a],level.anchors[b])
            if ids.is_empty():
                var offset:=world.Layout.origin(region)
                var shared:=world.graph.get_id_path(world.anchors[str(region)+a],world.anchors[str(region)+b])
                for node in shared:
                    var pos:Vector3=world.positions[node]-offset
                    var tile:=world.grid(pos)
                    if not Rect2i(0,0,32,22).has_point(tile):continue
                    var k:=tile.y*32+tile.x
                    ids.append(k)
                    floor_nodes[k]=pos
            var line := PackedVector2Array()
            for j in ids.size():
                var id:=ids[j]
                highway[id]=true
                var at:Vector3=floor_nodes[id]
                if j>0 and at.distance_to(floor_nodes[ids[j-1]])>4.:
                    if line.size()>1:roads.append(line)
                    line.clear()
                line.append(project(at))
            if line.size()>1:roads.append(line)
    _smooth_roads()
    var mask:=Image.create_empty(32,22,false,Image.FORMAT_RG8)
    for id in floor_nodes:
        var p:Vector3=floor_nodes[id]
        mask.set_pixel(id%32,int(id/32),Color(clampf((p.y+2.4)/7.2,.3,1.),float(highway.has(id)),0.))
    # 主屋与偏房占地在寻路网里是留空的，不应被绘成水池。
    if region==2:
        for r in [Rect2i(11,13,2,4),Rect2i(13,12,2,2),Rect2i(17,12,2,2)]:
            mask.fill_rect(r,Color(.34,0,0))
    pigment.set_shader_parameter("cells",ImageTexture.create_from_image(mask))
    pigment.set_shader_parameter("origin",origin)
    pigment.set_shader_parameter("cell_px",cell)
    pigment.set_shader_parameter("district",region)
    pine = Color(["315340","2e5b4a","153e3c","79422b","34454b","363841"][region-1])
    leaf = Color(["799453","659254","497566","cd682c","587375","86403a"][region-1])
    queue_redraw()
    get_viewport().render_target_update_mode=SubViewport.UPDATE_ONCE

func _draw() -> void:
    if not level:return
    rng.seed=38445+region
    _ranges()
    _terraces()
    _roads()
    _coast()
    _district_details()
    _sites()
    _clouds()

func _path(points_:Array,col:Color,width:=1.) -> void:
    draw_polyline(PackedVector2Array(points_),col,width,true)

func _shape(points_:Array,col:Color) -> void:
    draw_colored_polygon(PackedVector2Array(points_),col)

func _wash(at:Vector2,rx:float,ry:float,tint:Color,count:=14) -> void:
    var ring:=PackedVector2Array()
    for i in count:
        var angle:=TAU*i/count
        ring.append(at+Vector2(cos(angle)*rx,sin(angle)*ry)*rng.randf_range(.82,1.14))
    draw_colored_polygon(ring,tint)

func _open(p:Vector2,r:float) -> bool:
    var at:=(p-origin)/cell
    var span:=ceili(r/cell.y+.5)
    for y in range(maxi(0,roundi(at.y)-span),mini(22,roundi(at.y)+span+1)):
        for x in range(maxi(0,roundi(at.x)-span),mini(32,roundi(at.x)+span+1)):
            if floor_nodes.has(y*32+x) and p.distance_to(origin+Vector2(x,y)*cell)<r+cell.x*.57: return false
    return true

func _ranges() -> void:
    # 远山仅落在留白处，保持层间道路、水道和照心阶可辨。
    for i in 119:
        var p:=Vector2(rng.randf_range(43.,1232.),rng.randf_range(184.,825.))
        if not _open(p,54.): continue
        var height:=rng.randf_range(34.,108.)
        if p.y<240.:height*=.6
        var strength:=.45 if region<4 else .24
        if region==1:strength=.54
        _peak(p,height,strength)
    for i in 320:
        var p:=Vector2(rng.randf_range(40.,1232.),rng.randf_range(141.,809.))
        if not _open(p,25.):continue
        var l:=rng.randf_range(5.,25.)
        var shade:=Color(INK,.14) if i%2 else Color(PARCHMENT,.66)
        draw_line(p,p+Vector2(l,.38),shade,rng.randf_range(.7,1.7),true)
        if i%4==1: draw_line(p+Vector2(l*.3,4),p+Vector2(l*1.2,4),shade,.82,true)

func _peak(p:Vector2,h:float,alpha:float) -> void:
    var width:=h*rng.randf_range(.39,.77)
    var top:=p+Vector2(rng.randf_range(-.29,.34)*width,-h)
    var ridge:=[p-Vector2(width,0.),p-Vector2(.57*width,h*.27),top+Vector2(-.28*width,h*.26),
        top+Vector2(-.17*width,h*.07),top,top+Vector2(.21*width,h*.15),
        top+Vector2(.37*width,h*.55),p+Vector2(width,0.)]
    var colors:=PackedColorArray()
    for v in ridge:
        colors.append(Color(Color("315757").lerp(Color("72908a"),rng.randf()),alpha*clampf((p.y-v.y)/h*1.36,0.,1.)))
    draw_polygon(PackedVector2Array(ridge),colors)
    _path(ridge.slice(1,7),Color(INK,.63*alpha),1.24)
    for i in 14:
        var x:=rng.randf_range(-.23,.25)*width
        var a:=top+Vector2(x,absf(x)*1.73+1.)
        var b:=p+Vector2(x*2.,-rng.randf_range(.0,.32)*h)
        _path([a,a.lerp(b,.44)+Vector2(-3.,4.),a.lerp(b,.52),b],Color(INK,alpha*rng.randf_range(.1,.33)),rng.randf_range(.75,2.5))
    for i in 8:
        var v:Vector2=ridge[rng.randi_range(1,6)]
        _wash(v+Vector2(rng.randf_range(-5.,6.),.0),rng.randf_range(2.,6.),2.3,Color(pine,alpha*.8),8)

func _coast() -> void:
    for k in floor_nodes:
        var p:=project(floor_nodes[k])
        for e in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.UP]:
            if floor_nodes.has(k+e.x+32*e.y):continue
            var out:=Vector2(e)
            for i in 3:
                var at:=p+out*cell*.53+out.orthogonal()*rng.randf_range(-.42,.42)*cell
                var s:=rng.randf_range(2.,6.)
                _wash(at+Vector2(0,s*.74),s*1.5,s*.63,Color(INK,.24),8)
                _wash(at,s,s*.79,Color("717e61a1"),8)
                draw_line(at+Vector2(-s*.6,-s*.42),at+Vector2(.35*s,-s*.53),Color(PARCHMENT,.66),.86,true)
            if rng.randf()>(.48 if region<4 else (.23 if region==4 else .09)):continue
            var place:=p+out*cell*.61
            if place.y<155. or place.y>796.:continue
            if not _open(place+out*cell*.48,5.):continue
            if region>=5 and rng.randf()<.69:continue
            for i in rng.randi_range(1,3):
                var at:=place+Vector2(i*7.-6.,rng.randf_range(-3.,6.))
                _tree(at,rng.randf_range(9.,24.),region==4)

func _tree(at:Vector2,h:float,warm:=false) -> void:
    var trunk:=at-Vector2(0.,h*.96)
    var lean:=rng.randf_range(-.21,.21)*h
    trunk.x+=lean
    _wash(at+Vector2(1.,2.),h*.53,h*.14,Color(INK,.25))
    _path([at,trunk.lerp(at,.45)+Vector2(-.14*h,0),trunk],Color(INK,.89),maxf(1.,.086*h))
    for i in 3:
        var p:=trunk+Vector2((i%2-.5)*h*.47*i*.67,h*i*.224)
        var w:=h*(.23+.08*i)
        draw_line(p+Vector2(0,.06*h),trunk.lerp(at,.48+.17*i),INK,1.,true)
        _wash(p+Vector2(1.,1.),w*1.08,w*.58,Color(pine,.97),10)
        _wash(p-Vector2(.04*h,.10*h),w,w*.56,leaf.lerp(pine,rng.randf_range(.08,.61)),12)
        for j in 4:
            var a:=p+Vector2(rng.randf_range(-.8,.6)*w,rng.randf_range(-.56,-.22)*w)
            draw_line(a,a+Vector2(w*.36,-.12*w),Color(GOLD if warm else Color("c3c881"),.73),.92,true)

func _smooth_roads() -> void:
    for i in roads.size():
        var line:=roads[i]
        # 削去格心寻路的锯齿拐角，阶梯和两端保留原坐标。
        for k in 3:
            var curve:=PackedVector2Array([line[0]])
            for j in range(1,line.size()):
                var a:=line[j-1]
                var b:=line[j]
                curve.append(a.lerp(b,.33))
                curve.append(a.lerp(b,.67))
            curve.append(line[-1])
            line=curve
        roads[i]=line

func _roads() -> void:
    for pass_id in 3:
        for line in roads:
            var weight:float=[9.5,7.0,2.2][pass_id]
            draw_polyline(line,[Color("83624161"),Color("f4ddab"),Color("fff1c0")][pass_id],weight,true)
    for s in stair_links(level.info,region):
        var a:=project(floor_nodes[level.cell_id(s[0])])
        var b:=project(floor_nodes[level.cell_id(s[1])])
        var tangent:=(b-a).normalized().orthogonal()
        draw_line(a,b,Color("785935"),14.,true)
        draw_line(a,b,Color("edcb8b"),10.,true)
        var ticks:=maxi(4,roundi(a.distance_to(b)/4.))
        for i in ticks:
            var pt:=a.lerp(b,(i+.5)/ticks)
            draw_line(pt-tangent*5.,pt+tangent*5.,Color("725338"),1.,true)

# 只在有对应实物的格子落笔。x、z 沿用场景米制坐标，标记层不参与插画绘制。
func _terraces() -> void:
    for row in level.terraces:
        var bounds:Rect2=row[0]
        var slab:=Rect2(origin+bounds.position*cell/3.,bounds.size*cell/3.)
        var back:=slab
        back.position.y+=4.
        draw_rect(back,Color(INK,.24))
        draw_rect(slab,Color("bba37b"))
        for i in int(row[3]):
            var band:=slab.grow(-i*2.5)
            draw_rect(band,Color("d9cfa9"))
            draw_rect(band,Color("826c48"),false,1.,true)
        for i in range(1,4):
            var a:=slab.position+Vector2(6.,i*slab.size.y*.25)
            draw_line(a,a+Vector2(slab.size.x-12.,0.),Color(INK,.22),1.,true)

# 与场景共用花台、桌案和柜架的落点。远处的树丛在道路之外画。
func _district_details() -> void:
    for v in preload("res://world/grounds.gd").BEDS.get(region,[]):
        var p:=project(v)
        draw_rect(Rect2(p-Vector2(10.,4.),Vector2(20.,9.)),Color("81734a"))
        for i in 7:
            var b:=p+Vector2(rng.randf_range(-7.,7.),rng.randf_range(-7.,0.))
            _wash(b,4.,3.,pine if i%2 else leaf,7)
            if i%3==0:draw_circle(b-Vector2(0.,2.),1.9,GOLD,true,-1,true)
    var trees:={
        1:[[6,26],[8,44],[26,43],[4,56],[54,19],[73,8],[87,10],[87,20],[80,38]],
        2:[[7,30],[22,55],[37,17],[48,7],[48,55],[64,10],[86,16],[77,44],[53,27]],
        3:[[7,54],[21,53],[44,54],[51,54],[71,54],[84,16]],
        4:[[10,39],[17,17],[52,11],[83,33],[57,36],[62,54],[86,50]]}
    for spot in trees.get(region,[]):
        var p:=_at(spot[0],spot[1])
        _wash(p,33.,9.,Color(INK,.12))
        for i in 4:
            _tree(p+Vector2(rng.randf_range(-19.,19.),rng.randf_range(-7.,7.)),
                rng.randf_range(12.,33.),region==4)
    match region:
        1:
            _shelf(_at(17.5,35.))
            _shelf(_at(8.,30.))
            _shelf(_at(22.,41.))
            for x in [12.,26.,46.,54.,84.]:
                _bamboo(_at(x,44. if x<40 else (16. if x>70 else 9.)))
        2:
            _shelf(_at(46.5,23.))
            _shelf(_at(55.,46.5))
            _gate(Vector2(45.,3.),.78)
            for x in [32.,36.,54.,62.]:
                _bamboo(_at(x,32. if x<40. else 23.))
        3:
            _wheel(_at(58.4,13.5),11.)
            for x in [48.,57.]:_sigil(_at(x,45.),12.,true)
        4:
            for x in [18.,28.,36.]:_shelf(_at(x,30.))
            for x in [61.,77.]:_flag(Vector2(x,12.5))
        5:
            _shelf(_at(36.4,34.34))
            _wheel(_at(63.,9.),15.)
            _wheel(_at(33.,10.5),13.)
        6:
            for x in [33.,57.]:_sigil(_at(x,45.),18.,false)
            for x in [28.,39.,48.,58.]:
                var a:=_at(x,42.)
                draw_line(a,a+Vector2(cell.x*1.6,0.),Color(ROUGE,.62),6.,true)

func _bamboo(p:Vector2) -> void:
    for i in 6:
        var a:=p+Vector2(rng.randf_range(-12.,12.),rng.randf_range(-2.,3.))
        var tip:=a+Vector2(rng.randf_range(-7.,7.),rng.randf_range(-43.,-18.))
        draw_line(a,tip,Color(pine,.85),1.2,true)
        for j in 4:
            var knot:=a.lerp(tip,.4+j*.2)
            var span:=Vector2(rng.randf_range(5.,12.)*(-1. if j%2 else 1.),rng.randf_range(-6.,5.))
            _shape([knot,knot+span*.45-Vector2(0.,2.),knot+span],pine if j%2 else leaf)

func _sites() -> void:
    match region:
        1:
            _bridge(Vector2(33,33),Vector2(69,33),32.)
            _bridge(Vector2(24,51),Vector2(72,51),9.)
            _bridge(Vector2(81.,-1.35),Vector2(81.,3.),12.)
            _house(Vector2(16.5,18.8),1.32,2)
            _house(Vector2(51.,9.),1.19,2)
            _house(Vector2(37.5,11.5),.82,1)
            _house(Vector2(63.5,12.),.85)
            var ring:=_at(51.,18.)
            for radius in [30.,25.]:
                draw_arc(ring,radius,0.,TAU,32,Color("91562d"),1.65,true)
            for x in [40.5,61.5]:
                for z in [17.,19.5,22.]:
                    var pole:=_at(x,z)
                    draw_line(pole,pole-Vector2(0,12),INK,3.,true)
                    draw_circle(pole-Vector2(0,12),3.5,ROUGE,true,-1,true)
            for x in [47.,55.]: _flag(Vector2(x,24.))
            _gate(Vector2(7.5,52.5),1.14)
            _flag(Vector2(76.5,4.5))
            _flag(Vector2(16.5,34.8))
            for i in 4: _tree(_at(69.+i*1.34,11.),24.+4.*i)
        2:
            _bridge(Vector2(45.,59.),Vector2(45.,64.),12.)
            _cascade(_at(30.5,9.))
            for x in [10.5,16.5,22.5,28.5]:
                for z in [13.5,28.5]:
                    var q:=_at(x,z)
                    for i in 4:
                        _path([q+Vector2(-9,-7+4*i),q+Vector2(10,-7+4*i)],pine,2.65)
                        _path([q+Vector2(-8,-8+4*i),q+Vector2(9,-8+4*i)],Color("a2aa4c"),1.)
            _wheel(_at(16.5,21.),19.)
            _house(Vector2(76.,5.),1.38,1)
            _house(Vector2(71.,25.),1.23)
            _house(Vector2(11.8,39.3),.87)
            _house(Vector2(34.6,44.),.92)
            _house(Vector2(40.5,36.),.79)
            _house(Vector2(52.5,36.),.79)
            _gate(Vector2(3.,36.),.74)
        3:
            _house(Vector2(69.,7.8),1.39,2)
            _house(Vector2(82.,8.),.83)
            _house(Vector2(55.,8.),.83)
            _bridge(Vector2(12.,36.),Vector2(39.,36.),13.)
            _bridge(Vector2(3.,48.),Vector2(18.,48.),12.)
            _wheel(_at(42.5,36.),23.)
            _house(Vector2(8.37,34.68),.95,1)
            _gate(Vector2(12.,59.),1.)
        4:
            _house(Vector2(69.,6.7),1.47,2)
            for x in [50.,88.]: _house(Vector2(x,6.7),.83,1)
            _bridge(Vector2(36.,27.),Vector2(51.,27.),17.)
            for x in [16.,27.,36.]: _house(Vector2(x,20.),.87)
            for x in [27.,36.,45.,54.]: _house(Vector2(x,49.),.84)
            for x in [22.,59.,82.]: _boat(_at(x,61.))
            _gate(Vector2(3.,33.),.84)
        5:
            for m in [[18,6,27,6],[32,6,45,6],[60,22,69,22],[12,23,12,46],[29,24,29,45],[42.8,25,42.8,34],[42.8,38,42.8,46],[42.8,50,42.8,59],[47.25,27,47.25,34],[47.25,38,47.25,59]]:
                _wall(_at(m[0],m[1]),_at(m[2],m[3]))
            for x in [17.5,25.5]:
                for z in [25.,31.,37.,43.]:_shelf(_at(x,z))
            _gate(Vector2(45.,58.),.92)
            _gate(Vector2(45.,5.),.89)
            _house(Vector2(63.,10.),1.)
        6:
            _wall(_at(9.,20.),_at(81.,20.))
            for m in [[45.,24.,54.],[45.,9.,91.],[45.,51.,40.],[36.,9.,20.],[54.,9.,20.]]:
                _sigil(_at(m[0],m[1]),m[2],m[1]<17.)
            for x in [12.,78.]:_house(Vector2(x,27.),.93,1)
            _gate(Vector2(45.,58.),.91)
            _gate(Vector2(45.,2.8),.94)

func _at(x:float,z:float) -> Vector2:
    return project(Vector3(x,0,z))

func _bridge(a:Vector2,b:Vector2,span:float) -> void:
    var x:=_at(a.x,a.y)
    var y:=_at(b.x,b.y)
    var dir:=(y-x).normalized().orthogonal()
    draw_line(x+Vector2(1.,3.),y+Vector2(1.,3.),Color(INK,.37),span+7.,true)
    draw_line(x,y,Color("604530"),span+3.,true)
    draw_line(x,y,Color("ca955f"),span,true)
    var count:=roundi(x.distance_to(y)/6.)
    for i in count:
        var p:=x.lerp(y,i/float(count))
        draw_line(p-dir*span*.50,p+dir*span*.5,Color("744928a0"),.94,true)
        if i%4==0:
            for side in [-1,1]:
                draw_circle(p+dir*side*span*.50,2.54,INK,true,-1,true)
    for side in [-1.,1.]:
        var off:Vector2=dir*span*.46*side
        draw_line(x+off,y+off,Color("f2c378"),1.2,true)

func _house(m:Vector2,s:float,floors:=0) -> void:
    var p:=_at(m.x,m.y)
    _wash(p+Vector2(3,2),s*37.,s*8.,Color(INK,.28))
    draw_set_transform(p,0.,Vector2.ONE*s)
    for i in 3: draw_rect(Rect2(-27+i*2.,-3.-i*2.,54.-4.*i,2.),[INK,Color("958865"),PARCHMENT][i])
    var tiers:=2 if floors==2 else 1
    for t in tiers:
        var w:=21.-4.*t
        var base:=-5.-21.*t
        var ledge:=base-14.
        var roof:=ledge-13.
        var red:=ROUGE if region in [3,4,6] else Color("775137")
        draw_rect(Rect2(-w,ledge,w*2.,14.),Color("e4d3a8"))
        draw_rect(Rect2(-w,ledge,w*2.,5.),Color("695742"))
        for i in range(-2,3):
            var x:=w*i*.46
            draw_rect(Rect2(x-1.3,ledge,2.62,14.),red)
            draw_line(Vector2(x+1.15,ledge+3.),Vector2(x+1.15,base),INK,.92,true)
            if i<2:
                draw_rect(Rect2(x+2.,ledge+5.,5.46,7. if i in [-2,1] else 9.),INK)
                for j in 2:draw_line(Vector2(x+3.55+j*1.9,ledge+5.3),Vector2(x+3.55+j*1.9,base-3.),GOLD,.60,true)
        # 沿檐口上挑，明瓦和背光瓦各走一条弧线。
        var left:=[Vector2(-w-10.,ledge-6.),Vector2(-w-4.,ledge-6.),Vector2(-w+3.,roof-.6)]
        var right:=[Vector2(w-3.,roof-.6),Vector2(w+4.,ledge-6.),Vector2(w+10.,ledge-6.)]
        var bottom:=[Vector2(w+5.,ledge),Vector2(0,ledge+1.65),Vector2(-w-5.,ledge)]
        _shape(left+right+bottom,INK)
        for i in range(-12,13):
            var f:=i/12.
            var toe:=Vector2(f*(w+6.),ledge+1.-2.7*f*f)
            var crest:=Vector2(f*(w-3.),roof+.9)
            _path([crest,crest.lerp(toe,.62)+Vector2(0,2.),toe],Color("66908a") if i%2==0 else Color("456a67"),1.13)
        _path([left[0],bottom[2],bottom[1],bottom[0],right[2]],Color("e4b469"),1.76)
        _path([left[2]+Vector2(-2,-2),left[2],right[0],right[0]+Vector2(2,-2)],INK,2.44)
        for side in [-1.,1.]:
            var spot:=Vector2((w+3.)*side,ledge+4.)
            draw_circle(spot,2.3,Color("cb5629"),true,-1,true)
            draw_line(spot,spot+Vector2(0,4.),GOLD,.93,true)
        draw_rect(Rect2(-5.,ledge+1.,10.,3.),INK)
        draw_line(Vector2(-3.,ledge+2.5),Vector2(3.,ledge+2.5),GOLD,1.,true)
    draw_set_transform(Vector2.ZERO)

func _gate(m:Vector2,s:float) -> void:
    var p:=_at(m.x,m.y)
    _wash(p+Vector2(2.,2.),s*36.,s*5.,Color(INK,.22))
    draw_set_transform(p,0.,Vector2.ONE*s)
    for x in [-27.,-12.,12.,27.]:
        var h:=29. if absf(x)<20. else 20.
        draw_rect(Rect2(x-2.6,-h,5.,h),INK)
        draw_rect(Rect2(x-1.8,-h,2.55,h),Color("e1c68c"))
        draw_rect(Rect2(x-3.5,-3.,7.,3.),Color("68563b"))
    for i in range(-1,2):
        var x:=i*21.
        var y:=-27. if i==0 else -17.
        var w:=16. if i==0 else 10.
        draw_rect(Rect2(x-w,y,w*2.,6.),ROUGE)
        _shape([Vector2(x-w-4,y-3.),Vector2(x-w+1.,y-4.),Vector2(x-w+4.,y-9.),
            Vector2(x+w-4.,y-9.),Vector2(x+w-1.,y-4.),Vector2(x+w+4.,y-3.),Vector2(x+w,y),Vector2(x-w,y)],INK)
        draw_line(Vector2(x-w,y),Vector2(x+w,y),GOLD,1.5,true)
        if i==0:draw_rect(Rect2(-6.,y+.4,12.,6.),Color("f9d988"))
    draw_set_transform(Vector2.ZERO)

func _flag(p:Vector2) -> void:
    var at:=_at(p.x,p.y)
    draw_line(at,at+Vector2(0,-47),INK,2.,true)
    draw_rect(Rect2(at-Vector2(15.,43.),Vector2(16.,33.)),INK)
    draw_rect(Rect2(at-Vector2(13.,41.),Vector2(12.,29.)),PARCHMENT)
    draw_circle(at-Vector2(7.,26.),4.,ROUGE,false,1.6,true)

func _wheel(p:Vector2,r:float) -> void:
    draw_circle(p,r,INK,false,4.,true)
    draw_circle(p,r,GOLD,false,1.4,true)
    for i in 12:
        var vec:=Vector2.from_angle(i*TAU/12.)
        draw_line(p,p+vec*(r+2.),Color("634935"),2.,true)
    draw_circle(p,4.,GOLD,true,-1,true)

func _cascade(p:Vector2) -> void:
    for j in range(-2,3):
        _peak(p+Vector2(j*26.,-3),53.-absf(j)*13.,.96)
    var tail:=p+Vector2(0,22.)
    for i in 22:
        var x:=rng.randf_range(-13.,13.)
        draw_line(p+Vector2(x,-38.),tail+Vector2(x*1.36,0),Color("356962") if i%4==0 else Color("f1f2d9"),2.,true)
    for i in 18: _wash(tail+Vector2(rng.randf_range(-25.,25.),rng.randf_range(-3.,5.)),10.,4.,Color("fff9d992"),10)

func _boat(p:Vector2) -> void:
    _wash(p,39.,7.,Color(INK,.24))
    _shape([p+Vector2(-36,-12),p+Vector2(38,-12),p+Vector2(27,0),p+Vector2(-25,0)],Color("6c4228"))
    draw_rect(Rect2(p+Vector2(-16,-26),Vector2(33,14)),GOLD)
    for i in range(-3,4):draw_rect(Rect2(p+Vector2(i*4-1,-24),Vector2(2.,11)),Color("684324"))
    _path([p+Vector2(-24,-29),p+Vector2(-11,-26),p+Vector2(14,-26),p+Vector2(23,-29)],INK,5.)
    draw_line(p+Vector2(-30,-7),p+Vector2(32,-7),Color("d28245"),1.5,true)

func _wall(a:Vector2,b:Vector2) -> void:
    draw_line(a,b,INK,10.,true)
    draw_line(a,b,ROUGE,6.,true)
    var count:=maxi(1,roundi(a.distance_to(b)/21.))
    for i in count+1: draw_circle(a.lerp(b,i/float(count)),3.8,GOLD,true,-1,true)

func _shelf(p:Vector2) -> void:
    draw_rect(Rect2(p-Vector2(16.,13.),Vector2(32.,14.)),Color("6e3925"))
    for i in 7:
        draw_rect(Rect2(p+Vector2(-14.+4.*i,-11.),Vector2(2.8,8.)),GOLD if i%3 else PARCHMENT)

func _sigil(p:Vector2,r:float,blue:bool) -> void:
    var color:=Color("2c6563") if blue else ROUGE
    for f in [.31,.68,.89,1.]:
        draw_circle(p,r*f,Color(color,.77),false,1.66,true)
    for i in 24:
        var v:=Vector2.from_angle(TAU*i/24.)
        draw_line(p+v*r*.77,p+v*r*.98,color,1.4,true)

func _clouds() -> void:
    for i in 42:
        var p:=Vector2(rng.randf_range(18.,1235.),rng.randf_range(132.,836.))
        if not _open(p,37.): continue
        var s:=rng.randf_range(.53,1.13)
        for j in range(-2,3):
            var q:=p+Vector2(j*17.,0.)*s
            _wash(q,(28.-absf(j)*4.)*s,(14.-absf(j)*5.)*s,Color("fff9e244"),16)
        draw_line(p-Vector2(68*s,-4.),p+Vector2(79*s,4.),Color("fff8d98c"),1.3,true)
