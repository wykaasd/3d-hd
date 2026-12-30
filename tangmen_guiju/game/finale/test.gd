extends SceneTree
## 独立测试。只建立入口档，按 view 上的真实命令向 module 提交。无磁盘写入。
const Chapter = preload("res://finale/module.gd")
const T = preload("res://finale/kit.gd")
const R = preload("res://finale/replay.gd")
const KEYS := ["ITEM_POISON_MELT","ITEM_POISON_SWAP","ITEM_POISON_YANG","ITEM_MECH_TRAP","ITEM_MECH_NEEDLE","STATE_CHANGCHUN_LV4","ITEM_CULT_TALISMAN"]
const NAMES := ["化筋散","掉包毒囊","纯阳烈火散","密室暗改机括","淬毒子母针","长春功四层","残缺火球符"]
var game = Chapter.new()
var errors := 0
var presses := 0
var runs := 0
var tested := 0
var seen := {}
var boards := {}

func _expect(ok: bool, detail: String) -> bool:
	tested+=1
	if not ok:
		errors+=1
		if errors<=20: printerr("FAIL   "+detail)
	return ok

func _fresh(route: String="transfer", k: int=0, mask: int=64) -> Dictionary:
	var s := {"index":2,"local":{},"bag":{"十两汇票存根":1,"《长春功》残卷":1},"facts":{},"rescued":route=="rescue",
		"cage_saved":false,"ending":"","next":false,"failed":"","note":"","turn":0,"VAR_SUSPICION":77 if route=="ally" else (69 if route=="rescue" else 0),
		"VAR_KARMA_TAN":k,"VAR_TRUST_GU":50 if route=="ally" else (40 if route=="rescue" else 30),"FLAG_ROUTE_ALLY":route=="ally"}
	for i in KEYS.size():
		s[KEYS[i]]=bool(mask & (1<<i))
		if s[KEYS[i]] and i!=5: s.bag[NAMES[i]]=1
	game.apply(s,"_start")
	return s

func _act(s: Dictionary, id: String) -> bool:
	if not _expect(s.failed=="" and s.ending=="","已结束，不能提交 %s %s"%[id,s.failed]): return false
	var v: Dictionary = game.view(s)
	if not T.allowed(v,id):
		var labels: Array = v.actions.filter(func(x):return not x.get("hidden",false)).map(func(x):return x.id)
		return _expect(false,"%s / %s / %s 不可用 %s"%[v.title,v.status,id,str(labels)])
	game.apply(s,id)
	presses+=1
	seen[id]=true
	return true

func _many(s: Dictionary, ids: String) -> bool:
	for id in ids.split(" ",false):
		if not _act(s,id): return false
	return true

func _to(s: Dictionary, goal: String, save_cage: bool=true) -> bool:
	for i in 325:
		if not s.failed.is_empty() or not s.ending.is_empty(): break
		if s.local.mode==goal: return true
		var v: Dictionary = game.view(s)
		var id := R.choose(s,v,save_cage)
		if not _act(s,id): return false
	return _expect(false,"未抵达 "+goal+" "+s.failed+" "+s.ending)

func _inspect(s: Dictionary, v: Dictionary, pos: int) -> bool:
	var ids := {}
	var visible := false
	for key in ["map","act","at","title","text","actions","speaker"]:
		if not _expect(v.has(key),"缺字段 "+key): return false
	if not _expect(v.act in ["第四幕","第五幕"] and v.map in [1,2,4,5,6],"幕号或图号非法"): return false
	for a in v.actions:
		if not _expect(not ids.has(a.id) and a.label!="" and a.id!="","动作重复或无名 "+a.id): return false
		ids[a.id]=true
		if not a.get("disabled",false) and not a.get("hidden",false): visible=true
	if not _expect(visible,"本页没有可见行动 "+v.title): return false
	if v.has("board"):
		var b: Dictionary=v.board
		var size_key := "%dx%d"%[b.rows[0].length(),b.rows.size()]
		boards[size_key]=true
		if not _expect(b.rows[0].length()<=32 and b.rows.size()<=22,"棋盘过大 "+size_key): return false
		for row in b.rows:
			if not _expect(row.length()==b.rows[0].length(),"棋盘行宽不等 "+size_key): return false
		var clicks := {}
		for c in b.cells:
			if not _expect(c.x>=1 and c.x<=b.rows[0].length() and c.y>=1 and c.y<=b.rows.size(),"格子越界 "+size_key): return false
			if c.has("id"):
				if not _expect(T.allowed(v,c.id),"棋盘动作未接通 "+c.id): return false
				clicks[c.id]=true
		for a in v.actions:
			if a.get("hidden",false) and not _expect(clicks.has(a.id),"隐藏操作没有格子 "+a.id): return false
		for k in v.get("keys",{}):
			if not _expect(T.allowed(v,v["keys"][k]),"方向键失效 "+k): return false
	for count in s.bag.values():
		if not _expect(typeof(count)==TYPE_INT and count>0,"背包数值非法"): return false
	var raw := JSON.stringify(s)
	if not _expect(not raw.is_empty(),"存档失败，第 %d 步"%pos): return false
	return true

func _play(route: String, k: int, mask: int, save_cage: bool=true, method: String="auto", verbose: bool=true) -> Dictionary:
	var s := _fresh(route,k,mask)
	var before := s.duplicate(true)
	var ids := R.actions(s,save_cage,method)
	if not _expect(s==before and not ids.is_empty(),"空回放或污染入口 %s K%d mask%d save%s"%[route,k,mask,str(save_cage)]): return {}
	var locations := []
	var cps := []
	var chapter := false
	var time := 0
	var pos := 0
	for id in ids:
		pos+=1
		var copy := s.duplicate(true)
		var v: Dictionary = game.view(s)
		if not _expect(copy==s,"view 修改了状态 "+id): return {}
		if not _inspect(s,v,pos): return {}
		if not v.remote: locations.append(str(v.map)+v.at)
		if v.has("checkpoint"): cps.append(v.checkpoint)
		if v.act=="第五幕": chapter=true
		if s.local.mode=="tea":
			if not _expect(v.speaker=="" and v.cast==[],"片尾不显示姓名或列传"): return {}
			time+=v.auto_ms
		if not _act(s,id): return {}
		if not _expect(s.failed=="","回放中止 "+s.failed): return {}
		if not _expect((s.ending!="")== (pos==ids.size()),"结算时点不符 "+id): return {}
	var active := route!="transfer"
	var alive := active or save_cage
	var f: Dictionary=s.facts
	_expect(cps.size()==6 and chapter and time==11000,"检查点数量或茶棚时长不符 "+str(cps))
	_expect(s.ending==("仙凡殊途" if alive else "孤身苟道") and s.next,"结局不符")
	_expect(s.FLAG_ROUTE_ALLY==before.FLAG_ROUTE_ALLY and s.rescued==before.rescued and s.cage_saved==(not active and alive),"救人与参战串线")
	_expect(f.has("同门合击")==active and f.get("谭祥贵挡镖",false)==(k>=2),"因果或合击不符")
	_expect(f.has("背出顾嘉诚")==s.cage_saved and f.has("验明西笼身份")== (not alive),"西笼复查不符")
	_expect(f.has("顾嘉诚死于西笼")== (not alive),"水锁结果不符")
	_expect(f["物证归属"]==("顾嘉诚" if alive else "报事匣") and f["回火槽已燃"],"焚谷或证物遗失")
	_expect(f["三处已空"] and f["防火石板落下"] and f["罐纸入槽"]==6,"疏散缺项")
	_expect(s.bag.get("延寿灵药",0)==(0 if alive else 1) and not s.bag.has("试药簿原件") and not s.bag.has("黑蚕丝手套"),"送药或物证核销异常")
	_expect(s.bag.get("十两汇票存根",0)==1 and s.bag.get("青羊渡签收回单",0)==1,"出现重复收银")
	for item in ["完整《长春功》","暖阳宝玉","低阶储物袋","升仙令线索","谭祥贵弟子牌"]:
		_expect(s.bag.get(item,0)==1,"少物或重复 "+item)
	_expect(s.ITEM_CULT_TALISMAN==(before.ITEM_CULT_TALISMAN and f["诛魂手段"]!="残缺火球符"),"符纸扣除异常")
	_expect(s.STATE_CHANGCHUN_LV4==before.STATE_CHANGCHUN_LV4,"修为被抹除")
	_expect(s.ITEM_POISON_YANG==(before.ITEM_POISON_YANG and f["诛魂手段"]!="纯阳烈火散"),"纯阳消耗异常")
	_expect(f.has("七绝烟反吸")==before.ITEM_POISON_SWAP and not s.ITEM_POISON_SWAP,"掉包核销异常")
	_expect(locations==(["6A","6B","6F","6J","6F","6E"]+([] if active else ["6C"])+["6B","6A","5N","5K","5M","5H","5A","2D","2J","2B","4A"]),"返程地标不符 "+str(locations))
	runs+=1
	if verbose:
		print("PASS ",route," K",k," mask=",mask,"　",str(ids.size())," 步　下池 ",f["下池轮数"],"T　上坛 ",f["上坛轮数"],"T　止血 ",f["止血后气血"]," → 收刀 ",f["收刀气血"],"　心神 ",f["返身心神"],"　",f["诛魂手段"],"　",s.ending)
		if "--ids" in OS.get_cmdline_user_args(): print(" ".join(ids))
	return s

func _initialize() -> void:
	var a := _play("ally",3,95)
	var b := _play("rescue",3,115)
	var c := _play("transfer",0,64,true)
	var d := _play("transfer",0,64,false)
	if errors==0:
		_expect(a.facts["下池轮数"]==1 and a.facts["上坛轮数"]==1 and a.facts["收刀气血"]==100,"甲连锁失败")
		_expect(b.facts["左手弩"]=="合击" and b.facts["诛魂手段"]=="长春功第四层","毒窖背出线")
		_expect(c.facts["收刀气血"]==27 and d.facts["收刀气血"]==54,"独战底档血量")
		_expect(c.facts["返身心神"]==28 and d.facts["返身心神"]==28,"最低战备心神")
	_grid()
	_pool_cases()
	_duel_cases()
	_mind_cases()
	_fifth_cases()
	if "--host" in OS.get_cmdline_user_args(): _host()
	if "--campaign" in OS.get_cmdline_user_args(): _campaign()
	if "--matrix" in OS.get_cmdline_user_args(): _matrix()
	print("FINALE runs=",runs," actions=",presses," checks=",tested," failures=",errors," boards=",boards.keys())
	quit(1 if errors>0 else 0)

func _matrix() -> void:
	# 64 种携带残符的输入 × 4 种顾分支 × 4 档因果。
	# 含不能在 30 日历正常制作的组合，用作接口压力测试，不列入实档速通。
	var n := 0
	for label in ["ally","rescue","saved","lost"]:
		for karma in range(4):
			for mask in range(64,128):
				var route: String = label if label in ["ally","rescue"] else "transfer"
				var s := _fresh(route,karma,mask)
				var win := false
				for i in 165:
					if s.failed!="": break
					if s.local.mode=="stone":
						win=true
						break
					var v: Dictionary=game.view(s)
					var id := R.choose(s,v,label!="lost")
					if not T.allowed(v,id):
						printerr("Bad input ",id," ",s.local.mode," ",s.local.get("b",{}))
						break
					game.apply(s,id)
					presses+=1
				var who := "%s K%d mask%d"%[label,karma,mask]
				if not _expect(win,"矩阵失败 "+who+" "+s.failed):
					if errors>12: return
					continue
				_expect(s.cage_saved==(label=="saved") and T.living(s)==(label!="lost"),"救援 "+who)
				_expect(s.facts["谭祥贵挡镖"]==(karma>=2),"因果 "+who)
				_expect(s.facts.has("同门合击")==(label in ["ally","rescue"]),"助战 "+who)
				_expect(s.facts.has("西簧回弹")==bool(mask&8) and s.facts.has("七绝烟反吸")==bool(mask&2),"机构 "+who)
				_expect(s.facts.has("化筋封毒")==bool(mask&1) and s.facts.has("子母针中穴")==bool(mask&16),"药针 "+who)
				_expect(s.facts["诛魂手段"]==("长春功第四层" if mask&32 else ("纯阳烈火散" if mask&4 else "残缺火球符")),"灭魂 "+who)
				n+=1
		print("matrix ",label,"　",n," / 1024")

func _to_panel(s: Dictionary, mode: String, panel: String, save_cage: bool=true) -> bool:
	for i in 190:
		if s.failed!="" or s.ending!="": break
		if s.local.mode==mode and s.local.b.panel==panel: return true
		if not _act(s,R.choose(s,game.view(s),save_cage)): return false
	return _expect(false,"缺少面板 "+mode+" / "+panel+" "+s.failed)

func _invalid(s: Dictionary, id: String) -> void:
	var old := s.duplicate(true)
	game.apply(s,id)
	_expect(s==old,"非法命令产生副作用 "+id)

func _grid() -> void:
	var counts := [0,0,0,0,0]
	var edges := []
	for y in range(1,23):
		for x in range(1,33):
			var p := T.cell(x,y)
			var ground := T.tile(p)
			if ground>0: counts[ground]+=1
			for d in [1,32]:
				var q: int = p+d
				var weight := T.step_cost(p,q,2)
				if weight==2: edges.append([p,q])
				if q!=T.A and p!=T.A: _expect(weight==T.step_cost(q,p,2),"坡路不对称 "+T.xy(p))
	_expect(counts==[0,143,73,50,116],"地面总格数不符 "+str(counts))
	_expect(edges==[[T.H+2,T.H+3],[T.I-3,T.I-2],[T.F,T.F+32],[T.G,T.G+32]],"四处桥阶 "+str(edges))
	_expect(not T.reachable(T.J,2,[],10).has(T.K) and not T.reachable(T.K,3,[],10).has(T.J),"J 与 K 不能步行相达")
	_expect(not T.reachable(T.F,2,[],1).has(T.F+32) and T.reachable(T.F,2,[],2).has(T.F+32),"西阶计费错误")
	_expect(T.reachable(T.H+2,2,[],2).has(T.H+3) and not T.reachable(T.H+2,2,[],1).has(T.H+3),"西桥计费错误")
	_expect(not T.sight(T.cell(12,15),T.cell(12,17)) and T.sight(T.cell(11,16),T.cell(12,15)),"穿柱、擦角判定")
	_expect(not T.sight(T.cell(10,4),T.cell(12,4),true),"识海残碑挡线失效")
	_expect(T.chase(T.E,T.WEST,[])==[T.E-1,T.E-2,T.E-3],"谭水平追击错误")

func _pool_cases() -> void:
	var s := _fresh("transfer",0,75)
	s.VAR_SUSPICION=100
	game.apply(s,"enter")
	_expect(s.failed=="提前夺舍" and s.local.mode=="rain","满百提前截断")
	s=_fresh("transfer",0,75)
	_to(s,"pool")
	var cp := s.duplicate(true)
	_invalid(s,"move_13_13")
	_invalid(s,"move_16_14")
	_invalid(s,"move_16_21")
	_invalid(s,"finish")
	_invalid(s,"_start")
	_many(s,"rules back spring melt")
	_expect(s.local.b.panel=="risk" and s.ITEM_POISON_MELT and s.local.cage=="bound","提前转坛应确认")
	_act(s,"back")
	_expect(s.local.b.turn==1 and s.local.b.teeth==1 and not s.ITEM_MECH_TRAP and s.ITEM_POISON_MELT,"取消应保留已经部署的短簧和未用的药")
	_many(s,"melt accept")
	_expect(s.facts["顾嘉诚死于西笼"] and s.ITEM_POISON_SWAP and s.local.mode=="talk","提前封笼")
	_to(s,"duel")
	_expect(not s.ITEM_POISON_SWAP and s.local.b.stop==3 and not s.local.b.smoke,"烟、簧叠加而不救人")
	s=cp.duplicate(true)
	_many(s,"move_12_18 guard move_8_18 guard move_7_17 guard back cage free")
	_expect(s.local.b.turn==3 and not s.cage_saved and not s.local.b.pin,"先割索不应推进")
	_many(s,"pin back cage pin free")
	_expect(s.cage_saved and not s.rescued and not s.FLAG_ROUTE_ALLY and s.local.b.turn==4,"第三轮最后行动救人")
	_to(s,"duel")
	_expect(s.local.b.gu_hp==0 and not s.local.b.left_shot and not T.allowed(game.view(s),"swap"),"西笼不能助战")
	_to(s,"mind")
	_expect(not s.local.b.ward,"西笼不能守身")
	s=_fresh("ally",0,64)
	_to(s,"pool")
	cp=s.duplicate(true)
	_many(s,"move_14_17 guard")
	_expect(s.local.b.hp==87 and T.dist(s.local.b.p,s.local.b.tan)==2 and not s.local.b.chains.has(T.cell(14,17)) and s.local.b.chains.has(T.cell(14,16)),"落链与抱架 "+str(s.local.b))
	_invalid(s,"move_14_16")
	_act(s,"cut14")
	_expect(s.local.b.chains.is_empty(),"双侧链应在偶轮末退去")
	s=cp.duplicate(true)
	_many(s,"move_19_18 east move_19_15 unhook unhook")
	_expect(s.facts["止血后气血"]==82,"东压板可替代西压板")
	s=cp.duplicate(true)
	_many(s,"move_16_15 pry pry pry pry")
	_expect(s.facts["止血后气血"]==55 and s.facts["下池轮数"]==4,"硬撬过关保底")
	s=cp.duplicate(true)
	for i in 10:
		if s.failed!="": break
		_act(s,"guard")
	_expect(s.failed.begins_with("下池倒地") and cp.local.b.hp==100,"第一阶段败局")
	s=_fresh("ally",1,72)
	_to(s,"pool")
	_many(s,"spring move_16_15 guard unhook")
	_expect(s.facts["挡镖因果"]==1 and not s.facts["谭祥贵挡镖"] and s.facts["止血后气血"]==100,"仅反齿与 K1 偏镖")
	s=_fresh("ally",2,72)
	_to(s,"pool")
	_many(s,"move_13_18 west move_13_15 unhook unhook")
	_to(s,"spring_choice")
	cp=s.duplicate(true)
	_act(s,"leave")
	_expect(s.facts["熄掉西簧"] and not s.ITEM_MECH_TRAP and s.local.b.boss==100,"西簧放弃")
	s=cp
	_act(s,"release")
	_expect(s.facts["西簧回弹"] and not s.ITEM_MECH_TRAP and s.local.b.boss==70 and s.local.b.stop==1,"补踩反齿")

func _duel_cases() -> void:
	var s := _fresh("transfer",0,64)
	_to(s,"duel")
	var cp := s.duplicate(true)
	_expect(s.local.b.hp==35 and s.local.b.smoke,"未掉包开场扣 20")
	_many(s,"brace move_15_10 hold shoot")
	_expect(s.local.b.panel=="risk" and s.local.b.hp==17,"毒衣致死确认")
	_many(s,"back shoot accept")
	_expect(s.failed.begins_with("白石榻前倒地") and cp.local.b.hp==35,"护体先反伤")
	s=_fresh("rescue",3,82)
	_to(s,"duel")
	_many(s,"brace brace")
	_invalid(s,"guard_13")
	_invalid(s,"needle")
	_expect(s.local.darts and s.local.b.left_shot and s.ITEM_MECH_NEEDLE,"受控轮不能提前吃掉卡簧、子母针或左弩")
	_act(s,"brace")
	_expect(s.facts.get("谭卡追魂镖",false) and not s.local.darts,"首次真出手由谭拦截")
	_many(s,"guard_13 unreserve guard_13 needle")
	_expect(s.local.b.left_shot and not s.ITEM_MECH_NEEDLE and s.local.b.broken,"子母针先截，保留伤员左弩")
	_many(s,"guard_13 brace")
	_expect(not s.local.b.left_shot and s.facts["左手弩"]=="截镖","左弩只用一次")
	_invalid(s,"guard_13")
	_to_panel(s,"duel","combo")
	_many(s,"trace back right_cut")
	_expect(s.facts["同门合击"]=="右" and s.facts["左手弩"]=="截镖","旧弩线仍能合击")
	s=_fresh("ally",0,64)
	_to(s,"duel")
	cp=s.duplicate(true)
	_many(s,"swap move_16_10 undo swap move_15_10 hold guard_13")
	_expect(s.local.b.shield_break==2 and s.local.b.return_cd==2,"回头雁未进入冷却")
	_act(s,"swap")
	_invalid(s,"guard_15")
	_act(s,"spike")
	_expect(s.local.b.broken and not s.local.b.spike and s.local.b.boss==90,"反钉先破后伤")
	s=cp.duplicate(true)
	_many(s,"move_10_11 hold move_15_10 hold move_8_11 lamp")
	_expect(s.local.b.panel=="risk" and s.local.b.lantern,"友伤须确认")
	_many(s,"back lamp accept")
	_expect(s.facts["西灯坠地"] and s.local.b.boss==70 and s.local.b.gu_hp==70,"吊灯友伤应含 30")
	s=cp.duplicate(true)
	_many(s,"move_12_12 hold move_18_12 hold move_13_12 hold move_22_12 hold move_11_12 brace move_24_11 hold move_12_12 brace move_27_11 wind")
	_expect(not s.local.b.smoke and s.facts["东轮排烟"],"东回风轮")
	s=cp.duplicate(true)
	# 顾先于三师弟行动。每次反震 18，首两轮额外薄雾 8。用两次屏息等到下一次起护。
	for i in 12:
		if s.local.mode!="duel" or s.local.b.gu_hp==0 or s.failed!="": break
		var b: Dictionary=s.local.b
		var turn: int=b.turn
		if b.tab=="p": _act(s,"swap")
		if turn%2==1:
			_act(s,"shoot")
			if b.panel=="risk": _act(s,"accept")
		else: _act(s,"hold")
		if b.gu_hp<=0:
			_expect(b.turn==turn and b.tab=="p" and "p" not in b.done,"顾先行退场不应吞掉三师弟当轮操作")
			break
		var move := "move_12_12" if T.col(b.p)==13 else "move_13_12"
		if turn%3==0: move="move_11_12"
		_many(s,move+" hold")
	_expect(s.facts.get("顾退到窗下",false) and T.living(s),"健康顾退场仍存活")

func _mind_cases() -> void:
	var s := _fresh("transfer",0,64)
	_to(s,"mind",false)
	var cp := s.duplicate(true)
	_invalid(s,"seal")
	_invalid(s,"move_16_2")
	_many(s,"swing proof back move_14_4 root proof back rethink undo")
	_expect(s.local.b.p==T.K and s.local.b.heart==100 and s.local.b.steps==4 and not s.local.b.l and s.ITEM_CULT_TALISMAN,"查证、收手或试刀不能扣物")
	var twice := "move_14_4 root expose pulse move_18_4 bowl expose pulse move_16_3 imprint feign pulse"
	_many(s,twice)
	_expect(s.local.b.panel=="miss" and "它还怕你" in s.local.b.missing,"两个正确反驳仍须诱敌")
	_act(s,"redo")
	_expect(s.local.b.redo and s.local.b.heart==100 and not s.local.b.l and s.ITEM_CULT_TALISMAN,"一次免费重试")
	_many(s,twice)
	_expect(s.failed.begins_with("夺舍") and s.ITEM_CULT_TALISMAN,"二次失误夺舍")
	s=cp.duplicate(true)
	_many(s,"move_14_4 root yield pulse move_18_4 bowl yield pulse move_16_3 imprint feign")
	_expect(s.failed.begins_with("夺舍") and s.local.b.heart==0,"归零先于破绽")
	s=cp.duplicate(true)
	_many(s,"move_18_4 bowl coax pulse move_14_4 root coax pulse move_16_3 center surrender back surrender accept")
	_expect("真的姓名" in s.failed,"真让姓名二次确认")
	s=cp.duplicate(true)
	_many(s,"move_18_4 bowl coax pulse move_14_4 root coax pulse move_16_3 center feign pulse")
	_to_panel(s,"mind","core")
	_act(s,"seal")
	_expect(s.ITEM_CULT_TALISMAN,"只选符不应扣物")
	_many(s,"back seal finish")
	_expect(s.facts["返身心神"]==33 and not s.ITEM_CULT_TALISMAN,"东先西后同样能赢")
	s=_fresh("ally",2,100)
	_to(s,"mind")
	_many(s,"double yield pulse center coax pulse move_16_3 imprint feign pulse")
	_to_panel(s,"mind","core")
	_many(s,"yang back seal back flow finish")
	_expect(s.STATE_CHANGCHUN_LV4 and s.ITEM_POISON_YANG and s.ITEM_CULT_TALISMAN and s.facts["诛魂手段"]=="长春功第四层","四层锁印且只结一击")
	s=_fresh("transfer",1,0)
	_to_panel(s,"mind","core",false)
	cp=s.duplicate(true)
	_many(s,"borrow bind2 bind0 bind1 bind2")
	_expect(s.facts["诛魂手段"]=="借火" and s.facts["返身心神"]==8,"缺符旧档借火成功")
	s=cp
	_many(s,"borrow bind2 bind2")
	_expect("魂契反噬" in s.failed,"借火错两次")
	s=_fresh("transfer",1,0)
	_to(s,"mind",false)
	_many(s,"move_14_4 root coax pulse move_18_4 bowl coax pulse move_16_3 imprint feign pulse")
	_to_panel(s,"mind","core",false)
	_act(s,"borrow")
	_expect("借火须留" in s.failed,"心神不足借火失败")

func _fifth_cases() -> void:
	var s := _fresh()
	_to(s,"stone")
	_many(s,"go_stone right left join flip join")
	_to(s,"gem")
	_act(s,"jade")
	_to(s,"bag_open")
	_many(s,"shake palm breath0 breath2 breath0 breath1 breath2 thread stow")
	_expect(not s.bag.has("黑蚕丝手套") and s.local.loot==3,"手套须试放后取回才算搜检完")
	_many(s,"fetch match turn match turn match")
	_expect(s.local.loot==5 and s.bag.get("升仙令线索",0)==1 and not s.bag.has("升仙令"),"山印只得线索")
	_to(s,"verify")
	_invalid(s,"check0")
	_many(s,"save0 save1 save2")
	_expect(s.local.carry and s.facts.get("背出顾嘉诚",false),"亲自验脉、背出")
	_to(s,"receipt")
	_many(s,"read receipt")
	_to(s,"paper")
	_many(s,"ledger paper rope1 rope2")
	_expect(s.local.signal_i==0 and not s.facts.has("三处已空"),"拉错不能跳过疏散")
	_many(s,"rope0 rope1 rope2 go_bag tick2 tick0")
	_invalid(s,"close")
	_invalid(s,"tick0")
	_many(s,"tick1 close show")
	_to(s,"question")
	_act(s,"doubt")
	_expect("铁脚箍" in s.local.talk.lines[1][1] and "窗户" not in s.local.talk.lines[1][1],"西笼证词应无破窗")
	_to(s,"path")
	_many(s,"walk_right walk_right walk_right walk_down walk_right")
	_to(s,"path")
	_invalid(s,"walk_right")
	_many(s,"walk_up give")
	_to(s,"path")
	_invalid(s,"give")
	_many(s,"walk_down walk_right walk_right")
	_to(s,"path")
	_invalid(s,"walk_right")
	_many(s,"walk_up knock")
	_to(s,"path")
	_many(s,"walk_down walk_left walk_left walk_left")
	_expect(s.local.walk.followed,"亭西追赶分支")
	_to(s,"path")
	_many(s,"walk_left walk_left walk_left")
	_invalid(s,"walk_left")
	_expect(s.local.walk.x==2 and s.local.walk.gu_x==1,"亭西不与顾或药车重叠")
	_to(s,"roll")
	_many(s,"skip_credits tea0 skip_tea stay")
	_expect(s.local.coda==1 and s.ending=="","取消跳过应回茶棚原帧")
	_many(s,"skip_tea skip_end")
	_expect(not s.facts["茶棚相逢"] and s.ending=="仙凡殊途","二次确认跳过")
	_invalid(s,"give")
	_invalid(s,"_start")
	s=_fresh("transfer",1,64)
	_to(s,"proof_box",false)
	_many(s,"check_sign drop")
	_to(s,"path",false)
	_many(s,"walk_right walk_right walk_right walk_right")
	_to(s,"path",false)
	_many(s,"walk_right walk_right walk_right walk_right walk_right walk_right walk_right")
	_expect(s.local.walk.took_leave and not s.local.walk.stone and s.bag["延寿灵药"]==1,"独自略过干石")
	_invalid(s,"knock")
	_many(s,"east_exit credits")
	_expect("西笼" in game.view(s).text,"行记须按实际救人结果分线")
	_invalid(s,"prev_leaf")
	_many(s,"next_leaf prev_leaf next_leaf")
	_expect("报事匣" in game.view(s).text and "还在我身上" in game.view(s).text,"旧档行记不虚构喝法和外堡经历")
	_invalid(s,"next_leaf")
	_many(s,"skip_credits tea0 tea1 tea2 tea3")
	_expect(s.ending=="孤身苟道" and s.facts["茶棚相逢"] and s.bag["延寿灵药"]==1 and s.bag["顾嘉诚弟子牌"]==1,"独行保留两牌与药")

func _host_death(run, mode: String) -> void:
	var start: Dictionary=run.s.duplicate(true)
	var reset: Dictionary=run.retry.duplicate(true)
	if mode=="mind":
		for id in "center expose pulse center expose pulse center surrender accept".split(" "):
			_expect(run.commit(id),"主控败局指令 "+id)
	else:
		for i in 68:
			if not run.fail_msg.is_empty(): break
			var id := "guard" if mode=="pool" else "brace"
			if T.allowed(run.v,"accept"): id="accept"
			if not _expect(run.commit(id),"主控败局指令 "+id): break
	_expect(run.fail_msg!="","主控未处理败局 "+mode)
	run.retry_from(reset)
	_expect(run.fail_msg=="" and run.s.failed=="" and run.s==start,"主控回档不一致 "+mode)

func _host() -> void:
	# 直接通过主控、场景寻路、棋盘控件联测。testing=true 明确禁止写入任何游戏存档。
	var Run = load("res://core/run.gd")
	var Field = load("res://world/field.gd")
	var Board = load("res://ui/board.gd")
	if not _expect(Run!=null and Field!=null and Board!=null,"主控或关卡组尚未接入"): return
	var travelled := 0
	var checked := 0
	for row in [["ally",3,95,true],["rescue",3,115,true],["transfer",0,64,true],["transfer",0,64,false]]:
		var run=Run.new()
		run.testing=true
		run.s=_fresh(row[0],row[1],row[2])
		run.update_view()
		run.checkpoint(true)
		var field=Field.new()
		var board=Board.new()
		board.size=Vector2(990,630)
		var ids:=R.actions(run.s,row[3])
		var retries: Array = []
		for id in ids:
			var v: Dictionary = run.v
			if not _expect(T.allowed(v,id),"主控指令失配 "+id): break
			if field.map_number!=v.map: field.enter_map(v.map,v.get("spawn","A"))
			_expect(field.terrain.anchors.has(v.at),"主控地标无效 %d%s"%[v.map,v.at])
			field.set_stage(v.at,v.get("cast",[]),v.fx,v.cue)
			if v.has("board"):
				board.present(v.board,v.actions)
				for a in v.actions:
					if a.get("hidden",false): _expect(a.id in board.get("_links").values().map(func(x):return x.id),"主控棋盘无对应点击点 "+a.id)
			if not v.remote:
				travelled+=1
				if not field.near(v.at): field.goto_point(v.at)
				for j in 360:
					if field.near(v.at) and field.destination=="": break
					field.drive(Vector2.ZERO,0.1,true)
				if not _expect(field.near(v.at),"实走失败 %d %s %s"%[v.map,v.at,str(field.position_data())]): break
				var pos: Array=field.position_data()
				field.restore_position(pos)
				_expect(field.near(v.at),"坐标回读偏移 %d%s"%[v.map,v.at])
			var mode: String = run.s.local.mode
			if (mode in ["pool","stairs","mind"]) and mode not in retries:
				retries.append(mode)
				if mode=="stairs":
					var cp: Dictionary = run.retry.duplicate(true)
					var before: Dictionary = run.s.duplicate(true)
					_expect(run.commit("climb"),"开始上坛测败局")
					for j in 25:
						if run.s.local.mode=="duel": break
						if not _expect(run.commit(R.choose(run.s,run.v,row[3])),"进入上坛"): break
					for j in 66:
						if run.fail_msg!="": break
						if not _expect(run.commit("brace"),"上坛等待敌方攻击"): break
					_expect(run.fail_msg!="","上坛未进入败局")
					run.retry_from(cp)
					_expect(run.s==before and run.fail_msg=="","上坛没有回到毒囊判定之前")
				else: _host_death(run,mode)
			var snap: Dictionary=run.snap()
			var raw: Dictionary=bytes_to_var(var_to_bytes(snap))
			_expect(run.rewind(raw) and run.v==v and run.s==snap.s,"主控快照回读不一致 "+id)
			if not _expect(run.commit(id,field.position_data()) and run.fail_msg=="","主控拒绝 "+id+" "+run.fail_msg): break
			checked+=1
		_expect(run.s.ending==("仙凡殊途" if row[3] else "孤身苟道"),"主控结局未达 "+row[0])
		_expect(retries.size()==3,"主控未经历三次重试 "+row[0])
		field.free()
		board.free()
	print("host commands=",checked," reached=",travelled," phase retries=12")

func _campaign() -> void:
	# 可选联调。让序章、第一幕、中篇从空档自然产出入口的物品与任务记录。
	var Opening=load("res://opening/replay.gd").new()
	var Middle=load("res://middle/replay.gd")
	var Run=load("res://core/run.gd")
	var opening: Array=Opening.campaign()
	for branch in ["A","B","C","D"]:
		var run=Run.new()
		run.testing=true
		run.fresh()
		for id in opening:
			if not _expect(run.commit(id) and run.fail_msg=="","前篇失败 "+str([branch,id,run.s.turn,run.v.title,run.fail_msg])): return
		if not _expect(run.s.index==1 and run.s.VAR_SUSPICION==20 and run.s.VAR_TRUST_GU==35 and run.s.VAR_KARMA_TAN==2,"前篇交接状态"): return
		var middle: Array=Middle.route("C" if branch=="D" else branch)
		for id in middle:
			if not _expect(run.commit(id) and run.fail_msg=="","中篇失败 "+str([branch,id,run.s.turn,run.v.title,run.fail_msg])): return
		if not _expect(run.s.index==2 and run.s.ITEM_CULT_TALISMAN and run.s.bag.get("十两汇票存根",0)==1,"D30 固定战备与存根"): return
		var real: Dictionary = run.s.duplicate(true)
		var end := R.actions(real,branch!="D")
		if not _expect(end.size()>100,"终章未返回足量行动"): return
		for id in end:
			if not _expect(run.commit(id) and run.fail_msg=="","终章失败 "+str([branch,id,run.s.turn,run.v.title,run.fail_msg])): return
		var expected := "孤身苟道" if branch=="D" else "仙凡殊途"
		_expect(run.s.ending==expected and run.s.cage_saved==(branch=="C"),"全篇结局 "+branch)
		_expect(run.s.rescued==(branch=="B") and run.s.FLAG_ROUTE_ALLY==(branch=="A"),"全篇选边 "+branch)
		_expect(not run.s.bag.has("《长春功》残卷") and run.s.bag.get("完整《长春功》",0)==1,"全篇功法归并")
		_expect(run.s.bag.get("青羊渡签收回单",0)==1 and run.s.bag.get("十两汇票存根",0)==1,"全篇两联银单")
		_expect(run.s.facts["诛魂手段"]=={"A":"纯阳烈火散","B":"长春功第四层","C":"残缺火球符","D":"残缺火球符"}[branch],"全篇灭魂手段")
		print("campaign ",branch,"　",opening.size(),"+",middle.size(),"+",end.size(),"=",run.s.turn,"　S",real.VAR_SUSPICION," T",real.VAR_TRUST_GU," K",real.VAR_KARMA_TAN,"　",run.s.ending)
		if "--bag" in OS.get_cmdline_user_args(): print(real.bag," -> ",run.s.bag)
