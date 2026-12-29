extends RefCounted
## The collision outlines are part of the art survey. Positions never refer
## to dialogue indices. A fine grid is built only when choosing a destination.
const SIZE=3.
const PERSONAL_SPACE=19.96
var storey=0
var plan={}
var bounds=Rect2(-98,-48,196,148)
var solids=[]
var course=[]
var baked=null
var visit=null
var last=Vector2.INF

func load_plan(data,k):
	plan=data
	storey=k
	bounds=[Rect2(-98,-48,196,148),Rect2(-94,-64,188,138),Rect2(-100,-66,200,140)][k]
	solids.clear()
	for row in plan.get("blocks",[]):
		var corner=Vector2(row[0],row[1])
		solids.append(Rect2(corner,Vector2(row[2],row[3])-corner).abs())
	if plan.has("bay_rect"):
		# A single adjoining room can open off either side, or to the south.
		# Include the shared threshold when clipping both the direct path and
		# the grid. The two excluded corners remain solid even for long clicks.
		var row=plan.bay_rect
		var bay=Rect2(row[0],row[1],row[2]-row[0],row[3]-row[1])
		var hall=bounds
		bounds=hall.merge(bay)
		if bay.end.y>hall.end.y:
			var gap=bay.end.y-hall.end.y+1.
			solids.append(Rect2(hall.position.x-1.,hall.end.y,bay.position.x-hall.position.x+1.,gap))
			solids.append(Rect2(bay.end.x,hall.end.y,hall.end.x-bay.end.x+1.,gap))
		else:
			var left=hall.end.x if bay.end.x>hall.end.x else bay.position.x-1.
			var width=bay.end.x-left+1. if left>0. else hall.position.x-left
			solids.append(Rect2(left,hall.position.y-1.,width,bay.position.y-hall.position.y+1.))
			solids.append(Rect2(left,bay.end.y,width,hall.end.y-bay.end.y+1.))
	course.clear()
	last=Vector2.INF
	baked=null
	visit=null

func within(p):
	return p.clamp(bounds.position,bounds.end)

func clear(p,other=null):
	if within(p)!=p:return false
	if other!=null and p.distance_squared_to(other)<PERSONAL_SPACE*PERSONAL_SPACE:return false
	for block in solids:
		if block.has_point(p):return false
	return true

func safe(p,other=null):
	var at=within(p)
	if clear(at,other):return at
	var best=Vector2(0.,60.)
	var d=INF
	for i in range(2,124,2):
		for k in 24:
			var q=within(at+Vector2.from_angle(TAU*k/24.)*i)
			if clear(q,other) and q.distance_squared_to(at)<d:
				best=q
				d=q.distance_squared_to(at)
		if d<INF:break
	return best

func segment(a,b,other):
	if within(a)!=a or within(b)!=b:return false
	if other!=null and Geometry2D.get_closest_point_to_segment(other,a,b).distance_to(other)<PERSONAL_SPACE:return false
	var u=b-a
	for block in solids:
		var lo=0.
		var hi=1.
		for axis in 2:
			if u[axis]==0.:
				if a[axis]<block.position[axis] or a[axis]>=block.end[axis]:hi=-1.
			else:
				var t=(block.position[axis]-a[axis])/u[axis]
				var s=(block.end[axis]-a[axis])/u[axis]
				lo=maxf(lo,minf(t,s))
				hi=minf(hi,maxf(t,s))
		# Rect2.has_point includes the left/top and excludes the right/bottom.
		if hi>lo or (hi==lo and block.has_point(a+u*lo)):return false
	return true

func grid_id(p):
	return Vector2i(((p-bounds.position)/SIZE).round())

func route(p,end,other):
	visit=safe(end,other)
	last=end
	course.clear()
	if segment(p,visit,other):
		course.append(visit)
		return
	baked=AStarGrid2D.new()
	baked.region=Rect2i(Vector2i.ZERO,Vector2i(bounds.size/SIZE)+Vector2i.ONE)
	baked.cell_size=Vector2.ONE*SIZE
	baked.offset=bounds.position
	baked.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	baked.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	baked.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	baked.update()
	# A thin partition can lie entirely between samples. Cover at least one
	# grid point across its thickness without enlarging normal furniture.
	var barriers=[]
	for block:Rect2 in solids:
		var size:=block.size.max(Vector2.ONE*SIZE)
		barriers.append(Rect2(block.get_center()-size*.5,size))
	for x in baked.region.size.x:
		for y in baked.region.size.y:
			var id=Vector2i(x,y)
			var q=baked.get_point_position(id)
			if other!=null and q.distance_squared_to(other)<PERSONAL_SPACE*PERSONAL_SPACE+SIZE*SIZE*.5:
				baked.set_point_solid(id,true)
				continue
			for block in barriers:
				if block.has_point(q):
					baked.set_point_solid(id,true)
					break
	var start=nearest(p,other)
	var finish=nearest(visit,other)
	if start.x<0 or finish.x<0:return
	var path=Array(baked.get_point_path(start,finish))
	if path.is_empty():return
	path.append(visit)
	var prev=p
	var i=0
	while i<path.size():
		var j=path.size()-1
		while j>=i and not segment(prev,path[j],other):j-=1
		if j<i:
			course.clear()
			return
		course.append(path[j])
		prev=path[j]
		i=j+1

func nearest(p,other):
	var at=grid_id(p)
	for radius in 6:
		var choice=Vector2i(-1,-1)
		var distance=INF
		for dx in range(-radius,radius+1):
			for dy in range(-radius,radius+1):
				var node=at+Vector2i(dx,dy)
				if not baked.is_in_boundsv(node) or baked.is_point_solid(node):continue
				var q=baked.get_point_position(node)
				if q.distance_to(p)<distance and segment(p,q,other):
					distance=q.distance_to(p)
					choice=node
		if choice.x>=0:return choice
	return Vector2i(-1,-1)

func advance(p,speed):
	while course.size()>0:
		var q=p.move_toward(course[0],speed)
		speed-=q.distance_to(p)
		p=q
		if p.distance_to(course[0])>.001:break
		course.pop_front()
	return p

func slide(p,delta,other):
	var n=maxi(1,ceili(delta.length()/2.))
	var amount=delta/n
	for j in n:
		var q=within(p+amount)
		if segment(p,q,other):p=q
		elif segment(p,Vector2(q.x,p.y),other):p.x=q.x
		elif segment(p,Vector2(p.x,q.y),other):p.y=q.y
	return p
