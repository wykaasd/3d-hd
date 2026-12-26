extends RefCounted

const START = 182*1440+460
const HOURS = ["子","丑","寅","卯","辰","巳","午","未","申","酉","戌","亥"]
const MONTHS = ["初春","仲春","暮春","初夏","盛夏","暮夏","初秋","仲秋","深秋","初冬","隆冬","暮冬"]
const PRESETS = [345,460,720,980,1095,1215,1400]
var minutes = float(START)
var preview = -1.0
var manual = -1
var day = 0
var minute = 0
var hour = 0.0
var month = 0
var season = 0
var daylight = 1.0
var twilight = 0.0
var darkness = 0.0
var year = 1073
const WEATHER = ["晴","多云","薄雾","小雨","大雨","雷雨","小雪","大雪"]
const FORECASTS = [
	[0,0,0,1,1,2,3,3,3,4],
	[0,0,0,1,1,3,4,4,5,5],
	[0,0,0,0,0,1,1,2,3,4],
	[0,0,0,1,1,2,6,6,7,7]
]
const AIR = [
	Vector4.ZERO,Vector4(.64,.08,0,0),Vector4(.58,.93,0,0),
	Vector4(.77,.22,.42,0),Vector4(.93,.39,1,0),Vector4(1,.54,1,0),
	Vector4(.58,.24,0,.45),Vector4(.84,.61,0,1)
]
var weather=0
var air=Vector4.ZERO
var wet=0.
var snow=0.
var spring=0.
var summer=0.
var winter=0.

func forecast(slot):
	if slot in [1092,1093]: return 0
	var period=posmod(floori(slot/540.),4)
	var result=FORECASTS[period][posmod(hash("qingxi"+str(slot)),10)]
	if result==2 and posmod(slot,6) in [2,3,4]: return 1
	return result

func climate(current):
	var slot=floori(current/240.)
	var elapsed=fposmod(current,240.)
	weather=manual if manual>=0 else forecast(slot)
	var last=AIR[forecast(slot-1)]
	air=AIR[weather] if manual>=0 else last.lerp(AIR[weather],smoothstep(0.,14.,elapsed))
	wet=air.z
	if manual<0: wet=maxf(wet,last.z*(1.-smoothstep(0.,89.,elapsed)))
	var phase=fposmod(current/1440.,360.)
	spring=smoothstep(0.,22.,phase)*(1.-smoothstep(70.,109.,phase))
	summer=smoothstep(70.,109.,phase)*(1.-smoothstep(158.,203.,phase))
	winter=smoothstep(235.,302.,phase) if phase>180 else 1.-smoothstep(0.,22.,phase)
	snow=maxf(winter*.79,air.w)
	if manual<0: snow=maxf(snow,last.w*(1.-smoothstep(0.,185.,elapsed)))

func _init():
	refresh()

func restore(value):
	minutes = float(value) if (value is float or value is int) and value>=0 else float(START)
	preview=-1
	manual=-1
	refresh()

func tick(delta):
	if preview<0:
		minutes+=delta
		refresh()

func refresh():
	var current=minutes if preview<0 else preview
	climate(current)
	day=floori(current/1440)
	minute=int(current)%1440
	hour=fposmod(current,1440.0)/60.
	year=1073+floori(day/360.)
	month=floori(day/30.)%12
	season=floori(month/3.)
	daylight=smoothstep(4.85,7.5,hour)*(1.-smoothstep(16.8,19.7,hour))
	twilight=smoothstep(4.7,5.9,hour)*(1.-smoothstep(6.,7.7,hour))+smoothstep(16.4,18.15,hour)*(1.-smoothstep(18.2,19.7,hour))
	darkness=1.-smoothstep(4.8,6.6,hour)*(1.-smoothstep(17.45,19.75,hour))

func cycle(code):
	if preview<0: preview=float(day*1440+minute)
	match code:
		KEY_F6:
			var later=PRESETS.filter(func(mark):return mark>minute)
			preview=day*1440+(later[0] if later else PRESETS[0])
		KEY_F7:
			preview=(day-day%360+((season+1)%4)*90+43)*1440+minute
		KEY_F8:
			manual=(weather+1)%WEATHER.size()
		KEY_F9:
			preview=-1
			manual=-1
	refresh()

func date_text():
	return "天元 %d 年  %d 月 %d 日" % [year,month+1,day%30+1]

func time_text():
	return "%s时  %02d:%02d" % [HOURS[floori((minute+60)/120.)%12],floori(minute/60.),minute%60]

var canopies=[]
var leaf_textures={}
var fields=[]
var soil=[]
var last_palette=Vector4(-1,-1,-1,-1)

func bind_land(game):
	var textures={}
	for sprite in game.town.tree_groups:
		var texture=game.town.tree_groups[sprite]
		if not textures.has(texture): textures[texture]=canopy(texture,true)
		sprite.material_override=textures[texture]
	for batch in game.land.get_node("Village").get_children():
		var material=batch.material_override
		if material is ShaderMaterial:
			if not material in fields: fields.append(material)
			continue
		if not material is StandardMaterial3D or not material.albedo_texture: continue
		var texture=material.albedo_texture
		var name=texture.resource_path.get_file()
		if name in ["maple.webp","camphor.webp","bamboo.webp","willow.webp"]:
			batch.material_override=canopy(texture,false)
		elif name in ["map_17.png","map_29.png","map_30.png","map_31.png","map_32.png","thatch.webp"]:
			if not soil.any(func(row): return row[0]==material):
				soil.append([material,material.albedo_color])

func canopy(texture,face_camera):
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://canopy.gdshader")
	# The village and street use the same four source sheets. Share mipmaps.
	if not leaf_textures.has(texture):
		leaf_textures[texture]=texture
		if not texture.has_mipmaps():
			var source=texture.get_image()
			if source!=null and not source.is_compressed() and source.generate_mipmaps()==OK:
				leaf_textures[texture]=ImageTexture.create_from_image(source)
	paint.set_shader_parameter("leaves",leaf_textures[texture])
	paint.set_shader_parameter("maple",texture.resource_path.ends_with("maple.webp"))
	paint.set_shader_parameter("face_camera",face_camera)
	canopies.append(paint)
	return paint

func recolor(game):
	var palette=Vector4(spring,summer,maxf(winter,snow),darkness).snapped(Vector4.ONE*.01)
	if last_palette==palette: return
	last_palette=palette
	for surface in canopies+fields: surface.set_shader_parameter("climate",palette)
	for row in soil:
		var tone=row[1].lerp(Color("d6ebce"),spring*.28).lerp(Color("bae38d"),summer*.25)
		row[0].albedo_color=tone.lerp(Color("e1eeff"),palette.z)
	game.town.litter.visible=season==2 or season==0
	for petal in game.town.leaves: petal.visible=game.town.litter.visible
	var petals=game.town.litter.multimesh.mesh.material
	petals.albedo_color=Color("ffb2d1") if season==0 else Color("e88a32")
	petals.emission=Color("b8778a") if season==0 else Color("a2470c")

func figure_light(point:Vector2,shop:bool)->Color:
	# Unlit pixel sheets need the same blue skylight and window warmth as
	# the meshes, but the hue of a face should survive an overcast sunset.
	if shop:return Color("fff8ed").lerp(Color("ffe4c8"),darkness*.69)
	var porch=1.-smoothstep(1.8,4.65,point.distance_to(Vector2(-3.4,-.52)))
	var tint=Color.WHITE.lerp(Color("ced8e5"),air.x*.83)
	tint=tint.lerp(Color("ffd7b4"),twilight*(.55-.29*air.x))
	return tint.lerp(Color("93b0e1").lerp(Color("ffddb1"),porch),darkness)

func illuminate(game,district,distance):
	recolor(game)
	var env=game.town_env
	var sun=game.sunlight
	var night=Color("354d83")
	var mist=Color("e3d5b8").lerp(Color(.72,.78,.84),district)
	var shade=Color("b1c3dc").lerp(Color(.55,.66,.88),district)
	env.fog_light_color=night.lerp(mist,daylight).lerp(Color("ffaf80"),twilight*(.56+.22*district))
	env.ambient_light_color=Color("526bb4").lerp(shade,daylight).lerp(Color("ac84a2"),twilight*.47)
	env.ambient_light_energy=lerpf(.34,.54-.065*district,daylight)
	sun.light_color=Color("98caff").lerp(Color("ffe4bc"),daylight).lerp(Color("ffa560"),twilight)
	sun.light_energy=lerpf(.18,.74+.12*district,daylight)+twilight*.26
	var arc=clampf((hour-5.)/14.,0.,1.)
	sun.rotation_degrees=Vector3(-13.-46.*sin(arc*PI)-darkness*23.,lerpf(-88,88,arc)+92.*smoothstep(19.,24.,hour)-92.*(1.-smoothstep(0.,5.,hour)),0)
	sun.directional_shadow_max_distance=260. if game.overview else maxf(36.,distance+25.)
	var town_light=game.in_town and not game.shop.visible
	for canopy_paint in canopies:
		canopy_paint.set_shader_parameter("sky_light",Vector2(twilight*(1.-air.x),air.x))
	for grain in fields:
		grain.set_shader_parameter("sky_light",Vector2(twilight*(1.-air.x),air.x))
	sun.directional_shadow_blend_splits=true
	sun.shadow_blur=1.51+.14*district+.26*air.x
	sun.shadow_opacity=.97-.11*daylight-air.x*.32
	game.hearth.light_energy=.54+.94*darkness+.19*air.x
	game.porch_lamp.light_energy=(.81*darkness+.26*twilight)*(1.+.024*sin(game.clock*3.8))
	game.porch_lamp.visible=game.porch_lamp.light_energy>.01 and game.hero.position.x<12.
	game.hearth.visible=game.hero.position.x<12.
	game.fill_light.light_energy=.05+.09*daylight
	game.sky.modulate=Color("203665").lerp(Color.WHITE,daylight).lerp(Color("ffa98a"),twilight*.67)
	env.fog_depth_begin=distance-21 if game.overview else 18.8+district*6
	env.fog_depth_end=distance+106 if game.overview else 34+district*17
	env.fog_light_color=env.fog_light_color.lerp(Color("7f93a6").lerp(Color("293e63"),darkness),air.x*.72)
	env.fog_depth_begin-=air.y*(8.0 if game.overview else 4.1)
	env.fog_depth_end-=air.y*(48. if game.overview else 10.)
	if not game.overview and not game.shop.visible:
		# Keep the foreground out of fog when zooming past the doorway.
		env.fog_depth_begin=maxf(env.fog_depth_begin,distance+2.1)
		env.fog_depth_end=maxf(env.fog_depth_end,env.fog_depth_begin+12.)
		env.ambient_light_energy+=(1.-district)*(.039*daylight+.068*air.x)
		game.fill_light.light_energy+=(1.-district)*daylight*.032
	if town_light:
		# Start the mist behind the player, including at the widest street zoom.
		env.fog_depth_begin+=19. if game.overview else maxf(4.,distance-23.)
		env.fog_depth_end+=50. if game.overview else maxf(17.,distance-10.)
		env.fog_light_color=env.fog_light_color.lerp(Color("9eacaa"),daylight*.32)
		env.ambient_light_color=env.ambient_light_color.lerp(Color("a9bcca"),daylight*.62)
		env.ambient_light_energy+=.049*daylight+air.x*.065
		sun.light_color=sun.light_color.lerp(Color("ffe3bb"),daylight*.34)
		sun.light_energy*=.83
		game.fill_light.light_energy+=daylight*.033
		var cast=-sun.global_basis.z
		var offset=Vector2(cast.x,cast.z)*3.4/maxf(.64,-cast.y)
		game.town.pavement.set_shader_parameter("canopy_cast",Vector3(offset.x,offset.y,daylight*(1.-air.x*.91)))
	sun.light_energy*=1.-air.x*.73
	game.town.night=darkness
	game.stream_surface.set_shader_parameter("night",darkness)
	game.stream_surface.set_shader_parameter("frost",winter)
	game.stream_surface.set_shader_parameter("dusk",twilight*(1.-air.x))
	game.stream_surface.set_shader_parameter("cloud",air.x)
	game.stream_surface.set_shader_parameter("rain",air.z)
	game.mirror.environment.background_color=env.fog_light_color.lerp(Color("697f8d"),.18)
	game.mirror.environment.ambient_light_color=env.ambient_light_color
	game.mirror.environment.ambient_light_energy=env.ambient_light_energy
	game.town.pavement.set_shader_parameter("green",maxf(summer,spring))
	game.town.pavement.set_shader_parameter("night",darkness)
	game.town.pavement.set_shader_parameter("wet",wet)
	game.town.pavement.set_shader_parameter("snow",snow)
	game.town.river_surface.set_shader_parameter("night",darkness)
	game.town.river_surface.set_shader_parameter("frost",winter)
	game.town.river_surface.set_shader_parameter("rain",air.z)
	for surface in game.town.paints:
		surface.set_shader_parameter("snow",snow)
		surface.set_shader_parameter("wet",wet)
	if game.focus_effect:
		game.focus_effect.set_shader_parameter("night",darkness)
		game.focus_effect.set_shader_parameter("dusk",twilight*(1.-air.x))
		game.focus_effect.set_shader_parameter("rain",0. if game.inside else air.z)
		game.focus_effect.set_shader_parameter("flakes",0. if game.inside else air.w)
		game.focus_effect.set_shader_parameter("storm",weather==5 and not game.inside)
		game.focus_effect.set_shader_parameter("seconds",game.clock)

func on_duty(actor):
	if not actor.get("town",false):
		return actor.name=="陌生少年" or hour>=5. and hour<21.5
	var identity=int(actor.kind.trim_prefix("qh_"))
	match actor.name:
		"巡丁韩武","东门卫","值门弟子","卫执事": return true
		"何玉麒","陆掌柜","余茶娘","周戏倌","卖伞人","青衫客","信使江川","舟子阿榆":
			return hour>=6. and hour<23.5
		"方药师","小药童": return hour>=7. and hour<18.5 and (hour<12. or hour>=13.)
		"渔家小弟","卖鱼翁","江小渔": return hour>=5. and hour<16.
	if actor.height<1.4: return hour>=6.65 and hour<18.25 and air.z<.78
	if identity%6==0: return hour>=7. and hour<22.75
	return hour>=5.8+(identity%5)*.29 and hour<17.5+(identity%8)*.41

func rest_target(index):
	if index==0: return minutes+120.
	if index==1: return (day+int(minute>=1080))*1440.+1080.
	return (day+1)*1440.+420.
