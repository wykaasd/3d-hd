extends RefCounted

# One half-unit grid drives the render mesh, player, trail edges and A*.
# Height is world Y. The last four units of the approach share the town mesh.
const ORIGIN := Vector2(94, -222)
const W := 321
const H := 305
const COUNT := W * H
const SCALE := 2.0
var ground := PackedFloat32Array()
var distance := PackedFloat32Array()
var road_y := PackedFloat32Array()
var material := PackedByteArray()
var deck := PackedFloat32Array()
var holes := PackedByteArray()
var reservations := PackedFloat32Array()
var pools
var mesh: ArrayMesh
var stairs: Array = []
const STEP_RISE := .142
const TREAD_OFFSET := .078

static func point(index: int) -> Vector2:
	return ORIGIN + Vector2(index % W, floori(float(index) / W)) / SCALE

static func index_at(p: Vector2) -> int:
	var v := (p - ORIGIN) * SCALE
	return clampi(roundi(v.y), 0, H - 1) * W + clampi(roundi(v.x), 0, W - 1)

static func sample(field: PackedFloat32Array, p: Vector2) -> float:
	var v := ((p - ORIGIN) * SCALE).clamp(Vector2.ZERO, Vector2(W-1.001,H-1.001))
	var ix := int(v.x)
	var iz := int(v.y)
	var i := iz * W + ix
	var tx := v.x-ix
	return lerpf(lerpf(field[i], field[i+1], tx), lerpf(field[i+W], field[i+W+1], tx), v.y-iz)

func surface(p: Vector2) -> float:
	if p.y >= -74: return 7.19
	if p.x < 94 or p.x > 254 or p.y < -222: return 0
	# Use the top of each slab across its full width. In particular, don't
	# follow the lower meadow where the west path meets the first flight.
	if distance[index_at(p)]<.6:
		for run in stairs:
			if not run.bounds.has_point(p): continue
			var local: Vector2 = p-run.start
			var t: float = local.dot(run.direction)/run.span
			if t>=0. and t<1. and absf(local.cross(run.direction))<run.half:
				return run.tops[floori(t*run.tops.size())]
	return sample(road_y, p)

func elevation(p: Vector2) -> float:
	if p.x < 106 or p.x > 230 or p.y < -205 or p.y > -70: return -1.0
	var i := index_at(p)
	if distance[i] > 0.4 or holes[i] != 0: return -1.0
	var inset := 0.36 if deck[i] > 0 else 0.04
	if sample(distance,p) > -inset: return -1.0
	return surface(p)

func plantable(p: Vector2, margin: float) -> bool:
	var i := index_at(p)
	if distance[i] < margin or reservations[i] < margin or deck[i] > 0: return false
	if margin > 0.55:
		# Keep the lodge visible across the ravine when the mist lifts.
		if Geometry2D.get_closest_point_to_segment(p,Vector2(161,-169),Vector2(139,-193)).distance_squared_to(p) < 33: return false
		if absf(p.x-134)<5 and p.y < -130 and p.y > -145: return false
	return true

func reserve(p: Vector2, radius: float, solid := false):
	var c := (p-ORIGIN)*SCALE
	var r := ceili((radius+3.5)*SCALE)
	for y in range(maxi(0,int(c.y)-r),mini(H,int(c.y)+r+1)):
		for x in range(maxi(0,int(c.x)-r),mini(W,int(c.x)+r+1)):
			var i := y*W+x
			var d := point(i).distance_to(p)-radius
			reservations[i] = minf(d,reservations[i])
			if solid and d <= 0.0: holes[i]=1

# The hall rests on a level shelf. Its rear abuts a much higher switchback,
# so the feathering must never change the height of another walkable road.
func school_terrace(layout: Dictionary):
	var center := Vector2(layout.center[0],layout.center[1])
	var extent := Vector2(layout.size[0],layout.size[1])*.5
	var rim := extent+Vector2(5,5)
	var corner := index_at(center-rim)
	for y in roundi(2*rim.y*SCALE)+1:
		for x in roundi(2*rim.x*SCALE)+1:
			var i := corner+y*W+x
			var offset := point(i)-center
			var edge := offset.abs()-extent
			var gap := maxf(edge.x,edge.y)
			reservations[i]=minf(reservations[i],gap-.65)
			if gap<=0.:
				var dx := absf(offset.x)
				# Practice floor, the recessed porch by the wooden roll, and the gate.
				var room := maxf(dx-7.4,absf(offset.y)-5.2)
				var porch := maxf(dx-5.16,absf(offset.y-5.6)-1.57)
				var gate := maxf(dx-1.9,6.-offset.y)
				distance[i]=minf(room,minf(porch,gate))
				material[i]=1
				ground[i]=layout.height
			elif gap<4.8:
				var fade := smoothstep(.0,4.8,gap)
				var weight := smoothstep(.0,1.25,distance[i])
				ground[i]=lerpf(ground[i],layout.height,(1.-fade)*weight)
			# Carry the gate's ramp out to both kerbs of the meeting road.
			if offset.y>extent.y and offset.y<extent.y+4.5 and absf(offset.x)<4.1:
				var path := 1.-smoothstep(1.8,4.1,absf(offset.x))
				var drop := clampf((offset.y-extent.y)/4.5,0.,1.)
				var approach:float = layout.height-drop*(1.79-.14*offset.x)
				ground[i]=lerpf(ground[i],approach,path*(1.-smoothstep(.7,1.,drop)))

func build(data: Dictionary):
	pools = data.pools
	for buffer in [ground,distance,road_y,material,deck,holes,reservations]:
		buffer.resize(COUNT)
	distance.fill(99)
	reservations.fill(99)
	# Flat terraces with a fairly broad feather into the enclosing hill.
	for plot in data.plazas:
		var center := Vector2(plot[0],plot[1])
		stamp(center,center,plot[3],plot[3],plot[2],2 if plot.size()>4 and plot[4]=="dirt" else 1)
	for route in data.routes:
		var kind := 2 if route.kind=="dirt" else 1
		if route.kind=="arch": kind=3
		if route.kind=="wood": kind=4
		for j in range(1,route.points.size()):
			var a = route.points[j-1]
			var b = route.points[j]
			stamp(Vector2(a[0],a[1]),Vector2(b[0],b[1]),a[2],b[2],route.width*0.5,kind)
	stamp(Vector2(210,-160),Vector2(210,-165),28.5,28.5,1.45,4)
	for i in COUNT:
		var p := point(i)
		var h := ridge_height(p)
		var d := distance[i]
		if deck[i] == 0:
			h = lerpf(road_y[i],h,smoothstep(.42,7.5,d))
		else:
			h = minf(h,road_y[i]-.14)
		for pool in pools:
			var uv := (p-Vector2(pool[0],pool[1])) / Vector2(pool[2],pool[3])
			if uv.length_squared()>2.25: continue
			var shore := uv.length()+.03*sin(p.x*1.03+p.y*.56)+.02*sin(p.y*1.7)
			reservations[i]=minf(reservations[i],(shore-1.02)*pool[3])
			var cut := 1.0-smoothstep(.88,1.14,shore)
			if deck[i] == 0: cut*=smoothstep(.08,1.75,d)
			h = lerpf(h,pool[4]-1.5+minf(shore,1.0),cut)
		# The cliff and the flat stone bed beneath the mountain lodge.
		var rise := 1.0-smoothstep(2.2,7.8,absf(p.x-134))
		h = lerpf(h,26.4+sin(p.x*1.3)*.5,rise*smoothstep(139,142,-p.y)*(1.0-smoothstep(143,150,-p.y)))
		var pad := (p-Vector2(139,-193)).abs()-Vector2(5.2,3.6)
		h = lerpf(43,h,smoothstep(.0,4.3,maxf(pad.x,pad.y)))
		if p.y>=-74: h=lerpf(-1.4,.19+7.*smoothstep(99.,128.,p.x),smoothstep(98.,99.,p.x))
		ground[i]=h
	school_terrace(data.school)
	preload("res://tangmen/terraces.gd").prepare(self)
	grade_landing(data)
	# Interpolate from the last plank to the bank over a full grid cell.
	for i in COUNT:
		if deck[i] > 0: continue
		road_y[i]=ground[i]
		if point(i).distance_squared_to(Vector2(148,-99))<2.12*2.12: road_y[i]=9.68
	make_mesh()
	for route in data.routes:
		if route.kind!="steps": continue
		for i in range(1,route.points.size()):
			var a = route.points[i-1]
			var b = route.points[i]
			var start := Vector2(a[0],a[1])
			var end := Vector2(b[0],b[1])
			var count:=maxi(1,roundi((b[2]-a[2])/STEP_RISE))
			var tops:=PackedFloat32Array()
			for j in count:
				tops.append(sample(road_y,start.lerp(end,(j+.5)/count))+TREAD_OFFSET)
			stairs.append({"start":start,"direction":start.direction_to(end),"span":start.distance_to(end),
				"bounds":Rect2(start,end-start).abs().grow(route.width*.5),"half":route.width*.5,"tops":tops})

# At the first bend a diagonal shortcut leaves the bottom two treads
# sideways. Bring the adjoining dirt up to the nosing with an earthen
# shoulder, keeping the stair top, ground mesh and sample() in agreement.
func grade_landing(data) -> void:
	for route in data.routes:
		if route.kind!="steps" or route.points[0][0]!=163:continue
		var a:=Vector2(route.points[0][0],route.points[0][1])
		var b:=Vector2(route.points[1][0],route.points[1][1])
		var d:=a.direction_to(b)
		var origin:=index_at(a)
		for j in range(-11,12):
			for k in range(-11,12):
				var i:int=origin+j*W+k
				var s:=point(i)-a
				var along:=s.dot(d)
				var across:float=-d.cross(s)
				if across<1. or across>3.9 or along<0. or along>4.:continue
				var ramp:=sample(ground,a+d*along)
				var feather:=smoothstep(.98,1.9,across)*(1.-smoothstep(2.23,3.9,across))
				feather*=smoothstep(0.,.94,along)*(1.-smoothstep(2.34,4.,along))
				ground[i]=lerpf(ground[i],maxf(ground[i],ramp),feather)

# Distances are signed relative to the outside of each corridor. At junctions
# blend the two grades before taking their union to avoid a vertical seam.
func stamp(a: Vector2,b: Vector2,lo: float,hi: float,r: float,kind: int):
	var pad := Vector2.ONE*(r+8)
	var low := ((a.min(b)-pad-ORIGIN)*SCALE).floor().max(Vector2.ZERO)
	var high := ((a.max(b)+pad-ORIGIN)*SCALE).ceil().min(Vector2(W-1,H-1))
	var ab := b-a
	var inv := 1.0/maxf(.0001,ab.length_squared())
	for y in range(int(low.y),int(high.y)+1):
		for x in range(int(low.x),int(high.x)+1):
			var i := y*W+x
			var v := point(i)-a
			var t := v.dot(ab)*inv
			var f := clampf(t,0,1)
			var d := (v-ab*f).length()-r
			var alt := lerpf(lo,hi,f)
			if kind>=3:
				if t<0 or t>1 or d>.25: continue
				if b.y==-165: d=maxf(d,-(1-f)*ab.length()-.5)
				if kind==3: alt+=1.36*4*f*(1-f)
				deck[i]=alt
				distance[i]=d
				material[i]=kind
				road_y[i]=alt
				continue
			if deck[i]>0: continue
			var prev := distance[i]
			if d>prev+1.3: continue
			road_y[i]=lerpf(road_y[i],alt,smoothstep(-1.3,1.3,prev-d))
			if d<prev:
				distance[i]=d
				material[i]=kind

func ridge_height(p: Vector2) -> float:
	var x := p.x
	var n := -p.y
	var rise := smoothstep(80,201,n)
	var relief := sin(x*.154+n*.048)*cos(n*.143)+.48*cos(x*.32-n*.26)+.18*sin(n*.65+x*.46)
	var h := 7.19+35.8*rise+(.75+rise*4.6)*relief
	h += smoothstep(117,165,n)*clampf((170-x)*.15,-6.8,5.3)
	h += 7*smoothstep(122,148,n)*smoothstep(202,221,x)
	h -= (1-smoothstep(3,19,p.distance_to(Vector2(152,-181))))*16
	h -= (1-smoothstep(4,14,p.distance_to(Vector2(207,-170))))*9
	h += 4.5*smoothstep(183,205,n)*(sin(x*.19)+1)
	# Beyond the lodge the crest drops away, leaving a view of the far hills.
	h -= smoothstep(192.,211.,n)*14.2*(1.-smoothstep(5.,23.,absf(x-130.)))
	h = lerpf(7.19,h,smoothstep(74,83,n))
	# Overlap the dropped edge of the existing background mesh.
	var edge := minf(minf(x-94,254-x),222-n)
	var lip := 2.3*sin(x*.26+n*.14)+3.4*cos(n*.21-x*.04)
	var outer := 6.27+smoothstep(74.,118.,n)*(14.+relief*3.3)
	var ridge := lerpf(minf(outer, h),h,smoothstep(1,24,edge+lip))
	# Continue the western river past the north wall without raising the bed.
	return lerpf(-1.4,ridge,smoothstep(0.,6.,edge)*smoothstep(97.,102.,x))

func make_mesh():
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var attr := PackedVector2Array()
	var indices := PackedInt32Array()
	var rows := H-8
	vertices.resize(W*rows)
	normals.resize(W*rows)
	attr.resize(W*rows)
	indices.resize((rows-1)*(W-1)*6)
	var j := 0
	for i in W*rows:
		var p := point(i)
		var col := i%W
		vertices[i]=Vector3(p.x,ground[i],p.y)
		var across := ground[i-1 if col>0 else i]-ground[i+1 if col<W-1 else i]
		var up := ground[maxi(0,i-W)]-ground[i+W]
		normals[i]=Vector3(across,1,up).normalized()
		attr[i]=Vector2(clampf(distance[i],-3,6),1.0 if material[i]==2 else 0.0)
		if col==W-1 or i>=W*(rows-1): continue
		indices[j]=i
		indices[j+1]=i+1
		indices[j+2]=i+W
		indices[j+3]=i+W
		indices[j+4]=i+1
		indices[j+5]=i+W+1
		j+=6
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=attr
	arrays[Mesh.ARRAY_INDEX]=indices
	mesh=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
