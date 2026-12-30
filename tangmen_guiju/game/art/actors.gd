extends RefCounted
## 常驻人物使用云岫独立版 cast 中的八向图集。单帧 64×64，脚底锚点 (32,58)。
## 方向由东、南分量给出。站立固定第 2 列（从 0 开始），走、跑使用全部八帧。
const HeroFace = preload("res://art/hero_face.gd")
const WIDTH := 64
const HEIGHT := 64
const SOLE := 58
const FOOT_ANCHOR := Vector2i(32,58)
const IDLE_COLUMN := 2
const ROWS := ["S","SE","E","NE","N","NW","W","SW"]
const AXES := [Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT, Vector2.UP]
const HERO := 0
const TEACHER := 1
const TAN := 2
const GU := 3
const PUPPET := 4
const SOUL := 5
const COURIER := 6
const CLERK := 7
const FIGHTER := 8
const WOOD := 9
const TRADER := 10
const GUARD := 11
const DRIVER := 12
const PHARMACY := 13
const PEDDLER := 14
const SMITH := 15
const SOLDIER := 16
const MOTHER := 17
const SHEETS := {
	HERO: "ahe_village", TEACHER: "XX011", TAN: "XX007", GU: "XX041",
	COURIER: "XX065", CLERK: "XX083", FIGHTER: "XX050",
	TRADER: "XX081", GUARD: "XX096", DRIVER: "QX020",
	PHARMACY:"QX018", PEDDLER:"XX090", SMITH:"XX086",
	SOLDIER:"XX009", MOTHER:"QX001"
}
static var _cache: Dictionary = {}
static var _sheets: Dictionary = {}

static func _role(who: String) -> int:
	var n := who.strip_edges().to_lower()
	if "魂" in n or n == "soul": return SOUL
	if "木甲" in n or "木偶" in n or n == "wood": return WOOD
	if "毒傀" in n or "铁骨" in n or "傀儡" in n or "活死人" in n or n == "puppet": return PUPPET
	if "顾" in n or "二师兄" in n or n in ["gu", "jiacheng"]: return GU
	if "谭" in n or "大师兄" in n or "大哥" in n or n in ["tan", "xianggui"]: return TAN
	if "明伟" in n or "师父" in n or "师傅" in n or "老药师" in n or "鬼手" in n or n in ["唐", "tang", "mingwei", "master"]: return TEACHER
	if "三师" in n or "老三" in n or "少年" in n or "三弟" in n or "玩家" in n or "主角" in n or "土包子" in n or n in ["", "三", "我", "小三", "阿三", "阿禾", "hero", "player", "protagonist"]: return HERO
	if "母亲" in n or n in ["娘","阿娘","mother"]: return MOTHER
	if "铮" in n or "教头" in n or "壮汉" in n: return FIGHTER
	if "车夫" in n or "信使" in n: return DRIVER
	if "驿" in n or "青衣" in n or n == "courier": return COURIER
	if "记名" in n or "吏" in n or "执事" in n or "考官" in n or "账" in n or "管事" in n: return CLERK
	if "武堂" in n or "武生" in n or "刀手" in n or "弟子" in n: return SOLDIER
	if "卫" in n or "守" in n or "哨" in n or "巡" in n or "门徒" in n: return GUARD
	if "药行" in n or "药师" in n or "郎中" in n or "大夫" in n: return PHARMACY
	if "伞" in n or "摊" in n or "货郎" in n: return PEDDLER
	if "匠" in n or "锻" in n: return SMITH
	return TRADER

static func _sheet(name_key: String) -> Image:
	if _sheets.has(name_key): return _sheets[name_key]
	var path := "res://art/cast8/"+name_key+".png"
	var img:Image = null
	if ResourceLoader.exists(path,"Texture2D"):
		var sheet := load(path) as Texture2D
		if sheet: img = sheet.get_image()
	elif FileAccess.file_exists(path):
		img = Image.load_from_file(path)
	if not img or img.get_size()!=Vector2i(512,512):
		push_error("动作表缺失或规格有误 "+path)
		return null
	if img.is_compressed(): img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	_sheets[name_key] = img
	return img

static func _special(role:int, row:int, column:int, walking:bool) -> Image:
	# 这三种特殊敌人单独绘制。按相同的脚底基线放入场景，隐藏轮廓之外的空白。
	var brush := Weaver.new()
	var img := brush.paint(role,row,column if walking else 0)
	img.crop(44,63)
	img.resize(40,58,Image.INTERPOLATE_NEAREST)
	var ready := Image.create_empty(WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
	ready.blit_rect(img,Rect2i(0,0,40,58),Vector2i(12,1))
	return ready

static func iso(who: String, heading: Vector2, walking: bool, running: bool, step: int) -> Texture2D:
	var role := _role(who)
	var row := 0 if heading.is_zero_approx() else posmod(roundi(atan2(heading.x,heading.y)*4.0/PI),8)
	var use_run := role==HERO and walking and running
	var col := posmod(step,8) if walking else IDLE_COLUMN
	var special := role in [PUPPET,WOOD,SOUL]
	var key := role*256+(128 if use_run else 0)+(64 if special and walking else 0)+row*8+col
	if not _cache.has(key):
		var img:Image
		if special:
			img = _special(role,row,col,walking)
		else:
			var suffix := ("_run" if use_run else "_walk") if role==HERO else "_walk_iso8"
			var page := _sheet(str(SHEETS[role])+suffix)
			if not page: return null
			img = page.get_region(Rect2i(col*WIDTH,row*HEIGHT,WIDTH,HEIGHT))
			if role == HERO: HeroFace.paint(img,row,use_run)
		_cache[key] = ImageTexture.create_from_image(img)
	return _cache[key]

## 四向旧接口顺序为南、西、东、北，步态 0 是站立。
static func frame(who: String, direction: int, step: int) -> Texture2D:
	var phase := posmod(step,4)
	return animate(who,direction,phase!=0,phase*2+2)

static func animate(who: String, direction: int, is_walking: bool, column: int) -> Texture2D:
	return iso(who, AXES[posmod(direction,4)], is_walking, false, column)

static func clear_cache() -> void:
	_cache.clear()
	_sheets.clear()

class Weaver:
	const INK_WIDTH := 44
	# 颜色槽 1..2 勾线、3..7 外衣、8..11 镶边、12..15 脸、16..19 发、
	# 20..23 皮革、24..27 金属、28..31 背光细节。
	const TINTS := [
		["142b39","1e505a","297082","3b96a1","72b9b3","4e2528","8d3530","c45836","f08850"],
		["201d32","342844","493358","604b70","8e708d","632f24","a26732","d19c4b","f3ce7b"],
		["462424","75422c","a45d32","c48143","efae62","352026","5d3431","8b4a32","c88245"],
		["37476a","677fa2","a6b9ca","d7dcd7","fff1d1","1b2c50","264c83","377eae","73ced9"],
		["14272c","243b40","365452","467167","79967e","202130","383946","58656c","829996"],
		["132a38","12434d","16675d","25917c","6ce0a2","183844","267463","55c784","b0f9af"],
		["123139","22525c","307576","5c998e","92c2a4","48332b","9f5731","d9974d","ffdc89"],
		["272439","3f3b55","61556c","80727e","bca689","3a2425","743831","aa4b37","db8549"],
		["442025","81332d","ac4531","bd6b3f","e19849","39282c","715237","b68842","edc079"],
		["402223","6b3626","92532f","ba793d","deb163","332e36","665448","99865b","e0c887"],
		["32283a","4c3642","7d4e4c","a56850","d9986d","1c303a","28525c","4b8883","98bf98"],
		["172336","26364e","344f6a","536d7f","8e9a98","422427","733435","a54335","d87c4e"]]
	var palette: Array[Color] = []
	var pixels := PackedByteArray()
	var person := 0
	var pose := 0
	var profile := false
	var back := false
	var west := false
	var diagonal := false
	var passing := false
	var beat := 0
	var broad := false
	var long_coat := false
	var lift := 0
	var stride := 0
	var ox := 0
	var oy := 0
	var reverse := false

	func paint(who:int, facing:int, phase:int) -> Image:
		person = who
		beat = phase
		pose = beat>>1
		passing = (beat%2)==1
		profile = facing in [2,6]
		back = facing in [3,4,5]
		west = facing in [5,6,7]
		diagonal = (facing%2)==1
		broad = person in [TAN,PUPPET,FIGHTER,WOOD]
		long_coat = person in [TEACHER,GU,CLERK,SOUL]
		lift = [0,0,1,0,-1,-1,1,0][beat]
		stride = [0,1,1,1,0,-1,-1,-1][beat]
		if back: stride = -stride
		_colors()
		pixels.resize(INK_WIDTH*HEIGHT)
		if person == SOUL:
			lift = [0,0,-1,-1,-1,0,0,0][beat]
			_mist()
		else:
			_legs()
		oy = lift
		if profile:
			_arm(-1,true)
			_tails()
			_coat()
			_accessories()
			_arm(1,false)
		else:
			_tails()
			if back: _coat()
			_arm(-1,false)
			_arm(1,false)
			if not back: _coat()
			_accessories()
		if person == WOOD:
			_construct()
		else:
			_head()
		var img := Image.create_empty(INK_WIDTH,HEIGHT,false,Image.FORMAT_RGBA8)
		for y in HEIGHT:
			for x in INK_WIDTH:
				var i := y*INK_WIDTH+x
				var col := pixels[i]
				if col != 0:
					img.set_pixel(x,y,palette[col])
				elif (x>0 and pixels[i-1]) or (x<INK_WIDTH-1 and pixels[i+1]) or (y>0 and pixels[i-INK_WIDTH]) or (y<HEIGHT-1 and pixels[i+INK_WIDTH]):
					img.set_pixel(x,y,palette[1])
		if west: img.flip_x()
		return img

	func _colors() -> void:
		var skin := ["7c3e33","c16c4b","ea9d68","ffd09a"]
		var hair := ["171722","282339","3a354b","5a5061"]
		if person == TEACHER:
			hair = ["343041","70667a","acacb3","e2ddc9"]
			skin = ["603839","aa654f","ca8963","e9b785"]
		elif person == GU:
			hair = ["10182e","1e2945","30476c","496a8b"]
			skin = ["85463e","c77b5f","efa978","ffdaab"]
		elif broad:
			skin = ["65352b","9a4e36","c9784c","ea9f66"]
			hair = ["1b1621","32242c","48323a","614843"]
		if person == PUPPET: skin = ["26383b","385854","65816e","94a781"]
		if person == SOUL:
			skin = ["14313a","13474e","298071","7dc698"]
			hair = ["102b36","17535a","279378","79dda2"]
		var codes:Array = ["000000", "121523", "242336"]+TINTS[person]+skin+hair+["37202a","683625","985531","cd8546","74442c","bf8439","e9b756","ffe19b","ffe9c4","ff682f","43d399","caffae"]
		for token in codes:
			palette.append(Color(token))
		if person == SOUL:
			palette[1] = Color("246e6990")
			for i in range(2,28): palette[i].a = .87

	# 画笔以整数格为单位。反向绘制用于两袖和左右对称的束发。
	func _p(x:int,y:int,k:int) -> void:
		x += ox
		y += oy
		if reverse: x = INK_WIDTH-1-x
		if x>=0 and x<INK_WIDTH and y>=0 and y<HEIGHT:
			pixels[y*INK_WIDTH+x] = k

	func _r(x:int,y:int,x2:int,y2:int,k:int) -> void:
		for j in range(y,y2+1):
			for i in range(x,x2+1):
				_p(i,j,k)

	func _line(x:int,y:int,tx:int,ty:int,k:int) -> void:
		var dx := absi(tx-x)
		var sx := 1 if x<tx else -1
		var dy := -absi(ty-y)
		var sy := 1 if y<ty else -1
		var err := dx+dy
		while true:
			_p(x,y,k)
			if x==tx and y==ty: break
			var twice := err*2
			if twice>=dy:
				err += dy
				x += sx
			if twice<=dx:
				err += dx
				y += sy

	func _l(vertices:Array,k:int) -> void:
		for i in range(2,vertices.size(),2):
			_line(vertices[i-2],vertices[i-1],vertices[i],vertices[i+1],k)

	func _f(vertices:Array,k:int) -> void:
		var low:int = vertices[1]
		var high:int = low
		for i in range(1,vertices.size(),2):
			low = mini(low,vertices[i])
			high = maxi(high,vertices[i])
		for y in range(low,high+1):
			var cuts:Array[int] = []
			for i in range(0,vertices.size(),2):
				var a:int = vertices[i-1]
				var b:int = vertices[i+1]
				if (a<=y and b>y) or (a>y and b<=y):
					var x:int = vertices[i-2]
					cuts.append(roundi(x+(vertices[i]-x)*float(y-a)/(b-a)))
			cuts.sort()
			for i in range(1,cuts.size(),2):
				_r(cuts[i-1],y,cuts[i],y,k)
		_l(vertices,k)
		_line(vertices[-2],vertices[-1],vertices[0],vertices[1],k)

	func _legs() -> void:
		for leg in [-1,1]:
			var swing:int = leg*stride
			var arc:int = [0,3,6,4,0,3,6,4][beat]
			var dx:int = swing*arc if profile else leg
			if diagonal: dx = swing*mini(arc,4)*(1 if not back else -1)+1
			var top:int = 22+leg*(2 if profile else (3 if diagonal else 4))
			var ankle:int = top+dx
			var toe:int = ankle+(3 if profile else (2 if diagonal else leg))
			var ty:int = 61
			if swing == -1: ty = 59 if passing else 58
			elif pose == 2 and leg == -1: ty = 60
			if profile and swing < 0: ty = 59
			var knee:int = top+roundi(dx*.5)+(2 if profile and pose==2 else 0)
			var light:int = 0 if leg==-1 else 1
			_f([top-4,43,top+4,43,knee+4,51,ankle+3,ty-2,ankle-3,ty-2,knee-4,51],1)
			_f([top-3,45,top+3,45,knee+3,50,ankle+2,ty-3,ankle-2,ty-3,knee-3,51],2)
			_f([top-3,46,knee+1,47,knee+1,51,ankle-1,ty-4,ankle-2,ty-5],18-light)
			if not long_coat:
				for y in range(2):
					_line(ankle-2,ty-5-y*2,ankle+2,ty-6-y*2,22-light if person!=WOOD else 26)
			_r(ankle-3,ty-3,ankle+3,ty,1)
			_r(toe-3,ty-2,toe+3,ty,1)
			_r(toe-2,ty-2,toe+2,ty-1,17)
			_r(toe-2,ty-2,toe,ty-2,18)
			if not back: _line(toe-2,ty-1,toe+2,ty-1,23 if person==HERO else 19)
			if person == WOOD:
				_r(ankle-3,ty-7,ankle+3,ty-3,21)
				_r(ankle-2,ty-6,ankle,ty-4,23)
				_r(toe-3,ty-2,toe+2,ty-1,24)

	func _arm(side:int,far:bool) -> void:
		var sign_x:int = 1 if profile else side
		var cx:int = 22 if profile else (21 if side<0 else 22) + side*(13 if broad else 10)
		if diagonal: cx -= side*2
		var cy:int = 28 if broad else 29
		var sw:int = -stride*side
		if profile:
			cx += 2 if far else -2
			cx += sw
		var arc:int = [0,4,6,3,0,4,6,3][beat]
		var wx:int = cx+(sw*arc if profile else side*2)
		if diagonal: wx += sw*mini(3,arc)*(1 if not back else -1)
		elif not profile and beat in [3,7]: wx -= side
		var wy:int = (42 if broad else 41) - (absi(sw) if profile else sw*(1 if passing else 2))
		var w:int = 5 if broad or long_coat else 4
		var dark:int = 1 if far or (not profile and side>0) else 0
		var glove := person==TEACHER and ((not profile and ((side>0)!=back)) or (profile and (west!=far)))
		var fist:int = 16 if glove else 12
		if person == WOOD: fist = 20
		_r(wx-2,wy,wx+2,wy+5,1)
		_r(wx-3,wy+1,wx+2,wy+4,fist)
		_r(wx-2,wy+1,wx+1,wy+4,fist+2-dark)
		_r(wx-2,wy+2,wx,wy+3,fist+3-dark)
		_p(wx+1,wy+4,fist+1)
		_f([cx-w,cy+2,cx-w+2,cy-1,cx+2,cy-1,cx+w,cy+2,wx+w-1,wy+1,wx-w+1,wy+1],1)
		if broad:
			var arm:int = 20 if person==WOOD else 12
			_f([cx-4,cy+2,cx+3,cy+1,cx+4,cy+5,wx+3,wy,wx-3,wy],arm+1-dark)
			_f([cx-3,cy+2,cx+1,cy+2,cx+2,cy+6,wx,wy-1,wx-2,wy-2,cx-3,cy+5],arm+2-dark)
			_l([cx-3,cy+5,cx-2,cy+3,cx,cy+3],arm+3-dark)
			_l([cx-1,cy+8,cx+2,cy+7,cx+3,cy+6],arm)
			_r(wx-3,wy-4,wx+3,wy,20)
			_r(wx-2,wy-3,wx+2,wy-1,21)
			_line(wx-2,wy-2,wx+1,wy-3,23)
			_line(wx-1,wy,wx+2,wy-1,23)
			if person != TAN:
				_f([cx-5,cy+4,cx-3,cy-1,cx+1,cy-2,cx+5,cy+1,cx+5,cy+5,cx,cy+6],1)
				_f([cx-4,cy+3,cx-2,cy,cx+1,cy-1,cx+4,cy+1,cx+4,cy+4,cx,cy+5],9)
				_l([cx-3,cy+2,cx,cy,cx+3,cy+1],11)
				_r(cx-1,cy+2,cx+1,cy+4,8)
				_p(cx,cy+3,30 if person == PUPPET else 26)
				_r(wx-3,wy-4,wx+3,wy-4,10)
		else:
			var tail:int = 4 if long_coat else 1
			_f([cx-w+1,cy+2,cx-2,cy,cx+1,cy-1,cx+w-1,cy+2,wx+w-1,wy-2,wx-sign_x*tail,wy+tail-1,wx-w+1,wy],4-dark)
			_f([cx-w+1,cy+3,cx-1,cy,cx+1,cy+1,wx+1,wy-4,wx-2,wy-2],6-dark)
			_l([cx-w+2,cy+3,cx-2,cy+1,cx,cy+1],7-dark)
			_l([wx-2,wy-5,wx+1,wy-6,wx+2,wy-8],4-dark)
			_l([wx-3,wy-4,wx,wy-5,wx+1,wy-5],5-dark)
			_r(wx-3,wy-2,wx+3,wy,8)
			_line(wx-3,wy-1,wx+2,wy-1,10-dark)
			_p(wx-2,wy-1,11)
			if person == GU:
				_r(wx-2,wy-5,wx+2,wy-3,9)
				_l([wx-2,wy-5,wx,wy-3,wx+2,wy-5],11)
			if person == HERO:
				_l([cx-2,cy+5,cx-1,cy+3,cx+1,cy+4],5-dark)
				_line(wx-2,wy-3,wx+3,wy-4,23)
		if person==SOUL:
			_r(wx-2,wy,wx+1,wy+4,6)
			_l([wx-2,wy,wx-1,wy+3,wx+1,wy+5,wx+2,wy+8],30)

	func _tails() -> void:
		var x := 14 if profile else 15
		if person in [GU,TEACHER,CLERK,SOUL]:
			var drift := -stride*2
			_f([x+3,20,x-3,30,x-4,39,x-8+drift,48,x-5+drift,48,x-3+drift,53,x+7,47,x+10,30],3)
			_f([x+3,26,x-2,35,x-3,41,x-6+drift,48,x-3+drift,46,x+2,40],4)
			_l([x,34,x-3,42,x-5+drift,46],5)
			_l([x-3+drift,50,x,47,x+3,42],9)
		if person == TAN or person == FIGHTER or person == PUPPET:
			_f([15,14,7,18,4,26,8,23,8,26,14,19],8)
			_l([14,16,9,19,6,23],10)
		if person in [HERO,COURIER] and profile:
			_f([16,26,10,28,8,35,10,41,15,43,18,39],20)
			_f([15,27,11,29,10,35,11,39,15,40],22)
			_l([10,32,14,34,16,33],25)
			_l([11,37,12,39,14,39],21)

	func _coat() -> void:
		var w := 11 if broad else 9
		if profile: w -= 2
		if diagonal: w -= 1
		var below := 52 if long_coat else (46 if broad else 48)
		if person == SOUL: below=50
		var billow := 1+absi(stride)
		var a := 22-w
		var b := 21+w
		var hem := a-billow
		var end := b+billow
		var flap := 20-stride if not profile else 24+stride
		_f([a,29,18,25,25,25,b,29,b-1,38,end,below-1,flap+3,below-1,flap+1,below-4,flap-1,below,hem,below-1,a+1,37],1)
		_f([a+1,29,20,25,25,26,b-1,29,b-2,38,end-1,below-2,flap+3,below-2,flap+1,below-6,flap-1,below-1,hem+1,below-2,a+2,37],4)
		_f([a+1,29,18,26,23,27,23,34,a+2,36],6)
		_f([b-1,29,24,26,26,32,20,37,b-2,36],5)
		_l([a+2,31,a+3,29,a+5,28],7)
		_l([a+2,33,a+6,35,a+7,36],5)
		_f([a+3,39,21,40,flap-1,below-2,hem+2,below-3],6)
		_f([22,40,b-3,39,end-3,below-3,flap+4,below-3,flap+1,below-7],5)
		_l([a+3,40,a+2,42,hem+2,below-4],7)
		_l([a+6,40,a+5,44,flap-3,below-3],5)
		_l([24,40,b-4,43,end-3,below-4],4)
		if long_coat:
			_l([hem+1,below-3,flap-2,below-2,flap,below-6],9)
			_l([end-1,below-3,flap+4,below-3,flap+2,below-6],9)
			_l([hem+3,below-4,hem+5,below-4],11)
			_l([end-5,below-4,end-3,below-4],10)
		if not back and not profile:
			_f([17,25,22,24,26,26,22,34],12)
			_f([18,25,24,25,23,31,21,31],14)
			_f([16,26,18,26,24,34,23,36,15,29],8)
			_line(16,27,23,34,11)
			_f([26,25,29,28,19,37,16,37],8)
			_line(26,26,17,36,11)
			_line(27,28,19,36,10)
		else:
			_f([16,26,25,25,28,27,22,31,17,29],8)
			_l([16,28,21,30,27,27],10)
		_r(a+1,36,b-1,40,20 if person not in [SOUL,GU] else 8)
		_r(a+2,37,b-2,39,21 if person not in [SOUL,GU] else 9)
		_line(a+2,37,b-3,37,23 if person not in [SOUL,GU] else 10)
		if not back:
			var buckle := b-3 if profile else 22
			_r(buckle-2,37,buckle+2,40,24)
			_r(buckle-1,37,buckle+1,39,26)
			_r(buckle,38,buckle,39,30 if person in [GU,PUPPET,SOUL] else 21)
			_p(buckle-1,37,27)

	func _accessories() -> void:
		var drift := -stride
		if person in [HERO,COURIER,TRADER]:
			if not profile:
				if back:
					_f([13,30,21,27,29,30,28,40,19,41,13,38],20)
					_f([14,31,20,29,27,31,27,38,20,40,15,37],22)
					_l([15,31,21,34,27,31],25)
					_l([14,34,17,32,20,34,23,33,26,34],21)
					_r(18,28,20,38,21)
					_line(18,28,18,38,23)
					_r(18,35,20,37,25)
					_line(22,39,27,37,23)
				else:
					_line(14,27,28,39,20)
					_line(13,28,27,40,20)
					_line(13,27,27,39,23)
					for i in range(5):
						_line(14+3*i,27+roundi(i*2.5),13+3*i,28+roundi(i*2.5),26)
					_r(25,38,31,44,20)
					_r(26,39,30,43,22)
					_l([26,39,28,41,30,39],23)
					_p(28,41,26)
				if person==HERO:
					_r(14,42,17,45,3)
					_r(15,42,17,44,5)
					_p(14,43,27)
					_p(16,45,26)
					_l([20,38,18+drift,42,19+drift,45],9)
					_l([21,38,19+drift,42],10)
			else:
				_f([15,27,22,25,27,28,25,30,21,28,15,30],20)
				_l([15,28,21,26,26,28],23)
				_p(18,27,26)
				_p(23,27,26)
		elif person == GU:
			if not profile:
				_l([24,38,26+drift,41,25+drift,48,28+drift,52],8)
				_l([25,38,27+drift,41,26+drift,48,29+drift,51],10)
				_r(16,39,17,43,25)
				_r(15,42,18,45,8)
				_r(16,42,17,44,30)
				_p(16,42,31)
				if back:
					_f([10,38,14,34,27,25,30,26,19,37,13,40],20)
					_line(12,37,29,25,23)
					_l([15,22,22,25,26,30,28,36],8)
					_l([15,23,22,26,25,30,27,36],26)
					_l([15,22,28,36],24)
			else:
				_l([18,39,15+drift,44,16+drift,48,14+drift,53],9)
				_l([19,39,16+drift,44,17+drift,48],11)
		elif person == TEACHER:
			# 药袋与黄铜簧扣
			_r(15,39,18,44,20)
			_r(16,40,17,43,22)
			_r(15,39,18,40,25)
			_l([23,40,25,42,24,44,22,44,21,42,23,40],10)
			_l([23,45,23,48,22,49],11)
			if back:
				_l([16,29,21,34,26,29],11)
				_l([18,29,21,32,24,29],10)
		elif person == PUPPET:
			_r(13,29,30,32,3)
			_r(14,30,29,31,9)
			for i in range(4):
				_r(14+i*4,30,15+i*4,30,11)
			_f([20,31,23,31,24,34,23,37,20,37,19,34],8)
			_r(21,32,22,35,30)
			_p(21,33,31)
			if not profile:
				_l([15,32,15,37,18,41,24,43,29,40],8)
				for p in [[15,34],[16,38],[18,41],[21,42],[24,43],[27,41]]:
					_r(p[0],p[1],p[0]+1,p[1],11)
		elif person in [TAN,FIGHTER]:
			if not profile:
				if back:
					_line(17,28,26,37,21)
					_line(26,28,17,37,21)
					_r(19,31,23,34,9)
				else:
					_l([19,28,22,31,24,28],13)
				_r(15,37,18,39,23)
				_l([17,39,18+drift,42,16+drift,45],8)
				_l([16,39,17+drift,42,15+drift,45],10)
				_r(25,40,28,44,2)
				_r(26,40,27,43,19)
				_p(26,41,26)
		elif person == WOOD:
			_r(13,28,30,39,20)
			for i in range(4):
				_r(14+i*4,29,16+i*4,38,22)
				_r(14+i*4,29,14+i*4,38,23)
			_r(12,37,31,40,8)
			_r(13,38,30,38,10)
			_f([21,30,25,34,21,38,17,34],8)
			_f([21,31,24,34,21,37,18,34],10)
			_r(20,33,22,35,8)
			_p(21,34,29)
			if back:
				_r(20,22,23,32,8)
				_r(21,22,22,31,26)
				_r(18,24,25,26,24)
				_r(18,24,25,24,27)
		elif person == SOUL:
			_l([13,28,19,33,24,29,28,28],30)
			_l([18,39,17+drift,44,20,47],30)
			_l([24,40,25+drift,43,23,46],11)

	func _head() -> void:
		if profile: ox = 1
		if diagonal: ox = 2
		var w := 12 if broad else 11
		var a := 22-w
		var b := 21+w
		var chin := 28 if broad else 27
		# 后发与散落的鬓发
		_f([a,13,a+3,9,18,7,26,7,b-3,9,b,13,b,20,b-2,24,b-4,25,b-6,28,16,27,a+2,24,a,19],16)
		_f([a+1,12,a+5,9,23,8,b-3,11,b-2,15,b-3,21,a+3,23,a+1,18],17)
		_f([a+2,13,a+5,10,22,8,28,10,25,13,a+5,16,a+1,17],18)
		if profile:
			_f([12,18,14,23,12,28,16,26,17,29,19,23,18,18],16)
			_l([13,18,16,22,15,25],18)
		if back:
			_back_hair()
			if diagonal:
				_r(30,17,b,21,13)
				_line(30,18,b,19,14)
				_l([28,14,29,18,28,22],16)
		else:
			if diagonal: ox+=1
			_face(a,b,chin)
			if diagonal:
				ox-=1
				_f([11,13,14,13,14,20,12,23,10,19],16)
				_l([11,14,13,16,12,20],18)
		_crown()
		ox = 0

	func _face(a:int,b:int,chin:int) -> void:
		var x := 27 if profile else 22
		var left := 18 if profile else a+3
		var right := b-1 if profile else b-3
		_f([left,14,right-1,13,right,18,right,chin-5,right-2,chin-2,x+1,chin,x-3,chin,left,chin-4],12)
		_f([left+1,15,right-1,14,right,18,right-1,chin-4,x+2,chin-2,x-3,chin-1,left+1,chin-5],14)
		_f([left+2,17,x+3,16,x+2,23,x,26,left+3,24],15)
		if profile:
			_r(30,19,b,22,14)
			_p(b+1,21,13)
			_r(b-2,22,b-1,23,15)
		if broad:
			_l([left+2,23,left+4,25,x+1,26,right-1,24],13)
		for i in [-1,1]:
			if profile and i==1: continue
			var ear:int = 18 if profile else (a+1 if i<0 else b-2)
			_r(ear,19,ear+2,22,12)
			_r(ear,19,ear+1,21,14)
			_p(ear,20,15)
			_p(ear+1,21,13)
			if person == GU:
				_p(ear+1,22,26)
				_p(ear+1,23,30)
			var eye:int = 28 if profile else (16 if i<0 else 24)
			var level := 20 if person in [GU,TEACHER] else 19
			var glow := person in [SOUL,PUPPET]
			_r(eye-1,level-1,eye+3,level+1,13)
			_r(eye,level,eye+2,level+2,28 if not glow else 16)
			_r(eye,level,eye+1,level+2,16 if not glow else 30)
			_line(eye-1,level,eye+2,level,1)
			_p(eye,level+1,31 if glow else 28)
			_p(eye+2,level+2,14)
			_line(eye,level-2,eye+2,level-2,16)
			if person in [TEACHER,GU,FIGHTER,PUPPET]:
				_p(eye+2 if i<0 else eye,level-1,16)
			else:
				_p(eye-1,level-1,13)
			if broad:
				_line(eye,level-3,eye+2,level-3,16)
			if person == PUPPET:
				_l([eye-1,22,eye,23,eye-1,25],12)
		if not profile: _p(22,23,13)
		var mouth := 29 if profile else 20
		_r(mouth,24,mouth+2,24,12)
		if person == HERO: _p(mouth,24,13)
		if person == TEACHER:
			# 银髭盖在衣襟上，面向任一侧都顺着胸口下垂
			var edge := 29 if profile else 21
			_f([edge-5,22,edge-2,24,edge+3,24,edge+4,27,edge+3,31,edge,36,edge-2,31,edge-3,32],16)
			_f([edge-4,23,edge-1,25,edge+3,25,edge+2,30,edge,34,edge-1,30,edge-2,31],18)
			_l([edge-3,24,edge-2,27,edge,30,edge,32],19)
			_l([edge+2,24,edge+1,29,edge,30],17)
			_l([edge-4,25,edge-2,23,edge,23,edge+2,24],19)
			_line(edge-1,25,edge+1,25,17)
		elif person in [CLERK,TRADER]:
			_r(mouth-1,23,mouth+3,23,16)
			_r(mouth,26,mouth+2,28,16)
		# 刘海以斜向簇遮住发际，不覆盖眼睛
		if person == HERO:
			_f([a,14,a+5,9,22,9,29,10,b,14,b-1,19,28,15,29,17,25,15,22,14,20,17,20,15,15,18,16,15,a+1,19],16)
			_f([a+1,13,18,9,24,9,28,11,30,14,24,12,19,15,19,13,14,15,16,12],17)
			_l([13,13,18,10,22,10,19,11,17,13],18)
			_l([22,11,25,10,29,13],18)
			_l([14,13,17,11,19,11],19)
			_l([12,16,10,17,9,15,10,20,13,18,14,21,15,17],16)
			_p(19,16,17)
			if not profile:
				_l([29,16,30,19,29,22],16)
				_l([13,14,14,19,14,21],17)
		elif person == SOUL:
			_f([a,12,18,10,25,9,b,14,28,16,24,14,21,17,18,14,15,17,a,18],16)
			_l([12,15,18,11,23,12,29,14],18)
			_p(22,16,31)
		else:
			_f([a,15,a+2,12,21,10,27,11,b,15,b-3,17,25,15,21,14,16,16,14,18,13,22],16)
			_f([a+1,15,16,11,22,10,27,11,b-1,15,26,14,22,13,16,14],17)
			_l([a+2,14,18,11,21,11],18)
			_l([23,11,27,12,b-2,14],18)
			if person == GU or person == TEACHER:
				_l([14,14,13,18,14,23,13,27],16)
				_l([13,14,12,17,13,23],18)
				if not profile:
					_l([28,14,30,18,29,24,30,27],16)
					_line(30,16,31,21,18)
				if person==TEACHER:
					_r(17,18,19,18,18)
					_r(24,18,26,18,18)
					_line(13,16,14,19,19)
					_l([16,12,21,10,25,11],19)
		if profile:
			_f([12,14,18,11,23,13,23,16,21,19,21,22,19,18,16,19,15,22,13,20],16)
			_f([13,14,17,12,20,12,21,15,18,17,15,18],17)
			_l([13,15,15,13,18,12,20,13],18)
			_r(17,19,19,21,13)
			_r(17,19,18,20,15)
			_l([21,16,20,20,21,22],17)
			if person in [GU,TEACHER]: _l([20,16,21,21,20,23,20,26],18)

	func _back_hair() -> void:
		_f([12,14,16,10,23,9,29,11,31,14,30,19,26,23,20,24,14,21],17)
		_f([13,14,17,10,22,9,27,11,29,14,25,16,18,17,13,16],18)
		_l([13,14,19,11,23,10,28,12],19)
		_l([12,17,18,20,21,19,25,20,31,16],16)
		_l([16,12,20,14,22,15,26,12],17)
		_l([14,16,17,15,20,16,24,15,27,16],17)
		_l([16,19,19,21,23,22,27,20],18)
		if person == HERO:
			_f([12,15,9,17,13,18,11,22,15,20,14,24,17,22,18,26,20,24,23,28,23,24,28,26,27,23,31,22,29,20,33,18,29,14,23,20,17,18],16)
			_l([14,19,19,22,20,21,24,23,28,21],17)
			_line(17,21,19,22,18)
		if person in [GU,TEACHER,SOUL]:
			var d := -stride
			_f([17,13,26,13,25,20,27,27,25+d,36,22+d,40,22+d,34,18,37,19,29,16,26,18,20],16)
			_f([18,15,25,15,23,20,25,28,22+d,35,22+d,30,20,33,19,26],17)
			_l([20,16,19,21,22,28,21+d,33],18)
			_l([23,16,22,20,24,27,23+d,30],18)
			_l([20,16,20,21,21,23],19)
			_r(17,13,25,15,8)
			_r(18,13,24,14,10)
			_p(20,13,11)
			if person==GU:
				_l([18,15,16,20,17,25,15+d,28],9)
				_l([19,15,17,20,18,23],11)

	func _crown() -> void:
		var prior := ox
		if profile: ox -= 4
		if person == SOUL:
			_f([12,14,10,10,15,11,14,5,19,9,21,3,24,3,22,6,25,9,30,5,29,11,34,9,32,16,25,12,21,14],17)
			_l([12,12,16,13,19,11,18,9,22,11,24,9,26,11,30,10],18)
			_l([20,10,22,8,21,6,23,4],19)
			_p(29,8,30)
			_p(16,10,31)
		elif person in [CLERK,GUARD,COURIER,TRADER]:
			_f([10,13,13,9,14,7,18,5,25,5,30,7,31,11,33,14,26,13,17,13,10,15],3)
			_f([12,11,17,7,20,6,24,6,29,9,30,11],5)
			_l([14,10,18,7,21,6,23,7],6)
			_r(11,12,32,14,8)
			_line(12,13,31,13,10)
			_r(21,12,23,14,25)
			_p(22,13,27)
			if person == CLERK:
				_f([15,8,15,3,17,2,26,2,28,3,28,8],3)
				_r(16,3,26,6,4)
				_l([16,6,16,4,18,3,23,3],5)
				_r(6,12,11,13,3)
				_r(32,12,37,13,3)
			if person == COURIER:
				_r(14,8,15,14,24)
				_line(14,9,11,4,26)
			if person == TRADER:
				_f([6,14,10,11,17,8,25,8,32,11,37,14,35,16,25,14,18,14,7,16],21)
				_f([8,14,15,10,24,9,32,12,35,14,26,13,18,13],23)
				_l([10,13,17,10,23,10,27,11],26)
			if profile:
				_r(29,12,36,14,8)
				_r(30,13,35,13,10)
		else:
			if person == HERO: ox -= 1
			if broad: ox -= 2
			var y := 4 if broad else 2
			if person==HERO: y = 3
			_f([16,y+4,17,y+1,20,y,24,y,27,y+2,27,y+5,23,y+8,18,y+7],16)
			_f([17,y+4,18,y+2,20,y+1,24,y+1,26,y+3,24,y+5,21,y+6],17)
			_l([18,y+4,20,y+2,22,y+2,24,y+3],18)
			_line(19,y+3,21,y+2,19)
			if person == HERO:
				_l([18,5,15,4,16,7,12,6,14,8,17,8],16)
				_l([26,6,29,6,27,8,30,9,26,10],16)
				_r(17,8,25,9,9)
				_line(18,8,23,8,10)
				_line(17,9,14,9,11)
				_l([18,8,14,8,9,11,7,10],9)
				_l([18,9,14,10,12,13,9,14],10)
				_p(16,8,11)
			elif person == GU:
				_f([16,5,19,7,21,5,24,7,27,5,26,10,17,10],8)
				_l([16,5,18,8,21,6,24,8,27,5],11)
				_r(17,9,26,9,10)
				_line(13,8,30,8,25)
				_r(12,7,14,8,30)
				_p(13,7,31)
				_r(20,6,23,10,8)
				_r(21,6,22,9,30)
				_p(21,7,31)
			elif person == TEACHER:
				_r(17,8,26,10,8)
				_r(18,8,25,9,10)
				_line(13,9,30,6,25)
				_r(28,5,30,7,26)
				_p(29,5,27)
		ox = prior
		if broad:
			_r(11,13,32,15,8)
			_r(11,13,31,14,10)
			_r(13,13,20,13,11)
			_r(10,13,13,16,9)
			_l([11,15,12,14,13,15],11)
			if person==PUPPET:
				_r(19,12,23,16,8)
				_r(20,13,22,15,11)
				_p(21,14,30)

	func _construct() -> void:
		if diagonal: ox = 1
		_f([11,10,16,6,27,6,32,10,32,23,29,26,14,26,11,23],8)
		_r(12,11,31,22,20)
		for j in range(5):
			var x := 12+j*4
			_r(x,12,x+2,22,22)
			_line(x+1,13,x+1,21,23)
		_r(10,11,33,14,8)
		_r(11,12,32,13,10)
		_r(12,16,31,20,1)
		_r(13,24,30,25,9)
		for x in [12,30]:
			_r(x,12,x+1,13,26)
			_p(x,12,27)
		if diagonal:
			_f([11,11,16,13,16,24,11,22],20)
			_r(12,14,14,21,21)
			_r(12,16,14,19,8)
			_p(13,17,26)
		if not back:
			for x in ([27] if profile else ([21,28] if diagonal else [16,26])):
				_r(x-1,17,x+2,19,29)
				_r(x,17,x+1,18,27)
				_p(x,18,28)
		else:
			_r(19,15,24,22,24)
			_r(20,15,23,21,26)
			_r(17,15,26,17,23)

	func _mist() -> void:
		_f([12,39,28,39,32,49,28,53,31,58,27,57,21,61,14,59,19,57,14,55,8,56,12,50],3)
		_f([16,41,26,43,26,50,24,54,26,57,21,60,17,59,21,57,16,53,12,54],5)
		_l([11,51,14,53,20,53,23,55,22,58],7)
		_l([17,58,20,58,22,56],30)
		_l([30,47,26,51,25,54],10)
		_l([9,55,13,56,16,55],6)
		for i in range(5):
			var x := 4+i%2*33+absi(i-2)-stride
			var y := 11+posmod(i*17-pose*3,46)
			if passing: y -= 2
			_r(x,y,x+1,y+2,5)
			_p(x,y+1,31)
