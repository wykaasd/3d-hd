extends RefCounted
const Calendar=preload("res://living/people/daily.gd")
const Props=preload("res://living/people/props.gd")
var calendar=Calendar.new()
var props=Props.new()
var residents:Dictionary={}
var occupations:Dictionary={}
var links:Dictionary={}
var scheduled:Array=[]
var _minute:=-1
var _weather:=-1
var _event:=""
var _time:=-1.
var _rate:=1.
var _live:=false

func setup(game):
	if _live:return
	for job in Calendar.JOBS:
		for person in Calendar.JOBS[job]:occupations[person]=job
	for row in Calendar.LINKS:
		links[row[0]]=[row[1],row[2]]
		links[row[2]]=[row[3],row[0]]
	for actor in game.actors:
		if actor.name=="":continue
		residents[actor.name]=actor
		calendar.build(actor,game.hero)
		if actor.has("life_stop"): scheduled.append(actor)
	props.setup(game,residents)
	_live=true
	tick(game,0.)

func _today(game)->String:
	return str(game.profile.get("life",{}).get("event",""))

func tick(game,delta:float):
	if not _live:return
	var c=game.world_time
	var event=_today(game)
	var wet:bool=c.air.z>.23 or c.air.w>.29
	var now:float=c.minutes
	if _time>=0. and delta>0.00001:
		var rate=(now-_time)/delta
		if rate>=0. and rate<165.:
			var next=clampf(sqrt(rate),1.,5.)
			if absf(next-_rate)>.04:
				_rate=next
				for a in scheduled:a.speed=Calendar.ROUTES[a.name][0]*_rate
	_time=now
	if _minute!=c.minute or _weather!=int(wet) or event!=_event:
		for a in scheduled:
			calendar.shift(a,c.minute,event,wet,_minute<0)
			a.speed=Calendar.ROUTES[a.name][0]*_rate
		_minute=c.minute
		_event=event
		_weather=int(wet)
		for a in residents.values():
			a.life_working=calendar.is_open(a,c,event)
	var teacher=residents.get("陈夫子")
	if teacher and c.minute>=455 and c.minute<1030:
		for name in ["小砚","小荞","鹿儿","柳书生"]:
			var student=residents[name]
			if student.get("life_shift")==1 and student.index==student.life_stop and student.wait>0.:
				student.heading=student.point.direction_to(teacher.point)
				teacher.heading=Vector2.RIGHT
	props.tick(game,c,event,wet,delta)

func on_duty(game,actor:Dictionary)->bool:
	if not _live or actor.name=="":return game.world_time.on_duty(actor)
	if actor.has("life_stop") and actor.life_shift==0 and calendar.walking_home(actor):return true
	return actor.get("life_working",true)

func _status(game,a:Dictionary)->String:
	return calendar.status(a,game.world_time,_today(game),occupations.get(a.name,"乡邻"),on_duty(game,a))

func _region(a:Dictionary)->String:
	if a.name=="何玉麒":return "长风驿"
	if not a.get("town",false):return "秋收路" if a.point.x>15.6 else "青溪村"
	var best_name=""
	var nearest=INF
	for district in preload("res://qinghe.gd").layout.districts:
		var d=a.point.distance_squared_to(Vector2(district[2],district[3]))
		if d<nearest:
			nearest=d
			best_name=district[0]
	return best_name

func _familiar(bond:int)->String:
	if bond>=80:return "知己"
	if bond>=45:return "挚友"
	if bond>=20:return "熟识"
	if bond>0:return "相识"
	return "未相识"

func roster(game)->Array[Dictionary]:
	var rows:Array[Dictionary]=[]
	var book=game.profile.get("life",{}).get("people",{})
	for name in residents:
		var actor=residents[name]
		var memory=book.get(name,{})
		var bond=int(memory.get("bond",0))
		var relation=_familiar(bond)
		var link=links.get(name)
		var home=_region(actor)
		var detail="还没有说过话"
		if memory.has("day"):
			var ago:int=game.world_time.day-int(memory.day)
			var when="今天" if ago<=0 else ("昨日" if ago==1 else "%d 天前"%ago)
			detail="%s相谈，已见 %d 回"%[when,int(memory.get("visits",1))]
		if link:detail=link[0]+" · "+link[1]+"　"+detail
		rows.append({"name":name,"job":occupations.get(name,"乡邻"),"status":_status(game,actor),
			"bond":bond,"relation":relation,"detail":detail,"location":home,"point":actor.point,
			"kind":actor.kind,"active":on_duty(game,actor),"today":int(memory.get("day",-1))==game.world_time.day})
	return rows

func greet(game,actor:Dictionary)->Array:
	if not _live or not actor.name in residents or game.world_time.preview>=0:return []
	var life=game.profile.get("life",{})
	if not life.get("people") is Dictionary:life.people={}
	var book:Dictionary=life.people
	var c=game.world_time
	var key:String=actor.name
	var old:Dictionary=book.get(key,{})
	var day=int(old.get("day",-100000))
	var bond=int(old.get("bond",0))
	if day>=c.day:return []
	var event=_today(game)
	var offset=5+int(day==c.day-1)+2*int(event in ["丰收节","赏枫会","冬至灯会"])
	var link=links.get(key)
	var story=""
	if link and int(book.get(link[1],{}).get("day",-1))==c.day:
		offset+=2
		story="听%s说，你今天也去打过招呼了。替我问声好！"%link[1]
	elif day==c.day-1:
		if old.get("wet",false) and c.air.z<.15:
			story="昨日雨里遇见你，今天总算放晴了。脚下的石板还滑呢。"
		elif old.get("event","") in ["丰收节","赏枫会","冬至灯会"]:
			story="昨天%s上见着你，今天又碰上了！"%old.event
		else:
			story="昨日在%s说起的事，我回去还惦记着呢。"%old.get("place","街上")
	elif bond>=45:
		story="阿禾，老远就认出你了。忙完手头的事，咱们再坐一坐。"
	elif bond>=15:
		story="几日没见，家里的庄稼长得可好？"
	elif event!="" and event in EVENT_LINES:
		story=EVENT_LINES[event]
	elif key in TASK_LINES:
		var pair=TASK_LINES[key]
		story=pair[0] if actor.get("life_shift",0)==1 else pair[1]
	elif c.air.z>.23:
		story="雨大，往檐下站一站，别淋湿了。"
	var next_bond=mini(100,bond+offset)
	book[key]={"day":c.day,"visits":int(old.get("visits",0))+1,"bond":next_bond,
		"event":event,"wet":c.air.z>.23,"place":_region(actor)}
	var job=occupations.get(key,"乡邻")
	# Leave the last line of these story encounters intact.
	var quiet=key in ["陌生少年","卫执事"]
	if story=="":story=JOB_LINES.get(job,"阿禾，往后来这儿，记得过来打声招呼。")
	for threshold in [20,45,80]:
		if bond<threshold and next_bond>=threshold:
			var gift=GIFTS.get(job,"小麦")
			var count=1 if threshold==20 else (2 if threshold==45 else 3)
			if not life.get("stock") is Dictionary:life.stock={}
			life.stock[gift]=int(life.stock.get(gift,0))+count
			if quiet:
				game.notice("%s留下了%s ×%d，已入仓。"%[key,gift,count])
				break
			return [story,"拿去吧，这%d份%s是我特意给你留的。"%[count,gift]]
	if quiet:
		game.life_changed()
		return []
	return [story]

func indoor(game,name:String,original:Array)->Array:
	if not residents.has(name):return original
	var extra=greet(game,residents[name])
	if extra.is_empty():return original
	game.life_changed()
	return original+extra

const GIFTS={
	"茶娘":"茶叶","匠人":"木材","学子":"茶叶","织工":"桑叶","先生":"茶叶",
	"农人":"水稻","孩童":"玉米","村童":"玉米","酒楼":"面粉","脚夫":"石料",
	"商户":"棉花","货郎":"黄豆","信使":"药草","守卫":"木材","医者":"药草",
	"戏班":"茶叶","门人":"药草","渔人":"木材","舟人":"木材","花匠":"桑叶",
	"石工":"石料","镖师":"石料","行脚客":"茶叶","乡邻":"小麦",
}
const JOB_LINES={
	"茶娘":"明儿若还来，我给你留一壶新茶。",
	"匠人":"工具用钝了就拿来，我替你看看。",
	"学子":"夫子留了篇游记，我想写青溪村的水车。",
	"织工":"明日还得去染坊，晾好的纱线最怕雨。",
	"先生":"若有空，到书院阶前坐坐，听孩子们念书。",
	"农人":"赶明儿挑些好种，给你留着。",
	"孩童":"你下次来，给我讲讲山里的事儿！",
	"村童":"明天也来这儿找我呀！",
	"酒楼":"磨坊送来的新面粉，做汤面正好。",
	"脚夫":"货担挑久了，最盼的就是路边一壶热茶。",
	"商户":"商队过境的时候，记得来看看新货。",
	"货郎":"西市开得早，日头一高，好东西就卖完了。",
	"信使":"等我送完这封信，咱们再细聊。",
	"守卫":"山里起雾就早些回，别赶夜路。",
	"医者":"这阵早晚凉，出门多带件衣裳。",
	"戏班":"傍晚开场，早来有好位子。",
	"门人":"北门风大，上山时收好随身物件。",
	"渔人":"卯时靠岸的那一网鱼，最是鲜甜。",
	"舟人":"清早就到埠头等我，咱们看大船进港。",
	"花匠":"秋日还得养根，来年才能开一院子花。",
	"石工":"修好的石阶走起来，雨天也稳当。",
	"镖师":"往后你带货进城，跟着我们的车辙走就好。",
	"行脚客":"路还长呢，相逢就是有缘。",
	"乡邻":"要是碰上什么难事，记得来敲门。",
}

const EVENT_LINES={
	"丰收节":"今年稻子收得好，西市的摊子要摆到掌灯呢。",
	"赏枫会":"书院今天休沐，孩子们都盼着去看红叶。",
	"商队入镇":"新到的货正在卸船，货郎今天会多转几趟。",
	"山道积雪":"山路落雪，书院今天停课。出门留意石阶。",
	"河汛":"船家收了缆绳。今天水急，先别往码头去。",
	"冬至灯会":"等天暗了，南市的灯一亮，咱们就去听戏。",
}
const TASK_LINES={
	"巡丁韩武":["夜里这一趟，我从西门巡到药铺。","入夜我来巡街，你看着灯笼就认得了。"],
	"小砚":["刚到书院，快帮我看看，衣袖上是不是沾了墨？","下了学，沿着回廊走就能找到夫子。"],
	"货郎高福":["今天早市的头一担货，是石大从青溪挑来的。","早市散了，明早再来，给你留支簪子。"],
	"田叔":["一早下田，趁日头还不高再割两垄。","天色一变，先回村里照看谷子。"],
	"渔娘阿碧":["看，船一靠岸就有活儿干了。","船靠岸前，先把绳结打好。"],
}
