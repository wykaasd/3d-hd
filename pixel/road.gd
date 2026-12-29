extends RefCounted
# Positions are on the native pixel grid. Every accepted shortcut and manual step
# is checked against the same mask as the A* grid.
const SPAN=6
const FOOT_GAP=16.
var image:Image
var original_mask:Image
var grid=AStarGrid2D.new()
var bounds:Vector2

func load_mask(tex,footprints:Array=[]):
	image=tex.get_image()
	if image.is_compressed():image.decompress()
	original_mask=image
	if not footprints.is_empty():
		# Only red carries walkability. Keep the pre-overlay mask so a save
		# from the flat map or an older version can be recovered safely.
		image.convert(Image.FORMAT_R8)
		image=image.duplicate()
		for box in footprints:
			var area:=Rect2i(box[0],box[1],box[2]-box[0],box[3]-box[1])
			image.fill_rect(area,Color.BLACK)
	bounds=Vector2(image.get_size())
	grid.region=Rect2i(0,0,ceili(bounds.x/SPAN),ceili(bounds.y/SPAN))
	grid.cell_size=Vector2(SPAN,SPAN)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()
	for y in grid.region.size.y:
		for x in grid.region.size.x:
			if not free_at(Vector2(x*SPAN,y*SPAN)):grid.set_point_solid(Vector2i(x,y))

func free_at(p:Vector2)->bool:
	var x=roundi(p.x)
	var y=roundi(p.y)
	return x>=0 and y>=0 and x<image.get_width() and y<image.get_height() and image.get_pixel(x,y).r>.55

func restorable(p:Vector2)->bool:
	if free_at(p):return true
	var q:=Vector2i(p.round())
	return Rect2i(Vector2i.ZERO,original_mask.get_size()).has_point(q) and original_mask.get_pixelv(q).r>.55 and safe(p)!=null

func line(a:Vector2,b:Vector2,people:PackedVector2Array=[])->bool:
	for person in people:
		if Geometry2D.get_closest_point_to_segment(person,a,b).distance_squared_to(person)<FOOT_GAP*FOOT_GAP:
			return false
	# Traverse the mask at pixel boundaries, independent of frame rate. Sampling
	# once per unit length can skip a clipped corner that a shorter step hits.
	var x=roundi(a.x)
	var y=roundi(a.y)
	var end_x=roundi(b.x)
	var end_y=roundi(b.y)
	if not free_at(a) or not free_at(b):return false
	var sx=signi(end_x-x)
	var sy=signi(end_y-y)
	var dx=absf(b.x-a.x)
	var dy=absf(b.y-a.y)
	var tx=(.5+sx*(x-a.x))*dy
	var ty=(.5+sy*(y-a.y))*dx
	while x!=end_x or y!=end_y:
		if y==end_y or (x!=end_x and tx<ty):
			x+=sx
			tx+=dy
		elif x==end_x or ty<tx:
			y+=sy
			ty+=dx
		else:
			if image.get_pixel(x+sx,y).r<=.55 or image.get_pixel(x,y+sy).r<=.55:return false
			x+=sx
			y+=sy
			tx+=dy
			ty+=dx
		if image.get_pixel(x,y).r<=.55:return false
	return true

func cell(p:Vector2,limit=14,people:PackedVector2Array=[],visible=false):
	var q=Vector2i((p/SPAN).round())
	for i in range(limit):
		var best=null
		var dist=INF
		for x in range(-i,i+1):
			for y in range(-i,i+1):
				if maxi(absi(x),absi(y))!=i:continue
				var g=q+Vector2i(x,y)
				if not grid.is_in_boundsv(g) or grid.is_point_solid(g):continue
				if visible and not line(p,Vector2(g*SPAN),people):continue
				var d=Vector2(g*SPAN).distance_squared_to(p)
				if d<dist:
					best=g
					dist=d
		if best!=null:return best
	return null

func safe(p):
	if free_at(p):return p
	var c=cell(p)
	return null if c==null else Vector2(c*SPAN)

func landing(p:Vector2,people:PackedVector2Array)->Vector2:
	# A new story actor or a restored save may occupy the player's old spot.
	if line(p,p,people):return p
	for radius in range(2,65,2):
		for i in 16:
			var q:=p+Vector2.from_angle(i*TAU/16.)*radius
			if line(q,q,people) and line(p,q):return q
	return p

func route(from:Vector2,goal:Vector2,people:PackedVector2Array=[]):
	var to=safe(goal)
	if to==null:return []
	if not people.is_empty():to=landing(to,people)
	if line(from,to,people):return [to]
	# Borrow this mask's lattice for one synchronous query. Reserve an extra
	# half diagonal in squared distance so even an edge grazing a foot is safe.
	var reserved:Array[Vector2i]=[]
	for person in people:
		var center:=Vector2i((person/SPAN).round())
		var radius:=ceili(FOOT_GAP/SPAN)
		for y in range(center.y-radius,center.y+radius+1):
			for x in range(center.x-radius,center.x+radius+1):
				var id:=Vector2i(x,y)
				if not grid.is_in_boundsv(id) or grid.is_point_solid(id):continue
				if Vector2(id*SPAN).distance_squared_to(person)<FOOT_GAP*FOOT_GAP+SPAN*SPAN*.5:
					reserved.append(id)
					grid.set_point_solid(id)
	var path=detour(from,to,people)
	for id in reserved:grid.set_point_solid(id,false)
	return path

func detour(from:Vector2,to:Vector2,people:PackedVector2Array):
	var a=cell(from,5,people,true)
	var b=cell(to,14,people,true)
	if a==null or b==null:return []
	var waypoints=grid.get_point_path(a,b)
	if waypoints.is_empty():return []
	var path=[]
	var prev=from
	waypoints.append(to)
	for i in range(1,waypoints.size()):
		if line(prev,waypoints[i],people):continue
		if not line(prev,waypoints[i-1],people):return []
		path.append(waypoints[i-1])
		prev=waypoints[i-1]
	if not line(prev,to,people):return []
	path.append(to)
	return path
