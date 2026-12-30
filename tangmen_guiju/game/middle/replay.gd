extends RefCounted
## 测试可用的纯按键序列。不得向生产模块注入资源或修改存档。
const MORNING = "serve more more more more more more more more"
const EVIDENCE = "ledger left_wax right_wax shoe towel trace turn turn compare nightfall hook enter cross"
const TRAIL = "right up wait right right wait right right up right"
const PIT = "rake aim pull flip cloth press wait wait"
const DECISION = "ride back face more more more more more more more more more more"
const JOIN = "tell join teach pin wire spring rest"
const SOLO = "hide alone more more more more more"
const TOOLS = "send paper hook clip"
const SCALES = "seal bar study inside show hook0 hook3 hook2 hook0 hook1 hook2 hook3 hook1 check"
const VENT = "inside down left left left up up down right right up right check"
const SAND = "inside wipe up right up left up right right up"
const DESK = "desk drawer n5 n2 n3 names n0 n1 n2 plan flip1 rub beam left right bundle"
const TRUTH = "more more more more more more more exhale exhale exhale more more more"
const RESTORE = "inside down left left down right down left down pull inside shut left down left left up down down right right right up check inside hook1 hook3 hook2 hook1 hook0 hook2 hook3 hook0 cover check ladder reseal rope crooked"

static func split_ids(line: String) -> Array:
	return Array(line.split(" ",false))

static func to_decision() -> Array:
	return split_ids(" ".join([MORNING,EVIDENCE,TRAIL,PIT,"silent",DECISION]))

static func infiltration(ally: bool) -> Array:
	return split_ids(" ".join([TOOLS,"" if ally else "case",SCALES,VENT,SAND,DESK,TRUTH,"more more more more more" if ally else "more more more",RESTORE]))

static func before_calendar(ally: bool) -> Array:
	return to_decision()+split_ids(JOIN if ally else SOLO)+infiltration(ally)

## 入口按总案样例 S20、T35、K2。只选择界面公开的行动，不读写游戏内部状态。
const PLAN_A = [
	["duty","shade","train"], # D3
	["duty","stock","train"], # D4
	["duty","shade","melt"], # D5
	["duty","sun","melt"], # D6
	["duty","sun","melt"], # D7
	["market","idle","melt"], # D8
	["duty","copy","yang"], # D9
	["duty","copy","yang"], # D10
	["duty","scrap","yang"], # D11
	["duty","scrap","yang"], # D12
	["duty","stock","swap"], # D13
	["duty","scrap","swap"], # D14
	["sign","meal","trap"], # D15
	["duty","ash","swap"], # D16
	["duty","copy","trap"], # D17
	["duty","idle","trap"], # D18
	["sign","idle","train"], # D19
	["duty","window","train"], # D20
	["duty","idle","trap"], # D21
	["sign","idle","trap"], # D22
	["duty","idle","sleep"], # D23
	["duty","copy","needle"], # D24
	["sign","idle","needle"], # D25
	["duty","idle","needle"], # D26
	["duty","idle","train"], # D27
	["sign","idle","train"], # D28
	["duty","window","train"], # D29
	["duty","idle","needle"], # D30
]
const PLAN_B = [
	["duty","listen","rescue"], # D3
	["duty","scrap","rescue"], # D4
	["duty","stock","rescue"], # D5
	["duty","shade","train"], # D6
	["duty","shade","train"], # D7
	["duty","copy","train"], # D8
	["learn","idle","sleep"], # D9
	["duty","stock","melt"], # D10
	["market","idle","melt"], # D11
	["duty","copy","melt"], # D12
	["duty","scrap","melt"], # D13
	["duty","meal","swap"], # D14
	["duty","ash","swap"], # D15
	["sign","idle","swap"], # D16
	["duty","copy","needle"], # D17
	["duty","idle","needle"], # D18
	["sign","idle","needle"], # D19
	["duty","window","train"], # D20
	["duty","idle","needle"], # D21
	["sign","idle","train"], # D22
	["duty","idle","train"], # D23
	["duty","window","train"], # D24
	["sign","copy","train"], # D25
	["duty","idle","train"], # D26
	["sign","window","train"], # D27
	["duty","idle","sleep"], # D28
	["duty","idle","sleep"], # D29
	["sign","idle","sleep"], # D30
]
const DAY_GROUPS = {
	"herbs":["shade","sun","stock","scrap","market"],
	"cover":["copy","ash","window","learn"],
	"brothers":["listen","meal"]
}
const DAY_WORK = {
	"duty":"do2", "sign":"do2", "copy":"do1", "shade":"do1 do2 do1", "sun":"do1 do2",
	"stock":"do1 do2 do3", "scrap":"do2 do1", "ash":"do2", "window":"do1 do2 do3",
	"market":"street box collect coach", "learn":"pin wire spring",
	"listen":"out listen_in light light heavy align light light heavy",
	"meal":"out feed step wait wait"
}
const TRAIN = ["inhale exhale hold","inhale hold exhale","inhale exhale hold",
	"exhale hold inhale","inhale exhale hold","inhale exhale hold",
	"hold inhale exhale","inhale exhale hold","inhale exhale hold","exhale inhale hold"]
const ASSEMBLY = {
	"melt":["abc","cd","aab","ab"],"swap":["ab","abb","badc"],
	"yang":["bca","bac","aa","bca"],"trap":["abc","bdcab","ab","cdab","bdca"],
	"needle":["ab","cdab","cadb","ab"]
}
const RESCUE_START = "out crank handle port star port"
const RESCUE = [
	"right down down right push down left up up left lift",
	"right up right right down right down drain wait wait up brace tie left up left left down left lift",
	"right up right right down right right unlock wrap more more more more left left up left left down left lift shelter"
]
const EXAM = {
	"查房":"offer line1 line2 line1 finish",
	"号脉":"offer line1 slow slow gasp stop submit finish",
	"加料药汤":"offer line2 line1 line2 line1 finish"
}

static func day_job(key:String, repeat_job:bool=false) -> Array:
	var result := []
	for group in DAY_GROUPS:
		if key in DAY_GROUPS[group]:result.append(group)
	result.append_array([key,"accept"])
	if key!="idle":
		if repeat_job:result.append("repeat")
		else:result.append_array(split_ids("begin "+DAY_WORK[key]))
	return result

static func craft(key:String, nth:int) -> Array:
	var underground:= (key=="swap" and nth==3) or (key=="trap" and nth>=3) or (key=="needle" and nth==4)
	var duct:= underground and key=="swap"
	var result:=["go"]
	if underground:result.append_array(split_ids("time up up up up up up descend go"))
	if duct:result.append_array(split_ids("time right right right time right right right seat"))
	for letter in ASSEMBLY[key][nth-1]:
		result.append("set_"+letter)
		if key=="trap" and nth==5 and letter=="c": result.append_array(["pedal","cap"])
	result.append_array(["verify","pack"])
	if duct:result.append_array(split_ids("time left left left time left left left"))
	if underground:result.append_array(split_ids("screen time down down down down down down"))
	return result

static func night_job(key:String, nth:int=1) -> Array:
	var result:=[]
	if key in ["melt","swap","yang"]:result.append("poison")
	if key in ["trap","needle"]:result.append("devices")
	result.append_array([key,"accept"])
	match key:
		"train":
			result.append_array(split_ids("sit "+TRAIN[nth-1]+" finish"))
			if nth==10:result.append("reply")
		"rescue":
			result.append_array(split_ids(RESCUE_START+" "+RESCUE[nth-1]))
		"sleep":pass
		_: result.append_array(craft(key,nth))
	return result

static func day_start(day:int) -> Array:
	return split_ids("today more more more more" if day==3 else "today")

static func schedule(branch:String) -> Array:
	var days := []
	var counts := {}
	var did := {}
	for d in range(3,31):
		var tasks:Array = PLAN_A[d-3] if branch=="A" else (PLAN_B[d-3] if branch=="B" else ["duty","idle","sleep"])
		var ids:=day_start(d)
		for k in tasks.slice(0,2):
			ids.append_array(day_job(k,did.has(k) and k not in ["meal","listen","market","learn"]))
			did[k]=true
			if k in ["market","learn"]:break
		var night:String=tasks[2]
		counts[night]=int(counts.get(night,0))+1
		ids.append_array(night_job(night,counts[night]))
		var exam:=""
		if branch=="A" and d in [16,19,22,25,28]:exam="查房"
		if branch=="B":
			if d in [16,19,22,25,30]:exam="查房"
			if d==27:exam="号脉"
		if exam!="":ids.append_array(split_ids(EXAM[exam]))
		ids.append("advance")
		days.append(ids)
	return days

## 不含主控调用的 _start，最后一个 enter 是中篇移交按钮。
static func route(branch:String="A") -> Array:
	assert(branch in ["A","B","C"])
	var result:=before_calendar(branch=="A")+["return"]
	for ids in schedule(branch):result.append_array(ids)
	result.append_array(["door","report","back","enter"])
	return result
