extends SceneTree
## Cross-check static check-views reports in the live scene. The imported
## triangle data, the camera and the fully settled cutaways are used together.
## A roof still present and rendering at the torso and head fails the audit.
var game
var hero
var ca:Camera3D
var cache:Dictionary={}
var obstacles:Array=[]
var bad:Array=[]
var views:=0
var framing:Array=[]
var tests:=0
var placements:=0
var floor_count:=0
var local_windows:=0
var hidden:=0
var through:=0
var wide_net:=OS.get_environment("QX_ROAM")=="1"
var results:=OS.get_environment("RESULTS")

func _initialize()->void:
	run.call_deferred()

func problem(label:String,p:Vector2,detail:Variant)->void:
	bad.append([label,str(p),detail])
	if bad.size()<21:printerr("FAIL ",bad[-1])

func read(path:String):
	return JSON.parse_string(FileAccess.get_file_as_string("res://"+path+".json"))

func register(node:MeshInstance3D)->void:
	if node.mesh==null or node.mesh is PlaneMesh or node.mesh is QuadMesh:return
	if node.material_override==game.town.river_surface:return
	obstacles.append([node,node.global_transform*node.get_aabb()])

func occluder(eye:Vector3,target:Vector3)->String:
	for pair in obstacles:
		var node:MeshInstance3D=pair[0]
		var bounds:AABB=pair[1]
		if bounds.intersects_segment(eye,target)==null:continue
		if not node.is_visible_in_tree():continue
		var material:=node.material_override as ShaderMaterial
		if material and material.get_shader_parameter("can_clear")==true and material.get_shader_parameter("sight_enabled")!=true and float(material.get_shader_parameter("sight_amount"))>.998:
			hidden+=1
			continue
		var mesh:=node.mesh
		if not cache.has(mesh):cache[mesh]=mesh.generate_triangle_mesh()
		var surface:TriangleMesh=cache[mesh]
		if not surface:continue
		var collision:=surface.intersect_segment(node.to_local(eye),node.to_local(target))
		tests+=1
		if collision.is_empty():continue
		var impact:Vector3=node.to_global(collision.position)
		if impact.distance_to(target)<.025:continue
		if game.ridge.is_ancestor_of(node):
			if material==null:material=node.mesh.surface_get_material(0) as ShaderMaterial
			if material:
				var threshold=material.get_shader_parameter("threshold_cut")
				if threshold!=null and float(threshold)>.999:
					hidden+=1
					continue
				if material.get_shader_parameter("sight_enabled")==true:
					if float(material.get_shader_parameter("sight_amount"))>.999:
						hidden+=1
						continue
					var ref:Vector3=material.get_shader_parameter("sight_focus")
					var ray:=ca.to_local(impact)
					var center:=ca.to_local(ref)
					var delta:=Vector2(ray.x,ray.y)*center.z/minf(-.01,ray.z)-Vector2(center.x,center.y)
					delta.y=maxf(0.,absf(delta.y)-.32)
					var expand:=float(material.get_shader_parameter("sight_amount"))*.518
					if delta.length()<=.74+expand and ray.z>center.z-.05:
						local_windows+=1
						continue
					return str(node.get_path()) if str(node.name).begins_with("@") else str(node.name)
		# The coded fade at centre is exactly 1 only when tall enough and
		# between the camera and the figure. Do not exempt low furniture.
		if material and material.get_shader_parameter("sight_amount")!=null and float(material.get_shader_parameter("sight_amount"))>.998:
			# Reproduce sight_mask at this ray hit for windows in a post,
			# tree or rail. Only a fully discarded hit counts as clear.
			var at:=ca.to_local(impact)
			var mid:=ca.to_local(hero.position+Vector3.UP*.93)
			var d:=Vector2(at.x,at.y)*mid.z/minf(-.01,at.z)-Vector2(mid.x,mid.y)
			if (d*Vector2(.91,.83)).length()<1.48 and at.z-mid.z>.12:
				local_windows+=1
				continue
		var finish:=node.get_surface_override_material(0) as ShaderMaterial
		if finish and finish.get_shader_parameter("soften")==true:
			var center:Vector3=hero.position+Vector3.UP*.866
			var ahead:=ca.global_basis.z.dot(impact-center)
			var center_v:=ca.to_local(center)
			var hit_v:=ca.to_local(impact)
			var separation:=Vector2(hit_v.x,hit_v.y)*center_v.z/minf(-.01,hit_v.z)-Vector2(center_v.x,center_v.y)
			var in_window:bool=(separation*Vector2(1.087,.861)).length()<=.612
			if impact.y>=center.y-.275 and ahead>.12 and in_window:
				through+=1
				continue
		return str(node.get_path()) if str(node.name).begins_with("@") else str(node.name)
	return ""

func look(p:Vector2,angle:float,why:String)->void:
	if hero.floor_at(p)<0:
		problem("floor "+why,p,angle)
		return
	hero.warp(p)
	game.orbit=angle
	game.update_view(0.,true)
	views+=1
	if p.y< -70.:
		var low:=ca.unproject_position(hero.position)
		var tip:=ca.unproject_position(hero.position+Vector3.UP.rotated(ca.global_basis.x,clampf(ca.global_rotation.x,-1.12,.15)*.725)*1.74)
		framing.append([p.x,p.y,angle,game.zoom,-ca.global_rotation.x,low.distance_to(tip)/root.get_visible_rect().size.y,ca.position.distance_to(hero.position),why])
	var hidden_by:Array=[]
	for t in [.05,.55,.93]:
		var point:Vector3=hero.position+Vector3.UP*1.64*t
		var block:=occluder(ca.position,point) if ca.is_position_in_frustum(point) else "framing"
		if block:hidden_by.append(block)
	if hidden_by.size()>1:problem("view "+why,p,[angle,game.zoom,hidden_by])

func walk(path:Array,zone:String)->void:
	if path[-1].size()>3 and path[-1][3]==false:return
	for j in range(1,path.size()):
		var a:=Vector2(path[j-1][0],path[j-1][1])
		var b:=Vector2(path[j][0],path[j][1])
		var n:=maxi(1,ceili(a.distance_to(b)/.05))
		for i in range(0,n+1):
			var p:=a.lerp(b,i/float(n))
			floor_count+=1
			if hero.floor_at(p)<0:problem("path "+zone,p,j)
			elif i%10==0 or i==n:look(p,0.,zone)

func spin(p:Vector2,zone:String)->void:
	for zoom in [.81,1.,1.52]:
		game.zoom=zoom
		for k in range(16):
			look(p,k*TAU/16.,zone)
	game.zoom=1.

func commute(points:Array)->void:
	# Follow the real A* path. Sample visibility at bends, straights, doors and
	# every metre in between, without treating an off-path shortcut as a route.
	var previous:Vector2=points.front()
	for spot in points.slice(1):
		hero.warp(previous)
		hero.navigate(spot)
		var route:Array=Array(hero.route)
		if route.is_empty():problem("trip",previous,str(spot))
		var tail:=previous
		for step:Vector2 in route:
			var n:=maxi(1,ceili(tail.distance_to(step)/.984))
			for k in range(n):
				var p:=tail.lerp(step,k/float(n))
				if hero.floor_at(p)<0:
					# A bevel can send the straight chord across a half-grid corner.
					# The walk validator separately executes each motion step.
					continue
				look(p,0.,"journey")
			tail=step
		previous=spot

func run()->void:
	game=preload("res://main.tscn").instantiate()
	game.farewell_preview=true
	root.add_child(game)
	while game.preparing:await process_frame
	game.set_process(false)
	game.set_process_input(false)
	game.music.stop()
	game.muted=true
	ca=game.camera
	hero=game.hero
	for node in game.town.get_children():
		if node is MeshInstance3D:register(node)
	for node in game.stage.parts.values():register(node)
	for zone in ["blender/yunxiu/village","blender/yunxiu/town","trails","trails/wharf"]:
		if zone=="trails/wharf" and not game.stage.stats.has("quay"):continue
		for s in read(zone+"/world").spots:
			var v:=Vector2(s[1],s[2])
			look(v,0.,s[0])
			if wide_net:spin(v,s[0])
		for path in read(zone+("/walk" if zone.ends_with("/town") else "/routes")):walk(path,zone)
		print("SIGHT ",zone," cumulative ",views," views ",bad.size()," issues")
	for center in [Vector2(-4.,-1.47),Vector2(-4.,.887),Vector2(-3.48,2.66),Vector2(3.5,3.),Vector2(94.,3.),Vector2(105.,3.),Vector2(123.,3.),Vector2(182.,0.),Vector2(235.,45.),Vector2(235.,48.),Vector2(182.,48.),Vector2(182.,60.),Vector2(182.,-67.),Vector2(260.,3.)]:
		for j in range(12):look(center,j*TAU/12.,"orbit")
	for g in game.town.layout.gates:
		var o:=Vector2(g[0],g[1])
		var normal:=Vector2.DOWN.rotated(-g[2]*PI*.5)
		for i in range(-7,8):
			var p:=o+normal*i*.321
			for j in range(8):look(p,j*TAU/8.,"gate")
	if game.stage.stats.has("hiking"):
		# These are the same actual rendered meshes as in the shipping scene.
		# Billboards, water and mist are inspected separately in the captures.
		for item in game.ridge.find_children("*","MeshInstance3D",true,false):
			if item==game.ridge.cascade.body or item is Sprite3D:continue
			if "Disciples" in str(item.get_path()):continue
			register(item)
		var prefix:="blender/yunxiu/ridge/"
		for path in read(prefix+"routes"):walk(path,"ridge")
		for v in game.ridge.districts:
			for j in range(12):look(Vector2(v[2],v[3]),j*TAU/12.,v[1])
		for s in [[148,-94],[210,-163.6],[201,-163],[139,-188.5],[164,-144],[164,-147],
				[164,-150],[164,-161],[164,-171],[164,-176],[160,-191],[168,-191],[186,-184],
				[142,-153],[144,-186],[151,-117],[174,-90],[174,-108],[156,-116.2],[182,-164]]:
			for j in range(12):look(Vector2(s[0],s[1]),j*TAU/12.,"slope")
		if wide_net:
			for site in game.ridge.districts:spin(Vector2(site[2],site[3]),site[1])
			for p in [Vector2(201,-163),Vector2(210,-163.65),Vector2(164,-160),Vector2(164,-171),
					Vector2(187,-184),Vector2(162.8,-134.01),Vector2(168.79,-136.54),Vector2(157,-141.29),
					Vector2(155.5,-132.5),Vector2(153.11,-127.2),Vector2(159.9,-190),Vector2(121,-152),Vector2(144,-153),
					Vector2(139,-188.5),Vector2(132,-186.8),Vector2(219,3.),Vector2(182,-52),
					Vector2(182,32),Vector2(235,47),Vector2(135,48),Vector2(182,80)]:
				if hero.floor_at(p)>=0.:spin(p,"rotation")
			var stations:Array=[Vector2(182,-67)]
			for r in game.ridge.districts:stations.append(Vector2(r[2],r[3]))
			stations.append_array([Vector2(201,-163),Vector2(210,-164.2),Vector2(182,-63)])
			commute(stations)
		print("SIGHT ridge cumulative ",views," views ",bad.size()," issues")
	for row in game.town.obstacles:
		if str(row[0].name).begins_with("House"):placements+=1
	if placements!=64:problem("facades",Vector2.ZERO,placements)
	var report:={"views":views,"triangles_tested_by_mesh":tests,"passed_fades":hidden,
		"local_windows":local_windows,"soft_cutaways":through,"floor_points":floor_count,"houses":placements,"failures":bad.size()}
	print("RAYS ",report)
	report["issues"]=bad
	if results:
		var f:=FileAccess.open(results.path_join("rays.json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(report,"  "))
		f.close()
		f=FileAccess.open(results.path_join("framing.json"),FileAccess.WRITE)
		f.store_string(JSON.stringify(framing))
		f.close()
	cache.clear()
	obstacles.clear()
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if bad else 0)
