extends SceneTree
## 仅使用独立的测试档位，验证原版记录、损坏回退及失败后的两层重试。
const Run=preload("res://core/run.gd")
const Replay=preload("res://opening/replay.gd")
var game=Run.new()
var errors:=[]

func check(ok:bool,tag:String):
	if not ok:errors.append(tag)

func write_record(slot:String,record:Dictionary):
	var f=FileAccess.open(game.root+slot+".sav",FileAccess.WRITE)
	f.store_var(record)
	f.close()

func recover():
	game.fresh()
	var old=game.read_slot("auto")
	old.erase("trail")
	old.erase("backup")
	write_record("legacy",old)
	check(game.resume("legacy") and game.s.turn==0 and game.trail.is_empty(),"legacy")
	game.fresh()
	check(game.commit("read") and game.save("1"),"first manual save")
	check(game.commit("climb") and game.save("1"),"second manual save")
	var broken=game.read_slot("1")
	broken.retry.s.local={}
	write_record("1",broken)
	check(game.resume("1") and game.s.turn==1 and game.recovered.has("1"),"fallback")
	check(game.commit("climb") and game.save("1") and game.resume("1") and game.s.turn==2,"new primary")
	var f=FileAccess.open(game.root+"1.sav",FileAccess.WRITE)
	f.store_32(800)
	f.store_32(0)
	f.close()
	check(game.resume("1") and game.s.turn==1,"preserve good backup after truncation")
	check(game.past_node(0).s.turn==0 and game.past_node(-1).is_empty(),"node roundtrip")

func fatal():
	game.testing=true
	game.fresh()
	for id in Replay.new().route({"doses":["full","full","full","full","full","full","full"],"miss2":10}):
		if not game.commit(id) or game.fail_msg!="":break
	check(game.fail_msg=="提前夺舍","fatal route")
	var dawn=game.retry.duplicate(true)
	var before=game.before.duplicate(true)
	game.testing=false
	check(not game.save("auto"),"no fatal autosave")
	game.retry_from(before)
	check(game.s==before.s and game.s.VAR_SUSPICION<100,"undo last action")
	check(game.resume("auto") and game.retry==dawn and game.trail.size()==3,"dawn retained")
	game.retry_from(game.retry)
	check(game.s.local.phase=="a.dawn" and game.s.local.day==2,"same day restart")
	game.retry_from(game.past_node(1))
	check(game.s.local.day==1 and game.trail.size()==2 and game.past_node(2).is_empty(),"prune future")

func _initialize():
	game.root="user://checkpoint_tests/"
	recover()
	fatal()
	print("CHECKPOINTS ",errors.is_empty()," ",errors)
	quit(0 if errors.is_empty() else 1)
