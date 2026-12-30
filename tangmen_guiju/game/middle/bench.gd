extends "ledger.gd"
## 调药与拆机台。每一盘独立验收；工序中的配方、装料与验杆并非三个夜格。
## 盘面有两种。转盘逐格循环，不限制尝试次数。手序盘按下物件、可撤回，拉杆才验。
const Plate = preload("workplate.gd")
const DIALS = {
	"melt1":[["左藤","中藤","右藤"],[["连","断"],["断","连"],["连","断"]],[1,1,1],
		"把三片蚀月藤转到能拼合缺跟印的那一面。左、右是断纹，中间一笔接起来。","B2 纹果盘。按藤片翻面，合纹后压 B4 冷闸。","冷格成形，留下一个靴印缺口。"],
	"melt2":[["藤一","藤二","藤三","霜绒"],[["左","右"],["左","右"],["左","右"],["左","右"]],[0,0,1,1],
		"藤绒各重一格。把第三片藤和霜绒一同移到右盘，等两边的秤杆平齐。","C2 只容两份重量。点一味，在左盘和右盘间换位。","两杆齐平，横销落下。"],
	"melt3":[["外圈","风门"],[["北","东","南","西"],["闭","一","二"]],[2,1],
		"蜕衣裹好旧脚箍，外圈上的三道补线要与朝下的凸齿重合。风只许进一档。","D2 每次转九十度，南为下。D4 风门逐档抬起。","药纹沿补线游过内扣。"],
	"melt4":[["脚箍","试靶"],[["右","中","左"],["外壳","内扣"]],[1,1],
		"把小木腿上的脚箍从 D2 移到中间秤格。只试内扣，别去掰坏外甲。","中格为 C2。木腿仍立，内扣松开才是对的。","金属圈滚落桌沿，木腿还立着。"],
	"swap1":[["左绳","右绳"],[["短","齐","长"],["短","齐","长"]],[1,1],
		"素囊贴好霜绒。两边绳扣下各有一道白影。左右都拉到齐字，囊才和旧样一样宽。","B2 放素囊，C2 与旧样叠在一起。各拉一格。","两道影子叠成了一道。"],
	"swap2":[["缺角","滑块"],[["右","左"],["零","一","二","三"]],[1,2],
		"师父的黑手套戴在左手。封脂压印的缺角需左右翻转，量囊秤原样在第二齿。","D2 缺角向左，C2 双钩平齐。","假囊挂起来分量正好。明夜起留意灰道。"],
	"yang3":[["镜片"],[["北","东","南","西"]],[2],
		"照魄砂嵌入 C2。案上冷焰投向北边的药架，把倒影转到脚下的 C4。","C4 在南，按镜片一次转九十度。","火光只留在纸背上。"],
	"trap1":[["左簧","中簧","右簧"],[["←","→"],["↓","↑"],["→","←"]],[1,1,1],
		"两边短齿都要指向中片，中片缺齿向北。转好再扣进 B2、C2、D2 三个槽。","三枚簧片可独立翻转。","三簧对齿，中央铃舌没有响。"],
	"trap3":[["拓片","拓边"],[["正","反"],["右","左"]],[1,1],
		"在转台上取回轮的封脂拓印。图上缺口在右，拓片翻面后，刻口正好在另一边。","翻到反面，让缺口朝左，压出半月。","封脂上的缺口正好能让一根反齿通过。"],
	"needle1":[["长针","短针"],[["外","内"],["外","内"]],[1,1],
		"长端入 B2，短端入 D2。两根针的缺口都该向里，互相咬住。","对照手记上的反刻图，合为一匣。","母针吞住子针，两端齐平。"],
	"needle4":[["袖匣","木靶"],[["离","贴"],["黑","白"]],[1,1],
		"把袖匣贴紧连弩东侧校线。压实后等木靶从黑格走进白格，试一次空扣。试针不会消耗实装。","只在白格验针。取回袖匣，一匣只有一击。","白格一响，匣中仍有子母两针。起手位置已刻在砖缝。"]
}
const SEQUENCES = {
	"swap3":[["旁路","压簧","松簧","换囊"],"badc",
		"按下卡簧，把旁路拨进废瓮。取真囊后原位挂假囊，再放开卡簧。","J 铜喉　换囊包含摘真、挂假两步。旁路必须先通。","真囊滑进废瓮。灰线停在 J，血室的烟不会再进人肺里。"],
	"yang1":[["长托","短托","中托"],"bca",
		"依火色由暗到亮，沿 B2、C2、D2 依序排开赤灯蕊。花托越短，光越暗。","最长的一枚最后落格。","三朵花的光逐级点亮。"],
	"yang2":[["亮侧","暗侧","中格"],"bac",
		"将两枚煦砂压在风口，先暗后亮，最后回到中格。正中的砂不发亮，才托得住镜片。","B4 是暗侧，D4 是亮侧。回中格 C3。","两颗煦砂一左一右，镜架停稳。"],
	"yang4":[["收影","退左","推纸"],"bca",
		"先从 C3 退到左边，再朝东把空白纸包推入刚才站的影格。等纸背有了火，才可收影。","B3 朝东推纸，C3 是影格。","一圈橙线在包上闭拢，火只烧了纸影。"],
	"trap2":[["下钉","左簧","右簧","上钉"],"bdcab",
		"从左簧起，上绕空钉到右簧。另一根走下钉，回到左簧。两根银丝应围成一个菱形。","B2 起，C1 与 C3 上下各一钉。末端要回到起点。","银丝分走两侧，没有蹭上铃舌。"],
	"trap4":[["提簧","推轨","锁轮","挂线"],"cdab",
		"按拆弩次序，插销锁轮、响线挂空钉、提主簧。等齿全退了，再把总轨推到缺口。","K 总轨　先让它不能动，再让它不能响。","尾齿退了一格，旧簧挂回暗槽。只是留位，还得再来一夜。"],
	"trap5":[["压盖","扣簧","试台","撤线"],"bdca",
		"暗改簧扣入总轨，撤掉替线。退回转台踩西缘，再回总轨压盖。","K 扣簧、撤线。M 西缘试动，K 封盖。","木傀升到一半被铜爪卡住，反齿已接通西踏簧。"],
	"needle2":[["验纸","左靶","藤叶","针匣"],"cdab",
		"在 B2 放蚀月藤，C2 搁针匣，D2 垫验纸，然后轻拉左侧的假靶。","只许纸上留下重合的一大一小两枚印。","两枚紫印合成一枚，母槽扣稳了。"],
	"needle3":[["空钉","试靶","簧片","回丝"],"cadb",
		"将 C1 簧片扣入 C2。银丝绕过左边空钉，回到 C3，拉一次空靶。","先扣簧，再绕钉回丝。空靶应当先响短簧再响长簧。","一短一长，两声都轻。等师父校弩再去对准砖缝。"]
}
const LETTERS = "abcd"

func code() -> String:
	return m.job+str(m.round)

func is_underground() -> bool:
	return code() in ["swap3","trap3","trap4","trap5","needle4"]

func bench_spot() -> String:
	if is_underground(): return "M" if code()=="trap3" else ("J" if code()=="swap3" else "K")
	return "K" if m.job in ["melt","swap","yang"] or code()=="needle2" else "L"

func bench_reset() -> void:
	m.active_part=""
	m.input=""
	m.dials=[]
	if DIALS.has(code()):
		for i in DIALS[code()][0].size(): m.dials.append(0)

func bench_view() -> void:
	var id := code()
	var labels: Array
	var can_check := true
	var line := str(NIGHT[m.job][0])+" · "+str(STAGES[m.job][m.round-1])
	var guard := "本夜验错过，不再加怀疑。" if m.noise else "首误验怀疑 +2。拉杆前可重摆。"
	var where := 5 if is_underground() else 2
	if DIALS.has(id):
		var spec: Array = DIALS[id]
		labels=spec[0]
		intro(where,bench_spot(),line,spec[3],guard)
		Plate.draw(self,id,labels,labels.size(),spec[4],true)
		for i in labels.size():
			var key := "set_"+LETTERS[i]
			var val: String = spec[1][i][m.dials[i]]
			cell(i+7,2,labels[i],SLATE,key)
			cell(i+7,3,val,MINT if m.dials[i]==spec[2][i] else GOLD,key)
			var action := "等木靶移动" if id=="needle4" and i==1 else "调"+str(labels[i])
			add(key,action+" · "+val)
		if id=="melt2": v.text+="\n左盘 %d　右盘 %d" % [m.dials.count(0),m.dials.count(1)]
	else:
		var spec: Array = SEQUENCES[id]
		labels=spec[0]
		var pattern: String = spec[1]
		var width := pattern.length()
		intro(where,bench_spot(),line,spec[2],guard)
		can_check = m.input.length()==width
		Plate.draw(self,id,labels,width,spec[3],can_check)
		for i in labels.size():
			var key := "set_"+LETTERS[i]
			cell(i+7,2,labels[i],GOLD,key if not can_check else "")
			if not can_check: add(key,labels[i],"放在第 %d 步" % (m.input.length()+1))
		for i in width:
			if i<m.input.length(): cell(i+7,3,labels[LETTERS.find(m.input[i])],MINT if m.help and m.input[i]==pattern[i] else WHITE)
			else: cell(i+7,3,str(i+1),SLATE)
		if not m.input.is_empty(): add("undo","撤回最后一步")
		if m.help: v.text+="\n次序 "+" → ".join(sequence_words(spec))
	if can_check:
		var msg: String = {"melt1":"压冷闸","melt2":"落横销","melt4":"验脚箍","needle4":"试空扣、收回袖匣","swap3":"试灰线","trap5":"试反齿"}.get(id,"压下验杆")
		add("verify",msg,guard)
	add("reset","重新摆盘")
	if not m.help and SEQUENCES.has(id): add("assist","重看手记的次序")
	if m.job=="yang":v.fx="火"

func sequence_words(spec: Array) -> Array:
	var out: Array = []
	for c in spec[1]: out.append(spec[0][LETTERS.find(c)])
	return out

func operate(key: String) -> bool:
	var id := code()
	var dial := DIALS.has(id)
	var spec: Array = DIALS[id] if dial else SEQUENCES[id]
	if key.begins_with("set_"):
		m.active_part=key.right(1)
		if dial:
			var idx := LETTERS.find(key.right(1))
			m.dials[idx] = (int(m.dials[idx])+1)%spec[1][idx].size()
		else: m.input+=key.right(1)
	elif key=="reset": bench_reset()
	elif key=="assist":m.help=true
	elif key=="undo":
		m.input=m.input.left(-1)
		m.active_part=m.input.right(1)
	elif key=="verify":
		var valid: bool = m.dials==spec[2] if dial else m.input==spec[1]
		if not valid:
			var charged := not bool(m.noise)
			if charged and not suspicion("工序误验",2): return false
			m.noise=true
			m.help=true
			bench_reset()
			var warning: String = {"melt4":"木腿折了。该试内扣。","needle4":"黑格空响，等白格再压。","swap3":"铜管回响，真囊弹回！"}.get(id,"扣齿不齐，退回本步。")
			note(warning+(" 警针落地，怀疑 +2。" if charged else " 不重复加疑。"))
			return false
		m.success = spec[5] if dial else spec[4]
		return true
	return false
