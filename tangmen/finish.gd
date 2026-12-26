extends RefCounted

# The same six Blender pigments are used on the ridge and in the gallery.
# Apply them to instances only. Leave the imported, shared GLB mesh intact.
const FINISHES := ["Silk", "Skin", "Hair", "Gilt", "Glaze", "Ink"]

static func apply(figure:Node, cache:Dictionary) -> void:
	for item in figure.find_children("*", "MeshInstance3D", true, false):
		for i in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(i) as StandardMaterial3D
			if not surface or not surface.vertex_color_use_as_albedo:
				continue
			if not cache.has(surface):
				var material := ShaderMaterial.new()
				material.shader = preload("res://tangmen/pigment.gdshader")
				material.set_shader_parameter("rough",surface.roughness)
				material.set_shader_parameter("metal",surface.metallic)
				material.set_shader_parameter("finish",FINISHES.find(surface.resource_name.get_slice(" • ",1)))
				material.set_shader_parameter("silk",preload("res://art/qinghe_fibres.png"))
				cache[surface] = material
			item.set_surface_override_material(i,cache[surface])
