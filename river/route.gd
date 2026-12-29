extends RefCounted

## Story and field data are in map coordinates, independent of the camera.
const C=preload("res://pixel/chronicle.gd")
const R=preload("res://river/ruins/sites.gd")
const SITES={
	"home":[0,Vector2(329,198),"家中桌前"],"book":[0,Vector2(439,160),"药谱"],
	"stove":[0,Vector2(495,270),"灶台"],"door":[1,Vector2(308,290),"青溪家门"],
	"granny":[1,Vector2(391,352),"婆婆家"],"wheel":[1,Vector2(513,327),"水车"],
	"bridge":[1,C.BRIDGE,"青溪桥"],"field":[1,Vector2(804,395),"秋收路"],
	"pavilion":[1,C.PAVILION,"望山亭"],"shop":[2,Vector2(236,357),"唐记饼铺"],
	"tower":[2,C.STAND,"量灵台"],"bellpost":[2,C.TOKEN,"石灯"],
	"zhu":[2,C.GIRL,"广场西口"],"elder":[2,C.ELDER,"问仙塔"],
	"market":[2,Vector2(807,435),"沿河市集"],"dock":[2,Vector2(920,175),"北门驿站"],
	"pass":[3,Vector2(890,839),"山口"],"herb":[3,C.FLOWERS[1],"采兰处"],
	"lake":[3,Vector2(1090,468),"照枫湖"],"falls":[3,C.FALLS,"听瀑栈道"],
	"cart":[3,C.CART,"下山药队"],"airship":[3,R.GATE,"飞舟码头"],
	"weir":[1,Vector2(740,200),"北岸汀步"],"pier":[2,Vector2(515,883),"旧码头"],
	"shore":[1,Vector2(526,561),"溪桥下游"],"riverbank":[3,Vector2(620,661),"照枫湖岸"]
}
const FACES={"爹":4,"娘":3,"林小竹":7,"石头":5,"周婆婆":11,"卫执事":8,"唐掌柜":14,"秦师姐":21,"船娘":22,"领班":23,"驿卒":24}
const CHAPTERS=["序","一","二","三","四","五","六","七","八","九","十"]
const RANKS=["听泉","引气","凝露","照影","观澜","归潮"]
const TITLES={"talk":"上前交谈","seal":"调整星环","choice":"作出选择","letter":"封缄家书","battle":"应战","brew":"开炉配药","knock":"回应叩声","breath":"吐纳定息","flight":"登上飞艇","ending":"收取回信"}
const QUESTS=[
	["水车停了","村北的水渠堵满了枯枝。循声找出卡住的木片，修好水车。",5,[
		["wheel","查验水车","search"],["weir","听出异响","knock"],["wheel","调正轮轴","seal"]],"水车铜轴"],
	["城南一盏灯","夜里，有人把旧码头的灯摘了。入夜后去看看，再将灯火送回岸边。",8,[
		["pier","拾起破灯","night"],["bellpost","煎灯油","brew"],["pier","引灯归港","battle","kite"]],"长明灯"],
	["溪底的蹄印","秋收路上的蹄印一路通向照枫湖。沿水探查，救下受伤的灵鹿。",12,[
		["field","看蹄印","search"],["shore","辨足迹","knock"],["riverbank","拦住雾角鹿","battle","stag"],["herb","调药敷伤","brew"]],"鹿角簪"],
	["驿道不归人","驿卒丢了三封家书。月下寻访藏书阁，让它们赶上最后一班飞舟。",16,[
		["post","查找失信","search"],["archive","辨认封泥","night"],["east","截住镜中客","battle","shade"],["post","重封家书","letter"]],"归雁印"],
	["万籁俱寂","通关后，在五处回音收齐的月夜再探峰顶。三场试炼之间可整备。",16,[
		["heart","听山河之息","night"],["west","灵鹿试炼","battle","stag"],["east","镇钟试炼","battle","bell"],["heart","逆潮试炼","battle","tide"]],"山河共鸣"]
]
const TREASURES=[
	[0,Vector2(126,241),"旧木匣"],[1,Vector2(155,385),"陶罐"],[1,Vector2(791,539),"芦苇包"],
	[1,Vector2(1155,285),"稻草篓"],[2,Vector2(80,277),"卖饼钱袋"],[2,Vector2(1045,585),"河灯"],
	[2,Vector2(1182,350),"锦囊"],[3,Vector2(1114,606),"石下残卷"],[3,Vector2(330,361),"山客遗物"],
	[4,R.POINTS.cache_a,"听潮宝匣"],[4,R.POINTS.cache_b,"落星宝匣"],[4,R.POINTS.cache_c,"月轮宝匣"]
]
const WAYS=["home","bridge","tower","pass","gate"]
const RIVALS=[["reed","芦影貉"],["kite","巡灯鸢"],["stag","雾角鹿"],["shade","镜中客"],["bell","镇钟兽"],["tide","倒流之鲲"]]
var events=[]
var side_stories={}
var night_stories={}
var chapters=[]
var order={}
var places={}
var fault=""
var state={}
var active={}

func setup(paths):
	places=SITES.duplicate(true)
	for key in R.POINTS:places[key]=[4,R.POINTS[key],R.LABELS[key]]
	for p in places.values():p[1]=paths[p[0]].safe(p[1])
	var doc=JSON.parse_string(FileAccess.get_file_as_string("res://story/voyage.json"))
	if not doc is Dictionary or not doc.get("events") is Array or not doc.get("chapters") is Array:
		fault="剧情数据无法读取"
		return
	events=doc.events
	side_stories=doc.get("side_stories",{})
	night_stories=doc.get("night_stories",{})
	chapters=doc.chapters
	for i in events.size():
		var e=events[i]
		if not e is Dictionary or e.get("site") not in places or e.get("id","")=="" or order.has(e.id) or e.get("kind") not in TITLES:
			fault="故事节点有误 · %d"%(i+1)
			return
		order[e.id]=i
	if events.is_empty() or events[-1].kind!="ending":fault="缺少结局节点"

func defaults():
	return {"event":"","done":false,"flags":{},"marks":{},"tokens":[],"journal":[],"side":[0,0,0,0,0],
		"wins":{},"neighbors":{},"garden":{},"treasure":0,"xp":0,"cash":30,"potions":3,"power":0,"armor":0,"ally":"",
		"night":false,"assist":false,"tries":0,"battles":0,"rounds":0,"hours":0.,"stamp":"","visits":1,"views":0}

func valid(data):
	if not data is Dictionary:return false
	var schema=defaults()
	for k in schema:
		if not data.has(k):continue
		var v=data[k]
		if typeof(schema[k]) in [TYPE_FLOAT,TYPE_INT]:
			if not (v is int or v is float) or not is_finite(v) or v<0:return false
		elif typeof(v)!=typeof(schema[k]):return false
	var side=data.get("side",schema.side)
	if side.size()!=QUESTS.size():return false
	for i in side.size():
		if not (side[i] is int or side[i] is float) or side[i]<0 or side[i]>QUESTS[i][3].size():return false
	for k in ["journal","tokens"]:
		for v in data.get(k,[]):
			if not v is String:return false
	return data.get("armor",0)<=4 and data.get("power",0)<=4 and data.get("potions",0)<=9 and data.get("views",0)<=4095

func restore(data,reply):
	state=defaults()
	for k in state:
		if data.has(k):
			if state[k] is int:state[k]=int(data[k])
			elif state[k] is Array or state[k] is Dictionary:state[k]=data[k].duplicate(true)
			else:state[k]=data[k]
	for i in state.side.size():state.side[i]=int(state.side[i])
	refresh(reply)

func refresh(reply):
	active={}
	if state.done or fault!="":return
	state.flags.erase("reply_guard" if reply==0 else "reply_joke")
	state.flags["reply_joke" if reply==0 else "reply_guard"]=true
	var start=order.get(state.event,0)
	if state.event!="" and not order.has(state.event):
		for i in range(state.journal.size()-1,-1,-1):
			if order.has(state.journal[i]):
				start=order[state.journal[i]]+1
				break
	for i in range(start,events.size()):
		var e=events[i]
		if e.get("requires","")!="" and not state.flags.has(e.requires):continue
		if e.get("unless","")!="" and state.flags.has(e.unless):continue
		if e.id in state.journal:continue
		state.event=e.id
		active=e
		# Rebuild the reply from the saved letter choice on every load. Keep
		# the shared event untouched when switching slots or replaying.
		if e.has("replies"):
			var at=int(e.reply_at)
			var reply_key="truth" if state.flags.has("truth") else "study"
			active=e.duplicate()
			active.lines=e.lines.slice(0,at)+e.replies[reply_key]+e.lines.slice(at)
		break

func end_event(event,reply):
	state.journal.append(event.id)
	state.marks[event.site]=true
	if event.get("flag","")!="":state.flags[event.flag]=true
	if event.get("reward","")!="":state.tokens.append(str(event.reward))
	if event.kind=="flight":state.flags["airborne"]=true
	if event.kind=="ending":state.done=true
	state.tries=0
	if event.kind=="battle":
		state.wins[event.arg]=true
		state.potions=mini(9,state.potions+1)
		if event.arg in ["reed","stag"]:
			state.power=maxi(state.power,1 if event.arg=="reed" else 2)
			state.armor=maxi(state.armor,1 if event.arg=="reed" else 2)
		state.xp+=55
		state.cash+=45
	elif event.kind in ["seal","knock","breath","brew"]:
		state.xp+=9
		state.cash+=12
		if event.kind=="brew":state.potions=mini(9,state.potions+2)
	refresh(reply)

func chapter(event):
	return "第"+CHAPTERS[int(event.chapter)]+"章"

func label_for(id):
	if not order.has(id):return "第三章　·　爹回来了"
	var event=events[order[id]]
	return chapter(event)+"　·　"+event.title

func level():
	var n=1
	for value in [55,135,220,315,445]:
		if state.xp>=value:n+=1
	return n

func side_open(i,step,heard):
	if step<QUESTS[i][2]:return false
	if i>=3 and not state.flags.has("airborne"):return false
	if i==4 and (not state.done or heard!=31):return false
	return true

func side_task(i):
	if i<0 or i>=QUESTS.size():return {}
	var progress=state.side[i]
	var tasks=QUESTS[i][3]
	if progress>=tasks.size():return {}
	var t=tasks[progress]
	var e={"id":"side%d_%d"%[i,progress],"side":i,"site":t[0],"task":t[1],"kind":t[2],"title":QUESTS[i][0],"arg":t[3] if t.size()>3 else ""}
	e.merge(side_stories.get(e.id,{}))
	return e

func gain_side(i):
	state.side[i]+=1
	var done=side_task(i).is_empty()
	state.xp+=40 if done else 10
	state.cash+=85 if done else 16
	if done:
		state.tokens.append(QUESTS[i][4])
		state.potions=mini(9,state.potions+2)
	return done

func completed():
	var amount=0
	for i in QUESTS.size():
		if side_task(i).is_empty():amount+=1
	return amount

func stats(extra=false):
	var bonus=2 if state.assist else 0
	return {"level":mini(6,level()+bonus),"power":mini(4,state.power+bonus),"armor":mini(4,state.armor+bonus),
		"ally":state.ally,"potions":9 if state.assist or extra else state.potions}
