extends SceneTree
const Module = preload("module.gd")
const Baseline = preload("baseline.gd")
const Ledger = preload("ledger.gd")
const Replay = preload("replay.gd")
const ITEMS = ["ITEM_POISON_MELT","ITEM_POISON_SWAP","ITEM_POISON_YANG","ITEM_MECH_TRAP","ITEM_MECH_NEEDLE","STATE_CHANGCHUN_LV4","ITEM_CULT_TALISMAN"]
const POI = {2:"ABCDEFGHIJKLMNO",3:"ABCDEFGHIJKLMN",4:"ABCDEFGHIJKLMN",5:"ABCDEFGHIJKLMN"}
var logic = Module.new()
var n := 0
var invalid := false

func fresh(suspicion:int=20,trust:int=35,karma:int=2) -> Dictionary:
	var state := {"local":{},"bag":{"十两汇票存根":1},"facts":{},"rescued":false,"cage_saved":false,
		"next":false,"failed":"","note":"","VAR_SUSPICION":suspicion,"VAR_TRUST_GU":trust,
		"VAR_KARMA_TAN":karma,"FLAG_ROUTE_ALLY":false}
	for key in ITEMS: state[key]=false
	logic.apply(state,"_start")
	return state

func check(ok: bool, message: String) -> bool:
	if not ok and not invalid:
		push_error(message)
		invalid = true
	return ok

func hit(state:Dictionary, id:String) -> bool:
	if invalid: return false
	var before := JSON.stringify(state)
	var v:Dictionary=logic.view(state)
	if not check(JSON.stringify(state)==before,"view mutated state"):return false
	if not check(v.has_all(["act","map","at","speaker","title","text","actions"]),"Missing keys: "+str(v)): return false
	if not check(POI.has(v.map) and v.at.length()==1 and v.at in POI[v.map],"Invalid POI "+str(v)):return false
	var ids={}
	var visible:=0
	for option in v.actions:
		if not check(not ids.has(option.id),"duplicate: "+str(option)):return false
		if not check(option.get("at",v.at) in POI[v.map],"Invalid action location"):return false
		ids[option.id] = not option.get("disabled",false)
		if ids[option.id] and not option.get("hidden",false):visible+=1
	if not check(visible>0,"No visible choice: "+str(v)):return false
	for key in v.get("keys",{}).values():
		if not check(ids.get(key,false),"Unreachable key "+key):return false
	if v.has("board"):
		for pin in v.board.cells:
			if not check(pin.y>=1 and pin.y<=v.board.rows.size() and pin.x>=1 and pin.x<=v.board.rows[pin.y-1].length() and v.board.rows[pin.y-1][pin.x-1]!=" ","outside board "+str(pin)):return false
			if pin.has("id") and not check(ids.has(pin.id),"pin missing "+str(pin)):return false
	if not check(ids.get(id,false),"step %d, id '%s' unavailable in %s (%s), got %s, %s" % [n,id,state.local.phase,v.title,str(ids),v.text]):return false
	state.note=""
	logic.apply(state,id)
	n+=1
	return true

func play(state:Dictionary, inputs) -> bool:
	if invalid:return false
	var ids = inputs if inputs is Array else Replay.split_ids(inputs)
	for id in ids:
		if not hit(state,id):return false
	return true

func early_tests() -> void:
	for ally in [true,false]:
		var state:=fresh()
		if not play(state,Replay.before_calendar(ally)):return
		check(state.VAR_SUSPICION==20 and state.VAR_TRUST_GU==(50 if ally else 30) and state.FLAG_ROUTE_ALLY==ally,"D3 values")
		check(state.VAR_KARMA_TAN==2 and state.ITEM_CULT_TALISMAN and not state.STATE_CHANGCHUN_LV4 and state.bag["看窑铁牌"]==1 and state.bag["黑血碎布"]==1,"D3 carry")
		check(state.local.traces.is_empty() and state.local.day==3 and state.local.phase=="return","D3 traces")
		print("D0–D2 ", "A" if ally else "B",": S=",state.VAR_SUSPICION," T=",state.VAR_TRUST_GU," K=",state.VAR_KARMA_TAN)
	var s:=fresh(0,19,0)
	if not play(s,Replay.to_decision()):return
	play(s,"tell")
	check(s.local.phase=="decision","T19 refused")
	play(s,"badge fit turn fit join teach wire pin wire spring rest")
	check(s.VAR_TRUST_GU==34 and s.FLAG_ROUTE_ALLY and s.bag["看窑铁牌"]==1,"badge + free lesson")
	s=fresh(0,20)
	play(s,Replay.to_decision())
	play(s,"tell join")
	check(s.FLAG_ROUTE_ALLY and s.VAR_TRUST_GU==35,"T20 accepts")
	s=fresh(0,20,0)
	play(s,Replay.MORNING+" porridge pour porridge bowl turn turn cover "+Replay.EVIDENCE)
	play(s,"right up right right up right right up right")
	check(s.VAR_SUSPICION==6 and s.local.hits==3 and s.local.pos=="A4","traps only charge twice")
	play(s,Replay.TRAIL+" "+Replay.PIT+" heavy light light heavy promise "+Replay.DECISION)
	check(s.VAR_KARMA_TAN==2 and s.bag["看窑铁牌"]==1,"porridge and rhythm")
	s=fresh(97)
	play(s,Replay.MORNING+" "+Replay.EVIDENCE+" right up right")
	check(s.VAR_SUSPICION==100 and not s.bag.has("看窑铁牌"),"immediate death")

func _initialize() -> void:
	early_tests()
	if not invalid:infiltration_tests()
	if not invalid:market_tests()
	if not invalid:audit_tests()
	if not invalid:rescue_tests()
	if not invalid:craft_tests()
	if not invalid:training_tests()
	if not invalid:journal_tests()
	if not invalid:overview_tests()
	for branch in ["A","B","C"]:
		if not invalid: route_tests(branch)
	print("middle ", "FAIL" if invalid else "PASS", " actions=",n)
	quit(1 if invalid else 0)

func compare_day(s:Dictionary, branch:String) -> bool:
	var d:int = s.local.day
	var record:Dictionary=s.local.history.back()
	var check_data:Array = Baseline.A[d-3] if branch=="A" else Baseline.B[d-3]
	var materials={}
	for k in s.bag:
		if k in Ledger.SOURCE:materials[k]=s.bag[k]
	var jobs={}
	for k in s.local.prog:
		if s.local.prog[k]>0:jobs[k]=s.local.prog[k]
	var got:Array=[s.VAR_SUSPICION,record.peak,record.audit,s.local.until,materials,jobs]
	for i in got.size():
		if not check(got[i]==check_data[i],"D%d %s · got %s, expected %s · %s" % [d,branch,str(got),str(check_data),str(record.log)]):return false
	for k in ["melt","swap","yang","trap","needle","train"]:
		if not check(s[Ledger.NIGHT[k][3]]==(s.local.prog[k]==Ledger.NIGHT[k][1].size()),"premature flag "+k):return false
	return true

func route_tests(branch:String) -> void:
	var s:=fresh()
	var count:=0
	var peak:=0
	for id in Replay.route(branch):
		if not hit(s,id):return
		count+=1
		if s.local.phase=="settled":
			peak=maxi(peak,s.local.peak)
			if branch!="C" and not compare_day(s,branch):return
		if s.VAR_SUSPICION==100:
			check(false,"unexpected death in "+branch)
			return
	if not check(s.next and s.facts.has("赴约") and s.facts["中篇日账"].size()==28,"D30 handoff"):return
	check(s.VAR_SUSPICION=={"A":77,"B":69,"C":0}[branch] and s.VAR_TRUST_GU=={"A":50,"B":40,"C":30}[branch],"S/T final")
	check(s.VAR_KARMA_TAN==(2 if branch=="C" else 3),"K final")
	check(s.FLAG_ROUTE_ALLY==(branch=="A") and s.rescued==(branch=="B") and not s.cage_saved,"Gu flags")
	check(s.facts["赴约"]["真功层数"]=={"A":3,"B":4,"C":0}[branch] and s.ITEM_CULT_TALISMAN,"level")
	if branch=="C":check(s.facts["毒窖结局"]=="血室被缚","transfer")
	var flags=""
	for key in ITEMS:flags+="1" if s[key] else "0"
	check(flags=={"A":"1111101","B":"1100111","C":"0000001"}[branch],"inventory "+flags)
	print("D0–D30 ",branch,": ",count," inputs, S=",s.VAR_SUSPICION," peak=",peak," T=",s.VAR_TRUST_GU," K=",s.VAR_KARMA_TAN," flags=",flags," L=",s.facts["赴约"]["真功层数"]," ",s.facts["赴约"]["顾"])

func allowed(s:Dictionary,key:String) -> bool:
	for option in logic.view(s).actions:
		if option.id==key:return not option.get("disabled",false)
	return false

func blocked(s:Dictionary,key:String) -> bool:
	if not check(not allowed(s,key),"unexpected action "+key):return false
	var copy:=JSON.stringify(s)
	logic.apply(s,key)
	return check(JSON.stringify(s)==copy,"invalid action applied "+key)

func safe_copy(s:Dictionary) -> Dictionary:
	var copy:Dictionary=bytes_to_var(var_to_bytes(s))
	check(copy==s and logic.view(copy)==logic.view(s),"save/restore mismatch")
	return copy

func infiltration_tests() -> void:
	var s:=fresh(20,35,3)
	if not play(s,Replay.MORNING+" towel shoe trace turn turn compare porridge bowl cover turn turn cover ledger right_wax left_wax nightfall hook enter cross"):return
	check(s.VAR_KARMA_TAN==3,"karma capped")
	for i in range(8):
		var v:Dictionary=logic.view(s)
		var r:=(i+1)%4
		var rows:Array=v.board.rows
		check((rows[2][2]=="~")==(r>=2) and (rows[1][5]=="~")==(r>=2) and (rows[2][4]=="~")==(r in [1,2]),"next-beat tiles "+str(r))
		if not play(s,"guide guide wait"):return
		check(s.local.t==i+1,"guide advanced clock")
	if not play(s,"right up wait right right right"):return
	check(s.local.pos=="D3" and s.local.hits==1 and s.VAR_SUSPICION==23,"shelter retry")
	if not play(s,"wait wait right right up right "+Replay.PIT+" light light heavy promise "+Replay.DECISION):return
	check(s.VAR_KARMA_TAN==3 and not s.facts.has("二幕选边"),"K capped, route not decided")
	if not play(s,"tell cancel hide cancel "+Replay.JOIN+" "+Replay.TOOLS+" seal bar study inside show check show check"):return
	check(s.local.help and s.local.traces==["scale"] and s.local.pos=="E5" and s.VAR_SUSPICION==23,"scale hint and deferred traces")
	if not play(s,"show hook0 hook4 hook2 hook0 hook1 hook2 hook4 hook1 check inside up check up reflect left left"):return
	check(s.local.help and s.local.traces==["scale","vent"],"vent triggered once")
	if not play(s,Replay.VENT.trim_prefix("inside ")+" inside wipe up up wipe up up"):return
	check(s.local.traces.size()==3 and s.local.help,"sand triggered once")
	if not play(s,Replay.SAND.trim_prefix("inside ")+" desk beam drawer n3 n5 n2 n3 names n2 n0 n1 n2 plan rub flip1 rub beam right left right"):return
	check(s.local.desk.size()==4 and not s.ITEM_CULT_TALISMAN and not s.bag.has("夺舍手记"),"atomic desk pending")
	s=safe_copy(s)
	if not play(s,"bundle "+Replay.TRUTH+" more more more more more"):return
	check(s.ITEM_CULT_TALISMAN and s.bag["夺舍手记"]==1 and s.bag["密室机括图"]==1 and s.bag["《长春功》残卷"]==1 and not s.STATE_CHANGCHUN_LV4,"four things, no level")
	blocked(s,"bundle")
	var restored:=safe_copy(s)
	if not play(s,"inside leave_dirty stay leave_dirty accept inside leave_dirty accept inside leave_dirty accept ladder reseal rope crooked return"):return
	check(s.VAR_SUSPICION==35 and s.local.peak==35 and s.local.traces.size()==3,"D3 max +12, leave dirty not double charged")
	if not play(restored,Replay.RESTORE.trim_suffix(" check ladder reseal rope crooked")):return
	blocked(restored,"hook1")
	if not play(restored,"check ladder reseal rope crooked return"):return
	check(restored.VAR_SUSPICION==35,"restoration does not erase needle")
	var high:=fresh(94)
	var early:=Replay.before_calendar(false)
	early.resize(early.size()-Replay.split_ids(Replay.RESTORE).size())
	if not play(high,early):return
	if not play(high,"inside leave_dirty accept inside leave_dirty accept inside leave_dirty accept ladder reseal rope crooked return"):return
	check(high.VAR_SUSPICION==100 and high.local.last_s.size()==2 and high.local.history.is_empty(),"D3 stops at lethal second trace")
	blocked_dead(high)
	print("D0–D2 edges: four beats / door order / K cap / undo / helper / 4 items / 3 traces / lethal trace OK")

func blocked_dead(s:Dictionary) -> void:
	var copy:=JSON.stringify(s)
	for key in ["sleep","duty","finish","accept","advance","enter","_start"]:logic.apply(s,key)
	check(JSON.stringify(s)==copy,"terminal state mutated")

func ready(branch:String="A",initial:int=20,target:int=3,karma:int=2) -> Dictionary:
	var s:=fresh(initial,35,karma)
	if not play(s,Replay.before_calendar(branch=="A")+["return"]):return s
	var days:=Replay.schedule(branch)
	for d in range(3,target):
		if not play(s,days[d-3]):return s
	return s

func dawn_shift(s:Dictionary,first:String,second:String="idle") -> bool:
	if not play(s,Replay.day_start(s.local.day)+Replay.day_job(first)):return false
	if s.local.ap>0:return play(s,Replay.day_job(second))
	return true

func market_tests() -> void:
	var s:=ready()
	if not play(s,Replay.day_start(3)+Replay.split_ids("herbs market accept begin street box collect")): return
	if not blocked(s,"umbrella") or not blocked(s,"armor"): return
	s.facts["黑市引路"]=true
	s.bag["半枚铜筹"]=1
	if not play(s,"armor later umbrella inside turn right right leave umbrella inside"):return
	s=safe_copy(s)
	if not play(s,"right right right right turn view0 back view1 back leave umbrella inside"):return
	if not check(s.local.stall.phase=="m.stock" and s.bag["半枚铜筹"]==1,"stall reset on preview"):return
	for i in 2:
		var t:=safe_copy(s)
		var name:String=["空心镖壳","夜白苔"][i]
		if not play(t,"view%d buy view%d"%[i,i]) or not blocked(t,"buy"):return
		if not play(t,"back leave armor"):return
		if not check(t.bag[name]==1 and not t.bag.has("半枚铜筹") and t.facts["已兑"+name],"stall charge"):return
		if not play(t,["letter soot rope back","moss paper nail back"][i]):return
		if not check(t.bag.get(name)==1 and t.local.ap==2 and not t.bag.has("针坯"),"wrong clue or cancel charged"):return
		if not play(t,["letter cloth","moss lining"][i]):return
		t=safe_copy(t)
		if not play(t,"answer finish") or not blocked(t,"armor"):return
		if not check(t.facts["裂甲回信"]==name and not t.bag.has(name),"armor consequence"):return
		if not play(t,"coach") or not blocked(t,"coach"):return
		if not check(t.local.ap==0 and t.bag["针坯"]==1 and t.bag["照魄砂"]==1 and t.VAR_SUSPICION==24,"duplicate errand"):return
		if not play(t,"sleep accept advance today herbs market accept begin street box collect umbrella inside view1"):return
		if not blocked(t,"buy") or not play(t,"back leave") or not blocked(t,"armor"):return
	print("Market: token, lock, both proofs, cancellation, save, day cost and re-entry OK")

func audit_tests() -> void:
	for start in [50,51,80,81]:
		var s:=ready("A",start)
		if not dawn_shift(s,"sign") or not play(s,"sleep accept"):return
		var event:String={50:"",51:"查房",80:"查房",81:"号脉"}[start]
		if not check(s.VAR_SUSPICION==start-5 and s.local.peak==start and s.local.audit==event,"exact tier %d"%start):return
		if event!="":
			var wrong:=safe_copy(s)
			if not play(wrong,"offer line2 finish"):return
			check(wrong.VAR_SUSPICION==start+3 and wrong.local.until==0,"wrong script +8 once")
			if start==80:
				if not play(wrong,"advance today sign accept repeat idle accept sleep accept"):return
				check(wrong.local.audit=="号脉","escalation deferred to next day")
			if not play(s,Replay.EXAM[event]):return
			check(s.local.until==0,"sign not spent")
		check(s.VAR_SUSPICION==start-5 and s.local.phase=="settled","exam signed properly")
	var s:=ready("A",93)
	for day in range(3,7):
		if not dawn_shift(s,"sign","stock") or not play(s,"sleep accept"):return
		if day==3:
			check(s.local.audit=="号脉","first level 2")
			if not play(s,"offer line1 slow stop clear slow slow gasp stop submit finish"):return
		elif day==6:
			check(s.local.audit=="加料药汤","heavy rotation after 3 days")
			if not play(s,Replay.EXAM["加料药汤"]):return
		else:check(s.local.audit.is_empty(),"3-day cooldown")
		if not play(s,"advance"):return
	check(s.local.heavy==2,"heavy call count")
	s=ready("A",51)
	if not dawn_shift(s,"sign") or not play(s,"sleep accept risk change fine finish log back advance today"):return
	check(s.local.ap==1 and s.local.until==5,"fine costs one AP / keeps unused sign")
	if not play(s,"herbs"):return
	blocked(s,"market")
	if not play(s,"back idle accept sleep accept advance"):return
	check(s.local.history[1].jobs==["罚抄","空过"] and s.VAR_SUSPICION==45 and s.local.last_stage==0,"fine misses roll and clears memory")
	if not dawn_shift(s,"stock","sun") or not play(s,"sleep accept"):return
	check(s.local.peak==52 and s.local.audit=="查房" and s.local.until==5,"new crossing after low day / sign effective through D+2")
	if not play(s,Replay.EXAM["查房"]):return
	s=ready("B",1)
	if not play(s,"today more more more more idle accept cover copy"):return
	check("怀疑至 4" in logic.view(s).text,"floor preview")
	if not play(s,"accept begin do1"):return
	check(s.VAR_SUSPICION==4,"floor settlement")
	if not play(s,"sleep accept advance today cover"):return
	blocked(s,"copy")
	if not play(s,"back sign accept begin do2 idle accept sleep accept advance"):return
	for d in [5,6]:
		if not dawn_shift(s,"duty") or not play(s,"sleep accept advance"):return
		check(s.local.until==(6 if d==5 else 0),"old sign expiration")
	s=ready("B",97)
	if not dawn_shift(s,"sign") or not play(s,"sleep accept"):return
	check(s.VAR_SUSPICION==92,"risk setup")
	if not play(s,"risk refuse"):return
	check(s.VAR_SUSPICION==100 and s.local.history.is_empty(),"92 + 8 cannot settle")
	blocked_dead(s)
	s=ready("A",98)
	if not play(s,Replay.day_start(3)+Replay.day_job("stock")):return
	check(s.VAR_SUSPICION==100 and not s.bag.has("蜕衣") and s.local.ap==2,"100 before material payout")
	blocked_dead(s)
	s=ready("B",96)
	if not play(s,Replay.day_start(3)+Replay.day_job("market")):return
	check(s.VAR_SUSPICION==100 and s.local.history.is_empty(),"roll call before sleep")
	blocked_dead(s)
	s=ready("B",20,30)
	if not dawn_shift(s,"sign") or not play(s,"sleep accept"):return
	blocked(s,"fine")
	if not play(s,Replay.EXAM["查房"]+" advance"):return
	check(s.local.day==30 and s.local.phase=="rain","D30 no day 31")
	print("Night exams: 50/51/80/81, peak, escalation, three days, 2 heavy types, expiry, floor, fine, 92+8, D30 OK")

func rescue_tests() -> void:
	var s:=ready("C",20,10)
	if not play(s,"today duty accept repeat brothers listen accept begin out listen_in heavy light light heavy wrong align light light heavy"):return
	check(s.local.heard and s.bag["半截弩臂"]==1,"D10 last listen")
	var late:=safe_copy(s)
	if not play(s,"rescue accept out crank handle star port star port right right push up left reset_cart left"):return
	if not check(s.local.cart=="C3" and s.local.pos=="A2","wrong push then reset"):return
	if not play(s,Replay.RESCUE[0]+" advance"):return
	if not dawn_shift(s,"duty","scrap") or not play(s,"rescue accept "+Replay.RESCUE_START+" right up right right down right alarm"):return
	var susp:int=s.VAR_SUSPICION
	check(s.local.bell and s.local.water==2 and s.local.pos=="D1" and s.local.cart=="C2" and susp==7,"first bell +3, water reset")
	if not play(s,"down right down drain up down"):return
	check(s.local.water==2,"water requires explicit waiting")
	if not play(s,"wait wait up brace remove down right alarm"):return
	check(s.VAR_SUSPICION==susp and s.local.pos=="D1","extra bells free")
	var retreat:=safe_copy(s)
	if not play(retreat,"retreat stay retreat retreat_now"):return
	check(retreat.local.prog.rescue==1 and retreat.bag["银丝"]==1 and retreat.VAR_SUSPICION==susp+2,"withdraw refunds only current step")
	if not play(retreat,"advance today duty accept repeat idle accept") or not play(retreat,Replay.night_job("rescue",2)):return
	check(retreat.facts["毒窖结局"]=="血室被缚" and retreat.local.prog.rescue==2 and not retreat.bag.has("银丝") and not retreat.rescued,"partial D12 transfer")
	if not play(retreat,"advance today duty accept repeat idle accept"):return
	blocked(retreat,"rescue")
	if not play(s,"down right down drain wait wait up brace tie left up left left down left lift advance"):return
	check(s.local.day==12 and not s.bag.has("银丝"),"D12 pending")
	if not dawn_shift(s,"duty","stock") or not play(s,"rescue accept "+Replay.RESCUE_START+" right up right right down right right unlock wrap more more more more left left stumble"):return
	if not check(s.local.pos=="F2" and not s.rescued,"carry mistake resets load"):return
	s=safe_copy(s)
	if not play(s,"again left left up left left down left lift"):return
	check(not s.rescued and s.local.phase=="carry","not saved until shelter")
	if not play(s,"shelter"):return
	check(s.rescued and not s.FLAG_ROUTE_ALLY and not s.local.learned and s.VAR_TRUST_GU==40 and s.facts["毒窖结局"]=="柴棚养伤" and not s.bag.has("蜕衣"),"last-night rescue is not alliance")
	if not play(s,"advance today cover"):return
	check(allowed(s,"learn"),"paid lesson still required")
	if not play(s,"back duty accept repeat idle accept devices"):return
	blocked(s,"needle")
	blocked(s,"trap")
	if not play(s,"back train"):return
	blocked(s,"gu")
	if not play(late,"sleep accept advance today brothers"):return
	blocked(late,"listen")
	var no_bell:=ready("B",95)
	if not dawn_shift(no_bell,"duty","listen") or not play(no_bell,Replay.night_job("rescue",1)) or not play(no_bell,"fine finish advance today herbs scrap accept begin do2 do1"):return
	check(no_bell.VAR_SUSPICION==100,"morning roll call death before bell")
	var fatal:=ready("B",89)
	if not dawn_shift(fatal,"duty","listen") or not play(fatal,Replay.night_job("rescue",1)) or not play(fatal,"fine finish advance today herbs scrap accept begin do2 do1"):return
	if not play(fatal,"rescue accept "+Replay.RESCUE_START+" right up right right down right alarm"):return
	check(fatal.VAR_SUSPICION==100 and fatal.local.prog.rescue==1 and not fatal.rescued,"real bell immediate death")
	blocked_dead(fatal)
	print("Rescue: D10 find / D12 rescue or transfer / cart / water / bell / refund / carrying / no free skill OK")

func craft_tests() -> void:
	var s:=ready("A",20,5)
	if not dawn_shift(s,"duty","shade"):return
	if not play(s,"poison melt gu back"):return
	check(not s.local.watched and s.bag["蚀月藤"]==4,"cancel preview not committed")
	if not play(s,"poison melt gu accept go verify verify"):return
	check(s.VAR_SUSPICION==25 and s.local.risk==0 and s.local.noise and s.bag["蚀月藤"]==1,"wrong verify charged once, Gu only offsets base")
	var retreat:=safe_copy(s)
	if not play(retreat,"retreat retreat_now"):return
	check(retreat.local.watched and retreat.VAR_SUSPICION==27 and retreat.bag["蚀月藤"]==4 and retreat.local.prog.melt==0,"refund ingredients but no Gu")
	if not play(s,"set_a set_b set_c verify pack advance"):return
	check(s.local.prog.melt==1 and not s.ITEM_POISON_MELT and s.VAR_SUSPICION==25,"unfinished not ready")
	if not dawn_shift(s,"duty") or not play(s,"poison melt"):return
	blocked(s,"gu")
	if not play(s,"accept go retreat retreat_now"):return
	check(s.local.prog.melt==1 and s.bag["蚀月藤"]==1,"subsequent step no refund of old supplies")
	s=ready("A",20,15)
	if not dawn_shift(s,"duty","meal") or not play(s,"poison"):return
	blocked(s,"swap")
	blocked(s,"melt")
	blocked(s,"yang")
	if not play(s,"back") or not play(s,Replay.night_job("trap",1)) or not play(s,"advance"):return
	if not dawn_shift(s,"duty","ash") or not play(s,"poison swap accept go up up"):return
	check(s.local.lit==0 and s.local.y==16,"two frames in patrol cone -> south screen")
	if not play(s,"time up up up up up up descend go right right wait"):return
	check(s.local.x==16 and s.local.pipe_t==3,"bad duct step resets to dry tile")
	if not play(s,"time right right right time right right right seat assist set_a set_a undo reset set_b set_a set_d set_c verify pack"):return
	check(not s.ITEM_POISON_SWAP,"must get home before receipt")
	if not play(s,"time left left left time left left left screen time down down down down down down"):return
	check(s.ITEM_POISON_SWAP and s.VAR_SUSPICION==51 and s.local.audit=="查房","variant A D16 without sign")
	blocked(s,"offer")
	if not play(s,"risk refuse finish"):return
	check(s.VAR_SUSPICION==59 and s.facts["05 J 掉包"],"variant A D16 S59")
	s=ready("A",0)
	for k in ["scrap","scrap","stock"]:
		if not dawn_shift(s,"duty",k):return
		if k=="stock":
			if not play(s,Replay.night_job("trap",1)):return
		elif not play(s,"sleep accept"):return
		if not play(s,"advance"):return
	for nth in [2,3]:
		if not dawn_shift(s,"duty") or not play(s,Replay.night_job("trap",nth)) or not play(s,"advance"):return
	if not dawn_shift(s,"duty") or not play(s,"devices"):return
	blocked(s,"trap")
	check(not s.ITEM_MECH_TRAP and s.local.prog.trap==3,"D17 gate")
	s=ready("A",0)
	for k in ["market","scrap","shade"]:
		if not dawn_shift(s,k,"duty"):return
		if k=="shade":
			if not play(s,Replay.night_job("needle",1)):return
		elif not play(s,"sleep accept"):return
		if not play(s,"advance"):return
	for nth in [2,3]:
		if not dawn_shift(s,"duty") or not play(s,Replay.night_job("needle",nth)) or not play(s,"advance"):return
	if not dawn_shift(s,"duty") or not play(s,"devices"):return
	blocked(s,"needle")
	check(not s.ITEM_MECH_NEEDLE and s.local.prog.needle==3,"needle not ready before D17")
	print("Workshop: escrow, cancel, first noise, patrol, duct, assembly, D16/D17 gates, A variant D16 S59 OK")

func training_tests() -> void:
	var s:=ready("B",20,27)
	if not dawn_shift(s,"sign") or not play(s,"train"):return
	check(s.local.use_ash and s.local.use_sign and s.local.prog.train==9 and not s.STATE_CHANGCHUN_LV4,"no D27 window -> auto ash and burn")
	var fail:=safe_copy(s)
	if not play(fail,"burn accept sit exhale inhale hold finish"):return
	check(fail.VAR_SUSPICION==94 and fail.local.prog.train==9 and not fail.STATE_CHANGCHUN_LV4 and not fail.bag.has("沉灯灰"),"failed shelter consumes gray, +6, no promotion")
	if not play(fail,Replay.EXAM["号脉"]):return
	if not play(s,"ash ash burn burn accept sit hold redo exhale inhale hold finish reply"):return
	check(s.VAR_SUSPICION==88 and s.STATE_CHANGCHUN_LV4 and s.local.until==0,"burnt sign permits Lv4")
	blocked(s,"offer")
	if not play(s,"risk refuse finish advance"):return
	check(s.VAR_SUSPICION==96,"variant B D27 S96")
	if not dawn_shift(s,"duty"):return
	blocked(s,"train")
	s=ready("B",99)
	if not dawn_shift(s,"sign") or not play(s,"train"):return
	check("提前夺舍" in logic.view(s).goal,"fatal before starting")
	if not play(s,"accept sit inhale exhale hold finish"):return
	check(s.VAR_SUSPICION==100 and s.local.prog.train==0,"base lethal first")
	s=ready("B",91)
	if not dawn_shift(s,"sign","ash") or not play(s,"train accept sit exhale inhale exhale finish"):return
	check(s.VAR_SUSPICION==100 and s.local.prog.train==0,"failed shelter lethal")
	s=ready("A",20,30)
	if not dawn_shift(s,"duty") or not play(s,Replay.night_job("train",8)) or not play(s,"advance door report"):return
	check("淬毒子母针 3/4" in logic.view(s).text and not s.ITEM_MECH_NEEDLE and not s.STATE_CHANGCHUN_LV4,"D30 unfinished products absent")
	print("Cultivation: failed cover, +6, spent sign, fatal pulse, no early level, B variant D27 S96 OK")

func journal_tests() -> void:
	var s:=ready("B",20,24)
	var start:String=JSON.stringify([s.bag,s.local.ap,s.local.history,s.VAR_SUSPICION])
	if not play(s,"book recipe prev forward forward forward forward forward forward forward book notes prev forward book evidence prev forward book forecast date30 forward prev date5"):return
	if not check("背人" in logic.view(s).text and s.local.book_pos==2,"rescue log clickable"):return
	if not play(s,"date27 date24 book close today"):return
	check(JSON.stringify([s.bag,s.local.ap,s.local.history,s.VAR_SUSPICION])==start,"no AP for reading book")
	if not play(s,"herbs market back herbs shade accept cancel duty accept begin do1 cancel"):return
	check(s.local.ap==2 and s.local.used.is_empty() and s.VAR_SUSPICION==74,"daytime cancel")
	blocked(s,"brothers")
	if not play(s,"cover copy accept begin do1 cover"):return
	blocked(s,"copy")
	if not play(s,"back duty accept begin do2 book recipe prev book close"):return
	check(s.local.ap==0,"book cannot reset AP")
	s=ready("C",20,23,0)
	if not dawn_shift(s,"duty","meal") or not play(s,"sleep accept advance today"):return
	check(s.VAR_KARMA_TAN==1,"D23 late meal")
	blocked(s,"brothers")
	print("Notebook: dates / disabled actions / reading and cancel AP / late meal OK")

func overview_tests() -> void:
	for branch in ["A","B"]:
		var s:=ready(branch)
		var dates:=[7,16,8,18,17,12] if branch=="A" else [7,16,8,18,17,12,5]
		if not play(s,"book overview"):return
		for i in dates.size():
			if not hit(s,"project"+str(i)):return
			var v:Dictionary=logic.view(s)
			check(("最快 D%d，"%dates[i]) in v.text,"D3 "+str(i)+" finish day "+v.text)
		if not play(s,"prev forward recipe overview close"):return
		check(s.local.phase=="dawn" and s.local.ap==2,"overview returns to dawn")
	var b:=ready("C",20,10)
	if not play(b,"book overview project6"):return
	check("最快 D12" in logic.view(b).text,"D10 rescuable")
	if not play(b,"close today duty accept repeat idle accept book overview project6"):return
	check("来不及" in logic.view(b).text,"no daylight to listen on D10")
	var a:=ready("A",20,30)
	if not play(a,"today overview project4"):return
	check("最快 D30" in logic.view(a).text,"last night usable")
	if not play(a,"project5"):return
	check("来不及" in logic.view(a).text,"D30 does not offer 3 training nights")
	if not play(a,"project0"):return
	check("已完成" in logic.view(a).text,"completed row")
	print("Overview: materials, two-AP errands, deadlines, late rescue, D30 estimate OK")
