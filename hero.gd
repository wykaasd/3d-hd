extends Node3D

var sheet: Texture2D
const DIRECTIONS := ["front", "frontRight", "right", "backRight", "back", "backLeft", "left", "frontLeft"]
const FRAME_SIZE := Vector2i(156, 128)
const PIXEL_SIZE := 0.016
const WALK_SPEED := 3.2
const RUN_SPEED := 5.35
const QINGHE := preload("res://qinghe.gd")
var blocks = []
var in_shop=false
var interior
var room_grid=AStarGrid2D.new()
var village_grid = AStarGrid2D.new()
var town_grid = AStarGrid2D.new()
var ridge
var heading = Vector2.DOWN
var view_angle = 0.0
var route = []
var sprite: AnimatedSprite3D
var facing := 0
var current_action := "idle"
var shadow_mesh: MeshInstance3D

func _ready() -> void:
	_prepare_navigation()
	sprite = AnimatedSprite3D.new()
	sprite.name = "HeroSprite"
	dress({"衣装":"","兵器":"","背饰":""})
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.shaded = false
	sprite.double_sided = true
	sprite.pixel_size = PIXEL_SIZE
	sprite.centered = true

	sprite.position = Vector3(0.0, (116.0 - 64.0) * PIXEL_SIZE, 0.0)
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	_add_blob_shadow()
	sprite.play("idle_front")

func _add_blob_shadow() -> void:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color(0.05, 0.04, 0.03, 0.58), Color(0.05, 0.04, 0.03, 0.25), Color(0.05, 0.04, 0.03, 0.0)])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 128
	texture.height = 128
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var quad := QuadMesh.new()
	quad.size = Vector2(1.8, 1.05)
	shadow_mesh = MeshInstance3D.new()
	shadow_mesh.name = "BlobShadow"
	shadow_mesh.mesh = quad
	shadow_mesh.material_override = material
	shadow_mesh.rotation.x = -PI / 2.0
	shadow_mesh.position = Vector3(0.0, 0.025, 0.0)
	shadow_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow_mesh)

func _build_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")
	for direction_index in 8:
		_add_animation(frames, "idle", direction_index, 4, 0, 3.0)
		_add_animation(frames, "walk", direction_index, 8, 4, 16.0)
		_add_animation(frames, "run", direction_index, 8, 12, 18.0)
	return frames

func _add_animation(frames: SpriteFrames, action_name: String, direction_index: int, count: int, start_column: int, fps: float) -> void:
	var animation_name := "%s_%s" % [action_name, DIRECTIONS[direction_index]]
	frames.add_animation(animation_name)
	frames.set_animation_speed(animation_name, fps)
	frames.set_animation_loop(animation_name, true)
	for frame_index in count:
		var atlas := AtlasTexture.new()
		atlas.atlas = sheet
		atlas.region = Rect2((start_column + frame_index) * FRAME_SIZE.x, direction_index * FRAME_SIZE.y, FRAME_SIZE.x, FRAME_SIZE.y)
		atlas.filter_clip = true
		frames.add_frame(animation_name, atlas)

func dress(gear):
	var clothes = gear["衣装"] if gear["衣装"] else "linen"
	var weapon = gear["兵器"] if gear["兵器"] else "none"
	var skin = load("res://art/%s_%s_%d.png" % [clothes,weapon,int(gear["背饰"]=="pack")])
	if skin != sheet:
		sheet = skin
		sprite.sprite_frames = _build_frames()
		sprite.play("idle_"+DIRECTIONS[facing])

func floor_at(point):
	if in_shop: return interior.floor_at(point)
	var left = point.x
	var depth = point.y
	if depth < -70 and ridge: return ridge.elevation(point)
	if left>QINGHE.WEST: return QINGHE.elevation(point)
	if left < -9.3 or depth < -6.6 or depth > 7.35: return -1
	if left>11.3 and left<=15.6 and (depth < -2 or depth > 6.9): return -1
	if left>15.6 and (depth<0.47 or depth>5.32): return -1
	if left>15.6 and left<19.2 and (depth<1.89 or depth>4.36): return -1
	if left>0.25 and left<6.75:
		return 0.57*(1-pow((left-3.5)/3.25,2)) if abs(depth-3)<0.79 else -1
	for wall in blocks:
		if left>=wall[0] and left<=wall[1] and depth>=wall[2] and depth<=wall[3]: return -1
	var offset = left+4
	var side = abs(offset)
	var forward = depth+2
	if side>3.09 or forward< -2.14 or forward>3.61: return 0
	if forward<=3.04 and (side>=2.68 or forward<= -1.74): return -1
	if forward<2.16:
		if forward>=1.74 and side>0.61: return -1
		if offset<=-0.98 and forward<=0.64: return -1
		if offset>=1.09 and forward<=0.06: return -1
		return 0.34
	if forward<2.68: return 0.34
	if side>1.10: return -1 if forward<=3.04 or side<1.46 else 0
	if forward<2.86: return 0.34
	return (3-min(2,floor((forward-2.86)/0.25)))*0.085

func here():
	return Vector2(position.x,position.z)

func set_interior(room):
	interior=room
	in_shop=room!=null
	room_grid=AStarGrid2D.new()
	route.clear()

func warp(point):
	position = Vector3(point.x,max(0,floor_at(point))+0.02,point.y)

func clear_line(start,end):
	# A shortcut can clip a prop corner between two floor samples.
	if not in_shop and maxf(start.x,end.x)>QINGHE.WEST and maxf(start.y,end.y)>=-70:
		if not _clear_town_corners(start,end): return false
	var steps = maxi(1,ceili(start.distance_to(end)/0.045))
	for index in range(1,steps+1):
		if floor_at(start.lerp(end,float(index)/steps))<0: return false
	return true

func _clear_town_corners(start:Vector2,end:Vector2) -> bool:
	var low:Vector2i = QINGHE.key_for(start.min(end))
	var high:Vector2i = QINGHE.key_for(start.max(end))
	for col in range(low.x,high.x+1):
		for row in range(low.y,high.y+1):
			for shape in QINGHE.blocked.get(Vector2i(col,row),[]):
				# Test the two local box axes and the line normal for separation.
				var half:Vector2 = shape[1]
				var a:Vector2 = (start-shape[0]).rotated(shape[2])
				var b:Vector2 = (end-shape[0]).rotated(shape[2])
				if minf(a.x,b.x)>=half.x or maxf(a.x,b.x)<=-half.x: continue
				if minf(a.y,b.y)>=half.y or maxf(a.y,b.y)<=-half.y: continue
				var normal := (b-a).orthogonal()
				if absf(normal.dot(a)) < half.dot(normal.abs()): return false
	return true

# Two open cells can straddle a rotated corner or a narrow post. Reserve
# the nearest grid point for A* without enlarging actual collisions.
func _reserve_town_corners(grid:AStarGrid2D,spacing:float) -> void:
	for key in QINGHE.blocked:
		for shape in QINGHE.blocked[key]:
			if QINGHE.key_for(shape[0])!=key: continue
			var half:Vector2 = shape[1]
			if shape[2]==0. and minf(half.x,half.y)*2>=spacing: continue
			for side in [Vector2(-1,-1),Vector2(-1,1),Vector2(1,-1),Vector2(1,1)]:
				var corner:Vector2 = shape[0]+(half*side).rotated(-shape[2])
				var cell := Vector2i((corner/spacing).round())
				if grid.is_in_boundsv(cell): grid.set_point_solid(cell)

func navigate(target):
	route.clear()
	if clear_line(here(),target):
		route.append(target)
		return
	var start = here()
	if in_shop:
		if not plan_segment(start,target,false): route.clear()
		return
	if (start.x<84)!=(target.x<84):
		var junction = Vector2(84,3)
		if not plan_segment(start,junction,start.x>=84):
			route.clear()
			return
		start = junction
	if not plan_segment(start,target,target.x>=84):
		route.clear()

# Keep outdoor grids ready before the first click, including paths over the
# town / ridge boundary. Regenerate with tools/navigation.gd after map edits.
const NAV_PATH = "res://navigation.json"
const NAV_VERSION = 1
const VILLAGE_REGION = Rect2i(-47,-33,470,71)
const TOWN_REGION = Rect2i(157,-410,376,560)
var navigation_cached := false

func _configure_grid(grid:AStarGrid2D, region:Rect2i, spacing:float) -> void:
	grid.region = region
	grid.cell_size = Vector2.ONE*spacing
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	grid.update()

func _scan_grid(grid:AStarGrid2D, spacing:float, reserve_corners:bool) -> void:
	var area := grid.region
	for column in range(area.position.x,area.end.x):
		for row in range(area.position.y,area.end.y):
			if floor_at(Vector2(column,row)*spacing)<0:
				grid.set_point_solid(Vector2i(column,row))
	if reserve_corners: _reserve_town_corners(grid,spacing)

func _navigation_signature() -> int:
	# Include generated shapes as well as source data so moves, rotations,
	# new props and changes to mountain trails invalidate the baked runs.
	var land = ridge.terrain
	return hash([NAV_VERSION,VILLAGE_REGION,TOWN_REGION,blocks,QINGHE.layout,
		QINGHE.blocked,land.distance,land.deck,land.holes])

func _restore_grid(grid:AStarGrid2D, runs:PackedInt32Array) -> void:
	var area := grid.region
	for i in range(0,runs.size(),2):
		var first := runs[i]
		var cell := area.position+Vector2i(first%area.size.x,floori(float(first)/area.size.x))
		grid.fill_solid_region(Rect2i(cell,Vector2i(runs[i+1],1)))

func _load_navigation() -> bool:
	if not FileAccess.file_exists(NAV_PATH): return false
	var cache = JSON.parse_string(FileAccess.get_file_as_string(NAV_PATH))
	if not cache is Dictionary or int(cache.get("signature",-1))!=_navigation_signature(): return false
	if not cache.get("village") is Array or not cache.get("town") is Array: return false
	var village := PackedInt32Array(cache.village)
	var town := PackedInt32Array(cache.town)
	if village.size()%2 or town.size()%2 or hash([village,town])!=int(cache.get("checksum",-1)): return false
	_restore_grid(village_grid,village)
	_restore_grid(town_grid,town)
	return true

func _prepare_navigation() -> void:
	_configure_grid(village_grid,VILLAGE_REGION,.2)
	_configure_grid(town_grid,TOWN_REGION,.5)
	navigation_cached = _load_navigation()
	if not navigation_cached:
		push_warning("Outdoor navigation changed. Rebuilding now. Regenerate with tools/navigation.gd -- --bake.")
		_scan_grid(village_grid,.2,false)
		_scan_grid(town_grid,.5,true)

func plan_segment(start,target,urban):
	var grid = room_grid if in_shop else (town_grid if urban else village_grid)
	var spacing = .5 if urban else .2
	if in_shop and not grid.region.has_area():
		_configure_grid(grid,Rect2i(Vector2i(interior.CENTER*5)-Vector2i(30,16),Vector2i(61,37)),spacing)
		_scan_grid(grid,spacing,false)
	var origin = nearest_cell(grid,start,spacing)
	var goal = nearest_cell(grid,target,spacing)
	if not grid.is_in_boundsv(goal) or not grid.is_in_boundsv(origin): return false
	var points = grid.get_point_path(origin,goal)
	if points.is_empty(): return false
	var prev = start
	var last = start
	for index in points.size():
		var point = points[index]
		if index+1<points.size() and index>0 and (point-points[index-1]).is_equal_approx(points[index+1]-point): continue
		if not clear_line(prev,point):
			if not clear_line(last,point):
				for corner in range(index-1,0,-1):
					if points[corner]==last: break
					if clear_line(prev,points[corner]) and clear_line(points[corner],point):
						last=points[corner]
						break
				if not clear_line(last,point): return false
			route.append(last)
			prev = last
		last = point
	route.append(last)
	if last!=target and clear_line(last,target): route.append(target)
	return true

func nearest_cell(grid,point,spacing):
	var cell = Vector2i((point/spacing).round())
	var chosen = Vector2i(999,999)
	var best = 1.6
	var reach = ceili(best/spacing)
	for offset in range(-reach,reach+1):
		for depth in range(-reach,reach+1):
			var spot = cell+Vector2i(offset,depth)
			var dist = point.distance_to(Vector2(spot)*spacing)
			if dist<best and grid.is_in_boundsv(spot) and not grid.is_point_solid(spot):
				chosen = spot
				best = dist
	return chosen

func move(delta,input,running,yaw):
	var distance = delta*(RUN_SPEED if running else WALK_SPEED)
	var start = here()
	if input.length()>0:
		route.clear()
		var step = input.normalized().rotated(-yaw)*distance
		for axis in [Vector2(step.x,0),Vector2(0,step.y)]:
			if floor_at(here()+axis)>=0: warp(here()+axis)
	elif route:
		var dest = here().move_toward(route[0],distance)
		if floor_at(dest)<0:
			route.clear()
		else:
			warp(dest)
			if dest.distance_to(route[0])<0.001: route.pop_front()
	var direction = input.rotated(-yaw) if input.length()>0 else here()-start
	if direction.length()>0.00001: heading = direction.normalized()
	orient(yaw)
	if here().distance_to(start)<0.00001:
		_set_action("idle")
	else:
		_set_action("run" if running else "walk")

func _set_action(action_name: String) -> void:
	current_action = action_name
	var animation_name := "%s_%s" % [action_name, DIRECTIONS[facing]]
	if sprite.animation != animation_name or not sprite.is_playing():
		sprite.play(animation_name)

func orient(yaw):
	view_angle = yaw
	var direction = heading.rotated(yaw)
	var angle_index = posmod(roundi(atan2(direction.x,direction.y)*4/PI),8)
	if facing!=angle_index:
		facing = angle_index
		_set_action(current_action)

func face_towards(point: Vector3) -> void:
	var direction := point - position
	if direction.length() > 0.05:
		heading = Vector2(direction.x,direction.z).normalized()
		orient(view_angle)
		_set_action("idle")
