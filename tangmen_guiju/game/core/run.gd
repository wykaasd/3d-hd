extends RefCounted

const PARTS = ["res://opening/module.gd","res://middle/module.gd","res://finale/module.gd"]
const KIT = {
	"ITEM_POISON_MELT":"化筋散","ITEM_POISON_SWAP":"掉包毒囊","ITEM_POISON_YANG":"纯阳烈火散",
	"ITEM_MECH_TRAP":"密室暗改机括","ITEM_MECH_NEEDLE":"淬毒子母针","STATE_CHANGCHUN_LV4":"长春功四层","ITEM_CULT_TALISMAN":"残缺火球符"
}
const VERSION = 1
var parts = []
var s := {}
var v := {}
var before := {}
var retry := {}
var markers := {}
var entries := []
var marks := []
var last_position := []
var fail_msg := ""
var root := "user://saves/"
var write_ok := true
var testing := false

func _init():
	for file in PARTS:
		parts.append(load(file).new() if ResourceLoader.exists(file) else null)

func fresh() -> void:
	s = {"index":0,"local":{},"bag":{},"facts":{},"rescued":false,"cage_saved":false,"ending":"","next":false,"failed":"","note":"",
		"VAR_SUSPICION":0,"VAR_TRUST_GU":-20,"VAR_KARMA_TAN":0,"FLAG_ROUTE_ALLY":false,"turn":0}
	for k in KIT: s[k] = false
	entries = []
	marks = []
	before = {}
	retry = {}
	markers = {}
	fail_msg = ""
	last_position = []
	parts[0].apply(s,"_start")
	update_view()
	checkpoint(true)

func update_view():
	v = parts[int(s.index)].view(s) if s.ending=="" else {}
	if v.is_empty(): return
	v.at = str(v.at).strip_edges().to_upper()
	v.map = int(v.map)
	if not v.has("remote"): v.remote = false
	if v.has("board"): v.remote = true

func visible_actions() -> Array:
	var result = []
	for a in v.get("actions",[]):
		if not a.get("hidden",false):result.append(a)
	return result

func choice(id:String) -> Dictionary:
	for a in v.get("actions",[]):
		if a.id==id: return a
	return {}

func add_line(who:String,line:String):
	if line.strip_edges()=="":return
	var pair = [who,line]
	if entries.is_empty() or entries.back()!=pair: entries.append(pair)
	if entries.size()>120:entries.pop_front()

func commit(id:String, pos:Array=[]) -> bool:
	if s.is_empty() or not fail_msg.is_empty() or not s.ending.is_empty(): return false
	var act = choice(id)
	if act.is_empty() or act.get("disabled",false):return false
	last_position=pos.duplicate()
	before=snap()
	var oldmap:int = v.map
	var oldact:String = v.act
	add_line(str(v.get("speaker","")) if not str(v.get("speaker","")).is_empty() else str(v.title),str(v.text))
	if str(act.label) not in ["继续","下一句","下一页"]:add_line("所选",act.label)
	var suspicion:int=s.VAR_SUSPICION
	s.note=""
	s.failed=""
	s.next=false
	s.turn+=1
	parts[s.index].apply(s,id)
	s.VAR_SUSPICION=clampi(int(s.VAR_SUSPICION),0,100)
	s.VAR_TRUST_GU=clampi(int(s.VAR_TRUST_GU),-20,100)
	s.VAR_KARMA_TAN=clampi(int(s.VAR_KARMA_TAN),0,3)
	if s.VAR_SUSPICION!=suspicion:
		marks.append("%s  %s   %+d  →  %d" % [v.title,act.label,s.VAR_SUSPICION-suspicion,s.VAR_SUSPICION])
		if marks.size()>3:marks.pop_front()
	if s.VAR_SUSPICION>=100 or s.get("failed","")!="":
		fail_msg="提前夺舍" if s.VAR_SUSPICION>=100 else str(s.failed)
		return true
	if s.note!="":add_line("记",s.note)
	if s.next and s.index<2:
		s.index+=1
		s.local={}
		s.next=false
		parts[s.index].apply(s,"_start")
	if not s.ending.is_empty():
		add_line("终局",s.ending)
		save("auto")
		return true
	update_view()
	if oldmap!=v.map:last_position=[]
	checkpoint(oldact!=v.act)
	return true

func snap()->Dictionary:
	return {"s":s.duplicate(true),"pos":last_position.duplicate(),"log":entries.duplicate(true),"marks":marks.duplicate(),"name":v.get("act","") + " · " + v.get("title","")}
func rewind(data:Dictionary) -> bool:
	if data.is_empty():return false
	var d=data.duplicate(true)
	s=d.s
	last_position=d.pos
	marks=d.marks
	entries=d.log
	fail_msg=""
	update_view()
	before={}
	return true

func checkpoint(new_act:bool):
	if v.is_empty():return
	var stamp = str(v.get("checkpoint",""))
	if new_act:markers[v.act]=snap()
	if stamp!="" and stamp!=s.get("last_checkpoint",""):
		s.last_checkpoint=stamp
		retry=snap()
		retry.name=v.act+" · "+stamp
	elif new_act:
		retry=snap()
	# 锁定第二幕答复前的岔路，以及进入月圆血室的快照。
	if v.act=="第二幕" and not markers.has("抉择"):
		for a in v.actions:
			if "隐瞒" in a.label or "不告诉" in a.label or "口述" in a.label:
				markers["抉择"]=snap()
				break
	if new_act and v.act=="第四幕":markers["赴约"]=snap()
	save("auto")

func retry_from(data:Dictionary):
	if rewind(data):
		if v.get("act","")!="第四幕" or str(v.get("checkpoint",""))!="":retry=snap()
		for k in markers.keys():
			if markers[k].s.turn>s.turn:markers.erase(k)
		if retry.get("s",{}).get("turn",0)>s.turn:retry=snap()
		save("auto")

func save(slot:String)->bool:
	if testing:return true
	if s.is_empty() or fail_msg!="":return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var name=root+slot+".sav"
	var tmp=name+".writing"
	var rec={"version":VERSION,"data":snap(),"retry":retry,"markers":markers,"before":before,"date":Time.get_datetime_string_from_system(false,true)}
	var f=FileAccess.open(tmp,FileAccess.WRITE)
	if f==null:
		write_ok=false
		return false
	f.store_var(rec)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if ok:
		var dir=DirAccess.open(root)
		if dir.file_exists(slot+".sav"):
			if dir.file_exists(slot+".bak"):dir.remove(slot+".bak")
			ok=dir.rename(slot+".sav",slot+".bak")==OK
		if ok:ok=dir.rename(slot+".sav.writing",slot+".sav")==OK
	write_ok=ok
	return ok

func read_slot(slot:String)->Dictionary:
	for ext in [".sav",".bak"]:
		var path=root+slot+ext
		if not FileAccess.file_exists(path):continue
		var f=FileAccess.open(path,FileAccess.READ)
		if f==null:continue
		if f.get_length()<8 or f.get_length()>16000000:continue
		var rec=f.get_var(false)
		f.close()
		if typeof(rec)==TYPE_DICTIONARY and rec.get("version",0)==VERSION and rec.has_all(["data","before","markers","retry","date"]):
			var d=rec.data
			if d is Dictionary and d.has_all(["s","pos","marks","log","name"]) and d.s is Dictionary and d.s.has_all(["index","bag","local","facts","turn","ending"]) and int(d.s.index) in [0,1,2]:
				rec.backup=ext==".bak"
				return rec
	return {}

func resume(slot:String)->bool:
	var rec=read_slot(slot)
	if rec.is_empty():return false
	if not rewind(rec.data):return false
	before=rec.before
	retry=rec.retry
	markers=rec.markers
	return true
