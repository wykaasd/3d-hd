extends Node2D
var hero_pass := false
var speed := 0.0
var ripple := 0.0
var front := false
var rear := false
var game
var age = -1.0
var kind = 0

const INK = Color("181422")
const HAIR = Color("2b2232")
const HAIR_LIT = Color("58404a")
const EDGE = Color("ae7152")
const FACE = Color("ffce89")
const SKIN = Color("dc8054")
const SHADE = Color("914037")
const NAVY = Color("1a243c")
const DEEP = Color("173c57")
const BLUE = Color("276685")
const AZURE = Color("4493a2")
const SILK = Color("b6e1cb")
const GOLD = Color("f6b34d")
const WHITE = Color("fff3bd")
const RED = Color("cc3527")
const RUST = Color("792032")
const AQUA = Color("35e9d1")
const JADE = Color("0b918f")
const LIGHT = Color("e2fff2")
var unit
var air
var lift
var mirror := 1.0
var depth := 0.0

func project(point):
	return game.lens.unproject_position(point)/(2.0 if hero_pass else 4.0)

func joint(bone):
	var spot = project(game.actor.rig.to_global(game.actor.pose(bone).origin))
	spot.x *= mirror
	return spot

func line_between(start,end,width,paint):
	draw_line(start,end,paint,maxf(.95,width*unit),false)

func patch_at(origin,steps,paint,angle=0.0):
	var shape = PackedVector2Array()
	for index in range(0,steps.size(),2):
		shape.append(origin+Vector2(steps[index],steps[index+1]).rotated(angle)*unit)
	if not Geometry2D.triangulate_polygon(shape).is_empty():
		draw_colored_polygon(shape,paint)

func orb(point,radius,paint):
	draw_circle(point,radius*unit,paint,true,-1,false)

func stroke(start,end,radius,shade,lit):
	line_between(start,end,radius*2+2.4,INK)
	orb(start,radius+1.2,INK)
	orb(end,radius+1.2,INK)
	line_between(start,end,radius*2,shade)
	orb(start,radius,shade)
	orb(end,radius,shade)
	var normal = (end-start).normalized().orthogonal()
	if normal.y+normal.x>.0:
		normal = -normal
	line_between(start+normal*radius*.54,end+normal*radius*.54,radius*.71,lit)

func leg(side):
	var hip = joint("thigh"+side)
	var knee = joint("shin"+side)
	var boot = joint("foot"+side)
	var near = side==(".R" if mirror>0 else ".L")
	var tint = DEEP if near else NAVY
	stroke(hip,knee,5.6,NAVY,tint)
	stroke(knee,boot,4.15,INK,NAVY)
	var slope = (boot-knee).angle()-PI*.5
	patch_at(knee,[-5,-3,4,-5,6,2,3,5,-5,4],NAVY,slope)
	patch_at(knee,[-4,-2,4,-3,-1,-1,-4,2],tint,slope)
	for stripe in [.22,.35,.72]:
		var spot = knee.lerp(boot,stripe)
		var shade = GOLD if stripe==.35 else BLUE
		patch_at(spot,[-5,-1,5,-2,5,0,-5,1],shade,slope)
	var tilt = clampf(slope,-1.57,.18)
	if game.live and not game.arena.active:
		tilt = game.actor.toe_pitch[side]
		boot.y -= unit*maxf(0,sin(tilt)*4)
	else:
		boot.x += maxf(0,-tilt)*unit*.92
	var length = 10.7-4.6*absf(depth)
	patch_at(boot,[-5,-5,3,-5,length-3,-1,length,0,length,4,length-2,6,-5,6],INK,tilt)
	patch_at(boot,[-4,3,length-1,2,length-2,4,-4,4],WHITE if near else EDGE,tilt)
	patch_at(boot,[-4,-4,2,-4,length-2,1,-4,2],NAVY,tilt)
	patch_at(boot,[-3,-3,2,-3,5,-1,1,-1],BLUE,tilt)
	patch_at(boot,[length-4,1,length-2,0,length-1,1,length-3,2],SILK,tilt)

func arm(side):
	var shoulder = joint("upper_arm"+side)
	var elbow = joint("forearm"+side)
	var wrist = joint("hand"+side)
	var near = side==(".R" if mirror>0 else ".L")
	var axis = (wrist-elbow).normalized()
	var fist = wrist+axis*unit*3.5
	var turn = axis.angle()
	stroke(shoulder,elbow,5.95,DEEP if near else NAVY,BLUE if near else DEEP)
	stroke(elbow,wrist,5.15,BLUE if near else DEEP,AZURE if near else BLUE)
	var slope = (elbow-shoulder).angle()
	patch_at(shoulder,[-4,-4,2,-6,7,-5,6,-3,1,-3],AZURE if near else BLUE,slope)
	patch_at(shoulder,[3,-4,6,-5,7,4,5,4],SILK if near else BLUE,slope)
	patch_at(elbow,[-3,-5,5,-4,1,-2,5,-1,-3,1,0,-2],DEEP,turn)
	patch_at(elbow,[-3,-4,2,-5,-1,-3],SILK,turn)
	patch_at(wrist,[-8,-7,0,-6,1,6,-8,7],INK,turn)
	patch_at(wrist,[-7,-6,-3,-5,-3,5,-7,6],NAVY,turn)
	patch_at(wrist,[-3,-6,-1,-6,-1,6,-3,6],GOLD,turn)
	patch_at(wrist,[-7,-6,-5,-6,-5,-2,-7,-2],SILK,turn)
	patch_at(fist,[-4,-4,2,-5,5,-2,5,3,2,5,-4,4],INK,turn)
	patch_at(fist,[-3,-3,2,-3,4,-2,4,2,1,3,-3,3],SKIN,turn)
	patch_at(fist,[-3,-3,2,-3,4,-1,1,1,-3,1],FACE,turn)
	patch_at(fist,[-3,-1,0,0,2,2,-2,1],SHADE,turn)
	patch_at(wrist,[-6,0,-5,-2,-3,0,-5,2],GOLD,turn)
	if game.move==3 and game.tick>.34 and game.tick<3.64:
		line_between(fist,fist+axis*unit*9,3.4,INK)
		line_between(fist,fist+axis*unit*9,1.7,FACE)

func head(origin):
	var tilt = -.31*lift+.034*speed
	if front or rear:
		orb(origin,13.6,INK)
		if front:
			patch_at(origin,[-11,-7,11,-7,11,6,6,11,1,13,-3,12,-10,7],SKIN)
			patch_at(origin,[-8,-3,10,-3,10,6,4,11,0,12,-7,7],FACE)
			for side in [-1,1]:
				patch_at(origin,[2*side,1,9*side,-1,7*side,5,4*side,5],WHITE)
				patch_at(origin,[2*side,2,10*side,0,8*side,2,7*side,5,4*side,5],INK)
				patch_at(origin,[2*side,0,7*side,-3,10*side,-2],HAIR_LIT)
				orb(origin+Vector2(5*side,3)*unit,.8,WHITE)
				patch_at(origin,[5*side,6,9*side,5,8*side,7],SKIN)
			line_between(origin+Vector2(-2,8)*unit,origin+Vector2(2,8)*unit,.8,SHADE)
			patch_at(origin,[-14,-3,-9,-13,2,-16,11,-12,15,0,9,-4,10,6,6,-6,4,-1,0,-6,-4,2,-4,-5,-9,0,-10,7],INK)
			patch_at(origin,[-12,-5,-7,-12,1,-14,8,-12,11,-8,3,-10,0,-8,-3,-3,-3,-9],HAIR)
			patch_at(origin,[-11,-6,-7,-11,1,-13,-3,-10,-3,-11],HAIR_LIT)
		else:
			orb(origin+Vector2.UP*unit*2,12,HAIR)
			patch_at(origin,[-11,-4,-7,-11,2,-13,8,-9,-1,-10],HAIR_LIT)
			patch_at(origin,[-12,-2,-11,7,-6,12,-3,8,0,14,6,9,7,11,12,4,13,-2,6,4,9,-4,-5,0],INK)
		orb(origin+Vector2.UP*unit*15,5,INK)
		patch_at(origin,[-4,-16,-2,-19,3,-18,0,-17],EDGE)
		if rear:
			var lag = .14*sin(game.clock*4)+.35*speed*sin(game.arena.phase-.7)
			patch_at(origin,[-5,-12,3,-11,5,1,2,17,-7,24,-4,14,-9,20,-6,7],INK,lag)
			patch_at(origin,[-4,-10,1,-9,2,2,-5,17,-3,6],HAIR_LIT,lag)
		patch_at(origin,[-5,-12,4,-12,4,-8,0,-9,-5,-8],RED)
		orb(origin+Vector2.UP*unit*10,1.5,GOLD)
		return
	var tie = origin+Vector2(-9,-10)*unit
	var swing = .12*sin(game.clock*5)+air*.51+.39*speed+.16*ripple
	patch_at(tie,[2,-2,-6,-7,-12,-4,-17,9,-22,15,-14,13,-10,9,-12,15,-5,9,-2,2],INK,swing)
	patch_at(tie,[-2,-2,-7,-4,-10,-2,-15,10,-10,5,-8,1,-6,1],HAIR_LIT,swing)
	patch_at(tie,[-3,-5,-9,-6,-12,-3,-14,4,-10,-2],EDGE,swing)
	patch_at(tie,[-2,1,-8,4,-12,15,-19,20,-12,18,-7,13],HAIR,swing)
	patch_at(tie,[-7,-3,-11,2,-14,10,-9,4],EDGE,swing)
	patch_at(tie,[-3,1,-12,8,-22,11,-14,11,-4,7],RED,swing-.16)
	patch_at(tie,[-6,-2,-3,-7,4,-4,2,5,-4,3],RUST)
	patch_at(tie,[-5,-3,-3,-6,2,-4,-2,2],RED)
	patch_at(tie,[-3,-5,-1,-6,2,-4,-2,-4],GOLD)
	patch_at(origin,[-10,-10,1,-15,11,-11,14,-6,13,2,15,5,13,6,12,11,4,14,-6,12,-12,5],INK,tilt)
	patch_at(origin,[-6,-6,10,-6,12,-3,12,3,13,5,11,6,11,10,5,12,-4,9],SKIN,tilt)
	patch_at(origin,[2,0,11,-2,11,3,13,5,11,5,10,10,6,11,2,9],FACE,tilt)
	patch_at(origin,[4,3,10,2,10,6,5,6],WHITE,tilt)
	patch_at(origin,[4,1,11,2,10,3,6,3],SHADE,tilt)
	patch_at(origin,[5,2,11,2,10,6,8,7,7,4],INK,tilt)
	patch_at(origin,[8,3,9.4,3,9.4,4.3,8,4.3],WHITE,tilt)
	patch_at(origin,[8,8,12,8,11,9,8,9],SHADE,tilt)
	patch_at(origin,[-11,8,-15,1,-14,-9,-10,-14,0,-17,8,-14,15,-8,16,-2,11,-6,12,0,8,-5,4,2,4,-2,-1,8,-3,4,-6,13,-8,10,-12,12],INK,tilt)
	patch_at(origin,[-11,3,-13,-6,-9,-12,0,-15,8,-12,12,-8,5,-11,0,-5,-4,3,-4,-3,-9,6],HAIR,tilt)
	patch_at(origin,[-13,-4,-11,-10,-6,-13,2,-14,-4,-10,-6,-6,-6,-10],HAIR_LIT,tilt)
	patch_at(origin,[-12,-8,-10,-12,-5,-14,-2,-14,-8,-11],EDGE,tilt)
	patch_at(origin,[0,-10,4,-13,8,-11,4,-11,2,-8],HAIR_LIT,tilt)
	patch_at(origin,[-13,-6,-9,-13,-1,-16,6,-14,-3,-14,-9,-10],EDGE,tilt)
	patch_at(origin,[3,-11,9,-9,14,-3,8,-7,10,-4],HAIR_LIT,tilt)
	patch_at(origin,[1,-6,-3,1,-3,4,-6,6,-5,-1],HAIR,tilt)
	patch_at(origin,[4,0,6,-1,11,1,10,1],HAIR,tilt)
	patch_at(origin,[5,2,11,2,10,3,6,3],INK,tilt)
	patch_at(origin,[6,6,9,6,8,7,5,7],SKIN,tilt)
	patch_at(origin,[-4,2,-1,2,0,6,-3,7,-5,5],SKIN,tilt)
	patch_at(origin,[-4,3,-2,3,-1,5,-3,5],FACE,tilt)

func fighter():
	var hips = joint("pelvis")
	var neck = joint("neck")
	var skull = joint("head")+Vector2(1,-8)*unit
	var turn = (neck-hips).angle()+PI/2
	var belt = hips+Vector2(0,-1)*unit
	var flutter = sin(game.clock*4)*1.6-air*10-speed*7+ripple*2.4
	var far_side = ".R" if mirror<0 else ".L"
	var near_side = ".L" if mirror<0 else ".R"
	leg(far_side)
	if not front:
		arm(far_side)
	leg(near_side)
	var drift = speed*5.5+air*4+ripple*1.65
	var left_edge = -15-drift
	patch_at(belt,[-6,-3,left_edge-7,13-drift,left_edge-2,16-drift,-8,17,0,14],INK,turn)
	patch_at(belt,[-7,0,left_edge-4,13-drift,-10,14,-5,11],BLUE,turn)
	patch_at(belt,[-9,-4,7,-3,13,14,7,20,-8,20,-18,16+flutter],INK,turn)
	patch_at(belt,[-8,1,6,2,11,13,6,18,-7,18,-16,15+flutter],DEEP,turn)
	patch_at(belt,[-6,1,-3,2,-6,16,-14,14+flutter],BLUE,turn)
	patch_at(belt,[-14,14+flutter,-6,17,6,17,10,13,7,18,-6,19,-15,16+flutter],GOLD,turn)
	patch_at(belt,[-3,1,3,2,4,15,-3,16,0,10],NAVY,turn)
	patch_at(belt,[-7,3,-4,5,-10,12,-13,12],AZURE,turn)
	patch_at(belt,[4,3,9,11,6,15],BLUE,turn)
	line_between(belt+Vector2(-8,13+flutter*.28).rotated(turn)*unit,belt+Vector2(-4,14).rotated(turn)*unit,1,GOLD)
	patch_at(belt,[-8,2,-13,-21,-5,-31,7,-30,12,-17,8,2],INK,turn)
	patch_at(belt,[-7,0,-11,-21,-4,-29,6,-27,10,-17,6,0],BLUE,turn)
	patch_at(belt,[-9,-17,-2,-8,9,-14,7,-4,-7,0],DEEP,turn)
	patch_at(belt,[-8,-12,7,-18,5,-14,-7,-9],NAVY,turn)
	patch_at(belt,[-6,-7,7,-12,-4,-7],AZURE,turn)
	if rear:
		patch_at(belt,[-9,-25,0,-22,10,-25,8,-22,0,-18,-8,-21],NAVY,turn)
		patch_at(belt,[-4,-16,0,-20,4,-16,0,-13],GOLD,turn)
		patch_at(belt,[-2,-16,0,-18,2,-16,0,-15],DEEP,turn)
	else:
		patch_at(belt,[-6,-29,-3,-30,7,-19,9,-23,10,-19,5,-15],SILK,turn)
		patch_at(belt,[-7,-27,4,-16,0,-16],GOLD,turn)
		patch_at(belt,[-5,-11,8,-21,8,-18],AZURE,turn)
	patch_at(belt,[-10,-4,9,-5,9,1,-10,2],INK,turn)
	patch_at(belt,[-10,-3,9,-4,9,-2,-10,-1],RED,turn)
	patch_at(belt,[3,-2,6,-5,9,-2,6,2],GOLD,turn)
	patch_at(belt,[5,1,7,1,8,12,5,16],RED,turn)
	patch_at(neck,[-3,-4,-15,2,-26,0,-34,4,-22,5,-16,9,-4,5],RUST,-flutter*.026)
	patch_at(neck,[-2,-3,-13,2,-29,0,-21,4,-11,5],RED,-flutter*.026)
	patch_at(belt,[-7,-3,-5,-5,-3,-3,-5,0],GOLD,turn)
	patch_at(belt,[6,1,7,5,9,8,7,11,5,9],AQUA,turn)
	patch_at(neck,[-4,-1,-17,4,-29,1,-17,6],Color("f06737"),-flutter*.026)
	line_between(neck,skull,8,SKIN)
	head(skull)
	if front:
		arm(far_side)
	arm(near_side)

func _draw():
	unit = (6.0 if hero_pass else 3.0)/game.lens.size
	var moment = game.tick
	air = 0.0 if age<0 else exp(-5*age)
	lift = 0.0
	if game.move==3:
		lift = smoothstep(.8,1.8,moment)*(1-smoothstep(2.25,2.58,moment))
		air += lift*.7
	var sideways = game.actor.basis.z.dot(game.lens.basis.x)
	depth = game.actor.basis.z.dot(Vector3(game.lens.basis.z.x,0,game.lens.basis.z.z).normalized())
	if absf(sideways)>.055:
		mirror = signf(sideways)
	if hero_pass:
		speed = game.arena.motion if game.live and not game.arena.active else 0.0
		ripple = sin(game.arena.phase*2-.7)*speed
		front = depth>.76
		rear = depth<-.76
		draw_set_transform(Vector2.ZERO,0,Vector2(mirror,1))
		fighter()
		return
	if game.move==3:
		spell(moment)
	if game.effects and age>=0:
		burst()

func glint(point,size,paint):
	draw_rect(Rect2(point-Vector2(.5,size),Vector2(1,size*2)),paint)
	draw_rect(Rect2(point-Vector2(size*.67,.5),Vector2(size*1.34,1)),paint)

func burst():
	var magic = kind==3
	var duration = .76 if magic else .23
	if age>duration:
		return
	var point = project(game.sword.to_global(Vector3(1.46,.03,0) if magic else Vector3(.35,1.043,.05)))
	var ratio = age/duration
	var power = 1.0-ratio
	var radius = (153 if magic else 24)*unit
	if magic:
		for band in range(3):
			var width = radius*sqrt(ratio)*(1.28-band*.21)
			for index in range(48):
				if (index+band*4)%13 < 3:
					continue
				var angle = TAU*index/48
				var start = point+Vector2(cos(angle),sin(angle)*.163)*width
				var finish = point+Vector2(cos(angle+.14),sin(angle+.14)*.163)*width
				draw_line(start,finish,Color([LIGHT,AQUA,GOLD][band],power),maxf(1,3.0*power-band))
		for index in range(20):
			var spot = point+Vector2(cos(index*2.4)*radius*sqrt(ratio),-sin(index*1.2)*7*ratio)
			var size = (3+5*sin(index)*.36)*sin(PI*sqrt(ratio))
			draw_rect(Rect2(spot-Vector2(size,size*.7),Vector2(size*2,size*1.4)),Color("f3dc916a"))
	for index in range(28 if magic else 15):
		var angle = PI*(index/27.0+1) if magic else index*2.4
		var axis = Vector2.from_angle(angle)
		var start = point+axis*(.14+ratio*.94)*radius
		var end = start+axis*radius*power*(.14+.57*fposmod(index*.357,1))
		var pigment = [AQUA,LIGHT,WHITE,JADE][index%4] if magic else [WHITE,GOLD,Color("ff7627")][index%3]
		draw_line(start,end,Color(pigment,minf(1,power*2)),maxf(1,power*3.1))
		if index%3==1:
			glint(end,3*power,WHITE)
		if magic and index%2==1:
			var rock = end+Vector2.DOWN*ratio*ratio*36
			draw_rect(Rect2(rock,Vector2.ONE*3.5*power),HAIR)
	if ratio<.23:
		glint(point,(11 if magic else 7)*unit*(1-ratio*3),WHITE)
		orb(point,3*(1-ratio*3),WHITE)

func spell(moment):
	var blade = game.sword.blade
	if not blade.visible:
		return
	var base = project(blade.global_position)
	var tip = project(blade.to_global(Vector3(5.6,0,0)))
	var forward = tip-base
	var size = forward.length()
	if size<1.3:
		return
	var tilt = forward.angle()
	var saved = unit
	unit = size/144.0
	if game.effects:
		for index in range(42):
			var travel = fposmod(moment*1.5+index*.677,1.0)
			var offset = sin(index*5.11)*(.44+travel*.56)
			var spot = base+Vector2(size*travel*.94,size*.152*offset).rotated(tilt)
			if moment<2.48 and index%3==1:
				spot = project(game.actor.position)+Vector2(sin(index+travel*6)*unit*28,-travel*61)
			if index%7==0:
				glint(spot,unit*3,LIGHT)
			else:
				draw_rect(Rect2(spot,Vector2.ONE*maxf(1,unit*1.6)),[WHITE,AQUA,LIGHT][index%3])
		var charge = smoothstep(2.375,2.68,moment)*(1-smoothstep(2.7,2.94,moment))
		if charge>.015:
			for band in range(22):
				var stride = band/22.0
				var angle = tilt-stride*charge*1.12*mirror
				var shade = Color("1ee9d9",.59*(1.0-stride))
				var end = 143-band*.44
				patch_at(base,[8,0,end,-end*.07,end,.6],shade,angle)
				if band%3==0:
					draw_arc(base,size*(.98-band*.009),minf(angle,tilt),maxf(angle,tilt),35,Color(LIGHT,.84-stride*.64),1.3)
		for band in range(4):
			var spread = 13.0+band*3
			patch_at(base,[-6,0,9,-spread,119,-spread*.54,151,0,116,spread*.56,9,spread],Color("16f6e231"),tilt)
	patch_at(base,[-39,-3,0,-3,0,3,-39,3],INK,tilt)
	for index in range(6):
		var start = -36+index*5
		patch_at(base,[start,-2,start+2,-2,start+4,2,start+2,2],GOLD,tilt)
	patch_at(base,[-46,0,-40,-6,-34,0,-40,6],INK,tilt)
	patch_at(base,[-44,0,-40,-4,-36,0,-40,4],GOLD,tilt)
	patch_at(base,[-42,0,-40,-2,-38,0,-40,2],AQUA,tilt)
	patch_at(base,[0,-8,10,-10,115,-6,146,0,115,6,10,10,0,8],INK,tilt)
	patch_at(base,[0,-7,11,-9,115,-5,144,0,114,5,10,9,0,7],LIGHT,tilt)
	patch_at(base,[0,0,144,0,114,5,10,9,0,7],AQUA,tilt)
	patch_at(base,[0,0,12,-7,111,-3,133,0,110,4,12,7],JADE,tilt)
	patch_at(base,[0,0,13,-5,109,-2,126,0,109,2,13,5],NAVY,tilt)
	patch_at(base,[6,0,17,-4,40,0,17,4],GOLD,tilt)
	patch_at(base,[8,0,17,-2,29,0,17,2],DEEP,tilt)
	for index in range(5):
		var center = 44+index*12
		patch_at(base,[center-5,0,center,-2.1,center+5,0,center,2.1],GOLD,tilt)
		patch_at(base,[center-3,0,center,-1,center+3,0,center,1],LIGHT,tilt)
	for side in [-1,1]:
		patch_at(base,[-6,0,-10,12*side,9,24*side,5,16*side,23,12*side,13,9*side,6,1*side],INK,tilt)
		patch_at(base,[-5,0,-8,11*side,6,20*side,3,14*side,18,12*side,12,10*side,4,1*side],GOLD,tilt)
		patch_at(base,[-3,0,-5,10*side,2,15*side,0,11*side,10,10*side,3,4*side],NAVY,tilt)
		patch_at(base,[-7,11*side,4,18*side,2,15*side],WHITE,tilt)
	for layer in range(5):
		var width = 11-layer*2
		patch_at(base,[-width,0,0,-width,width,0,0,width],[INK,GOLD,NAVY,AQUA,LIGHT][layer],tilt)
	if game.effects:
		glint(tip,unit*(4+sin(moment*15)),LIGHT)
		glint(base+forward*fposmod(moment*.98,1.0)+forward.orthogonal()*.037,unit*6,WHITE)
	unit = saved
