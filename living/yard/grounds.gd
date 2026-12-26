extends Node3D

const Brush=preload("res://living/garden/scenery/brush.gd")
const House=preload("res://living/garden/scenery/cottage.gd")
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const FLOWERS=preload("res://art/flowers.webp")
const MAPLE=preload("res://art/maple.webp")
const CAMPHOR=preload("res://art/camphor.webp")
const BAMBOO=preload("res://art/bamboo.webp")
const OX=preload("res://art/ox.png")
const HEN=preload("res://art/hen.png")
const CHICK=preload("res://art/chick.png")
const BEAM=Color("794227")
const GRAIN=Color("bb7440")
const TILE=Color("3b4550")
const CAP=Color("56616c")
const LIME=Color("ecd6b1")
const ROCK=Color("918979")
const DARK=Color("482b20")
const CHILI=Color("d73d1d")
const YELLOW=Color("f3b141")
const LEAF=Color("5c873c")
const DX=2.78
const DZ=3.08
var cam:=Camera3D.new()
var sun:=DirectionalLight3D.new()
var sky:=Environment.new()
var mat:=ShaderMaterial.new()
var structures={}
var swimmers=[]
var leaves=[]
var lamps=[]
var ground:=ShaderMaterial.new()
var ready_to_draw=false
var age=0.
var night=0.
var season=2

func build(t,estate):
	var env=WorldEnvironment.new()
	env.environment=sky
	add_child(env)
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("7f9078")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	add_child(cam)
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=14.85
	cam.near=.1
	cam.far=74.
	cam.current=true
	var aim=Vector3(3.85,.07,-1.15)
	cam.position=aim+Vector3(3.5,29.,24.5)
	cam.look_at(aim)
	add_child(sun)
	sun.rotation_degrees=Vector3(-44,-47,0)
	sun.shadow_enabled=true
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance=58.
	sun.shadow_blur=1.35
	sun.shadow_bias=.036
	sun.shadow_normal_bias=.72
	sun.shadow_opacity=.91
	mat.shader=preload("res://living/garden/luoxia/painted.gdshader")
	mat.set_shader_parameter("fibre",preload("res://art/qinghe_fibres.png"))
	mat.set_shader_parameter("lit_windows",true)
	mat.set_shader_parameter("lit_lamps",true)
	landscape()
	light(t)
	refresh(estate)
	ready_to_draw=true

func light(t):
	var rain=t.air.z
	night=clampf(float(t.darkness),0.,1.)
	season=int(t.season)
	sun.light_color=Color("ffe6bb").lerp(Color("b5c7dc"),rain).lerp(Color("98bcff"),night)
	sun.light_energy=(.81-.38*rain)*(1.-.69*night)
	sun.rotation_degrees=Vector3(-38.-11.*(1.-night),-56.+42.*smoothstep(390.,1180.,float(t.minute)),0)
	sky.ambient_light_color=Color("c9d4dd").lerp(Color("8199cf"),night)
	sky.ambient_light_energy=.61-.19*night
	mat.set_shader_parameter("night",night)
	mat.set_shader_parameter("wet",rain)
	ground.set_shader_parameter("rain",rain)
	ground.set_shader_parameter("season",float(season))
	for s in leaves:
		if is_instance_valid(s):tint_sprite(s)
	for row in swimmers:
		if not row[2]:tint_sprite(row[0])
	for s in lamps:
		if is_instance_valid(s):s.light_energy=.27+night*2.7

func tint_sprite(s):
	var col=Color("f0e4cc")
	if s.texture==MAPLE:col=[Color("c1dc8b"),Color("90c064"),Color("ffdab7"),Color("d6ced7")][season]
	if s.texture==HEN or s.texture==OX or s.texture==CHICK:col=Color("fff3da")
	s.modulate=col*Color.WHITE.lerp(Color("7085aa"),night)

func site(i:int):
	return Vector3((i%5-2.)*DX,0.,(floorf(float(i)/5.)-1.5)*DZ)

func border(i):
	var c=site(i)+Y*.045
	var r=PackedVector2Array()
	for offset in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]:
		r.append(cam.unproject_position(c+X*offset.x*DX*.477+Z*offset.y*DZ*.477))
	return r

func label_pos(i):
	return cam.unproject_position(site(i)+Y*.79-Z*.42)

func site_at(point):
	var a=cam.project_ray_origin(point)
	var dir=cam.project_ray_normal(point)
	var p=a-dir*a.y/dir.y
	var x=floori(p.x/DX+2.5)
	var z=floori(p.z/DZ+2.)
	if x<0 or z<0 or x>=5 or z>=4:return -1
	return z*5+x

func plant(host,tex,base,h,wide=1.,flip=false):
	var s=Sprite3D.new()
	s.texture=tex
	s.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	s.pixel_size=h/tex.get_height()
	s.scale.x=wide
	s.flip_h=flip
	s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold=.41
	s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	s.modulate=Color("ffefcc").darkened(.1)
	host.add_child(s)
	s.position=base+Y*h*.60
	leaves.append(s)
	tint_sprite(s)
	return s

func landscape():
	var b=Brush.new()
	b.rng.seed=3095
	var plane=PlaneMesh.new()
	plane.size=Vector2(56,42)
	var floor_mesh=MeshInstance3D.new()
	floor_mesh.mesh=plane
	ground.shader=preload("res://living/yard/earth.gdshader")
	ground.set_shader_parameter("grain",preload("res://art/qinghe_fibres.png"))
	floor_mesh.material_override=ground
	add_child(floor_mesh)
	var house=House.new()
	add_child(house)
	house.position=Vector3(.25,0.,-8.42)
	house.build(mat)
	for side in [-1.,1.]:
		for i in 14:
			var c=Vector3(side*(2.52+i*.67),.46,-7.06)
			b.box(c,Vector3(.664,.97,.36),b.tone(LIME,b.span(.89,1.)))
			b.box(c+Y*.54,Vector3(.665,.13,.51),TILE)
			b.box(c-Y*.37,Vector3(.662,.21,.43),ROCK)
		for i in 13:
			var a=Vector3(side*7.23,0.,-6.+i*.98)
			rail(b,a,a+Z*.99)
		for i in 7:
			var a=Vector3(side*(1.45+.88*i),0,6.71)
			rail(b,a,a+X*side*.90)
		for i in 48:
			var a=Vector3(side*b.span(7.34,9.65),0.,b.span(-8.,9.))
			var scale_r=b.span(.12,.66)
			b.lump(a,Vector3(scale_r,scale_r*b.span(.58,1.12),scale_r*.8),b.choose([ROCK,Color("67775e"),Color("576c38"),Color("6b8236")]))
		for i in 9:
			var p=Vector3(side*b.span(8.2,10.),0,b.span(-8.,9.))
			plant(self,b.choose([CAMPHOR,BAMBOO,MAPLE]),p,b.span(2.3,5.4),b.span(.85,1.12),i%2==1)
		for i in 6:
			var p=Vector3(side*b.span(3.5,9.),0.,b.span(-10.,-7.33))
			plant(self,b.choose([CAMPHOR,MAPLE,BAMBOO]),p,b.span(2.9,6.),1.,i%2==1)
		for i in 12:
			plant(self,FLOWERS,Vector3(side*b.span(7.3,7.75),0.,b.span(-7.,7.)),b.span(.5,.97))
		for i in 15:
			var a=Vector3(side*b.span(1.5,7.6),0.,b.span(7.,8.35))
			b.lump(a,Vector3(.72,.49,.72)*b.span(.6,1.),b.choose([LEAF,Color("9c9532"),Color("6e7d33")]))
	for z in [-6.49,-3.1,0.,3.1,6.37]:
		for i in 23:
			if absf(z)<6. and i%5 in [1,2,3]:continue
			var p=Vector3(-6.66+.607*i,.012,z+b.span(-.042,.042))
			b.box(p,Vector3(b.span(.38,.58),.035,b.span(.19,.29)),b.tone(ROCK,b.span(.85,1.1)))
	for i in 7:
		b.box(Vector3(b.span(-.09,.09),.02,6.98+i*.49),Vector3(b.span(1.9,2.32),.05,.46),b.tone(ROCK,b.span(.81,1.12)))
	for i in 330:
		var p=Vector3(b.span(-7.,7.),.012,b.span(-6.3,6.3))
		var edge=absf(fposmod(p.z,DZ)-DZ*.5)
		if edge>.57 and edge<1.28 and i%2==0:
			for j in 5:
				var length=b.span(.18,.36)
				var a=p+X*b.span(-.081,.081)
				b.tri(a,a+Y*length+X*b.span(-.16,.16)+Z*b.span(-.15,.15),a+X*.064,b.tone(LEAF,b.span(.49,1.13)))
		else:
			b.tri(p,p+X*.1+Z*.047,p+Z*.118,b.tone(Color("be6e2a"),b.span(.72,1.16)))
	for pos in [Vector3(-1.94,0,-6.12),Vector3(2.78,0,-6.12)]:
		var lamp=OmniLight3D.new()
		lamp.light_color=Color("ff9c4d")
		lamp.position=pos+Y*1.7
		lamp.omni_range=4.1
		add_child(lamp)
		lamps.append(lamp)
	b.bake(self,true,mat)

func rail(b,a,c):
	b.box(a+Y*.29,Vector3(.122,.65,.122),BEAM)
	b.box(a+Y*.63,Vector3(.15,.072,.15),GRAIN)
	for h in [.21,.46]:b.beam(a+Y*h,c+Y*h,.064,.092,GRAIN)

func refresh(estate):
	var keep={}
	for p in estate.plots:
		var key="%s/%d/%d/%d"%[p.kind,int(p.site),int(p.level),int(p.fed)]
		keep[key]=true
		if structures.has(key):continue
		var host=Node3D.new()
		host.name="Plot%d"%p.site
		add_child(host)
		host.position=site(int(p.site))
		structures[key]=host
		var b=Brush.new()
		b.rng.seed=781+int(p.site)
		match p.kind:
			"石灯":lantern(b,host)
			"紫藤架":trellis(b)
			"红枫":
				b.rod(Vector3.ZERO,Y*.18,.54,.54,ROCK,10)
				plant(host,MAPLE,Y*.11+Z*.34,2.17,1.05,true)
				plant(host,FLOWERS,X*.45+Z*.27,.76)
			"荷池":pond(b,true)
			_:barn(b,host,p)
		b.bake(host,true,mat)
	for key in structures.keys():
		if not keep.has(key):
			var host=structures[key]
			for s in swimmers.duplicate():
				if host.is_ancestor_of(s[0]):swimmers.erase(s)
			for s in leaves.duplicate():
				if host.is_ancestor_of(s):leaves.erase(s)
			for s in lamps.duplicate():
				if host.is_ancestor_of(s):lamps.erase(s)
			host.queue_free()
			structures.erase(key)

func lantern(b,host):
	var o=Vector3.ZERO
	b.rod(o,Y*.15,.52,.46,ROCK)
	b.rod(Y*.1,Y*.94,.21,.15,CAP)
	b.rod(Y*.92,Y*1.06,.36,.36,ROCK)
	b.box(Y*1.28,Vector3(.44,.49,.44),Color("ffbf4e"))
	for x in [-.22,.22]:
		for z in [-.22,.22]:
			b.box(Vector3(x,1.26,z),Vector3(.056,.52,.056),TILE)
	b.rod(Y*1.5,Y*1.78,.54,.13,CAP,8)
	b.lump(Y*1.84,Vector3(.11,.16,.11),TILE)
	for i in 4:b.lump(Vector3(b.span(-.47,.37),.04,b.span(.07,.41)),Vector3(.28,.18,.2),LEAF)
	var lamp=OmniLight3D.new()
	lamp.position=Y*1.29
	lamp.light_color=Color("ffb342")
	lamp.light_energy=.27+night*2.7
	lamp.omni_range=3.5
	host.add_child(lamp)
	lamps.append(lamp)

func trellis(b):
	for side in [-1,1]:
		for d in [-1,1]:
			var p=Vector3(.89*side,0,d*.68+.27)
			b.rod(p,p+Y*1.58,.071,.071,BEAM)
			b.rod(p,p+Y*.18,.13,.13,ROCK)
		b.box(Vector3(0,1.55,side*.67+.27),Vector3(2.32,.12,.15),BEAM)
	b.box(Y*.4,Vector3(1.37,.12,.46),GRAIN)
	for x in [-.54,.54]:b.box(X*x+Y*.19,Vector3(.17,.4,.36),BEAM)
	for i in 8:
		b.box(Vector3(-1.+i*.29,1.67,.27),Vector3(.10,.081,1.9),GRAIN)
	for j in 24:
		var a=Vector3(b.span(-1.09,1.09),1.71,b.span(-.66,1.13))
		b.lump(a,Vector3(.39,.21,.27),b.tone(LEAF,b.span(.71,1.27)))
		var c=a+Z*.181
		b.rod(c+Y*.095,c-Y*b.span(.32,.89),.108,.011,b.choose([Color("99579e"),Color("c87dae"),Color("e5b2dd")]),6)

func pond(b,lotus):
	var c=Vector3.ZERO if lotus else Z*.62
	var r=Vector3(1.02,.12,1.07 if lotus else .584)
	b.rod(c,c+Y*.088,r.z,r.z,Color("417778"),16)
	for i in 20:
		var p=c+Vector3(cos(i*TAU/20)*r.x,.083,sin(i*TAU/20)*r.z)
		b.lump(p,Vector3(.235,.12,.24)*b.span(.87,1.25),b.tone(ROCK,b.span(.7,1.11)))
		b.tri(c+Y*.091,c+Y*.091+Vector3(cos(i*TAU/20)*r.x,0,sin(i*TAU/20)*r.z),c+Y*.091+Vector3(cos((i+1)*TAU/20)*r.x,0,sin((i+1)*TAU/20)*r.z),Color("3d8484"))
		if i%4==0:
			var tip=p+Y*b.span(.36,.61)
			b.rod(p,tip,.015,.011,LEAF,5)
			b.rod(tip-Y*.13,tip,.041,.031,BEAM,5)
	if lotus:
		for i in 9:
			var a=i*2.39
			var p=Vector3(sin(a)*.63,.121,cos(a)*.58)
			b.rod(p,p+Y*.025,.21,.2,LEAF)
			if i%3==0:
				for j in 5:
					var k=j*TAU/5
					b.lump(p+Vector3(sin(k)*.074,.11,cos(k)*.074),Vector3(.06,.11,.06),Color("ff9fac"),5)

func barn(b,host,p):
	var level=int(p.level)
	var cow=p.kind=="牛棚"
	var silk=p.kind=="蚕房"
	var duck=p.kind=="鸭塘"
	var size=1.07 if cow else .78
	var center=-.49
	var top=1.29 if cow or silk else .95
	if duck:pond(b,false)
	else:
		b.box(Vector3.ZERO+Y*.037,Vector3(2.53,.076,2.84),Color("ad8952"))
		for i in 39:
			var k=Vector3(b.span(-1.18,1.18),.081,b.span(-1.3,1.27))
			b.beam(k,k+X*b.span(-.11,.11)+Z*b.span(.03,.19),.016,.014,YELLOW)
	for side in [-1,1]:
		rail(b,Vector3(side*1.245,0,-1.28),Vector3(side*1.245,0,.04))
		rail(b,Vector3(side*1.245,0,.04),Vector3(side*1.245,0,1.32))
		rail(b,Vector3(side*1.245,0,1.32),Vector3(side*.47,0,1.32))
	b.box(Vector3(0,top*.5,center-.47),Vector3(size*2,top,.11),LIME if silk or cow else GRAIN)
	for side in [-1.,1.]:
		for dz in [-.47,.47]:
			var post=Vector3(side*size,0,center+dz)
			b.rod(post,post+Y*(top+.03),.09,.079,BEAM,6)
		b.box(Vector3(side*size,.42,center),Vector3(.12,.67,.98),GRAIN)
		var a=Vector3(-size-.19,top-.12,center+side*.68)
		var ridge=Vector3(0,top+.37,center)
		var eave=Vector3(0,top-.09,center+side*.679)
		b.beam(ridge,eave,2.*(size+.165),.088,TILE if silk or cow or level>1 else Color("ba7833"))
		for i in 15:
			var off=X*lerpf(-size-.15,size+.15,i/14.)
			b.rod(ridge+off,eave+off,.055,.062,CAP if silk or cow or level>1 else b.tone(YELLOW,b.span(.8,1.04)),6)
		b.beam(a,a+X*2.*(size+.19),.11,.13,BEAM)
	b.rod(Vector3(-size-.27,top+.397,center),Vector3(size+.27,top+.397,center),.09,.09,CAP if cow or silk or level>1 else DARK)
	var trough=Vector3(-.93,.187,.75)
	if not duck:b.box(trough,Vector3(.39,.21,.72),DARK)
	if p.fed>0 and not duck:b.box(trough+Y*.118,Vector3(.32,.056,.64),LEAF if silk else YELLOW)
	for i in level:
		if silk:
			var p0=Vector3(-.27+(i%2)*.765,.37,.22+floorf(i/2.)*.676)
			b.rod(p0-Y*.28,p0,.18,.196,BEAM)
			b.rod(p0,p0+Y*.085,.38,.42,GRAIN)
			b.rod(p0+Y*.087,p0+Y*.112,.31,.29,LEAF)
			for j in 7:
				b.lump(p0+Vector3(b.span(-.23,.22),.176,b.span(-.19,.18)),Vector3(.044,.046,.104),LIME,5)
		elif duck:
			var d=Brush.new()
			d.lump(Y*.138,Vector3(.234,.154,.174),Color("fff8da"))
			d.lump(Vector3(.158,.325,0),Vector3(.123,.137,.113),Color("fff2ce"))
			d.lump(Vector3(.285,.299,0),Vector3(.091,.033,.074),YELLOW)
			d.lump(Vector3(-.162,.231,0),Vector3(.138,.091,.09),LIME)
			for side in [-1.,1.]:d.lump(Vector3(.216,.36,.089*side),Vector3(.019,.022,.025),INK_COLOR,5)
			var a=d.bake(host,true,mat)
			swimmers.append([a,i,true,0.])
		else:
			var a=Sprite3D.new()
			var h=(1.1 if i==0 else .72) if cow else (.73 if i==0 else .46)
			a.texture=OX if cow else (HEN if i==0 else CHICK)
			a.hframes=8
			a.vframes=16
			a.pixel_size=h/72.
			a.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
			a.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
			a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
			host.add_child(a)
			tint_sprite(a)
			swimmers.append([a,i,false,h])
const INK_COLOR=Color("271d19")

func _process(delta):
	age+=delta
	for row in swimmers:
		var a=row[0]
		var i=row[1]
		var t=age*.81+float(i)*2.08
		if row[2]:
			a.position=Vector3(.51*sin(t),.13+.021*sin(2.7*t),.53+.19*cos(t))
			a.rotation.y=t
		else:
			var dir=1 if cos(t)>0. else 3
			var walk=absf(cos(t))>.33
			a.frame=dir*32+(8 if walk else 16)+int(age*(8 if walk else 4)+2*i)%8
			a.position=Vector3(.46*sin(t)+.1,.096+row[3]*.49,.48+.22*cos(t))
