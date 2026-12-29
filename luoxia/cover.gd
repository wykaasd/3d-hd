extends RefCounted

# The silhouette stays clear immediately. A larger opening is reserved for
# actual sustained intersections, never for merely brushing a bounding box.
const ENTER := .18
const HOLD := .46
const OPEN := .28
const CLOSE := .48
var states := {}
var triangles := {}
var materials := {}

func prepare(scenery):
	for row in scenery:
		var mesh: Mesh = row[0].mesh
		if not triangles.has(mesh):
			triangles[mesh] = mesh.generate_triangle_mesh()

func blocks(node:MeshInstance3D, eye:Vector3, focus:Vector3) -> bool:
	var surface:TriangleMesh = triangles[node.mesh]
	var local := node.global_transform.affine_inverse()
	var a := local*eye
	for offset in [0.,.49,-.44,.693,-.748]:
		var b:Vector3 = local*(focus+Vector3.UP*offset)
		if not surface.intersect_segment(a,b).is_empty(): return true
	return false

func advance(node, hit:bool, dt:float, snap:bool) -> float:
	# x = dwell, y = grace, z = aperture
	var state:Vector3 = states.get(node,Vector3.ZERO)
	if snap:
		state = Vector3(ENTER,HOLD,1.) if hit else Vector3.ZERO
	elif hit:
		state.x = minf(ENTER,state.x+dt)
		if state.x>=ENTER or state.z>0.:
			state.y=HOLD
			state.z=move_toward(state.z,1.,dt/OPEN)
	else:
		state.x=0.
		var resume := maxf(dt-state.y,0.)
		state.y=maxf(0.,state.y-dt)
		state.z=move_toward(state.z,0.,resume/CLOSE)
	if state==Vector3.ZERO: states.erase(node)
	else: states[node]=state
	return smoothstep(0.,1.,state.z)

func update(row, eye:Vector3, focus:Vector3, dt:float, wide:bool, cut:float):
	var node:MeshInstance3D=row[0]
	var box:AABB=row[1]
	var near := not wide and box.grow(1.12).intersects_segment(eye,focus)!=null
	var hit := near and cut<.999 and blocks(node,eye,focus)
	var amount := advance(node,hit,dt,dt==0. or wide) if hit or states.has(node) else 0.
	if not near and amount==0. and cut==0.:
		if node.material_override:
			node.material_override=null
			labels(node,0.)
		return
	var paint:ShaderMaterial=node.mesh.surface_get_material(0)
	if not materials.has(node): materials[node]=paint.duplicate()
	var material:ShaderMaterial=materials[node]
	node.material_override=material
	for key in ["night","snow","wet"]:
		material.set_shader_parameter(key,paint.get_shader_parameter(key))
	material.set_shader_parameter("sight_focus",focus)
	material.set_shader_parameter("sight_enabled",hit or amount>0. or cut>0.)
	material.set_shader_parameter("sight_amount",amount)
	material.set_shader_parameter("threshold_cut",cut)
	labels(node,maxf(amount,cut))

func labels(node, amount:float):
	for label in node.get_children():
		if label is Label3D:
			label.modulate.a=1.-amount
			label.outline_modulate.a=1.-amount
