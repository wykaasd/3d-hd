extends SceneTree
# Run via godot --path . --script res://living/garden/tests/field.gd
const Farm=preload("res://living/garden/farm.gd")
const Plot=preload("res://living/garden/scenery/crops.gd")
var profile={coins=0,life={stock={},farm={},event="",rank_points=0}}
var selling=false
var writes=0
var exited=false
var world_time=Calendar.new()
var count=0
var failures=0
var scene
class Calendar:
	var day=182
	var season=2
	var month=6
	var air=Vector4.ZERO
	var darkness=0.
	var twilight=0.
	var winter=0.
	var spring=0.
	var summer=0.
	var snow=0.
	var weather=0
	const MONTHS=["初春","仲春","暮春","初夏","仲夏","暮夏","初秋","仲秋","暮秋"]
	const WEATHER=["晴","雨"]
	func time_text():return "辰时  07:40"

func life_changed():writes+=1
func life_close_garden(_ledger=false):exited=true
func life_sell_panel():selling=true
func life_selling():return selling
func life_advance(_days):
	Farm.advance(profile.life,world_time.day,world_time.air.z>.2)
	world_time.day+=1

func _initialize():
	test.call_deferred()

func verify(ok:bool,label:String):
	count+=1
	if not ok:
		printerr("FAIL garden ",label)
		failures+=1

func rules():
	var farm=Farm.new()
	Farm.advance(profile.life,181,false)
	farm.bind(self)
	var data=Farm.prices()
	verify(data.size()==54,"54 kinds of crops")
	var plant=Plot.new()
	for k in 54:
		var row=Farm.VARIETIES[k]
		var field=[6,0,12][row[5]]
		var b=farm.beds[field]
		world_time.season=0 if row[4]=="四季" else Farm.SEASONS.find(row[4][0])
		b.crop=-1
		b.grade=0
		b.age=0
		b.loose=false
		b.fertility=5
		b.previous=-1
		farm.data.current=k
		if k>=Farm.RARE:
			verify(not farm.can_buy(k),"locked "+row[0])
			profile.life.event="商队入镇"
			verify(farm.can_buy(k),"event "+row[0])
			profile.life.event=""
			profile.life.rank_points=12
			verify(farm.can_buy(k),"reputation "+row[0])
		profile.coins=row[2]
		var seed_before=farm.data.seeds[k]
		farm.buy(k)
		profile.life.rank_points=0
		verify(profile.coins==0 and farm.data.seeds[k]==seed_before+1,"buy "+row[0])
		verify(farm.act(field,"sow")=="" and b.wet,"one click "+row[0])
		var prev_day=world_time.day
		for j in row[1]:
			Farm.advance(profile.life,world_time.day,true)
			Farm.advance(profile.life,world_time.day,true)
			verify(b.age==j+1,"day settlement "+row[0])
			world_time.day+=1
		verify(farm.ready(field) and world_time.day-prev_day==row[1],"maturity "+row[0])
		verify(farm.act(field,"harvest")=="" and profile.life.stock[row[0]]>=1 and profile.life.last_crop==row[0],"stock "+row[0])
		profile.life.stock[row[0]]=4
		for z in 2:farm.breed(k)
		verify(profile.life.stock[row[0]]==0 and farm.data.grades[k]==2,"selection "+row[0])
		for j in 4:
			plant.setup(k,j,field)
			verify(plant.get_child(0).mesh.get_surface_count()==1,"mesh "+row[0])
	plant.free()
	profile=JSON.parse_string(JSON.stringify(profile))
	farm.bind(self)
	verify(farm.data.grades[45]==2 and farm.data.current==53,"save and restore")
	farm.beds[6].crop=-1
	farm.data.current=1
	verify(farm.act(6,"sow")!="","rice needs paddy")
	world_time.season=3
	verify(farm.act(12,"sow")!="","rice closed during winter")
	profile={coins=0,life={stock={},farm={},event="",rank_points=0}}
	world_time=Calendar.new()

func snap(name):
	if DisplayServer.get_name()=="headless":return
	for j in 4:await RenderingServer.frame_post_draw
	var path=OS.get_environment("RESULTS")
	if path!="":
		scene.get_viewport().get_texture().get_image().save_png(path.path_join(name+".png"))

func click(at:Vector2):
	var ev=InputEventMouseButton.new()
	ev.position=at
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	scene._input(ev)

func settle():
	for j in 180:
		scene._process(1./60.)
		if scene.busy==0 and not scene.moving and scene.curtains==0:return
	verify(false,"settle")

func test():
	rules()
	var box=SubViewportContainer.new()
	root.add_child(box)
	box.size=Vector2(1280,720)
	var view=SubViewport.new()
	view.own_world_3d=true
	view.size=Vector2i(1280,720)
	box.add_child(view)
	scene=load("res://living/garden/garden.gd").new()
	scene.game=self
	scene.silent=DisplayServer.get_name()=="headless"
	view.add_child(scene)
	await process_frame
	await snap("fields")
	scene.set_process(false)
	verify(scene.state.current==9,"starter seed")
	var farmer=scene.hero
	verify(farmer._actor.figure is Sprite3D and farmer._actor.number==132,"field shares the pixel hero")
	for verb in ["till","water","fill","sow","harvest"]:
		farmer.play_action(verb)
		farmer._refresh(.24)
		var item=farmer._tools[verb]
		verify(item.visible and item.mesh.get_surface_count()==1,"held mesh "+verb)
		verify(item.position.distance_to(farmer.Props.grip(farmer._actor,".R"))<.001,"palm attachment "+verb)
		farmer._refresh(.23)
		verify(not item.visible and farmer._action=="","release "+verb)
	var pt=scene.projected(scene.at(2)+Vector3.UP*.14)
	verify(scene.pick_at(pt)==2,"pick")
	click(pt)
	settle()
	verify(profile.life.stock.get("小麦",0)>0,"harvest")
	click(pt)
	settle()
	verify(scene.state.beds[2].wet and scene.state.beds[2].crop==9,"sow")
	scene.button("sleep")
	settle()
	verify(scene.state.beds[2].age==1,"grow once")
	scene.button("well")
	scene.button("sleep")
	settle()
	verify(scene.state.ready(2),"grow twice")
	var key=InputEventKey.new()
	key.keycode=KEY_V
	key.pressed=true
	scene._input(key)
	click(pt)
	verify(selling and scene.state.ready(2) and not scene.moving,"no input while selling")
	selling=false
	scene.button("shop")
	scene.notice=""
	await snap("market")
	scene.button("page5")
	await snap("rare")
	scene.button("help")
	await snap("help")
	scene.button("close")
	for j in 18:
		var crop=[36,51,20,23,24,25,38,42,18,1,3,2,0,32,27,8,50,52][j]
		scene.state.beds[j].crop=crop
		scene.state.beds[j].age=Farm.VARIETIES[crop][1]
		scene.state.beds[j].loose=true
		scene.patch.refresh(j)
	await snap("harvest")
	scene.button("back")
	verify(writes>2 and exited,"autosave and exit")
	print("Garden checks ",count," failed ",failures)
	box.queue_free()
	await create_timer(.15).timeout
	quit(1 if failures else 0)
