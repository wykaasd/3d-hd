extends RefCounted

# The main camera, stream and mountain lake already share one reflection
# viewport. Its layer mask excludes water, and main.gd disables it each frame.
static func reflect(game):
	var water=game.town.river_surface
	var weather=game.world_time
	water.set_shader_parameter("dusk",weather.twilight*(1.-weather.air.x))
	water.set_shader_parameter("cloud",weather.air.x)
	var strength=0.0 if game.overview else _visible(game)
	water.set_shader_parameter("reflected",strength)
	if strength<=.0:return
	var viewport:SubViewport=game.reflected
	var size=game.camera.get_viewport().get_visible_rect().size
	var eye=game.camera.position
	var aim=game.target
	viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	water.set_shader_parameter("reflection",viewport.get_texture())
	water.set_shader_parameter("aspect",size.aspect()/Vector2(viewport.size).aspect())
	var level=-.76+2.*game.flood_height
	game.mirror.position=Vector3(eye.x,level-eye.y,eye.z)
	game.mirror.look_at(Vector3(aim.x,level-aim.y,aim.z))

# Sample the projected footprint instead of drawing the canal reflection all
# the way across town. Fade out at the margin or at long viewing distances.
static func _visible(game) -> float:
	var cam=game.camera
	var size=cam.get_viewport().get_visible_rect().size
	var town=game.town
	var closest=100.
	for y in [1.,.5,0.]:
		for x in [.5,0.,1.]:
			var dir=cam.project_ray_normal(size*Vector2(x,y))
			if dir.y>=-.01:continue
			var distance=(-.38+game.flood_height-cam.position.y)/dir.y
			if distance>97.:continue
			var point=cam.position+dir*distance
			var west=town.profile_at(town.layout.westRiver,point.z)
			var canal=town.profile_at(town.layout.river,point.x)
			var lake=town.profile_at(town.layout.shore,point.x)
			var shore=absf(west.x-point.x)-west.y
			if point.x>94.:shore=minf(shore,minf(absf(canal.x-point.z)-canal.y,lake.x-point.z))
			closest=minf(closest,shore/(.6+.024*distance))
			if closest<=3.:return 1.
	return 1.-smoothstep(3.,6.,closest)

# UV2 holds broad occlusion and warm streaks from lamps and boat cabins.
# Baked once at the water vertices, independent of viewport resolution.
static func shade(point:Vector3,town,water_rocks)->Vector2:
	var plan=town.layout
	var p=Vector2(point.x,point.z)
	if point.x>273. or point.z< -11.:return Vector2.ZERO
	var cold=0.
	var warm=0.
	if point.x<104:
		cold=1.-smoothstep(2.,4.5,absf(point.z-3.))
		warm=(1.-smoothstep(.12,2.21,absf(absf(point.z-3.)-2.34)))*(1.-smoothstep(.31,3.3,absf(absf(point.x-94.)-5.)))
	elif point.z<60:
		for x in plan.bridges:
			var dx=absf(point.x-x)
			if dx>7.:continue
			var width=3. if x==235 else 2.2
			cold=maxf(cold,1.-smoothstep(width-.4,width+2.15,dx))
			# Light the new bridge ends, and the mid-span stone lanterns.
			if x==235:
				var ends=absf(point.z-town.profile_at(plan.river,x).x)
				warm=maxf(warm,(1.-smoothstep(.0,1.8,absf(dx-2.54)))*smoothstep(1.,5.,ends))
			elif x==182:
				var d:=absf(point.z-48.)
				warm=maxf(warm,(1.-smoothstep(.0,2.2,absf(dx-2.59)))*(1.-smoothstep(.44,3.1,minf(d,absf(d-7.15)))))
			else:
				warm=maxf(warm,(1.-smoothstep(.0,1.77,absf(dx-2.08)))*(1.-smoothstep(.4,3.5,absf(absf(point.z-46.)-5.58))))
	else:
		# Contact under the three slips and the two low wings of the quay.
		if p.y>71.0 and p.x>168. and p.x<196.:
			var slip:=minf(absf(p.x-172.),minf(absf(p.x-182.),absf(p.x-192.)))
			var run:=maxf(absf(p.x-182.)-11.,absf(p.y-78.65)-1.1)
			var deck:=maxf(absf(p.x-182.)-2.5,absf(p.y-79.6)-2.1)
			cold=maxf(cold,1.-smoothstep(.05,1.47,minf(minf(run,deck),maxf(slip-1.,p.y-78.6))))
			var glint:=absf(absf(p.x-182.)-2.73)
			warm=maxf(warm,.66*(1.-smoothstep(2.5,5.8,absf(absf(p.x-182.)-6.47)))*(1.-smoothstep(.71,3.,absf(p.y-77.7))))
			warm=maxf(warm,(1.-smoothstep(.05,1.5,glint))*(1.-smoothstep(.3,4.4,absf(p.y-81.55))))
		for x in [172,182,192]:
			if absf(p.x-x)>3.5:continue
			var dz=p.y-1.-town.profile_at(plan.shore,x).x
			cold=maxf(cold,(1.-smoothstep(1.4,3.5,absf(p.x-x)))*(1.-smoothstep(1.7,4.1,dz)))
	for boat in plan.boats:
		var relative=p-Vector2(boat[0],boat[1])
		if relative.length_squared()>31:continue
		var uv=relative.rotated(boat[2]*PI*.5)
		cold=maxf(cold,1.-smoothstep(.7,1.5,(uv/Vector2(3.,1.34)).length()))
		warm=maxf(warm,1.-smoothstep(.0,2.9,(uv+Vector2(1.25,-.64)).length()))
	for stone in water_rocks.get(Vector2i((p/4.).floor()),[]):
		var d=((p-stone[0])*Vector2(1.,1.29)).length()
		cold=maxf(cold,.87*(1.-smoothstep(stone[1]*.68,stone[1]*1.28+.63,d)))
	return Vector2(cold,warm)
