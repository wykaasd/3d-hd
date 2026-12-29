extends Node2D
const C=preload("res://pixel/chronicle.gd")
const T=preload("res://story/tales.gd")
const PathMap=preload("res://pixel/road.gd")
const Journal=preload("res://dawn/journal.gd")
const CENTER=Vector2(320,180)
const ZERO=Vector2.ZERO
const SLOTS=3
var view=preload("res://pixel/world.gd").new()
var panel=preload("res://pixel/panels.gd").new()
var mix=preload("res://pixel/audio.gd").new()
var slot_prefix="user://qingxi_pixels_"
var snapshots=[]
var slot=-1
var latest=-1
var mode="title"
var index=0
var clock=0.
var age=0.
var line_time=0.
var walking=false
var direction=0
var foot=0.
var foot_sound=0.
var maps=[]
var paths=[]
var footprints:Dictionary={}
var land=0
var pos=C.BED
var scroll=ZERO
var road=[]
var following=false
var pending=""
var pursuit:Array=[]
var fade=0.
var banner=0.
var notice=""
var display=0.
var step=0
var herbs=0
var heard=0
var reply=0
var hits=0
var best=0
var number=0
var found=0
var lines=[]
var page=0
var after=""
var automatic=false
var clean=false
var listening=-1
var knocks=[]
var failed=false
var cue=0
var round_id=0
var rhythm=""
var timer=0.
var hit=false
var bounce_count=0
var quota=0
var delay=0.
var paused=false
var muted=false
var test_mode=false
var save_error=false

func _ready():
	test_mode=has_meta("testing")
	if test_mode:slot_prefix=get_meta("prefix")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for file in C.LANDS:
		maps.append(load("res://pixel/"+file+".png"))
		var p=PathMap.new()
		p.load_mask(load("res://pixel/"+file+"_walk.png"),footprints.get(file,[]))
		paths.append(p)
	view.setup(self)
	panel.setup(self)
	add_child(mix)
	mix.setup(self)
	refresh_slots()
	index=1 if latest>=0 else 0
	if not test_mode:
		get_window().title="青溪初晓 · 山中有回音"
		Engine.max_fps=60
	set_process(true)
	queue_redraw()

func file_path(n):
	return slot_prefix+str(n+1)+".json"

func refresh_slots():
	snapshots=[]
	latest=-1
	for i in SLOTS:
		var stored=null
		var file=read_path(i)
		if FileAccess.file_exists(file):
			stored=JSON.parse_string(FileAccess.get_file_as_string(file))
			if not valid(stored):stored={}
			elif latest<0 or stored.get("stamp",0)>snapshots[latest].get("stamp",0):latest=i
		snapshots.append(stored)

func read_path(n):
	return file_path(n)

func valid(d):
	if not d is Dictionary or d.get("version")!=1:return false
	for k in ["step","x","y","land","herbs","heard","reply","hits","best"]:
		if not (d.get(k) is int or d.get(k) is float):return false
		if not is_finite(float(d[k])):return false
	for k in ["stamp","facing"]:
		if k in d and not (d[k] is int or d[k] is float):return false
	if int(d.land) not in range(paths.size()) or int(d.step) not in range(17):return false
	if d.herbs<0 or d.herbs>7 or d.heard<0 or d.heard>31:return false
	return paths[int(d.land)].restorable(Vector2(d.x,d.y))

func enrich_save(_data):
	pass

func save():
	if slot<0:return
	var data={"version":1,"stamp":Time.get_unix_time_from_system(),"land":land,"x":pos.x,"y":pos.y,"facing":direction,"step":step,"herbs":herbs,"heard":heard,"reply":reply,"hits":hits,"best":best}
	enrich_save(data)
	if not valid(data) or not Journal.write(file_path(slot),data):
		save_error=true
		toast("存档未写入，请检查可用空间")
		return
	save_error=false
	snapshots[slot]=data
	latest=slot

func start(n,fresh):
	clear_route()
	slot=n
	automatic=false
	clean=false
	fade=.57
	notice=""
	display=0.
	listening=-1
	heard=0
	step=0
	land=0
	herbs=0
	hits=0
	reply=0
	best=0
	pos=C.BED
	direction=2
	if not fresh:
		var data=snapshots[n]
		land=int(data.land)
		pos=paths[land].safe(Vector2(data.x,data.y))
		direction=clampi(int(data.get("facing",0)),0,3)
		step=int(data.step)
		herbs=int(data.herbs)
		heard=int(data.heard)
		reply=clampi(int(data.reply),0,1)
		hits=clampi(int(data.hits),0,3)
		best=clampi(int(data.best),0,6)
		if step==5 and herbs==7:step=6
	banner=0.
	set_mode("walk")
	recenter()
	if fresh:save()
	if step==0:talk(T.WAKE,"breakfast")
	elif step==14:talk(T.SHAME,"answer")
	else:banner=2.

func checkpoint(to):
	step=to
	listening=-1
	save()

func set_mode(m):
	mode=m
	age=0.
	index=0
	clean=false
	if m!="walk":clear_route()
	queue_redraw()

func clear_route():
	road.clear()
	walking=false
	pending=""
	pursuit=[]
	following=false

func relocate(zone,point):
	clear_route()
	if land!=zone:banner=2.2
	land=zone
	pos=paths[land].safe(point)
	direction=3 if land==3 else 2 if point.x<150 else 1 if point.x>1000 else 0
	recenter()
	fade=.35
	set_mode("walk")
	mix.fx("step")
	save()

func recenter():
	scroll=(pos-CENTER).clamp(ZERO,paths[land].bounds-CENTER*2).round()

func toast(s):
	notice=s
	display=2.5

func number_of(mask):
	var n=0
	while mask>0:
		n+=mask&1
		mask=mask>>1
	return n

func chapter():
	return int(step>=9)

func avatar():
	if mode=="talk" and (after=="answer" and page>=2 or after=="respond" and page<6):return 2
	if mode=="choose" and after=="answer":return 2
	if mode=="talk" and after=="pack":return 1
	if mode=="trial" and rhythm=="verdict":return 2
	return 1 if step>=4 else 0

func visible_npc(actor):
	if actor[0]==6 and step>=15:return false
	return actor[0]!=3 or (land==0 and step<2) or (land==1 and step>=2)

func occupied_feet()->PackedVector2Array:
	var feet:=PackedVector2Array()
	for npc in C.CAST[land]:
		if visible_npc(npc):feet.append(npc[2])
	return feet

func nearest_orchid():
	var answer=-1
	var distance=INF
	for i in 3:
		if herbs&(1<<i):continue
		var d=pos.distance_to(C.FLOWERS[i])
		if d<distance:
			answer=i
			distance=d
	return answer

func echo():
	return listening>=0 and listening<5

func destination():
	if echo():return C.ECHO_LANDS[listening]
	if step==16:return land
	return C.REALMS[step]

func quest():
	if echo():return "听山 · "+C.ECHO_PLACES[listening]
	if step==5:return "采照夜兰　%d / 3"%number_of(herbs)
	return C.TASKS[step]

func goal():
	if destination()!=land:
		var exits=C.EXITS[land]
		var ex=exits[-1] if destination()>land else exits[0]
		return [ex[0],ex[1],"gate"+str(ex[2])]
	if echo():return [C.ECHO_POS[listening],"收下回音","listen"]
	if step==16:return []
	return [C.FLOWERS[nearest_orchid()] if step==5 else C.AT[step],C.ACTION[step],"main"]

func reach(obj):
	if obj[2]=="main" and step==1:return 43.
	if obj[2]=="main" and step in [8,9,10,12]:return 42.
	if obj[2].begins_with("gate"):return 35.
	return 31.

func objects():
	var result=[]
	var target=goal()
	if target:result.append(target)
	if step==5 and land==3 and not echo():
		for i in 3:
			if not (herbs&(1<<i)) and C.FLOWERS[i]!=target[0]:result.append([C.FLOWERS[i],"采照夜兰","main"])
	if land==3 and step==8:result.append([C.FALLS,"随药队下山","ride"])
	if land==1 and step==16 and heard==31:result.append([C.BRIDGE,"打水漂","skip"])
	for ex in C.EXITS[land]:
		result.append([ex[0],ex[1],"gate"+str(ex[2])])
	for npc in C.CAST[land]:
		if not visible_npc(npc):continue
		result.append([npc[2],"交谈 · "+npc[1],"npc"+npc[1]])
	if land==0:
		result.append([Vector2(495,270),"看炉火","stove"])
		result.append([Vector2(445,157),"翻药谱","book"])
	if land==3:
		result.append([Vector2(962,825),"读山碑","marker"])
		result.append([Vector2(1090,468),"看湖光","lake"])
	return result

func can_interact(item:Array,at:Vector2)->bool:
	if at.distance_to(item[0])>reach(item):return false
	# Props may point into furniture or water. Check the walkable contact
	# point, ignoring people (the speaker occupies their own destination).
	var contact=paths[land].safe(item[0])
	return contact!=null and paths[land].line(at,contact)

func nearby():
	var other=[]
	var nearest=INF
	for item in objects():
		var d=pos.distance_to(item[0])
		if can_interact(item,pos):
			if item[2] in ["main","listen","ride","skip"]:return item
			if d<nearest:
				nearest=d
				other=item
	return other

func navigate(p,id="",auto=false):
	clear_route()
	road=paths[land].route(pos,p,occupied_feet())
	if not road:
		toast("那边走不通，试试点在路面上")
		return
	pending=id
	following=auto

func route_goal():
	if road:
		clear_route()
		return
	var target=goal()
	if not target:
		journal()
		return
	pursue(target)

func pursue(item):
	clear_route()
	if can_interact(item,pos):
		activate(item)
		return
	var people:=occupied_feet()
	for point in approach_points(item):
		var path=paths[land].route(pos,point,people)
		if not path or not can_interact(item,path[-1]):continue
		road=path
		pending=item[2]
		pursuit=item
		following=true
		return
	toast("那边走不通，试试点在路面上")

func person_target(item:Array)->bool:
	return item[2].begins_with("npc") or item[2]=="main" and step in [8,9,10,12]

func approach_points(item:Array)->Array:
	var center:Vector2=item[0]
	var path=paths[land]
	if not person_target(item):
		var front:=center+Vector2(0,18)
		if item[2]=="main" and step in [3,5,6,7,11] and can_interact(item,front):
			return [front,center]
		return [center]
	# Try the near shoulder first, then the far one. Prefer a clear straight
	# walk to either side over circling around a table, wall or the speaker.
	var side:=1. if pos.x>=center.x else -1.
	var dx:=minf(34.,reach(item)-3.)*side
	var people:=occupied_feet()
	var direct: Array[Vector2]=[]
	var detours: Array[Vector2]=[]
	for offset in [Vector2(dx,7),Vector2(-dx,7),Vector2(dx,-7),Vector2(-dx,-7),Vector2(0,23),Vector2(0,-23)]:
		var point:Vector2=center+offset
		if not can_interact(item,point) or not path.line(point,point,people):continue
		if path.line(pos,point,people):direct.append(point)
		else:detours.append(point)
	# A narrow lane may leave only enough room for a short diagonal step.
	if direct.is_empty() and detours.is_empty():
		for i in 8:
			var point:=center+Vector2.from_angle(i*PI/4.)*18.
			if can_interact(item,point) and path.line(point,point,people):detours.append(point)
	return direct+detours

func approach(item):
	var points:=approach_points(item)
	return points[0] if points else item[0]

func click_ground(spot):
	var pick=[]
	var dist=INF
	for obj in objects():
		var center=obj[0]
		if obj[2]=="main" and step==1:center=C.BOWL
		var d=spot.distance_to(center-Vector2(0,13))
		if d<=29. and d<dist:
			pick=obj
			dist=d
	if pick:pursue(pick)
	else:navigate(spot)

func use():
	# Confirming a selected target in transit must not activate an unrelated
	# doorway or passer-by. Manual movement, Tab and Escape still cancel.
	if pursuit:
		if can_interact(pursuit,pos):arrive()
		return
	if road:clear_route()
	var obj=nearby()
	if obj:activate(obj)
	else:toast("走近一点再按 E　·　Tab 循路")

func arrive():
	var request=pending
	var selected=pursuit
	clear_route()
	if request=="":return
	for obj in objects():
		if obj[2]!=request or (selected and selected[0]!=obj[0]):continue
		if can_interact(obj,pos):
			activate(obj)
			return
	toast("走近一点再按 E　·　Tab 循路")

func activate(item):
	var id=item[2]
	clear_route()
	if id=="main":
		primary()
	elif id=="listen" and echo():
		found=listening
		listening=-1
		mix.fx("jade")
		talk(C.MEMORIES[found]+(C.EXTRA if number_of(heard)==4 else []),"heard")
	elif id=="ride":ride()
	elif id=="skip":skipping()
	elif id.begins_with("gate"):
		var zone=int(id.right(1))
		if land==0 and step<2:
			talk([["娘","肚子空着，哪有力气走山路？先把粥喝了。"]])
		elif land==1 and zone==2 and step<5:
			toast("先"+C.TASKS[step]+"吧")
		else:
			for ex in C.EXITS[land]:
				if zone==ex[2]:
					relocate(zone,ex[3])
					return
	elif id.begins_with("npc"):
		var nameplate=id.substr(3)
		if nameplate=="采药人" and step==8:
			pick_one("ride")
			return
		var line=C.CHAT[nameplate]
		if nameplate=="娘":
			if step<2:line="粥还热着。喝了再走。"
			elif step==3:line="药篓就在门口。背上试试，我替你调一调带子。"
			elif best==6:line="这回打了六下？等你爹回来，你俩又有得比了。"
			elif step>=15:line="回来啦？饿不饿？锅里有饭，自己盛啊。"
			elif step>=9:line="先到望山亭找你那朋友。测完早点回来吃饭。"
		if nameplate=="陌生少年" and step>=10:line="往东进镇，问仙塔就在街市中央。"
		if nameplate=="卫执事" and step>=15:line="零刻那行字旁边，我又添了一行。反走三刻，待查。"
		if nameplate=="围观的少年" and step>=15:line="喂，丑……阿禾。对不住啊。"
		if nameplate=="林小竹":
			if step==11:line="风往西南吹了，刚才又听见铃铛响……"
			if step>=15:line="哥哥，刚才那些人笑的时候，我还以为你真不难过呢。" if reply==0 else "我把手搁上去才敢回头看。哥哥，你果然还在那儿。"
		talk([[nameplate,line]])
	else:
		var extra={"stove":"灶火还红着。水壶咕嘟一响，玉璧也在口袋里响了一声。" if step>=8 else "炉子里还有火。出门前得把炉门掩好。","book":"照夜兰，喜水，采花时要留根。咦，我小时候画的那只乌龟还在。","marker":"落霞岭。沿着水声往里走，就到听瀑栈道了。","lake":"爹带我上山采药，都是在这儿灌满水再走。"}
		talk([["阿禾",extra.get(id,"……")]])


func primary():
	direction=3
	match step:
		1:
			mix.fx("bowl")
			talk([["阿禾","爹今天不在，我得一个人去落霞岭了。"]],"out")
		2:
			step=3
			relocate(1,C.ENTRIES[1])
		3:
			mix.fx("cloth")
			direction=1
			talk(C.GOODBYE,"pack")
		4:talk(C.CROSS,"cross")
		5:
			number=nearest_orchid()
			var n=number_of(herbs)
			mix.fx("leaves")
			talk([T.PICK[n]] if n<2 else T.PICK.slice(2),"picked")
		6:
			mix.fx("jade")
			talk(T.FOUND,"knock")
		7:riddle()
		8:
			mix.fx("cloth")
			talk(T.HOME,"dry")
		9:talk(T.LIST,"news")
		10:talk(T.TICKET,"lost")
		11:
			mix.fx("bell")
			talk(T.TOKEN,"found")
		12:talk(T.RETURN,"returned")
		13:
			pos=C.STAND
			talk(T.TRIAL,"trial")
		14:talk(T.SHAME,"answer")
		15:
			pos=C.PAVILION
			direction=0
			mix.coda()
			talk(T.END,"end")

func talk(script,then=""):
	cue=0
	lines=script
	page=0
	after=then
	line_time=0.
	set_mode("talk")

func advance():
	if page+1>=lines.size():
		finish_talk()
		return
	page+=1
	cue=0
	line_time=0.
	if after in ["picked","cross"] and page==1:mix.fx("jade")
	elif after=="breakfast" and page==1:mix.fx("cloth")
	elif after=="answer" and page==2:mix.fx("bowl")
	elif after=="respond" and page==5:mix.fx("cloth")
	else:mix.fx("page",1.07,-16.)

func finish_talk():
	set_mode("walk")
	match after:
		"breakfast":checkpoint(1)
		"out":checkpoint(2)
		"pack":
			checkpoint(4)
			mix.fx("chime")
			toast("背上药篓　·　向东过桥")
		"cross":checkpoint(5)
		"picked":
			herbs|=1<<number
			checkpoint(6 if herbs==7 else 5)
			mix.fx("chime")
			toast("照夜兰　%d / 3"%number_of(herbs))
		"knock":
			checkpoint(7)
			riddle()
		"open":
			checkpoint(8)
			pick_one("ride")
		"dry":pick_one("dry")
		"news":checkpoint(10)
		"lost":
			checkpoint(11)
			listening=5
			mix.fx("bell",.95)
			toast("回音璧感应到了细微的铃声")
		"found":checkpoint(12)
		"returned":checkpoint(13)
		"trial":
			set_mode("trial")
			round_id=0
			hits=0
			rhythm="aim"
			timer=0.
		"answer":pick_one("answer")
		"respond":
			direction=0
			checkpoint(15)
		"end":
			checkpoint(16)
			set_mode("chapter")
		"heard":
			heard|=1<<found
			checkpoint(step)
			mix.fx("bell")
			toast("回音入璧 · "+C.TITLES[found]+"　%d / 5"%number_of(heard))
		"replay":
			set_mode("album")
			index=found

func pick_one(kind):
	after=kind
	set_mode("choose")

func options():
	match after:
		"ride":return ["随采药人回青溪村","我想自己下山"]
		"dry":return ["陪娘晒药三日","等一会儿再来"]
	return ["小丑给各位作个揖！","不许拿小竹取笑。"]

func decide(i):
	if after=="answer":
		reply=i
		var quiet=T.QUIET.duplicate(true)
		if hits==3:quiet[0][1]="三息分毫不差。你收手的那一瞬间，秤竟往回走了三刻。"
		if hits==0:quiet[0][1]="刚才那几息没定住，回头还得再练。奇怪，你一收手，秤却往回走了三刻。"
		talk(T.REPLIES[i]+quiet,"respond")
	elif i==1:set_mode("walk")
	elif after=="ride":ride()
	else:
		pos=Vector2(287,278)
		recenter()
		set_mode("drying")
		mix.fx("leaves")

func ride():
	relocate(1,Vector2(279,283))
	toast("青溪村　·　篓里的兰花还带着露水")

func dry_next(end=false):
	if end or index==2:
		set_mode("chapter")
		checkpoint(9)
		mix.fx("finish")
		return
	index+=1
	age=0.
	mix.fx("leaves" if index==1 else "cloth")

func riddle():
	set_mode("knock")
	knocks.clear()
	cue=0
	failed=false

func tap(long_note):
	cue=3
	knocks.append(long_note)
	failed=false
	age=0.
	mix.fx("bowl" if long_note else "wood")
	if knocks.size()==3:
		if knocks==[false,false,true]:
			mix.fx("jade")
			talk(T.OPEN,"open")
		else:
			failed=true
			knocks.clear()

func aligned():
	return absf(wrapf(needle()-arc_center(),-PI,PI))<.48

func needle():return -PI/2+timer*[2.1,-2.52,2.98][round_id]
func arc_center():return [.28,2.34,4.05][round_id]

func settle(success):
	rhythm="lock"
	timer=0.
	hit=success
	if hit:hits+=1
	mix.fx("bell" if success else "wood",1.+.12*round_id)

func trial_frame(dt):
	timer+=dt
	if rhythm=="aim" and timer>5.82:settle(false)
	elif rhythm=="lock" and timer>.74:
		timer=0.
		if round_id<2:
			round_id+=1
			rhythm="aim"
		else:
			rhythm="drain"
			mix.fx("jade",.65)
			cue=0
	elif rhythm=="drain":
		if cue<3 and timer>[.58,.97,1.69][cue]:
			mix.fx("bowl" if cue==2 else "wood")
			cue+=1
		if timer>2.17:
			rhythm="verdict"
			timer=0.
			direction=0
			mix.fx("bowl")
	elif rhythm=="verdict" and timer>2.86:verdict()

func verdict():
	checkpoint(14)
	talk(T.SHAME,"answer")

func journal():
	set_mode("book")
	mix.fx("page")

func nearest_voice():
	if step==11:return 5
	var n=-1
	var d=INF
	for i in 5:
		if heard&(1<<i):continue
		var gap=abs(land-C.ECHO_LANDS[i])*2000.+pos.distance_to(C.ECHO_POS[i])
		if gap<d:
			d=gap
			n=i
	return n

func album():
	set_mode("album")
	index=clampi(nearest_voice(),0,4)
	mix.fx("page")

func listen():
	if step<8:
		toast("尚未拾得回音璧")
		return
	clear_route()
	if listening>=0:
		listening=-1
		return
	listening=nearest_voice()
	if listening<0:album()
	else:
		mix.fx("jade")
		delay=1.32

func recall(i,replay=false):
	if heard&(1<<i):
		if step==16 and heard==31 and not replay:
			listening=-1
			relocate(C.ECHO_LANDS[i],C.ECHO_POS[i])
			mix.fx("jade")
			return
		found=i
		talk(C.MEMORIES[i]+(C.EXTRA if heard==31 else []),"replay")
		return
	listening=5 if step==11 else i
	set_mode("walk")
	mix.fx("jade")
	route_goal()

func skipping():
	set_mode("skip")
	timer=0.
	bounce_count=0
	rhythm="aim"
	quota=0

func release():
	if rhythm=="result":skipping()
	elif rhythm=="aim":
		var diff=absf(sin(timer*2.13-PI*.5))
		quota=clampi(6-floori(diff*6.1),1,6)
		rhythm="flight"
		timer=0.
		mix.fx("leaves",1.35)

func skip_frame(dt):
	timer+=dt
	if rhythm!="flight":return
	while bounce_count<quota and timer>=.39+.35*bounce_count:
		bounce_count+=1
		mix.fx("plop" if bounce_count==quota else "skim",.87+bounce_count*.077)
	if timer>.41+.35*quota:
		rhythm="result"
		timer=0.
		best=maxi(quota,best)
		if quota==6:mix.fx("jade")
		save()

func walk(dt,move,run):
	var before=pos
	var people:=occupied_feet() if move!=ZERO or road else PackedVector2Array()
	if move!=ZERO:
		clear_route()
		var v=move.normalized()*dt*(152. if run else 91.)
		var parts=ceili(v.length())
		for i in parts:
			var d=v/parts
			if paths[land].line(pos,pos+d,people):pos+=d
			elif paths[land].line(pos,pos+Vector2(d.x,0),people):pos.x+=d.x
			elif paths[land].line(pos,pos+Vector2(0,d.y),people):pos.y+=d.y
	elif road:
		var remain=dt*(164. if following else 120.)
		while not road.is_empty() and remain>0:
			var next=pos.move_toward(road[0],remain)
			if not paths[land].line(pos,next,people):
				clear_route()
				break
			remain-=pos.distance_to(next)
			pos=next
			if pos.distance_to(road[0])<.001:road.pop_front()
			else:break
		if road.is_empty() or (pursuit and person_target(pursuit) and can_interact(pursuit,pos)):
			var request=pending
			arrive()
			if request!="":return
	var diff=pos-before
	walking=diff.length_squared()>.00001
	if walking:
		direction=(2 if diff.x>0 else 1) if absf(diff.x)>absf(diff.y) else (0 if diff.y>0 else 3)
		foot+=diff.length()
		foot_sound+=diff.length()
		if foot_sound>23.:
			foot_sound=0.
			mix.fx("step",1.+.05*sin(foot),-14.)
	if listening>=0 and land==destination():
		delay-=dt
		var d=pos.distance_to(goal()[0])
		if delay<0 and d<230:
			mix.fx("bell" if listening==5 else "wood",.86+(1.-d/230.)*.4,-7.-d*.06)
			delay=.77+d*.007
	scroll=scroll.lerp((pos-CENTER).clamp(ZERO,paths[land].bounds-2*CENTER),1.-exp(-dt*12.))

func tick(dt,move=ZERO,run=false):
	clock+=dt
	age+=dt
	line_time+=dt
	banner=maxf(0.,banner-dt)
	display=maxf(0.,display-dt)
	fade=maxf(0.,fade-dt)
	mix.tick(dt)
	match mode:
		"walk":walk(dt,move,run)
		"talk":
			if (after=="breakfast" and page==0) or (after=="end" and page==2) or (after=="picked" and page==0 and herbs in [3,5,6]):
				if cue<3 and line_time>[.32,.74,1.35][cue]:
					mix.fx("bowl" if cue==2 else "wood",.9,-9.)
					cue+=1
			if automatic and not clean and line_time>maxf(3.15,1.46+.14*lines[page][1].length()):advance()
		"drying":
			if age>4.85:dry_next()
		"knock":
			if cue<3 and age>[.39,.88,1.68][cue]:
				mix.fx("bowl" if cue==2 else "wood")
				cue+=1
		"trial":trial_frame(dt)
		"skip":skip_frame(dt)

func _process(delta):
	if paused:return
	var axis=ZERO
	if mode in ["walk","inside"]:
		axis=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	tick(minf(.11,delta),axis,Input.is_key_pressed(KEY_SHIFT))
	queue_redraw()


func menu_count():
	match mode:
		"title":return 5
		"new","load":return 4
		"pause":return 5
		"choose","knock","replace":return 2
		"album":return 5
	return 0

func change(key):
	if key=="sound":
		muted=not muted
		mix.mute(muted)
		toast("已静音" if muted else "声音已开启")
	elif key=="screen":
		var fullscreen=DisplayServer.window_get_mode() in [DisplayServer.WINDOW_MODE_FULLSCREEN,DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN]
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fullscreen else DisplayServer.WINDOW_MODE_FULLSCREEN)

func back():
	match mode:
		"title":return
		"new","load":
			set_mode("title")
			index=1 if latest>=0 else 0
		"replace":set_mode("new")
		"talk":
			if clean:clean=false
			else:finish_talk()
		"choose":
			if after!="answer":set_mode("walk")
		"chapter":confirm()
		"drying":dry_next(true)
		"trial":
			if rhythm in ["aim","lock"]:
				rhythm="drain"
				timer=0.
				cue=0
			elif rhythm=="verdict":verdict()
		"walk":
			if road or listening>=0:
				clear_route()
				listening=-1
			else:
				save()
				set_mode("pause")
		_:set_mode("walk")

func confirm():
	match mode:
		"title":
			match index:
				0:
					set_mode("new")
					index=maxi(0,snapshots.find(null))
				1:
					if latest>=0:start(latest,false)
					else:toast("还没有存档，请开始新旅程")
				2:
					set_mode("load")
					index=maxi(0,latest)
				3:change("sound")
				4:
					get_tree().set_meta("hd2d_return",true)
					get_tree().change_scene_to_file("res://dawn/title.tscn")
		"new","load":
			if index==3:back()
			elif mode=="load":
				if snapshots[index]:start(index,false)
				else:toast("此处没有可读存档")
			elif snapshots[index]!=null:
				number=index
				set_mode("replace")
			else:start(index,true)
		"replace":
			if index==1:start(number,true)
			else:back()
		"walk":use()
		"talk":
			if clean:clean=false
			else:advance()
		"choose":decide(index)
		"chapter":
			if step==9:talk(T.NEXT)
			else:
				set_mode("walk")
				toast("两章已毕　·　按 U 听山，或 K 翻阅手记")
		"drying":dry_next()
		"knock":tap(index==1)
		"trial":
			if rhythm=="aim" and timer>=.12:settle(aligned())
			elif rhythm=="verdict" and timer>.35:verdict()
		"album":recall(index)
		"book","atlas":set_mode("walk")
		"skip":release()
		"pause":
			match index:
				0:set_mode("walk")
				1:
					save()
					set_mode("walk")
					if not save_error:toast("已记下足迹 · 存档 %d"%(slot+1))
				2:change("sound")
				3:change("screen")
				4:
					save()
					if save_error:return
					slot=-1
					refresh_slots()
					set_mode("title")
					index=1

func keyboard(code):
	if code==KEY_F:change("screen");return
	if code==KEY_N:change("sound");return
	if code==KEY_ESCAPE:back();return
	if code==KEY_SPACE and mode=="album":recall(index,true);return
	if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:confirm();return
	if menu_count():
		if code in [KEY_DOWN,KEY_RIGHT,KEY_S,KEY_UP,KEY_LEFT,KEY_W]:
			var inc=1 if code in [KEY_DOWN,KEY_RIGHT,KEY_S] else -1
			index=posmod(index+inc,menu_count())
			mix.fx("wood",1.47,-14.)
			return
		if code>=KEY_1 and code<=KEY_5 and code-KEY_1<menu_count() and mode not in ["title","pause"]:
			index=code-KEY_1
			if mode!="album":confirm()
			return
	match mode:
		"talk":
			if code==KEY_A:automatic=not automatic
			if code==KEY_H:clean=not clean
		"walk":
			match code:
				KEY_TAB:route_goal()
				KEY_M:set_mode("atlas")
				KEY_K,KEY_B:journal()
				KEY_U:listen()
				KEY_H:clean=not clean
				KEY_P:back()
		"book":
			if code==KEY_U and step>=8:album()
			elif code in [KEY_K,KEY_B]:back()
		"album":
			if code in [KEY_K,KEY_U]:back()
		"atlas":
			if code==KEY_M:back()
		"knock":
			if code==KEY_R:riddle()

func mouse(p,pressed):
	if menu_count():
		for i in menu_count():
			if panel.button(mode,i).has_point(p):
				if pressed or mode!="album":index=i
				if pressed and mode!="album":confirm()
				return
	if not pressed:return
	match mode:
		"walk":
			if not clean:
				for k in 4:
					if panel.corner(k).has_point(p):
						keyboard([KEY_M,KEY_K,KEY_U,KEY_P][k])
						return
				if panel.TRACK.has_point(p):route_goal();return
				if panel.MOVE_HINT.has_point(p):
					if p.x<151.:route_goal()
					else:toast("按住 Shift 跑步，点人物或物品可自动走近")
					return
				if panel.PROMPT.has_point(p) and not road and panel.prompt_rect(nearby()).has_point(p):use();return
				var mark=view.marker()
				if mark and (p/2.).distance_to(mark[0])<15.:pursue(goal());return
			project_click(p)
		"book":
			if step>=8 and panel.ECHO_BUTTON.has_point(p):album()
			else:back()
		"album":
			if panel.ECHO_BUTTON.has_point(p):confirm()
			elif Rect2(570,184,524,308).has_point(p) and heard&(1<<index):recall(index,true)
			elif not panel.SHEET.has_point(p):back()
		"atlas":
			var area=panel.map_rect()
			var target=goal()
			if target and p.distance_to(area.position+target[0]*area.size/paths[land].bounds)<=16.:
				set_mode("walk")
				pursue(target)
				return
			for ex in C.EXITS[land]:
				if panel.gate_rect(ex[0]).has_point(p):
					set_mode("walk")
					var item=[ex[0],ex[1],"gate"+str(ex[2])]
					if target and target[0]==ex[0]:item=target
					pursue(item)
					return
			if area.has_point(p):
				var dest=(p-area.position)*paths[land].bounds/area.size
				set_mode("walk")
				click_ground(dest)
			else:back()
		"talk":
			if not clean and panel.AUTO.has_point(p):automatic=not automatic
			elif not clean and panel.CLEAN.has_point(p):clean=true
			elif not clean and panel.SKIP.has_point(p):finish_talk()
			else:confirm()
		"pause":
			if not Rect2(400,80,480,554).has_point(p):back()
		"knock":
			if p.y>642:riddle()
		"new","load":
			if not panel.SHEET.has_point(p):back()
		"drying","skip":
			if p.x>1048 and p.y<79:back()
			else:confirm()
		"trial":
			if p.y>620 and Rect2(768,621,396,66).has_point(p):back()
			else:confirm()
		"chapter":confirm()

func project_click(p):
	click_ground(p/2.+scroll.round())

func _input(ev):
	if paused:return
	if ev is InputEventKey and ev.pressed and not ev.echo:keyboard(ev.keycode)
	elif ev is InputEventMouseButton and ev.pressed:
		if ev.button_index==MOUSE_BUTTON_RIGHT:
			if mode=="talk" and not clean:
				automatic=false
				clean=true
			else:back()
		elif ev.button_index==MOUSE_BUTTON_LEFT:mouse(ev.position,true)
	elif ev is InputEventMouseMotion:mouse(ev.position,false)

func _notification(what):
	if not is_node_ready() or test_mode:return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and slot>=0:save()
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_FOCUS_IN]:
		paused=what==NOTIFICATION_APPLICATION_FOCUS_OUT
		mix.focus(paused)

func _draw():
	draw_set_transform(ZERO,0.,Vector2(2,2))
	view.paint()
	draw_set_transform(ZERO,0.,Vector2.ONE)
	panel.paint()
	if fade>0.:draw_rect(Rect2(0,0,1280,720),Color(.035,.062,.112,clampf(fade*1.97,0.,1.)))
