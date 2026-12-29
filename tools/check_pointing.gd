extends SceneTree
## Compare actual Sprite3D projections to the screen-space input picker.
## RIVER_SHOTS enables annotated live screenshots with a rendering driver.
const People := preload("res://xianxia/people.gd")
var g
var stage
var cast
var checks:=0
var errors:=0
var height_samples:=0
var picks:=0
var max_delta:=0.
var output:=OS.get_environment("RIVER_SHOTS")

func _initialize():
	run.call_deferred()

func check(ok:bool,what:String):
	checks+=1
	if not ok:
		errors+=1
		if errors<26:printerr("POINT FAIL ",what)

func draw_stage():
	g.view.frame_scene()
	cast.begin()
	g.view.people()
	cast.finish()

func screen(body:Sprite3D,x:float,y:float)->Vector2:
	var local:=Vector3((x-40.)*(-1. if body.flip_h else 1.),106.-y,0.)*body.pixel_size
	return stage.camera.unproject_position(body.transform*local)

func height(body:Sprite3D,id:int):
	var feet:=screen(body,40,106)
	var head:=screen(body,40,106.-People.height(id))
	var expected:float=1280.*People.height(id)*cast.FOLK_SCALE/stage.width
	var delta:=absf(feet.y-head.y-expected)
	max_delta=maxf(max_delta,delta)
	height_samples+=1
	check(delta<.1,"height "+str([id,feet.y-head.y,expected]))

func dimensions():
	g.relocate(1,Vector2(421,368))
	draw_stage()
	var sheet:=People.STANDING.get_image()
	for i in 200:
		var used:=sheet.get_region(Rect2i(People.region(i,People.CELL))).get_used_rect()
		check(used.size.y==People.height(i+1) and used.end.y==106,"source "+str(i))
	for zoom in [.72,1.,1.24]:
		g.lens_zoom=zoom
		draw_stage()
		for dy in [-88.,0.,88.]:
			var pos:Vector2=g.pos+Vector2(0,dy)
			for i in 200:
				var body=cast.sprite("ruler",3,pos,1.,cast.FOLK_SCALE,i,false,null,i+1)
				height(body,i+1)
			height(cast.hero(pos,0,false,1.),132)
	g.lens_zoom=1.
	cast.begin()
	cast.finish()

func sample(tag,key:String):
	var body:Sprite3D=cast.figures[tag][0]
	var id:int=body.get_meta("costume")
	var frame:=body.frame_coords*Vector2i(80,112)
	var img:Image=g.pointing.masks.get(body.texture)
	if not img:img=body.texture.get_image()
	var used:=img.get_region(Rect2i(frame,Vector2i(80,112))).get_used_rect()
	for y in [used.position.y+2,used.position.y+13,used.get_center().y,used.end.y-3]:
		var x:=-1
		for i in 80:
			var u:=40+(i+1)/2*(1 if i%2==0 else -1)
			if u>=80 or u<0:continue
			if img.get_pixel(frame.x+u,frame.y+y).a>.5:
				x=u
				break
		if x<0:continue
		var pt:=screen(body,x+.5,y+.5)
		if not Rect2(0,0,1280,720).has_point(pt):continue
		var result:Array=g.pointing.pick(g,pt,false)
		picks+=1
		check(not result.is_empty() and result[2]==key,"pick "+str([id,tag,key,pt,result]))

func motion(pt:Vector2):
	var ev:=InputEventMouseMotion.new()
	ev.position=pt
	g._input(ev)

func click(pt:Vector2,button:=MOUSE_BUTTON_LEFT):
	var ev:=InputEventMouseButton.new()
	ev.button_index=button
	ev.pressed=true
	ev.position=pt
	g._input(ev)

func framed(tag):
	var body:Sprite3D=cast.figures[tag][0]
	var head:=screen(body,40,106.-float(body.get_meta('sole_height')))
	var feet:=screen(body,40,106)
	var view:=Rect2(24,12,1232,508)
	check(body.visible and view.has_point(head) and view.has_point(feet),"off-camera "+str([tag,head,feet]))

func arrive():
	for i in 300:
		if g.road.is_empty():break
		g.tick(.05)
	check(g.road.is_empty(),"arrival")

func shot(id:String):
	if output.is_empty() or DisplayServer.get_name()=="headless":return
	g.fade=0.
	g.banner=0.
	for i in 4:
		g.queue_redraw()
		await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(output.path_join(id+".png"))==OK,id)

func run():
	g=preload("res://diorama/game.tscn").instantiate()
	g.set_meta("testing",true)
	g.set_meta("prefix","user://point_%d_"%OS.get_process_id())
	root.add_child(g)
	g.set_process(false)
	g.set_process_input(false)
	g.slot=-1
	stage=g.view.stage
	cast=g.view.actors
	dimensions()
	g.step=1
	g.relocate(0,g.C.BED)
	draw_stage()
	sample(3,"npc娘")
	var mother:=screen(cast.figures[3][0],42,21)
	motion(mother)
	await shot("home-hover")
	click(mother)
	check(g.pending=="npc娘" and g.road.size()==1,"mother click")
	arrive()
	check(g.mode=="talk" and g.pos.x<279.,"speak where approached")
	click(mother,MOUSE_BUTTON_RIGHT)
	check(g.mode=="talk" and g.clean,"right click skipped conversation")
	g.keyboard(KEY_E)
	g.keyboard(KEY_E)
	check(g.mode=="walk","finish dialogue")
	draw_stage()
	var bowl:Vector2=g.view.hotspot(g.goal())
	motion(bowl)
	await shot("bowl")
	click(bowl)
	arrive()
	check(g.mode=="talk" and g.after=="out","clicked porridge")
	g.finish_talk()
	g.step=3
	g.relocate(1,g.C.ENTRIES[1])
	draw_stage()
	click(g.view.at(g.C.BASKET,14))
	arrive()
	check(g.mode=="talk" and g.after=="pack","basket click")
	g.finish_talk()
	g.display=0.
	g.step=5
	for zoom in [.72,1.,1.24]:
		g.lens_zoom=zoom
		g.relocate(2,g.C.ENTRIES[2])
		draw_stage()
		sample(14,"npc唐掌柜")
		if zoom==1.:
			var at:=screen(cast.figures[14][0],42,11)
			motion(at)
			await shot("shopkeeper")
			click(at)
			check(g.pending=="npc唐掌柜","head click hit shop")
			await shot("approach")
			arrive()
			check(g.mode=="talk" and g.lines[0][0]=="唐掌柜","wrong target at arrival")
			g.line_time=.9
			draw_stage()
			framed("hero")
			framed(14)
			await shot("talk-shopkeeper")
			g.finish_talk()
		g.relocate(2,Vector2(568,411))
		draw_stage()
		sample(7,"npc林小竹")
		sample(8,"npc卫执事")
		sample(15,"npc小满")
		await shot("plaza-%d"%roundi(100.*zoom))
		if zoom==1.:
			var child:=screen(cast.figures[15][0],42,37)
			motion(child)
			await shot("child-head")
			click(child)
			check(g.pending=="npc小满","child head")
			arrive()
			check(g.mode=="talk" and g.lines[0][0]=="小满","child dialogue")
			g.line_time=1.
			draw_stage()
			framed("hero")
			framed(15)
			await shot("child-dialogue")
			g.finish_talk()
		g.relocate(2,g.streets.rows[8][2])
		draw_stage()
		sample(33,"local8")
		if zoom==1.:await shot("forge")
		var sidestep:=screen(cast.figures[33][0],43,27)
		click(sidestep)
		arrive()
		check(g.mode=="talk" and g.streets.current==8,"sidestepping resident")
		draw_stage()
		framed("hero")
		framed(33)
		g.finish_talk()
	g.lens_zoom=1.
	g.relocate(2,Vector2(1582,271))
	draw_stage()
	var hidden:=screen(cast.figures[25][0],42,22)
	var picked:Array=g.pointing.pick(g,hidden)
	check(picked.is_empty() or picked[2]!="local0","picked hidden resident through roof")
	g.relocate(2,Vector2(1582,209))
	draw_stage()
	sample(25,"local0")
	g.relocate(3,Vector2(900,887))
	draw_stage()
	click(g.view.at(g.C.FLOWERS[0],16))
	arrive()
	check(g.mode=="talk" and g.after=="picked","picked orchid")
	g.free()
	print("POINT heights=",height_samples," max_error_px=",max_delta," actor_hits=",picks," checks=",checks," failures=",errors)
	quit(int(errors>0))
