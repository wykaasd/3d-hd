extends "res://luoxia/masonry.gd"

# A town block is parameterised between two shorelines. The vertices used by
# the walkable mesh are also the control points of the stone quay.
var town
var plan
# Cache the stones that actually touch the water, in 4 m cells.
var water_rocks={}
const LAND_N=0
const LAND_S=1
const STREAM=2
const CANAL=3
const LAKE=4

func build_banks(scene):
	town=scene
	plan=town.layout
	land=town
	rng.seed=112019
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	sheet(LAND_N,254,164)
	sheet(LAND_S,254,35)
	sheet(STREAM,18,342)
	sheet(CANAL,370,19)
	sheet(LAKE,356,34)
	bridge(Vector3(89,.19,3),Vector3(99,.19,3),5.0,true)
	for bx in plan.bridges:
		var cut=town.profile_at(plan.river,bx)
		var mid=Vector3(bx,.19,cut.x)
		var half=Vector3.BACK*(cut.y+.35)
		bridge(mid-half,mid+half,5.5 if bx==182 else 4.54,bx==182)
	for x in [172,182,192]:
		var tip=town.profile_at(plan.shore,x).x
		for j in 13:
			var plank=Vector3(x,.054,tip-1.2+j*.31)
			box(plank,Vector3(4.12,.26,.299),CEDAR.lightened(rng.randf_range(0,.21)))
			if j%5==2:
				for sign_x in [-1,1]:
					box(plank+Vector3(sign_x*1.91,-.35,0),Vector3(.19,2.14,.19),DARK)
	# Two flights on the rising street, a flat bend between them.
	flight(Vector2(186.8,-26.6),Vector2(183.5,-34.2),3.73)
	flight(Vector2(182.4,-35.2),Vector2(177.95,-43.2),3.72)
	outer_rocks()
	commit_section("石岸与桥",false)
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	roofed_bridge()
	commit_section("听雨廊桥",true)
	town=null
	land=null

func commit_section(label,can_fade):
	var node=MeshInstance3D.new()
	node.name=label
	st.index()
	node.mesh=st.commit()
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://painted.gdshader")
	paint.set_shader_parameter("lit_lamps",can_fade)
	paint.set_shader_parameter("can_clear",can_fade)
	paint.set_shader_parameter("quay",true)
	paint.set_shader_parameter("stone_blocks",preload("res://art/qinghe_stone.png"))
	node.mesh.surface_set_material(0,paint)
	town.paints.append(paint)
	town.add_child(node)
	if can_fade:town.obstacles.append([node,node.get_aabb()])

func ground_point(mode,u,v):
	if mode==STREAM:
		var z=lerpf(-101.,111.,v)
		var cut=town.profile_at(plan.westRiver,z)
		# Lower the western sheet at the confluence to avoid coplanar flicker.
		return Vector3(cut.x+(u*2.-1.)*(cut.y+.48),-.38-.032*smoothstep(25.,37.,z),z)
	if mode>=CANAL:
		var x=lerpf(92.,344.,u)
		var cut=town.profile_at(plan.river,x)
		var z=cut.x+(v*2.-1.)*(cut.y+.54)
		if mode==LAKE:z=town.profile_at(plan.shore,x).x-.55+v*30.
		if x<122.:x=lerpf(town.west_edge(z)-2.4,122.,(x-92.)/30.)
		return Vector3(x,-.38,z)
	var x=lerpf(99.,272.,u)
	var z=0.
	for iteration in 3:
		var cut=town.profile_at(plan.river,x)
		z=lerpf(-74.,cut.x-cut.y,v) if mode==LAND_N else lerpf(cut.x+cut.y,town.profile_at(plan.shore,x).x,v)
		if u>.26:break
		x=lerpf(99.,272.,u)+(town.west_edge(z)-99.)*(1.-smoothstep(.0,.26,u))
	return Vector3(x,town.ground(Vector2(x,z)),z)

func sheet(mode,cols,rows):
	var points=PackedVector3Array()
	var uv=PackedVector2Array()
	var water_data=PackedVector2Array()
	var idx=PackedInt32Array()
	var stride=cols+1
	for j in rows+1:
		for i in cols+1:
			var u=i/float(cols)
			var v=j/float(rows)
			var pos=ground_point(mode,u,v)
			points.append(pos)
			if mode>=STREAM:water_data.append(preload("res://qinghe_water.gd").shade(pos,town,water_rocks))
			uv.append(Vector2(v if mode!=STREAM else u,float(mode)))
			if i<cols and j<rows:
				var a=j*stride+i
				idx.append_array(PackedInt32Array([a,a+1,a+stride,a+stride,a+1,a+stride+1]))
	var normals=PackedVector3Array()
	for i in points.size():
		var hor=points[i+int(i%stride!=cols)]-points[i-int(i%stride>0)]
		var vert=points[mini(i+stride,points.size()-1) if i<rows*stride else i]-points[i-stride if i>=stride else i]
		normals.append(vert.cross(hor).normalized())
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=points
	arrays[Mesh.ARRAY_TEX_UV]=uv
	arrays[Mesh.ARRAY_NORMAL]=normals
	if mode>=STREAM:arrays[Mesh.ARRAY_TEX_UV2]=water_data
	arrays[Mesh.ARRAY_INDEX]=idx
	var lane=MeshInstance3D.new()
	lane.mesh=ArrayMesh.new()
	lane.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	lane.material_override=town.pavement if mode<STREAM else town.river_surface
	lane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if mode>=STREAM:lane.layers=2
	town.add_child(lane)
	if mode<STREAM:
		quay(points,rows*stride,1,cols,mode==LAND_N)
		quay(points,0,stride,rows,false)
		if mode==LAND_S:quay(points,0,1,cols,false)

func quay(points,start,step,count,north):
	for i in count:
		var a=points[start+i*step]
		var b=points[start+(i+1)*step]
		var mid=a.lerp(b,.5)
		var rock_color=STONE.darkened(rng.randf_range(.12,.32))
		var d=UP*(maxf(a.y,b.y)+.93)
		face(a,b,b-d,a-d,rock_color)
		face(b,a,a-d,b-d,rock_color)
		beam(a-UP*.17,b-UP*.17,.42,.32,STONE.lightened(rng.randf_range(0.,.14)))
		beam(a-UP*.43,b-UP*.43,.32,.18,ROCK)
		if i%3!=0 or i+3>count:continue
		var end=points[start+(i+3)*step]
		var center=a.lerp(end,.5)
		if step==1:
			if absf(center.x-182)<4.35 or absf(center.x-135)<3.9 or absf(center.x-235)<3.95:continue
			if center.z>62 and (absf(center.x-172)<3.85 or absf(center.x-192)<3.85):continue
		elif absf(center.z-3)<4.65:continue
		if (center.x>116 and center.x<129) or (center.x>200 and center.x<219) or (center.z< -10) or (i/3)%9>=6:
			if i%6==0:
				var off=Vector3.LEFT if step!=1 else Vector3.BACK if north or center.z>61 else Vector3.FORWARD
				for t in 3:
					var r=rng.randf_range(.34,1.23)
					var foot=center+off*r+Vector3(rng.randf()-.5,-.61,rng.randf()-.5)
					rock(foot,r,r*.89)
					if absf(foot.y+.38)<r:index_stone(Vector2(foot.x,foot.z),r)
			continue
		rail(a,end,north,i%27==15)

func index_stone(pos,r):
	var cell=Vector2i((pos/4.).floor())
	for dx in [-1,0,1]:
		for dz in [-1,0,1]:
			var k=cell+Vector2i(dx,dz)
			if not water_rocks.has(k):water_rocks[k]=[]
			water_rocks[k].append([pos,r])

func flight(a,b,width):
	var dir=Vector3(b.x-a.x,0,b.y-a.y).normalized()
	var right=UP.cross(dir)
	var count=ceili(a.distance_to(b)/.358)
	for i in count:
		var point=a.lerp(b,(i+.5)/count)
		var p=Vector3(point.x,town.ground(point)+.014,point.y)
		for side in [-1,1]:
			var base=p+right*(width*.25*side)
			base.y=town.ground(Vector2(base.x,base.z))
			box(base-UP*.087,Vector3(width*.5-.012,.28,.359),STONE.lightened(rng.randf_range(.06,.24)),dir)
			box(base+right*width*.25*side,Vector3(.22,.36,.38),ROCK,dir)

func roofed_bridge():
	var red=Color("923d25")
	var tile=Color("3a424a")
	for sign_x in [-1,1]:
		var side=Vector3.RIGHT*sign_x
		var p=Vector3(235,.19,45)+side*2.05
		for j in [-4.8,-2.4,0.,2.4,4.8]:
			var col=p+Vector3.BACK*j
			box(col+UP*1.74,Vector3(.28,3.48,.28),red)
			box(col+UP*.27,Vector3(.39,.54,.39),STONE)
			box(col+UP*3.08,Vector3(.54,.18,.43),CEDAR)
			box(col+UP*3.32,Vector3(1.36,.17,.3),DARK)
			box(col+UP*3.40-side*2.05,Vector3(4.56,.23,.29),red)
			if absf(j)>4.:
				box(col+UP*2.55+side*.49,Vector3(.37,.57,.37),Color("dc341e"))
				box(col+UP*2.89+side*.49,Vector3(.16,.42,.16),DARK)
		box(p+UP*3.22,Vector3(.32,.26,10.9),DARK)
		for j in range(62):
			var z=j*.18-5.49
			var lift=.50*pow(absf(z)/5.5,6.)
			for k in 5:
				var x0=k*.606
				var x1=x0+.606
				var start=Vector3(235,4.85,45+z)+side*x0+UP*(lift-.7*x0+.109*x0*x0)
				var end=Vector3(235,4.85,45+z)+side*x1+UP*(lift-.7*x1+.109*x1*x1)
				beam(start,end,.192,.14,tile.lightened(.035*(j%3)))
		for j in range(-6,6):
			var a=Vector3(235,4.88+.59*pow(absf(j)/6.,6.),45+j)
			var b=Vector3(235,4.88+.59*pow(absf(j+1)/6.,6.),46+j)
			if sign_x==1:beam(a,b,.31,.28,IRON)

func outer_rocks():
	for group in [[86,-37,10,5],[82,-18,6,3],[98,-64,8,6],[94,24,9,4],[84,39,13,7],[92,62,16,7],[126,83,12,6],[225,89,9,3],[268,68,11,6],[274,19,15,8],[276,-16,18,9],[264,-59,16,9],[241,-69,12,7],[119,-69,8,5]]:
		for i in 13:
			var p=Vector2(group[0],group[1])+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(0.,group[2]*.72)
			var r=rng.randf_range(1.3,group[2]*.54)
			var height=group[3]*rng.randf_range(.45,1.43)
			var y=town.ground(p)-.9
			if p.x>town.west_edge(p.y)-.5 and p.x<267 and p.y> -66 and p.y<76:
				if p.y< -55 or p.x<110:continue
				r=minf(r,1.1)
				height=minf(height,1.)
			rock(Vector3(p.x,y,p.y),r,height)
