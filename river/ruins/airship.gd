extends RefCounted
## Moored at the cedar pier at Luoxia. The ship is attached to the ridge layer,
## so unloading or hiding that layer also hides the ship.
const ASSET = "res://river/ruins/airship.meshbin"
const NAME = "TianzhuCourier"
const BERTH = Vector3(426.,94.,308.)
static var surfaces:Array=[]

static func load_mesh() -> void:
	if not surfaces.is_empty():return
	var file=FileAccess.open(ASSET,FileAccess.READ)
	if file==null:
		push_error("Missing Tianzhu courier mesh "+ASSET)
		return
	var header:Dictionary=JSON.parse_string(file.get_buffer(file.get_32()).get_string_from_utf8())
	for row in header.parts:
		var length=file.get_32()
		var buf=file.get_buffer(file.get_32()).decompress(length,FileAccess.COMPRESSION_DEFLATE)
		var n=int(row[2])
		var arrays=[]
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX]=buf.slice(0,n*12).to_vector3_array()
		arrays[Mesh.ARRAY_NORMAL]=buf.slice(n*12,n*24).to_vector3_array()
		arrays[Mesh.ARRAY_COLOR]=buf.slice(n*24,n*40).to_color_array()
		arrays[Mesh.ARRAY_INDEX]=buf.slice(n*40).to_int32_array()
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		surfaces.append([row[0],row[1],mesh])

static func spawn(stage) -> Node3D:
	load_mesh()
	var boat=Node3D.new()
	boat.name=NAME
	boat.scale=Vector3.ONE*.88
	stage.zone.add_child(boat)
	for data in surfaces:
		var batch=MeshInstance3D.new()
		batch.mesh=data[2]
		batch.name=data[0]+"_"+data[1]
		batch.material_override=stage.material(data[1])
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if data[1]=="glow" else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		boat.add_child(batch)
	return boat

# The ridge is visited before the flight ticket can be collected. Move the
# lanterns on both approaches so nothing jumps on the ticket reveal.
static func drift(stage,t:float) -> void:
	if stage.key != 3 or not stage.zone:return
	for i in 4:
		var cluster=stage.zone.get_node_or_null("floating_wicks_"+str(i))
		if cluster:
			cluster.position=Vector3(2.4*sin(t*.43+i*1.7),.27*cos(t*1.33+i*2.4),1.7*cos(t*.42+i*2.))*stage.S
	var hull=stage.zone.get_node_or_null("hide_sampan")
	if hull:hull.position=Vector3(.81*cos(.62*t),.75*sin(1.22*t),.4*sin(.5*t))*stage.S

static func show_ship(stage,t:float) -> void:
	if stage.key!=3 or not stage.zone:return
	drift(stage,t)
	var ship=stage.zone.get_node_or_null(NAME)
	if ship==null:ship=spawn(stage)
	ship.visible=true
	ship.position=(BERTH+Vector3(1.2*sin(.54*t),2.15*sin(1.22*t),.8*cos(.68*t)))*stage.S
	ship.rotation=Vector3(.021*sin(1.2*t),-.026+.013*sin(.56*t),.014*cos(.91*t))

static func hide_ship(stage) -> void:
	if not stage.layers.has(3):return
	drift(stage,stage.m_time)
	var ship=stage.layers[3].get_node_or_null(NAME)
	if ship:ship.visible=false
