extends SceneTree
## Capture the original equal-height approach and actual in-game frames at
## the same pixel scale. Run from the source project, not from the package.
const Rig=preload("res://tools/proportions.gd")
const People=preload("res://xianxia/people.gd")
const IDS=[132,63,59,58,108,188,28,117]
const NAMES=["阿禾","娘","石头","林小竹","小满","七岁的阿禾","爹","卫执事"]
var output=OS.get_environment("RIVER_SHOTS")
var atlas:Image
var source:Texture2D
var canvas:Node2D
var failed:=0
var samples:=0

func check(ok:bool,data):
	samples+=1
	if not ok:
		failed+=1
		if failed<12:printerr("PROPORTIONS ",data)

func _initialize():
	run.call_deferred()

func draw_text(p:Vector2,s:String,size:int,color:Color):
	canvas.draw_string(ThemeDB.fallback_font,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func paint():
	var ink:=Color("e6eade")
	var guide:=Color("467069")
	canvas.draw_rect(Rect2(0,0,1280,720),Color("11272c"))
	for row in 2:
		var base:=304+row*350
		var before:=row==0
		draw_text(Vector2(36,base-248),"调整前    ·    只按总高对齐" if before else "调整后    ·    按年龄与头身比例校正",25,Color("ffdc9f"))
		for h in [0,78,91,96]:
			canvas.draw_line(Vector2(28,base-2*h),Vector2(1250,base-2*h),guide if h==0 else Color("254348"))
		for j in 8:
			var id:int=IDS[j]
			var region:=People.region(id-1,People.CELL)
			var zoom:=2.
			var tex:Texture2D=People.STANDING
			if before:
				tex=source
				zoom*=96./atlas.get_region(Rect2i(region)).get_used_rect().size.y
			elif id==132:
				tex=People.HEROES[0]
				region=People.region(0,People.CELL)
			var cx:=94+j*156
			canvas.draw_texture_rect_region(tex,Rect2(Vector2(cx,base)-People.FOOT*zoom,People.CELL*zoom),region)
			var label:String=NAMES[j]
			var s:=label+"  "+str(int(People.height(id)) if not before else 96)
			var w:=ThemeDB.fallback_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
			draw_text(Vector2(cx-w*.5,base+31),s,18,ink)

func run():
	atlas=Image.load_from_file(ProjectSettings.globalize_path(Rig.SOURCE))
	var front:=Image.load_from_file(ProjectSettings.globalize_path("res://xianxia/standing.png"))
	var rear:=People.REAR.get_image()
	var counts:Dictionary={}
	for id in range(1,201):
		var cell:=Rect2i(People.region(id-1,People.CELL))
		var old:=atlas.get_region(cell)
		var rig:=Rig.new(old,id)
		var h:=int(People.height(id))
		counts[h]=counts.get(h,0)+1
		var pose:=front.get_region(cell)
		check(pose.get_used_rect().size.y==h and h==rig.stature,id)
		check(pose.get_used_rect()==rear.get_region(cell).get_used_rect(),id)
		check(pose.get_used_rect().end.y==106,id)
		check(pose.get_data()==rig.pose(old).get_data(),id)
		if id in IDS:
			print(id," height=",h," head=",rig.jaw-106+h," shoulder_y=",rig.jaw," sash_y=",rig.belt)
	for outfit in People.HEROES:
		var sheet:Image=outfit.get_image()
		for i in 160:
			var area:Rect2i=sheet.get_region(Rect2i(People.region(i,People.CELL))).get_used_rect()
			check(area.end.y==106 and area.size.y in range(91,95) and area.position.x>0 and area.end.x<80,[i,area])
	check(counts=={96:168,91:17,78:15},counts)
	if output and DisplayServer.get_name()!="headless":
		source=ImageTexture.create_from_image(atlas)
		canvas=Node2D.new()
		canvas.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		canvas.draw.connect(paint)
		root.add_child(canvas)
		for i in 3:
			canvas.queue_redraw()
			await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_png(output.path_join("proportions.png"))==OK,"capture")
		canvas.free()
	print("PROPORTIONS totals=",counts," checks=",samples," failures=",failed)
	quit(int(failed>0))
