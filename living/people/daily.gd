extends RefCounted

# Route points are on the same collision surface as the player. A stopped
# route retains its last waypoint so a shift can end while someone is walking.
const ROUTES = {
	"田叔":[.78,345,1030,"下田看稻","收工回村","field",[[12.6,4.4],[12.8,5.8]]],
	"桃儿":[1.06,410,1020,"溪边喂鸡","回院里","round",[[-2.5,2.3]]],
	"巡丁韩武":[1.1,1140,300,"提灯巡夜","守西门","round",[[139.,3.4]]],
	"东门卫":[1.08,1200,280,"巡查东市","守东门","round",[[241.,-1.],[226.,2.]]],
	"挑夫石大":[.98,310,720,"挑担赶市","回桥头","round",[[110.,2.6]]],
	"货郎高福":[.94,360,700,"沿街叫卖","收摊理货","round",[[124.,2.6]]],
	"小满":[1.1,375,525,"买早饭","回街口","visit",[[125.,4.6]]],
	"桂姨":[.8,400,640,"逛早市","回家做饭","visit",[[145.5,7.],[133.,4.5]]],
	"渔家小弟":[.92,303,655,"给鱼摊送货","收网","round",[[140.,55.2]]],
	"江小渔":[.91,327,660,"帮爷爷看摊","拾掇鱼篓","visit",[[142.5,54.5],[141.,56.5]]],
	"渔娘阿碧":[.92,392,1000,"码头卸货","回货栈","round",[[182.5,69.3]]],
	"小砚":[1.1,455,1015,"书院上课","放学回家","school",[[149.,-42.7]]],
	"小荞":[1.17,436,1000,"书院上课","放学回家","school",[[146.,-40.5],[148.,-42.5],[148.,-42.7]]],
	"鹿儿":[1.01,448,1010,"书院上课","放学回家","school",[[153.5,-44.],[150.,-42.5],[150.,-42.7]]],
	"柳书生":[1.13,432,1030,"书院上课","放学回家","school",[[151.,-42.7]]],
}
# One role for each resident, including the original villagers.
const JOBS={
	"农人":["田叔","赵叔","魏叔","沈婶","桂婶"],
	"乡邻":["柳伯","周婆婆","林伯","桂姨","严婆婆","薛嫂","顾二娘"],
	"村童":["桃儿","石头","阿梨"],
	"茶娘":["茶娘芸姐","余茶娘"],
	"脚夫":["挑夫石大","秦脚夫"],
	"舟人":["船娘春水","舟子阿榆","渔娘阿碧","赵船工"],
	"渔人":["桥头翁","卖鱼翁","江小渔","渔家小弟"],
	"守卫":["巡丁韩武","东门卫","值门弟子"],
	"货郎":["货郎高福","卖伞人","卖花婆","杏娘"],
	"孩童":["小满","阿豆","陶桃","阿雀","小柿子","林小竹","纸鸢儿"],
	"学子":["小砚","鹿儿","小荞","柳书生","温砚","墨生"],
	"先生":["陈夫子","祝先生","法远先生"],
	"酒楼":["陆掌柜","何玉麒","苗嫂"],
	"医者":["方药师","小药童","宋医官"],
	"织工":["绣娘玉檀","染坊何娘","江采莲"],
	"行脚客":["孟行舟","余生","青衫客","楚棠","陆兰","吴七","陌生少年"],
	"门人":["卫执事","苏师姐","道姑云容"],
	"匠人":["铜匠周铁","丁木匠","林铁匠","阿钰","谭师傅","石青"],
	"商户":["赵屠户","鲁掌柜","许老板","顾行商"],
	"信使":["信使江川"],
	"镖师":["何镖头"],
	"花匠":["杜老汉"],
	"戏班":["周戏倌"],
	"石工":["柳三叔"],
}
# Each link has two named ends. Role terms are from the speaker's perspective.
const LINKS=[
	["卖鱼翁","孙女","江小渔","爷爷"],["方药师","徒弟","小药童","师父"],
	["陈夫子","学生","小砚","先生"],["祝先生","学生","小荞","先生"],
	["柳书生","同窗","鹿儿","同窗"],["绣娘玉檀","搭档","江采莲","搭档"],
	["林铁匠","徒弟","阿钰","师父"],["巡丁韩武","同僚","东门卫","同僚"],
	["挑夫石大","同行","秦脚夫","同行"],["田叔","邻居","桂婶","邻居"],
	["桃儿","玩伴","石头","玩伴"],["柳伯","老友","周婆婆","老友"],
	["赵叔","邻居","沈婶","邻居"],["魏叔","老友","林伯","老友"],
	["余茶娘","同行","茶娘芸姐","同行"],["舟子阿榆","船伴","渔娘阿碧","船伴"],
	["鲁掌柜","生意伙伴","许老板","生意伙伴"],["陆掌柜","伙计","何玉麒","掌柜"],
	["苗嫂","街坊","货郎高福","街坊"],["阿豆","玩伴","小满","玩伴"],
	["苏师姐","同门","值门弟子","同门"],["谭师傅","笔友","墨生","笔友"],
	["船娘春水","船伴","赵船工","船伴"],["何镖头","旧识","顾行商","旧识"],
	["桂姨","街坊","严婆婆","街坊"],["杏娘","摊邻","卖花婆","摊邻"],
	["阿雀","玩伴","林小竹","玩伴"],["陶桃","玩伴","小柿子","玩伴"],
	["法远先生","学生","温砚","先生"],["杜老汉","老友","柳三叔","老友"],
	["阿梨","玩伴","纸鸢儿","玩伴"],["染坊何娘","邻居","薛嫂","邻居"],
	["铜匠周铁","老友","丁木匠","老友"],["赵屠户","老主顾","顾二娘","相熟摊主"],
	["桥头翁","钓友","渔家小弟","钓友"],["余生","同乡","孟行舟","同乡"],
	["卫执事","同门","道姑云容","同门"],["宋医官","邻里","陆兰","相熟医官"],
	["吴七","戏友","周戏倌","戏友"],["信使江川","同乡","楚棠","同乡"],
	["卖伞人","常客","青衫客","相熟摊主"],
]
const JOB_TASKS={
	"茶娘":"煎茶待客","匠人":"赶制订单","学子":"温书","织工":"理线织布","先生":"授课",
	"农人":"照看庄稼","孩童":"街头玩耍","村童":"溪边玩耍","酒楼":"招待食客","脚夫":"搬运货物",
	"商户":"开张迎客","货郎":"摆摊卖货","信使":"传送书信","守卫":"站岗","医者":"诊病配药",
	"戏班":"排戏","门人":"当值","渔人":"收网卖鱼","舟人":"理船","花匠":"照料花木",
	"石工":"修整石阶","镖师":"照看商队","行脚客":"沿街游览","乡邻":"出门闲逛",
}

func build(actor:Dictionary, hero) -> void:
	if not actor.name in ROUTES:return
	var definition=ROUTES[actor.name]
	var path=[actor.route[0].duplicate()]
	for xy in definition[6]:
		var a=path.back()
		# A moved stall must never let a pedestrian cut through its wall.
		if not hero.clear_line(Vector2(a[0],a[1]),Vector2(xy[0],xy[1])):return
		path.append([xy[0],xy[1],0.])
	var stop=path.size()-1
	for i in range(stop-1,0,-1):path.append(path[i].duplicate())
	actor.route=path
	actor.life_stop=stop
	actor.life_shift=-1
	actor.speed=definition[0]
	actor.index=0
	actor.wait=0.
	# School children follow their safe route under an umbrella.
	actor.shelter=null

func is_open(actor:Dictionary, clock, event:String)->bool:
	var m:int=clock.minute
	match actor.name:
		"小砚","小荞","鹿儿","柳书生":
			return (m>=390 and m<1120) or walking_home(actor)
		"田叔":return (m>=330 and m<1185) or walking_home(actor)
		"渔娘阿碧":return (m>=335 and m<1160) or walking_home(actor)
		"货郎高福","挑夫石大","苗嫂","卖鱼翁","渔家小弟","江小渔":
			if event=="丰收节" and m>=300 and m<1200:return true
			if m>=300 and m<720:return true
	if event=="冬至灯会" and actor.name in ["周戏倌","卖伞人","陆兰","余茶娘","卖花婆"] and m>=1020 and m<1360:return true
	if event=="商队入镇" and actor.name in ["鲁掌柜","许老板","秦脚夫","顾行商"] and m>=360 and m<1230:return true
	return clock.on_duty(actor)

func walking_home(a:Dictionary)->bool:
	return a.has("life_stop") and a.point.distance_squared_to(Vector2(a.route[0][0],a.route[0][1]))>.008

func shift(actor:Dictionary, minute:int, event:String, wet:bool, initial:bool):
	var r=ROUTES[actor.name]
	var active:bool=(minute>=r[1] and minute<r[2]) if r[1]<r[2] else (minute>=r[1] or minute<r[2])
	if r[5]=="field" and (wet or event=="河汛"):active=false
	if actor.name=="渔娘阿碧" and event=="河汛":active=false
	if r[5]=="school" and (event=="丰收节" or event=="赏枫会" or event=="山道积雪"):active=false
	if actor.name=="货郎高福" and event in ["丰收节","商队入镇"] and minute>=360 and minute<1110:active=true
	if actor.life_shift==int(active):return
	actor.life_shift=int(active)
	var stop:int=actor.life_stop
	var patrol:bool=r[5]=="round"
	var route=actor.route
	route[0][2]=2.6 if active else 86400.
	route[stop][2]=(2.4 if patrol else 86400.) if active else 0.
	if initial:
		# Spawn at the appropriate desk, field or quay after loading a save.
		var i=stop if active and not patrol else 0
		actor.point=Vector2(route[i][0],route[i][1])
		actor.index=i
		actor.wait=route[i][2]
	else:
		actor.wait=0.
		# Reverse a trip that's still in progress without leaving the segment.
		var idx:int=actor.index
		var on_way_out=idx<stop
		var need_out:bool=active and not patrol
		if not (patrol and active) and need_out!=on_way_out:
			if actor.point.is_equal_approx(Vector2(route[idx][0],route[idx][1])):
				actor.index=posmod(-idx,route.size())
				actor.wait=route[actor.index][2]
			else:
				actor.index=posmod(-idx-1,route.size())
	actor.speed=r[0]

func status(a:Dictionary,clock,event:String,job:String,here:bool)->String:
	var m:int=clock.minute
	if not here:
		if a.name=="方药师" or a.name=="小药童":
			if m>=720 and m<780:return "午歇"
		return "在家歇息"
	if a.get("return_from_rain")!=null:return "檐下避雨"
	if a.has("life_stop"):
		var r=ROUTES[a.name]
		if r[5]=="school":
			if event in ["丰收节","赏枫会","山道积雪"]:return "书院休沐"
			if a.life_shift==1 and a.index!=a.life_stop:return "上学途中"
			if a.life_shift==0 and m<600:return "晨起温书"
			if a.life_shift==1 and m>=720 and m<795:return "书院午歇"
		if r[5]=="field" and event=="河汛":return "查看水位"
		return r[3] if a.life_shift==1 else r[4]
	if job=="先生" and m>=720 and m<795:return "午歇"
	if event=="河汛" and job in ["渔人","舟人"]:return "停航理网"
	if event=="商队入镇" and job in ["镖师","商户","脚夫"]:return "接应商队"
	if event=="丰收节" and job in ["货郎","农人","商户"]:return "赶丰收集"
	if event=="冬至灯会" and m>=1020 and job in ["戏班","茶娘","货郎"]:return "张灯迎客"
	if job=="戏班" and m>=1080:return "登台唱戏"
	if job=="酒楼" and m>=720 and m<840:return "忙午市"
	if job=="信使" and event=="山道积雪":return "改走东门"
	return JOB_TASKS.get(job,"沿街走访")
