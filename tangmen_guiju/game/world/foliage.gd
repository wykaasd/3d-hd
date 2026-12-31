extends Node3D
# Each clump has a world-space position and a fixed sloping crown. Small
# groups share a MultiMesh so that the horizon can be culled independently.
const Terrain = preload("res://world/terrain.gd")
var rng := RandomNumberGenerator.new()
var batches := {}
var material := ShaderMaterial.new()
var region := 0
var seed_points := PackedVector3Array()

func plant(land: Terrain, pieces: Array, bamboo_tips: PackedVector3Array) -> void:
    region = land.number
    rng.seed = 87061+region*17
    material.shader = preload("res://world/foliage.gdshader")
    preload("res://world/tiles.gd").bind(material,true)
    material.set_shader_parameter("pigments",preload("res://world/texel_layout.gd").pigments(region))
    for tree in pieces:
        if not tree.name.ends_with("_OldPine"): continue
        if seed_points.is_empty():
            var arrays: Array = tree.mesh.surface_get_arrays(0)
            var points: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
            var colors: PackedColorArray = arrays[Mesh.ARRAY_COLOR]
            for i in points.size():
                if points[i].y>1.8 and colors[i].g>colors[i].r: seed_points.append(points[i])
        _crown(tree)
    for key in land.positions:
        var p: Vector3 = land.positions[key]
        for dir in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,Vector2i.UP]:
            if land.positions.has(key+dir.x+32*dir.y): continue
            var outside := Vector3(dir.x,0.,dir.y)
            # Leave cleats, stair landings and the water between piers open.
            var ramp := false
            for link in land.graph.get_point_connections(key):
                if outside.dot(land.positions[link]-p)>1.: ramp=true
            if ramp or (region==3 and p.y>1.) or (region==4 and p.y<1.): continue
            if (region==1 and p.z<=0.) or (region==2 and p.z>61.): continue
            if region==1 and p.x<19. and p.z>=48.: continue
            if region==2 and p.x>=30. and p.x<54. and p.z>=33. and p.z<=51.: continue
            _verge(p,outside)
    if region==1:
        for row in [[-8.,1.,46.,62.,-.2,10.,16],[-7.,.5,59.,68.,-.16,1.85,23],[13.,21.,56.,68.,-.17,1.63,26],[15.5,21.,54.,63.,-.2,9.,16],[-4.,4.,24.,46.,1.,11.,22],[1.,6.,20.,22.,1.,7.,4],[6.,9.,19.,21.6,2.2,3.05,4],[23.4,27.,19.,21.6,2.2,3.05,5],[27.,30.,18.,20.,.2,6.,3],[2.,11.,46.6,49.,.15,2.62,14],[2.,11.,48.4,49.4,.08,.92,18],[69.,74.,.8,20.,4.,11.,20],[89.3,95.,-1.,22.,4.,12.,19]]:
            _thicket(row)
    elif region==2:
        for row in [[29.5,32.1,37.2,50.,.0,6.4,13],[28.,33.,50.4,55.,-.23,1.66,9],[34.,36.9,17.,30.,-.3,9.,10],[37.,43.4,31.75,32.48,1.,5.6,7],[49.,58.,31.94,32.1,.1,8.,9],[58.,62.,19.,28.,0.,9.,11],[3.,25.7,8.,10.3,1.1,5.2,12],[27.,38.,50.2,52.,-.15,1.2,8],[54.9,57.1,44.,50.,-.33,.86,6],[58.,85.,-4.,-1.45,3.5,10.,24]]:
            _thicket(row)
    elif region==4:
        # Sparse shrubs hug the upper lips, leaving the three rock shelves visible.
        for at in [Vector3(-9.72,9.02,38.75),Vector3(-8.9,3.76,39.7),Vector3(-7.67,1.26,42.3),Vector3(-5.6,.39,40.7)]:
            for i in 9:
                var edge:=Vector3.RIGHT.rotated(Vector3.UP,i*.73)
                var centre:Vector3=at+edge*rng.randf_range(.12,.77)+Vector3.UP*rng.randf_range(.02,.32)
                var color:=Color("3e6450").lerp(Color("b99a3b"),rng.randf()*.9)
                _clump(centre,rng.randf_range(.52,1.19),.63,color)
    for tip in bamboo_tips:
        var span:=rng.randf_range(2.23,3.08) if tip.y>1.25 else rng.randf_range(1.2,1.85)
        var pigment:=Color("33623f").lerp(Color("77a237"),rng.randf())
        _clump(tip,span,.79,pigment.darkened(.3),2)
        _clump(tip+Vector3.UP*span*.08,span*.92,.66,pigment,2)
        _clump(tip+Vector3.RIGHT*span*.16,span*.65,.82,pigment.lightened(.09),2)
    _upload()

# Low shrubs, middle branches and broad, backlit canopies overlap the
# straight trunks. These are instanced through the same cutout shader.
func _thicket(row: Array) -> void:
    for i in row[6]:
        var p:=Vector3(rng.randf_range(row[0],row[1]),row[4],rng.randf_range(row[2],row[3]))
        var layout=preload("res://world/layout.gd")
        if layout.corridor(p+layout.origin(region),2.73):continue
        var h: float=row[5]-row[4]
        var size:=clampf(h*.34,.64,3.8)
        var green:=Color("385e3c").lerp(Color("729339"),rng.randf())
        for j in 19:
            var high:=j>=8
            var position_in_tree:=Vector3(rng.randf_range(-.65,.65),0.,rng.randf_range(-.53,.53))
            position_in_tree.y=rng.randf_range(.54,1.08)*h/size if high else rng.randf_range(.01,.38)
            var d:=rng.randf_range(.66,1.26) if high else rng.randf_range(.28,.74)
            var tint:=green.lightened(.12) if j%7==0 else green.darkened(rng.randf()*.38)
            if not high: tint=tint.lerp(Color("244c43"),.24)
            elif position_in_tree.y*size > .88*h: tint=tint.lerp(Color("c4c852"),.15)
            _clump(p+position_in_tree*size,size*d*1.19,rng.randf_range(.74,1.17),tint,2 if high and h>3. else 1)

func _crown(tree: MeshInstance3D) -> void:
    if seed_points.is_empty(): return
    var at := tree.global_position
    var scale_y := tree.global_basis.y.length()
    var base := Color("64a95a")
    if region==3: base = Color("347c68")
    elif region==2: base = Color("7fa94c")
    elif region==4: base = Color("bc5429")
    if region<=2: base=Color("456d3a").lerp(Color("86a048"),rng.randf())
    if region==4 and rng.randf()<.27: base=Color("ae822e")
    for i in 71:
        var local := seed_points[rng.randi_range(0,seed_points.size()-1)]
        var p := tree.global_transform * local
        var size := scale_y*rng.randf_range(1.25,2.36)
        var tint := base
        if local.y < 3.3: tint = base.lerp(Color("204649"),.22)
        elif local.y > 4.7: tint = base.lerp(Color("fdd664"),.16)
        _clump(p,size,.75,tint.darkened(rng.randf_range(.02,.27)),1 if region==4 or i%5==0 else 0)
    for i in 10:
        var pos := at+Vector3(rng.randf_range(-1.2,1.2),rng.randf_range(-.15,.27),rng.randf_range(-1.,1.))
        _clump(pos,rng.randf_range(.62,1.55),.81,Color("48744f"))

func _verge(p: Vector3,d: Vector3) -> void:
    var layout=preload("res://world/layout.gd")
    if layout.corridor(p+d*1.5+layout.origin(region),2.25):return
    var side := d.cross(Vector3.UP)
    var hue := Color("749432") if region!=3 else Color("479666")
    if region==4: hue = Color("b58b39")
    var density: float = [.95,.77,.78,.45][region-1]
    if rng.randf()>density: return
    for i in rng.randi_range(5,12):
        var at := p+d*rng.randf_range(1.21,1.87)+side*rng.randf_range(-1.38,1.38)
        var size := rng.randf_range(.35,1.22)
        at.y += rng.randf_range(-.26,.19)
        _clump(at,size,.78,hue.darkened(rng.randf_range(.04,.37)))
        if rng.randf()<.28:
            _clump(at+Vector3.UP*size*.24,size*.53,.64,Color("e5b254") if region!=3 else Color("90de80"))
        if rng.randf()<.24:
            for j in rng.randi_range(2,6):
                var pos := p+d*1.59+side*(side.dot(at-p)+.09*sin(j*1.31))-Vector3.UP*(.21*j+.16)
                _clump(pos,size*.54,.92,hue.darkened(.20+j*.07))

func _clump(p: Vector3,width: float,ratio: float,tint: Color,species:=1) -> void:
    var key := Vector2i(floori(p.x/14.),floori(p.z/14.))
    if not batches.has(key): batches[key]=[]
    var orientation := Basis(Vector3.UP,rng.randf_range(-.7,.7))*Basis(Vector3.RIGHT,rng.randf_range(-1.22,-.54))
    var tr := Transform3D(orientation.scaled_local(Vector3(width,width*ratio,1.)),p)
    batches[key].append([tr,Color(tint,(species+rng.randf_range(.01,.99))/3.)])

func _upload() -> void:
    var leaf := QuadMesh.new()
    # Each basis column is the full width/height in metres for the shader.
    leaf.size = Vector2.ONE
    leaf.material = material
    for key in batches:
        var group := MultiMesh.new()
        group.transform_format = MultiMesh.TRANSFORM_3D
        group.use_custom_data = true
        group.mesh = leaf
        group.instance_count = batches[key].size()
        for i in group.instance_count:
            var row: Array = batches[key][i]
            group.set_instance_transform(i,row[0])
            group.set_instance_custom_data(i,row[1])
        var node := MultiMeshInstance3D.new()
        node.multimesh = group
        node.name = "Leaves_%d_%d"%[key.x,key.y]
        # The underlying branches and terrain already cast the bulk shadow.
        node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        add_child(node)
    batches.clear()
    seed_points.clear()
