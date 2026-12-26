extends SceneTree

# Exercises household state in memory only. Never opens a character save.
const Ledger=preload("res://living/economy.gd")
const Almanac=preload("res://almanac.gd")
const Farm=preload("res://living/garden/farm.gd")
var failures:=0
var checks:=0

func check(value,context):
	checks+=1
	if not value:
		failures+=1
		printerr("FAIL ",context)

func _initialize():
	var profile={"coins":0,"stage":2,"seen":["home","bridge"],"legacy":34}
	var time=Almanac.new()
	var e=Ledger.new()
	e.bind(profile,time)
	check(profile.stage==2 and profile.seen.size()==2 and profile.legacy==34,"old save migration")
	check(e.crops.size()==54,"varieties")
	var items=e.crops.keys()
	e.state.stock.clear()
	for crop in items:
		var q=e.price(crop)
		var prior=profile.coins
		e.add(crop,4)
		e.sell(crop,1)
		check(e.count(crop)==3 and profile.coins==prior+q,crop+" sell one")
		e.sell(crop,0)
		e.sell(crop,-2)
		e.sell(crop,4)
		check(e.count(crop)==3 and profile.coins==prior+q,crop+" block invalid amounts")
		e.sell(crop,3)
		check(e.count(crop)==0 and profile.coins==prior+q*4,crop+" sell rest")
		check(e.price(crop)==q,crop+" stable price")
		e.add(crop,2)
		var number=e.count(crop)
		var recipe=e.recipe_for(crop)
		if recipe<0 and not crop in ["桑叶","玉米"]:
			var use=e.product_for(crop)
			var count=e.count(use)
			e.use_crop(crop)
			check(e.count(crop)==number-2 and e.count(use)==count+1,crop+" transform")
		else:
			check(recipe>=0 or crop in ["桑叶","玉米"],crop+" material")
	e.state.stock={"小麦":4}
	e.work(0)
	check(e.count("小麦")==2 and e.count("面粉")==2,"milling")
	e.supply()
	check(e.state.pantry==1 and e.count("面粉")==1,"tavern order")
	time.restore(182*1440+680)
	e.sync()
	check(e.state.pantry==0 and e.state.served==3,"noon customers")
	e.sync()
	check(e.state.served==3,"no double sale")
	var sample=JSON.parse_string(JSON.stringify(profile))
	e.bind(sample,time)
	check(e.count("小麦")==2 and e.count("面粉")==1 and e.state.served==3,"reload")
	e.state.stock={"药草":4,"小麦":2}
	e.deliver()
	e.deliver()
	check(e.state.rank_points==4 and e.count("小麦")==1,"single daily job")
	for day in [183,184,191,200,281,321]:
		time.restore(day*1440+420)
		e.sync()
		check(e.state.day==day and e.state.event in Ledger.NOTES,"calendar day "+str(day))
		check(e.count("小麦")==1 and e.count("药草")==2,"saved materials never auto-consumed")
		check(e.price("小麦")==5,"direct sale ignores market demand")
		var state=JSON.parse_string(JSON.stringify(e.state))
		var capital=sample.coins
		e.aid()
		var now=sample.coins
		e.aid()
		check(sample.coins==now and capital<=now and e.state.day==int(state.day),"event payment at most once")
	time.preview=359*1440+480
	time.refresh()
	e.sync()
	check(e.state.day==321,"time preview isolation")
	print("ECONOMY checks=",checks," failures=",failures)
	quit(1 if failures else 0)
