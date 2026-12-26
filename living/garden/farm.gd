extends RefCounted

# IDs are saved; append new varieties without reordering existing rows.
# name, growing days, seed, base market price, sowing seasons, plot, shape, pigment
const VARIETIES=[
	["小麦",3,2,5,"春秋冬",0,"穗","f3bd54"],
	["水稻",4,2,6,"春夏秋",2,"穗","f6d06a"],
	["黄豆",3,2,5,"春夏秋",0,"荚","c6d565"],
	["玉米",4,2,6,"春夏秋",0,"玉","f4b53e"],
	["高粱",5,3,9,"夏秋",0,"穗","b84d35"],
	["小米",4,3,8,"春夏",0,"穗","e8a749"],
	["荞麦",4,3,8,"春秋",1,"穗","fff4d4"],
	["绿豆",3,2,6,"夏秋",0,"荚","65b542"],
	["红豆",4,2,7,"春夏",0,"荚","d2533c"],

	["小青菜",2,1,3,"四季",0,"菜","84c947"],
	["菠菜",2,1,4,"春秋冬",0,"叶","438d3d"],
	["生菜",3,2,5,"春秋",0,"菜","b5d948"],
	["紫苏",3,2,6,"春夏",0,"叶","a04f81"],
	["香葱",2,1,3,"四季",0,"葱","85b952"],
	["芹菜",3,2,5,"秋冬",0,"葱","61b559"],
	["韭菜",2,2,5,"春夏秋",0,"葱","538840"],
	["大白菜",4,3,7,"秋冬",0,"菜","dfeaaf"],
	["芥菜",3,2,5,"春秋冬",0,"叶","89b739"],

	["南瓜",5,4,10,"夏秋",0,"瓜","f48323"],
	["西瓜",6,4,11,"夏",0,"瓜","548931"],
	["冬瓜",5,3,8,"夏秋",0,"瓜","89bb84"],
	["黄瓜",3,2,6,"春夏",0,"藤","508849"],
	["丝瓜",4,2,6,"夏秋",0,"藤","a4c655"],
	["葡萄",6,4,10,"夏秋",1,"葡","84508a"],
	["茄子",4,3,8,"春夏秋",0,"果","71377e"],
	["辣椒",3,2,6,"夏秋",0,"果","e64823"],
	["草莓",4,3,8,"春冬",0,"果","f04b4c"],

	["白萝卜",3,1,5,"四季",0,"根","fff6dc"],
	["胡萝卜",3,2,6,"春秋冬",0,"根","f78c31"],
	["土豆",4,2,7,"春秋",0,"根","d59c51"],
	["红薯",4,2,7,"夏秋",0,"根","c54c55"],
	["芋头",4,3,8,"春夏秋",2,"叶","6e9645"],
	["莲藕",5,4,10,"夏秋",2,"莲","ffb8c1"],
	["荸荠",4,3,8,"夏秋冬",2,"葱","8bc364"],
	["生姜",5,3,9,"春夏",0,"根","dbad4e"],
	["大蒜",3,2,5,"春秋冬",0,"葱","7fba58"],

	["茶叶",5,3,9,"春夏秋",1,"木","bde66d"],
	["桑叶",3,2,5,"春夏秋",0,"木","81c847"],
	["棉花",5,3,8,"夏秋",0,"棉","fff1dd"],
	["油菜",3,2,6,"春冬",0,"花","ffdb3d"],
	["芝麻",4,3,8,"夏秋",0,"花","fff6cf"],
	["花生",4,3,8,"春夏",0,"荚","eba247"],
	["靛蓝",4,3,8,"春夏秋",0,"花","687dcb"],
	["甘蔗",6,4,12,"夏秋",2,"葱","b7857e"],
	["蚕豆",3,2,6,"春冬",0,"荚","84c243"],

	["药草",3,3,8,"四季",1,"叶","82ba40"],
	["菊花",4,3,8,"夏秋",0,"花","f4b033"],
	["薄荷",2,2,5,"春夏",0,"叶","76cda4"],
	["金银花",5,4,11,"春夏",1,"花","ffe592"],
	["枸杞",5,4,12,"秋冬",1,"果","ed4821"],
	["当归",4,3,9,"春秋冬",1,"根","eccba1"],
	["灵芝",7,8,24,"夏秋",1,"芝","bb5726"],
	["雪莲",7,8,25,"冬春",1,"莲","cdedff"],
	["紫参",6,8,22,"春秋",1,"根","a47cbc"],
]
const SECTIONS=["五谷","叶菜","瓜果","根茎","农桑","药圃"]
const PLOTS=["各地","山地","水田"]
const COUNT=18
const CAP=12
const RARE=51
const SEASONS="春夏秋冬"
var game
var life:Dictionary
var data:Dictionary
var beds:Array
var rain_today=false
var day=0
var current:int:
	get:return data.current
var water:int:
	get:return data.water
var coins:int:
	get:return int(game.profile.coins)

static func prices()->Dictionary:
	var result={}
	for row in VARIETIES:result[row[0]]=row[3]
	return result

static func _blank()->Dictionary:
	return {loose=true,crop=-1,age=0,wet=false,pest=false,fertility=3,previous=-1,grade=0}

static func _initial()->Dictionary:
	var seeds=[]
	var grades=[]
	for i in VARIETIES.size():
		seeds.append(0 if i>=RARE else (4 if i in [0,1,2,3,9,36,37,38,45] else 1))
		grades.append(0)
	var farm={version=1,water=CAP,current=9,seeds=seeds,grades=grades,beds=[],harvested=0,compost=4,last_day=-1}
	for i in COUNT:
		var b=_blank()
		b.loose=i not in [8,14,17]
		farm.beds.append(b)
	# Starter beds give a first harvest and show the three types of terrain.
	for item in [[0,36,3],[1,45,2],[2,0,3],[3,0,3],[4,25,2],[5,20,5],[6,9,2],[7,27,2],[10,2,3],[11,3,4],[12,1,2],[13,32,5]]:
		var b=farm.beds[item[0]]
		b.crop=item[1]
		b.age=item[2]
	return farm

static func _normalize(f:Dictionary):
	for k in ["current","water","harvested","compost","last_day"]:f[k]=int(f[k])
	for k in ["seeds","grades"]:
		while f[k].size()<VARIETIES.size():f[k].append(0)
		for i in f[k].size():f[k][i]=int(f[k][i])
	for b in f.beds:
		for k in ["crop","age","fertility","previous","grade"]:b[k]=int(b[k])

func bind(host):
	game=host
	life=game.profile.life
	if life.get("farm",{}).get("version",0)!=1:life.farm=_initial()
	data=life.farm
	_normalize(data)
	beds=data.beds
	sync()

func sync():
	day=int(game.world_time.day)
	rain_today=game.world_time.air.z>.2 or life.get("event","")=="河汛"
	if rain_today:
		for b in beds:b.wet=true

static func advance(world:Dictionary,today:int,rain:bool):
	# This can be called from the town, before the farm scene has ever existed.
	var f=world.get("farm",{})
	if not f is Dictionary or f.get("version",0)!=1 or int(f.last_day)>=today:return
	_normalize(f)
	f.last_day=today
	for i in COUNT:
		var b=f.beds[i]
		var wet=b.wet or rain
		b.wet=false
		if b.crop<0:
			if b.loose and today%3==2:b.fertility=mini(5,b.fertility+1)
			continue
		if b.age>=VARIETIES[b.crop][1] or not wet:continue
		b.age+=1
		# Long-season crops are vulnerable to pests; rotation and seed grade help.
		if b.age<VARIETIES[b.crop][1] and b.age>=2 and b.grade<2 and not b.pest:
			var risk=12 if b.fertility<2 else 3
			if b.grade==1:risk=1
			b.pest=posmod(today*37+i*67+b.crop*19,100)<risk
		if VARIETIES[b.crop][5]==2 and b.age%2==1:b.wet=true

static func soil(i:int)->int:
	return 1 if i<6 else (2 if i>=12 else 0)

func season_ok(k:int)->bool:
	var times=VARIETIES[k][4]
	return times=="四季" or SEASONS[game.world_time.season] in times

func can_buy(k:int)->bool:
	return k<RARE or life.get("event","")=="商队入镇" or int(life.get("rank_points",0))>=12

func buy(k:int)->String:
	if not can_buy(k):return "商队入镇或唐门声望满 12 时，才能买这些稀种"
	var row=VARIETIES[k]
	if coins<row[2]:return "铜钱不足，按 V 卖掉多余的收成"
	game.profile.coins=coins-row[2]
	data.seeds[k]+=1
	data.current=k
	return row[0]+"种子 +1"

func breed(k:int)->String:
	var row=VARIETIES[k]
	var held=int(life.stock.get(row[0],0))
	if held<2:return "留种需要 2 份同种收成"
	life.stock[row[0]]=held-2
	data.seeds[k]+=3
	data.current=k
	data.grades[k]=mini(2,data.grades[k]+1)
	return row[0]+"种子 +3　"+["常种","良种 · 少虫害","优种 · 防虫增产"][data.grades[k]]

func ready(i:int)->bool:
	var b=beds[i]
	return b.crop>=0 and b.age>=VARIETIES[b.crop][1]

func stage(i:int)->int:
	var b=beds[i]
	if b.crop<0 or b.age==0:return 0
	if ready(i):return 3
	return 1 if b.age*2<VARIETIES[b.crop][1] else 2

func task(i:int)->String:
	if i==-2:return "fill"
	if i==-3:return "sleep"
	if i<0 or i>=COUNT:return ""
	var b=beds[i]
	if b.crop<0:return "sow"
	if ready(i):return "harvest"
	if not b.wet:return "water"
	if b.pest:return "weed"
	return "wait"

func sow_issue(i:int)->String:
	var row=VARIETIES[current]
	if row[5]!=0 and soil(i)!=row[5]:return row[0]+"只能种在"+PLOTS[row[5]]
	if not season_ok(current):return "适播季节　"+row[4]
	if data.seeds[current]<1:return "种子用完了，按 B 买种或留种"
	return ""

func harvest_count(i:int)->int:
	var b=beds[i]
	return 1+int(b.fertility>=4 and not b.pest)+int(b.grade==2)

func act(i:int,action:String)->String:
	if action=="fill":
		if water>=CAP:return "水壶已满"
		data.water=CAP
		return ""
	if i<0 or i>=COUNT:return "先走到田边"
	var b=beds[i]
	if action=="feed":
		if not b.loose:return "先播种再施肥"
		if b.fertility>=5:return "地力已满"
		if data.compost<=0:return "每次采收可得一份堆肥"
		b.fertility=mini(5,b.fertility+2)
		data.compost-=1
		return ""
	if task(i)!=action:return "这格田已经打理过了"
	match action:
		"sow":
			var problem=sow_issue(i)
			if problem:return problem
			data.seeds[current]-=1
			b.crop=current
			b.loose=true
			if not b.wet:
				if water<=0:data.water=CAP
				data.water-=1
				b.wet=true
			b.pest=false
			b.age=0
			b.grade=data.grades[current]
			if b.previous==current:b.fertility=maxi(0,b.fertility-1)
			elif b.previous>=0:b.fertility=mini(5,b.fertility+1)
		"weed":b.pest=false
		"water":
			if water<=0:data.water=CAP
			data.water-=1
			b.wet=true
		"harvest":
			var amount=harvest_count(i)
			var name=VARIETIES[b.crop][0]
			life.stock[name]=int(life.stock.get(name,0))+amount
			life.last_crop=name
			data.harvested+=amount
			data.compost+=1
			b.pest=false
			b.previous=b.crop
			b.fertility=clampi(b.fertility+(1 if VARIETIES[b.crop][6]=="荚" else -1),0,5)
			b.crop=-1
			b.age=0
			b.grade=0
		_:return "已浇好水，歇到明天再看吧"
	return ""

func count_tasks(verb:String)->int:
	var n=0
	for i in COUNT:
		if task(i)==verb:n+=1
	return n

func irrigate()->int:
	var n=0
	for i in COUNT:
		if task(i)=="water":
			act(i,"water")
			n+=1
	data.water=CAP
	return n
