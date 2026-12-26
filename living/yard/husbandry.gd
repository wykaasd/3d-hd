extends RefCounted
## All changes are made against the current character's household.
## Food is consumed when given, so unattended nights never spend money.
const SITES=20
const BOOK={
	"鸡舍":{"price":12,"item":"鸡蛋","caption":"散养花鸡","feed":1},
	"鸭塘":{"price":18,"item":"鸭蛋","caption":"白羽水鸭","feed":1},
	"牛棚":{"price":50,"item":"牛乳","caption":"山间乳牛","feed":2},
	"蚕房":{"price":24,"item":"蚕茧","caption":"桑叶家蚕","feed":1},
	"石灯":{"price":5,"caption":"入夜点灯，照亮院子。"},
	"紫藤架":{"price":10,"caption":"细藤垂花，搭架乘凉。"},
	"红枫":{"price":7,"caption":"霜色渐深，秋叶正红。"},
	"荷池":{"price":8,"caption":"水面清浅，石畔种莲。"}
}
const FEED_PRICE=8
const CORN=["玉米","小麦"]
const MULBERRY=["桑叶"]

static func building(kind:String,site:int)->Dictionary:
	return {"kind":kind,"site":site,"level":1,"fed":0}

static func ensure(life:Dictionary):
	if not life.get("stock") is Dictionary:life.stock={}
	if not life.get("yard") is Dictionary:life.yard={}
	var yard=life.yard
	if not yard.get("plots") is Array:
		var hen=building("鸡舍",7)
		hen.fed=1
		yard.plots=[hen,building("红枫",0),building("荷池",9),building("石灯",16),building("紫藤架",13)]
		yard.last=-1
		yard.report={}
	else:
		# Keep only the first valid entry in each occupied square after
		# reloading a JSON save. JSON numbers arrive as floating point.
		var used={}
		var valid=[]
		for p in yard.plots:
			if not p is Dictionary or not BOOK.has(p.get("kind","")):continue
			var index=int(p.get("site",-1))
			if index<0 or index>=SITES or used.has(index):continue
			used[index]=true
			p.site=index
			p.level=clampi(int(p.get("level",1)),1,3)
			p.fed=clampi(int(p.get("fed",0)),0,p.level)
			valid.append(p)
		yard.plots=valid
		yard.last=int(yard.get("last",-1))
		if not yard.get("report") is Dictionary:yard.report={}
	return yard

static func at(yard:Dictionary,index:int):
	for plot in yard.plots:
		if int(plot.site)==index:return plot
	return null

static func husbandry(plot):
	return plot!=null and BOOK[plot.kind].has("item")

static func income(plot):
	return int(plot.fed) if husbandry(plot) else 0

static func advance(life:Dictionary,day:int,_rain:bool):
	# A saved clock can be revisited by loading the same character. Only
	# process once per day and never produce items before the first visit.
	if not life.get("yard") is Dictionary or not life.yard.get("plots") is Array:return
	var yard=ensure(life)
	if day<=int(yard.last):return
	yard.last=day
	yard.report={}
	for plot in yard.plots:
		if not husbandry(plot):continue
		var count=clampi(income(plot),0,int(plot.level))
		if count>0:
			var key=BOOK[plot.kind].item
			life.stock[key]=int(life.stock.get(key,0))+count
			yard.report[key]=int(yard.report.get(key,0))+count
		plot.fed=0

static func recipe(plot):
	return MULBERRY if plot.kind=="蚕房" else CORN

static func feed_plan(plot,stock:Dictionary):
	var servings=int(plot.level)-income(plot)
	var lack=servings*int(BOOK[plot.kind].feed)
	var use={}
	for k in recipe(plot):
		var have=mini(lack,int(stock.get(k,0)))
		if have>0:
			use[k]=have
			lack-=have
	return {"use":use,"cost":lack*FEED_PRICE}

static func upgrade_cost(plot):
	return ceili(BOOK[plot.kind].price*(.75+.25*int(plot.level)))

static func feed(profile:Dictionary,plot:Dictionary)->String:
	var bill=feed_plan(plot,profile.life.stock)
	if int(plot.fed)==int(plot.level):return "今日已喂过"
	if bill.cost>profile.coins:return "饲粮不够，再备 %d 文可补齐"%[bill.cost-int(profile.coins)]
	for k in bill.use:profile.life.stock[k]=int(profile.life.stock[k])-bill.use[k]
	profile.coins=int(profile.coins)-bill.cost
	plot.fed=int(plot.level)
	return ""

static func upgrade(profile:Dictionary,plot:Dictionary)->String:
	if int(plot.level)>=3:return "已扩建至三阶"
	var price=upgrade_cost(plot)
	if profile.coins<price:return "还缺 %d 文"%(price-int(profile.coins))
	profile.coins=int(profile.coins)-price
	plot.level=int(plot.level)+1
	return ""

static func place(profile:Dictionary,kind:String,index:int)->String:
	if index<0 or index>=SITES or not BOOK.has(kind):return "请选择院内空地"
	var yard=profile.life.yard
	if at(yard,index)!=null:return "这里已有布置，请换一处空地"
	var price=int(BOOK[kind].price)
	if profile.coins<price:return "还缺 %d 文"%(price-int(profile.coins))
	profile.coins=int(profile.coins)-price
	yard.plots.append(building(kind,index))
	return ""

static func relocate(yard:Dictionary,plot:Dictionary,index:int)->String:
	if index<0 or index>=SITES:return "请选院内位置"
	var neighbor=at(yard,index)
	if neighbor!=null:neighbor.site=int(plot.site)
	plot.site=index
	return ""
