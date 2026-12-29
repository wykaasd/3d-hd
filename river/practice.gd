extends RefCounted

const SHORT=Color("99f0d7")
const LONG=Color("ffcf78")
const LEAF=["寒露","青叶","姜心","阳砂"]
const VALUES=[-3,-1,1,3]
const SEALS=["溪桥","兰草","归雁"]
const STEPS={"knock":"隔山听音","breath":"周天吐纳","seal":"三环合一","letter":"见字如晤","brew":"草木寒温"}
const HELP=Rect2(894,557,185,48)
const CLOSE=Rect2(971,106,128,42)
var g
var p
var kind=""
var seed_value=0
var cursor=0
var notes=[]
var answer=[]
var target=0
var time=0.
var message=""
var step=0
var rings=[0,0,0]
var errors=0
var resolved=false
var complete_at=0.
var expected=0
var phase=0.
var cycle=0
var strength=0.
var burst=-1.

func setup(game):
	g=game
	p=game.panel

func begin(e):
	kind=e.kind
	seed_value=abs(int(e.id.hash()))%719
	notes=[]
	answer=[]
	cursor=0
	time=0.
	step=0
	phase=0.
	cycle=0
	strength=0.
	errors=0
	message=""
	resolved=false
	burst=-1.
	match kind:
		"knock":
			for i in 4+seed_value%3:answer.append((seed_value>>i)&1)
			answer[0]=0
			answer[-1]=1
			message="听完再照着敲一遍　·　R 重听"
		"brew":
			target=2*(seed_value%7)-6
			message="选两味药，药性相加达到方上的数值。可以用同一味。"
		"seal":
			for i in 3:rings[i]=1+((seed_value>>(i*2))%5)
			message="三环的亮点都要对准上方金针。外环会带动相邻的内环。"
		"breath":
			phase=-PI*.5
			message="气珠进入青色弧段时，按 E 或点击定息。连定三息。"
		"letter":message="替驿卒选一枚印，封好三封家书。" if e.has("side") else "为这封家书挑一枚印。它会留在你的结局画卷里。"

func actions():
	match kind:
		"brew":return ["寒露 −3","青叶 −1","姜心 +1","阳砂 +3"]
		"seal":return ["外环","中环","内环"]
		"breath":return ["定息"]
		"knock":return ["短叩","长叩"]
		"letter":return SEALS
	return []

func box_for(i):
	var n=actions().size()
	var w=200. if n>1 else 295.
	return Rect2(640.-(w+14)*n*.5+7+i*(w+14),461,w,62)

func tick(dt):
	time+=dt
	if resolved:
		if time>=complete_at:g.outro()
		return
	if kind=="knock" and step<answer.size() and time>.32+step*.59:
		g.mix.fx("wood" if answer[step]==0 else "bowl")
		step+=1
		if step==answer.size():message="照着上面的纹路敲一遍　·　R 重听"
	if kind=="breath":
		phase+=dt*(1.62+.29*step)
		if phase>TAU-PI*.5:
			phase-=TAU
			cycle+=1
			if cycle%2==0:errors+=1

func good_breath():
	return absf(wrapf(phase-(.22+step*1.68),-PI,PI))<(.52+minf(.43,errors*.1))

func finish():
	resolved=true
	complete_at=time+.86
	g.mix.fx("jade")
	message={"brew":"药香渐起 · 调和成功","knock":"山中传来回应","letter":"印泥已干 · 家书封缄","breath":"三息合一","seal":"星环已归位"}[kind]

func select(i):
	if resolved:return
	cursor=i
	match kind:
		"letter":
			g.seal_choice=SEALS[i]
			finish()
		"knock":
			if step<answer.size():message="先听完这几声。";return
			g.mix.fx("wood" if i==0 else "bowl")
			if answer[notes.size()]!=i:
				notes.clear()
				errors+=1
				message="声纹错开了 · 从第一枚重新叩"
			else:
				notes.append(i)
				message="已应 %d / %d 声"%[notes.size(),answer.size()]
				if notes.size()==answer.size():finish()
		"brew":
			if notes.size()==2:notes.clear()
			notes.append(i)
			g.mix.fx("leaves")
			if notes.size()==2:
				if VALUES[notes[0]]+VALUES[notes[1]]==target:finish()
				else:
					message="偏寒了 · 换两味温些的药" if VALUES[notes[0]]+VALUES[notes[1]]<target else "偏热了 · 换两味凉些的药"
					errors+=1
			else:message="再选一味，配足方上所需的寒温。"
		"breath":
			if good_breath():
				g.mix.fx("bell",1.+step*.11)
				step+=1
				burst=time
				if step>=3:finish()
				else:message="定住第 %d 息 · 追随下一段青光"%step
			else:
				errors+=1
				message="差一点。等金珠进入青色弧段。"
				g.mix.fx("wood")
		"seal":
			rings[i]=(rings[i]+1)%6
			if i<2:rings[i+1]=(rings[i+1]+1)%6
			g.mix.fx("wood",.85+.14*i)
			step+=1
			if rings==[0,0,0]:finish()
			elif step>8:message="按外、中、内的次序，依次把亮点转到顶端。"

func assist():
	if resolved or kind=="letter":return
	match kind:
		"knock":
			step=answer.size()
			notes=answer.duplicate()
		"breath":step=3
		"seal":rings=[0,0,0]
		"brew":
			for a in 4:
				for b in 4:
					if VALUES[a]+VALUES[b]==target:notes=[a,b]
	finish()

func confirm():
	if resolved:g.outro()
	else:select(cursor)

func keyboard(code):
	if resolved:
		if code in [KEY_ENTER,KEY_E,KEY_SPACE,KEY_ESCAPE]:confirm()
		return
	if code==KEY_ESCAPE:g.back();return
	if code==KEY_H:assist();return
	if code==KEY_R:begin(g.task);return
	if code in [KEY_E,KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:confirm();return
	if code in [KEY_LEFT,KEY_A]:cursor=posmod(cursor-1,actions().size())
	if code in [KEY_RIGHT,KEY_D]:cursor=posmod(cursor+1,actions().size())
	if code>=KEY_1 and code<KEY_1+actions().size():select(code-KEY_1)

func mouse(pos,pressed):
	if not pressed:return
	if resolved:confirm();return
	if CLOSE.has_point(pos):g.back();return
	if HELP.has_point(pos) and kind!="letter":assist();return
	for i in actions().size():
		if box_for(i).has_point(pos):select(i);return
	if kind=="breath" and pos.distance_to(Vector2(640,280))<140:confirm()
	if kind=="knock" and Rect2(335,397,610,59).has_point(pos):begin(g.task)

func draw():
	p.box(p.SCREEN,Color("0814268c"))
	p.frame(Rect2(153,90,974,536),Color("10212ef4"),p.GOLD)
	p.seal("归雁",190,119)
	p.label(STEPS[kind],250,157,39,p.GOLD,318,false,p.title)
	p.label(g.task.title,254,191,19,p.JADE,257)
	p.label("Esc 返回",974,138,17,p.SILK,108,true,p.ui)
	var c=Vector2(640,276)
	match kind:
		"knock":
			for i in answer.size():
				var pt=c+Vector2((i-(answer.size()-1)*.5)*120,3)
				var hot=i==step-1 and time<.81+i*.59
				var ink=SHORT if answer[i]==0 else LONG
				g.draw_circle(pt,44,p.SEA if i<notes.size() else p.DEEP)
				g.draw_arc(pt,42,0,TAU,64,ink if i<step else p.MUTED,4 if hot else 2,true)
				if i<step:
					if answer[i]:p.box(Rect2(pt-Vector2(23,4),Vector2(46,8)),ink)
					else:p.diamond(pt,10,ink)
					p.label("长" if answer[i] else "短",pt.x-39,361,21,ink,78,true)
				if hot:g.draw_arc(pt,52,0,TAU,64,ink,3,true)
				if i<notes.size():p.diamond(pt+Vector2(0,101),5,SHORT)
		"brew":
			for j in 2:
				var center=c+Vector2(-244+161*j,0)
				g.draw_circle(center,58,p.SEA)
				g.draw_arc(center,57,0,TAU,60,p.LINE,2,true)
				if j<notes.size():
					g.view.item([1,7,8,0][notes[j]],center,78)
					p.label(LEAF[notes[j]],center.x-58,366,20,p.WHITE,116,true)
				else:p.label("?",center.x-45,287,32,p.MUTED,90,true)
			p.label("+",438,285,33,p.SILK,72,true)
			var value=0
			for n in notes:value+=VALUES[n]
			p.label("药性   %+d    /    %+d"%[value,target],659,285,36,p.JADE if value==target and notes.size()==2 else p.GOLD,341,true)
			p.rule(654,310,350)
			p.label("当前　　　　  药方",660,352,20,p.SILK,338,true)
		"letter":
			p.frame(Rect2(468,202,344,174),Color("f5e1b9"),p.LINE)
			g.draw_polyline(PackedVector2Array([Vector2(479,218),Vector2(640,304),Vector2(801,218)]),p.LINE,3,true)
			p.seal(SEALS[cursor],622,269)
		"seal":
			for i in 3:
				var r=102.-i*30
				g.draw_arc(c,r,0,TAU,92,p.LINE if cursor!=i else p.GOLD,3,true)
				for j in 6:
					var pt=c+Vector2.from_angle(-PI*.5+j*TAU/6)*r
					p.diamond(pt,12 if j==rings[i] else 5,SHORT if j==rings[i] else p.LINE)
			p.diamond(c+Vector2.UP*123,8,LONG)
			g.view.item(2,c,52)
			p.label("已转 %d 次"%step,844,298,22,p.GOLD,173,true)
		"breath":
			g.draw_arc(c,96,0,TAU,96,p.LINE,8,true)
			var angle=.22+mini(step,2)*1.68
			var arc=.52+minf(.43,errors*.1)
			g.draw_arc(c,96,angle-arc,angle+arc,40,SHORT,18,true)
			g.draw_circle(c+Vector2.from_angle(phase)*96,11,LONG)
			if time-burst<.55:g.draw_arc(c,100+(time-burst)*86,0,TAU,80,Color(SHORT,1.-(time-burst)/.55),2,true)
			p.label("%d / 3"%step,580,290,33,p.WHITE,120,true)
	p.label(message,213,432,22,p.JADE if resolved else p.SILK,850,true)
	for i in actions().size():
		var rect=box_for(i)
		p.frame(rect,p.SEA if i==cursor else p.INK,p.GOLD if i==cursor else p.LINE)
		p.label(("E" if kind=="breath" else str(i+1))+"　"+actions()[i],rect.position.x,rect.position.y+40,22,p.WHITE,rect.size.x,true)
	p.label("← → 选择　　E 确定　　R 重来",219,588,18,p.MUTED,509,false,p.ui)
	if kind!="letter":p.label("H  请人相助",888,588,18,p.GOLD,202,true,p.ui)
