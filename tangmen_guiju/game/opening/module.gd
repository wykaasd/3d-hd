extends RefCounted
## Opening contract: pure view, guarded commit. The host owns locomotion,
## saves, presentation and chapter switches. Only this chapter uses s.local.
const PARTS := {
	"p":preload("res://opening/prologue.gd"),
	"b":preload("res://opening/bamboo.gd"),
	"a":preload("res://opening/apprentice.gd"),
	"n":preload("res://opening/night.gd"),
	"e":preload("res://opening/bell.gd"),
	"r":preload("res://opening/bowl.gd"),
	"g":preload("res://opening/gu.gd"),
	"t":preload("res://opening/tan.gd"),
	"f":preload("res://opening/fort.gd"),
	"m":preload("res://opening/market.gd"),
	"x":preload("res://opening/common.gd"),
}
var _parts := {}

func _part(phase: String):
	var prefix := phase.get_slice(".",0)
	if not _parts.has(prefix):
		_parts[prefix] = PARTS[prefix].new()
	return _parts[prefix]

func view(s: Dictionary) -> Dictionary:
	var q: Dictionary = s.local
	if q.phase == "x.end":
		return _part(q.phase).dead_view(q)
	var v: Dictionary = _part(q.phase).present(s,q)
	if v.goal == "":
		v.goal = v.title
	return v

func apply(s: Dictionary, id: String) -> void:
	if s.get("next",false) or s.get("failed","") != "":
		return
	if id == "_start":
		if not s.local.has("phase"):
			s.local = {
				"day":0,"map":1,"phase":"p.road","watch":"初晴","done":{},
				"body":5,"mark":0,"level":0,"recent":[],"today":{},"doses":[],
				"pro":{}, "gu":{}, "fort":{}, "lantern":{}, "tan":{},
			}
		return
	if not s.local.has("phase") or s.VAR_SUSPICION >= 100:
		return
	var q: Dictionary = s.local
	var v := view(s)
	for action in v.actions:
		if id == action.id and not action.get("disabled",false):
			s.note = ""
			_part(q.phase).act(s,q,id)
			return
