extends Node3D
## Short local volumes, independent of the kit's distance fog. Camera at a
## viewpoint or street level sees the same water mist, lit by the same lamps.
const RIPPLE=preload("res://yunxiu/low_cloud.gdshader")
var banks:Array[FogVolume]=[]
var density:Array[ShaderMaterial]=[]
var airborne:=false
var initialized:=false

func bind()->void:
	name="RiverMist"
	airborne=RenderingServer.get_current_rendering_method()=="forward_plus"
	if not airborne:return
	for strength in [1.,1.81,.44]:
		var paint:=ShaderMaterial.new()
		paint.shader=RIPPLE
		paint.set_shader_parameter("breeze",strength)
		density.append(paint)
	place(Vector3(3.2,.69,-5.86),Vector3(7.8,3.73,15.6),0)
	place(Vector3(3.61,.07,8.4),Vector3(7.24,2.07,12.72),0)
	place(Vector3(2.417,.138,-.916),Vector3(3.77,1.822,3.88),1)
	place(Vector3(-12.77,1.78,-9.62),Vector3(15.,6.7,8.76),2)
	place(Vector3(17.62,1.57,-11.41),Vector3(18.,5.91,12.79),2)
	place(Vector3(55.71,.41,10.372),Vector3(14.82,2.97,7.459),0)
	place(Vector3(93.66,.217,8.131),Vector3(8.73,1.689,9.413),0)
	place(Vector3(186.,.26,46.44),Vector3(38.3,1.718,9.75),0)
	place(Vector3(235.76,.148,47.84),Vector3(13.42,2.03,9.45),0)
	place(Vector3(164.1,.114,76.934),Vector3(17.341,1.44,10.114),0)
	place(Vector3(195.66,.291,84.12),Vector3(21.06,1.75,13.11),0)
	place(Vector3(134.,16.96,-136.81),Vector3(8.781,3.82,4.246),1)
	place(Vector3(133.76,19.53,-137.4),Vector3(12.182,5.437,4.51),0)
	place(Vector3(164.58,8.573,-98.71),Vector3(22.71,3.534,14.61),0)
	place(Vector3(210.45,24.347,-168.86),Vector3(17.45,7.311,14.26),0)
	place(Vector3(148.91,30.998,-176.33),Vector3(24.491,8.176,28.965),2)
	place(Vector3(179.99,30.38,-166.133),Vector3(16.1,6.814,21.26),2)
	place(Vector3(116.39,19.128,-151.4),Vector3(18.25,8.011,24.711),2)
	initialized=true

func place(center:Vector3,span:Vector3,kind:int)->void:
	var vol:=FogVolume.new()
	vol.size=span
	vol.position=center
	vol.shape=RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	vol.material=density[kind]
	vol.visible=false
	add_child(vol)
	banks.append(vol)

func adjust(game,film)->void:
	if not initialized:return
	var w=game.world_time
	var env:Environment=film.env
	var active:bool=game.graphics.settings.post>0 and not game.shop.visible and not game.overview and film.inspector=="" and film.manual==0 and not game.ridge.looking
	env.volumetric_fog_enabled=active
	if not active:return
	var cold:float=w.snow
	var dawn:=1.-smoothstep(6.45,10.8,w.hour)
	var dark:float=game.town.night
	var morning:float=lerpf(1.-w.air.x,.34,w.air.y)
	var mist:=clampf(w.air.y*.87+dawn*.82*morning+w.twilight*.28+.13,0.,1.)
	env.volumetric_fog_length=42.
	env.volumetric_fog_detail_spread=2.13
	env.volumetric_fog_density=.00067+.00106*mist
	env.volumetric_fog_sky_affect=0.
	env.volumetric_fog_ambient_inject=.29
	env.volumetric_fog_temporal_reprojection_enabled=false
	env.volumetric_fog_albedo=Color("9db6cf").lerp(Color("858eb2"),dark)
	env.volumetric_fog_anisotropy=.36
	var lead:Vector3=game.hero.position
	var daylight:=Color("d3eefb").lerp(Color("fdccaa"),w.twilight*.52)
	var tint:=daylight.lerp(Color("99b6e1"),clampf(.7*dark+.79*cold,0.,1.))
	var values:=[(.028+.124*mist)*(1.-.26*dark),.174+.041*mist,.038+.098*mist]
	for i in density.size():
		var paint:ShaderMaterial=density[i]
		paint.set_shader_parameter("tint",tint)
		paint.set_shader_parameter("strength",values[i])
	for vol in banks:
		vol.visible=lead.distance_squared_to(vol.position)<pow(36.+maxf(vol.size.x,vol.size.z)*.5,2.)
