extends SceneTree

# Run after generating the base forest chart and before importing textures.
func _initialize():
	var path:=ProjectSettings.globalize_path("res://art/luoxia.png")
	var page:=Image.load_from_file(path)
	if not page or page.get_size()!=Vector2i(1280,1280):
		push_error("Expected a 1280 by 1280 Luoxia chart.")
		quit(1)
		return
	preload("res://luoxia/atlas.gd").ink_estate(page)
	quit(page.save_png(path))
