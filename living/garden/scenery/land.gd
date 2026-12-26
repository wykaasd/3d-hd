extends Node3D
const Brush=preload("res://living/garden/scenery/brush.gd")
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const WOOD=Color("926036")
const DARK=Color("543527")
const STONE=Color("a09881")
const WELL=Vector3(-5.62,0,-2.53)
const HOUSE=Vector3(4.52,0,-5.68)
const GARDEN=Vector3(0,0,.7)
const STEP=1.57
var b=Brush.new()
var plants=Brush.new()
var noise=FastNoiseLite.new()
var forest=preload("res://living/garden/luoxia/forest.gd").new()
var stream=ShaderMaterial.new()
var earth=ShaderMaterial.new()
var paint=ShaderMaterial.new()
var vapour=ShaderMaterial.new()
var air=Vector4.ZERO
var flock=[]

func plot(i):
	return GARDEN+Vector3((i%6-2.5)*STEP,0,(int(i/6)-1)*STEP)

func pick(v):
	var local=v-GARDEN+Vector3(3*STEP,0,1.5*STEP)
	var x=floori(local.x/STEP)
	var z=floori(local.z/STEP)
	if x<0 or x>5 or z<0 or z>2:return -1
	return z*6+x

func river(z):
	return -7.85+.44*sin(z*.57)+.18*cos(z)

func build():
	noise.seed=9419
	noise.frequency=.34
	b.rng.seed=478
	plants.rng.seed=87
	earth.shader=preload("res://living/garden/luoxia/earth.gdshader")
	earth.set_shader_parameter("lithic",preload("res://art/stone.webp"))
	paint.shader=preload("res://living/garden/luoxia/painted.gdshader")
	paint.set_shader_parameter("fibre",preload("res://art/qinghe_fibres.png"))
	paint.set_shader_parameter("lit_windows",true)
	paint.set_shader_parameter("lit_lamps",true)
	stream.shader=preload("res://living/garden/scenery/creek.gdshader")
	stream.set_shader_parameter("grain",preload("res://art/qinghe_fibres.png"))
	vapour.shader=preload("res://living/garden/luoxia/mist.gdshader")
	_ground()
	_brook()
	_well()
	_timber()
	_hill()
	add_child(forest)
	forest.build(self)
	b.bake(self,true,paint)
	plants.bake(self,true,paint)
	b=null
	plants=null
	_wildlife()

func weather(wet):
	air.w=.29 if wet else .0
	earth.set_shader_parameter("wet",.68 if wet else 0.)
	stream.set_shader_parameter("rain",.73 if wet else 0.)
	vapour.set_shader_parameter("density",.78 if wet else .42)
	paint.set_shader_parameter("wet",.84 if wet else 0.)
	paint.set_shader_parameter("night",.37 if wet else .0)

func update(camera,hero,delta,time):
	forest.update_view(camera.global_position,hero.position,false,delta,air)
	for index in flock.size():
		var record=flock[index]
		var a:Sprite3D=record[0]
		var period=fposmod(time-.51*index,14.)
		var span=clampf(period/3.4,0.,1.)-clampf((period-7.)/3.4,0.,1.)
		var moving=period<3.4 or (period>7. and period<10.4)
		var angle=(1 if period<7. else 3)*32
		a.frame=angle+(8 if moving else 16)+int(time*(9 if moving else 4)+2*index)%8
		var x=1.3+span*2.1-index*.45
		var z=4.18+.19*sin(time*1.1+index*2.6)+index*.17
		a.position=Vector3(x,.032+record[2]*.46,z)
		record[1].position=Vector3(x,.021,z)

func _wildlife():
	for i in 3:
		var h=.66 if i==0 else .38
		var a=Sprite3D.new()
		a.texture=preload("res://art/hen.png") if i==0 else preload("res://art/chick.png")
		a.hframes=8
		a.vframes=16
		a.pixel_size=h/72.
		a.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		a.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		a.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		a.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(a)
		var shade=MeshInstance3D.new()
		shade.mesh=PlaneMesh.new()
		shade.mesh.size=Vector2(h*1.24,h*.65)
		var mat=StandardMaterial3D.new()
		mat.albedo_texture=preload("res://art/map_18.png")
		mat.albedo_color=Color(.09,.04,.01,.62)
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		shade.material_override=mat
		shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shade)
		flock.append([a,shade,h])

func path_factor(x,z):
	var s=absf(z-4.02+.22*sin(x*.77))
	if x>6.:s+=x-6.
	var side=absf(x-5.38-.18*sin(z*1.53)) if z>-4. else 40.
	var top=absf(z+2.36) if x>=-5.57 and x<=5.7 else 40.
	var bank=absf(x+5.45) if z>-3. and z<4. else 40.
	return minf(minf(s,side),minf(top,bank))

func surface(p:Vector2)->float:
	var x=p.x
	var z=p.y
	var n=noise.get_noise_2d(x,z)
	var m=noise.get_noise_2d(x*3.,z*3.)
	var cliff=clampf(1.-smoothstep(-.8,2.4,x),0.,1.)
	var ridge=smoothstep(3.64,6.7,-z+.76*n+sin(x*1.7)*.32)*cliff
	var rear=smoothstep(8.,13.7,-z+n*2.)
	var far=smoothstep(8.,13.7,abs(x)+n+(1.45 if x>0 else -1.85))
	var h=(3.16+1.66*n+.4*m)*ridge+(6.4+3.25*n+.67*m)*rear
	h+=far*(3.5+n*1.81+.66*m)
	h+=smoothstep(5.22,10.78,z)*(.67+.83*n)
	var d=absf(x-river(z))
	var water=smoothstep(.69,1.42,d+.1*m)
	var apron=1.-smoothstep(5.14,6.1,abs(x))
	apron*=1.-smoothstep(2.39,3.16,abs(z-.68))
	var track=1.-smoothstep(.66,1.37,path_factor(x,z))
	var house=1.-smoothstep(2.63,3.22,maxf(absf(x-HOUSE.x),absf(z-HOUSE.z)))
	var clear=maxf(apron,maxf(house,track))
	if z< -6.1:water=maxf(water,smoothstep(6.1,6.82,-z))
	return lerpf(-.69,h*(1.-clear)+(m*.16+n*.18)*(1.-clear),water)

func open_ground(p:Vector2):
	if absf(p.x)<4.89 and absf(p.y-.7)<2.48:return false
	if absf(p.x-HOUSE.x)<2.5 and absf(p.y-HOUSE.z)<2.24:return false
	if p.distance_to(Vector2(WELL.x,WELL.z))<.89:return false
	if absf(p.x-river(p.y))<1.15:return false
	return path_factor(p.x,p.y)>b.span(.61,1.13)

func _ground():
	const W=225
	const H=165
	const CELL=.205
	var vertices=PackedVector3Array()
	var normals=PackedVector3Array()
	var attr=PackedVector2Array()
	var indices=PackedInt32Array()
	vertices.resize(W*H)
	normals.resize(W*H)
	attr.resize(W*H)
	indices.resize((W-1)*(H-1)*6)
	var j=0
	for i in W*H:
		var p=Vector2((i%W-112)*CELL,(int(i/W)-103)*CELL)
		vertices[i]=Vector3(p.x,surface(p),p.y)
		var d=path_factor(p.x,p.y)
		var path=d-.76+noise.get_noise_2d(p.x*1.53,p.y*1.53)*.26
		path=minf(path,maxf(absf(p.x)-4.79,absf(p.y-.7)-2.39))
		var flag=1.-smoothstep(.0,2.8,p.x-2.6)*(1.-smoothstep(-1.95,.92,p.y))
		attr[i]=Vector2(clampf(path,-3.,4.),flag)
		if i%W==W-1 or i>=W*(H-1):continue
		indices[j]=i
		indices[j+1]=i+1
		indices[j+2]=i+W
		indices[j+3]=i+W
		indices[j+4]=i+1
		indices[j+5]=i+W+1
		j+=6
	for i in W*H:
		var left=vertices[max(0,i-1)].y-vertices[min(W*H-1,i+1)].y
		var up=vertices[max(0,i-W)].y-vertices[min(W*H-1,i+W)].y
		normals[i]=Vector3(left,2*CELL,up).normalized()
	var a=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=vertices
	a[Mesh.ARRAY_NORMAL]=normals
	a[Mesh.ARRAY_TEX_UV]=attr
	a[Mesh.ARRAY_INDEX]=indices
	var node=MeshInstance3D.new()
	node.mesh=ArrayMesh.new()
	node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	node.material_override=earth
	node.layers=2
	add_child(node)

func _plane(s,p,mat):
	var obj=MeshInstance3D.new()
	obj.mesh=QuadMesh.new()
	obj.mesh.size=s
	obj.position=p
	obj.material_override=mat
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(obj)
	return obj

func _hill():
	for n in 100:
		var x=b.span(-12.,12.)
		var z=b.span(-10.,7.)
		var p=Vector2(x,z)
		if not open_ground(p) or (absf(x)<6.2 and z> -3.65 and z<5.35) or (absf(x+7.46)<1.4 and z< -4.):continue
		var radius=b.span(.12,.57) if z> -3.6 else b.span(.19,.71)
		var col=b.choose([Color("7b7465"),Color("58554c"),Color("514b3d")])
		b.lump(Vector3(x,surface(p)-radius*.19,z),Vector3(radius,.79*radius,.85*radius),col,6,.21)
	for n in 150:
		var x=b.span(-8.,9.)
		var z=b.span(-4.2,5.6)
		if absf(x-river(z))<1.3 or path_factor(x,z)>.85:continue
		var r=b.span(.019,.061)
		b.lump(Vector3(x,.008,z),Vector3(r,r*.26,r*.74),b.tone(STONE,b.span(.54,1.27)),5)
	for i in 3:
		var p=Vector3(-5.2+i*7.,1.33+i*.39,-7.-i)
		_plane(Vector2(13.,2.61),p,vapour)
	var fall=ShaderMaterial.new()
	fall.shader=preload("res://living/garden/luoxia/fall.gdshader")
	var drop=river(-6.16)
	# Irregular horizontal lip over the creek. Quadratic arcs accelerate as they descend.
	for s in [-1.,1.]:
		for j in 5:
			var x=drop+s*b.span(.79,1.16)
			b.lump(Vector3(x,2.61-.57*j,-6.35+b.span(-.16,.18)),Vector3(.63-.036*j,.71,.68),b.tone(Color("655f52"),b.span(.6,1.09)),9,.22)
	for strand in [[-.32,.27,2.67,-5.45],[.037,.49,2.72,-5.27],[.37,.19,2.53,-5.54]]:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 22:
			for corner in [[0,0],[1,0],[1,1],[0,0],[1,1],[0,1]]:
				var t=(i+corner[1])/22.
				var w=strand[1]*(.84+.35*t+.075*cos(t*16.))
				st.set_uv(Vector2(corner[0],t))
				st.add_vertex(Vector3(drop+strand[0]+w*(corner[0]-.5),lerpf(strand[2],-.23,t*t),lerpf(-6.69,strand[3],t)))
		var ribbon=MeshInstance3D.new()
		ribbon.mesh=st.commit()
		ribbon.material_override=fall
		ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(ribbon)
	_plane(Vector2(3.2,1.09),Vector3(river(-6.16),.3,-5.08),vapour)
	# Thin stone retaining wall at the rear of the vegetable garden.
	for k in 19:
		var p=Vector3(-4.36+.303*k,0.,-3.52-.053*sin(k))
		b.lump(p,Vector3(.29,b.span(.21,.43),.25),b.tone(Color("726753"),b.span(.77,1.09)),6,.186)


func _brook():
	var w=Brush.new()
	w.quad(Vector3(-12,-.112,-16),Vector3(-5,-.112,-16),Vector3(-5,-.112,15),Vector3(-12,-.112,15),Color.WHITE)
	w.bake(self,false,stream).layers=2
	for i in range(-14,31):
		var z=i*.42
		for s in [-1,1]:
			var edge=Vector3(river(z)+s*b.span(1.03,1.27),-.092,z)
			var radius=b.span(.24,.51)
			var col=b.choose([Color("78796c"),Color("9d977e"),Color("8b8174"),Color("818675")])
			b.lump(edge,Vector3(radius,b.span(.18,.43),.39),col,6,.16)
			if i%4==1:
				b.lump(edge+Y*.19,Vector3(radius,.16,.34),Color("606841"))
			if i%3==0:
				b.lump(edge-s*X*.45-Y*.031,Vector3(.21,.16,.19),col)
			if i%4==0:
				for n in 8:
					var root=edge-X*s*.17+Vector3(b.span(-.14,.14),.0,b.span(-.24,.24))
					var tip=root+Vector3(b.span(-.23,.23),b.span(.32,.79),b.span(-.16,.16))
					plants.tri(root-X*.05,root+X*.05,tip,Color("879048"),Z)
					if n==0 or n==1:
						plants.rod(root,tip,.018,.013,Color("70783e"),4)
						plants.rod(tip-Y*.04,tip+Y*.14,.039,.024,Color("8c4926"),5)
	# Footbridge
	var z0=3.94
	var x0=river(z0)
	for i in range(-7,8):
		var x=i*.246
		var p=Vector3(x0+x,.066+.23*(1.-pow(x/1.78,2)),z0)
		b.box(p,Vector3(.229,.12,1.46+b.span(-.05,.05)),b.tone(WOOD,b.span(.87,1.16)))
		if i%2==0:
			for s in [1,-1]:
				b.rod(p+Z*s*.53,p+Z*s*.53+Y*.072,.025,.025,DARK,5)
	for s in [-1,1]:
		var prev
		for i in range(-2,3):
			var x=i*.814
			var p=Vector3(x0+x,.13+.23*(1.-pow(x/1.78,2)),z0+s*.69)
			b.rod(p-Y*.32,p+Y*.56,.064,.056,DARK)
			b.rod(p+Y*.45,p+Y*.51,.062,.062,Color("dec289"))
			if prev!=null:
				b.beam(prev+Y*.42,p+Y*.42,.084,.061,WOOD)
				b.beam(prev-Y*.14,p-Y*.14,.105,.127,DARK)
			prev=p

func _fence(start,end,count):
	var prev
	for i in count+1:
		var p=start.lerp(end,float(i)/count)
		var h=b.span(.71,.92)
		b.rod(p,p+Y*h,.071,.058,WOOD,6)
		b.rod(p+Y*h,p+Y*(h+.09),.061,.006,Color("c69259"),6)
		if prev!=null:
			for hh in [.21,.585]:
				b.beam(prev+Y*hh,p+Y*hh,.082,.092,b.tone(WOOD,.92))
		for hh in [.22,.6]:
			b.rod(p+Y*(hh-.05),p+Y*(hh+.05),.079,.079,Color("deb676"),7)
		prev=p

func _well():
	var p=WELL
	for i in 13:
		var a=TAU*i/13.
		var dir=Vector3(cos(a),0,sin(a))
		for j in 3:
			var d=dir.rotated(Y,j*.234)
			var q=p+d*(.59 if j==2 else .55)+Y*(.133+j*.246)
			var v=d.cross(Y)*(.167 if j==2 else .145)
			b.beam(q-v,q+v,.233 if j==2 else .19,.216,b.tone(STONE,b.span(.78,1.17)))
	b.rod(p,p+Y*.59,.48,.48,Color("407d7d"),18)
	for s in [-1,1]:
		var a=p+X*s*.53
		b.box(a+Y*.99,Vector3(.123,1.98,.153),DARK)
		b.beam(a+Y*1.48,a-X*s*.32+Y*1.95,.09,.083,WOOD)
	b.box(p+Y*1.89,Vector3(1.43,.135,.16),WOOD)
	b.rod(p+Y*1.62-X*.72,p+Y*1.62+X*.85,.068,.068,WOOD)
	for i in 9:
		b.rod(p+Y*1.62+X*(i*.035-.16),p+Y*1.62+X*(i*.035-.126),.126,.126,b.tone(Color("d7aa67"),1-.13*(i%2)),9)
	b.rod(p+Y*1.62+X*.81,p+Y*1.35+X*.81,.043,.043,DARK)
	b.rod(p+Y*1.35+X*.81,p+Y*1.35+X*1.01,.045,.045,WOOD)
	b.rod(p+Y*1.57,p+Y*1.05,.015,.015,Color("c99d5a"))
	b.rod(p+Y*.78,p+Y*1.065,.134,.184,WOOD,9)
	b.rod(p+Y*.977,p+Y*1.026,.178,.188,Color("573a28"),9)

func _timber():
	_fence(Vector3(-4.65,0,-3.37),Vector3(1.53,0,-3.69),7)
	_fence(Vector3(6.65,0,-3.14),Vector3(7.55,0,2.1),6)
	_fence(Vector3(7.54,0,2.1),Vector3(9.16,0,2.7),2)
	_fence(Vector3(-6.34,0,5.6),Vector3(-2.8,0,6.48),4)
	_fence(Vector3(4.18,0,6.01),Vector3(8.6,0,4.92),5)
	for i in 4:
		var p=Vector3(6.74+b.span(-.25,.36),0,-1.73+i*.83)
		var q=p+Y*b.span(.92,1.24)
		b.rod(p,q,.37,.15,Color("c2873f"),9)
		for j in 22:
			var v=X.rotated(Y,TAU*j/22.)
			b.rod(p+v*.33,q+v*.125,.067,.051,b.tone(Color("dfa747"),b.span(.84,1.12)),4)
		b.rod(p.lerp(q,.68),p.lerp(q,.75),.257,.247,Color("886237"),9)
	# Small path lanterns
	for p in [Vector3(-5.07,0,3.09),Vector3(6.27,0,2.92),Vector3(1.36,0,-3.29)]:
		b.box(p+Y*.1,Vector3(.49,.2,.49),Color("83755c"))
		b.rod(p+Y*.16,p+Y*.69,.14,.109,STONE,6)
		b.box(p+Y*.68,Vector3(.44,.09,.44),Color("736958"))
		b.box(p+Y*.878,Vector3(.31,.37,.31),Color("ffce73"))
		for sx in [-1,1]:
			for sz in [-1,1]:b.box(p+Vector3(sx*.162,.88,sz*.162),Vector3(.039,.36,.039),DARK)
		b.rod(p+Y*1.06,p+Y*1.34,.46,.057,Color("655d4b"),4)
		b.lump(p+Y*1.34,Vector3.ONE*.085,STONE)
