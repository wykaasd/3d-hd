extends RefCounted

const Figure=preload("res://people/figure.gd")
var speaker: Figure
var title := ""
var pages: Array[String] = []
var index := 0
var weight := 0.0
var turn := 0.0
var focus := Vector3.ZERO
var spacing := 0.0

func begin(game, person: Figure, caption: String, lines: Array):
	speaker = person
	title = caption
	index = 0
	pages.clear()
	for line in lines:
		var sentence := ""
		for letter in line:
			sentence += letter
			if letter in "。！？" or sentence.length() >= 30:
				pages.append(sentence)
				sentence = ""
		if sentence: pages.append(sentence)
	var offset: Vector3 = speaker.global_position - game.hero.position
	var bearing := Vector2(offset.x, offset.z).rotated(game.camera_angle())
	spacing = bearing.length()
	turn = 0.
	if spacing > .1 and absf(bearing.x) < spacing*.58:
		var lateral := asin(clampf(bearing.x / spacing,-1.,1.))
		turn = signf(bearing.y) * (lateral - (.62 if lateral>=0 else -.62))
	var chest = speaker.figure.global_position + Vector3.UP*speaker.height*.54
	focus = (game.hero.position + Vector3.UP*.96).lerp(chest,.58)

func advance():
	if index+1<pages.size():
		index+=1
	else:
		speaker=null
		pages.clear()
		index=0

func step(delta: float, snap: bool):
	var goal := 1. if speaker else 0.
	weight = goal if snap else move_toward(weight,goal,delta/(.36 if speaker else .29))
	return smoothstep(0.,1.,weight)

func paper(rect: Rect2, cut: float) -> PackedVector2Array:
	var left=rect.position.x
	var top=rect.position.y
	var right=rect.end.x
	var bottom=rect.end.y
	return PackedVector2Array([Vector2(left+cut,top),Vector2(right-cut,top),Vector2(right,top+cut),
		Vector2(right,bottom-cut),Vector2(right-cut,bottom),Vector2(left+cut,bottom),
		Vector2(left,bottom-cut),Vector2(left,top+cut),Vector2(left+cut,top)])

func wrap_lines(words: String) -> Array:
	if words.length()<=13: return [words]
	var middle=ceili(words.length()*.5)
	for offset in [0,-1,1,-2,2,-3,3]:
		var pos=middle+offset
		if words[pos-1] in "，、：；": return [words.left(pos),words.substr(pos)]
	if words[middle] in "，。？！、": middle+=1
	return [words.left(middle),words.substr(middle)]

func draw(ui,show_key=true,anchor=null,top_edge=12.):
	var camera=ui.game.camera
	var crown=speaker.figure.global_position+Vector3.UP*speaker.height
	var head: Vector2=camera.unproject_position(crown) if anchor==null else anchor
	var lines=wrap_lines(pages[index])
	var font_size=27
	var width=0.
	for line in lines:
		width=maxf(width,ui.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	var name_size=22 if title.length()<=3 else 19
	var size=Vector2(maxf(305.,width+159.) if show_key else width+118.,maxf(56.+37.*lines.size(),title.length()*(name_size+3)+30.))
	var origin=Vector2(clampf(head.x-size.x*.5,16.,ui.size.x-size.x-16.),maxf(top_edge,head.y-size.y-31.)).round()
	var box=Rect2(origin,size)
	var ink=Color("40281d")
	var cream=Color("f8e8c6")
	var gold=Color("bc9458")
	var seal=Color("873d2c")
	var tail=Vector2(clampf(roundf(head.x)-9.,box.position.x+77.,box.end.x-48.),box.end.y)
	ui.draw_colored_polygon(paper(Rect2(origin+Vector2(1,6),size),11),Color("160d0b75"))
	ui.draw_colored_polygon(paper(box,11),ink)
	ui.draw_colored_polygon(paper(box.grow(-2),10),cream)
	ui.draw_polyline(paper(box.grow(-8),7),gold,1.2,true)
	ui.draw_colored_polygon([tail+Vector2(-17,-2),tail+Vector2(9,19),tail+Vector2(17,-2)],ink)
	ui.draw_colored_polygon([tail+Vector2(-20,-10),tail+Vector2(8,15),tail+Vector2(17,-10)],cream)
	var tab=Rect2(origin+Vector2(23,2),Vector2(47,size.y-16))
	ui.draw_rect(tab,seal)
	ui.draw_rect(tab.grow(-4),gold,false,1.)
	for slot in title.length():
		var baseline=tab.get_center().y+(slot-(title.length()-1)*.5)*(name_size+3)+name_size*.36
		ui.draw_string(ui.font,Vector2(tab.position.x,baseline).round(),title[slot],HORIZONTAL_ALIGNMENT_CENTER,47,name_size,cream)
	for row in lines.size():
		var baseline=box.get_center().y+(row-(lines.size()-1)*.5)*37.+9.
		ui.draw_string(ui.font,Vector2(origin.x+91,baseline).round(),lines[row],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size,Color("311e16"))
	if not show_key:return
	var hint=box.end-Vector2(40,33)
	ui.draw_rect(Rect2(hint-Vector2(12,11),Vector2(24,22)),seal,false,1.2)
	ui.draw_string(ui.font,hint+Vector2(-12,6),"E",HORIZONTAL_ALIGNMENT_CENTER,24,18,seal)
	if index+1<pages.size():
		var mark=hint+Vector2(0,16+sin(ui.age*5.)*1.4)
		ui.draw_polyline([mark+Vector2(-5,0),mark+Vector2(0,3),mark+Vector2(5,0)],seal,1.7,true)
