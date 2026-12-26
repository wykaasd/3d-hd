extends CanvasLayer

# Camera effects and resolution belong to the 3D scene. UI and subtitles
# remain on the native canvas at every level.
const Journal=preload("res://dawn/journal.gd")
const FOCUS=preload("res://focus.gdshader")
const LITE=preload("res://quality/soft.gdshader")
const SURFACES=[
	preload("res://village_surface.gdshader"),preload("res://painted.gdshader"),
	preload("res://street.gdshader"),preload("res://luoxia/mineral.gdshader"),
	preload("res://luoxia/earth.gdshader")]
const SCALES=[60,70,80,90,100,110,120,130,140,150]
const FIELDS=["scale","shadow","reflection","detail","post","aa","fps"]
const LEGACY_LEVELS=[
	[80,0,0,0,0,0,0],
	[100,1,1,1,1,1,0],
	[100,2,2,2,2,2,0]
]
const LEVELS=[
	[100,0,0,0,0,1,0],
	[120,1,1,1,1,2,0],
	[150,2,2,2,2,2,0]
]
const MIRROR_SIZES=[Vector2i(16,9),Vector2i(384,216),Vector2i(768,432)]
signal quality_changed(options: Dictionary)
var settings:=preset(1)
var game
var meter:=Label.new()
var elapsed:=0.
var frames:=0

static func preset(level:int)->Dictionary:
	var id:=clampi(level,0,2)
	var options:={"preset":id}
	for i in FIELDS.size():options[FIELDS[i]]=LEVELS[id][i]
	return options

static func valid(key:String,value:Variant)->bool:
	if typeof(value)!=TYPE_INT:return false
	if key=="scale":return value in SCALES
	if key=="fps":return value in [0,1]
	return (key=="preset" or key in FIELDS) and value>=0 and value<=2

static func identify(options:Dictionary,levels:=LEVELS)->int:
	for level in levels.size():
		var same:=true
		for i in FIELDS.size()-1:
			if options[FIELDS[i]]!=levels[level][i]:
				same=false
				break
		if same:return level
	return -1

static func read_config(cfg:ConfigFile)->Dictionary:
	var id=cfg.get_value("graphics","preset",1)
	var options:=preset(id if valid("preset",id) else 1)
	for key in FIELDS:
		var value=cfg.get_value("graphics",key,options[key])
		if valid(key,value):options[key]=value
	# Only migrate intact presets saved by the previous build. A custom
	# 100% scale or intentionally disabled MSAA must survive a restart.
	if not cfg.has_section_key("graphics","version") and valid("preset",id) and identify(options,LEGACY_LEVELS)==id:
		var updated:=preset(id)
		updated.fps=options.fps
		return updated
	options.preset=identify(options)
	return options

static func write_config(cfg:ConfigFile,options:Dictionary):
	cfg.set_value("graphics","version",2)
	for key in FIELDS:cfg.set_value("graphics",key,options[key])
	cfg.set_value("graphics","preset",identify(options))

func bind(world):
	game=world
	name="Graphics"
	layer=14
	world.add_child(self)
	meter.position=Vector2(1183,5)
	meter.size=Vector2(87,23)
	meter.mouse_filter=Control.MOUSE_FILTER_IGNORE
	meter.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	meter.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	meter.add_theme_color_override("font_color",Color("ffedc3"))
	meter.add_theme_font_size_override("font_size",15)
	var ink:=StyleBoxFlat.new()
	ink.bg_color=Color("102429dc")
	ink.set_corner_radius_all(3)
	meter.add_theme_stylebox_override("normal",ink)
	add_child(meter)
	settings=read_config(Journal.preferences())
	_apply()

func change(key:String,value:int,save:=true)->bool:
	if not valid(key,value):return false
	var options:=settings.duplicate()
	if key=="preset":
		options=preset(value)
		options.fps=settings.fps
	else:
		options[key]=value
	options.preset=identify(options)
	if save:
		# Read the latest volume, cinematic and control preferences first.
		var cfg=Journal.preferences()
		write_config(cfg,options)
		if cfg.save(Journal.PREFS)!=OK:return false
	if settings==options:return true
	settings=options
	_apply()
	# The world clock stays paused in the menu. Refresh only the camera
	# and its dependent water/sky passes at the present time.
	if game.ui and not game.preparing:game.update_view(0.)
	quality_changed.emit(settings.duplicate())
	return true

func _process(delta):
	if not settings.fps:return
	meter.visible=not game.preparing and (not game.ui.clean or game.ui.mode=="quality")
	elapsed+=delta
	frames+=1
	if elapsed>=.5:
		meter.text="%d FPS" % roundi(frames/elapsed)
		elapsed=0.
		frames=0

func _viewport(view:Viewport):
	view.scaling_3d_scale=settings.scale*.01
	view.msaa_3d=settings.aa
	view.mesh_lod_threshold=[3.,1.65,1.][settings.detail]

func _sun(sun:DirectionalLight3D):
	sun.shadow_enabled=settings.shadow>0
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS if settings.shadow==2 else DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_blend_splits=settings.shadow==2

func _mirror(view:SubViewport):
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.msaa_3d=Viewport.MSAA_DISABLED
	view.size=MIRROR_SIZES[settings.reflection]
	view.mesh_lod_threshold=4. if settings.reflection<2 else 2.

func _post(mat:ShaderMaterial):
	var effect:Shader=LITE if settings.post==0 else FOCUS
	if mat.shader!=effect:mat.shader=effect
	mat.set_shader_parameter("finish_level",settings.post)

func _material(mat):
	if mat is ShaderMaterial and mat.shader in SURFACES:
		mat.set_shader_parameter("material_quality",settings.detail)

func _apply():
	_viewport(game.get_viewport())
	_sun(game.sunlight)
	_mirror(game.reflected)
	game.mirror.far=74. if settings.reflection<2 else 140.
	_post(game.focus_effect)
	game.stream_surface.set_shader_parameter("mirrored",settings.reflection>0)
	# Existing occlusion copies stay in sync. New copies inherit the
	# parameter from their source when entering a building later.
	for paint in [game.ridge.paint,game.ridge.earth,game.town.pavement]:_material(paint)
	for group in [game.town.paints,game.surfaces._finishes.values(),
			game.ridge.sight.materials.values(),game.roof_sight.layers.values()]:
		for paint in group:_material(paint)
	for node in game.town.sight.states:
		if node is MeshInstance3D:_material(node.material_override)
	if game.community.in_annex():
		var annex:SubViewport=game.community.annex
		attach_annex(annex,annex.get_node("Visit"))
	meter.visible=settings.fps==1
	meter.text="%d FPS"%Engine.get_frames_per_second()
	frames=0
	elapsed=0.

func attach_annex(view:SubViewport,scene):
	_viewport(view)
	if "reflected" in scene:
		_sun(scene.sun)
		_mirror(scene.reflected)
		scene.land.stream.set_shader_parameter("mirrored",settings.reflection>0)
		if settings.reflection:scene.reflected.render_target_update_mode=SubViewport.UPDATE_ALWAYS
		_post(scene.focus_effect)
		scene.focus_effect.set_shader_parameter("open_shade",settings.shadow==0)
		scene.focus_effect.set_shader_parameter("urban",.71)
		scene.focus_effect.set_shader_parameter("panorama",.33)
	elif "scene" in scene:
		_sun(scene.scene.sun)
		scene.scene.sky.adjustment_enabled=true
		scene.scene.sky.adjustment_saturation=.89
		scene.scene.sky.adjustment_brightness=1.12 if settings.shadow==0 else 1.

func light(distance:float):
	# Cap the nearby shadow projection. In an aerial view the same atlas
	# would cover an entire county and cause coarse, unstable shadows.
	var sun:DirectionalLight3D=game.sunlight
	sun.shadow_enabled=settings.shadow==2 or (settings.shadow==1 and not game.overview)
	if settings.shadow==1:sun.directional_shadow_max_distance=clampf(distance+15.,28.,61.)
	if not sun.shadow_enabled:
		# Keep shaded walls readable even without a directional shadow pass.
		sun.light_energy*=1.04
		game.town_env.ambient_light_energy*=1.12
	game.focus_effect.set_shader_parameter("open_shade",not sun.shadow_enabled)
	game.camera.far=650. if game.overview else maxf(125.,distance+93.)
