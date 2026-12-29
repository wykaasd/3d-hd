extends RefCounted
## 天柱山。南面由飞舟抵达宗门，北面为天柱墟。
const LAND = 4
const NAME = "天柱山"
const ENTRY = Vector2(660,858)
const SOUTH = Vector2(660,916)
const GATE = Vector2(366,376)
const RIDGE_ENTRY = Vector2(323,376)
const TO_RUINS = [GATE,"乘飞艇上山",LAND,ENTRY]
const EXITS = [[SOUTH,"回落霞岭",3,RIDGE_ENTRY]]
const POINTS = {
	"gate":Vector2(660,826), "post":Vector2(438,840),
	"school":Vector2(660,660), "archive":Vector2(948,486),
	"west":Vector2(282,660), "east":Vector2(1038,660),
	"bell":Vector2(660,510), "whale":Vector2(420,324),
	"heart":Vector2(660,132), "cache_a":Vector2(114,414),
	"cache_b":Vector2(1182,384), "cache_c":Vector2(924,138)
}
const LABELS = {
	"gate":"天柱山门", "post":"云中信驿", "school":"演武坪", "archive":"藏书阁",
	"west":"西灯", "east":"东灯", "bell":"镇山钟", "whale":"石鲸渡", "heart":"峰顶",
	"cache_a":"听潮台", "cache_b":"落星台", "cache_c":"月轮台"
}

# Keep the four ramps in sync with tools/diorama/ruins.py.
static func altitude(p:Vector2) -> float:
	return (clampf(800.-p.y,0.,42.)*3./7.
		+ clampf(606.-p.y,0.,52.)*.5
		+ clampf(418.-p.y,0.,44.)*.5
		+ clampf(266.-p.y,0.,50.)*.48)

static func animate(stage, time:float, marks:Dictionary={}) -> void:
	if stage.key != LAND or not stage.zone:return
	var root:Node3D=stage.zone
	for key in ["west","east","bell","cache_a","cache_b","cache_c"]:
		var object = root.get_node_or_null("hide_signal_"+key)
		if object:
			var taken = bool(marks.get(key,false))
			object.visible = not taken if key.begins_with("cache") else taken
	var whale = root.get_node_or_null("hide_whale")
	if whale:
		whale.position = Vector3(6.*sin(time*.31),5.*sin(time*.79),3.*cos(time*.62))*stage.S
	for i in 3:
		var stones=root.get_node_or_null("drift_"+str(i))
		if stones:stones.position.y=(4.+i*2.)*stage.S*sin(time*(.52+i*.12)+i*2.)
	var river=root.get_node_or_null("land_celadon/solid")
	if river:
		if not river.has_meta("clouds"):
			var shader=ShaderMaterial.new()
			shader.shader=preload("res://river/ruins/star_river.gdshader")
			river.material_override=shader
			river.set_meta("clouds",true)
		river.material_override.set_shader_parameter("phase",time)
