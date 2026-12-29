extends RefCounted

const OUT=.25
const BACK=.40
const HOLD=.085
var states={}
var originals={}
var layers={}

func dissolve(mesh,amount):
	if amount<=0. or amount>=1.:
		if originals.has(mesh):
			mesh.material_override=originals[mesh]
			originals.erase(mesh)
		return
	if not originals.has(mesh):
		var source=mesh.material_override
		originals[mesh]=source
		if not layers.has(mesh):
			if source is ShaderMaterial:
				layers[mesh]=source.duplicate()
			else:
				var roof=ShaderMaterial.new()
				roof.shader=preload("res://roof_fade.gdshader")
				roof.set_shader_parameter("surface_map",source.albedo_texture)
				roof.set_shader_parameter("tiling",source.uv1_scale)
				layers[mesh]=roof
		mesh.material_override=layers[mesh]
	var material=mesh.material_override
	if originals[mesh] is ShaderMaterial:
		material.set_shader_parameter("night",originals[mesh].get_shader_parameter("night"))
		# Reused roof layers must reflect the season after sleeping or loading.
		if material.shader==preload("res://pharmacy.gdshader"):
			material.set_shader_parameter("sky_light",originals[mesh].get_shader_parameter("sky_light"))
		if material.shader==preload("res://village_surface.gdshader"):
			for key in ["weather","tint"]:
				material.set_shader_parameter(key,originals[mesh].get_shader_parameter(key))
	else:
		material.set_shader_parameter("tint",originals[mesh].albedo_color)
	material.set_shader_parameter("removal",amount)

func cutaway(node,showing,delta,snap):
	if not snap and showing==node.visible and not states.has(node):return
	var amount=transition(node,not showing,delta,snap)
	node.visible=amount<1.
	if node is MeshInstance3D:dissolve(node,amount)
	for child in node.get_children():
		if child is MeshInstance3D or child is MultiMeshInstance3D:dissolve(child,amount)
	fade_labels(node,amount)

func transition(node,covered,delta,snap):
	if not states.has(node):
		if not covered:return 0.
		states[node]=Vector2.ZERO
	var state:Vector2=states[node]
	if snap:
		state.x=float(covered)
		state.y=0.
	elif covered:
		state.x=move_toward(state.x,1.,delta/OUT)
		state.y=HOLD
	else:
		var resume=maxf(delta-state.y,0.)
		state.y=maxf(state.y-delta,0.)
		state.x=move_toward(state.x,0.,resume/BACK)
	if state.x<=0.:
		states.erase(node)
	else:
		states[node]=state
	return smoothstep(0.,1.,state.x)

func building(node,bounds,eye,focus,covered,delta,snap):
	if not covered and not states.has(node):return
	var amount=transition(node,covered,delta,snap)
	var base=node.mesh.surface_get_material(0)
	if node.name.begins_with("House"):
		var bay:MeshInstance3D=node.get_node_or_null("InnerBay")
		if bay:
			bay.visible=amount>.001
			if bay.visible:
				bay.set_instance_shader_parameter("open_bay",amount)
				bay.set_instance_shader_parameter("actor_feet",focus)
	if amount>0.:
		if not node.material_override:
			node.material_override=base.duplicate()
			if base.get_shader_parameter("can_clear"):
				var veil=ShaderMaterial.new()
				veil.shader=preload("res://qinghe_veil.gdshader")
				node.material_override.next_pass=veil
		var material=node.material_override
		var clearance=eye.distance_to(eye.clamp(bounds.position,bounds.end))
		material.set_shader_parameter("sight_near",1.-smoothstep(.15,2.9,clearance))
		material.set_shader_parameter("sight_focus",focus)
		material.set_shader_parameter("sight_amount",amount)
		for key in ["night","snow","wet"]:
			material.set_shader_parameter(key,base.get_shader_parameter(key))
		if material.next_pass:
			material.next_pass.set_shader_parameter("sight_focus",focus)
			material.next_pass.set_shader_parameter("sight_amount",amount)
			material.next_pass.set_shader_parameter("night",base.get_shader_parameter("night"))
	else:
		node.material_override=null
	fade_labels(node,amount)

func fade_labels(node,amount):
	for label in node.get_children():
		if label is Label3D:
			label.modulate.a=1.-amount
			label.outline_modulate.a=1.-amount
