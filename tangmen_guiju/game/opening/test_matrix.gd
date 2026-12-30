extends SceneTree
## All 3^7 bowl sequences × both ways to handle the packet. Branch only by
## copying a reached state, never by editing a gameplay value. Non-bowl inputs
## are held constant, with the zero-breath routes through both night patrols.
const Story=preload("res://opening/module.gd")
const Replay=preload("res://opening/replay.gd")
const Run=preload("res://core/run.gd")
var story=Story.new()
var replay=Replay.new()
var inputs:=0
var sequences:=0
var ends:=0
var tiers:=[0,0,0]
var failed:=false
var mornings:={}
var afternoons:={}
var endings:={}
var doses:={}
var nights:={}
var meditations:={}

func test(value: bool, s: Dictionary, reason: String) -> bool:
	if not value and not failed:
		failed=true
		printerr("MATRIX FAILURE ",reason," · day ",s.local.day," · ",s.local.phase," · ",s.local.doses)
	return not failed

func play(s: Dictionary, path: Array) -> bool:
	for id in path:
		story.apply(s,id)
		inputs+=1
	return test(s.failed=="",s,"unexpected early death")

func check_final(s: Dictionary, body: int, mark: int, suspicion: int) -> void:
	sequences+=1
	for use in [true,false]:
		var saved: Dictionary=s.duplicate(true)
		var imprint:=maxi(0,mark-4) if use else mark
		var tier:=0 if imprint<6 else (1 if imprint<10 else 2)
		var key:=str(tier)+("A" if use else "B")
		if not endings.has(key): endings[key]=replay.split(replay.bells(imprint,not use))
		if not play(saved,["use" if use else "save"]):return
		if not test(saved.local.mark==imprint and saved.local.body==body and saved.VAR_SUSPICION==suspicion,saved,"packet delta"):return
		if not play(saved,afternoons[7]) or not play(saved,meditations[7]):return
		if not test(saved.local.phase=="e.coin" and saved.local.level==3,saved,"must end on third layer"):return
		if not play(saved,endings[key]):return
		if not test(saved.next and saved.local.phase=="e.end" and saved.facts.has_all(["试铃已验","备饭三份"]),saved,"handoff"):return
		if not test(saved.VAR_TRUST_GU==35 and saved.VAR_KARMA_TAN==0 and not saved.FLAG_ROUTE_ALLY,saved,"unrelated flags"):return
		tiers[tier]+=1
		ends+=1

func follow(s: Dictionary, day: int, body: int, mark: int, suspicion: int) -> void:
	if failed:return
	if not play(s,mornings[day]):return
	if not test(s.local.phase=="r.choose" and s.local.day==day,s,"missed dose"):return
	for id in ["full","half","purge"]:
		var saved:=s.duplicate(true)
		var result:=[0,0,0]
		match id:
			"full": result=[mini(body+2,12),mini(mark+2,14),maxi(suspicion-3,0)]
			"half": result=[mini(body+1,12),mini(mark+1,14),suspicion+4]
			"purge": result=[maxi(body-1,1),maxi(mark-2,0),suspicion+9]
		if not play(saved,doses[id]):return
		if not test([saved.local.body,saved.local.mark,saved.VAR_SUSPICION]==result,saved,"bowl formula"):return
		if not test(saved.local.doses.size()==day and saved.local.doses.back()==id,saved,"day booking"):return
		if day==7:
			if not test(saved.local.phase=="r.powder" and saved.local.powder,saved,"packet timing"):return
			check_final(saved,result[0],result[1],result[2])
		else:
			if not play(saved,afternoons[day]) or not play(saved,meditations[day]) or not play(saved,nights[day]):return
			if not test(saved.local.phase=="a.dawn" and saved.local.day==day+1,saved,"end of day"):return
			if day in [2,4]:
				var expected:=0 if result[0]<4 else (1 if result[0]<8 else 2)
				if not test(saved.local.lantern.air==expected and saved.local.lantern.fails==0,saved,"breath reserve"):return
			follow(saved,day+1,result[0],result[1],result[2])
		if failed:return

func _initialize() -> void:
	var host=Run.new()
	host.testing=true
	host.fresh()
	var s: Dictionary=host.s.duplicate(true)
	var options:={"fort":"skip","favors":0}
	for d in range(1,8):
		mornings[d]=replay.split(replay.morning(d,options))
		afternoons[d]=replay.split(replay.afternoon(d,options))
		meditations[d]=replay.split(replay.evening(d,options))
		nights[d]=replay.split(replay.night(d,options))
	for id in ["full","half","purge"]:doses[id]=replay.split(replay.drink(id)+" leave")
	if play(s,replay.prologue()):follow(s,1,5,0,0)
	test(sequences==2187 and ends==4374 and 0 not in tiers,s,"incomplete sweep")
	print("Bowl sweep · ",sequences," sequences / ",ends," day-seven handoffs / ",inputs," shared-prefix actions / low-mid-high ",tiers," · ", "FAIL" if failed else "OK")
	quit(1 if failed else 0)
