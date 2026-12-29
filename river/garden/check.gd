extends SceneTree

class Sound extends RefCounted:
	func fx(_id):pass

class Demo extends Node2D:
	var voyage={"state":{"garden":{},"cash":0,"night":false,"potions":0}}
	var saves=0
	var save_error=false
	var mode="garden"
	var panel=preload("res://pixel/panels.gd").new()
	var plot=preload("res://river/garden/plot.gd").new()
	var mix=Sound.new()
	func _ready():
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		panel.setup(self)
		plot.setup(self)
		plot.open()
	func _draw():
		plot.draw()
	func save():
		saves+=1
	func set_mode(next):
		mode=next

var errors=0
var count=0
var demo

func _initialize():
	call_deferred("test")

func check(ok,detail):
	count+=1
	if not ok:
		errors+=1
		printerr("GARDEN CHECK ",detail)

func capture(name):
	var path=OS.get_environment("QINGXI_GARDEN_SHOTS")
	if DisplayServer.get_name()=="headless" or path.is_empty():return
	demo.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(path.path_join("garden_"+name+".png"))==OK,"capture")

func test():
	demo=Demo.new()
	root.add_child(demo)
	var a=demo.plot
	var s=demo.voyage.state
	check(a.ready(0) and a.ready(1) and not a.unlocked(8),"first visit")
	await capture("terrace")
	a.keyboard(KEY_E)
	a.mouse(a.cell(1).get_center(),true)
	check(s.cash==2 and s.garden.crop==[1,1,0,0] and demo.saves==2,"harvest")
	a.mouse(a.button(3).get_center(),true)
	check(s.potions==1 and s.garden.crop==[0,0,0,0] and demo.saves==3,"brew")
	a.keyboard(KEY_Q)
	a.keyboard(KEY_R)
	check(a.ready(3) and a.ready(4) and a.ready(6),"watering")
	a.mouse(a.cell(4).get_center(),true)
	a.mouse(a.cell(6).get_center(),true)
	check(a.unlocked(8),"expand")
	var coins=s.cash
	a.keyboard(KEY_V)
	check(s.cash==coins+6 and s.garden.orders==1,"deliver")
	a.mouse(a.row_rect(3).get_center(),true)
	var before=s.garden.seeds[3]
	a.keyboard(KEY_C)
	var saves=demo.saves
	a.keyboard(KEY_C)
	check(before+2==s.garden.seeds[3] and demo.saves==saves,"one forest trip")
	a.mouse(a.cell(8).get_center(),true)
	a.keyboard(KEY_RIGHT)
	a.keyboard(KEY_1)
	a.keyboard(KEY_SPACE)
	a.keyboard(KEY_R)
	check(a.ready(9) and s.garden.beds[9].pair and s.garden.beds[8].age==1,"neighbours")
	demo.voyage.state=JSON.parse_string(JSON.stringify(s))
	s=demo.voyage.state
	a.open()
	check(a.ready(9) and s.garden.beds[9].pair and s.garden.day is int,"json")
	a.keyboard(KEY_R)
	check(a.rain() and s.garden.beds[8].age==1,"dry")
	await capture("rain")
	a.keyboard(KEY_R)
	check(s.garden.beds[8].age==2,"rain")
	s.garden.crop=[1,1,1,1]
	s.potions=9
	saves=demo.saves
	a.keyboard(KEY_Z)
	check(s.potions==9 and s.garden.crop==[1,1,1,1] and saves==demo.saves,"full")
	for iteration in 10:
		for i in 12:
			a.keyboard(KEY_1+i%4)
			if a.ready(i):a.mouse(a.cell(i).get_center(),true)
			if s.garden.beds[i].id<0:a.mouse(a.cell(i).get_center(),true)
		a.keyboard(KEY_Q)
		a.keyboard(KEY_R)
		a.tick(.3)
		a.keyboard(KEY_V)
		check(s.garden.seeds.min()>=0 and s.garden.crop.min()>=0 and s.cash>=coins,"self sustaining")
	await capture("full")
	a.mouse(a.CLOSE.get_center(),true)
	check(demo.mode=="walk","exit")
	demo.queue_free()
	await process_frame
	print("GARDEN checks=",count," failures=",errors)
	quit(1 if errors else 0)
