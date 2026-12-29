extends RefCounted
## Only the non-playable landscape uses the atmosphere shader. Cache its
## materials on the zone so that returning to a village reuses its uniforms.
const MIST = preload("res://diorama/horizons.gdshader")

static func update(stage, seconds: float) -> void:
	var zone: Node3D = stage.zone
	if not zone.has_meta(&"horizon_materials"):
		var created: Array[ShaderMaterial] = []
		for branch in zone.get_children():
			var tag := String(branch.name)
			if not tag.begins_with("land_dales_"):
				continue
			var material := ShaderMaterial.new()
			material.shader = MIST
			material.set_shader_parameter("layer", float(tag.get_slice("_", 2)))
			for mesh in branch.get_children():
				if mesh is MeshInstance3D:
					mesh.material_override = material
			created.append(material)
		zone.set_meta(&"horizon_materials", created)
	for mat in zone.get_meta(&"horizon_materials"):
		mat.set_shader_parameter("night", stage.night_mix)
		mat.set_shader_parameter("clock_time", seconds)
