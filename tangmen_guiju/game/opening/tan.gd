extends "res://opening/common.gd"
## A started favour stays available until the player explicitly starts
## evening class. Dropping it on the bench does not regenerate materials.
const TITLE := {2:"右脚的草鞋",4:"碗底还热",6:"扁担上两道血"}
const REASON := {
	2:"一晃眼，大师兄又卸了一篓药。过井台时，右脚每走五步就要拖一下，鞋帮张着口。",
	4:"灶上的饭都收了。谭祥贵刚回来，手还扶着门框。桌沿留着我那份干粮。",
	6:"竹篓一头高一头低。大师兄肩头两道红印，正对着扁担上的毛刺。"
}
const BEGIN := {2:"t.shoe",4:"t.bread",6:"t.pole"}
const TURN := ["里","右","外","左"]
const HOLES := ["左上","右上","左下","右下"]
const PATTERN := [0,3,1,2]

func knot(q: Dictionary,t: Dictionary) -> Dictionary:
	var v:=page(q,"I","草绳穿孔",ME,
		"先穿左上，再斜穿右下。从右边往上提，最后落在左下。旧绳的印子还在，照着交叉打一个外扣。",
		{},{"goal":"照旧印交叉穿四孔","status":"已穿 %d / 4"%t.thread})
	grid(v,[".#.","###",".#."],"左上 → 右下 → 右上 → 左下。错孔只退回绳头。")
	for i in 4:
		var used: bool=PATTERN.find(i)<t.thread
		var op:="" if used else "hole%d"%i
		tile(v,1+(i%2)*2,1+floori(i/2.0)*2,"结" if used else "孔",TEAL if used else GOLD,op)
		if not used: add(v,op,"穿"+HOLES[i]+"孔")
	return v

func favour(s: Dictionary,q: Dictionary,t: Dictionary) -> Dictionary:
	var v: Dictionary
	match q.phase:
		"t.shoe":
			return page(q,"I","磨穿的右鞋",ME,"左脚好好的。右边鞋面开了道口，跟上倒缺了一角。方凳底下压着裁鞋的纸样。",
				{"flip":"翻看鞋面，照着针眼量一量"},{"goal":"到方凳旁看那只右鞋"})
		"t.straw":
			return page(q,"L","捆柴的草绳",ME,"昨天劈柴剩的绳头还压在墩子底下。够打个结了。",
				{"twine":"抽出一段草绳头"},{"goal":"到柴垛取绳"})
		"t.lace":
			return page(q,"I","鞋面朝上","", "四个旧孔，右上比别处磨得更深。鞋跟已经补不齐了，先把鞋面绷住。",
				{"lay":"就着方凳摊开右鞋"},{"goal":"回来替他补右鞋"})
		"t.thread": return knot(q,t)
		"t.knot":
			return page(q,"I","别硌脚",TAN,"你莫不是把存根上那截红绳拆下来给我编鞋了？",
				{"tie":"柴垛边捡的草绳头。红绳金贵着呢。"},{"cue":"？"})
		"t.return":
			return page(q,"I","压住绳结",ME,"结打在里头，他就得多磨几里山路。往外压，脚背上干净。",
				{"give":"把结压在鞋帮外，交回右鞋"},{"cast":[TAN]})
		"t.bread":
			return page(q,"O","自己的那一份","",
				"饭桌西侧。竹叶裹着一块干粮，纸签上写着「三」。",
				{"take":"掰下自己的干粮"},{"goal":"去井台边的饭桌拿干粮"})
		"t.bench":
			return page(q,"I","方凳上的扣碗",ME,"把干粮压在底下，水汽才跑不出去。他看见碗口的旧缺就知道是谁的。",
				{"set":"放进碗里，轻轻扣上"},{"goal":"把饭留在谭的方凳上"})
		"t.turn":
			v=page(q,"I","缺口朝外",ME,"现在缺口朝%s。靠门的那面算里，朝院子是外。"%TURN[t.facing],
				{"left":"左转一格","right":"右转一格"},{"goal":"把碗缺转向院外","remote":true})
			link_key(v,"left","left")
			link_key(v,"right","right")
			return v
		"t.notch":
			return page(q,"I","两短一长","", "旧缺旁刻着三道痕。短、短、长。大师兄一听便知道是谁在叫饭。",
				{"read":"用碗沿试着敲饭号"})
		"t.beat":
			v=page(q,"I","敲饭号",ME,"轻敲作短，重敲作长。凳上是两短一长。敲错了，就从头再来。",
				{"soft":"轻敲","hard":"重敲"},{"goal":"把三下饭号敲齐","status":"已敲 %d / 3"%t.beats})
			grid(v,["..."],"短　短　长。听不见声响时按字样即可。")
			for i in 3: tile(v,i+1,1,["短","短","长"][i],TEAL if i<t.beats else GOLD)
			return v
		"t.offer_food":
			return page(q,"I","门后也响了三下",TAN,"今儿灶上怎么还留着我那份？",
				{"give":"大师兄昨儿又没出谷，哪能没你的饭。"},{"cue":"……"})
		"t.pole":
			return page(q,"I","扁担上的两道血","",
				"这头坠着四块，那头才两块。两根毛竹刺从担子正中戳出来，尖上沾着血。",
				{"weigh":"卸下扁担，试一试两头轻重"},{"goal":"去方凳边查看扁担"})
		"t.weigh":
			v=page(q,"I","把担子挑平",ME,
				"左篓 %d 块，右篓 %d 块。每次只挪一块，两头一样重才不扎肩。"%[t.left,6-t.left],
				{},{"goal":"配成两头各三块","remote":true})
			if t.left>0: add(v,"to_right","左篓挪一块到右篓")
			if t.left<6: add(v,"to_left","右篓挪一块到左篓")
			return v
		"t.cloth":
			return page(q,"O","包罐的旧布",ME,"上回买来的青口罐，罐架底下还压着几条包布。趁没沾上药渍，挑条厚的。",
				{"take":"抽一条旧布"},{"goal":"到井台的罐架取布"})
		"t.splint":
			return page(q,"I","两处毛刺","", "扁担压在凳上。布面只够裹住相邻的两格。",
				{"lay":"放下布条，摸出扎手的两处"},{"goal":"回到方凳，包住毛刺"})
		"t.pad":
			v=page(q,"I","把旧布垫在哪儿",ME,
				"相邻两格都得垫上。红印还在，别漏掉一处。",
				{"pad0":"包左边两格","pad1":"包正中两格","pad2":"包右边两格"},{"goal":"用布裹住两处竹刺"})
			grid(v,["...."],"红字标着扎进肩头的两处竹刺。")
			tile(v,1,1,"竹",DIM,"pad0")
			tile(v,2,1,"刺",PINK,"pad1")
			tile(v,3,1,"刺",PINK,"pad1")
			tile(v,4,1,"竹",DIM,"pad2")
			return v
		"t.give_pole":
			return page(q,"I","递回扁担",ME,"大师兄，竹刺都扎进肉里了，你不觉着疼么？",
				{"give":"把裹好的扁担递回去"},{"cast":[TAN]})
		"t.letter":
			return page(q,"I","他没有答",TAN,"……家里有信儿没有？你娘收到那十两银子了么？",
				{"answer":"驿路远，还没回音呢。"},{"cue":"……"})
		"t.thanks":
			var line: String={
				2:"把结打在鞋帮外头好……打在里头就算把脚磨烂了，我如今也觉不出来。\n谭祥贵跺了两脚。湿鞋印还是缺了右跟。",
				4:"……往常去得晚，我都当他们早吃干净了。\n谭祥贵捧着碗坐下。他把那一块干粮掰成了两半。",
				6:"把那半张存根贴身收紧了，上头有我画的押，作数的。\n竹篓相碰。他在扁担上轻轻敲了两下，又重重敲了一下。"}[q.day]
			return page(q,"I",TITLE[q.day],TAN,line,{"go":"起身去上晚课"},{"cue":"……"})
	return {}

func present(s: Dictionary,q: Dictionary) -> Dictionary:
	var t: Dictionary=q.tan
	if q.phase=="t.offer":
		var started: bool=t.get("day",0)==q.day
		return page(q,"J","午后 · "+TITLE[q.day],ME,REASON[q.day],
			{"help":"把手里的活儿做完" if started else "去看看大师兄","later":"先回房准备晚课"},
			{"remote":true,"goal":"可替谭祥贵做件小事，或去行功"})
	if q.phase=="t.confirm":
		return page(q,"H","要上晚课了",ME,"今日一旦坐下行功，就赶不及再去找大师兄了。"+("没做完的东西还在原处。" if t.get("day",0)==q.day else ""),
			{"back":"先回去看他","pass":"今日就此作罢，去行功"},{"goal":"坐下前还能回头","cue":"？"})
	var v:=favour(s,q,t)
	if q.phase not in ["t.thanks","t.letter"]:
		add(v,"put_down","先放下",{"tip":"午后随时可以回来接着做。"})
	return v

func act(s: Dictionary,q: Dictionary,id: String) -> void:
	var t: Dictionary=q.tan
	if id=="put_down":
		t["resume"]=q.phase
		q.phase="t.offer"
		return
	if id=="give":
		goodwill(s,q,{2:"T01",4:"T02",6:"T03"}[q.day],{2:"草鞋外扣",4:"应过饭号",6:"保人还认票"}[q.day])
		q.phase="t.letter" if q.day==6 else "t.thanks"
		return
	match q.phase:
		"t.offer","t.confirm":
			if id=="later": q.phase="t.confirm"
			elif id=="pass":
				q.tan={}
				evening(q)
			else:
				if t.get("day",0)!=q.day:
					q.tan={"day":q.day,"resume":BEGIN[q.day]}
				q.phase=q.tan.resume
		"t.shoe": q.phase="t.straw"
		"t.straw": q.phase="t.lace"
		"t.lace":
			t["thread"]=0
			q.phase="t.thread"
		"t.thread":
			if int(id.right(1))==PATTERN[t.thread]:
				t["thread"]+=1
				if t.thread==4: q.phase="t.knot"
			else: s.note="绳头弹了回来。下一针落在%s孔。"%HOLES[PATTERN[t.thread]]
		"t.knot": q.phase="t.return"
		"t.bread": q.phase="t.bench"
		"t.bench":
			t["facing"]=0
			q.phase="t.turn"
		"t.turn":
			t["facing"]=posmod(t.facing+(1 if id=="right" else -1),4)
			if t.facing==2: q.phase="t.notch"
		"t.notch":
			t["beats"]=0
			q.phase="t.beat"
		"t.beat":
			if id==["soft","soft","hard"][t.beats]:
				t["beats"]+=1
				if t.beats==3: q.phase="t.offer_food"
			else:
				t["beats"]=0
				s.note="没有回应。碗沿两短一长，得敲两轻一重。"
		"t.pole":
			t["left"]=4
			q.phase="t.weigh"
		"t.weigh":
			t["left"]+=-1 if id=="to_right" else 1
			if t.left==3: q.phase="t.cloth"
		"t.cloth": q.phase="t.splint"
		"t.splint": q.phase="t.pad"
		"t.pad":
			if id=="pad1":
				q.phase="t.give_pole"
			else: s.note="布偏了一格。中间还有一根竹刺露着。"
		"t.letter": q.phase="t.thanks"
		"t.thanks":
			q.tan={}
			evening(q)
