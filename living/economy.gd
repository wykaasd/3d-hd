extends RefCounted

# All economic state belongs to a single character. Amounts are whole 文.
const Farm=preload("res://living/garden/farm.gd")
const Yard=preload("res://living/yard/yard.gd")
const VALUES={"小麦":5,"水稻":6,"茶叶":9,"黄豆":5,"葡萄":10,"棉花":8,"桑叶":5,"药草":8,"玉米":6,
	"木材":4,"石料":5,"鸡蛋":11,"鸭蛋":14,"牛乳":24,"蚕茧":16,"面粉":9,"白米":10,"茶饼":25,
	"豆油":20,"葡萄酒":39,"米酒":38,"棉布":23,"绢帛":45,"酥酪":34,"金创散":42,"阳春面":16,"灵芝":22,"雪莲":24,"紫参":19}
const MATERIALS=["小麦","水稻","玉米","药草","桑叶","茶叶","黄豆","葡萄","棉花","木材","石料","鸡蛋","鸭蛋","牛乳","蚕茧"]
# name, workstation, inputs, amount, duration in game minutes, reputation gate
const RECIPES=[
	["面粉","水车磨坊",{"小麦":2},2,60,0],
	["白米","水车磨坊",{"水稻":2},2,60,0],
	["茶饼","茶坊",{"茶叶":2},1,90,0],
	["豆油","油坊",{"黄豆":3},1,120,0],
	["葡萄酒","酒坊",{"葡萄":3},1,360,0],
	["米酒","酒坊",{"白米":3},1,300,0],
	["棉布","织坊",{"棉花":2},1,120,0],
	["绢帛","织坊",{"蚕茧":2},1,180,0],
	["酥酪","乳坊",{"牛乳":1},1,90,0],
	["金创散","唐门药房",{"药草":3,"豆油":1},1,180,4],
	["阳春面","醉月楼",{"面粉":1},1,60,0]
]
const REQUESTS=[
	["唐明伟","入秋先备常用的药材和口粮。",{"药草":2,"小麦":1},32],
	["谭祥贵","山道巡守，弟子们要带干粮。",{"面粉":2,"鸡蛋":1},44],
	["顾嘉诚","新客上山，备好茶水与米面。",{"茶叶":2,"白米":2},58],
	["谭博之","山里风大，补几件御寒衣裳。",{"棉布":1,"小麦":2},50],
	["唐明伟","药坊缺几味成药，请代为调制。",{"金创散":1},76],
	["谭祥贵","帮我收一枝山中珍药。",{"灵芝":1},64],
]
const NOTES={
	"丰收节":"送粮到晒谷场可换木石，白米加价。",
	"赏枫会":"游人来赏枫，茶饼和酒水俏销。",
	"商队入镇":"山田种铺加售灵芝、雪莲和紫参，木石和粮食补货。",
	"山道积雪":"北山道暂封，先帮忙清雪才可上山或送货。",
	"河汛":"水位上涨，田垄得雨。帮河埠补木桩可领工钱。",
	"冬至灯会":"河畔挂灯，米酒和绢帛供不应求。"
}
const FESTIVALS={
	"丰收节":[{"小麦":2},"晒谷场交粮",20,{"木材":6,"石料":4}],
	"赏枫会":[{"茶叶":2},"给游人奉茶",34,{"药草":3}],
	"商队入镇":[{"鸡蛋":1},"为车队备饭",16,{"桑叶":4}],
	"河汛":[{"木材":2},"加固河埠",22,{"水稻":2}],
	"冬至灯会":[{"棉布":1},"糊一盏彩灯",38,{"白米":3}]
}
var crops={}
var base={}
var calendar
var account
var state
var last_minute=-1

func bind(profile,time):
	calendar=time
	account=profile
	base=VALUES.duplicate()
	crops=Farm.prices()
	base.merge(crops,true)
	for i in Farm.VARIETIES.size():
		var crop=Farm.VARIETIES[i][0]
		var product=product_for(crop)
		if not product.is_empty():base[product]=crops[crop]*2+3
	var day=floori(time.minutes/1440.)
	if not profile.get("life") is Dictionary:profile.life={}
	state=profile.life
	var init={"version":1,"day":day,"farm":{},"yard":{},"people":{},"stock":{"小麦":4,"药草":2,"玉米":5,"桑叶":3,"茶叶":2,"木材":5,"石料":3},
		"pressure":{},"market":{},"pantry":0,"flour_today":0,"served":0,"last_meal":-1,
		"rank_points":0,"sent":0,"sent_day":-1,"help_day":-1,"cleared":-1,"event":"","rain":false,"log":[],
		"collected":{},"season_sold":{},"season_bias":{},"wheat_need":0,"visit_day":-1,"errands":0}
	for key in init:
		if not state.has(key) or (typeof(init[key]) in [TYPE_DICTIONARY,TYPE_ARRAY] and typeof(init[key])!=typeof(state[key])):
			state[key]=init[key]
	for key in ["day","sent","rank_points","pantry","served","flour_today","wheat_need","errands"]:
		state[key]=maxi(0,int(state[key]))
	for key in state.stock.keys():
		var n=int(state.stock[key])
		if n>0:state.stock[key]=n
		else:state.stock.erase(key)
	if state.day>day:state.day=day
	if state.market.is_empty():
		for key in MATERIALS:state.market[key]=limit_for(key)
		log_entry("接手家中田契，仓内已有小麦和药草。")
	state.event=event_for(state.day)
	last_minute=-1
	sync()

func limit_for(key):
	if key in ["木材","石料"]:return 24
	if key in ["牛乳","蚕茧","鸡蛋","鸭蛋"]:return 4
	return 12

func event_for(day:int):
	var slot=posmod(day,360)
	if slot==184:return "丰收节"
	if slot in [191,222,253]:return "赏枫会"
	if slot==321:return "冬至灯会"
	if slot in [281,314,347]:return "山道积雪"
	if posmod(day,7)==1:return "商队入镇"
	var rain=0
	var snow=0
	for i in range(1,6):
		var weather=calendar.forecast(day*6+i)
		if weather in [3,4,5]:rain+=1
		if weather in [6,7]:snow+=1
	if slot>=270 and snow>=2:return "山道积雪"
	if slot<270 and (rain>=3 or slot in [102,151,200]):return "河汛"
	return ""

func next_event():
	for delta in range(1,20):
		var festival=event_for(state.day+delta)
		if festival:return [festival,delta]
	return ["赶集",7]

func weather_wet(day):
	if day==state.day and (state.rain or state.event=="河汛"):return true
	for i in range(1,6):
		if calendar.forecast(day*6+i) in [3,4,5]:return true
	return false

func log_entry(message):
	state.log.push_front("%02d月%02d日	%s"%[floori(posmod(state.day,360)/30.)+1,posmod(state.day,30)+1,message])
	if state.log.size()>32:state.log.resize(32)

func sync():
	if calendar.preview>=0:return false
	var now=floori(calendar.minutes)
	if last_minute==now:return false
	last_minute=now
	var day=floori(calendar.minutes/1440.)
	var changed=false
	while state.day<day:
		_meal(1439)
		_settle()
		changed=true
	if calendar.air.z>.2:state.rain=true
	if _meal(now%1440):changed=true
	return changed

func _meal(minute):
	var changed=false
	for hour in [11,18]:
		var stamp=state.day*24+hour
		if minute<hour*60 or state.last_meal>=stamp:continue
		state.last_meal=stamp
		var portions=mini(state.pantry,4 if state.event in ["丰收节","赏枫会","商队入镇"] else 2)
		if portions<=0:
			state.wheat_need=mini(8,state.wheat_need+1)
			continue
		state.pantry-=portions
		state.served+=portions*3
		state.wheat_need=maxi(0,state.wheat_need-portions)
		log_entry("醉月楼用掉 %d 袋面粉，卖出 %d 碗热面。"%[portions,portions*3])
		changed=true
	return changed

func _settle():
	var today=state.day
	var rain=weather_wet(today)
	Farm.advance(state,today,rain)
	Yard.advance(state,today,rain)
	state.day=today+1
	state.rain=false
	state.event=event_for(state.day)
	state.flour_today=0
	state.collected.clear()
	if state.day%90==0:
		state.season_bias.clear()
		for item in state.season_sold:
			state.season_bias[item]=clampf(-.009*int(state.season_sold[item]),-.18,0.)
		state.season_bias["小麦"]=state.season_bias.get("小麦",0.)+.025*state.wheat_need
		state.season_sold.clear()
		log_entry("换季重定收购价，上季供货和面馆余粮已入账。")
	for key in state.pressure.keys():
		var next=move_toward(float(state.pressure[key]),0.,1.5)
		if next==0:state.pressure.erase(key)
		else:state.pressure[key]=next
	for item in MATERIALS:
		var demand=1+posmod(hash(item+str(state.day)),3)
		var replacement=2+int(posmod(hash(str(state.day)+item),3))
		if state.event=="商队入镇":replacement+=7
		if item=="小麦":demand+=int(state.wheat_need>=4)
		var qty=clampi(stock_at_market(item)+replacement-demand,0,limit_for(item)+5)
		state.market[item]=qty
	if state.event:log_entry(state.event+"，"+NOTES[state.event].split("。")[0]+"。")

func count(item):
	return int(state.stock.get(item,0))

func stock_at_market(item):
	return int(state.market.get(item,0))

func add(item,qty):
	var n=count(item)+int(qty)
	if n>0:state.stock[item]=n
	else:state.stock.erase(item)

func has_all(items,times=1):
	for key in items:
		if count(key)<int(items[key])*times:return false
	return true

func transfer(items,times):
	for key in items:add(key,items[key]*times)

func price(item):
	if crops.has(item) or not VALUES.has(item):return int(base.get(item,5))
	var rate=1.+float(state.season_bias.get(item,0.))
	rate+=.05*(posmod(hash(item+"-"+str(state.day)),5)-2)
	if item in MATERIALS:
		rate+=clampf((limit_for(item)-stock_at_market(item))*.02,-.12,.18)
	rate+=clampf(float(state.pressure.get(item,0.))*.038,-.36,.24)
	if item=="面粉":rate+=.025*state.wheat_need
	if item in ["小麦","水稻","玉米","白米"] and state.event=="丰收节":rate+=.4
	if item in ["茶叶","茶饼","葡萄酒","米酒"] and state.event=="赏枫会":rate+=.5
	if item in ["米酒","绢帛"] and state.event=="冬至灯会":rate+=.6
	if state.event=="商队入镇" and item in MATERIALS:rate-=.1
	return maxi(1,roundi(int(base.get(item,5))*clampf(rate,.48,1.85)))

func cost(item):
	return price(item)+maxi(2,ceili(int(base.get(item,5))*.26))

func trade(item,buy):
	if buy:
		if not item in MATERIALS or stock_at_market(item)<=0:return "今日已售罄，明早再来。"
		var pay=cost(item)
		if account.coins<pay:return "铜钱不足，可出售仓中余粮。"
		account.coins-=pay
		add(item,1)
		state.market[item]=stock_at_market(item)-1
		state.pressure[item]=minf(6.,float(state.pressure.get(item,0.))+1.)
		return "购入%s ×1　−%d 文"%[item,pay]
	return sell(item,1)

func sell(item,n):
	if n<1 or count(item)<n:return "没有足够的"+item+"。"
	var payout=price(item)*n
	add(item,-n)
	account.coins+=payout
	if item in MATERIALS:state.market[item]=stock_at_market(item)+n
	state.pressure[item]=maxf(-10.,float(state.pressure.get(item,0.))-n)
	sold(item,n)
	return "售出 %s ×%d　＋%d 文"%[item,n,payout]

# Simple recipes can be used directly from the produce basket.
func product_for(item):
	for r in RECIPES:
		if r[2].has(item):return ""
	for i in Farm.VARIETIES.size():
		if Farm.VARIETIES[i][0]==item:
			if item in ["桑叶","玉米"]:return ""
			if item in ["芝麻","油菜","花生"]:return item+"油"
			if item=="靛蓝":return "靛蓝染料"
			if item=="甘蔗":return "蔗糖"
			return item+["饼","汤","酱","羹","糕","香囊"][floori(i/9.)]
	return ""

func recipe_for(item):
	for i in RECIPES.size():
		if RECIPES[i][2].has(item):return i
	return -1

func use_crop(item):
	var index=recipe_for(item)
	if index>=0:return work(index)
	if item in ["桑叶","玉米"]:return "去小院可用它喂养家禽或蚕。"
	var product=product_for(item)
	if not product or count(item)<2:return "需要两份"+item+"。"
	add(item,-2)
	add(product,1)
	return "用两份%s制成%s，已放入仓中。"%[item,product]

func sold(item,n):
	state.season_sold[item]=int(state.season_sold.get(item,0))+n

func work(index,near_mill=false):
	if index<0 or index>=RECIPES.size():return "没有这项工艺。"
	var r=RECIPES[index]
	if state.rank_points<r[5]:return "唐门声望达到 %d 后传授。"%r[5]
	if not has_all(r[2]):return "材料不足，仓中物品已保留。"
	transfer(r[2],-1)
	var n=int(r[3])+int(near_mill and r[1]=="水车磨坊")
	add(r[0],n)
	log_entry("%s制成%s ×%d，已入仓。"%[r[1],r[0],n])
	return "制成 %s ×%d，已入仓。"%[r[0],n]

func flour_bid():
	return maxi(10,price("面粉")+3+int(state.pantry<2)*2+roundi(state.season_bias.get("小麦",0.)*10.))

func supply():
	if count("面粉")<=0:return "先用两份小麦在水车磨坊制粉。"
	if state.pantry>=8 or state.flour_today>=6:return "今日仓满，等食客用饭后再送。"
	var pay=flour_bid()
	add("面粉",-1)
	account.coins+=pay
	state.flour_today+=1
	state.pantry+=1
	sold("面粉",1)
	sold("小麦",1)
	log_entry("醉月楼收下一袋面粉，付了 %d 文。"%pay)
	return "已送醉月楼　＋%d 文。午市、晚市会消耗面粉。"%pay

func request():
	return REQUESTS[state.sent%REQUESTS.size()]

func sealed():
	return state.event=="山道积雪" and state.cleared!=state.day

func deliver():
	if sealed():return "山路积雪，先去岁时页协助清雪。"
	if state.sent_day==state.day:return "今日已交付，明早再来。"
	var r=request()
	if not has_all(r[2]):return "物资未备齐，暂不扣除。"
	transfer(r[2],-1)
	state.sent_day=state.day
	var pay=r[3]+int(state.rank_points>=20)*8
	account.coins+=pay
	state.sent+=1
	state.rank_points+=4
	log_entry("替%s备妥物资，声望 +4，酬金 %d 文。"%[r[0],pay])
	return "唐门收到了物资　＋%d 文，声望 ＋4。"%pay

func aid():
	if state.help_day==state.day:return "今天已经帮过忙了。"
	if state.event=="山道积雪":
		state.cleared=state.day
		state.help_day=state.day
		state.rank_points+=1
		log_entry("合力扫清山道积雪，唐门声望 +1。")
		return "北山道已通。"
	if not state.event in FESTIVALS:return "今日无特别委托。"
	var r=FESTIVALS[state.event]
	if not has_all(r[0]):return "所需物资还没备齐。"
	transfer(r[0],-1)
	transfer(r[3],1)
	account.coins+=r[2]
	state.help_day=state.day
	state.errands+=1
	log_entry("%s，得 %d 文和谢礼。"%[r[1],r[2]])
	return "街坊谢过你了，谢礼已入仓。"

func forage(key):
	if state.collected.has(key):return "此处今日已采过，明日再来。"
	var finds={"field":{"小麦":2},"well":{"药草":1},"shore":{"石料":3},"hill":{"木材":3,"药草":1},"summit":{"灵芝":1}}
	if not finds.has(key):return ""
	state.collected[key]=true
	transfer(finds[key],1)
	return "已入仓　"+format_items(finds[key])

static func format_items(items):
	var names=[]
	for k in items:names.append("%s ×%d"%[k,items[k]])
	return "　".join(names)
