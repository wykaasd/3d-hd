extends RefCounted
## Stations share one walk graph. The first two columns of each entry are a
## stable speaker id (atlas row by index) and a point in city coordinates.
const PEOPLE=[
	["青娘",1582,152],["苗阿婆",1436,419],["冬瓜",1683,322],
	["卢掌柜",2028,151],["小砚",1905,333],["严先生",2109,599],
	["老铁",2510,152],["阿照",2332,407],["蒲师傅",2532,376],
	["卖鱼的桂婶",1711,640],["罗巡丁",1388,368],["杜伞翁",2052,961],
	["芸嫂",251,1370],["罗裁缝",420,1197],["许伯",420,1880],
	["秦班主",1090,1315],["阿弦",1270,1360],["范师傅",1020,1850],
	["孟船匠",1750,1375],["大顺",2060,1380],["阿橹",1880,1818],
	["乔姐",2610,1300],["周窑头",2480,1550],["陶老板",2560,1920]]
# Small errands arise from conversations. Delivery and return are both playable.
const RUNS=[
	["一条蓝腰带",[0,13,15,0],"绣错的鱼"],
	["戏单背面",[3,16,14,3],"手抄戏单"],
	["缺一只碗",[18,21,22,18],"带豁口的小碗"]]
const DESTS=[
	["问仙塔",568,399],["西市茶房",220,367],["月拱桥",688,794],["双鱼染坊",1582,278],
	["停云书局",2028,304],["铸钟巷",2504,371],["浣花里",420,1275],["听潮台",1150,1300],
	["灯桥夜市",1150,1760],["百舸坞",1950,1510],["青瓷坡",2530,1530],["窑下瓷行",2590,1925]]
# Lines prefixed with a tilde are Ahe's. A second visit has its own exchange.
const DAY=[
	["~青娘，我袖口上蹭了点染料，还洗得掉吗？","别搓！趁还湿着，快拿凉水冲一冲。"],
	["哎，脚下！","~我没碰着缸。","我说的是缸边那双鞋。刚洗净，可别踩着了。"],
	["~冬瓜，今儿你一个人看摊？","我都能看摊了，你还叫我冬瓜？叫声冬哥。","~冬哥。","哎！我姐吃饭去了，我替她看一会儿。"],
	["找书还是躲太阳？","~……能都占一点吗？","能。往里挪挪，给后头的也匀点阴凉。"],
	["~小砚，怎么写了满满一页的「免」？","免？先生让我写的是「兔」啊。","完了，右下角那一点，我全给漏了。"],
	["~先生，我没带书，能进去听一会儿吗？","进来吧。跟靠窗的孩子合看一本。"],
	["~伯伯，药锄的柄又松了，您能给修修吗？","我看看。这儿怎么缺了一块？","~我拿它撬过一回石板……您先别告诉我爹。","行。上回你爹拿它来修，也叫我别告诉你。"],
	["往旁边站站，小心火星。我头回拉风箱，燎掉了半条眉毛。","~您眉毛还好好的呀。","去年冬天的事了！"],
	["~蒲师傅，您铸的钟，哪口响得最远？","那口小的。等学堂散了，我敲给你听。"],
	["挑哪条？","~就那条红尾巴的。刚才还朝我吐泡呢。","眼力不错。早上才捞的，活蹦乱跳。"],
	["~大哥，去听潮台怎么走？","往西南走，过河就快到了。听见锣响就往那边拐。","~这会儿没锣啊。","那就是还没开戏。台口挂着一排灯笼，老远就瞧得见。"],
	["小兄弟，替我摁着这根伞骨。对，就这儿。","~好了没？","好了，慢慢松开。小心伞骨弹起来。"],
	["~芸嫂，这条帕子是您落的吗？","绣着两片竹叶？","~对！","是我的！刚才手一滑，让水冲走了。多谢你啊。"],
	["你把胳膊垂下，我瞧瞧。袖口都缩到手腕上头去了。","~还能放长点儿吗？娘说这身得穿到明年呢。"],
	["进门时脚抬高些，别踩门槛。","~鞋上没泥。","我刚刷了漆，沾到你鞋底就麻烦了。"],
	["会敲锣吗？","~敲几下？","得看台上的人什么时候亮相。你跟得上鼓点吗？","~……那我还是帮您搬锣吧。"],
	["你先别走。刚才我弹到这儿，你嘴里哼的什么？","~我娘淘米时老哼这个。","再哼一遍。我听听，能不能弹出来。"],
	["转一把？指到什么，我就拿糖给你画什么。","~那只耗子占了这么大一块，谁转得着龙啊？","要不你来试试？今儿还没人转到过龙。"],
	["锤子给我递一下。","~大的小的？","小的。我得把这枚钉子敲进去，大锤容易砸裂木板。"],
	["闪一闪，绳子吃上劲儿了。","这箱茶怕是进了水。刚才两个人都抬不动。"],
	["~阿橹，这就要走啦？","才回家一天，今晚又得开船。我还没敢跟我娘说呢。"],
	["看我拉坯，怎么连你也跟着屏住气了？","~我怕它歪了。","啧，你看。还真歪了。"],
	["~周师傅，糊啦！","窑里烧的是松柴，你闻不惯。","~我说的是红薯。","嘘。别把外头那几个小子招来。"],
	["挑得真准，这只最贵。","~我就想看看底。","底下画了只猫。给你拿只便宜的，那只猫画得更胖。"]]
const NIGHT=[
	["天一黑，客人就管这颜色叫墨黑。明早再来看，蓝得扎眼。","~您还不打烊？","等缸里那匹。迟一盏茶，颜色就过了。"],
	["我坐这儿看着晾布的竹竿呢。风一大，那绳子就响。"],
	["我刚出去玩了一会儿。你看见我姐了吗？","~你看，那边过来的是不是她？","快，问问我这布多少钱。"],
	["纸上落了一层灰，劳你轻轻吹一吹。","~呼。","哎哟。让你吹灯花，没让你把灯也吹了。"],
	["写了一晚上，手指头都僵了。","~先把笔搁下，搓搓手再写。"],
	["坐会儿吧。我在等我家那小子。他坐的那条船晚了。"],
	["打烊了。要是门闩坏了，另说。那玩意儿不能隔夜。"],
	["锤子搁下好半天了，耳朵里头还当当响。"],
	["听见没？尾音还在。","~好像停了。","闭上眼试试。"],
	["就这几条小的，回家给猫。它都蹲在桥头等我了。"],
	["前面是河，夜里看不清路，别走得太靠边。"],
	["你看灯影。油纸厚薄匀不匀，这会儿最好认。"],
	["谁家的褂子这么小……哎呀，我儿子那件。泡了一天，缩了！"],
	["灯芯再剪就没了。阿禾，替我记着，明早买灯芯。"],
	["池边那个白影子？我的衫子。白天捞猫的时候湿透了。","~猫呢？","衫子底下睡着呢。"],
	["散了散了。哎，你要听明儿那出，坐这儿，我给你说个头。"],
	["那边敲碗的是卖馄饨的。他一敲，我就知道该收最后一段了。"],
	["收摊啦。锅底刮下来这点糖皮，给。小心，粘牙。"],
	["一到夜里，岸上比船上还晃。","~您也晕船？","晕岸。睡两晚就好了。"],
	["他们在楼上喝呢。我先看一会儿绳子，潮退了得松一扣。"],
	["我说赶不及吃晚饭，我娘就追到码头，塞给我一包鸡蛋。"],
	["两盏灯都是给你照路的。我闭着眼也摸得着碗沿。"],
	["等里头再暗一层，咱就封窑。","~您一宿都不睡？","我打盹儿你可别跟东家说。"],
	["白天叠得高些招人看，夜里都得摊开。后院那只猫要出来了。"]]
const AGAIN=["这儿还剩一点，再冲一遍就成。","鞋在那边，这回可看仔细了。","在我姐跟前可别这么叫，她又要笑话我。","看的哪本？书签留里头就行。","你帮我看看，这一行还有哪个漏了点儿？","有不懂的地方，下了课再来问我。","下次要撬石板，上我这儿借铁钎去。","站我这边，火星溅不到。","轻点儿，里头还在上课。","我给你留着呢。","记住，先过河。","这回不用摁了，谢啦。","再往下漂一段，我可就够不着了。","里头还折着两寸，拆开来就够了。","慢点，漆还没干。","还真想搬啊？来，先试试那面小的。","就从你刚才哼的那儿接着来。","把当中那根针轻轻一拨就行。","就那把，木柄都磨亮了的。","当心脚，别踩绳圈。","我还是回去跟她说一声吧，省得她做了我的晚饭。","这只我留着自己使。","没糊。你瞧，就皮上黑了这么一小块。","拿稳了啊。可别光顾着看碗底那只猫。"]
const LATE=[
	"搭把手，替我提着这头。小心别溅到身上。","听见了？最靠河那根。我得去把绳子紧一紧。","三文一尺！……我姐走了没？",
	"借个火去。左边那家就成。","好多了。等我把这一行写完就收笔。","坐吧。茶壶在你脚边。",
	"找门闩呐？瞧瞧墙上挂着的那排。","嗯？你大点儿声。","这回听见了吧？",
	"哎，那祖宗，挑完刺才肯吃。","靠里走，石板上有露水。","手放这儿，瞧，五根指头都透出来了。",
	"说不定还能给他妹妹穿。","哎，还有剪子。你帮我记着这两样就成。","嘘，刚睡下。",
	"头一场，台上就一只鞋。猜猜是怎么丢的？","你听，敲得急了。他也想早点儿回家。","嚼不动就含着呗。",
	"我这脚底下还一起一伏的。","就松这一扣，多了船头要撞岸。","拿两个走吧。煮过的，磕开就能吃。",
	"往右边挪挪，你的影子正好挡着我的手。","刚才……我没打呼吧？","听，这就挠门了。"]
const DELIVERY=[
	[["阿禾，帮我把这条蓝腰带送去浣花里，交给罗裁缝，成吗？","~青娘，这腰带两头的鱼，怎么一正一倒？","我比着我娘那条绣的。罗裁缝说，戏服就得这么做。"],
	 ["都绣好啦？快，帮我把腰带抻平。","~这头得翻过来？","对。劳你再跑一趟，送去听潮台。秦班主等着用呢。"],
	 ["赶上了！替我拉着那头，我把这头翻过来，往腰里一塞……","~鱼……这下两条都正了！","这么一系就对了。告诉青娘，散了戏我就把她娘那条旧腰带送回去。"],
	 ["~秦班主说，散了戏就把旧腰带送回来。","那是我娘从前登台时系的，班主借去比尺寸的。","给，拿这块绣片做个书签吧。我头一回绣，鱼尾巴还绣反了。"]],
	[["听潮台的阿弦落了张戏单在我这儿，替我捎去？","~这都上个月的了。","她找的是背面。别折啊。"],
	 ["找着了？快让我瞧瞧……是这个谱。","~怎么写到这儿就没了？","许伯上回只唱了一句，卢掌柜替我记的词。帮我去浣花里南院问问许伯，下句怎么唱？"],
	 ["~阿弦托我来问，‘岸上梨花开’下一句呢？","哪来的梨花？‘岸上离家客，回头又一春。’","你回书局告诉卢掌柜，他把「离家客」听岔了，叫他改改。"],
	 ["~许伯说，是「岸上离家客，回头又一春」。","哎呀，果真是我听岔了。来，我重抄一份。","这份手抄的送你。阿弦那张我亲自送去，顺便听听她怎么唱。"]],
	[["我把媳妇常用的小碗磕了。替我拿去青瓷坡问问乔姐，还烧不烧这种花样？","~就碗沿这一个缺口，不能接着用吗？","拿手一摸都刮得疼。她天天拿这碗喝粥，我怕她划了嘴。"],
	 ["这花样我认得。老孟成亲那年，我亲手给他们画的。","~还能做出一样的吗？","我早不画这个了。问问周窑头去，他那儿兴许还剩一对。"],
	 ["喏，两个都带走。","~师傅，得给您多少钱？","让孟船匠抽空来修修我那扇破窗。风一吹，半夜听着跟鬼敲门似的。"],
	 ["~两只。您还得给周师傅修扇窗。","成。明儿我就去。这下我俩一人一只。","~那这只磕坏了的呢？","你带回去盛药籽吧。拿的时候避着点儿，别碰那道豁口。"]]]
var g
var rows=[]
var active=-1
var progress=-1
var current=-1
var last=-1
var last_dark=false
var passing={}

func setup(game):
	g=game
	for i in PEOPLE.size():
		var a=PEOPLE[i]
		rows.append([25+i,a[0],Vector2(a[1],a[2]),0])
	reset()

func reset():
	passing.clear()
	current=-1
	last=-1
	active=-1
	progress=-1

func portrait(who):
	for i in PEOPLE.size():
		if who==PEOPLE[i][0]:return 25+i
	return -1

func step(i):
	return clampi(int(g.voyage.state.marks.get("town_delivery_"+str(i),0)),0,4)

func target(i):
	var k=step(i)
	return RUNS[i][1][k] if k<4 else -1

func job(n):
	for i in RUNS.size():
		if target(i)==n:return i
	return -1

func object(n):
	var p=rows[n]
	return [p[2],("交谈 · " if job(n)==-1 else "捎个话 · ")+p[1],"local"+str(n)]

func objects(list):
	for i in rows.size():list.append(object(i))

func meet(n):
	g.clear_route()
	progress=job(n)
	current=n
	active=step(progress) if progress>=0 else -1
	var night=g.voyage.state.night
	var script=DELIVERY[progress][active] if progress>=0 else (NIGHT if night else DAY)[n]
	if progress<0 and last==n and last_dark==night:
		script=[LATE[n] if night else AGAIN[n]]
	last=n if progress<0 else -1
	last_dark=night
	var lines=[]
	for line in script:
		lines.append(["阿禾" if line.begins_with("~") else PEOPLE[n][0],line.trim_prefix("~")])
	g.talk(lines)

func finish():
	var n=current
	current=-1
	if n<0 or progress<0 or active!=step(progress) or target(progress)!=n:return
	var i=progress
	progress=-1
	g.voyage.state.marks["town_delivery_"+str(i)]=active+1
	var note=RUNS[i][0]
	if active==3:
		g.voyage.state.tokens.append(RUNS[i][2])
		g.voyage.state.xp+=16
		g.voyage.state.cash+=56
		note+=" · 已收下"+RUNS[i][2]+"　铜钱 +56"
		g.mix.fx("chime")
	else:note+=" · 去找"+PEOPLE[target(i)][0]+"　M 看路"
	g.save()
	if not g.save_error:g.toast(note)

func stand(n,hero):
	var p:Vector2=rows[n][2]
	var diff:Vector2=hero-p
	var gap:=diff.length()
	if gap>=41.:
		passing.erase(n)
		return p
	var weight:=1.-smoothstep(10.,41.,gap)
	var path=g.paths[2]
	# A lateral step lets the player pass without meeting the same resident
	# again on the far side. Keep the chosen shoulder while it remains safe.
	if passing.has(n):
		var at:Vector2=p+passing[n]*weight
		if at.distance_squared_to(hero)>=256. and path.line(p,at):return at
		passing.erase(n)
	var side:=diff.normalized().orthogonal() if gap>.01 else Vector2.RIGHT
	for turn in [0.,PI,PI/4.,PI*.75,PI*.5,-PI/4.,-PI*.75]:
		var axis:=side.rotated(turn)
		for stride in [26.,21.,16.1]:
			var offset:Vector2=axis*stride
			var at:=p+offset*weight
			if at.distance_squared_to(hero)<256.:continue
			if path.line(p,p+offset) and path.line(p,at):
				passing[n]=offset
				return at
	return path.landing(p,PackedVector2Array([hero]))

func pace(n,time,distance):
	if n not in [2,4,7,9,10,11,12,15,17,19,20,23]:return Vector2.ZERO
	var phase=fposmod(time*(.77+.09*(n%4))+n*1.93,9.)
	var dx=sin(phase*.6981317)
	var a=clampf(dx*2.,-1.,1.)*12.*smoothstep(63.,139.,distance)
	if not g.paths[2].line(rows[n][2],rows[n][2]+Vector2(signf(a)*12.,0.)):return Vector2.ZERO
	return Vector2(a,0. if abs(dx)>.5 else signf(cos(phase*.6981317)))

const AREA=Rect2(72,121,680,510)
const BASE=Rect2(39,34,1202,651)
func marker(p):
	return AREA.position+p*AREA.size/g.paths[2].bounds

func option(n):
	if n<12:return Rect2(781+(n%2)*217,118+int(n/2)*47,208,40)
	return Rect2(781,456+(n-12)*52,425,46)

func go(n):
	g.set_mode("walk")
	if n<12:
		g.navigate(Vector2(DESTS[n][1],DESTS[n][2]),"",true)
		if g.road:g.toast("前往"+DESTS[n][0]+"　方向键可停步")
	else:
		var who=target(n-12)
		if who>=0:g.pursue(object(who))
		else:g.toast("这件事已经办妥了。")

func keyboard(code):
	match code:
		KEY_DOWN,KEY_S:g.index=posmod(g.index+(2 if g.index<11 else 1),15)
		KEY_UP,KEY_W:g.index=posmod(g.index-(2 if g.index<12 else 1),15)
		KEY_LEFT,KEY_A:g.index=posmod(g.index-1,15)
		KEY_RIGHT,KEY_D:g.index=posmod(g.index+1,15)
		KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:go(g.index)
		_:return false
	return true

func click(pos):
	for n in 15:
		if option(n).has_point(pos):
			go(n)
			return true
	if not AREA.has_point(pos):return false
	var main=g.goal()
	if main and pos.distance_to(marker(main[0]))<=16.:return false
	for ex in g.C.EXITS[2]:
		if g.panel.gate_rect(ex[0]).has_point(pos):return false
	for n in 12:
		if pos.distance_to(marker(Vector2(DESTS[n][1],DESTS[n][2])))<=12.:
			go(n)
			return true
	return false

func chart(p):
	p.box(p.SCREEN,Color("05141eda"))
	p.frame(BASE,Color("10232dfd"),p.LINE)
	p.label("清 河 镇",69,91,38,p.GOLD,204,false,p.title)
	p.label("六桥横水　南北两市",254,87,21,p.SILK)
	p.pad(g.houses.MAP_BUTTON,p.SEA,5)
	p.label("L　街巷门牌",790,87,22,p.GOLD,230,true)
	p.label("M　合上",1075,90,19,p.MUTED,127,true)
	p.border(AREA.grow(3),p.GOLD,2)
	g.draw_texture_rect(g.maps[2],AREA,false,Color(.83,.86,.91))
	for i in rows.size():
		var loc=marker(rows[i][2])
		g.draw_circle(loc,4.6,p.INK)
		g.draw_circle(loc,2.55,p.SILK)
	for obj in g.objects():
		var id=obj[2]
		if not (id.begins_with("loot") or id.begins_with("vista") or id.begins_with("jobside") or id.begins_with("skiff")):continue
		var pt=marker(obj[0])
		p.diamond(pt,6.,p.INK)
		p.diamond(pt,3.9,Color("ffb2b0") if id.begins_with("vista") else p.JADE if id.begins_with("skiff") else p.GOLD)
	for i in 15:
		var r=option(i)
		var picked=g.index==i
		var color=p.GOLD if picked else p.SILK
		p.pad(r,Color("3b514d") if picked else Color("192f38"),4)
		if picked:p.border(r,p.GOLD,1.5)
		if i<12:
			var v=marker(Vector2(DESTS[i][1],DESTS[i][2]))
			g.draw_circle(v,12.,p.INK)
			g.draw_arc(v,11.,0.,TAU,23,color,1.5)
			p.label(str(i+1),v.x-12,v.y+5,14,color,24,true,p.ui)
			p.label("%02d"%(i+1),r.position.x+11,r.position.y+27,17,p.MUTED,34,true,p.ui)
			p.label(DESTS[i][0],r.position.x+57,r.position.y+27,20,color)
			if picked:g.draw_arc(v,15.+1.2*sin(4.*g.clock),0.,TAU,30,p.GOLD,2.)
		else:
			var a=i-12
			var n=target(a)
			var suffix="办妥" if n<0 else PEOPLE[n][0]
			p.label(RUNS[a][0],r.position.x+13,r.position.y+30,20,color)
			p.label(suffix,r.position.x+201,r.position.y+30,18,p.JADE,135,true)
			p.label("%d/4"%step(a),r.position.x+343,r.position.y+30,17,p.MUTED,65,true,p.ui)
			if n>=0:
				var v=marker(rows[n][2])
				p.diamond(v,8.,p.INK)
				p.diamond(v,5.,p.JADE)
				if picked:g.draw_arc(v,15.,0.,TAU,30,p.GOLD,2.)
	p.label("街坊捎话",783,438,25,p.GOLD)
	p.label("点名字去找人",1026,436,18,p.MUTED,177,true)
	for ex in g.C.EXITS[2]:
		var r=p.gate_rect(ex[0])
		p.pad(r,p.INK,4)
		p.label(ex[1],r.position.x,r.position.y+23,17,p.SILK,r.size.x,true)
	var q=marker(g.pos)
	g.draw_circle(q,9.,p.INK)
	g.draw_circle(q,6.,p.JADE)
	g.draw_arc(q,12.,0.,TAU,24,p.JADE,1.4)
	if g.goal():
		var d=marker(g.goal()[0])
		p.diamond(d,10.,p.INK)
		p.diamond(d,7.,p.GOLD)
	p.label("青圈　阿禾　　 金菱　目标　　 青菱　街坊捎话",66,663,17,p.SILK,689,true)
	p.label("方向键选择　 E 循路　 也可直接点地图",778,652,17,p.MUTED,425,true,p.ui)
