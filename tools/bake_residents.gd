extends SceneTree
## Prepare clip heights and northbound hair and collar pixels from the original atlas.
## godot --headless --path . --script res://tools/bake_residents.gd
const Proportions := preload("res://tools/proportions.gd")
const CELL := Vector2i(80,112)
const SOLE := 106
const ROOT := "res://xianxia/"
const INK := Color("201820")

func _initialize():
	var front := Image.load_from_file(ProjectSettings.globalize_path(Proportions.SOURCE))
	var back := front.duplicate()
	var heights := []
	for tile in 200:
		var at := Vector2i(tile%20,tile/20)*CELL
		var person := front.get_region(Rect2i(at,CELL))
		var used := person.get_used_rect()
		assert(used.end.y==SOLE)
		var rig:=Proportions.new(person,tile+1)
		var fitted:=rig.pose(person)
		turn_away(person,used,tile+1)
		var rear:=rig.pose(person)
		var bounds:=fitted.get_used_rect()
		if bounds.size.y!=rig.stature or bounds.end.y!=SOLE or rear.get_used_rect()!=bounds:
			printerr("Registration failed ",[tile+1,rig.stature,bounds,rear.get_used_rect()])
			quit(1)
			return
		heights.append(rig.stature)
		front.blit_rect(fitted,Rect2i(Vector2i.ZERO,CELL),at)
		back.blit_rect(rear,Rect2i(Vector2i.ZERO,CELL),at)
	if front.save_png(ROOT+"standing.png")!=OK:
		quit(1)
		return
	var file := FileAccess.open(ROOT+"heights.json",FileAccess.WRITE)
	file.store_line(JSON.stringify(heights))
	file.close()
	if back.save_png(ROOT+"facing_back.png")!=OK:
		quit(1)
		return
	print("Baked ",heights.size()," heights and rear views")
	quit()

func turn_away(pic:Image, bounds:Rect2i, number:int):
	var top := bounds.position.y
	var young := bounds.size.y==81
	var jaw := 57 if young else 43 if bounds.size.y==93 else 39 if bounds.size.y==98 else 37
	var crown := jaw-(23 if young else 22)
	var palette := []
	# Sample the original hair beside the ear. Preserve silver hair, brown
	# braids, kerchiefs, topknots, ribbons and ornaments outside the face.
	for y in range(crown,crown+13):
		for x in range(30,44):
			var c:=pic.get_pixel(x,y)
			if c.a>.5 and c.get_luminance()>.048 and not (c.r>.61 and c.r-c.b>.18):palette.append(c)
	palette.sort_custom(func(a,b):return a.get_luminance()<b.get_luminance())
	var base:Color=palette[int(palette.size()*.52)] if palette else Color("403335")
	if number in [56,62,65,68,80,92,103,112,115,117,123,133,134,142,154,155,165,167,173,175,179,193]:
		base=Color("a59a9d")
	if number in [28,173]:base=Color("36282b")
	var tones := [base.darkened(.58),base.darkened(.32),base,base.lightened(.065),base.lightened(.135)]
	var radius := 15 if young else 14
	for y in range(maxi(top,crown),jaw+3):
		if number in [28,173] and y<jaw-17:continue
		var curve := float(y-crown)/float(jaw-crown)
		var start := 40-radius+roundi(6.*pow(absf(curve-.46)*1.85,3.))
		for x in range(start,64):
			var src := pic.get_pixel(x,y)
			if src.a<.5:continue
			if y>=jaw and (x<32 or x>51):continue
			var lock := floori(x+3.*sin((y-crown)*.15)+1.7*curve)
			var band := posmod(lock,7)
			var light := 2+int(curve<.46)-int(curve>.72)-int(x>49)-int(x<32)
			if band==0 or band==5:light-=1
			if band==2 and curve<.55:light+=1
			var edge := pic.get_pixel(x+1,y).a<.5 or pic.get_pixel(x,y-1).a<.5 or pic.get_pixel(x,y+1).a<.5
			pic.set_pixel(x,y,INK if edge else tones[clampi(light,0,4)])
	# Tied rear collar and the crown of the knot sit over the crossed lapels.
	var original:Image=pic.duplicate()
	for y in range(jaw,jaw+16):
		var w:=8+mini(4,(y-jaw)/2)
		var cloth:=original.get_pixel(29,y)
		if cloth.a<.5 or cloth.get_luminance()<.05:cloth=original.get_pixel(33,jaw+10)
		if cloth.a<.5:continue
		for x in range(40-w,41+w):
			if original.get_pixel(x,y).a<.5:continue
			var from:=cloth
			var dy:=y-jaw
			var dx:=absi(40-x)
			if dy<=3-dx/4:from=INK
			elif dy<=5-dx/4:from=cloth.darkened(.2)
			elif dx>7:from=cloth.darkened(.13)
			elif dx<=3:from=cloth.lightened(.04)
			pic.set_pixel(x,y,from)
	# A gathered section, crosswise tie and a few short strands. Keep the
	# existing headdress silhouette, including the two broad straw hats.
	if number in [28,173,153,167]:return
	var high:=number in [2,16,20,33,37,49,58,59,79,89,117,124,132,133,151,177,183,189]
	var cy:=jaw-(16 if high else 6)
	var cx:=38
	for y in range(-5,10):
		for x in range(-7,8):
			var q:=Vector2i(cx+x,cy+y)
			if pic.get_pixelv(q).a<.5:continue
			var d:=x*x+y*y*1.6
			if d<47.:
				var l:=3 if y<0 else 1
				if y==-2 or y==1:l+=1
				if x< -3 or x>3:l-=1
				pic.set_pixelv(q,INK if d>=34. else tones[l])
			elif absi(x)<5 and y>=5 and y<8:
				pic.set_pixelv(q,Color("be904e") if y==6 else INK)
