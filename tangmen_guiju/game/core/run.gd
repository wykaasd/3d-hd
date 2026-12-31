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
var trail := []
var entries := []
var marks := []
var last_position := []
var excursion := {}
var fail_msg := ""
var root := "user://saves/"
var write_ok := true
var recovered := {}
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
	trail = []
	fail_msg = ""
	last_position = []
	excursion = {}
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
	excursion.clear()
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
		if s.VAR_SUSPICION>=100:
			# 漏卯与当步行动可以分两笔结算，优先显示章节实际记下的风险来源。
			var costs=s.facts.get("提前夺舍·最后三笔",s.local.get("recent",[]))
			if not costs.is_empty():marks=costs.duplicate()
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
	if oldmap!=v.map and last_position.size()==3:
		# Existing slots use district-relative coordinates. Keep the same
		# physical point on a new story page, including its autosave.
		var layout=preload("res://world/layout.gd")
		var shift:Vector3=layout.origin(oldmap)-layout.origin(v.map)
		last_position=[last_position[0]+shift.x,last_position[1],last_position[2]+shift.z]
	checkpoint(oldact!=v.act)
	return true

func snap()->Dictionary:
	var label = "终局 · "+s.ending if s.ending!="" else v.get("act","") + " · " + v.get("title","")
	return {"s":s.duplicate(true),"pos":last_position.duplicate(),"excursion":excursion.duplicate(true),"log":entries.duplicate(true),"marks":marks.duplicate(),"name":label}
func rewind(data:Dictionary) -> bool:
	if data.is_empty():return false
	var d=data.duplicate(true)
	s=d.s
	last_position=d.pos
	excursion=d.get("excursion",{}) if preload("res://world/passages.gd").valid_save(d.get("excursion")) else {}
	marks=d.marks
	entries=d.log
	fail_msg=""
	update_view()
	before={}
	return true

func checkpoint(new_act:bool):
	if v.is_empty():return
	var stamp = str(v.get("checkpoint",""))
	if stamp!="" and stamp!=s.get("last_checkpoint",""):
		s.last_checkpoint=stamp
		retry=snap()
		retry.name=stamp if stamp.begins_with(v.act+" · ") else v.act+" · "+stamp
		# 旧晨档不随新行动变化。只封存一次，避免每走一格重新序列化几十份见闻。
		var raw=var_to_bytes(retry)
		trail.append({
			"name":retry.name,"turn":s.turn,"risk":s.VAR_SUSPICION,
			"size":raw.size(),"bytes":raw.compress(FileAccess.COMPRESSION_ZSTD)
		})
	elif new_act:
		retry=snap()
	if new_act:markers[v.act]=snap()
	# 锁定第二幕答复前的岔路，以及进入月圆血室的快照。
	if v.act=="第二幕" and not markers.has("抉择") and not choice("tell").is_empty() and not choice("hide").is_empty():
		markers["抉择"]=snap()
	if new_act and v.act=="第四幕":markers["赴约"]=snap()
	save("auto")

func past_node(index:int)->Dictionary:
	if index<0 or index>=trail.size():return {}
	var item=trail[index]
	var bytes:PackedByteArray=item.bytes.decompress(item.size,FileAccess.COMPRESSION_ZSTD)
	if bytes.size()!=item.size:return {}
	var data=bytes_to_var(bytes)
	if not _valid_snap(data) or data.s.turn!=item.turn:return {}
	return data

func retry_from(data:Dictionary):
	# 满百后改选上一步，仍可回当天清晨。主动选旧节点则以该处为新起点。
	var undo=not fail_msg.is_empty() and data==before
	if rewind(data):
		if not undo or retry.is_empty() or retry.s.turn>s.turn:retry=data.duplicate(true)
		for k in markers.keys():
			if markers[k].s.turn>s.turn:markers.erase(k)
		while not trail.is_empty() and trail.back().turn>s.turn:trail.pop_back()
		save("auto")

func save(slot:String)->bool:
	if testing:return true
	if s.is_empty() or fail_msg!="":return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(root))
	var name=root+slot+".sav"
	var tmp=name+".writing"
	var rec={"version":VERSION,"data":snap(),"retry":retry,"markers":markers,"before":before,"trail":trail,"date":Time.get_datetime_string_from_system(false,true)}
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
			if recovered.has(slot):
				# 主档损坏时，不能用损坏的文件覆盖仅存的备份。
				ok=dir.remove(slot+".sav")==OK
			else:
				if dir.file_exists(slot+".bak"):dir.remove(slot+".bak")
				ok=dir.rename(slot+".sav",slot+".bak")==OK
		if ok:ok=dir.rename(slot+".sav.writing",slot+".sav")==OK
	if ok:recovered.erase(slot)
	write_ok=ok
	return ok

func _valid_snap(d)->bool:
	if not d is Dictionary or not d.has_all(["s","pos","marks","log","name"]):return false
	if not d.name is String or not d.pos is Array or d.pos.size() not in [0,3] or not d.marks is Array or not d.log is Array:return false
	var state=d.s
	if not state is Dictionary or not state.has_all(["index","local","bag","facts","turn","ending","note","VAR_SUSPICION","VAR_TRUST_GU","VAR_KARMA_TAN","FLAG_ROUTE_ALLY","rescued","cage_saved"]):return false
	if not state.index is int or state.index not in [0,1,2] or not state.turn is int or not state.ending is String:return false
	if not state.local is Dictionary or not state.bag is Dictionary or not state.facts is Dictionary or not state.has_all(KIT.keys()):return false
	return state.local.has(["phase","part","mode"][state.index])

func _valid_record(rec)->bool:
	if not rec is Dictionary or rec.get("version",0)!=VERSION or not rec.has_all(["data","before","markers","retry","date"]):return false
	if not _valid_snap(rec.data) or not _valid_snap(rec.retry) or not rec.markers is Dictionary:return false
	if not rec.before is Dictionary or not rec.before.is_empty() and not _valid_snap(rec.before):return false
	for key in rec.markers:
		if not key is String or not _valid_snap(rec.markers[key]):return false
	# 原版 v1 只有最近的节点，可直接延续，新晨档从下一处开始积累。
	if not rec.get("trail",[]) is Array:return false
	for item in rec.get("trail",[]):
		if not item is Dictionary or not item.has_all(["turn","name","size","bytes"]):return false
		if not item.turn is int or not item.name is String or not item.bytes is PackedByteArray:return false
		if not item.size is int or item.size<1 or item.size>16000000:return false
	return true

func read_slot(slot:String)->Dictionary:
	for ext in [".sav",".bak"]:
		var path=root+slot+ext
		if not FileAccess.file_exists(path):continue
		var f=FileAccess.open(path,FileAccess.READ)
		if f==null:continue
		if f.get_length()<8 or f.get_length()>16000000 or f.get_32()!=f.get_length()-4:continue
		f.seek(0)
		var rec=f.get_var(false)
		f.close()
		if _valid_record(rec):
			rec.backup=ext==".bak"
			if rec.backup:recovered[slot]=true
			else:recovered.erase(slot)
			return rec
	return {}

func resume(slot:String)->bool:
	var rec=read_slot(slot)
	if rec.is_empty():return false
	if not rewind(rec.data):return false
	before=rec.before
	retry=rec.retry
	markers=rec.markers
	trail=rec.get("trail",[])
	return true
