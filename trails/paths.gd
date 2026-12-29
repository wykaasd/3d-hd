extends RefCounted
## Metric deck surfaces. The Blender source and the walk grids read these same
## outlines. Shrink the union, not each plank, so a seam stays traversable.

static var fields: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://trails/world.json"))
static var port: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://trails/wharf/world.json"))
static var mill: Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://trails/mill.json"))
const SOLE := [Vector2(.28,0),Vector2(-.28,0),Vector2(0,.28),Vector2(0,-.28),
	Vector2(.198,.198),Vector2(-.198,-.198),Vector2(.198,-.198),Vector2(-.198,.198)]

static func _floor(p:Vector2, floors:Array) -> float:
	for f in floors:
		if p.x<f.x or p.x>f.X or p.y<f.z or p.y>f.Z:continue
		if not f.has("end"):return f.y
		var t:float=(p.x-f.x)/(f.X-f.x) if f.axis=="x" else (p.y-f.z)/(f.Z-f.z)
		return lerpf(f.y,f.end,t)
	return -1.

static func _walk(p:Vector2, floors:Array) -> float:
	var height:=_floor(p,floors)
	if height<0:return -1.
	for offset in SOLE:
		if _floor(p+offset,floors)<0:return -1.
	return height

static func farm(p:Vector2) -> float:
	if p.x<24.9 or p.x>67.65 or p.y< -7.86 or p.y>13.25:return -1.
	return _walk(p,fields.floors)

static func wharf(p:Vector2) -> float:
	if p.x<169.94 or p.x>194.06 or p.y>81.7:return -1.
	return _walk(p,port.floors)

static func landing(p:Vector2) -> float:
	if p.x>mill.X-.28 or p.y<mill.z+.28 or p.y>mill.Z-.28:return -1.
	return mill.y

static func touches_crop(p:Vector2) -> bool:
	if p.x<24.3 or p.x>68.2:return false
	for i in range(1,fields.floors.size()):
		var f:Dictionary=fields.floors[i]
		if p.x>=f.x-.37 and p.x<=f.X+.37 and p.y>=f.z-.37 and p.y<=f.Z+.37:return true
	return false
