extends SceneTree
## Verify the approved sheets and every named role, including the four residents
## defined outside people/roster.json. The full pixel audit reads the sources
## on disk. At runtime, Godot uses imported textures and the same metadata.
const Figure=preload("res://people/figure.gd")
const Ink=preload("res://yunxiu/cast/iso8.gd")
const Residents=preload("res://tangmen/cast.gd")
var checks:=0
var failures:=0
var unique:Dictionary={}
var direct:=0
var frames:=0
var report:Dictionary={}
func _initialize()->void:
	audit.call_deferred()
func verify(yes:bool,label:String)->void:
	checks+=1
	if not yes:
		failures+=1
		if failures<30:printerr("FAIL ",label)

# The roster can repeat a sheet, but two residents should not walk into
# the same frame wearing one. Include interpolated positions between waypoints.
func check_streets()->void:
	var nearby:Dictionary={}
	for citizen in JSON.parse_string(FileAccess.get_file_as_string("res://townsfolk.json")):
		if not citizen.name:continue
		var key:String=Ink.choose(citizen.name)
		if not nearby.has(key):nearby[key]=[]
		var points:=PackedVector2Array()
		var route:Array=citizen.route
		for i in route.size():
			var a:=Vector2(route[i][0],route[i][1])
			var q:Array=route[(i+1)%route.size()]
			var b:=Vector2(q[0],q[1])
			var count:=maxi(1,ceili(a.distance_to(b)))
			for j in count:points.append(a.lerp(b,float(j)/count))
		for other in nearby[key]:
			var separation:=INF
			for p in points:
				for q in other[1]:
					separation=minf(separation,p.distance_squared_to(q))
			verify(separation>=31.*31.,"adjacent routes "+other[0]+" and "+citizen.name)
		nearby[key].append([citizen.name,points])

func check_asset(id:String,row:Dictionary)->void:
	var path:String=Ink.LOCAL+row.image
	var meta=JSON.parse_string(FileAccess.get_file_as_string(Ink.LOCAL+row.metadata))
	verify(Ink.approved(meta,id),"metadata or walking anchor "+id)
	var current:=Ink.fetch(id)
	verify(current!=null and current.get_size()==Vector2(512,512),"sheet "+id)
	if current==null:return
	# Raw PNG files are replaced with lossless texture imports in the PCK.
	# Read back the actual sampled texture in both modes. Only the editor
	# has a separate copy against which to check the source digest.
	if OS.has_feature("editor") and FileAccess.file_exists(path):
		verify(FileAccess.get_sha256(path)==row.sha256,"original pixels "+id)
	var pixels:=current.get_image()
	verify(pixels!=null and not pixels.is_empty() and not pixels.has_mipmaps(),"texture "+id)
	if pixels==null or pixels.is_empty():return
	for j in 8:
		var distinct:={}
		for i in 8:
			var frame:=pixels.get_region(Rect2i(i*64,j*64,64,64))
			var box:=frame.get_used_rect()
			var tag:String=id+" "+Ink.ROWS[j]+" "+str(i)
			verify(box.size.y>=42 and box.position.y>0 and box.end.y==Ink.SOLE+1,"sole "+tag+" "+str(box))
			verify(box.position.x>0 and box.end.x<64,"clearance "+tag)
			if row.has("baseSha256"):
				distinct[hash(frame.get_data())]=true
				if j>=5:
					var opposite:=pixels.get_region(Rect2i(i*64,(8-j)*64,64,64))
					var changed:=0
					for y in 64:
						for x in 64:
							var a:=frame.get_pixel(x,y)
							var b:=opposite.get_pixel(63-x,y)
							if a!=b and maxf(a.a,b.a)>.1:changed+=1
					verify(changed>20,"fixed sleeve "+tag)
			frames+=1
		if row.has("baseSha256"):verify(distinct.size()==8,"eight unique poses "+id+" "+Ink.ROWS[j])

func audit()->void:
	var camera:=Camera3D.new()
	root.add_child(camera)
	camera.position=Vector3(0,6,19)
	camera.current=true
	var cast:Dictionary=Figure.roster.duplicate()
	for key in Residents.CAST:
		var item:Dictionary=Residents.CAST[key]
		cast[item.title.get_slice("·",1)]={"code":key,"height":item.height}
	verify(cast.size()==Figure.identities.size(),"every scene actor in test")
	verify(cast.size()==Ink.roles.size(),"every actor has a mapping")
	for id in Ink.embedded:check_asset(id,Ink.embedded[id])
	verify(frames==Ink.embedded.size()*64,"all texture cells inspected")
	var at_gate:={}
	var districts:={"青溪":{},"清河":{},"唐门":{}}
	for actor in cast:
		var row:Dictionary=cast[actor]
		verify(Ink.roles.has(actor),"registered name "+actor)
		var id:=Ink.choose(actor)
		var code:String=row.code
		var sheet:=Ink.fetch(id)
		verify(sheet!=null and (id!="XX001" or actor=="阿禾"),"sheet for "+actor)
		var dedicated:bool=Ink.sheet_by_role.has(code)
		if dedicated:
			direct+=1
			verify(id==Ink.sheet_by_role[code],"dedicated "+actor)
		if code in Residents.CAST:
			verify(not at_gate.has(id),"distinct Tang residents "+actor)
			at_gate[id]=actor
		var area:="清河" if code.begins_with("qh_") else "唐门" if code.begins_with("tm_") or code in Residents.CAST else "青溪"
		verify(not districts[area].has(id),area+" duplicate "+actor+" "+str(districts[area].get(id,""))+" "+id)
		districts[area][id]=actor
		unique[id]=unique.get(id,0)+1
		var portrait:=Ink.portrait(actor)
		verify(portrait.atlas==sheet and portrait.region.position.x>=128 and portrait.region.end.x<=192,"portrait "+actor)
		var rig:=Figure.new()
		root.add_child(rig)
		rig.setup(code,actor,row.height)
		verify(rig.figure is Sprite3D and rig.figure.texture==sheet and rig.figure.texture_filter==BaseMaterial3D.TEXTURE_FILTER_NEAREST,"pixel sprite "+actor)
		verify(rig.figure.offset==Vector2(0.,26.) and rig.figure.hframes==8 and rig.figure.vframes==8,"64 frame grid "+actor)
		# Rotation of the camera and movement in world space are independent.
		for d in 8:
			for cam in [0,2,5]:
				camera.rotation.y=cam*PI/4.
				var direction:=Vector2.DOWN.rotated(-d*PI/4.)
				rig.animate(0.,direction,Figure.IDLE)
				rig._process(0.)
				var index:=posmod(d-cam,8)
				verify(rig.facing==index and rig.figure.frame==index*8+2,"idle "+actor+" "+str(index))
				verify(absf(angle_difference(rig.figure.global_rotation.y,camera.rotation.y))<.002,"billboard "+actor+" "+str(d))
				for k in 8:
					rig._phase=(k+.25)/8.
					rig.animate(0.,direction,Figure.WALK,0.)
					verify(rig.figure.frame==index*8+k,"stride "+actor)
		report[actor]={"sheet":id,"height":row.height,"role":code,"dedicated":dedicated}
		rig.free()
	# Test both the district counts and specific groups that share shots.
	for area in districts:
		verify(districts[area].size()=={"青溪":15,"清河":72,"唐门":22}[area],area+" cast count")
	for company in [
		["阿禾","娘","周婆婆","石头","桃儿","田叔","柳伯","桂婶"],
		["许老板","鲁掌柜","秦脚夫"],["阿雀","陶桃"],["丁木匠","石青","林铁匠","铜匠周铁"],
		["陆掌柜","何玉麒","青衫客","顾行商"],
		["桂姨","孟行舟","吴七"],["柳书生","余茶娘"],
		["锻造弟子","锻造弟子·二"],["执枪弟子","执枪弟子·四"],
		["执枪弟子·二","执枪弟子·五"],["执枪弟子·三","执枪弟子·六"],
		["执枪弟子·七","执枪弟子·八"],
		["唐明伟","谭祥贵","顾嘉诚","谭博之","机弩弟子","机弩弟子·二",
			"机弩弟子·三","机弩弟子·四","机弩弟子·五","机弩弟子·六"]
	]:
		var faces:Dictionary={}
		for member in company:
			var art:=Ink.choose(member)
			verify(not faces.has(art),"same view "+member+" "+str(faces.get(art,""))+" "+art)
			faces[art]=member
	check_streets()
	camera.free()
	var result:={"approved":Ink.embedded.size(),"frames":frames,"roles":cast.size(),"dedicated":direct,
			"distinct":unique.size(),"failures":failures,"checks":checks,"tang":at_gate,
			"areas":[districts["青溪"].size(),districts["清河"].size(),districts["唐门"].size()]}
	print("CAST ",result)
	var out:=OS.get_environment("RESULTS")
	if out:
		var f:=FileAccess.open(out.path_join("cast.json"),FileAccess.WRITE)
		result["members"]=report
		result["sheets"]=unique
		f.store_string(JSON.stringify(result,"  ")+"\n")
		f.close()
	quit(1 if failures else 0)
