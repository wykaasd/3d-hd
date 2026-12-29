extends RefCounted
## All input coordinates in this file are in the 1280x720 viewport.
## Sample the actor actually rendered last, including sidesteps, garment
## silhouettes, camera pitch, zoom, depth correction and horizontal flips.
const S=preload("res://diorama/stage.gd")
var masks:Dictionary={}
var cursor:=Vector2(-100,-100)
var hot:Array=[]
var selected_at:=-100.
var clicked:=Vector2.ZERO
var pointer_on:=false

func hidden_in_shop(stage,point:Vector2)->bool:
	if stage.key!=2:return false
	for i in S.STUDIOS.size():
		if absf(point.x-S.STUDIOS[i])<82. and point.y>=88. and point.y<220.:
			return stage.studio_roofs[i]!=null and stage.studio_roofs[i].visible
	return false

func over_body(camera:Camera3D,body:Sprite3D,p:Vector2)->float:
	if camera.is_position_behind(body.position):return INF
	var normal:=body.basis.z.normalized()
	var ray:=camera.project_ray_normal(p)
	var d:=normal.dot(ray)
	if absf(d)<.01:return INF
	var eye:=camera.project_ray_origin(p)
	var depth:=normal.dot(body.position-eye)/d
	if depth<=0.:return INF
	var local:=body.transform.affine_inverse()*(eye+ray*depth)
	var cell:=Vector2i(80,112)
	var x:=floori(((-1. if body.flip_h else 1.)*local.x)/body.pixel_size+40.)
	var y:=floori(106.-local.y/body.pixel_size)
	if x<0 or x>=80 or y<0 or y>=112:return INF
	var tex:=body.texture
	if not masks.has(tex):masks[tex]=tex.get_image()
	var img:Image=masks[tex]
	var region:=Vector2i(body.frame_coords)*cell
	if img.get_pixelv(region+Vector2i(x,y)).a>.3:return depth
	# Allow the outline, foot gap and small gaps in hair. An actual opaque
	# pixel of an adjacent character always takes precedence over padding.
	for j in range(maxi(0,y-4),mini(112,y+5),2):
		for i in range(maxi(0,x-4),mini(80,x+5),2):
			if img.get_pixel(region.x+i,region.y+j).a>.3:return 1000.+depth
	return INF

func owner(g,items:Array,body:Sprite3D,tag)->Array:
	var name:String=body.get_meta("speaker","")
	var actor:int=body.get_meta("actor",-1)
	if tag is String and tag=="ferrier":
		for o in items:
			if o[2]=="skiff"+str(int(g.sights.crossing>.5)):return o
		return []
	if tag is String and tag=="visitor":
		for o in items:
			if o[2].begins_with("job") and g.stage_actor and o[0]==g.stage_actor[2]:return o
		return []
	var key:="local"+str(actor-25) if actor>=25 else "npc"+name
	for o in items:
		if o[2]!=key:continue
		var task=g.goal()
		if task and task[0]==o[0] and g.person_target(task):return task
		return o
	return []

func figure_at(g,p:Vector2,items:Array)->Array:
	var stage=g.view.stage
	var actors=g.view.actors
	var best:=INF
	var result:Array=[]
	for tag in actors.used:
		var body:Sprite3D=actors.figures[tag][0]
		if not body.visible or not body.has_meta("actor"):continue
		var spot:=Vector2(body.position.x,body.position.z)/S.S
		if hidden_in_shop(stage,spot):continue
		var score:=over_body(stage.camera,body,p)
		if score>=best:continue
		# A whole building in front of a person must not expose a floating
		# name label. Allow a low balustrade to cover just the feet.
		if g.view.has_method("sight_blocked") and stage.key in [1,2]:
			var rise:Vector3=body.basis.y*body.pixel_size*float(body.get_meta("sole_height"))
			var eye:Vector3=stage.camera.position
			if g.view.sight_blocked(body.position+rise*.88,eye) and g.view.sight_blocked(body.position+rise*.57,eye):continue
		var item:=owner(g,items,body,tag)
		if item:
			best=score
			result=item
	return result

func pick(g,p:Vector2,with_marker:=true)->Array:
	if g.mode!="walk" or not Rect2(0,0,1280,720).has_point(p):return []
	var view=g.view
	if view.stage.key!=g.land:view.frame_scene()
	if with_marker and not g.clean:
		var mark=view.marker()
		if mark and p.distance_to(mark[0]*2.)<26.:return g.goal()
	var items:Array=g.objects()
	var chosen:=figure_at(g,p,items)
	if chosen:return chosen
	var unit:=clampf(1280./view.stage.width,1.25,5.)
	var best:=1.
	for o in items:
		var key:String=o[2]
		var point:Vector2=o[0]
		# A person is only clickable on their visible frame. In particular,
		# do not match their old route position after they sidestep.
		if g.person_target(o):continue
		if point.distance_squared_to(g.pos)>780.*780.:continue
		var hot_spot:Vector2=view.hotspot(o)
		var radius:=Vector2(14.,15.)*unit
		if key.begins_with("door"):
			if point.distance_squared_to(g.pos)>195.*195.:continue
			if point.distance_to(g.pos)<87. and Rect2(hot_spot-Vector2(73,42),Vector2(146,31)).has_point(p):return o
			hot_spot.y-=unit*5.
			radius=Vector2(16,20)*unit
		elif key.begins_with("gate"):
			radius=Vector2(23,20)*unit
		elif key.begins_with("loot"):
			hot_spot=view.at(point,11.)
			radius=Vector2(14,15)*unit
		elif key.begins_with("jobside"):
			hot_spot=view.at(point,37.)
		elif key.begins_with("skiff") or key.begins_with("vista"):
			hot_spot=view.at(point,18.)
			radius=Vector2(23,23)
		elif key=="stove":
			hot_spot=view.at(Vector2(518,228),27.)
			radius=Vector2(33,37)*unit
		elif key=="book":
			radius=Vector2(24,22)*unit
		elif key=="main":
			radius=Vector2(21,21)*unit
			if g.step==3:hot_spot=view.at(point,14.)
			if g.step==5:hot_spot=view.at(point,16.)
			if g.step==11:hot_spot=view.at(point,9.)
			if g.step==4:radius=Vector2(68,25)*unit
		var score:=((p-hot_spot)/radius.max(Vector2(19,19))).length_squared()
		if score<best:
			chosen=o
			best=score
	return chosen

func route_box(g)->Rect2:
	if not g.pursuit:return Rect2()
	var w:=clampf(172.+g.pursuit[1].length()*20.,264.,470.)
	return Rect2(640.-w*.5,613,w,47)

func over_hud(g,p:Vector2)->bool:
	if g.clean:return false
	var ui=g.panel
	if ui.TRACK.has_point(p) or ui.MOVE_HINT.has_point(p) or route_box(g).has_point(p):return true
	if g.listening>=0 and Rect2(452,28,371,64).has_point(p):return true
	if g.land==2 and g.houses.OPEN.has_point(p):return true
	if g.lookout.available() and Rect2(220,179,153,39).has_point(p):return true
	if g.tracking>=0 and ui.UNTRACK.has_point(p):return true
	if g.village.FIELD.has_point(p) and g.village.can_plant():return true
	if g.village.SOCIAL.has_point(p) and g.village.nearby():return true
	if ui.PROMPT.has_point(p) and not g.road and ui.prompt_rect(g.nearby()).has_point(p):return true
	for i in 4:
		if ui.corner(i).has_point(p):return true
	for i in 3:
		if ui.field_button(i).has_point(p):return true
	return false

func clear():
	hot=[]
	cursor=Vector2(-100,-100)
	selected_at=-100.
	if pointer_on:
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		pointer_on=false

func feedback(g):
	var ui=g.panel
	var on_hud:=over_hud(g,cursor)
	hot=[] if on_hud else pick(g,cursor)
	var show_pointer:=not hot.is_empty() or on_hud
	if pointer_on!=show_pointer:
		pointer_on=show_pointer
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if pointer_on else Input.CURSOR_ARROW)
	if g.clean:return
	var age:float=g.clock-selected_at
	if age>=0. and age<.32:
		var u:=age/.32
		g.draw_arc(clicked,8.+20.*u,0,TAU,28,Color(ui.GOLD,1.-u),2.,true)
	if g.pursuit:
		var label:String=g.pursuit[1]
		var r:=route_box(g)
		var w:=r.size.x
		ui.pad(r,ui.SEA if r.has_point(cursor) else ui.dark,5)
		ui.label(label,r.position.x+10,644,20,ui.GOLD,w-135,true)
		ui.label("停步 · 右键",r.end.x-112,644,16,ui.MUTED,98,true,ui.ui)
	elif hot and not g.road:
		var label:String=hot[1]
		var w:=clampf(46.+label.length()*19.,104.,350.)
		var x:=clampf(cursor.x+18.,14.,1266.-w)
		var y:=cursor.y-58. if cursor.y>121. else cursor.y+26.
		if x<397. and y<223.:x=402.
		if x+w>913. and y<171.:y=176.
		if absf(x-cursor.x)<7.:x=maxf(14.,cursor.x-w-20.)
		ui.pad(Rect2(x,y,w,38),Color("0c1c29f5"),4)
		ui.diamond(Vector2(x+16,y+19),4.,ui.GOLD)
		ui.label(label,x+27,y+26,18,ui.WHITE,w-34,true,ui.ui)
