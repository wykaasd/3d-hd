extends RefCounted
## 中篇唯一入口。view 与 apply 共用同一份许可列表，不信任未显示的输入。
const CHAPTERS = {
	"second":preload("second.gd"),
	"study":preload("study.gd"),
	"plan":preload("plan.gd"),
	"errands":preload("errands.gd"),
	"review":preload("review.gd"),
	"rescue":preload("rescue.gd"),
	"work":preload("work.gd"),
}

func controller(state: Dictionary):
	var handler = CHAPTERS[state.local.part].new()
	handler.attach(state)
	return handler

func view(s: Dictionary) -> Dictionary:
	return controller(s).render()

func apply(s: Dictionary, id: String) -> void:
	if id=="_start":
		if s.local.get("middle",0)==1: return
		s.local = {
			"middle":1, "part":"second","phase":"start","line":0,"day":0,
			"wax":false,"left_wax":false,"right_wax":false,"mud":false,"shoe":false,
			"wet":false,"porridge":false,"hits":0,"help":false,"returning":false,
			"peak":s.VAR_SUSPICION,"last_s":[],"learned":false
		}
		return
	if s.VAR_SUSPICION>=100 or s.get("next",false) or not s.get("failed","").is_empty(): return
	var unit = controller(s)
	var menu: Dictionary = unit.render()
	for a in menu.actions:
		if a.id==id:
			if not a.get("disabled",false): unit.play(id)
			return
