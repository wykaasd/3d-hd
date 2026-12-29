extends Node3D
## Silhouette cards and ground plants. Cluster by patch to cull off-camera banks.
const PATCH=18.
const SEED=241338
const ANCHORS=[
	["plum",-5.54,8.793,4.3],["pine",.27,10.24,4.95],["camphor",8.74,9.383,5.68],
	["willow",6.976,12.49,5.1],["pine",-13.27,4.24,7.76],["bamboo",-14.866,-3.268,6.87],
	["plum",1.422-2.1,-7.493,6.34],["bamboo",7.434,-6.772,5.638],
	["camphor",14.193,9.11,4.5],["pine",17.44,8.127,4.24],["plum",-7.394,-5.636,4.44],
	["willow",.028,16.247,6.37],["camphor",6.822,19.471,5.481],
	["pine",16.027,-9.362,6.58],["plum",23.418,-3.847,4.347],
	["plum",72.574,-6.188,5.459],["pine",78.269,-5.922,6.5],
	["bamboo",32.241,-10.54,2.611],["willow",61.935,15.203,4.755],
]
var rng:=RandomNumberGenerator.new()
var tree_cards:Dictionary={}
var clusters:Dictionary={}
var leaf_paints:Dictionary={}
var patch_count:=0
var blade_count:=0

func tree(key:String,x:float,z:float,h:float)->void:
	if not tree_cards.has(key):tree_cards[key]=[]
	var w:=h*rng.randf_range(.895,1.102)*(1. if rng.randf()>.5 else -1.)
	tree_cards[key].append(Transform3D(Basis.from_scale(Vector3(w,h,1.)),Vector3(x,.47*h,z)))

func sprig(key:String,x:float,z:float,h:float,y:=0.)->void:
	var id:=[key,floori(x/PATCH),floori(z/PATCH)]
	if not clusters.has(id):clusters[id]=[]
	var w:=h*rng.randf_range(.71,1.244)*(1. if rng.randf()>.5 else -1.)
	clusters[id].append(Transform3D(Basis.from_scale(Vector3(w,h,1.)),Vector3(x,y+h*.432,z)))
	blade_count+=1

func scatter(c:Vector2,w:float,d:float,n:int,flowers:Array,scale:=1.,y:=0.)->void:
	for i in n:
		var v:=Vector2.RIGHT.rotated(rng.randf()*TAU)*sqrt(rng.randf())
		var k:String=flowers[rng.randi()%flowers.size()]
		var h:=rng.randf_range(.203,.408)*scale
		if k=="pampas":h*=1.67
		sprig(k,c.x+v.x*w,c.y+v.y*d,h,y)

func grove()->void:
	for a in ANCHORS:tree(a[0],a[1],a[2],a[3])
	for i in range(89):
		var x:=rng.randf_range(-25.,22.)
		var z:=rng.randf_range(11.,21.)+.93*sin(x*.71)
		if x<1. or x>6.4:
			tree(["maple","camphor","bamboo","pine","willow","camphor"][i%6],x,z,rng.randf_range(2.81,7.374))
	for i in 38:
		var z:=rng.randf_range(-16.,22.)
		tree(["maple","camphor","pine"][i%3],rng.randf_range(-24.,-16.),z,rng.randf_range(3.66,8.11))
	for i in 21:
		tree(["pine","maple","willow"][i%3],rng.randf_range(-3.,10.),rng.randf_range(22.,28.),rng.randf_range(4.,7.))
	# Clusters stay out of sight lines to the waterwheel, wells and bends.
	for side in [-1.,1.]:
		for i in 33:
			var z:=rng.randf_range(-11.74,13.466)
			if z>1.47 and z<4.53:continue
			if side<0. and z> -2.73 and z<1.82:continue
			var x:float=3.5+side*(3.25+rng.randf_range(.041,.537))
			var flowers:=["sedge","pampas","sedge","iris"] if i%3 else ["fern","mugwort","anemone"]
			scatter(Vector2(x,z),.327,.677,9,flowers,1.397)
			scatter(Vector2(x-side*.643,z),.197,.37,4,["pampas","sedge"],1.691,-.344)
	for patch in [
		[-6.768,.705,.457,.242,13,1.1],[-5.969,1.159,.452,.182,8,.891],[-2.139,1.094,.464,.194,12,.821],
		[-1.451,1.009,.463,.237,9,1.21],[-.494,4.895,.314,.79,21,.978],[-4.943,4.682,1.61,.231,27,.831],
		[-8.465,4.654,.831,.248,14,.987],[-3.995,6.76,.453,.496,19,1.11],[-2.378,6.53,.339,.512,14,.916],
		[7.48,4.928,.791,.347,21,1.18],[8.629,-2.512,.689,.478,17,1.056],[12.837,.585,.321,.631,16,1.18],
		[14.542,.837,.357,.439,11,.746],[14.46,5.49,.731,.531,22,1.11],[19.86,1.219,.588,.664,16,1.023],
		[28.31,1.117,1.48,.192,19,.986],[41.984,.79,1.413,.231,17,1.151],[47.924,5.231,.671,.312,16,.929],
		[50.861,6.671,.373,.486,12,1.491],[63.471,12.936,.489,.484,16,1.412],[64.321,9.85,.531,.461,13,1.521],
		[70.016,1.223,.76,.38,13,1.242],[76.288,.75,.766,.311,17,1.21]]:
		var colors:=["mugwort","fern","azalea","aster","sedge"] if patch[0]<0. else ["sedge","mugwort","anemone","iris","fern"]
		scatter(Vector2(patch[0],patch[1]),patch[2],patch[3],patch[4],colors,patch[5])
	for k in 64:
		var x:=rng.randf_range(19.682,76.83)
		if absf(x-25.78)<1.742 or absf(x-46.46)<1.69 or absf(x-49.66)<1.71 or absf(x-66.5)<1.57:continue
		var z:=rng.randf_range(.631,1.01) if k%2 else rng.randf_range(5.13,5.402)
		scatter(Vector2(x,z),.767,.284,8,["mugwort","sedge","anemone","aster"],.946)

func patch_node(label:String,transforms:Array,shader:ShaderMaterial,trees:bool)->void:
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.instance_count=transforms.size()
	var square:=QuadMesh.new()
	batch.mesh=square
	for i in transforms.size():batch.set_instance_transform(i,transforms[i])
	var tuft:=MultiMeshInstance3D.new()
	tuft.name=label+"_"+str(patch_count)
	tuft.multimesh=batch
	tuft.extra_cull_margin=6. if trees else .73
	tuft.material_override=shader
	tuft.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if trees else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tuft.visibility_range_end=0. if trees else 41.
	patch_count+=1
	add_child(tuft)

func plant(game)->void:
	rng.seed=SEED
	grove()
	country()
	for key:String in tree_cards:
		var tex=load("res://yunxiu/grove/"+key+".png")
		var shader:ShaderMaterial=game.world_time.canopy(tex,true)
		patch_node(key,tree_cards[key],shader,true)
	for id in clusters:
		var key:String=id[0]
		if not leaf_paints.has(key):
			var paint:=ShaderMaterial.new()
			paint.shader=preload("res://yunxiu/understory.gdshader")
			paint.set_shader_parameter("sheet",load("res://yunxiu/grove/"+key+".png"))
			leaf_paints[key]=paint
			game.world_time.fields.append(paint)
		patch_node(key,clusters[id],leaf_paints[key],false)
	clusters.clear()
	tree_cards.clear()
	for batch in game.land.get_node("Village").get_children():
		var index:=int(str(batch.name).trim_prefix("Batch"))
		if index>=203 and index<=210:
			var label:String=["sedge","fern","anemone","pampas","sedge","mugwort","aster","iris"][index-203]
			batch.material_override=leaf_paints[label]
			batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if index in [211,212]:
			var grains:=ShaderMaterial.new()
			grains.shader=preload("res://wheat.gdshader")
			grains.set_shader_parameter("grain",preload("res://yunxiu/grove/millet.png") if index==211 else preload("res://yunxiu/grove/wheat.png"))
			game.world_time.fields.append(grains)
			batch.material_override=grains
		if index in [244,245]:batch.material_override=leaf_paints["mugwort" if index==244 else "sedge"]
	game.world_time.last_palette=Vector4(-1,-1,-1,-1)

func country()->void:
	# Uneven strips of wild grasses mark both sides of the raised banks.
	# Keep every opening and all four junctions as clear as the map data.
	for s in [
			[24.66,-5.262,-.28],[26.94,-4.88,-.334],[45.17,-5.143,-.13],[47.67,-5.41,-.37],
			[48.4,6.249,9.671],[50.975,6.709,7.449],[64.985,6.712,10.614],[68.049,6.124,12.928],
			[37.387,-4.373,-.793],[55.29,-7.264,-.477],[55.92,-7.275,-.578],[71.682,6.07,10.178]]:
		for j in 11:
			var depth:=rng.randf_range(s[1],s[2])
			scatter(Vector2(s[0],depth),.249,.391,5,["sedge","fern","anemone","aster","mugwort","sedge"],1.047)
	for s in [[20.,24.36,.317],[27.047,44.93,.202],[47.94,69.934,.253],[20.036,47.886,5.755],
			[51.037,64.861,5.787],[68.14,82.396,5.614],[27.326,37.844,-4.783],[38.147,45.263,-4.991],
			[20.624,46.877,10.876],[68.3,83.26,10.12],[20.51,47.84,-7.594],[48.14,69.634,-7.639]]:
		var n:=ceili((s[1]-s[0])*1.86)
		for j in n:
			var px:=rng.randf_range(s[0],s[1])
			var z:float=s[2]+.143*sin(.915*px)+.16*cos(px*1.81)
			var h:=rng.randf_range(.748,1.287) if absf(z)<6. else rng.randf_range(1.371,2.14)
			scatter(Vector2(px,z),.537,.264,6,["sedge","pampas","sedge","mugwort","aster","azalea","anemone"],h)
	# Pond reflections include the same patches. No mirror-only vegetation.
	var rim:Array=preload("res://trails/paths.gd").fields.solids.back().outline
	for i in rim.size():
		var a:=Vector2(rim[i][0],rim[i][1])
		var b:=Vector2(rim[i-1][0],rim[i-1][1])
		var count:=ceili(a.distance_to(b)*2.87)
		for j in count:
			var p:=a.lerp(b,float(j)/count)
			var offset:=(p-Vector2(57.45,10.13)).normalized()
			if preload("res://trails/paths.gd").touches_crop(p+offset*.263):continue
			scatter(p+offset*.217,.364,.28,8,["sedge","pampas","sedge","iris","iris","fern","mugwort"],rng.randf_range(.822,1.371),.075)
			scatter(p-offset*.136,.22,.17,4,["iris","pampas","sedge"],1.239,.094)
	for patch in [[31.218,-8.115],[32.529,-4.55],[37.885,-4.728],[39.396,-7.37],[34.651,-8.692],
			[47.583,11.985],[50.822,12.482],[58.399,14.251],[61.221,14.246],[60.367,14.876],[66.386,13.395],
			[71.372,1.039],[74.675,.911],[75.616,.592],[77.151,.451],[82.112,5.431],[84.716,5.606]]:
		scatter(Vector2(patch[0],patch[1]),.691,.415,25,["mugwort","iris","azalea","aster","anemone","fern"],1.32)
	for anchor in [["camphor",26.354,10.955,5.6],["maple",40.646,10.803,4.58],["pine",44.146,12.386,5.29],
			["plum",67.197,15.741,4.8],["willow",49.057,12.173,4.332],["camphor",52.602,15.126,3.984],
			["pine",30.1,-10.414,6.623],["willow",38.572,-11.252,5.244],["maple",43.827,-9.662,4.981],
			["bamboo",25.,-8.998,4.909],["camphor",63.701,-8.444,5.71],["plum",71.417,-5.224,5.061],
			["willow",49.437,-9.615,4.996],["maple",68.764,10.661,4.777],["camphor",80.187,11.467,5.893]]:
		tree(anchor[0],anchor[1],anchor[2],anchor[3])
	# Backlit silhouettes close the distant field without shrinking a junction.
	for i in 78:
		var side:float=1. if i%3==0 else -1.
		var x:=rng.randf_range(20.,82.79)
		var z:float=side*rng.randf_range(14.71,23.356)
		if side<0. and absf(x-35.3)<4.2:z-=6.71
		if side>0.:z+=11.2
		tree(["maple","pine","pine","bamboo","willow","camphor"][rng.randi_range(0,5)],x,z,rng.randf_range(4.624,10.615))
