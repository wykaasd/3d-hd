extends Node3D
## Two sparse volumes. GPU positions are world locked and wrap outside the
## view. Character, lamps and roofs all occlude the same physical flakes.
const FLAKES=preload("res://yunxiu/flakes.gdshader")
const STREAKS=preload("res://yunxiu/streaks.gdshader")
var bands:Array[MultiMeshInstance3D]=[]
var paints:Array[ShaderMaterial]=[]

func bind()->void:
	name="Weather"
	var seeds:=RandomNumberGenerator.new()
	seeds.seed=15038
	for wet in [false,true]:
		var volume:=MultiMesh.new()
		volume.transform_format=MultiMesh.TRANSFORM_3D
		volume.use_custom_data=true
		volume.instance_count=10324 if wet else 5392
		volume.visible_instance_count=0
		volume.mesh=QuadMesh.new()
		volume.custom_aabb=AABB(Vector3(-28.,-17.,-28.),Vector3(56.,34.,56.))
		for i in volume.instance_count:
			volume.set_instance_transform(i,Transform3D.IDENTITY)
			volume.set_instance_custom_data(i,Color(seeds.randf(),seeds.randf(),seeds.randf(),seeds.randf()))
		var batch:=MultiMeshInstance3D.new()
		batch.name="Rain" if wet else "Snow"
		batch.multimesh=volume
		batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.layers=2
		var paint:=ShaderMaterial.new()
		paint.shader=STREAKS if wet else FLAKES
		batch.material_override=paint
		add_child(batch)
		bands.append(batch)
		paints.append(paint)
		batch.visible=false

func follow(game)->void:
	var time=game.world_time
	visible=not game.shop.visible and not game.inside and not game.overview and game.film.inspector=="" and not game.ridge.looking
	if not visible:return
	position=game.hero.global_position.lerp(game.camera.global_position,.24)+Vector3.UP*2.3
	var density:=1. if game.graphics.settings.post>0 else .66
	for i in bands.size():
		var amount:float=time.air.w if i==0 else time.air.z
		var band:=bands[i]
		band.visible=amount>.002
		if not band.visible:continue
		band.multimesh.visible_instance_count=roundi(band.multimesh.instance_count*amount*density)
		paints[i].set_shader_parameter("clock",game.clock)
		paints[i].set_shader_parameter("dusk",game.town.night)
		paints[i].set_shader_parameter("lead",game.hero.global_position+Vector3.UP*1.01)
