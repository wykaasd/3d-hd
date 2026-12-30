extends RefCounted
## Public inputs only. No access to game state or internal transition helpers.
const SIMPLE_PROLOGUE := "read climb paper ferry soup mark take ask hold right north insert wear enter"
const DOUBLE_SHOT := "right look left gather aim cast3 right right right right right right up look aim cast10 up up up up up up right right right"
const FIGURE := "take enter observe powder eyes up right right right pin give stone press claim leave"
const SIGN := "show listen silver send seal0 seal1 seal2 stamp sign receipt gate depart"
const GATE := "report hand scorpion rise yield up up up up follow sew sleep quiet dawn"

func prologue(extended: bool = false) -> Array:
	var script := []
	if not extended:
		script = [SIMPLE_PROLOGUE, DOUBLE_SHOT, FIGURE, SIGN, GATE]
	else:
		script = [
			"climb paper inn soup mill ferry mark take pack wait right north insert wear enter",
			"right look right right gather aim cast1 aim cast2 gather aim cancel aim cast3",
			"right right right right right right up up up up gather look aim cast10",
			"up up up up up up right right right",
			"take enter powder miss right hit powder cancel end powder eyes down right right right pin give",
			"ladder return here press again claim leave show listen years send seal2 seal0 seal1 stamp sign receipt",
			"mist left wait left left left left cross wait wait right right right right gate back gate depart",
			"report hand scorpion rise yield up up up up lock follow sew check sleep quiet dawn"
		]
	return Array(" ".join(script).split(" ",false))


const STANDARD := ["half","full","purge","full","full","full","half"]
const RECIPES := [
	"", "bed0 slot0 bed1 slot1", "bed1 slot0 bed2 slot1", "bed0 slot0 bed2 slot1",
	"bed2 slot0 bed1 slot1","bed2 slot0 bed0 slot1","bed1 slot0 bed0 slot1","reuse"
]
const VENT := ["","open shut shut","shut open shut","open open shut","shut shut open","shut open open","open shut open","open open shut"]
const TRACE := ["","up right down left","up right down left","left down right up","left down right up","right up left down","right up left down","right up left down"]
const AFTER := [
	"","sign bucket take vertical across vertical water rim wall base again rub",
	"help flip twine lay hole0 hole3 hole1 hole2 tie give go",
	"flip west east finish",
	"help take set right right read soft soft hard give go",
	"","help weigh to_right take lay pad1 give answer go",
	"flip jar1 jar2 jar3 jar4 jar5 jar6 jar7 take"
]
const NIGHT1 := "lamp up up up up up right right read shade wait light left left down down down down down hang sleep"
const NIGHT2 := "lamp shine shade enter"
const NIGHT4 := "lamp print midnight shine shade enter"
const NIGHT5 := "thread lining dot1 dot2 dot3 dot4 dot5 dot6 dot7 stitch listen sleep"
const NIGHT6 := "get step drug back cups bottom back clear put"
const ERRAND := "down list check0 check1 check2 depart shop sand row1 seal1 copy goods select paper type0 count2 basket jar type0 count6 basket inspect pack street"
const REMEDY := "yard closer kneel armor back bracelet back deal agree tray wax0 rune0 wax1 rune1 wax2 rune2 up right right down press press press deliver carry listen ask street"
const BUY := "umbrella inside right right right right right right turn"
const EXIT := "cart ticket home finish"

func split(src: String) -> Array:
	return Array(src.split(" ",false))

func duty(mode: String="shell", extended: bool=false) -> String:
	var todo: Array=[ERRAND]
	if extended:
		todo=[
			"down list depart check1 close list check0 check2 depart watch shop sand row0 line row1 copy number seal2 seal1 copy goods select",
			"inspect paper type1 count1 more basket jar type1 count6 basket inspect pack",
			"paper type0 basket jar type0 count8 less less basket pack inspect pack street cart ticket back back umbrella back"
		]
	if mode!="skip":
		if extended:
			todo.append("yard leave yard closer kneel bracelet back decline flip yard armor back deal agree tray wax0 rune2 wax1 drop")
			todo.append("wax2 rune2 wax1 pause yard resume rune1 wax0 rune0 right down up reset up right down right press loose pause yard resume resume press press pause")
			if mode=="abandon":
				todo.append(EXIT)
				return " ".join(todo)
			todo.append("yard resume deliver carry listen ask street")
		else:
			todo.append(REMEDY)
		if mode!="keep":
			todo.append("umbrella inside turn left leave umbrella inside left left left left left turn" if extended else BUY)
			if extended: todo.append("view0 back view1 back leave umbrella inside")
			if mode in ["shell","moss"]:
				todo.append("view0 buy" if mode=="shell" else "view1 buy")
			todo.append("leave")
			if extended: todo.append("umbrella inside view0 back view1 back leave")
	todo.append(EXIT)
	return " ".join(todo)

func morning(day: int, o: Dictionary={}) -> String:
	var extra: bool=o.get("extra",false)
	var ret:=["rise"]
	match day:
		1: ret.append("three wipe book keep")
		2: ret.append("compare cw verify keep")
		4: ret.append("paper prove cw cw wait_out washed return" if extra else "paper prove wait_out washed return")
		6: ret.append("turn jar1 jar2 jar3 jar4 jar5 jar6 keep")
	ret.append("slip harvest")
	if extra and day==1: ret.append("lesson bed2 leave bed2 slot0 bed1 slot1 seal")
	ret.append(RECIPES[day])
	ret.append("seal fire feed0 feed1")
	ret.append(VENT[day])
	ret.append("serve scrap copy" if day==5 else "serve bowl")
	if day in [4,5,6]: ret.append("carry")
	return " ".join(ret)

func drink(id: String) -> String:
	return id+" prepare "+("approach dispose approach return " if id!="full" else "")+"submit"

func afternoon(day: int, o: Dictionary={}) -> String:
	var extra: bool=o.get("extra",false)
	if day==5: return duty(o.get("fort","shell"),extra)
	if day in [2,4,6]:
		if (int(o.get("favors",7)) & (1 << (day/2-1)))==0: return "later pass"
		if extra:
			match day:
				2: return "help flip twine lay hole1 hole0 put_down later back hole3 hole1 hole2 tie give go"
				4: return "help take set left left read hard soft soft hard give go"
				6: return "help weigh to_right take lay pad0 pad1 give answer go"
	return AFTER[day]

func evening(day: int, o: Dictionary={}) -> String:
	var chant: String=TRACE[day]
	if o.get("extra",false) and day in [2,4,6,7]: chant="repeat"
	if day>=6: chant+=" again light" if o.get("extra",false) else " open light"
	return "sit "+chant+" rest"

func bells(mark: int, extended: bool=false) -> String:
	var grip: String="step hold release" if mark>=10 else ("hold release" if mark>=6 else "release")
	if extended and mark>=6: grip="release "+grip
	var bowl: String="drug tap fist "+grip+" take"
	var bowls: String=bowl+" old tap fist" + " take" if extended else "old tap fist take "+bowl
	return "coin "+bowls+" wrap ask step pick flip "+("meal3 cover meal1 meal2" if extended else "meal1 meal2 meal3")+" cover hide morning"

func night(day: int, o: Dictionary={}, mark: int=4) -> String:
	var extra: bool=o.get("extra",false)
	match day:
		1: return NIGHT1 if not extra else "lamp hang up up down up up up up right right read shade wait light left left down down down down down hang sleep"
		2:
			var n:=NIGHT2+" "+"up right retry ".repeat(o.get("miss2",0))
			if extra: n+="exit enter toggle toggle "
			else: n+="wait wait "
			n+="up right up "+("far near" if extra else "near far")+" overlap duck back return "
			return n+("bed " if extra else "")+"hang sleep"
		3:
			if extra:
				return "hear open inspect arm dart ask never shut refuse herbs pick bed1 slot0 bed0 slot1 seal stoke join field pick bed2 slot0 seal stoke join swap join take push loose inside look left right left left left left left door sleep"
			return "hear open inspect dart arm card ask cover shut herbs pick bed0 slot0 bed2 slot1 seal stoke test join take push inside left left left left left door sleep"
		4:
			var n:=NIGHT4+" "+"wait up up retry ".repeat(o.get("miss4",0))
			return n+"wait wait wait up up up wait up up up up hand sign "+("latch " if extra else "")+"back return hang sleep"
		5: return NIGHT5 if not extra else "thread lining dot7 stitch dot5 dot3 dot1 dot2 dot6 dot4 stitch listen sleep"
		6: return NIGHT6 if not extra else "get step cups back drug back clear put"
		7: return bells(mark,extra)
	return ""

## Master replay. Every element is an actual public action ID. Stop on chapter
## transition or failure. Use segments() for a route grouped by in-game phase.
func segments(o: Dictionary={}) -> Array:
	var result:=[{"day":0,"part":"prologue","ids":prologue(o.get("extra",false))}]
	var doses: Array=o.get("doses",STANDARD)
	var mark:=0
	for day in range(1,8):
		var id: String=doses[day-1]
		mark=clampi(mark+{"full":2,"half":1,"purge":-2}[id],0,14)
		var end: String=" leave"
		if day==7:
			if o.get("powder",true):
				end+=" use"
				mark=maxi(0,mark-4)
			else: end+=" save"
		var stages:={"morning":morning(day,o),"drink":drink(id)+end,"afternoon":afternoon(day,o),"evening":evening(day,o),"night":night(day,o,mark)}
		for key in stages:
			result.append({"day":day,"part":key,"ids":split(stages[key])})
	return result

func route(o: Dictionary={}) -> Array:
	var result:=[]
	for item in segments(o): result.append_array(item.ids)
	return result

func full(o: Dictionary={}) -> Array:
	return route(o)


## S20 T35 K2 is the coordinated continuation fixture. It is reached entirely
## through regular public inputs (two full bowls then five half bowls, T01+T03).
func campaign() -> Array:
	return route({"doses":["full","full","half","half","half","half","half"],"favors":5})
