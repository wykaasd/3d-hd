extends "res://opening/common.gd"
## F01, F02 and F06. The errand purse never shares a key with the bag.
## Public goods are checked atomically and loaded onto the cart once only.
const ORDER := ["白封纸两刀","青口药罐六只","封钱八十文"]
const KINDS := [["白封纸","黄封纸"],["青口药罐","赤口药罐"]]
const LINE := ["纸","罐"]
const UNITS := ["刀","只"]
const TARGET := [2,6]
const LEDGER := [["虎翼堂","三封"],["百毒谷","七封"],["清风营","九封"]]

func _duty(q: Dictionary,f: Dictionary) -> Dictionary:
	var v:=page(q,"B","差袋 · 三项",ME,"那十两安家银早寄走了……真要短了一文钱，连我压在床头保命的那枚铜板都得搭进去。\n背面添了三个字「引铃砂」，只查旧账。",
		{},{"status":"点验 %d/3"%f.checked.size()})
	grid(v,["纸 罐 钱",". . ."],"各按一次，关单重开仍会保留。")
	for i in 3:
		var id: String="check"+str(i)
		var done: bool=i in f.checked
		if not done: add(v,id,"核对"+ORDER[i])
		tile(v,1+2*i,2,"齐" if done else "验",TEAL if done else GOLD,"" if done else id)
	add(v,"depart","领差出门")
	add(v,"close","合上采买单")
	return v

func _ledger(q: Dictionary, f: Dictionary) -> Dictionary:
	var v:=page(q,"B","公药行 · 旧引铃砂票","",
		"掌柜「引铃砂？那可是往驭兽铜铃里填的邪门玩意儿。你们百毒谷上月刚提走整整七封，怎么这月又来要？」\n三师弟「师父叫我顺道核对一下上月旧账，今儿只按新单子抓货。」",
		{},{"status":"公账八十文　旧票不扣钱"})
	grid(v,["......","......","......"],"找百毒谷的行头，核对同一行的封数。第三列为领货人。")
	for i in 3:
		for j in 2:
			var id: String=("row" if j==0 else "seal")+str(i)
			var hit: bool=i==1 and f.read[j]
			var label: String=LEDGER[i][j]
			if not hit: add(v,id,("查" if j==0 else "验")+label,{"hidden":true})
			for k in label.length():
				tile(v,1+3*j+k,i+1,label[k],TEAL if hit else GOLD,"" if hit else id)
		tile(v,6,i+1,["温","空","秦"][i],PINK if i==1 else DIM)
	if not f.read[0]: add(v,"line","按去处找账")
	elif not f.read[1]: add(v,"number","按封记核数")
	add(v,"copy","描下七个封记")
	return v

func _bill(f: Dictionary) -> String:
	var list:=[]
	for i in 2:
		var item: String=KINDS[i][f.kind[i]] if f.kind[i]>=0 else "未选"+LINE[i]
		list.append("%s %d%s"%[item,f.qty[i],UNITS[i]])
	return "　".join(list)+"　共 %d 文"%((f.qty[0]+f.qty[1])*10)

func _basket(q: Dictionary, f: Dictionary) -> Dictionary:
	var desc: String="差单要白封纸两刀，青口药罐六只。无论花色，每件十文。先验釉底，后过算盘。"
	if f.inspected: desc+="\n罐口朝下码成一排。底下都是白的，连个黑点都没有。"
	var v:=page(q,"C","公药行 · 对单封筐",ME,desc,
		{"paper":"挑纸与件数","jar":"挑罐与件数","inspect":"翻验罐底" if not f.inspected else "再看罐底","pack":"对单封筐"},{"status":_bill(f)})
	grid(v,[". ........",". ........"],"看成色，点数量。红色为与差单不符的行。点行头可重选。")
	for i in 2:
		var correct: bool=f.kind[i]==0 and f.qty[i]==TARGET[i]
		var id: String="paper" if i==0 else "jar"
		var color: String=TEAL if correct else (PINK if f.checked_bill else GOLD)
		tile(v,1,i+1,LINE[i],color,id)
		for j in 8:
			tile(v,3+j,i+1,("刀" if i==0 else "罐") if j<f.qty[i] else "·",color if j<f.qty[i] else DIM,id)
	return v

func _pick(q: Dictionary, f: Dictionary) -> Dictionary:
	var i: int=f.edit
	var v:=page(q,"C","点货 · "+LINE[i],ME,"白封纸两刀，青口药罐六只。选定颜色，再点数量。没对单，不动钱串。",
		{},{"status":_bill(f)})
	grid(v,["...  ...","        ","........"],"上行点品名，下行点件数，或用左右键调整。")
	for j in 2:
		var name: String=KINDS[i][j]
		var id: String="type"+str(j)
		add(v,id,name+(" · 已选" if f.kind[i]==j else ""))
		var short_name:=name.replace("药","")
		for k in 3:
			tile(v,1+5*j+k,1,short_name[k],TEAL if f.kind[i]==j else GOLD,id)
	for n in range(1,9):
		var id: String="count"+str(n)
		add(v,id,"点"+DIG[n]+UNITS[i],{"hidden":true})
		tile(v,n,3,DIG[n],TEAL if n==f.qty[i] else DIM,id)
	if f.qty[i]>0:
		add(v,"less","减一"+UNITS[i])
		link_key(v,"left","less")
	if f.qty[i]<8:
		add(v,"more","添一"+UNITS[i])
		link_key(v,"right","more")
	add(v,"basket","回封筐柜")
	return v

func _hub(q: Dictionary,f: Dictionary) -> Dictionary:
	var a:={}
	var description: String="货筐已经上了车。这趟差事要紧的东西，贴身藏着。"
	if f.get("helped",false):
		a.umbrella="回修伞摊" if f.get("opened",false) else "去西街修伞摊"
		description="唐铮拿三颗钉子换两条命。我手里多了一条不用在师父账上落名的路。"
	else:
		a.yard="去武堂看一眼" if not f.get("met",false) else ("回去接着压药" if f.get("deal",false) else "再去找唐铮")
		a.umbrella="看看修伞摊"
		if not f.get("met",false): description="两片碎藤飞出武堂夹道。街上没人停步。车在西头，武堂在东头。"
	a.cart="回车 · 查收讫票"
	return page(q,f.land,"街东与街西",ME,description,a,{"remote":true,"status":"公账已清　返程确认前均可折返"})

func present(s: Dictionary, q: Dictionary) -> Dictionary:
	var f: Dictionary=q.fort
	match q.phase:
		"f.gate":
			return page(q,"B","第五日 · 出谷的差事",SHI,"八十文公账，少了一文拿你自己的肉补，多出一文也得原封不动交回来。",{"down":"向南一步，查铁门上的差袋"},{"goal":"去谷口西侧铁门领差"})
		"f.open":
			return page(q,"B","差袋在门上",ME,"站在铁门跟前，差袋的绳结向里。袋口扎着一张采买单。",{"list":"展开采买单"})
		"f.duty": return _duty(q,f)
		"f.arrive":
			return page(q,"A","唐门外堡 · 一街刀声",ME,"车夫把鞭子横在膝头。酉时前交货，公药行在东面。武堂夹道还有武生拦着。",{"shop":"顺街去公药行","watch":"先打听武堂","umbrella":"先问修伞摊"},{"status":"差袋八十文　私钱未动"})
		"f.block":
			return page(q,"F","演武未散","","武生用刀背把夹道一封。「演武未散。买东西的，先去把货封了。」",{"shop":"去公药行"})
		"f.closed":
			return page(q,"D","修伞摊","","摊主把破伞一拢。「今日不接活。」",{"back":"回街口" if f.packed else "去公药行"})
		"f.shop":
			return page(q,"B","药行柜台",ME,"师父叫我找补引铃砂。单子上又没开。银钱一文不能短，先翻翻上月的旧账。",{"sand":"朝北打听引铃砂"})
		"f.ledger": return _ledger(q,f)
		"f.locate":
			var names:={}
			for i in 3:
				names[("row" if f.col==0 else "seal")+str(i)]=LEDGER[i][f.col]
			return page(q,"B","旧票 · "+("去处" if f.col==0 else "封记"),ME,"百毒谷，上月七封。选出相应的账行和封记。",names)
		"f.copy":
			return page(q,"B","收货一栏空着",ME,"早课药签上从没见过这味砂子……难不成我碗底那层黑点就是它？\n七道封记描在差单背面。砂子一粒不买。",{"goods":"收起旧票，转向封筐柜"},{"cue":"？"})
		"f.counter":
			return page(q,"C","算盘旁的两只筐","","掌柜「红口、青口，白封、黄封，价钱一样。你自己点，出了铺门可不兴换。」",{"select":"摊开新单点货"})
		"f.cart": return _basket(q,f)
		"f.pick": return _pick(q,f)
		"f.crash":
			return page(q,"C","碎藤飞出夹道","","教头「把唐铮的饭牌给我摘了！谁敢伸手扶他，明儿试刀就换谁去穿那副烂甲！」\n掌柜「听句劝，小哥，买药罐的少管武堂试甲的闲事。」",
				{"street":"拿好收讫票，出药行"},{"cue":"！","status":"公货已封　八十文全讫"})
		"f.hub": return _hub(q,f)
		"f.car":
			return page(q,"A","回谷车","", "收讫票夹在车辕上，筐封齐整。车夫把鞭子一提。「这就回？」",{"ticket":"检查收讫票","back":"等会儿，再转转"})
		"f.confirm":
			var warn: String="返谷后无法再替唐铮压药。"
			if f.get("helped",false):
				warn="半枚铜筹可以留着，下回获准进外堡再用。" if s.bag.get("半枚铜筹",0)>0 else "货已验过，私下换来的东西单独收好。"
			elif f.get("ready",false): warn+="盏还没交，药就白熬了。"
			return page(q,"A","酉时前，最后一趟",ME,"白封纸二刀，青口药罐六只。收讫八十文。\n"+warn,{"home":"确认返谷 · 本日不再出门","back":"取消，留在车边"},{"cue":"？"})
		"f.return":
			return page(q,"B","票据销清",SHI,"八十文公账，倒是一文不差。明早起来，把这六只青口罐上都贴好你自己的名签。\n三师弟「谷里就收了我一个新药童，他一口气备六只记我名字的罐子做什么……」",
				{"finish":"扛下货筐，回房行功"},{"cue":"……","spawn":"B","status":"外堡公差已销"})
	return {}


func _seal(s: Dictionary, q: Dictionary, f: Dictionary) -> void:
	var missing:=[]
	f["checked_bill"]=true
	for i in 2:
		if f.kind[i]!=0 or f.qty[i]!=TARGET[i]:
			missing.append(ORDER[i])
	if not missing.is_empty():
		s.note="与差单不符，钱串未拆。应为"+"、".join(missing)+"。"
		return
	if not f.inspected:
		s.note="罐底还没翻过。出了铺门就没法换了。"
		return
	if f.purse==80 and f.purse==(f.qty[0]+f.qty[1])*10 and once(q,"F02"):
		f["purse"]=0
		f["packed"]=true
		f["ticket"]=true
		f["land"]="C"
		q.phase="f.crash"

func act(s: Dictionary, q: Dictionary, id: String) -> void:
	var f: Dictionary=q.fort
	match q.phase:
		"f.gate":
			q.fort={"checked":[],"packed":false,"ticket":false,"purse":0,"read":[false,false],"kind":[-1,-1],"qty":[0,0],"checked_bill":false,"inspected":false}
			q.phase="f.open"
		"f.open": q.phase="f.duty"
		"f.duty":
			if id=="close": q.phase="f.open"
			elif id=="depart":
				if f.checked.size()<3:
					s.note="差袋里还有 %d 项没验。"%(3-f.checked.size())
				elif once(q,"F01"):
					f["purse"]=80
					q.map=4
					q.phase="f.arrive"
			else: f.checked.append(int(id.right(1)))
		"f.arrive": q.phase={"shop":"f.shop","watch":"f.block","umbrella":"f.closed"}[id]
		"f.block": q.phase="f.shop"
		"f.closed":
			f["land"]="D"
			q.phase="f.hub" if f.packed else "f.shop"
		"f.shop": q.phase="f.ledger"
		"f.ledger","f.locate":
			if id in ["line","number"]:
				f["col"]=int(id=="number")
				q.phase="f.locate"
			elif id=="copy":
				if f.read[0] and f.read[1]:
					s.facts["七封引铃砂"]=true
					q.phase="f.copy"
				else: s.note="抄错一行，回去怎么说？先核清百毒谷和七封。"
			else:
				var col:=int(id.begins_with("seal"))
				if id.ends_with("1"):
					f.read[col]=true
					s.note="百毒谷。收货栏竟没落名。" if col==0 else "七封，封印还新。"
				else: s.note="不是我们谷里的数。再查。"
				q.phase="f.ledger"
		"f.copy": q.phase="f.counter"
		"f.counter": q.phase="f.cart"
		"f.cart":
			if id in ["paper","jar"]:
				f["edit"]=int(id=="jar")
				q.phase="f.pick"
			elif id=="inspect":
				if f.kind[1]>=0 and f.qty[1]>0: f["inspected"]=true
				else: s.note="先挑好药罐，点清件数。"
			elif id=="pack": _seal(s,q,f)
		"f.pick":
			if id=="basket":
				q.phase="f.cart"
				return
			var i: int=f.edit
			if id.begins_with("type"): f.kind[i]=int(id.right(1))
			elif id.begins_with("count"): f.qty[i]=int(id.right(1))
			else: f.qty[i]+=1 if id=="more" else -1
			if i==1: f["inspected"]=false
		"f.crash": q.phase="f.hub"
		"f.hub":
			if id=="cart":
				q.phase="f.car"
			elif id=="umbrella":
				q.phase="m.stall" if f.get("helped",false) else "f.closed"
			elif f.get("deal",false):
				q.phase="m.resume"
			else:
				q.phase="m.investigate" if f.get("met",false) else "m.yard"
		"f.car":
			f["land"]="A"
			q.phase="f.confirm" if id=="ticket" else "f.hub"
		"f.confirm":
			if id=="back": q.phase="f.car"
			elif f.packed and f.ticket and f.purse==0 and once(q,"F06"):
				q.map=2
				s.facts["外堡公差已销"]=true
				q.fort={}
				q.phase="f.return"
		"f.return": evening(q)
