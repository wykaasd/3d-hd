extends RefCounted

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
	# The visible walls, rails and steps use the same exported points as the
	# water mesh. Only the stone contacts are needed for reflection shadows.
	for row in JSON.parse_string(FileAccess.get_file_as_string("res://yunxiu/bank_contacts.json")):
		index_stone(Vector2(row[0],row[1]),row[2])
	sheet(LAND_N,254,164)
	sheet(LAND_S,254,35)
	sheet(STREAM,18,342)
	sheet(CANAL,370,19)
	sheet(LAKE,356,34)
	# Reuse the surveyed abutments. The deck always remains visible.
	town.piece("WestArch",Vector2(94.,3.),0,.19,false)
	town.piece("Weir",Vector2(89.,3.),0,0.,false)
	var spans={135:"OldPier",182:"ClearArch",235:"TingyuPlanks"}
	for bx in plan.bridges:
		var cut=town.profile_at(plan.river,bx)
		town.piece(spans[int(bx)],Vector2(bx,cut.x),-1,.19,false)
		if int(bx)==235:town.piece("TingyuEaves",Vector2(bx,cut.x),-1,.19,true)
	town=null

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
		if mode==LAKE:
			# Extend only beyond the last navigable berth. The existing vertex
			# samples by the quay and the mask under both boats remain fixed.
			z=town.profile_at(plan.shore,x).x-.55+v*30.+18.*smoothstep(.58,1.,v)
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

# Both meshes overlap at the estuary. Use the same signed distances on both
# sides so the shallows turn around the piers instead of crossing the stream.
func bank_depth(p:Vector3)->float:
	var west:Vector2=town.profile_at(plan.westRiver,p.z)
	var water:Vector2=town.profile_at(plan.river,p.x)
	var near_wharf:float=town.profile_at(plan.shore,p.x).x
	var east:=maxf(0.,west.x+west.y-p.x)
	var west_side:=maxf(0.,p.x-west.x+west.y)
	var n:=maxf(0.,p.z-water.x+water.y)
	var s:=maxf(0.,maxf(water.x+water.y-p.z,p.z-near_wharf))
	return minf(west_side,Vector2(east,minf(n,s)).length())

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
			uv.append(Vector2(bank_depth(pos) if mode>=STREAM else v,float(mode)))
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

func index_stone(pos,r):
	var cell=Vector2i((pos/4.).floor())
	for dx in [-1,0,1]:
		for dz in [-1,0,1]:
			var k=cell+Vector2i(dx,dz)
			if not water_rocks.has(k):water_rocks[k]=[]
			water_rocks[k].append([pos,r])
