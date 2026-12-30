extends "res://opening/common.gd"

# P03a, P03b and the optional west gallery. Store scalar indices and integer
# coordinates in the save. Only temporary display calculations use Vector2i.
const TRAIL := [
	Vector2i(10,22),Vector2i(11,22),Vector2i(12,22),Vector2i(13,22),
	Vector2i(14,22),Vector2i(15,22),Vector2i(16,22),Vector2i(16,21),
	Vector2i(16,20),Vector2i(16,19),Vector2i(16,18),Vector2i(16,17),
	Vector2i(16,16),Vector2i(16,15),Vector2i(17,15),Vector2i(18,15),Vector2i(19,15)
]
const TRAPS := [3,10]
const STONES := [0,7]
const DUMMY := Vector2i(22,15)
const PIN := Vector2i(23,15)
const EAST_GATE := Vector2i(24,15)

func distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

func in_range(a: Vector2i, b: Vector2i) -> bool:
	return (a.x==b.x or a.y==b.y) and distance(a,b) in [1,2,3]

func trail(q: Dictionary, p: Dictionary) -> Dictionary:
	var pos: Vector2i = TRAIL[p.track]
	var aiming: bool = q.phase=="b.aim"
	var first: bool = not p.spent[0]
	var title := "石子落在哪一格" if aiming else "让石头先走"
	var text := "身边两处可查。北侧断箭对着廊心，南侧碎石伸手就够得着。" if p.track==0 else "断箭斜插在竹根下。三格以内，石子能探路。"
	if p.trace[0]:
		text = "前头这么多脚印，怎么全到这儿就断了？\n北边弩孔对着一块开裂的压板。先把石子投上去。"
	if not first:
		text="北弩已经打空。转角往北，地上的刮痕换了方向。右手边还有一堆碎石。"
		if p.trace[1]:
			text="西边有个弩孔，正对右边竹篱上的一道刻痕。照准两者之间的竹板。"
	if p.spent[1]:
		text="两道弩弦都松了。还好没拿脚去试……石头不值钱，命可就一条。"
	elif p.stones==0 and not STONES.has(p.track):
		text+="\n手里没石子了。退到石堆旁再捡两颗。"
	if aiming:
		text="选直线上一至三格内的落点。打偏只耗一颗，石堆取之不尽。"
	var hint := "石可补取　箭、痕可查　北为上"
	if p.hits[0]>=2 and first:
		hint="两道白线交在东侧第三格。退到石堆试投。"
	if p.hits[1]>=2 and not p.spent[1]:
		hint="第二堆石头往北三格，西弩正对箭痕。"
	var v:=page(q,"E" if first else ("G" if p.track>=7 else "F"),title,ME,text,{},
		{"goal":"投石破弩，再从东北角出林","status":"石子 %d / 2　空匣 %d / 2" % [p.stones,int(p.spent[0])+int(p.spent[1])]})
	# Offset (9,14). The visible path is the exact 10…19 by 15…23 footprint.
	grid(v,["      ....","      .   ","      .   ","    弩 . 痕 ","      .   ","   弩  .   "," 箭    .石  ",".......   ","石         "],hint,[10,15])
	if not aiming:
		if STONES.has(p.track) and p.stones<2:
			add(v,"gather","拾石补至两颗")
			tile(v,1 if p.track==0 else 8,9 if p.track==0 else 7,"石",TEAL,"gather")
		if p.track==1 or p.track==7:
			add(v,"look","北看断箭" if p.track==1 else "辨横向箭痕")
			tile(v,2 if p.track==1 else 9,7 if p.track==1 else 4,"箭" if p.track==1 else "痕",TEAL,"look")
		if p.stones>0 and not p.spent[1]:
			add(v,"aim","投石探路")
	else:
		add(v,"cancel","收回石子")
	for i in TRAIL.size():
		var t: Vector2i = TRAIL[i]
		var local:=t-Vector2i(9,14)
		var trap:=TRAPS.find(i)
		var word:="出" if i==TRAIL.size()-1 else ""
		var tint:=TEAL
		if trap>=0:
			if p.spent[trap]:
				word="空"
			elif trap==0 or p.trace[1] or p.hits[1]>=2:
				word="裂" if trap==0 else "纹"
				tint=PINK
		var op:=""
		if aiming and in_range(pos,t):
			var delta:=t-pos
			var arrow: String = "北" if delta.y<0 else ("南" if delta.y>0 else ("东" if delta.x>0 else "西"))
			var steps:=distance(t,pos)
			op="cast%d"%i
			add(v,op,"投向%s%s格" % [arrow,DIG[steps]])
			if word.is_empty():
				word=DIG[steps]
				tint=ICE
		elif not aiming and absi(i-p.track)==1:
			op=DIR.find_key(t-pos)
			var travel:String=ARROW[op]
			add(v,op,"向%s一步" % travel)
			link_key(v,op,op)
			if word.is_empty():
				word=travel
				tint=ICE
		if i==p.track:
			word="我"
			tint=GOLD
		if word!="":
			tile(v,local.x,local.y,word,tint,op)
	return v

func play_trail(s: Dictionary,q: Dictionary,p: Dictionary,id: String) -> void:
	match id:
		"look":
			p.trace[0 if p.track==1 else 1]=true
			s.note="箭孔朝南。脚下的旧脚印，断在第三块板前。" if p.track==1 else "西弩东射，刻痕和弩头在同一行。"
		"gather":
			p["stones"]=2
			s.note="拣了两颗有分量的石子。"
		"aim": q.phase="b.aim"
		"cancel": q.phase="b.walk"
		_:
			if id.begins_with("cast"):
				var target:=int(id.substr(4))
				var trap:=TRAPS.find(target)
				p["stones"]-=1
				q.phase="b.walk"
				if trap>=0 and not p.spent[trap]:
					p.spent[trap]=true
					s.note=["咔！弩箭从北向南钉进竹篱。横廊的压板陷平了。","咔！一箭横飞，西弩也空了。"][trap]
				else:
					s.note="只听见石子滚落的声音。弩还没响。"
				return
			var next:=TRAIL.find(TRAIL[p.track]+DIR[id])
			var hazard:=TRAPS.find(next)
			if hazard>=0 and not p.spent[hazard]:
				p.hits[hazard]+=1
				p["track"]=STONES[hazard]
				s.note="竹甲挡下一箭！脚一松，弩匣又上了弦。退回本段石堆。"
			else:
				p["track"]=next
			if p.track==TRAIL.size()-1 and p.spent[0] and p.spent[1]:
				p["stones"]=0
				p["armored"]=false
				once(q,"P03a")
				q.phase="p.lime"

func fight(q: Dictionary,p: Dictionary) -> Dictionary:
	var pos:=Vector2i(p.mx,p.my)
	var aiming: bool = q.phase=="b.powder"
	var text:="我往哪边挪，它那对眼孔就跟着转。每轮能走四格，再做一件事。它一动，整座考圈都在棍下。"
	if aiming:
		text="对准两格内的眼孔撒粉。先蒙住眼孔，它的背销才露得出来。"
	elif p.blind:
		text="护板弹开了！绕到红销相邻的一格拔销。木甲和背销都不能踩，沙漏只剩这一轮。"
	if p.tries>0 and not p.blind and not aiming:
		text="棍梢把人扫出了考圈。考头又扔进一包墙灰。\n先在起点撒灰，下一轮从上或下绕过去。"
	var v:=page(q,"I","一把石灰",ME,text,{},
		{"status":"第 %d 轮　余 %d 步　%s" % [p.round,p.steps,"失明 1 轮" if p.blind else "石灰 1"],
		"goal":"封住眼孔，从背销的四邻拔销"})
	grid(v,[".....",".....","....#",".....","....."],"甲追光　销在背后　东闸未开　每轮移动后行动一次",[20,13])
	var aim:=""
	var pull:=""
	if aiming:
		if distance(pos,DUMMY)<=2:
			aim="eyes"
			add(v,aim,"撒向双孔")
		else:
			v.board.legend="不在两格内，收手后换位置。"
		add(v,"miss","撒向木甲脚下")
		add(v,"cancel","收手，不耗行动")
	else:
		if not p.blind:
			add(v,"powder","取石灰，瞄准")
		elif distance(pos,PIN)==1:
			pull="pin"
			add(v,pull,"拔出背销")
		if p.steps>0:
			for dir in DIR:
				var t: Vector2i=pos+DIR[dir]
				if t.x<20 or t.x>24 or t.y<13 or t.y>17 or t in [DUMMY,PIN,EAST_GATE]:
					continue
				# Always available via the marked cell or mapped arrow.
				add(v,dir,"向%s一步"%ARROW[dir],{"hidden":true})
				link_key(v,dir,dir)
				tile(v,t.x-19,t.y-12,ARROW[dir],ICE,dir)
		add(v,"observe","查验木甲")
		if distance(pos,DUMMY)==1:
			add(v,"hit","敲打护甲")
		add(v,"end","结束行动",{"tip":"没有遮住双孔，会被扫出考圈。"})
	tile(v,p.mx-19,p.my-12,"我",GOLD)
	tile(v,3,3,"盲" if p.blind else "甲",DIM if p.blind else PINK,aim)
	tile(v,4,3,"销",TEAL if p.blind else VIOLET,pull)
	return v

func play_fight(s: Dictionary,q: Dictionary,p: Dictionary,id: String) -> void:
	if DIR.has(id):
		p["mx"]+=DIR[id].x
		p["my"]+=DIR[id].y
		p["steps"]-=1
		return
	match id:
		"observe":
			s.note="双孔追光，背销外露。石灰只够蒙它一轮。"
		"powder": q.phase="b.powder"
		"cancel": q.phase="b.fight"
		"eyes":
			p["round"]=2
			p["steps"]=4
			p["blind"]=true
			s.note="白粉没过眼孔。木棍停住，护板弹起。"
			q.phase="b.fight"
		"pin":
			q.phase="p.pin"
			s.note="咔哒！背销到手。"
		_:
			p["tries"]+=1
			p["mx"]=20
			p["my"]=15
			p["round"]=1
			p["steps"]=4
			p["blind"]=false
			s.note="只听得空响，木棍已扫到胸前！重回试场。" if id=="hit" else "棍梢撞上竹篱。考圈重开，弩匣仍空。"
			q.phase="b.fight"

func fog_view(q: Dictionary,p: Dictionary) -> Dictionary:
	var side: int = p.mist
	var phase: int = p.tick%6
	var start := 21 if p.home else 25
	var v:=page(q,"H","听竹亭 · 铜蟾",ME,
		"白竹墩两头是干的。铜舌敲过，廊心连喷三拍，又停三拍。先走或等，再看落脚那一拍有没有雾。",
		{},{"goal":"过三格雾带，%s" % ("回到东岸" if p.home else "去亭里看弩孔"),
		"status":"此刻 %d　下一拍 %d · %s" % [phase,(phase+1)%6,"喷雾" if (phase+1)%6<3 else "停雾"],
		"fx":"毒" if phase<3 else "雨"})
	grid(v,["亭.~~~.岸"],"0、1、2 喷雾　3、4、5 停雾　两头竹墩可等",[20,5])
	for i in range(21,26):
		var op:=""
		if absi(side-i)==1:
			op="left" if i<side else "right"
			add(v,op,"向%s一步"%ARROW[op])
			link_key(v,op,op)
		var word:="墩" if i in [21,25] else ("雾" if phase<3 else "清")
		tile(v,i-19,1,"我" if i==side else word,GOLD if i==side else (PINK if word=="雾" else TEAL),op)
	wait_option(v)
	if side==start and not p.home:
		add(v,"skip","留在东岸，不去亭里")
	return v

func present(_s: Dictionary,q: Dictionary) -> Dictionary:
	var p: Dictionary=q.pro
	match q.phase:
		"b.walk","b.aim": return trail(q,p)
		"b.fight","b.powder": return fight(q,p)
		"b.fog": return fog_view(q,p)
		"b.terrace":
			return page(q,"H","听竹亭 · 两道箭孔",ME,
				"从这张监考席上，两道弩口都看得清清楚楚。我蹲下来捡石子的时候，亭上的人也看着我吧。",
				{"cross":"照原来的节拍过雾带回去"},{"goal":"登亭回望，记住两道弩线"})
	return {}

func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var p: Dictionary=q.pro
	match q.phase:
		"b.walk","b.aim": play_trail(s,q,p,id)
		"b.fight","b.powder": play_fight(s,q,p,id)
		"b.terrace":
			p["home"]=true
			p["tick"]=0
			p["pavilion"]=true
			q.phase="b.fog"
		"b.fog":
			if id=="skip":
				q.phase="p.summit"
				return
			p["tick"]+=1
			p["mist"]+=-1 if id=="left" else (1 if id=="right" else 0)
			if p.mist in [22,23,24] and p.tick%6<3:
				p["mist"]=21 if p.home else 25
				s.note="一阵紫雾，退回干墩。在第 2 拍后连走四步。"
			elif p.home and p.mist==25:
				q.phase="p.summit"
			elif not p.home and p.mist==21:
				q.phase="b.terrace"
