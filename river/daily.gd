extends RefCounted
## Routes are in the same walkable space as the player, including stairs.
## A selected speaker pauses at their current point for an incoming visitor.
# Day job, day exchange, evening destination, working pose, evening pose.
const STOPS=[
	[1559,179,1604,179,1582,163,4,4],[1476,397,1432,463,1503,413,4,5],
	[1548,320,1662,428,1735,382,2,5],[2004,184,2055,173,2040,159,4,5],
	[1998,348,2056,417,1899,379,4,4],[2046,582,2006,619,2151,580,2,5],
	[2486,177,2530,188,2492,159,4,5],[2356,374,2444,361,2371,585,4,5],
	[2509,337,2637,376,2473,345,4,0],[1654,615,1569,650,1522,618,4,5],
	[1615,392,1510,635,1510,817,2,0],[1960,942,1816,963,1978,952,4,5],
	[283,1403,379,1390,186,1343,4,5],[486,1202,379,1177,441,1213,4,4],
	[392,1920,448,1841,339,1741,0,5],[1159,1324,1208,1366,1121,1346,2,5],
	[1196,1334,1212,1389,1244,1312,4,4],[985,1890,1068,1806,915,1856,4,5],
	[1665,1385,1804,1402,1846,1344,4,5],[2113,1342,1884,1397,2162,1374,4,0],
	[1935,1805,1849,1825,2018,1862,2,5],[2565,1323,2497,1302,2580,1383,4,5],
	[2447,1533,2588,1545,2521,1497,4,4],[2618,1913,2522,1872,2492,1942,4,5]]
var g
var st
var starts=[]
var spots=[]
var walks=[]
var rests=[]
var turns=[]
var phases=[]
var faces=[]
var actions=[]
var dark=false
var night_turn=false
var halted=[]
var ready=false

func setup(game,street):
	g=game
	st=street
	var road=g.paths[2]
	for i in STOPS.size():
		var home=st.rows[i][2]
		starts.append(home)
		var pts=[home]
		var row=STOPS[i]
		for k in 3:
			var aim=Vector2(row[k*2],row[k*2+1])
			var pt=road.safe(aim)
			if pt==null:pt=home
			for j in range(29):
				var at=pt+Vector2.from_angle(j*2.4)*sqrt(j)*4.
				if not road.free_at(at):continue
				if g.houses.doors.any(func(d):return at.distance_to(d[0])<34.):continue
				if st.DESTS.any(func(d):return at.distance_to(Vector2(d[1],d[2]))<27.):continue
				if not road.route(home,at).is_empty():
					pt=at
					break
			pts.append(pt)
		spots.append(pts)
	ready=true
	reset()

func reset():
	if not ready:return
	dark=g.voyage.state.night
	walks.clear()
	rests.clear()
	phases.clear()
	faces.clear()
	actions.clear()
	halted.clear()
	for i in starts.size():
		var p=spots[i][3 if dark else 0]
		st.rows[i][2]=p
		walks.append([])
		rests.append(.7+float((i*41)%27)*.24)
		faces.append(0)
		actions.append(STOPS[i][7 if dark else 6])
		phases.append(3 if dark else 0)
		halted.append(0.)

func plan(i):
	var k=phases[i]
	if dark:k=0 if k==3 else 3
	else:k=(k+1)%3 if k<3 else 0
	var p=st.rows[i][2]
	walks[i]=g.paths[2].route(p,spots[i][k])
	phases[i]=k
	rests[i]=2.8+float((i*17+k*13)%33)*.14+(4.3 if dark else 0.)

func protected_point(p):
	for dest in st.DESTS:
		if p.distance_squared_to(Vector2(dest[1],dest[2]))<19.*19.:return true
	for d in g.houses.doors:
		if p.distance_squared_to(d[0])<21.*21.:return true
	return false

func tick(dt):
	if not ready or g.land!=2 or g.mode!="walk":return
	if dark!=g.voyage.state.night:
		dark=g.voyage.state.night
		for i in starts.size():
			walks[i].clear()
			rests[i]=.09*(i%8)
			phases[i]=0 if dark else 3
	for i in starts.size():
		var p=st.rows[i][2]
		var distance=g.pos.distance_squared_to(p)
		if g.pending=="local"+str(i) or (distance<44.*44. and not g.road and not protected_point(p)):
			halted[i]=1.1
		halted[i]-=dt
		if halted[i]>0. and (g.pending=="local"+str(i) or distance<78.*78.):
			actions[i]=0
			continue
		if walks[i].is_empty():
			rests[i]-=dt
			actions[i]=STOPS[i][7 if dark else 6] if rests[i]>.85 else 0
			if actions[i]==5:faces[i]=0
			if rests[i]<=0.:plan(i)
			continue
		var speed=(20.+(i*7)%13)*(.79 if dark else 1.)
		var next=p.move_toward(walks[i][0],dt*speed)
		if not g.paths[2].line(p,next):
			walks[i].clear()
			rests[i]=1.
			continue
		var v=next-p
		if v.length_squared()>.0001:
			faces[i]=(2 if v.x>0. else 1) if absf(v.x)>absf(v.y) else (0 if v.y>0. else 3)
			actions[i]=1
			st.rows[i][2]=next
		if next.distance_to(walks[i][0])<.001:walks[i].pop_front()
