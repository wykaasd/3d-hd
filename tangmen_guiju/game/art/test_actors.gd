extends SceneTree
## Godot --headless --path <工程副本目录> --script res://art/test_actors.gd
## 追加 -- --sheet 可在副本根目录查看普通及特殊角色的站位图。
const Actors = preload("res://art/actors.gd")
const ROLES := ["三师弟","唐明伟","谭祥贵","顾嘉诚","铁骨毒傀","残魂","青衣驿卒","记名吏","唐铮","木甲守门人","掌柜","守卫","车夫","药行掌柜","修伞摊主","铁匠","武生","娘"]
const FACING := [Vector2(0,1),Vector2(1,1),Vector2(1,0),Vector2(1,-1),Vector2(0,-1),Vector2(-1,-1),Vector2(-1,0),Vector2(-1,1)]
var failed := 0
var frames := 0
var special := 0
var idle := 0
var legacy := 0
var foot := {}
var faces := {}
var face_count := 0
var checks := Image.create_empty(8*66,ROLES.size()*66,false,Image.FORMAT_RGBA8)

func verify(ok:bool, why:String) -> void:
	if not ok:
		if failed<12: printerr(why)
		failed+=1

func _init() -> void:
	var start := Time.get_ticks_usec()
	var present := {}
	for role in ROLES.size():
		var alias:String = ROLES[role]
		verify(Actors._role(alias)==role,alias+" 不匹配")
		if not Actors.SHEETS.has(role):
			var facings := {}
			for dir in 8:
				var poses := {}
				for step in 8:
					var tex:Texture2D = Actors.iso(alias,FACING[dir],true,false,step)
					var img := tex.get_image()
					var box := img.get_used_rect()
					verify(box.size.y>=46 and box.end.y<=59 and tex.get_size()==Vector2(64,64),alias+" 异常 "+str(box))
					poses[hash(img.get_data())]=true
					if step==0: facings[hash(img.get_data())]=true
					special+=1
				verify(poses.size()==8,alias+" 方向 "+str(dir)+" 步态数 "+str(poses.size()))
			verify(facings.size()==8,alias+" 朝向不足")
		else:
			var code:String = Actors.SHEETS[role]
			verify(not present.has(code),"角色重复 "+code)
			present[code] = true
			if role==Actors.HERO:
				test_page(alias,"ahe_village_walk",false)
				test_page(alias,"ahe_village_run",true)
			else:
				var meta:Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://art/cast8/"+code+"_walk_iso8.meta.json"))
				verify(meta.id==code and meta.rows==Actors.ROWS and meta.idleColumn==2 and meta.footAnchor==[32.,58.] and meta.cols==8 and meta.cellSize==[64.,64.] and meta.qc.pass and meta.qc.totalClipFrames==0 and meta.qc.totalEmptyFrames==0,"QC 无效 "+code)
				test_page(alias,code+"_walk_iso8",false)
		for dir in 8:
			var img := Actors.iso(alias,FACING[dir],false,false,0).get_image()
			var base := Vector2i(dir*66,role*66)
			checks.fill_rect(Rect2i(base,Vector2i(66,66)),Color("96a999") if (dir+role)%2 else Color("6a8087"))
			checks.blend_rect(img,Rect2i(0,0,64,64),base+Vector2i(1,1))
		for d in 4:
			var head:Vector2 = FACING[[0,6,2,4][d]]
			for t in 4:
				var tex := Actors.frame(alias,d,t)
				verify(tex==Actors.frame(alias,d,t+4) and tex==Actors.iso(alias,head,t!=0,false,2*t+2),alias+" 旧接口")
				verify(Actors.animate(alias,d,true,t)==Actors.iso(alias,head,true,false,t),alias+" 动作接口")
				legacy+=1
	verify(Actors.frame("谭祥贵（铁骨毒傀）",0,0)==Actors.frame("铁骨毒傀",0,0),"傀儡别名错误")
	verify(Actors.iso("三师弟",Vector2.ZERO,false,false,5)==Actors.frame("玩家",0,0),"静止零向量")
	verify(Actors.SHEETS[1]=="XX011" and Actors.SHEETS[2]=="XX007" and Actors.SHEETS[3]=="XX041","名册错误")
	print("演员 ",ROLES.size()," 原图帧 ",frames," 站姿 ",idle," 特殊敌人 ",special," 四向兼容 ",legacy," 脚底行 ",foot," 脸部 ",face_count," 问题 ",failed," 耗时 ",(Time.get_ticks_usec()-start)/1000," ms")
	print("ACTORS faces=",face_count," FAIL=",failed)
	if "--sheet" in OS.get_cmdline_user_args():
		checks.resize(checks.get_width()*2,checks.get_height()*2,Image.INTERPOLATE_NEAREST)
		checks.save_png("res://sheet8.png")
	Actors.clear_cache()
	quit(0 if failed==0 else 1)

func test_page(alias:String, code:String, run:bool) -> void:
	var path := "res://art/cast8/"+code+".png"
	var tex := load(path) as Texture2D
	if tex==null:
		verify(false,"缺图 "+code)
		return
	var raw := tex.get_image()
	if raw.is_compressed(): raw.decompress()
	raw.convert(Image.FORMAT_RGBA8)
	for dir in 8:
		var names := {}
		var head:Vector2 = FACING[dir]
		for col in 8:
			var ref := raw.get_region(Rect2i(col*64,dir*64,64,64))
			var actual := Actors.iso(alias,head,true,run,col)
			var box := ref.get_used_rect()
			var last_y := box.end.y-1
			foot[last_y] = foot.get(last_y,0)+1
			var ctx := "%s %s %d "%[code,Actors.ROWS[dir],col]
			verify(last_y==58 or (run and last_y==56),ctx+" 脚底异常 "+str(last_y))
			verify(actual!=null and actual.get_size()==Vector2(64,64),ctx+"空帧")
			verify(box.size.y>=42 and box.position.y>0 and box.end.y<64,ctx+"边界 "+str(box))
			var shown := actual.get_image()
			if code.begins_with("ahe_village_") and dir in [0,1,2,6,7]:
				test_face(ref,shown,dir,run,ctx)
			else:
				verify(shown.get_data()==ref.get_data(),ctx+"像素不一致")
			verify(actual==Actors.iso(alias,head.normalized(),true,run,col+8),ctx+"重复缓存")
			if col==2 and not run:
				verify(Actors.iso(alias,head,false,false,7)==actual,ctx+"静止列错误")
				idle+=1
			names[hash(shown.get_data())]=true
			frames+=1
		verify(names.size()>=4,code+" 行走帧不足")

func test_face(ref:Image, shown:Image, dir:int, run:bool, ctx:String) -> void:
	# 对齐发髻后比较眉眼和下巴，走、跑、左右镜像均应相同。
	var turn := mini(dir,8-dir)
	var top := ref.get_used_rect().position.y
	var shift := int(run and turn!=0)
	var box := Rect2i(24+2*turn+shift,top+8,[17,14,13][turn],[15,12,12][turn])
	if dir>4:
		ref.flip_x()
		shown.flip_x()
	var core:Rect2i = [Rect2i(28,14,9,8),Rect2i(31,12,8,8),Rect2i(33,12,6,8)][turn]
	core.position+=Vector2i(shift,top)
	var sample := shown.get_region(core).get_data()
	if not faces.has(turn): faces[turn]=sample
	verify(sample==faces[turn] and sample!=ref.get_region(core).get_data(),ctx+"眼睛或下颌漂移")
	if dir==0:
		var last := 64
		for y in [18,19,20]:
			var width := shown.get_region(Rect2i(23,top+y,19,1)).get_used_rect().size.x
			verify(width<last,ctx+"下颌未收窄")
			last=width
		verify(shown.get_pixel(32,top+21).g8>155,ctx+"下巴被衣领截断")
	# 将脸部换回原格后，发髻、衣服、手脚等区域必须逐像素一致。
	var check := shown.duplicate() as Image
	check.blit_rect(ref,box,box.position)
	verify(check.get_data()==ref.get_data(),ctx+"脸部范围外有改动")
	face_count+=1
