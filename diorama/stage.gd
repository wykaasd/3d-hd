extends Node3D

const S=.04
const WALL_SCALE=[.94,1.03,1.15,1.,.89]
static var survey={}
static func plan(i):
	if i<6:return {}
	if survey.is_empty():
		survey=JSON.parse_string(FileAccess.get_file_as_string("res://diorama/sets/manors.json"))
	return survey.get(str(i),{})
const LANDS=["home","village","town","ridge","ruins","summit"]
const MATERIALS=["solid","wood","leaf","grass","glow","water","falls","stone","roof","gold","cliff","plaster","slate","brocade","silk","paper"]
const Surfaces=preload("res://diorama/surfaces.gd")
const SURFACE=preload("res://diorama/miniature.gdshader")
const LENS=preload("res://diorama/lens.gdshader")
# Shafts terminate at an opening, a landing or a patch of the path. Their
# screen projection follows camera changes including roll-off at the edge.
# Authoring coordinates are x, y (height), z, and the radius at ground level.
const BREAKS=[
	[[199,0,247,35],[386,0,221,46]],
	[[208,8,291,30],[356,3,337,38],[494,3,363,27],[627,-10,293,39],[702,4,393,17],[828,4,176,43],[970,0,364,48],[1039,0,495,25],[532,0,591,33],[390,1,602,23]],
	[[244,0,603,27],[420,0,593,26],[416,-17,736,35],[632,0,376,47],[844,0,348,32],[1007,0,300,20],[681,-16,870,42],[1108,-13,686,36],[864,0,948,19]],
	[[158,35,225,32],[286,28,308,22],[446,18,341,48],[593,6,352,26],[755,32,394,50],[846,14,487,24],[965,50,243,39],[1088,22,378,30],[670,9,620,38],[474,15,675,36],[192,0,659,33]],
	[[550,0,783,56],[778,0,854,28],[421,0,352,43],[545,0,283,24],[733,0,183,57],[915,0,437,40],[1085,0,649,26]],
	[]]
static var library={}
static var heights=PackedFloat32Array()
var camera=Camera3D.new()
var sun=DirectionalLight3D.new()
var sky=Environment.new()
var lens=ShaderMaterial.new()
var layers={}
var mats={}
var wheel:Node3D
var quilt:Node3D
var key=-1
var focus=Vector3.ZERO
var zone:Node3D
var light_points=[]
var width=510.
var yaw=8.
var optics=.8
var night_mix=0.
var m_time=0.
var avatar_point=Vector3.ZERO
var reflection:SubViewport
var reflected_eye:Camera3D
var channel:ShaderMaterial
var previous_eye=Vector3.INF
var previous_frame=-10
const STUDIOS=[1582.,2028.,2510.]
var studio_roofs: Array[Node3D]=[null,null,null]
var shaft_zone=-1
var breaks_nearby=[]
const EXTRA_LIGHT=[
	[[1433,0,330,35],[1618,0,281,32],[1649,0,568,43],[1873,0,413,48],[2079,0,268,25],[2283,0,386,37],[2507,0,233,38],[2663,0,377,39],[2532,4,681,33],[2029,0,679,51],[1516,0,755,39]],
	[[204,0,1204,43],[504,0,1271,31],[663,0,1491,47],[317,0,1711,36],[581,0,1933,41],[861,0,1314,39],[1142,0,1314,29],[1332,0,1385,41],[1173,0,1624,39],[894,0,1718,32],[1060,0,1930,41],[1480,0,1881,25]],
	[[1515,0,1415,41],[1661,0,1224,45],[1807,0,1394,35],[1933,0,1534,33],[1840,0,1824,42],[2214,0,1230,29],[2326,0,1480,45],[2600,42,1354,38],[2523,42,1542,41],[2737,42,1818,34],[2486,42,1964,44]]]
var moored=[]
var ferry
var room_cache=[]

func _ready():
	breaks_nearby=BREAKS[2].duplicate()
	for district in EXTRA_LIGHT:breaks_nearby.append_array(district)
	var env=WorldEnvironment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("86b5c4")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("d6e6ff")
	sky.ambient_light_energy=.79
	sky.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	env.environment=sky
	add_child(env)
	camera.fov=24.
	camera.near=.4
	camera.far=155.
	add_child(camera)
	camera.current=true
	sun.light_color=Color("ffe5b9")
	sun.light_energy=1.05
	sun.shadow_enabled=true
	sun.shadow_bias=.29
	sun.shadow_normal_bias=.0
	sun.shadow_blur=1.4
	sun.directional_shadow_max_distance=62.
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_split_1=.6
	sun.rotation_degrees=Vector3(-49.,-34.,0.)
	add_child(sun)
	var post=MeshInstance3D.new()
	post.layers=2
	post.mesh=QuadMesh.new()
	post.mesh.size=Vector2(2.,2.)
	lens.shader=LENS
	lens.render_priority=126
	post.material_override=lens
	post.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	post.extra_cull_margin=16384
	camera.add_child(post)

func material(kind):
	var id=kind
	if mats.has(id):return mats[id]
	var mat=ShaderMaterial.new()
	mat.shader=SURFACE
	mat.set_shader_parameter("kind",maxi(MATERIALS.find(kind),0))
	if key in library:
		library[key].surface.apply(mat)
		mat.set_shader_parameter("zone",key)
	mats[id]=mat
	return mat

static func set_name_for(i):
	if i<6:return LANDS[i]
	return "rooms/%s%02d"%[["unit","loft","court"][int(i/100)],i%100-6]

static func geometry(i):
	if library.has(i):return library[i]
	var path="res://diorama/sets/"+set_name_for(i)+".meshbin"
	var file=FileAccess.open(path,FileAccess.READ)
	if not file:
		push_error("Missing scenery "+path)
		return {"meshes":[],"lights":[],"surface":Surfaces.new()}
	var header=JSON.parse_string(file.get_buffer(file.get_32()).get_string_from_utf8())
	var surface=Surfaces.new()
	surface.open(set_name_for(i),file.get_length(),header.parts.size())
	var meshes=[]
	for row in header.parts:
		var raw=file.get_32()
		var buf=file.get_buffer(file.get_32()).decompress(raw,FileAccess.COMPRESSION_DEFLATE)
		var count=int(row[2])
		var a=[]
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX]=buf.slice(0,count*12).to_vector3_array()
		a[Mesh.ARRAY_NORMAL]=buf.slice(count*12,count*24).to_vector3_array()
		a[Mesh.ARRAY_COLOR]=buf.slice(count*24,count*40).to_color_array()
		a[Mesh.ARRAY_INDEX]=buf.slice(count*40).to_int32_array()
		surface.frames(a,count)
		var m=ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		meshes.append([row[0],row[1],m])
	surface.upload()
	library[i]={"meshes":meshes,"lights":header.lights,"surface":surface}
	return library[i]

func build(i):
	var root=Node3D.new()
	root.name=LANDS[i] if i<6 else "Room%d"%i
	root.visible=false
	add_child(root)
	layers[i]=root
	var data=geometry(i)
	var groups={}
	for part in data.meshes:
		var group=part[0]
		var kind=part[1]
		if not groups.has(group):
			var branch=Node3D.new()
			branch.name=group
			root.add_child(branch)
			groups[group]=branch
			if group.begins_with("hide_lid"):studio_roofs[int(group.right(1))]=branch
			if group=="hide_skiff_439":ferry=branch
			elif group.begins_with("hide_skiff_"):moored.append(branch)
			if group=="sleep_blanket":
				quilt=branch
				quilt.visible=false
			if group=="wheel":
				wheel=branch
				wheel.position=Vector3(551,28,263)*S
		var mesh=MeshInstance3D.new()
		mesh.mesh=part[2]
		mesh.name=kind
		mesh.position=-groups[group].position
		mesh.material_override=material(kind)
		if group in ["land_oldRiver","water_meadow","jade_lake"] and kind=="water" and DisplayServer.get_name()!="headless":
			make_mirror(mesh)
		var floor_only=group in ["water_meadow","dust_and_paving","QingheAvenues","TwelveHours","Needlework","OldPineFloor","old_pilgrim_stones"] or group.begins_with("land_")
		mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if floor_only or group=="portico" or kind in ["water","falls","glow","grass","paper"] else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		groups[group].add_child(mesh)
	var key_light=false
	for q in data.lights:
		var light=OmniLight3D.new()
		light.position=Vector3(q[0],q[1],q[2])*S
		light.light_color=Color8(int(q[3]),int(q[4]),int(q[5]))
		light.omni_range=q[6]*S
		light.omni_attenuation=1.16
		light.light_energy=q[7]
		light.light_specular=.1
		if i>=6 and i<206 and not key_light and q[1]>39. and absf(q[0])<109. and q[7]>=1.:
			light.shadow_enabled=true
			light.shadow_bias=.09
			light.shadow_normal_bias=.42
			light.shadow_blur=1.58
			light.shadow_opacity=.58
			key_light=true
		root.add_child(light)
		light_points.append([i,light,q[7]])

func make_mirror(mesh):
	if channel:
		mesh.layers=2
		mesh.material_override=channel
		return
	reflection=SubViewport.new()
	reflection.size=Vector2i(512,288)
	reflection.render_target_update_mode=SubViewport.UPDATE_DISABLED
	reflection.positional_shadow_atlas_size=0
	add_child(reflection)
	reflected_eye=Camera3D.new()
	reflected_eye.cull_mask=1
	reflected_eye.fov=camera.fov
	reflected_eye.near=camera.near
	reflected_eye.far=camera.far
	reflection.add_child(reflected_eye)
	reflected_eye.current=true
	channel=ShaderMaterial.new()
	channel.shader=preload("res://diorama/embers.gdshader")
	channel.set_shader_parameter("mirror",reflection.get_texture())
	mesh.layers=2
	mesh.material_override=channel

func reflect_canal(p,time):
	if not reflection:return
	channel.set_shader_parameter("phase",time)
	var visibility=smoothstep(393.,600.,p.y) if key==2 else 1.-smoothstep(354.,525.,absf(p.x-580.)) if key==1 else 1.
	channel.set_shader_parameter("opacity",visibility)
	if visibility<=0.:return
	var moved=camera.position.distance_squared_to(previous_eye)>.001
	var frame=Engine.get_process_frames()
	if not moved and frame-previous_frame<5:return
	previous_eye=camera.position
	previous_frame=frame
	var eye=camera.position
	var twice_level=[0.,-.96,-1.6,0.][key]
	eye.y=twice_level-eye.y
	var point=focus
	point.y=twice_level-point.y
	reflected_eye.position=eye
	reflected_eye.look_at(point,Vector3.UP)
	reflection.render_target_update_mode=SubViewport.UPDATE_ONCE

func show_set(i):
	if key==i:return
	if zone:zone.visible=false
	key=i
	if not layers.has(i):build(i)
	if i>=6:
		room_cache.erase(i)
		room_cache.append(i)
		if room_cache.size()>3:
			var old=room_cache.pop_front()
			light_points=light_points.filter(func(q):return q[0]!=old)
			layers[old].queue_free()
			layers.erase(old)
			library.erase(old)
	zone=layers[i]
	zone.visible=true
	if zone.has_node("portico"):zone.get_node("portico").visible=false
	lens.set_shader_parameter("adapt",0.)
	var climate=i if i<6 else 1 if i>=206 else 0
	var layout=plan(i)
	var room_light=i>=6 and i<206 and library[i].surface.has_windows
	for mat in mats.values()+[lens]:
		mat.set_shader_parameter("chamber",1. if room_light else 0.)
		if room_light:
			var rays=layout.window_ray
			mat.set_shader_parameter("window_ray",Vector4(rays[0],rays[1],rays[2],rays[3]))
			mat.set_shader_parameter("shutter",int(layout.shutter))
	for mat in mats.values():
		library[i].surface.apply(mat)
		mat.set_shader_parameter("zone",climate)
		mat.set_shader_parameter("garden_sill",(layout.get("wall",96)-7.)*S if layout.get("window","")=="river" else 0.)
	library[i].surface.apply(lens)
	lens.set_shader_parameter("zone",climate)
	lens.set_shader_parameter("inside",0.)
	shaft_zone=-1
	place_sun(BREAKS[i] if i<6 else [[-24,0,28,26],[59,1,2,17],[-93,2,44,19]])
	if room_light:place_sun([])
	if channel:
		channel.set_shader_parameter("zone",i)
		library[i].surface.apply(channel)
		previous_eye=Vector3.INF
	sky.ambient_light_energy=.635 if i<6 else .62
	sun.light_energy=.71 if i==0 else .598
	sun.rotation_degrees=Vector3(-43.,-129.,0.) if i==0 else Vector3(-48.,-55.,0.)
	lens.set_shader_parameter("haze",[.12,.198,.188,.455,.451,.34][climate])
	lens.set_shader_parameter("heat",1. if climate<2 else .75 if i==2 else .43)
	if i>=6:sun.rotation_degrees=Vector3(-54.,-34. if i>=206 else -68.,0.)
	if room_light:
		var ray=layout.window_ray
		sun.rotation=Vector3(-atan2(1.,Vector2(ray[0],ray[1]).length()),atan2(ray[0],-ray[1]),0.)

func open_eave(u):
	lens.set_shader_parameter("adapt",1.-smoothstep(.03,.77,u))
	if not zone.has_node("portico"):return
	var part=zone.get_node("portico")
	part.visible=u<.45
	if not part.visible:return
	var f=smoothstep(.02,.45,u)
	part.position.y=S*55.*f

func place_sun(sources):
	var openings=PackedVector4Array()
	for b in sources:openings.append(Vector4(b[0],b[1],b[2],b[3])*S)
	lens.set_shader_parameter("opening_count",openings.size())
	openings.resize(12)
	lens.set_shader_parameter("openings",openings)

static func room(p):
	for x in STUDIOS:
		if absf(p.x-x)<82. and p.y<250. and p.y>88.:
			return smoothstep(88.,117.,p.y)*(1.-smoothstep(207.,250.,p.y))*(1.-smoothstep(47.,82.,absf(p.x-x)))
	return 0.

static func altitude(i,p):
	if i==4:return preload("res://river/ruins/sites.gd").altitude(p)
	if i==1 and p.y>=313 and p.y<=404 and absf(p.x-615.)<99.:
		return 22.*(1.-pow((p.x-615.)/99.,2.))*clampf((p.y-313.)/24.,0.,1.)
	if i==1:return preload("res://river/portraits/terrain.gd").altitude(p)
	if i==2:return preload("res://river/canal.gd").altitude(p)
	if i!=3:return 0.
	if heights.is_empty():
		heights=FileAccess.get_file_as_bytes("res://diorama/sets/ridge.height").to_float32_array()
		if heights.is_empty():return 0.
	var x=clampf(p.x*.25,0.,327.9999)
	var z=clampf(p.y*.25,0.,235.9999)
	var index=int(z)*329+int(x)
	var u=x-floorf(x)
	var v=z-floorf(z)
	return lerpf(lerpf(heights[index],heights[index+1],u),lerpf(heights[index+329],heights[index+330],u),v)

func xyz(p,dy=0.):
	return Vector3(p.x,altitude(key,p)+dy,p.y)*S

func compose(p,span=490.,pitch=36.,spin=8.,lift=20.,time=0.,target=null):
	m_time=time
	width=span
	yaw=spin
	focus=xyz(p,lift)
	avatar_point=xyz(p if target==null else target,21.)
	var rad=deg_to_rad(pitch)
	var dir=deg_to_rad(spin)
	var axis=Vector3(sin(dir)*cos(rad),sin(rad),cos(dir)*cos(rad))
	var distance=span*S*.28125/tan(deg_to_rad(camera.fov*.5))
	camera.position=focus+axis*distance
	camera.look_at(focus,Vector3.UP)
	if key in [1,2]:preload("res://diorama/horizons.gd").update(self,time)
	if key in [1,2,3]:
		reflect_canal(p,time)
	if key==2:
		var walker=p if target==null else target
		# A shaft just across a bridge must remain lit when changing wards.
		var cell=(p/96.).floor()
		var area=int(cell.x+cell.y*64.)
		if area!=shaft_zone:
			shaft_zone=area
			var centre=cell*96.+Vector2(48.,48.)
			breaks_nearby.sort_custom(func(a,b):
				return centre.distance_squared_to(Vector2(a[0],a[2]))<centre.distance_squared_to(Vector2(b[0],b[2])))
			place_sun(breaks_nearby.slice(0,12))
		var opened=room(walker)
		lens.set_shader_parameter("inside",opened)
		# Enter the interior only once the feet cross the shop threshold.
		# From the street and on all bridges roofs stay fully opaque.
		for i in studio_roofs.size():
			var inside=absf(walker.x-STUDIOS[i])<82. and walker.y>=88. and walker.y<220.
			studio_roofs[i].visible=not inside
		for i in moored.size():
			moored[i].position=Vector3(sin(time*.43+i)*2.,sin(1.36*time+i*4.)*1.14,cos(time*.55+2*i)*1.7)*S
	sun.directional_shadow_max_distance=distance+span*S*.72
	lens.set_shader_parameter("focus",distance)
	lens.set_shader_parameter("eye_point",avatar_point)
	lens.set_shader_parameter("width",span*S)
	lens.set_shader_parameter("lens",optics)
	lens.set_shader_parameter("phase",time)
	for m in mats.values():
		m.set_shader_parameter("phase",time)
	if wheel:wheel.rotation.z=-.3*time
	for entry in light_points:
		if entry[0]==key:
			entry[1].light_energy=.71*entry[2]*(1.+.048*sin(time*6.93+entry[1].position.x)+.022*sin(time*9.6))

func illumination(moon,evening):
	var within=key>=6 and key<206
	var darkness=moon*(.52 if key==0 else .89 if within else 1.)
	night_mix=darkness
	var dusk=sin(PI*moon) if key!=0 else 0.
	sun.light_color=Color("ffe2b1").lerp(Color("93bdfd"),darkness).lerp(Color("ff9961"),dusk*.88)
	sky.ambient_light_color=Color("b3d2f1").lerp(Color("8da3ce"),darkness).lerp(Color("b8a4c4"),dusk*.4)
	sky.background_color=Color("86b5c4").lerp(Color("233859"),darkness)
	sun.light_energy=(.735 if key==0 else .641)*lerpf(1.,.475,darkness)*(1.+.23*dusk)
	lens.set_shader_parameter("twilight",lerpf(evening,.74,darkness))
	lens.set_shader_parameter("moon",darkness)
	for mat in mats.values():mat.set_shader_parameter("moon",darkness)
	if channel:channel.set_shader_parameter("night",darkness)
	if darkness>0.:
		for entry in light_points:
			if entry[0]==key:entry[1].light_energy*=1.+darkness*.68
	if within:
		sky.ambient_light_energy=lerpf(.55,.32,darkness)
		sky.ambient_light_color=Color("9cbee9").lerp(Color("839ed5"),darkness)
		sun.light_energy=lerpf(.30,.14,darkness)
		lens.set_shader_parameter("twilight",lerpf(.052,.46,darkness))
		for entry in light_points:
			if entry[0]==key:entry[1].light_energy*=lerpf(.66,1.28,darkness)
	elif key>=206:sky.ambient_light_energy=.61

func uv(p,dy=0.):
	var v=xyz(p,dy)
	if camera.is_position_behind(v):return Vector2(-500,-500)
	return camera.unproject_position(v)

func ground_at(screen):
	var start=camera.project_ray_origin(screen)/S
	var v=camera.project_ray_normal(screen)
	var pt=start-v*(start.y/v.y)
	if key==2 and pt.x>2275. and pt.z>1100.:
		# A steep retaining wall has two intersections. Check the exposed
		# upper terrace first, before bisection finds the hidden road below.
		var terrace=start+v*((42.-start.y)/v.y)
		if terrace.x>=2410. and terrace.z>=1250. and (pt.z>1191. or focus.y/S>48.):
			return Vector2(terrace.x,terrace.z)
		# The four flights are planes of slope 0.42 surrounded by vertical
		# retaining walls. Test each ray/plane hit against its actual footprint.
		for along_x in [true,false]:
			var axis=v.x if along_x else v.z
			var rise=.42*((pt.x-2310.) if along_x else (pt.z-1150.))
			var height=rise/(1.-.42*axis/v.y)
			if height<=0. or height>=42.:continue
			var hit=pt+v*(height/v.y)
			var floor_point=Vector2(hit.x,hit.z)
			if absf(altitude(2,floor_point)-height)<.006:return floor_point
		if absf(altitude(2,Vector2(pt.x,pt.z)))<.001:return Vector2(pt.x,pt.z)
	if key in [3,4]:
		# The arch crosses the ravine. Start on the player's level to select
		# the deck when the same ray also intersects the water below it.
		pt=start+v*clampf((focus.y/S-start.y)/v.y,0.,5000.)
		for j in 18:
			var e=pt.y-altitude(key,Vector2(pt.x,pt.z))
			if absf(e)<.01:break
			pt+=v*(-.85*e/v.y)
	elif key in [1,2]:
		# Bisect along the ray. Near the bridge stairs a change in ground
		# height is almost parallel to the ray, so fixed steps converge slowly.
		var a=maxf(0.,((22. if key==1 else 55.)-start.y)/v.y)
		var b=((0. if key==1 else -9.)-start.y)/v.y
		for j in 19:
			var mid=(a+b)*.5
			pt=start+v*mid
			if pt.y>altitude(key,Vector2(pt.x,pt.z)):a=mid
			else:b=mid
	return Vector2(pt.x,pt.z)
