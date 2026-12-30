extends SceneTree
## Optional headless integration check. No UI replacement. The production run
## controller owns chapter switching, snapshots and failures. No disk writes.
const Host = preload("res://core/run.gd")
const Replay = preload("res://opening/replay.gd")
var replay=Replay.new()
var failed:=false
var inputs:=0
var snapshots:=0
var atlas:=[]

func check(ok: bool, note: String) -> bool:
	if not ok and not failed:
		failed=true
		printerr("HOST FAILURE · ",note)
	return not failed

func fresh():
	var r=Host.new()
	r.testing=true
	r.fresh()
	return r

func step(r,id: String) -> void:
	if failed: return
	var a: Dictionary=r.choice(id)
	if not check(not a.is_empty() and not a.get("disabled",false),r.v.title+" illegal "+id): return
	var targets: Dictionary=atlas[r.v.map-1].points
	if not check(targets.has(r.v.at) and targets.has(a.get("at",r.v.at)),r.v.title+" POI"): return
	if not check(not r.commit("!bad_id"),"unavailable action"): return
	if not check(r.commit(id),"host refused "+id): return
	inputs+=1

func campaign() -> void:
	var r=fresh()
	var ids: Array=replay.campaign()
	var visits:=[]
	var landmarks:=[]
	var checks:=[]
	var last:=0
	for id in ids:
		if failed: return
		var v: Dictionary=r.v
		if v.map!=last:
			visits.append([v.map,v.get("spawn","A")])
			last=v.map
		if not v.remote:
			var point: String=str(v.map)+"/"+v.at
			if not point in landmarks: landmarks.append(point)
		if not v.get("checkpoint","").is_empty() and not v.checkpoint in checks: checks.append(v.checkpoint)
		var phase: String=r.s.local.phase
		var duplicate_step: bool=phase in ["p.sign","g.clean","g.debt","f.confirm","m.post","m.examine","e.end"] or r.s.turn%27==0
		var previous: Dictionary=r.snap() if duplicate_step else {}
		step(r,id)
		if not check(r.fail_msg=="","unexpected "+r.fail_msg): return
		if duplicate_step:
			var now: Dictionary=r.snap()
			var screen: Dictionary=r.v.duplicate(true)
			r.rewind(bytes_to_var(var_to_bytes(previous)))
			step(r,id)
			if not check(now==r.snap() and screen==r.v,"replay changed state at "+phase): return
			snapshots+=1
	if not check(visits==[[1,"A"],[2,"A"],[4,"A"],[2,"B"]],"spawns "+str(visits)): return
	if not check(r.s.index==1 and r.v.act=="第二幕" and r.v.at=="O" and r.v.map==2 and r.choice("serve").has("label"),"middle breakfast"): return
	if not check(r.s.VAR_SUSPICION==20 and r.s.VAR_TRUST_GU==35 and r.s.VAR_KARMA_TAN==2 and not r.s.FLAG_ROUTE_ALLY,"entry globals"): return
	if not check(r.s.facts.get("备饭三份",false) and r.s.bag=={"十两汇票存根":1,"空心镖壳":1},"entry evidence"): return
	if not check(r.s.turn==ids.size(),"lost or extra step"): return
	print("Controller · ",ids.size()," actions, ",visits,"; ",landmarks.size()," unique nonremote sites; ",checks.size()," checkpoints; ",snapshots," binary rewinds")
	print("Middle D0 · ",r.v.title," [",r.s.VAR_SUSPICION,",",r.s.VAR_TRUST_GU,",",r.s.VAR_KARMA_TAN,"]")
	step(r,"serve")
	if not check(r.v.act=="第二幕" and r.s.local.phase=="breakfast","second module acceptance"): return

func fatal(where: String, o: Dictionary) -> void:
	var r=fresh()
	for id in replay.route(o):
		step(r,id)
		if failed: return
		if r.fail_msg!="": break
	if not check(r.fail_msg=="提前夺舍" and r.s.local.phase=="x.end" and r.s.local.death_at==where,"death "+where): return
	var first: Dictionary=r.before.duplicate(true)
	var retry: Dictionary=r.retry.duplicate(true)
	var d: int=r.s.local.day
	if not check(not r.commit("morning"),"dead state accepted action"): return
	r.retry_from(first)
	if not check(r.fail_msg=="" and r.s.VAR_SUSPICION<100 and r.s.local.day==d,"lost pre-failure snapshot"): return
	var rescue: String="cancel" if where=="J" else "down"
	if where=="D": rescue="down"
	if where=="C": rescue="down"
	if not r.choice(rescue).is_empty():
		step(r,rescue)
		if not check(r.fail_msg=="","could not leave danger"): return
	r.retry_from(retry)
	if not check(r.fail_msg=="" and r.s.local.day==d and r.s.local.phase=="a.dawn","lost day-start snapshot"): return
	print("Host X01 · ",where," day ",d," risk and morning snapshots restored")

func _initialize() -> void:
	atlas=JSON.parse_string(FileAccess.get_file_as_string("res://world/index.json")).maps
	campaign()
	if not failed: fatal("D",{"doses":["full","full","full","full","full","full","full"],"miss2":10})
	if not failed: fatal("C",{"doses":["full","full","full","full","full","full","full"],"miss4":10})
	if not failed: fatal("J",{"doses":["half","full","purge","full","full","full","purge"],"miss2":4,"miss4":5})
	print("Host · ",inputs," commits, disk saves disabled · ","FAIL" if failed else "OK")
	quit(1 if failed else 0)
