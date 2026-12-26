extends "res://luoxia/masonry.gd"

# Low planting is deliberately restricted to verge pixels. Higher branches
# and the only solid trunks are placed by the town layout.
var mask:Image
# Red stores contact shade. Green holds the projected canopy footprint and
# blue the lantern pools, independent of the per-object light count limit.
var shade:=Image.create(800,600,false,Image.FORMAT_RGB8)
var town
const GRASS=[Color("9c9c4f"),Color("657d46"),Color("968249"),Color("48674b")]
const BUSH=[Color("425e43"),Color("8c9244"),Color("68672e"),Color("aa702f")]
const FLOWER=[Color("ead6a1"),Color("c87944"),Color("f5e3b4"),Color("daaa48")]

func plant(scene):
	town=scene
	land=scene
	rng.seed=71345
	mask=preload("res://art/ways.png").get_image()
	if mask.is_compressed():mask.decompress()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for entry in town.layout.houses:
		var p=Vector2(entry[0],entry[1])
		var dx=Vector2.RIGHT.rotated(-entry[2]*PI*.5)
		for step in [-1,0,1]:daub(p+dx*step*2.7,5.25,.73)
	for entry in town.layout.stalls:daub(Vector2(entry[0],entry[1]),2.72,.51)
	for prop in town.additions:
		var pos=Vector2(prop.position.x,prop.position.z)
		var size=prop.get_aabb().size
		daub(pos,clampf(maxf(size.x,size.z)*.81,.62,2.54),.62)
	for lamp in town.lamps:
		daub(Vector2(lamp.position.x,lamp.position.z),4.7,.93,2)
	for row in town.obstacles:
		var node=row[0]
		if node.name.begins_with("Lamp"):
			daub(Vector2(node.position.x,node.position.z),1.12,.84)
		elif node.name.begins_with("Festival"):
			for j in [-1,0,1]:
				var spot=node.to_global(Vector3(2.46*j,0.,0.))
				daub(Vector2(spot.x,spot.z),3.66,.75,2)
		elif node.name.begins_with("House"):
			for side in [-1,1]:
				var spot=node.to_global(Vector3(side*2.41,0.,3.75))
				daub(Vector2(spot.x,spot.z),3.7,.6,2)
	for entry in town.layout.walls:
		for i in range(1,entry.size()):
			var a=Vector2(entry[i-1][0],entry[i-1][1])
			var b=Vector2(entry[i][0],entry[i][1])
			for j in ceili(a.distance_to(b)/1.4):
				var s=a.move_toward(b,j*1.4)
				daub(s,1.86,.57)
				if rng.randf()<.81:
					var p=s+a.direction_to(b).orthogonal()*rng.randf_range(.55,.82)
					if open(p):shrub(p,rng.randf_range(.36,.77))
	for tree in town.layout.trees:
		var p=Vector2(tree[0],tree[1])
		daub(p,tree[3]*.69,1.,1)
		daub(p,tree[3]*.66,.55)
		daub(p,1.4,.8)
		for j in 8:
			var offset=Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(.62,2.12)
			var q=p+offset
			if not open(q):continue
			if j%4==1:
				rock(at(q)-UP*.09,rng.randf_range(.24,.61),rng.randf_range(.21,.49))
			else:shrub(q,rng.randf_range(.22,.69))
	for center in [[163,-38,3.3],[137,-40,2.8],[147,-33,3.8],[153,-37,3.3],[171,-37,2.9],[188,-39,3.5],[195,-36,4.8],[204,-37,3.3],[218,-31,3.4],[227,-36,3.2],[117,-36,2.9],[243,-38,3.7],[253,-33,4.1],[224,-61,3.3],[156,31,1.3],[173,13,2.1],[189,21,1.9],[205,14,1.8],[242,19,2.0],[161,19,1.6],[196,52,1.7],[198,66,2.1],[117,19,1.3]]:
		var loc=Vector2(center[0],center[1])
		for j in 15:
			var p=loc+Vector2.RIGHT.rotated(rng.randf()*TAU)*center[2]*rng.randf()
			if not open(p,.13):continue
			var r=rng.randf_range(.41,1.17)
			if j%4==0:
				var size=r*minf(center[2]*.48,1.7)
				rock(at(p)-UP*.32,size,size*rng.randf_range(.73,1.37))
				daub(p,size*2.03,.78)
			else:shrub(p,r)
	# Low clusters break up meadow silhouettes; no uniform sprinkling on paving.
	for i in 2300:
		var p=Vector2(rng.randf_range(100,266),rng.randf_range(-68,69))
		if not open(p,.38):continue
		var height=rng.randf_range(.16,.37)
		for j in 5:
			var q=p+Vector2(rng.randf_range(-.49,.49),rng.randf_range(-.49,.49))
			grass(at(q)-UP*.035,height,GRASS[i%4],i%12==0)
	daub(Vector2(173,3),5.1,.66)
	daub(Vector2(173,3),6.9,1.,1)
	daub(Vector2(187,6),1.92,.72)
	daub(Vector2(182,-10),10.,.76)
	daub(Vector2(157,-46),4.5,.62)
	town.light_field=shade
	shade.generate_mipmaps()
	town.pavement.set_shader_parameter("shelter",ImageTexture.create_from_image(shade))
	var bush=MeshInstance3D.new()
	bush.name="坡石花木"
	bush.mesh=st.commit()
	var paint=ShaderMaterial.new()
	paint.shader=preload("res://painted.gdshader")
	bush.mesh.surface_set_material(0,paint)
	scene.paints.append(paint)
	scene.add_child(bush)
	land=null
	town=null

func open(p:Vector2,threshold=.27):
	var pixel=Vector2i((p-Vector2(75,-74))*12.)
	return mask.get_pixel(pixel.x,pixel.y).r<threshold and town.elevation(p)>=.0

func daub(p:Vector2,r:float,amount:float,channel:=0):
	var center=(p-Vector2(75,-74))*4.
	r*=4.
	for i in range(maxi(0,int(center.x-r)),mini(800,int(center.x+r+1))):
		for j in range(maxi(0,int(center.y-r)),mini(600,int(center.y+r+1))):
			var w=1.-Vector2(i,j).distance_squared_to(center)/(r*r)
			if w>0.:
				var old=shade.get_pixel(i,j)
				var coverage=w if channel==1 else w*w
				old[channel]=maxf(old[channel],coverage*amount)
				shade.set_pixel(i,j,old)

func at(p:Vector2)->Vector3:
	return Vector3(p.x,town.ground(p),p.y)

func shrub(p:Vector2,r:float):
	var tint=BUSH[rng.randi()%4]
	var foot=at(p)
	daub(p,r*1.8,.7)
	var offset=rng.randf()*TAU
	for i in 22:
		var angle=offset+i*2.4
		var d=sqrt((i+.3)/22.)
		var n=Vector3(cos(angle),0,sin(angle))
		var side=n.cross(UP)*r*.23
		var stem=foot+n*r*.17*d-UP*.095
		var mid=foot+n*d*r*.67+UP*r*(.68-.43*d)
		var tip=mid+n*r*.39+UP*r*rng.randf_range(-.17,.24)
		var col=tint.lightened(rng.randf_range(.0,.21))
		face(stem,mid-side,tip,mid+side,col)
		face(mid+side,tip,mid+UP*r*.13,mid-side,col.darkened(.08))
		if i%6==0:
			var top=mid+UP*r*.115
			face(top-side*.32,top+n*.10,top+side*.32,top+UP*.085,FLOWER[i%4])

func grass(pos:Vector3,h:float,tint:Color,bloom:bool):
	for i in 5:
		var ray=Vector3(cos(i*2.41),0,sin(i*2.41))
		var base=pos+ray*.09
		var side=ray.cross(UP)*h*.137
		var top=base+UP*rng.randf_range(.52,1.29)*h+ray*h*.64
		face(base-side,base+side,top,(base+top)*.5+UP*.036-side,tint)
		if bloom and i<3:
			face(top+side,top+UP*.053,top-side,top+ray*.057,FLOWER[i])
