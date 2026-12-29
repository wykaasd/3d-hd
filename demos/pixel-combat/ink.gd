extends CanvasLayer
var stage
var hero = preload("res://pixels.gd").new()
var drawing = preload("res://pixels.gd").new()
func setup(game):
	stage = game
	hero.hero_pass = true
	layer_for(hero, Vector2i(640,360))
	layer_for(drawing, Vector2i(320,180))

func layer_for(content,dimensions):
	var sheet = SubViewport.new()
	add_child(sheet)
	sheet.size = dimensions
	sheet.disable_3d = true
	sheet.transparent_bg = true
	sheet.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sheet.add_child(content)
	content.game = stage
	var surface = TextureRect.new()
	surface.texture = sheet.get_texture()
	surface.material = CanvasItemMaterial.new()
	surface.material.blend_mode = CanvasItemMaterial.BLEND_MODE_PREMULT_ALPHA
	surface.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	surface.position = Vector2.ZERO
	surface.size = Vector2(1280,720)
	surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(surface)

func render(age,kind):
	hero.age = age
	hero.kind = kind
	hero.queue_redraw()
	drawing.age = age
	drawing.kind = kind
	drawing.queue_redraw()
