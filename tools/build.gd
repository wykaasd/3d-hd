extends SceneTree

func _initialize():
	if DisplayServer.get_name()=="headless":
		push_error("Use a graphics driver to save MultiMesh transforms")
		quit(1)
		return
	for asset in ["geometry","avatar"]:
		build(asset)
	quit()

func build(asset):
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://tools/"+asset+".json"))
	var scene = Node3D.new()
	scene.name = asset
	var buckets = {}
	var shapes = {}
	var paints = {}
	for batch in data.groups:
		if not buckets.has(batch.category):
			var bucket = Node3D.new()
			bucket.name = batch.category
			scene.add_child(bucket)
			bucket.owner = scene
			buckets[batch.category] = bucket
		if not shapes.has(batch.key):
			shapes[batch.key] = make_shape(data.geometry[batch.key])
		if not paints.has(batch.material):
			paints[batch.material] = paint(data.materials[batch.material])
		var instances = MultiMesh.new()
		instances.transform_format = MultiMesh.TRANSFORM_3D
		instances.use_colors = true
		instances.mesh = shapes[batch.key]
		instances.instance_count = batch.rows.size()
		for slot in batch.rows.size():
			var row = batch.rows[slot]
			var basis = Basis(vector(row,0),vector(row,3),vector(row,6))
			instances.set_instance_transform(slot,Transform3D(basis,vector(row,9)))
			instances.set_instance_color(slot,Color(row[12]))
		var piece = MultiMeshInstance3D.new()
		piece.multimesh = instances
		piece.material_override = paints[batch.material]
		if not batch.shadow:
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		piece.name = "Batch"+str(buckets[batch.category].get_child_count())
		buckets[batch.category].add_child(piece)
		piece.owner = scene
	var packed = PackedScene.new()
	if buckets.has("Mill"): buckets.Mill.position = Vector3(0.83,1.08,-1.68)
	print(asset," packed ",packed.pack(scene)," saved ",ResourceSaver.save(packed,"res://models/"+asset+".scn",ResourceSaver.FLAG_COMPRESS))
	scene.free()

func vector(values,offset):
	return Vector3(values[offset],values[offset+1],values[offset+2])

func make_shape(shape):
	var points = PackedVector3Array()
	var normals = PackedVector3Array()
	var coords = PackedVector2Array()
	var colors = PackedColorArray()
	for offset in range(0,shape.points.size(),3):
		points.append(vector(shape.points,offset))
		normals.append(vector(shape.normals,offset))
		if shape.colors:
			var tint = vector(shape.colors,offset)
			colors.append(Color(tint.x,tint.y,tint.z).linear_to_srgb())
	for offset in range(0,shape.uv.size(),2):
		coords.append(Vector2(shape.uv[offset],1-shape.uv[offset+1]))
	var indices = PackedInt32Array(shape.index if shape.index else range(points.size()))
	indices.reverse()
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	if coords: arrays[Mesh.ARRAY_TEX_UV] = coords
	if colors: arrays[Mesh.ARRAY_COLOR] = colors
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return result

func paint(spec):
	if spec.wind:
		var wheat = ShaderMaterial.new()
		wheat.shader = load("res://wheat.gdshader")
		wheat.set_shader_parameter("grain",load("res://art/"+spec.image))
		return wheat
	var material = StandardMaterial3D.new()
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.albedo_color = Color(Color(spec.color), spec.opacity)
	material.roughness = 1.0
	material.metallic_specular = 0.03
	if spec.flat:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if spec.opacity<1:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if spec.alpha>0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		material.alpha_scissor_threshold = spec.alpha
	if spec.image:
		material.albedo_texture = load("res://art/"+spec.image)
		if not spec.flat: material.albedo_color *= Color(0.88,0.89,0.93,1)
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		material.uv1_scale = Vector3(spec.repeat[0],spec.repeat[1],1)
	return material
