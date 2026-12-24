extends RefCounted

# Assemble small pieces into a single vertex-painted mesh. All heights in the
# route file refer to the top of the walkable surface.
const UP = Vector3.UP
const DARK = Color("573825")
const CEDAR = Color("894b2e")
const IRON = Color("39494a")
const STONE = Color("978e79")
const RIM = Color("cab994")
const ROCK = Color("666459")
var st := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var land

func build(ground, data: Dictionary) -> Mesh:
	land=ground
	rng.seed=45169
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for route in data.routes:
		if not route.kind in ["steps","wood","arch"]: continue
		for i in range(1,route.points.size()):
			var a = route.points[i-1]
			var b = route.points[i]
			var start := Vector3(a[0],a[2],a[1])
			var end := Vector3(b[0],b[2],b[1])
			if route.kind=="steps":
				stairs(start,end,route.width)
			else:
				bridge(start,end,route.width,route.kind=="arch")
	bridge(Vector3(210,28.5,-160),Vector3(210,28.5,-165),2.9,false,true)
	bridge(Vector3(210,28.5,-179),Vector3(210,28.5,-174),2.9,false,true)
	box(Vector3(211.31,29.15,-160.85),Vector3(.147,1.85,.147),DARK)
	box(Vector3(211.31,29.68,-160.85),Vector3(1.25,.49,.1),CEDAR)
	box(Vector3(211.31,29.94,-160.85),Vector3(1.36,.092,.19),DARK)
	for x in [207.8,211.3]:
		beam(Vector3(x,20,-169),Vector3(x+.81,25,-169.42),.32,.34,DARK)
	# At the lookout the railing opens toward the final stairs.
	for i in range(8):
		var a := 3.35+i*.34
		var b := a+.34
		var start := Vector3(161+5.52*cos(a),35.8,-169+5.52*sin(a))
		var end := Vector3(161+5.52*cos(b),35.8,-169+5.52*sin(b))
		rail(start,end,true,true)
	# The lodge foundation keys into the cliff behind the terrace.
	box(Vector3(139,42.48,-193),Vector3(9.3,1.04,6.9),ROCK)
	# Broken rock faces flank the steps and the waterfall.
	for group in [[128,-141,4.1,8.1],[139,-141,3.6,8.8],[133,-143,3.2,9.5],[121,-139,2.5,4.3],
			[132,-117,3.5,3.1],[134,-179,2.6,3.7],
			[150,-189,3.1,4.3],[117,-185,3.8,5.2],[199,-166,3.1,6.9],[223,-157,3.4,5.1]]:
		for i in 9:
			var p := Vector2(group[0],group[1])+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(.2,group[2])
			var radius: float = group[2]*rng.randf_range(.32,.87)
			if land.distance[land.index_at(p)] < radius+.45: continue
			if p.y < -175 and p.x>136 and p.x<156: continue
			var base: float = land.surface(p)
			if group[1] in [-141,-143]:
				base=16.1
				if absf(p.x-134)<2. and p.y > -141: continue
			rock(Vector3(p.x,base-.6,p.y),radius,group[3]*rng.randf_range(.59,1.18))
	for pool in data.pools:
		for i in 85:
			var angle := rng.randf()*TAU
			var p := Vector2(pool[0],pool[1])+Vector2(cos(angle)*pool[2],sin(angle)*pool[3])*rng.randf_range(.89,1.05)
			var r := rng.randf_range(.23,1.2)
			if land.distance[land.index_at(p)]<r+.4: continue
			rock(Vector3(p.x,pool[4]-.52,p.y),r,.54+r*rng.randf_range(.19,.95))
	for route in data.routes:
		if route.kind in ["wood","arch"]: continue
		for j in range(1,route.points.size()):
			var a=route.points[j-1]
			var b=route.points[j]
			var start := Vector2(a[0],a[1])
			var end := Vector2(b[0],b[1])
			for i in int(start.distance_to(end)*1.3):
				var r := rng.randf_range(.14,1.13)
				var p: Vector2 = start.lerp(end,rng.randf())+start.direction_to(end).orthogonal()*(1 if i%2 else -1)*(route.width*.5+r+rng.randf_range(.0,1.43))
				if p.y>-75 or not land.plantable(p,r*.68): continue
				rock(Vector3(p.x,land.surface(p)-r*.46,p.y),r,r*rng.randf_range(.55,1.72))
	return st.commit()

func face(a: Vector3,b: Vector3,c: Vector3,d: Vector3,tint: Color):
	st.set_normal((c-a).cross(b-a).normalized())
	st.set_color(tint.srgb_to_linear())
	for v in [a,b,c,a,c,d]: st.add_vertex(v)

func box(center: Vector3,size: Vector3,tint: Color,axis := Vector3.BACK):
	var right := UP.cross(axis).normalized()
	if right.length_squared()<.5: right = Vector3.RIGHT
	var x := right*(size.x*.5)
	var y := axis.cross(right)*(size.y*.5)
	var z := axis*(size.z*.5)
	var a := center-x-z
	var b := center+x-z
	var c := center+x+z
	var d := center-x+z
	face(a+y,b+y,c+y,d+y,tint)
	face(a-y,d-y,c-y,b-y,tint)
	face(a-y,b-y,b+y,a+y,tint)
	face(b-y,c-y,c+y,b+y,tint)
	face(c-y,d-y,d+y,c+y,tint)
	face(d-y,a-y,a+y,d+y,tint)

func beam(a: Vector3,b: Vector3,width: float,depth: float,tint: Color):
	box((a+b)*.5,Vector3(width,depth,a.distance_to(b)+.012),tint,a.direction_to(b))

func stairs(a: Vector3,b: Vector3,width: float):
	var side := UP.cross(b-a).normalized()
	var dir := side.cross(UP)
	var count := maxi(1,roundi((b.y-a.y)/land.STEP_RISE))
	var step := (b-a)/count
	var tread := step.dot(dir)
	for i in count:
		var mid := a+step*(i+.5)
		mid.y=land.surface(Vector2(mid.x,mid.z))-land.TREAD_OFFSET
		var div := rng.randf_range(-.31,.31)*width
		for s in [-1.,1.]:
			var w: float = width*.5-div*s
			var center: Vector3 = mid+side*(div+w*.5*s)
			box(center-UP*.092,Vector3(w-.012,.34,tread+.004),STONE.lightened(rng.randf_range(.0,.26)),dir)
			box(center+UP*.043-dir*(tread*.46),Vector3(w-.008,.045,.062),RIM,dir)
		if i%4==0:
			for sign_x in [-1.,1.]:
				var offset: Vector3 = side*sign_x*width*.49
				beam(a+step*i+offset,b - step*maxi(0,count-i-4)+offset,.25,.32,ROCK)

func rail(a: Vector3,b: Vector3,stone: bool,last: bool):
	var post := STONE if stone else DARK
	var cap := RIM if stone else CEDAR.lightened(.23)
	for p in [a,b] if last else [a]:
		box(p+UP*.46,Vector3(.19,1.22,.19),post)
		box(p+UP*1.05,Vector3(.25,.09,.25),cap)
		box(p+UP*.2,Vector3(.235,.4,.235),post)
		box(p+UP*.96,Vector3(.2,.087,.2),IRON)
		if stone:
			box(p+UP*1.14,Vector3(.149,.154,.149),RIM)
	for h in [.31,.86]:
		beam(a+UP*h,b+UP*h,.12,.12,cap if h>.8 else post)
	for i in range(1,4):
		var p := a.lerp(b,i*.25)
		box(p+UP*.59,Vector3(.072,.54,.072),post)

func rise(t: float,arch: bool) -> float:
	return 1.36*4*t*(1-t) if arch else 0.0

func bridge(a: Vector3,b: Vector3,width: float,arch: bool,broken := false):
	var dir := a.direction_to(b)
	var side := UP.cross(dir)
	var span := a.distance_to(b)
	var count := roundi(span/(.53 if arch else .31))
	for i in count:
		var t := (i+.5)/count
		var mid := a.lerp(b,t)+UP*rise(t,arch)
		var fwd := (dir+UP*((5.44-10.88*t)/span if arch else 0.)).normalized()
		var offset := side*rng.randf_range(-.04,.04)
		if broken and i>=count-2:
			for s in [-1.,1.]:
				beam(mid+side*s*.76-dir*.22-UP*.1,mid+side*s*.76+dir*rng.randf_range(.1,.87)-UP*.24,.99,.14,DARK)
			continue
		var color := STONE.lightened(rng.randf_range(.1,.27)) if arch else CEDAR.lightened(rng.randf_range(.02,.23))
		box(mid+offset-UP*.098,Vector3(width+.1,.196,span/count/fwd.dot(dir)-.013),color,fwd)
		if not arch:
			for s in [-1.,1.]:
				box(mid+side*s*width*.38,Vector3(.053,.017,.053),IRON)
	var pillars := roundi(span/1.85)
	for s in [-1.,1.]:
		var lateral: Vector3 = side*s*(width*.5-.105)
		for i in pillars:
			var t := float(i)/pillars
			var u := float(i+1)/pillars
			var start := a.lerp(b,t)+lateral+UP*rise(t,arch)
			var end := a.lerp(b,u)+lateral+UP*rise(u,arch)
			if not broken or i!=pillars-1: rail(start,end,arch,i==pillars-1 or (broken and i==pillars-2))
			if arch:
				beam(start-UP*.26,end-UP*.26,.36,.53,STONE)
				var ha := .57+2.5*pow(absf(t*2-1),3)
				var hb := .57+2.5*pow(absf(u*2-1),3)
				beam(start-UP*ha,end-UP*hb,.42,.28,RIM)
				face(start-UP*.13,end-UP*.13,end-UP*hb,start-UP*ha,ROCK)
			else:
				beam(start-UP*.31,end-UP*.31,.29,.3,DARK)
				if i%2==0:
					box(start-UP*4.6,Vector3(.32,9.15,.32),DARK)
					beam(start-UP*2.1,end-UP*.36,.22,.22,CEDAR)
					beam(start-UP*.77,start-lateral*2-UP*.77,.21,.21,DARK)

func rock(p: Vector3,r: float,h: float):
	var base: Array[Vector3]=[]
	var mid: Array[Vector3]=[]
	var top: Array[Vector3]=[]
	var n := rng.randi_range(5,8)
	var angle := rng.randf()*TAU
	var col := ROCK.lerp(Color("ae9979"),rng.randf_range(.0,.66))
	var shear := Vector3(rng.randf_range(-.28,.28),0,rng.randf_range(-.28,.28))*r
	for i in n:
		var ray := Vector3(cos(angle+i*TAU/n),0,.73*sin(angle+i*TAU/n))*r*rng.randf_range(.75,1.19)
		var foot := p+ray-UP*r*.85
		foot.y=minf(foot.y,land.surface(Vector2(foot.x,foot.z))-.42)
		base.append(foot)
		mid.append(p+ray*.93+UP*h*rng.randf_range(.3,.73)+shear*.65)
		top.append(p+ray*rng.randf_range(.39,.85)+UP*h*rng.randf_range(.82,1.04)+shear)
	for i in n:
		face(base[i],mid[i],mid[i-1],base[i-1],col.darkened(.13))
		face(mid[i],top[i],top[i-1],mid[i-1],col)
		face(top[i-1],top[i],p+UP*h+shear,p+UP*h+shear,col.lerp(Color("7a8045"),rng.randf_range(.04,.58)))
