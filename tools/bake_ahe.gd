extends SceneTree
## Rebuild the two walk cycles with --headless --script res://tools/bake_ahe.gd.
## Rig for character 132. Source art is a single right-facing three-quarter pose.
## Each row has four idle poses, eight walk and eight run poses. Sole at (40,106).
const Proportions := preload("res://tools/proportions.gd")
const CELL := Vector2i(80,112)
const HERO := 132
const INK := Color("23181b")
const HAIR := [Color("130e0f"), Color("1e1717"), Color("292228"), Color("362f2f"), Color("4a3f44")]
var source: Image

func _initialize() -> void:
	var original := Image.load_from_file(ProjectSettings.globalize_path(Proportions.SOURCE))
	if original == null:
		quit(1)
		return
	source = original.get_region(Rect2i(CELL*Vector2i((HERO-1)%20, floori((HERO-1)/20.0)),CELL))
	var rig:=Proportions.new(source,HERO)
	for pack in [false,true]:
		var sheet := Image.create(1600,896,false,Image.FORMAT_RGBA8)
		var stamped:=Image.create(1600,896,false,Image.FORMAT_RGBA8)
		for direction in 8:
			for frame in 20:
				var raw := draw_pose(direction,frame,pack)
				var rise:=13-raw.get_used_rect().position.y
				var pose:=rig.pose(raw,rise)
				if pack:
					if direction in [0,1,2,6,7]:
						var x: int = [46,48,50,0,0,0,29,31][direction]
						var at:=Vector2i(x,35-rise)
						raw.fill_rect(Rect2i(at-Vector2i(2,1),Vector2i(5,3)),Color("a72423"))
						raw.fill_rect(Rect2i(at-Vector2i(1,2),Vector2i(3,4)),Color("df3025"))
						raw.set_pixelv(at-Vector2i(1,1),Color("ff9972"))
					stamped.blit_rect(rig.pose(raw,rise),Rect2i(Vector2i.ZERO,CELL),Vector2i(frame,direction)*CELL)
				var used := pose.get_used_rect()
				if used.end.y != 106 or used.position.x <= 0 or used.end.x >= 80:
					printerr("Frame outside rig ",[direction,frame,used])
					quit(1)
					return
				sheet.blit_rect(pose,Rect2i(Vector2i.ZERO,CELL),Vector2i(frame,direction)*CELL)
		var path := "res://xianxia/hero_basket.png" if pack else "res://xianxia/hero.png"
		if sheet.save_png(path) != OK:
			quit(1)
			return
		print("Baked ",path)
		if pack:
			if stamped.save_png("res://xianxia/hero_stamp.png") != OK:
				quit(1)
				return
	quit(0)

# Wicker ribs, rolled rim, strap knots and sprigs of herbs.
func basket(pic: Image, cx: int, top: int, side: bool) -> void:
	var radius := 10 if side else 13
	for y in 32:
		var edge := radius - maxi(0,floori((y-2)/9.0)) - (1 if y==31 else 0)
		for x in range(-edge,edge+1):
			var c := Color("a55c30") if (x+3*(y/3))%6 < 3 else Color("c6813f")
			if y%3==0: c=Color("774126")
			if x < -edge+4 or x > edge-3: c=c.darkened(.29)
			if y in [1,2,4,24,25,29]: c=Color("e8af60") if y in [1,24] else Color("ad6932")
			if abs(x)==edge or y in [0,5,26,31]: c=INK
			pic.set_pixel(cx+x,top+y,c)
	for k in 5:
		var x := cx-7+k*3
		for j in (5+k%3*2):
			pic.fill_rect(Rect2i(x+roundi((k-2)*j*.35),top-j,3,2),Color("25362b"))
			pic.set_pixel(x+roundi((k-2)*j*.35)+1,top-j,Color("91b954") if k%2==0 else Color("588443"))

func back_pixel(x: int, y: int, color: Color, diagonal: bool) -> Color:
	if y<25 or x<32 or y>79: return color
	if y<=41:
		if diagonal and x>=49 and y>=30 and y<=37: return color
		var level := clampi(3-(y-24)/5-int(x>48)+int((x+int(y*.44))%7<2),0,4)
		return HAIR[level]
	if x>=50: return color
	if y<57: return Color("baa9a7") if (x-y/4)%9>1 else Color("a49394")
	if y<64: return Color("373440") if y==58 or y==63 else Color("6e7692")
	return Color("a49394") if (x+y/6)%7<2 else Color("c5b4af")

func draw_pose(direction: int, frame: int, pack: bool) -> Image:
	var out := Image.create(80,112,false,Image.FORMAT_RGBA8)
	var view := mini(direction,8-direction)
	var back := view>=3
	var side := sin(view*PI/4.)
	var running := frame>=12
	var moving := frame>=4
	var phase := (frame-4)*PI/4.
	var stride := sin(phase) if moving else 0.
	var passing := cos(phase) if moving else 0.
	var bounce := roundi(absf(passing)*(3. if running else 2.)) if moving else int(frame==1)
	var lean := (5. if running else 1. if moving else 0.)*side
	var offset := roundi(lean*.63)
	if pack and not back: basket(out,40-roundi(19.*side)+offset,43-bounce,view==2)
	# Paint the far leg first. Stance foot stays level as the other foot lifts.
	for left in [false,true]:
		var sign_x := 1. if left else -1.
		var lift := roundi(maxf(0.,passing*sign_x)*(7. if running else 4.))
		var advance := stride*sign_x*(13. if running else 9.)
		var dx := (advance+(5. if moving else 2.)*sign_x)*side
		for py in range(79-bounce,106-lift):
			var u := smoothstep(79.-bounce,100.-lift,py)
			var y := py+roundi(lerpf(bounce,float(lift-int(not left)),u))
			for x in range(25 if left else 41,41 if left else 57):
				var c := source.get_pixel(x,y)
				if c.a==0.: continue
				var px := x+roundi(u*dx)
				if back and not left and y>=99: px-=mini(y-98,3)
				out.set_pixel(px,py,c)
	# Lower tunic, folded sleeves, hands, face and hair. Keep native colour edges.
	for near_arm in [false,true]:
		for y in range(13,85):
			var shift := roundi(lean*clampf((85.-y)/58.,0.,1.))
			var swing := roundi(stride*side*smoothstep(52.,76.,y)*(8. if running else 5.))
			for x in range(23,57):
				var color := source.get_pixel(x,y)
				if color.a==0.: continue
				var arm := y>=56 and y<=77 and x<=33
				if arm!=near_arm: continue
				if back: color=back_pixel(x,y,color,view==3)
				if not back and frame==2 and y in [31,32,33] and (x in [42,43,44,45] or x in [48,49,50]):
					color = Color("362f2f") if y==32 else Color("efb48c")
				var px := x+shift
				if arm: px-=swing
				elif y>55 and x>=52: px+=roundi(swing*.35)
				if y<41 and view==0: px-=2
				if y<41 and view==2: px+=2
				out.set_pixel(px,y-bounce,color)
				if arm and swing>0 and y>=58 and x==33:
					out.fill_rect(Rect2i(px+1,y-bounce,swing,1),Color("82716f"))
	if pack:
		if back: basket(out,40+offset-(6 if view==3 else 0),43-bounce,false)
		else:
			for y in range(45,61):
				var x := 32+roundi((y-45)*.38)+offset
				out.fill_rect(Rect2i(x,y-bounce,3,1),Color("54321f"))
				out.set_pixel(x+1,y-bounce,Color("ce8a4d"))
	if direction>4: out.flip_x()
	return out
