extends RefCounted
# Original pixel sheets and gait generation from the local Xianxia cast.
# One standing portrait per tile, not a strip of contiguous animation frames.
const CELL := Vector2(80,112)
const STANDING := preload("res://xianxia/standing.png")
const REAR := preload("res://xianxia/facing_back.png")
const PORTRAITS := preload("res://xianxia/portrait.png")
const HERO := preload("res://xianxia/hero.png")
const PACK := preload("res://xianxia/hero_basket.png")
static var heights: Array = JSON.parse_string(FileAccess.get_file_as_string("res://xianxia/heights.json"))
static var cast: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://people/ink/cast.json"))
static var _walks: Dictionary[int,Texture2D] = {}
static var _source: Image
static var _rear: Image
static var _gestures: Dictionary[int,Texture2D] = {}

static func region(index: int, size: Vector2, columns: int=20) -> Rect2:
	return Rect2(Vector2(index%columns,floori(float(index)/columns))*size,size)

static func height(id: int) -> float:
	return heights[id-1]

static func walking(id: int, back:=false) -> Texture2D:
	var key := id+200*int(back)
	if _walks.has(key): return _walks[key]
	if _source==null: _source=STANDING.get_image()
	if back and _rear==null: _rear=REAR.get_image()
	var original:=_rear if back else _source
	var origin := Vector2i(region(id-1,CELL).position)
	var strip := Image.create(640,112,false,Image.FORMAT_RGBA8)
	# Keep continuous skirts intact. Split a stride only below the actual
	# gap between the two legs, which varies with the cut of the robe.
	var seam := 106
	for y in range(105,82,-1):
		if original.get_pixelv(origin+Vector2i(39,y)).a>.5 and original.get_pixelv(origin+Vector2i(40,y)).a>.5:
			break
		seam=y
	for k in 8:
		var angle := k*PI/4.
		var bounce := roundi(absf(cos(angle))*2.)
		var shift := roundi(sin(angle)*1.4)
		for y in 106:
			var lift := roundi(bounce*(1.-smoothstep(77.,98.,y)))
			var turn := roundi(shift*(1.-smoothstep(50.,89.,y)))
			if not back and y>=47 and y<75:
				turn-=roundi(1.5*sin(angle)*sin((y-47)*PI/28.))
			if seam>97 or y<seam:
				var sway := roundi(sin(angle)*smoothstep(60.,94.,y)*2.)
				var row := Rect2i(origin+Vector2i(0,y+lift),Vector2i(80,1))
				strip.blend_rect(original,row,Vector2i(k*80+turn-sway,y))
				continue
			for half in 2:
				var sign_x := 1 if half==0 else -1
				var step := smoothstep(seam,104.,y)
				var foot := roundi(maxf(0.,sign_x*cos(angle))*step*4.)
				var stride := roundi(step*sin(angle)*sign_x*(1.5 if back else 4.))
				var from := origin+Vector2i(half*40,y+lift+foot)
				var to := Vector2i(k*80+half*40+turn+stride,y)
				strip.blend_rect(original,Rect2i(from,Vector2i(40,1)),to)
	_walks[key]=ImageTexture.create_from_image(strip)
	return _walks[key]

# A speaking gesture shifts weight forward over planted feet. The neck,
# shoulders, near sleeve and hand lead at different times. Do not scale a
# whole standing body down to signal speech, work, or a pause at a bench.
static func gesture(id:int) -> Texture2D:
	if _gestures.has(id):return _gestures[id]
	if _source==null:_source=STANDING.get_image()
	var start:=Vector2i(region(id-1,CELL).position)
	var result:=Image.create(640,112,false,Image.FORMAT_RGBA8)
	var neck:=106.-height(id)*.68
	for k in 8:
		var phase:=k*PI/4.
		var tilt:=1.-cos(phase)
		for y in 106:
			var shoulder:=1.-smoothstep(neck+1.,88.,y)
			var nod:=roundi(tilt*(1.-smoothstep(neck-3.,neck+10.,y)))
			var weight:=roundi(shoulder*tilt)
			var reach:=sin(phase-.6)*smoothstep(neck+4.,neck+20.,y)*(1.-smoothstep(neck+21.,neck+34.,y))
			result.blit_rect(_source,Rect2i(start+Vector2i(0,y-nod),Vector2i(80,1)),Vector2i(k*80+weight,y))
			if reach>.05:
				var arm:=roundi(3.*reach)
				var sleeve:=Rect2i(start+Vector2i(9,y+arm),Vector2i(22,1))
				result.blit_rect(_source,sleeve,Vector2i(k*80+weight+9,y))
	_gestures[id]=ImageTexture.create_from_image(result)
	return _gestures[id]
