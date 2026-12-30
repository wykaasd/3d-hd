extends RefCounted
## 三师弟。仅在生成帧缓存时补画脸部，保留原图集的发髻、动作和脚底。
## 点号沿用原像素，下划线抹去旧下颌的方角。左向复用右向的透视。
const INK := {
	"_": Color.TRANSPARENT, "#": Color("211926"), "k": Color("241f2b"),
	"h": Color("33303c"), "H": Color("413f4d"), "L": Color("575866"),
	"b": Color("503033"), "r": Color("975048"), "o": Color("d67a59"),
	"t": Color("ed9b70"), "s": Color("fac196"), "f": Color("ffce9e"),
	"w": Color("fff2dc"), "a": Color("ebcdba"), "q": Color("44313a"),
	"p": Color("14202a"), "i": Color("233943"), "g": Color("23665b"), "j": Color("388274")
}

const FRONT := [
	".....hHhkHhh.....",
	"....hhHkkhHhh....",
	"...hLhhkoHHkhh...",
	"..hHhhktskkHhhH..",
	"..hhkktsftktkhh..",
	"..hkktsfffoftkh..",
	"..hkbqotstoqbkh..",
	"..hkstqfffqtskh..",
	"#hktpppfffppptkh#",
	"#tktwipfffpiwtkt#",
	"_rotwgjfffjgwtor_",
	"__#tssffsffsst#__",
	"___#otsfffsto#___",
	"....brtssstrb....",
	"......brorb......"
]

const THREE_QUARTER := [
	"......hHhHhh..",
	".....hhHhokHkh",
	"....hHhkttkHhk",
	"...hHhktfsokt#",
	"...hhkbqostobk",
	".##hksttrsfoth",
	"#stkhtpppfppp#",
	"#otkktwipfaip#",
	"#rototwgjfwjg#",
	".##tssfffffst#",
	"..##rotsffst#.",
	"...##brtssrb#_"
]

const PROFILE := [
	".....hhHhHh..",
	"....hHhHkohh.",
	"....hHhktstkh",
	"...hHhktsfftk",
	"...hHkkbqqstk",
	"..#hhktstrot#",
	"#otkhktpppst#",
	"#sokhktwipfs#",
	"#ottskswgjffb",
	".##otssfffst#",
	"..#botsffft#.",
	"..#orttssrb.."
]

static func paint(frame: Image, row: int, running: bool) -> void:
	var turn := mini(row, 8 - row)
	if turn > 2: return # 背向的三排没有正脸。
	var lines: Array = [FRONT, THREE_QUARTER, PROFILE][turn]
	# 步态有一至两像素起伏。以发髻顶端为基准，斜向、侧向跑姿另向前倾一格。
	var top := frame.get_used_rect().position.y + 8
	var left := 24 + turn * 2 + int(running and turn != 0)
	for y in lines.size():
		var line: String = lines[y]
		for x in line.length():
			var key := line[x]
			if key == ".": continue
			var px := left + x
			if row > 4: px = frame.get_width() - 1 - px
			frame.set_pixel(px, top + y, INK[key])
