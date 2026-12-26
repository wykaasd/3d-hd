extends Node3D

# Keep each waymarker separate so an orbit can pass behind it without
# affecting the banks, rails, or the sign on the far side of the valley.
const Builder = preload("res://luoxia/masonry.gd")
const WOOD := Color("ab6845")
const BARK := Color("844934")
const STRAW := Color("e2ac62")
const CORD := Color("bc3630")
const BRONZE := Color("cb8d3e")
const UP := Vector3.UP
var land
var b := Builder.new()

func build(ridge):
	land=ridge.terrain
	b.rng.seed=11421
	b.land=land
	b.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_sign(ridge,Vector2(151.64,-120.22),"旧 药 道")
	_sign(ridge,Vector2(170.5,-138.6),"旧 药 道")
	# Leave sightlines across the road and the bottom of the gully.
	land.reserve(Vector2(163.8,-131.6),3.63)
	land.reserve(Vector2(155.1,-137.7),3.87)
	_gully()
	_bend()
	var item:=MeshInstance3D.new()
	item.name="Trail"
	item.mesh=b.st.commit()
	item.material_override=ridge.paint
	add_child(item)
	b=null

func _at(p:Vector2,dy:=0.) -> Vector3:
	return Vector3(p.x,land.surface(p)+dy,p.y)

# Faceted round timber and bindings. Wind the faces toward the outside.
func _rod(a:Vector3,end:Vector3,r:float,s:float,color:Color,n:=9):
	var axis:=a.direction_to(end)
	var x:=axis.cross(UP)
	if x.length_squared()<.0001: x=axis.cross(Vector3.RIGHT)
	x=x.normalized()
	var y:=axis.cross(x)
	var prev:=x
	for j in range(1,n+1):
		var t:=TAU*j/n
		var ray:=x*cos(t)+y*sin(t)
		var shade:=color.darkened(.095 if j%2 else .0)
		b.face(a+prev*r,end+prev*s,end+ray*s,a+ray*r,shade)
		b.face(a,a+prev*r,a+ray*r,a,shade)
		b.face(end,end+ray*s,end+prev*s,end,shade)
		prev=ray

func _stake(p:Vector2,h:float,r:float) -> Vector3:
	var c:=_at(p)
	_rod(c-UP*.22,c+UP*h,r,r*.83,BARK)
	_rod(c+UP*h,c+UP*(h+.013),r*.84,r*.80,STRAW)
	for i in range(3):
		var ring:=c+UP*(h-.11-i*.047)
		_rod(ring,ring+UP*.042,r*.99,r*.99,STRAW.darkened(i*.095))
	return c+UP*(h-.16)

func _sign(ridge,p:Vector2,title:String):
	land.reserve(p,1.16)
	land.reserve(p,.36,true)
	var q:=_at(p)
	_stake(p-Vector2(0,.13),2.29,.143)
	b.box(q+UP*1.79,Vector3(1.96,.65,.13),BARK)
	b.box(q+Vector3(0,1.79,.073),Vector3(1.88,.51,.032),WOOD)
	b.box(q+UP*2.15,Vector3(2.13,.086,.28),Color("3f4242"))
	for side in [-1.,1.]:
		b.box(q+Vector3(.886*side,1.79,.104),Vector3(.041,.54,.036),BRONZE)
		b.box(q+Vector3(0,1.79+side*.25,.103),Vector3(1.844,.036,.036),BRONZE)
		for h in [1.59,1.99]:
			_rod(q+Vector3(.787*side,h,.081),q+Vector3(.787*side,h,.123),.028,.028,BRONZE)
	# A worn red streamer under the eave of each waymarker.
	var tip:=q+Vector3(-.80,1.47,0)
	for d in [-1.,1.]:
		b.beam(tip,tip+Vector3(d*.13,-.52,.08),.09,.024,CORD)
	var marker:=MeshInstance3D.new()
	marker.mesh=b.st.commit()
	marker.mesh.surface_set_material(0,ridge.paint)
	add_child(marker)
	ridge.scenery.append([marker,marker.get_aabb()])
	ridge.sign_at(marker,title,q+Vector3(0,1.78,.112),.0052,Color("ffe6a5"))
	marker.get_child(-1).double_sided=false
	b.st.clear()
	b.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	b.rock(q+Vector3(.3,-.05,.02),.36,.29)
	b.rock(q+Vector3(-.24,-.06,.04),.24,.22)

func _gully():
	var rim:=[Vector2(161.42,-128.5),Vector2(162.66,-127.58),Vector2(163.44,-126.93),
			Vector2(165.3,-126.54),Vector2(166.5,-127.12),Vector2(167.8,-127.48)]
	var last:=Vector3.ZERO
	for i in rim.size():
		var pin:=_stake(rim[i],1.18,.091)
		if i>0: b.beam(last,pin,.128,.108,WOOD)
		last=pin
	for i in 8:
		var p:=Vector2(165.81,-129.21)+Vector2(1,-.7)*(.74*i-1.23)
		var r:=b.rng.randf_range(.31,.79)
		if land.distance[land.index_at(p)] > r+.28:
			b.rock(_at(p,-.13),r,r*1.42)
	# The remaining stump leans over a moss-strewn stone bank.
	var foot:=_at(Vector2(166.58,-130.41),-.06)
	_rod(foot,foot+Vector3(.07,.75,.04),.29,.209,BARK)
	for i in 9:
		var d:=Vector3.RIGHT.rotated(UP,i*TAU/9.)
		var top:=foot+Vector3(.07,.67,.04)+d*.15
		_rod(top,top+UP*b.rng.randf_range(.13,.41)-d*.11,.073,.012,STRAW,5)
	# Split slate at the foot of the high road. Seat the lowest course in
	# the gully floor rather than on the sharply rising face behind it.
	var base:float = land.surface(Vector2(164,-132))-.38
	for i in 10:
		var t:=i*.285-.44
		var p:=Vector3(164+3.18*cos(t),base,-132-3.18*sin(t))
		b.rock(p,b.rng.randf_range(.54,.91),b.rng.randf_range(.92,1.89))
		b.rock(p.lerp(Vector3(164,base,-132),.19),.41,b.rng.randf_range(.62,.94))

func _bend():
	var last:=Vector3.ZERO
	for p in [Vector2(151.8,-132.3),Vector2(153.19,-133.5),Vector2(156.36,-134.55),Vector2(157.92,-135.53)]:
		var pin:=_stake(p,.72,.102)
		if last!=Vector3.ZERO: b.beam(last,pin,.11,.095,WOOD)
		last=pin
	for i in 9:
		var p:=Vector2(151+i*.98,-140.83-i*.32)
		var radius:=b.rng.randf_range(.43,.92)
		if land.distance[land.index_at(p)]>radius+.44:
			b.rock(_at(p,-.14),radius,radius*b.rng.randf_range(1.53,2.84))
