extends RefCounted
## One shared menu, with keyboard focus and the same hit targets for mouse.
const J=preload("res://river/route.gd")
const TABS=["行囊","托付","驿路","试剑","旧事","山河","信物"]
const GO=Rect2(638,537,416,62)
const EXIT=Rect2(1040,77,102,45)
var g
var p
var tab=0
var start=0
var note=""
var remembered=0

func setup(host):
	g=host
	p=g.panel

func open(which):
	g.set_mode("desk")
	g.mix.fx("page")
	focus(which)

func focus(which):
	tab=posmod(which,TABS.size())
	start=0
	g.index=maxi(0,g.tracking) if tab==1 else g.land if tab==2 else 0
	note=""

func count():
	return [6,5,5,6,maxi(1,g.voyage.state.journal.size()),g.sights.BOOK.size(),maxi(1,g.voyage.state.tokens.size())][tab]

func restore_index():
	g.index=clampi(remembered,0,count()-1)
	start=clampi(start,maxi(0,g.index-5),g.index)

func select(i):
	g.index=posmod(i,count())
	start=clampi(start,maxi(0,g.index-5),g.index)
	g.mix.fx("wood",1.2,-16.)
	note=""

func keyboard(code):
	match code:
		KEY_ESCAPE,KEY_J,KEY_I,KEY_Q,KEY_G:g.back()
		KEY_LEFT,KEY_A:focus(tab-1)
		KEY_RIGHT,KEY_D,KEY_TAB:focus(tab+1)
		KEY_W,KEY_UP:select(g.index-1)
		KEY_S,KEY_DOWN:select(g.index+1)
		KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE:confirm()

func tab_rect(i):return Rect2(163+137*i,136,127,52)
func row_rect(i):return Rect2(169,213+65*i,367,55)
func mouse(pos,pressed):
	if not pressed:return
	if EXIT.has_point(pos) or not Rect2(130,55,1020,608).has_point(pos):
		g.back()
		return
	for i in TABS.size():
		if tab_rect(i).has_point(pos):focus(i);return
	for i in mini(count()-start,6):
		if row_rect(i).has_point(pos):select(i+start);return
	if GO.has_point(pos):confirm()
	elif Rect2(170,612,173,38).has_point(pos):select(maxi(0,start-6))
	elif Rect2(352,612,173,38).has_point(pos):select(mini(start+6,count()-1))

func cost(i):
	var s=g.voyage.state
	return [45+35*s.power,45+35*s.armor,22,0,0,0][i]

func confirm():
	var i=g.index
	var v=g.voyage
	var s=v.state
	match tab:
		0:
			if i<2:
				var key="power" if i==0 else "armor"
				if s[key]>=4:note="已经淬炼至最高一重";return
				if cost(i)>s.cash:note="铜钱不够，找找路边的宝物吧";return
				s.cash-=cost(i)
				s[key]+=1
				note="淬炼成功 · "+["竹剑","布衣"][i]+" +%d"%s[key]
			elif i==2:
				if s.potions>=9:note="药囊已满";return
				if s.cash<cost(i):note="还差 %d 文"%(cost(i)-s.cash);return
				s.cash-=cost(i)
				s.potions+=1
				note="已经收好一包止血散"
			elif i==3:
				if g.step<16:note="望山亭赴约后解锁";return
				s.ally="stone" if s.ally=="zhu" else "zhu"
				note="已换回音"
			elif i==4:
				s.assist=not s.assist
				note="接下来的战斗将生效"
			else:
				g.journal()
				return
			g.save()
			if g.save_error:note=g.notice
			g.mix.fx("chime")
		1:
			if not v.side_open(i,g.step,g.heard):note="尚未解锁";return
			if not v.side_task(i):note="已收下信物";return
			g.listening=-1
			g.tracking=-1 if g.tracking==i else i
			g.set_mode("walk")
			if g.tracking>=0:g.route_goal()
			else:g.toast("已切回主线")
		2:
			if not can_trip(i):note="登上飞舟后可重访已到过的地方";return
			var site=v.places[J.WAYS[i]]
			g.listening=-1
			g.relocate(i,site[1])
			g.mix.fx("jade")
		3:
			var rival=J.RIVALS[i]
			if not s.wins.has(rival[0]):note="先在主线中战胜这位对手";return
			g.spar(rival[0])
		4:
			var e=recalled(i)
			if not e:note="第三章起记录沿途见闻";return
			var pages=e.get("lines",[]).duplicate(true)
			for opt in e.get("choices",[]):
				if s.flags.has(opt.flag):pages.append_array(opt.get("lines",[]))
			pages.append_array(e.get("after",[]))
			if not pages:note="这一页没有文字";return
			remembered=i
			g.talk(pages,"event_replay")
		5:
			var land=g.sights.BOOK[i][0]
			if g.step<5:note="过青溪桥后开启";return
			if land!=g.land and not can_trip(land):
				note="请先到达"+g.C.NAMES[land]
				return
			g.listening=-1
			if land!=g.land:g.relocate(land,v.places[J.WAYS[land]][1])
			else:g.set_mode("walk")
			g.pursue(g.sights.item(i))
		6:
			if not s.tokens:return
			var source=token_source(i)
			if source:
				focus(4)
				select(s.journal.size()-1-s.journal.find(source.id))
				confirm()
			else:note="已收入行囊"

func token_source(i):
	var s=g.voyage.state
	for id in s.journal:
		if not id in g.voyage.order:continue
		var e=g.voyage.events[g.voyage.order[id]]
		if e.get("reward","")==s.tokens[i]:return e
	return {}

func can_trip(i):
	var s=g.voyage.state
	return s.flags.has("airborne") and s.visits&(1<<i) and (i!=4 or s.flags.has("airborne"))

func recalled(i):
	var v=g.voyage
	var logbook=v.state.journal
	if logbook.size()<=i:return {}
	var id=logbook[-1-i]
	return v.events[v.order[id]] if id in v.order else {}

func row_name(i):
	var v=g.voyage
	var s=v.state
	match tab:
		0:return ["竹剑　　　　+%d"%s.power,"粗布衣　　　+%d"%s.armor,"止血散　　　× %d"%s.potions,
			"回音援护　　"+("待开启" if g.step<16 else "小竹" if s.ally=="zhu" else "石头"),
			"战斗难度　　"+("轻松" if s.assist else "标准"),"行山手记"][i]
		1:
			var quest=J.QUESTS[i]
			var state="未启" if not v.side_open(i,g.step,g.heard) else "已了" if not v.side_task(i) else "追踪" if i==g.tracking else "%d / %d"%[s.side[i],quest[3].size()]
			return quest[0]+"　·　"+state
		2:return g.C.NAMES[i]+("　◈" if i==g.land else "" if s.visits&(1<<i) else "　未至")
		3:return J.RIVALS[i][1]+("　已胜" if s.wins.has(J.RIVALS[i][0]) else "　未遇")
		4:
			var e=recalled(i)
			return v.label_for(e.id) if e else "尚无记录"
		5:return g.sights.BOOK[i][2]+("　·　已记" if g.sights.visited(i) else "")
		6:return s.tokens[i] if s.tokens else "尚无信物"
	return ""

func details(i):
	var v=g.voyage
	var s=v.state
	match tab:
		0:
			var desc=["阿爹削的竹剑。每淬炼一重，剑招就多两分威力。主线初战与灵鹿战后会补足基础品阶。",
				"布衣里缝着娘的针脚。每重提升五点气血，抵去两点来伤。",
				"战斗中服药恢复气血。只在取胜时扣除用量，最多携带九包。",
				"玉璧收住了桥边伙伴的声音。石头每三回合帮你破甲，小竹每三回合帮你回血。开战前可以切换。",
				"轻松模式临时提升两个境界、两重攻防，战斗备足九包药。可以随时换回标准，剧情与奖励不变。",
				"查阅当前任务和随身信物。按 U 翻看回音，听齐五声就能寻声返回。"]
			return [row_name(i),desc[i],["淬炼竹剑　%d 文"%cost(0),"缝补布衣　%d 文"%cost(1),"购买一包　22 文","换一位伙伴","切换难度","翻开手记"][i]]
		1:
			var spec=J.QUESTS[i]
			var next=v.side_task(i)
			var text=spec[1]
			if not v.side_open(i,g.step,g.heard):
				return [spec[0],["过桥后解锁","拾玉后解锁","找到号签后解锁","登上天柱山后解锁","通关并集齐山河五声后解锁"][i],"尚未解锁"]
			if not next:return [spec[0],text+"　已获得「"+spec[4]+"」。","此事已了"]
			var place=v.places[next.site]
			return [spec[0],text+"　下一步 · "+g.C.NAMES[place[0]]+"，"+place[2]+"，"+next.task+"。","回到主线" if g.tracking==i else "追踪托付 · 循路"]
		2:
			var area=v.places[J.WAYS[i]]
			return [g.C.NAMES[i],"落脚处 · "+area[2]+"。乘过飞舟后，可借门牌回到探访过的驿站。", "前往此处" if can_trip(i) else "尚未通航"]
		3:
			return [J.RIVALS[i][1],["留心它的伏击。先看清下一招，再决定用哪一种攻势。","风起时护住真气。蓄势出招前先看它的身形。","鹿角会回春，试着把最强的一击留到破防之后。","攻守变换极快。受它封锁前，记得花掉积下的真气。","它会结甲，守住重击再破阵。","潮水有两重。第一重将尽时，留些药散与真气。"][i]+"　试剑不扣药、不发奖励。","开始试剑" if s.wins.has(J.RIVALS[i][0]) else "尚未相遇"]
		4:
			var e=recalled(i)
			if not e:return ["旧事","第三章起，手记会按时间倒序保存旅途中的对话。","尚无记录"]
			return [e.title,v.places[e.site][2]+"　·　"+e.task+"。"+e.get("hint",""),"回看当时的对话"]
		5:
			var spot=g.sights.BOOK[i]
			return [spot[2],g.C.NAMES[spot[0]]+"　·　"+spot[3]+"　集齐十二景可得图卷与一百二十文。","循路登临" if spot[0]==g.land else "经驿路前往" if can_trip(spot[0]) else "先到"+g.C.NAMES[spot[0]]]
		6:
			if not s.tokens:return ["信物","旅途中获得的纪念物、完成托付的回礼会保存在此。","尚无记录"]
			var source=token_source(i)
			if source:return [s.tokens[i],v.label_for(source.id)+"　·　"+source.task,"回看这段旧事"]
			for spec in J.QUESTS:
				if s.tokens[i]==spec[4]:return [s.tokens[i],"托付 · "+spec[0]+"　"+spec[1],"已收入行囊"]
			return [s.tokens[i],"踏遍青溪村、清河镇、落霞岭和天柱山，收齐山河十二景的纪念。","已收入行囊"]
	return []

func draw():
	var v=g.voyage
	var s=v.state
	p.box(p.SCREEN,Color("04121ed1"))
	p.frame(Rect2(130,55,1020,608),Color("102431f9"),p.GOLD)
	p.seal("行",166,78)
	p.label("阿禾  ·  "+J.RANKS[v.level()-1],220,110,30,p.WHITE,282)
	p.label("修为 %d　 铜钱 %d　 藏物 %d / 12　 托付 %d / 5"%[s.xp,s.cash,g.number_of(s.treasure),v.completed()],508,106,20,p.GOLD,504,true)
	p.label("返回 ×",1044,106,19,p.MUTED,85,true,p.ui)
	for i in TABS.size():
		var r=tab_rect(i)
		p.pad(r,p.SEA if i==tab else p.INK,5)
		p.label(TABS[i],r.position.x,r.position.y+36,25,p.JADE if i==tab else p.SILK,r.size.x,true)
		if i==tab:p.rule(r.position.x+21,r.end.y-2,r.size.x-42,p.JADE)
	for i in mini(count()-start,6):
		var r=row_rect(i)
		var hot=g.index==i+start
		p.frame(r,p.SEA if hot else p.INK,p.GOLD if hot else Color("685637"))
		p.label(row_name(i+start),r.position.x+28,r.position.y+36,23,p.GOLD if hot else p.WHITE,r.size.x-59)
		if hot:p.diamond(r.end-Vector2(22,28),6,p.JADE)
	var item=details(g.index)
	p.label(item[0],594,264,34,p.GOLD,504,false,p.title)
	p.rule(595,286,487)
	p.paragraph(item[1],598,333,490,22,p.WHITE,8,5)
	if tab==2:
		pad_map(g.index)
	elif note!="":p.label(note,598,505,21,p.JADE,480,true)
	elif tab==5:p.label("山河十二景　·　已记 %d / 12"%g.sights.count(),598,505,21,p.JADE,480,true)
	elif tab==0:
		p.label("气血 %d　剑力 %d　减伤 %d　交手 %d 场"%[75+(v.level()-1)*10+s.armor*5,12+(v.level()-1)*2+s.power*2,s.armor*2,s.battles],586,502,20,p.JADE,510,true)
	p.frame(GO,p.SEA,p.GOLD)
	p.label(item[2],GO.position.x,GO.position.y+41,24,p.GOLD,GO.size.x,true)
	if count()>6:
		p.label("‹ 上页　 %d / %d　下页 ›"%[g.index+1,count()],163,637,18,p.MUTED,375,true)
	p.label("← → 翻页　↑ ↓ 选择　E 确认　Esc 返回",555,636,17,p.MUTED,560,true,p.ui)

func pad_map(i):
	var s=g.paths[i].bounds
	var w=minf(430./s.x,132./s.y)
	var rect=Rect2(Vector2(841,451)-s*w*.5,s*w)
	p.border(rect.grow(2),p.GOLD)
	g.draw_texture_rect(g.maps[i],rect,false)
	p.diamond(rect.position+g.voyage.places[J.WAYS[i]][1]*w,6,p.JADE)
