extends SceneTree

# Run with godot --path . --script res://tools/check_qinghe.gd (graphical mode).
const MAIN_ROUTE = [[72.16,2.07],[84,3],[94,3],[103.5,3],[114,3],[122,4.35],[135,5],[178,6],[181.9,-1.6],[182,4],[182,-34],[182,-68],[149,-42],[182,3],[220,1],[262,3],[235,46],[235,58],[180.6,70],[182,46],[182,24],[135,46],[135,57],[135,5],[79,3],[-3.48,2.66]]
const LANDMARKS = {
	"城外官道":Vector2(78,3),"清河桥":Vector2(94,3),"西门":Vector2(105,3),"西市":Vector2(114,3),
	"百铺街":Vector2(135,5),"出生点":Vector2(178,6),"塔前":Vector2(181.9,-1.6),"北门":Vector2(182,-68),
	"落霞岭入口":Vector2(182,-74.7),"书院":Vector2(149,-42),"宗门别院":Vector2(211,-50),
	"东市":Vector2(220,1),"东门":Vector2(262,3),"南市":Vector2(182,24),"东桥":Vector2(235,46),
	"中桥":Vector2(182,46),"西桥":Vector2(135,46),"码头":Vector2(180.6,70),"渔市":Vector2(135,57),
	"仓街":Vector2(235,58),"南门":Vector2(182,60),"染坊":Vector2(127,35)
}
const SHOPS = {
	"Inn":["长风驿",Vector2(113,-2),Vector2(113,2),Vector2(113,-2.67)],
	"Feast":["醉月楼",Vector2(123,-1),Vector2(123,4),Vector2(123,-1.8)],
	"Pharmacy":["回春堂",Vector2(136,.77),Vector2(136,4),Vector2(136,.19)],
	"Silk":["云裳坊",Vector2(135,11),Vector2(135,4),Vector2(135,18.2)],
	"Forge":["百炼坊",Vector2(207,-4),Vector2(207,4),Vector2(207,-4.8)],
	"Tea":["春江茶肆",Vector2(193.2,26),Vector2(189,26),Vector2(197,29.3)]
}
var game
var hero
var nav_us=0
var warm_us=[]
var stats = {"residents":0,"moving":0,"segments":0,"shelters":0,"water":0,"doors":0,"landmarks":0,"paths":0,"astar":0,"direct":0,"bad_paths":0}
var report = {"issues":{},"points":{},"paths":[],"people":[],"doors":{}}

func _initialize():
	call_deferred("_audit")

func xy(v):
	return [snappedf(v.x,.0001),snappedf(v.y,.0001)] if v!=null else null

func point(v):
	return Vector2(v[0],v[1])

func issue(id,detail):
	if id in report.issues: return
	report.issues[id]=detail
	print("ISSUE ",id," ",detail)

func water(p):
	var map=game.town.layout
	if p.x<89:return false
	if p.x<99 and p.y>=1.02 and p.y<=4.98:return false
	if p.x<game.town.west_edge(p.y)+.34 and (p.x<99 or absf(p.y-3)>1.98):return true
	if p.y<=31:return false
	var cut=game.town.profile_at(map.river,p.x)
	if absf(p.y-cut.x)<cut.y+.38:
		for x in map.bridges:
			if absf(p.x-x)<(2.32 if x==182 else 1.82):return false
		return true
	if p.y>game.town.profile_at(map.shore,p.x).x-.32:
		return game.hero.Paths.wharf(p)<0.
	return false

func reason(p):
	if hero.in_shop: return "室内碰撞"
	if water(p): return "水域"
	if p.distance_squared_to(Vector2(182,-10))<46.24: return "塔基"
	for rect in game.town.blocked.get(game.town.key_for(p),[]):
		var d=(p-rect[0]).rotated(rect[2]).abs()
		if d.x<rect[1].x and d.y<rect[1].y:return "障碍中心 %s，尺寸 %s，旋转 %.4f" % [xy(rect[0]),xy(rect[1]*2),rect[2]]
	return "边界或不可行走地面"

func suggest(p):
	for radius in range(1,81):
		for n in range(32):
			var q = p+Vector2.RIGHT.rotated(TAU*n/32.0)*radius*.1
			if hero.floor_at(q)>=0 and hero.clear_line(q+Vector2(.1,0),q-Vector2(.1,0)) and hero.clear_line(q+Vector2(0,.1),q-Vector2(0,.1)):return xy(q)
	return null

func residents():
	for actor in game.actors:
		if not actor.get("town",false): continue
		stats.residents+=1
		if actor.route.size()>1: stats.moving+=1
		var label = str(actor.name)
		var row = {"name":label,"start":xy(actor.point),"segments":[]}
		report.people.append(row)
		var initial:=0
		if actor.get("life_shift",0)==1 and game.people.Calendar.ROUTES[label][5]!="round":
			initial=actor.life_stop
		if actor.index!=initial or actor.point.distance_to(point(actor.route[initial]))>.001:
			issue("出生点/"+label,str(row.start))
		if hero.floor_at(actor.point)<0:
			issue("镇民起点/"+label,"%s %s，邻近可行点 %s" % [row.start,reason(actor.point),suggest(actor.point)])
		for i in actor.route.size():
			stats.segments+=1
			var a=point(actor.route[i])
			var b=point(actor.route[(i+1)%actor.route.size()])
			var seg={"from":xy(a),"to":xy(b),"clear":hero.clear_line(a,b)}
			row.segments.append(seg)
			var samples=maxi(1,ceili(a.distance_to(b)/.01))
			for n in range(samples+1):
				var p=a.lerp(b,n/float(samples))
				if water(p) and not seg.has("water"):
					seg.water=xy(p)
					stats.water+=1
					issue("镇民入水/"+label+"/"+str(i),str(seg.water))
				if hero.floor_at(p)<0 and not seg.has("blocked"):
					seg.blocked=xy(p)
					seg.reason=reason(p)
			if not seg.clear or seg.has("blocked"):
				issue("镇民路线/"+label+"/"+str(i),"%s→%s，首个障碍 %s %s" % [xy(a),xy(b),seg.get("blocked","?"),seg.get("reason","")])
		if actor.shelter!=null:
			stats.shelters+=1
			row.shelter=xy(actor.shelter)
			row.shelter_lines=[]
			for mark in actor.route: row.shelter_lines.append(hero.clear_line(point(mark),actor.shelter))
			var valid=hero.floor_at(actor.shelter)>=0
			if valid and true not in row.shelter_lines:
				for i in actor.route.size():
					var a=point(actor.route[i])
					var b=point(actor.route[(i+1)%actor.route.size()])
					for k in range(1,50):
						if hero.clear_line(a.lerp(b,k/50.),actor.shelter):
							row.shelter_midpoint=true
							break
			if not valid or (true not in row.shelter_lines and not row.has("shelter_midpoint")):
				issue("避雨/"+label,"%s 路段 %s，%s" % [row.shelter,row.shelter_lines,reason(actor.shelter) if not valid else "避雨线不通"])
	if stats.residents!=72: issue("镇民总数",str(stats.residents))

func path(label,a,b):
	stats.paths+=1
	hero.warp(a)
	var direct=hero.clear_line(a,b)
	if direct: stats.direct+=1
	else: stats.astar+=1
	var warm=hero.town_grid.region.has_area()
	var u=Time.get_ticks_usec()
	hero.navigate(b)
	var elapsed=Time.get_ticks_usec()-u
	nav_us+=elapsed
	if warm and not hero.in_shop:warm_us.append(elapsed)
	var row={"id":label,"from":xy(a),"to":xy(b),"method":"direct" if direct else "astar","route":[]}
	var problems=[]
	if hero.floor_at(a)<0: problems.append("起点禁行 "+reason(a))
	if hero.floor_at(b)<0: problems.append("终点禁行 "+reason(b))
	var prev=a
	for bend in hero.route:
		row.route.append(xy(bend))
		if not hero.clear_line(prev,bend): problems.append("路径穿障 %s→%s" % [xy(prev),xy(bend)])
		prev=bend
	if prev.distance_to(b)>=.09: problems.append("规划终点 "+str(xy(prev)))
	var next
	for tick in 4100:
		if hero.route.is_empty(): break
		next=hero.route[0]
		hero.move(.016,Vector2.ZERO,true,0.)
	row.end=xy(hero.here())
	if hero.here().distance_to(b)>=.09 or not hero.route.is_empty():
		problems.append("实走停止 "+str(row.end))
		if next!=null:
			var collision=hero.here().move_toward(next,.016*hero.RUN_SPEED)
			if hero.floor_at(collision)<0:
				row.blocked=xy(collision)
				problems.append("%s %s" % [row.blocked,reason(collision)])
	if problems:
		row.problems=problems
		stats.bad_paths+=1
		issue("路径/"+label,"%s→%s，%s" % [xy(a),xy(b),"，".join(problems)])
	report.paths.append(row)
	return problems.is_empty()

func checks():
	if not hero.clear_line(Vector2(78,3),Vector2(116,3)): issue("西门直通","(78,3)→(116,3)")
	for block in [Vector2(94,6),Vector2(130,1.35),Vector2(182,-10),Vector2(145,46),Vector2(217,46)]:
		if hero.floor_at(block)>=0: issue("漏阻挡/"+str(block),"水面、摊位或塔基可走")
	for x in [135,182,235]:
		if not hero.clear_line(Vector2(x,40),Vector2(x,52)): issue("桥面/"+str(x),"无法直通")
	for i in range(1,MAIN_ROUTE.size()):
		path("check/"+str(i),point(MAIN_ROUTE[i-1]),point(MAIN_ROUTE[i]))
	if game.town.layout.has("shore"):
		var prev=Vector2(182,24)
		for x in [172,182,192]:
			var z=minf(74.,game.town.profile_at(game.town.layout.shore,x).x+2.25)
			var pier=Vector2(x,z)
			path("栈桥/"+str(x),prev,pier)
			path("栈桥返程/"+str(x),pier,Vector2(178,6))
			prev=pier
		for x in [172,182,192]:
			path("回灯台/"+str(x),Vector2(x,70),Vector2(182,79.78))
			path("回灯台返程/"+str(x),Vector2(182,79.78),Vector2(x,70))
	hero.warp(Vector2(181.9,-1.6))
	game.update_view(0,true)
	game.update_people(0)
	if game.nearby()!="对话 · 卫执事": issue("塔前交互",game.nearby())
	hero.warp(Vector2(182,-34))
	game.orbit=0
	game.update_view(0,true)
	var target=Vector2(182,-36)
	var pixel=game.camera.unproject_position(Vector3(target.x,game.town.ground(target),target.y))
	var hit=game.pick_ground(pixel)
	if hit==null or hit.distance_to(target)>=.01: issue("北坡点选",str(xy(hit)))

func check_rendering():
	var start=hero.here()
	var yaw=game.orbit
	var houses=0
	var variants={}
	for row in game.town.obstacles:
		var house=row[0]
		if not house.name.begins_with("House"):continue
		houses+=1
		var mesh=house.mesh
		variants[mesh]=true
		if mesh.get_surface_count()!=2 or mesh.surface_get_material(0)!=mesh.surface_get_material(1):
			issue("房屋立面/"+house.name,"主体与门窗应共用材质")
		if mesh.shadow_mesh and mesh.shadow_mesh.get_surface_count()!=mesh.get_surface_count():
			issue("房屋阴影/"+house.name,"阴影表面不匹配")
	stats.facades=houses
	stats.variants=variants.size()
	if houses!=game.town.layout.houses.size():issue("立面总数",str(houses))
	if root.msaa_3d<Viewport.MSAA_4X:issue("抗锯齿","主视口未开启 4 倍多重采样")
	var surfaces=0
	for node in game.town.get_children():
		if not node is MeshInstance3D or node.material_override!=game.town.river_surface:continue
		surfaces+=1
		if node.layers & game.mirror.cull_mask:issue("水面反射/"+node.name,"镜像中包含水面本身")
	if surfaces!=3:issue("河面总数",str(surfaces))
	hero.warp(Vector2(182,49))
	for i in 12:
		game.orbit=TAU*i/12.
		game.update_view(0,true)
		if game.reflected.render_target_update_mode!=SubViewport.UPDATE_ALWAYS:
			issue("石桥倒影/"+str(i),"旋转时意外关闭")
	game.overview=true
	game.update_view(0,true)
	if game.reflected.render_target_update_mode!=SubViewport.UPDATE_DISABLED:
		issue("全景倒影","远景仍渲染镜面")
	game.overview=false
	game.orbit=yaw
	hero.warp(start)
	game.update_view(0,true)

func shops():
	for key in SHOPS:
		var spec=SHOPS[key]
		var name=spec[0]
		var door=spec[1]
		var row={"door":xy(door),"returned":false}
		report.doors[name]=row
		var reached=path("进店/"+name,spec[2],door)
		game.update_view(0,true)
		row.hint=game.nearby()
		if not reached or row.hint!="进入"+name:
			issue("店门/"+name,"提示 "+row.hint)
			continue
		game.interact()
		if not game.shop.visible or not hero.in_shop or (game.shop!=game.pharmacy if key=="Pharmacy" else game.hospitality.room!=key):
			issue("进店/"+name,"没有进入目标店")
			if game.shop.visible:game.switch_shop(false)
			continue
		var can_exit=path("出店/"+name,hero.here(),spec[3])
		row.exit_hint=game.nearby()
		if can_exit and row.exit_hint.begins_with("出门 · "): game.interact()
		if hero.in_shop or hero.here().distance_to(door)>=.09:
			issue("出店/"+name,"提示 %s，位置 %s" % [row.exit_hint,xy(hero.here())])
			if game.shop.visible: game.switch_shop(false)
		else:
			row.returned=true
			stats.doors+=1

func landmarks():
	var sites=LANDMARKS.duplicate()
	for spec in SHOPS.values():sites[spec[0]]=spec[1]
	for name in sites:
		var p=sites[name]
		var h=hero.floor_at(p)
		report.points[name]={"xz":xy(p),"height":h}
		if h<0:
			issue("地标/"+name,"%s %s，附近可行点 %s" % [xy(p),reason(p),suggest(p)])
		else: stats.landmarks+=1
	for a in sites:
		if hero.floor_at(sites[a])<0:continue
		for b in sites:
			if a==b or hero.floor_at(sites[b])<0:continue
			path(a+"→"+b,sites[a],sites[b])

func _audit():
	if DisplayServer.get_name()=="headless" or not OS.get_cmdline_user_args().is_empty():
		printerr("Use graphical mode without additional game arguments.")
		quit(2)
		return
	var file="user://qinghe_routes.json"
	report.inputs={}
	for src in ["layout.json","townsfolk.json","hero.gd","main.gd","qinghe.gd"]:
		report.inputs[src]=FileAccess.get_sha256("res://"+src)
	game=load("res://qinghe.tscn").instantiate()
	game.set_process(false)
	game.set_process_input(false)
	root.add_child(game)
	# The title card yields before start_location sets the town spawn.
	while game.preparing:await process_frame
	game.process_mode=Node.PROCESS_MODE_DISABLED
	game.checks=true
	game.overview=false
	game.muted=true
	game.music.stop()
	hero=game.hero
	report.spawn=xy(hero.here())
	if hero.here().distance_to(Vector2(178,6))>.01: issue("出生点",str(report.spawn))
	game.world_time.restore(game.world_time.START)
	game.update_people(0.)
	await RenderingServer.frame_post_draw
	print("QA ",DisplayServer.get_name()," ",Engine.get_version_info().string," spawn=",report.spawn)
	check_rendering()
	residents()
	checks()
	shops()
	landmarks()
	warm_us.sort()
	stats.nav_total_ms=nav_us*.001
	stats.nav_median_ms=warm_us[floori(warm_us.size()*.5)]*.001
	stats.nav_p95_ms=warm_us[floori(warm_us.size()*.95)]*.001
	report.stats=stats
	var out=FileAccess.open(file,FileAccess.WRITE)
	if out==null:
		printerr("Cannot create ",file)
		quit(2)
		return
	out.store_string(JSON.stringify(report,"  ",false))
	out.close()
	print("QA counts ",stats)
	print("QA issues=",report.issues.size()," report=",ProjectSettings.globalize_path(file))
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if report.issues.is_empty() else 1)
