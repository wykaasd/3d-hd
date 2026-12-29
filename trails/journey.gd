extends RefCounted
## The bookmark is saved only by looking, never by walking past a marker.
## Aim and azimuth are independent of the direction in which the player arrives.
const SITES := [
	{"key":"mill","title":"汲水台","place":"青溪村","point":Vector2(1.6,.7),
	"hint":"从溪桥西头往水车边走，竹篓旁有一小片木台。",
	"verse":"水轮舀起半溪晨光，屋檐下传来碗筷声。",
	"yaw":.075,"pitch":.537,"range":12.82,"aim":Vector3(2.68,.84,-.78)},
	{"key":"wind","title":"听风台","place":"秋收路","point":Vector2(35.65,-6.1),
	"hint":"在牛车西侧入麦田，沿石阶登台，再从东坡下去。",
	"verse":"纸帆迎风转过一圈，麦浪已经滚到了山脚。",
	"yaw":-.196,"pitch":.262,"range":13.36,"aim":Vector3(35.,3.43,-6.95)},
	{"key":"lily","title":"藕花汀","place":"秋收路","point":Vector2(56.3,11.78),
	"hint":"走到麦田南侧的石板路，过曲桥，循荷香向东。",
	"verse":"风从苇叶间穿过，水面漾开一圈碎金。",
	"yaw":.55,"pitch":.473,"range":13.36,"aim":Vector3(56.51,1.14,10.26)},
	{"key":"harbor","title":"回灯台","place":"清河埠","point":Vector2(182,79.78),
	"hint":"出清河镇南门，任拣一座码头，往灯下的罗盘走。",
	"verse":"末班船解了缆，岸上还为归人留着灯。",
	"yaw":-.024,"pitch":.331,"range":21.6,"aim":Vector3(182.,1.94,76.7)},
	{"key":"cliff","title":"悬霞石","place":"落霞岭","point":Vector2(201,-163.),
	"hint":"在断桥前转身向西，沿红枫下的土路绕上石崖。",
	"verse":"断桥悬在铜环里。云过山口，旧路又现了出来。",
	"yaw":-.752,"pitch":.314,"range":18.65,"aim":Vector3(201.94,32.52,-165.15)},
]
var current:=-1
var viewing:=false
var amount:=0.
var bookmark:=-1
var wander_to:=-1
var selected:=0

func count(game) -> int:
	var n:=0
	for site in SITES:
		if ("scenery_"+site.key) in game.profile.seen:n+=1
	return n

func nearest(p:Vector2,radius:=INF) -> int:
	var best:float=radius*radius
	var index:=-1
	for i in SITES.size():
		var d:=p.distance_squared_to(SITES[i].point)
		if d<=best:
			best=d
			index=i
	return index

func here(game) -> int:
	if game.shop.visible or game.overview:return -1
	var i:=nearest(game.hero.here(),1.13)
	# Do not offer the water-wheel prompt on the story bridge.
	if i==0 and (game.hero.position.x<=.25 or game.hero.position.z>1.22):return -1
	return i

func prompt(game) -> String:
	if viewing:return "收起画卷"
	var i:=here(game)
	return "观景 · "+SITES[i].title if i>=0 else ""

func toggle(game) -> bool:
	if viewing:
		viewing=false
		return true
	var at:=here(game)
	if at<0:return false
	current=at
	viewing=true
	wander_to=-1
	var site:Dictionary=SITES[at]
	game.ridge.looking=false
	game.hero.route.clear()
	game.hero.face_towards(site.aim)
	game.sound("paper")
	var key:String="scenery_"+site.key
	if game.world_time.preview<0. and key not in game.profile.seen:
		game.profile.seen.append(key)
		bookmark=at
		game.save_game()
	return true

func cancel(immediate:=false) -> void:
	viewing=false
	if immediate:amount=0.

func advance(game,delta:float,snap:bool) -> float:
	if game.overview or game.shop.visible or game.dialogue.speaker or game.ridge.looking:
		cancel(true)
	if viewing and here(game)!=current:cancel(true)
	if wander_to>=0 and game.hero.route.is_empty():
		if here(game)==wander_to and not viewing:
			game.notice("已到"+SITES[wander_to].title+"　按 E 观景")
		wander_to=-1
	var end:=1. if viewing else 0.
	amount=end if snap else move_toward(amount,end,delta*(.85 if viewing else 1.91))
	return smoothstep(0.,1.,amount)

func go(game) -> void:
	var site:Dictionary=SITES[selected]
	game.ui.show_panel("")
	if game.shop.visible:
		game.notice("先走出店门，再循路前往。")
		return
	game.overview=false
	game.ridge.looking=false
	cancel(true)
	if here(game)==selected:
		toggle(game)
		return
	if selected==4 and not game.on_ridge and game.world_time.preview<0 and game.economy.sealed():
		game.notice("北门积雪　按 L 打开岁时，协助清雪后通行")
		return
	game.hero.navigate(site.point)
	if game.hero.route.is_empty() or game.hero.route.back().distance_to(site.point)>.35:
		game.hero.route.clear()
		game.notice("此处走不通，先回到路上。")
		return
	wander_to=selected
	game.notice("前往"+site.title+"　方向键可随时接手")
