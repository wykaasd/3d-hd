extends SceneTree
# godot --headless --path . --script res://living/yard/tests/verify.gd
# The optional YARDCHECK directory receives reference frames in graphical runs.
var world_time={"day":182,"minute":466,"darkness":0.,"season":2,"air":Vector4.ZERO}
var profile={"life":{"stock":{"小麦":6,"玉米":2,"桑叶":1},"yard":{}},"coins":1000}
var yard
var saves=0
var checks=0
var errors=0
var opted_out=false
var back=false
func _initialize():
	test.call_deferred()
func life_advance(days):
	for j in days:
		yard.advance(profile.life,world_time.day,false)
		world_time.day+=1
	life_changed()
func life_changed():
	saves+=1
func life_close_garden(book=false):
	opted_out=true
	back=book
func ok(condition,label):
	checks+=1
	if not condition:
		errors+=1
		print("FAIL ",label)

func snap(title):
	if DisplayServer.get_name()=="headless" or not OS.has_environment("YARDCHECK"):return
	for i in 4:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("YARDCHECK")+"/"+title+".png")
func test():
	yard=load("res://living/yard/yard.gd").new()
	yard.game=self
	root.add_child(yard)
	await process_frame
	await snap("first")
	var f=load("res://living/yard/husbandry.gd")
	var l=profile.life
	ok(f.at(l.yard,7).kind=="鸡舍","starter hen")
	for i in 20:
		var scr=yard.scene.cam.unproject_position(yard.scene.site(i))
		ok(yard.target(scr)==i,"space "+str(i)+" "+str(scr))
	yard.press("rest")
	ok(l.stock.get("鸡蛋")==1,"free egg")
	yard.advance(l,182,false)
	ok(l.stock.get("鸡蛋")==1,"no repeated production")
	yard.press("upgrade")
	yard.press("feed")
	ok(f.at(l.yard,7).level==2 and f.at(l.yard,7).fed==2 and l.stock["玉米"]==0,"hens ate")
	yard.press("鸭塘")
	yard.click_site(8)
	yard.press("feed")
	yard.press("牛棚")
	yard.click_site(6)
	yard.press("feed")
	yard.press("蚕房")
	yard.click_site(3)
	yard.press("feed")
	await snap("furnished")
	yard.press("rest")
	ok(l.stock.get("鸡蛋")==3 and l.stock.get("蚕茧")==1 and l.stock.get("牛乳")==1 and l.stock.get("鸭蛋")==1,"all produce")
	yard.press("move")
	yard.click_site(7)
	ok(f.at(l.yard,3).kind=="鸡舍" and f.at(l.yard,7).kind=="蚕房","swap")
	profile.coins=0
	yard.press("feed")
	ok(f.at(l.yard,7).fed==0 and profile.coins==0,"insufficient food")
	yard.press("rest")
	ok(l.stock.get("鸡蛋")==3 and l.stock.get("蚕茧")==1,"no unfed extra")
	yard.press("move")
	yard.click_site(11)
	yard.press("remove")
	yard.press("remove")
	ok(f.at(l.yard,11)==null,"remove")
	yard.press("鸡舍")
	yard.click_site(11)
	ok(f.at(l.yard,11)==null,"insufficient funds")
	profile.coins=100
	yard.press("鸡舍")
	yard.click_site(8)
	ok(profile.coins==100,"occupied")
	yard.click_site(11)
	ok(profile.coins==88,"free site")
	world_time.darkness=.96
	world_time.minute=1300
	yard.scene.light(world_time)
	await snap("night")
	var saved=JSON.parse_string(JSON.stringify(profile))
	var parsed=f.ensure(saved.life)
	ok(f.at(parsed,11).level==1 and f.at(parsed,11).fed==0,"JSON load")
	saved.life.stock={}
	var hen=f.at(parsed,11)
	ok(f.feed(saved,hen)=="" and saved.coins==80,"buy missing food")
	saved.life.yard.plots.append(hen.duplicate())
	saved.life.yard.plots.append({"kind":"红枫","site":-3})
	f.ensure(saved.life)
	ok(saved.life.yard.plots.size()==l.yard.plots.size(),"reject overlapping plots")
	for j in 2:ok(f.upgrade(saved,hen)=="","upgrade")
	ok(f.upgrade(saved,hen)!="" and hen.level==3,"upgrade capped")
	saved.life.stock={"玉米":1,"小麦":1}
	ok(f.feed(saved,hen)=="" and hen.fed==3 and saved.life.stock["小麦"]==0,"top up after upgrade")
	yard.advance(saved.life,world_time.day,true)
	ok(saved.life.stock["鸡蛋"]==3,"upgraded pen produces once per animal")
	yard.advance(saved.life,world_time.day,true)
	ok(saved.life.stock["鸡蛋"]==3,"duplicate day guard after load")
	ok(saves>10,"mutations saved")
	yard.press("book")
	ok(opted_out and back,"return")
	print("YARD TEST ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
