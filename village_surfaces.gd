extends RefCounted

# Keep the baked MultiMesh batches intact. Their instance colours distinguish
# painted rails, pottery, brass fittings and the river rocks.
enum { SOIL, TIMBER, LIME, STONE, STRAW, PAINT, TILE, LAMP }
const FINISH = preload("res://village_surface.gdshader")
const FIBRES = preload("res://art/qinghe_fibres.png")
const PAVING = preload("res://art/qinghe_stone.png")
const SHEETS = {
	"map_17.png": SOIL, "map_29.png": SOIL, "wood.webp": TIMBER,
	"plaster.webp": LIME, "stone.webp": STONE, "thatch.webp": STRAW
}
const PAVILION = {
	"WarmWood": PAINT, "DarkWood": PAINT, "VermilionPillar": PAINT,
	"StoneBase": STONE, "FloorStone": STONE, "RoofTile": TILE,
	"RoofRib": TILE, "Lantern": LAMP
}

var _finishes := {}
var _maps := {}
var _seasonal := {}
var _previous := Vector3(-1., -1., -1.)
var _palette := Vector4(-2., -2., -2., -2.)


func bind_land(game) -> void:
	for section in game.land.get_children():
		for batch in section.get_children():
			if not batch is MultiMeshInstance3D:
				continue
			var source = batch.material_override
			if not source is StandardMaterial3D or source.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				continue
			var kind := PAINT
			if source.albedo_texture:
				var file = source.albedo_texture.resource_path.get_file()
				if not SHEETS.has(file):
					continue
				kind = SHEETS[file]
			batch.material_override = _material(source, kind, section.name == &"Home")
	var pavilion = game.get_node_or_null("Pavilion")
	if pavilion:
		for piece in pavilion.find_children("*", "MeshInstance3D", true, false):
			for i in piece.mesh.get_surface_count():
				var source = piece.get_active_material(i)
				if source is StandardMaterial3D and PAVILION.has(source.resource_name):
					piece.set_surface_override_material(i, _material(source, PAVILION[source.resource_name], false))
	step(game)


func _material(source: StandardMaterial3D, kind: int, inside: bool) -> ShaderMaterial:
	var key := [source, inside]
	if _finishes.has(key):
		return _finishes[key]
	var paint := ShaderMaterial.new()
	paint.shader = FINISH
	paint.set_shader_parameter("kind", kind)
	paint.set_shader_parameter("sheltered", inside)
	paint.set_shader_parameter("fibres", FIBRES)
	paint.set_shader_parameter("paving", PAVING)
	paint.set_shader_parameter("tiling", Vector2(source.uv1_scale.x, source.uv1_scale.y))
	paint.set_shader_parameter("tint", source.albedo_color)
	if source.albedo_texture:
		var sheet = source.albedo_texture
		if not _maps.has(sheet):
			_maps[sheet] = sheet
			# The original small house textures have no mip chain. Share one
			# filtered copy per texture, leaving the large terrain maps in place.
			if kind != SOIL and not sheet.has_mipmaps():
				var image = sheet.get_image()
				if image and not image.is_compressed() and image.generate_mipmaps() == OK:
					_maps[sheet] = ImageTexture.create_from_image(image)
		paint.set_shader_parameter("surface_map", _maps[sheet])
	if kind in [SOIL, STRAW]:
		_seasonal[paint] = source
	_finishes[key] = paint
	return paint


func step(game) -> void:
	var cycle = game.world_time
	var sky := Vector3(cycle.wet, cycle.snow, cycle.darkness).snapped(Vector3.ONE * .01)
	if sky != _previous:
		_previous = sky
		for material in _finishes.values():
			material.set_shader_parameter("weather", Vector2(sky.x, sky.y))
			material.set_shader_parameter("night", sky.z)
	# Almanac still owns all seasonal colour choices, including the cropped
	# approach to Qinghe. Its original materials remain the source of truth.
	if cycle.last_palette != _palette:
		_palette = cycle.last_palette
		for paint in _seasonal:
			paint.set_shader_parameter("tint", _seasonal[paint].albedo_color)
