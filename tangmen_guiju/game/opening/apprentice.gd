extends "res://opening/common.gd"
## A01–03, A05–08. The night of the cold dart reuses the day lesson's
## recognition rules but never reads or changes the day harvest.
const HERBS := ["暖灯须","抱霜叶","空铃荚"]
const RUNES := ["暖","凝","通"]
const VEINS := ["灯芯纹，掌心一热。遇霜用暖。","六瓣纹，叶尖挂霜。沸则用凝。","空环纹，荚壳透风。气闭用通。"]
const QUESTIONS := ["","化霜　缓沸","息沸　开闭","化霜　开闭","先开闭　再凝","先通　再暖","凝　化霜","化霜　开闭"]
const PAIRS := [[],[0,1],[1,2],[0,2],[2,1],[2,0],[1,0],[0,2]]
const VENTS := ["","开收收","收开收","开开收","收收开","收开开","开收开","开开收"]
const SAY := [
	"", "水要是漫过第二道刻线，这一锅药钱从你身上扣。",
	"老老实实坐着，你脉搏多跳一下为师都数得出来。",
	"药签上这一暖一通，倒像是开锁的两道簧。",
	"看你的火去，少东张西望！药罐子今儿我自己刷。",
	"下午去外堡顺道查一笔上月的旧账，只对数，别多嘴。",
	"把你自己的名字端端正正写上去，往后好认。",
	"跟第三天是一模一样的方子……可那晚我自己煎的汤，碗底根本没这层黑砂。"
]
const NOTES := [
	"", "门板外传来三声铁匙响。昨日刚缝好的存根还在胸前。",
	"咚，咚。有人在洗罐坪敲空罐。昨晚师兄盖住灯口时，掌心连缩都没缩一下。",
	"窗上只有一个人影。干哑的那声『第三层』，还在耳边。",
	"药杵忽然停了。师父在问诊桌前叫我和顾嘉诚过去。昨夜的炭拓就压在袖口。",
	"后栅底下又多了两行脚印。白天没人提昨夜的铃。今日还有出谷采买的差事。",
	"六只青口药罐，全搁在井台边。师父让我每一只都写上自己的名字。",
	"门闩歪了。顾嘉诚收走那两只茶盏，留下了一包解毒散。隔壁又在试簧。"
]
const ORDERS := [
	[], ["up","right","down","left"], ["up","right","down","left"],
	["left","down","right","up"], ["left","down","right","up"],
	["right","up","left","down"], ["right","up","left","down"], ["right","up","left","down"]
]
const QUIPS := [
	"","这口气转开了，后半夜倒不觉得冷。","又走了一周天。那道绿线，原来能停在手腕上。",
	"耳朵灵了不少……廊下怎么像是有两双脚，有一双还在拖着地走？",
	"屋里没有风，桌边的灯芯却往北一偏。","前三层都走通了。可那晚窗里的人，为什么说第三层就够了？",
	"书页受潮才会粘一块儿，可这页根齐齐整整的，分明是让人拿刀裁走了！",
	"后头的行气路子全断了，硬熬也冲不过去。得找到被割掉的那一页。"
]

func herbs_text(items: Array) -> String:
	return "左 · %s　右 · %s" % ["空" if items[0]<0 else HERBS[items[0]],"空" if items[1]<0 else HERBS[items[1]]]

func planting(q: Dictionary, t: Dictionary) -> Dictionary:
	var wild: bool = t.night
	var inspecting: bool = q.phase=="a.leaf"
	var a := {}
	var text := ""
	if inspecting:
		text=HERBS[t.leaf]+"　"+VEINS[t.leaf]
		for i in 2:
			a["slot%d"%i]=("装入" if t.items[i]<0 else "替换")+("左槽" if i==0 else "右槽")
		a["leave"]="留在垄边" if wild else "留根，先不采"
	else:
		text=("只拾夜里掉下来的落料，别拔田里的根。\n" if wild else "拨开叶背，按两问的先后装进左右槽。\n")
		text += "霜须暖化，气闭要通，沸则凝。" if t.lesson else "手边有一块旧药牌，翻过来能读药理。"
		if -1 not in t.items:
			a["seal"]="带到田边小炉" if wild else "封篮核签"
		elif q.day==7 and not wild and q.done.has("A02_3"):
			a["reuse"]="照第三日旧签取"
		a["lesson"]="翻看早课药签"
		for i in 3:
			a["bed%d"%i]=("拾看" if wild else "拨开")+HERBS[i]
	var v:=page(q,"E","田边的落料" if wild else "辨叶封篮",ME,text,a,
		{"goal":"药签　"+("霜　闭" if wild else QUESTIONS[q.day]),"status":herbs_text(t.items)})
	grid(v,[".#.#.","....."," #.# "],"左暖灯须　中抱霜叶　右空铃荚。点药畦辨认，再装一槽。",[5,10])
	for i in 3:
		var tag: String=RUNES[i] if t.seen.has(i) else ["须","叶","荚"][i]
		var op := "" if inspecting else "bed%d"%i
		tile(v,1+i*2,1,tag,[GOLD,ICE,TEAL][i],op)
	tile(v,t.leaf*2+1,2,"我")
	return v

func pick(s: Dictionary,q: Dictionary,t: Dictionary,id: String) -> void:
	if id.begins_with("bed"):
		t["leaf"]=int(id.right(1))
		if not t.seen.has(t.leaf):
			t.seen.append(t.leaf)
		q.phase="a.leaf"
	elif id.begins_with("slot"):
		var i:=int(id.right(1))
		if t.items[1-i]==t.leaf:
			t.items[1-i]=t.items[i]
		t.items[i]=t.leaf
		q.phase="a.pick"
	elif id=="lesson":
		t["lesson"]=true
		t["seen"]=[0,1,2]
		s.note="暖灯须化霜，抱霜叶凝沸，空铃荚通闭。"
	elif id=="leave":
		q.phase="a.pick"
	elif id=="reuse":
		t["items"]=PAIRS[3].duplicate()
		t["seen"]=[0,1,2]
		s.note="旧签对上了。两槽齐全，还得再核一次。"
	elif id=="seal":
		if t.night:
			q.phase="g.hearth"
		else:
			for i in 2:
				if t.items[i]!=PAIRS[q.day][i]:
					t.items[i]=-1
			if -1 in t.items:
				t["lesson"]=true
				s.note="药签没有扣上。只退出错的那槽，按签上两问的次序重选。"
			else:
				record_day(q,"A02")
				if q.day==3:
					s.facts["霜遇暖化，闭须通气"]=true
				q.phase="a.stove"

func stove(q: Dictionary,t: Dictionary) -> Dictionary:
	var word: String=VENTS[q.day]
	var v:=page(q,"K","三拍风门",ME,
		"长焰开，短焰收。从左往右，等焰纹一格格变成白汽。\n今日炉签　"+"　".join([("长" if word[0]=="开" else "短"),("长" if word[1]=="开" else "短"),("长" if word[2]=="开" else "短")]),
		{"open":"开风门","shut":"收风门"},{"fx":"火","goal":"控制师父的药锅","status":"第 %d / 3 拍"%(t.vent+1)})
	grid(v,["...","..."],"上排看焰纹，下排看进度。失手可提壶保药。")
	for i in 3:
		tile(v,i+1,1,"长" if word[i]=="开" else "短",GOLD if i==t.vent else DIM)
		if i<=t.vent:
			tile(v,i+1,2,"汽" if i<t.vent else "火",TEAL if i<t.vent else PINK)
	return v

func trace(q: Dictionary,t: Dictionary) -> Dictionary:
	var order: Array=ORDERS[q.day]
	var steps: int=t.chi
	var pos:=Vector2i(2,2)
	var path: Array=[pos]
	var letters: Array=[]
	for i in 4:
		letters.append(ARROW[order[i]])
		if i<steps:
			pos+=DIR[order[i]]
			path.append(pos)
	var text:="口诀　"+"　".join(letters)+"\n从中央起步，走完四拍归中。"
	var v:=page(q,"H","《无名吐纳诀》",ME,text,{},
		{"goal":"沿口诀行功","status":"行气 %d / 4　已得 %d 层" % [steps,q.level]})
	grid(v,["...","...","..."],"金字为当前息点。按方向行一拍，青字记已过处。")
	for y in range(1,4):
		for x in range(1,4):
			var cell:=Vector2i(x,y)
			if pos==cell:
				tile(v,x,y,"息")
			elif distance_one(pos,cell):
				var dir: String=DIR.find_key(cell-pos)
				tile(v,x,y,"中" if cell==Vector2i(2,2) else ARROW[dir],TEAL if cell in path else ICE,dir)
				link_key(v,dir,dir)
				add(v,dir,"向"+ARROW[dir])
			elif cell in path:
				tile(v,x,y,"中" if cell==Vector2i(2,2) else "行",TEAL)
	if q.day in [2,4,6,7] and steps==0:
		add(v,"repeat","循旧路走一周")
	return v

func distance_one(a: Vector2i,b: Vector2i) -> bool:
	return absi(a.x-b.x)+absi(a.y-b.y)==1

func seals(q: Dictionary, t: Dictionary) -> Dictionary:
	var copying: bool = q.day==6
	var v:=page(q,"O","罐上署名" if copying else "六罐一碗",ME,
		"两排各三只。按从左往右、先上后下的顺序逐只落笔。" if copying else "抄票上有七个封记。依数字次序，先核六只罐底，最后核三号碗。",
		{},{"status":"已核 %d / %d" % [t.index,6 if copying else 7],"goal":"给青口罐贴名签" if copying else "对照引铃砂封记"})
	grid(v,["...","..."] if copying else ["...","...","  ."],"点罐落印。带名的罐不再重复计算。" if copying else "每核对一份，封记便翻成青色。")
	# The six seal numbers form two interleaved columns. A wrong match never
	# burns a token. Number seven is the bowl and does not open until the end.
	var stamps: Array=[1,2,3,4,5,6] if copying else [2,5,1,4,3,6,7]
	for i in stamps.size():
		var n: int=stamps[i]
		var op:="" if n<=t.index else "jar%d"%n
		var key: String = "碗" if n==7 else DIG[n]
		tile(v,(i%3)+1 if i<6 else 3,1+floori(i/3.0),("名" if copying else "合") if n<=t.index else key, TEAL if n<=t.index else GOLD,op)
		if op!="":
			add(v,op,("落笔 · " if copying else "核验 · ")+key,{"hidden":n!=t.index+1})
	add(v,"inspect","查前一次的笔痕" if copying else "对照药单背面")
	return v

func present(s: Dictionary,q: Dictionary) -> Dictionary:
	var t: Dictionary=q.today
	var v: Dictionary
	match q.phase:
		"a.dawn":
			return page(q,"H","百毒谷 · 第%s日" % DIG[q.day],ME,NOTES[q.day],
				{"rise":"起身"},{"checkpoint":"第一幕 · 第%s日清晨"%DIG[q.day],"status":dose_status(s,q),
				"goal":["","领诀，认碗","去井台验罐","领双槽药签","师父问火","查一笔旧账","罐上署名","最后一碗"][q.day]})
		"a.bowls":
			return page(q,"J","三只盖碗",TAN,
				"认准自家碗底的刻字，别搁混了。我的碗，你喝不得。",
				{"one":"取刻一的碗","two":"取刻二的碗","three":"取刻三的碗"},
				{"cast":[TAN,SHI],"goal":"挑出三师弟自己的碗"})
		"a.wipe":
			return page(q,"J","釉底一点",ME,
				"三号碗倒过来，釉下有个针尖大的黑点。大师兄把他那只碗端走了，连勺子也没留下。",
				{"wipe":"擦一擦黑点"},{"cast":[SHI],"cue":"？"})
		"a.rule":
			return page(q,"J","早课与晚课",SHI,
				"清早替我看炉火，晌午前把固本汤喝干净。晚课就照前头这三页练。",
				{"book":"翻到《无名吐纳诀》最后一页"},{"status":"碗底的黑点擦不掉"})
		"a.page":
			return page(q,"J","第三页后头",SHI,
				"「先有命把前三页练顺了再说。」\n你才问了半句，师父的黑手套便按住了粘在书尾的半页。",
				{"keep":"收好三号碗和诀册"},{"cue":"……"})
		"a.slip":
			return page(q,"J","今日双槽药签", SHI if q.day==1 else ME,
				"药叫什么记不住也罢。遇霜拿暖药化，气闭拿通药开。这两样抓反了，先死的就是端碗的人。" if q.day==1 else
				"左槽在先，右槽在后。"+["","","跟昨日的药签不同。再对一遍。","签上画着霜花和闭环，得记住两个解法。","药杵又响起来了。别再看二师兄。","早课照旧。把旧账抄在差单背面。","罐底的黑点，是昨夜才添的。","这方子，第三天就见过。"][q.day],
				{"slip":"领签 · "+QUESTIONS[q.day]},{"goal":"到问诊桌领双槽药签","cast":[SHI]})
		"a.beds":
			return page(q,"E","阴畦 · 白石田埂",ME,
				"左边暖灯须，中间抱霜叶，右边空铃荚。"+("两味药却要分两口锅煎……我倒要看看，他给自己留哪锅，给我喝哪锅。" if q.day==1 else "看叶背，别让泥色蒙混过去。"),
				{"harvest":"沿白石走进药畦"},{"goal":"采药 · "+QUESTIONS[q.day]})
		"a.pick","a.leaf": return planting(q,t)
		"a.stove":
			return page(q,"K","丹房 · 两口药锅","",
				"左锅等着下药，右边的温槽已经压上盖。炉边有两条水线。",
				{"fire":"打开药篮，守左锅"},{"goal":"去丹房替师父熬药","status":herbs_text(t.items),"fx":"火"})
		"a.feed":
			var a := {}
			for i in range(t.fed,2):
				a["feed%d"%i]="下"+HERBS[t.items[i]]
			return page(q,"K","左锅 · 按签下药","", "药签　"+QUESTIONS[q.day]+"\n"+herbs_text(t.items)+"。按左、右的顺序下药。",a,
				{"fx":"火","status":"已投 %d 味"%t.fed,"remote":true})
		"a.vent": return stove(q,t)
		"a.foam":
			return page(q,"K","药沫顶盖","",
				"盖子猛地一抬，药沫卷到了第二道水线。还有挽回的工夫。",
				{"lift":"把壶提离火口，再试这一拍"},{"fx":"火","cue":"！","remote":true})
		"a.deliver":
			return page(q,"K","三拍火候",[ME,SHI,SHI,ME,GU,SHI,SHI,ME][q.day],SAY[q.day],
				{"serve":"端出左锅，递给师父"},{"cast":[SHI,GU] if q.day==4 else [SHI],"goal":"先送师父的药，再取固本汤","fx":"火"})
		"a.right":
			return page(q,"K","固本汤温槽",SHI if q.day==1 else ME,
				"「这锅药你还没那份火候，少伸手。」\n刚问能否明日一并代煎，师父就用黑手套压住了锅盖。自己喝的药让我从头盯着，给我的却连盖也不准揭。" if q.day==1 else
				("右锅压盖下露出一角旧封纸，好像刻着什么字。" if q.day==5 else "右锅沿总有一线绿汽往下沉。三号碗还压在槽里。"),
				{"scrap":"翻看压盖的废封"} if q.day==5 else {"bowl":"取出三号碗"},
				{"cast":[SHI],"fx":"火","goal":"右槽只取自己那碗"})
		"a.sand":
			return page(q,"K","废封上的三个字",ME,
				"引铃砂。师父叫我上公药行对的，就是这笔旧账。问他剂数，别把封纸带出谷。",
				{"copy":"把「引铃砂」抄在采买单背面，取碗"},{"fx":"火","cue":"？"})
		"a.taste":
			return page(q,"K",["","","","","谁的锅刷","试盏","值日牌"][q.day],
				"" if q.day==5 else GU,["","","","",
				"「傻杵在那儿干嘛？还等小爷替你刷锅不成？」\n一只描金盏从炉沿缩进他袖里。人走了，锅刷倒叫他带走了。",
				"顾嘉诚用小盏刮下右锅沿一点余汤，背过身，往井台去了。另一只盏盛着清水。",
				"「睁大眼睛瞧瞧，牌子上明明白白写着『顾』！才几天工夫，字又认不全了？」\n他亲手把值牌翻了面，拎走空桶。两只小盏在袖里轻轻一碰。"][q.day],
				{"carry":"端稳自己的药碗"},{"cast":[GU],"cue":"！" if q.day==4 else "……"})
		"a.ash":
			return page(q,"N","借炉木牌","",
				"小炉旁挂着一面木牌。正面写「借火须登记」。扫帚就搁在炉脚。",
				{"flip":"翻到木牌背面"},{"goal":"查清小炉的规矩"})
		"a.sweep":
			var a := {}
			if not t.swept.has("west"): a["west"]="扫去左边积灰"
			if not t.swept.has("east"): a["east"]="扫去右边积灰"
			return page(q,"N","炉灰免签",ME,"清炉灰不用在簿子上留名……这倒是个空子。"+("右边铁圈缺个角，压出来的白印也跟着缺了一点。" if t.swept.has("east") else ""),a,{"status":"积灰 %d / 2"%t.swept.size()})
		"a.ash_done":
			return page(q,"N","缺角的铁圈","",
				"炉灰扫尽。右边白印缺了一角。寝廊那边传来三声机簧试响。",
				{"finish":"把扫帚放回原处"},{"cue":"……"})
		"a.jars":
			return page(q,"O","六只罐，一人领",ME,
				"才过了一宿，昨天验过的六只白底青口罐都摆在这里。底朝下，一字排开。",
				{"turn":"翻一只，看罐底"},{"goal":"到井台给六只罐贴名签"})
		"a.ink","a.stamps": return seals(q,t)
		"a.carbon":
			return page(q,"O","临写一个「领」字",SHI,
				"这个『领』字又写歪了，往后寄回去叫家里人怎么认？\n他的笔贴着你的旧笔画，慢慢描了一遍。",
				{"keep":"留下第一张歪字副据，交正本"},{"cue":"？"})
		"a.match":
			return page(q,"O","取回三号碗",ME,
				"师父把旧碗压在架子右下。六只新罐的底朝着外头。衣缝里，藏着公药行上月那张抄票。",
				{"flip":"翻起刻三的旧碗，展开七道封记"},{"goal":"在罐架拿抄票对碗底"})
		"a.tongue":
			return page(q,"O","第七封",ME,
				"上月一共买了七封引铃砂。六封封在这六只新罐底，剩下那一封，原来天天都在我喝药的碗底！\n架底夹着一片试铃用的薄铜舌。",
				{"take":"把试铃舌和碗收进衣袖"},{"cue":"！","fx":"魂"})
		"a.cushion":
			return page(q,"H","晚课 · 蒲团",ME,
				"桌边油灯还剩半盏。"+("先把头一页的息路走熟。" if q.day==1 else "让气息沿着书页上的墨线，回到当中。"),
				{"sit":"盘坐行功"},{"goal":"回到铺位练《无名吐纳诀》","status":dose_status(s,q)})
		"a.trace": return trace(q,t)
		"a.break":
			return page(q,"H","第四道痕","",
				"三盏小灯都亮了。纸上的第四道墨痕伸到盘外，在两张粘住的纸页间断掉。",
				{"again":"再行一周","open":"揭开粘住的书页"},{"status":"第三层 · 停滞","cue":"？","remote":true})
		"a.cut":
			return page(q,"H","灯下验页",ME,
				("再行一周，气息仍在原处折了回去。" if t.again else "纸页揭开了，夹层里只剩一道薄边。")+"举到灯下看看。",
				{"light":"把页根对向油灯"},{"remote":true,"status":"第三层 · 停滞"})
		"a.rest":
			return page(q,"H","收功 · 第%s层"%DIG[q.level],ME,QUIPS[q.day],
				{"rest":"合上诀册"},{"status":dose_status(s,q),"cue":"……","remote":true})
	return {}


func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var t: Dictionary=q.today
	match q.phase:
		"a.dawn":
			q.phase=["","a.bowls","g.test","a.slip","g.question","a.slip","a.jars","a.slip"][q.day]
		"a.bowls":
			if id=="three":
				q.phase="a.wipe"
			else:
				s.note="谭祥贵把值牌压在碗边。那是%s的。"%("大师兄" if id=="one" else "二师兄")
		"a.wipe":
			s.facts["釉下黑点"]=true
			q.phase="a.rule"
		"a.rule": q.phase="a.page"
		"a.page":
			once(q,"A01")
			q.phase="a.slip"
		"a.slip":
			q.watch="早课"
			t["night"]=false
			t["items"]=[-1,-1]
			t["seen"]=[]
			t["leaf"]=1
			t["lesson"]=false
			q.phase="a.beds"
		"a.beds": q.phase="a.pick"
		"a.pick","a.leaf": pick(s,q,t,id)
		"a.stove":
			t["fed"]=0
			q.phase="a.feed"
		"a.feed":
			if int(id.right(1))!=t.fed:
				s.note="先投左槽的药。药没入锅，还能换手。"
			else:
				t["fed"]+=1
				if t.fed==2:
					t["vent"]=0
					q.phase="a.vent"
		"a.vent":
			var flame: String = VENTS[q.day][t.vent]
			if ("开" if id=="open" else "收")!=flame:
				q.phase="a.foam"
			else:
				t["vent"]+=1
				if t.vent==3:
					q.phase="a.deliver"
		"a.foam": q.phase="a.vent"
		"a.deliver": q.phase="a.right"
		"a.right":
			if q.day==5:
				q.phase="a.sand"
			else:
				_take_bowl(q)
		"a.sand":
			s.facts["引铃砂废封"]=true
			_take_bowl(q)
		"a.taste": q.phase="r.choose"
		"a.ash":
			t["swept"]=[]
			q.phase="a.sweep"
		"a.sweep":
			t.swept.append(id)
			if t.swept.size()==2: q.phase="a.ash_done"
		"a.ash_done":
			once(q,"A06")
			s.facts["炉灰免签"]=true
			evening(q)
		"a.jars":
			s.note="白釉底下，多出一粒和三号碗一样的黑点。六只都有。"
			t["index"]=0
			q.phase="a.ink"
		"a.match":
			t["index"]=0
			q.phase="a.stamps"
		"a.ink","a.stamps":
			if id=="inspect":
				s.note="上排从左往右，接着写下面一排。" if q.day==6 else "公药行的七个封记，由一到六，末尾再接三号碗。"
			elif int(id.right(1))==t.index+1:
				t["index"]+=1
				if q.day==6 and t.index==6: q.phase="a.carbon"
				if q.day==7 and t.index==7: q.phase="a.tongue"
			else:
				s.note="次序还没对上。前面的痕迹还在。"
		"a.carbon":
			once(q,"A07")
			s.facts["写歪的领银副据"]=true
			s.note="进山那天银子早就寄走了，怎么今天才教我写收条？"
			q.phase="a.slip"
		"a.tongue":
			once(q,"A08")
			s.facts["六罐一碗"]=true
			evening(q)
		"a.cushion":
			t["chi"]=0
			q.phase="a.trace"
		"a.trace":
			if id=="repeat":
				t["chi"]=4
			elif id==ORDERS[q.day][t.chi]:
				t["chi"]+=1
			else:
				s.note="气息逆了。退回原格，再走口诀的第%s拍。"%DIG[t.chi+1]
			if t.chi==4:
				q.level=[0,1,1,2,2,3,3,3][q.day]
				q.phase="a.break" if q.day>5 else "a.rest"
		"a.break":
			t["again"]=id=="again"
			q.phase="a.cut"
		"a.cut":
			s.facts["诀后缺页" if q.day==6 else "需后文"]=true
			q.phase="a.rest"
		"a.rest":
			record_day(q,"A05")
			night(q)

func _take_bowl(q: Dictionary) -> void:
	record_day(q,"A03")
	q.watch="午前"
	q.phase="a.taste" if q.day in [4,5,6] else "r.choose"
