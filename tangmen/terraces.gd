extends RefCounted

# All coordinates are in ridge space. One half-metre lattice feeds the
# terrain, the pathfinder and the foot placement/picking code.
const COURTS = [
	[146.,-159.,180.,-145.,23.30],
	[110.,-162.,138.,-141.,27.60],
	[152.,-174.,173.,-168.5,35.8],
	[147.,-205.,181.,-180.,40.8],
	[191.,-202.,215.,-179.,43.8],
]
const EXCLUDE = [
	[110.,-162.,126.3,-153.8],[126.3,-162.,138.,-155.5],
	[110.,-150.8,117.3,-141.],[124.4,-148.4,129.3,-144.],
	[197.7,-202.,208.3,-190.4],[200.8,-190.4,205.2,-189.3],
	[192.3,-194.5,196.6,-190.2],[207.5,-185.9,213.5,-182.5],
]
const FLIGHTS = [
	# lower z, upper z, low altitude, high altitude, width, number of risers
	[-158.5,-168.5,23.3,35.8,10.,50],
	[-173.5,-180.,35.8,40.8,12.,26],
]
const BRIDGES = [
	# West foundry, eastern observatory, and the footbridge to the old lodge.
	[137.,147.,-153.,27.6,23.3,3.8],
	[180.,192.,-184.,40.8,43.8,4.],
	[139.,148.,-186.,43.,40.8,3.2],
]

static func box(p:Vector2,x0:float,z0:float,x1:float,z1:float)->float:
	return maxf(maxf(x0-p.x,p.x-x1),maxf(z0-p.y,p.y-z1))

static func prepare(land):
	for row in COURTS:
		var i0:int=land.index_at(Vector2(row[0]-3.,row[1]-3.))
		for j in range(int((row[3]-row[1]+6)*2)+1):
			for k in range(int((row[2]-row[0]+6)*2)+1):
				var i:int=i0+j*land.W+k
				var p:Vector2=land.point(i)
				var edge:=box(p,row[0],row[1],row[2],row[3])
				land.reservations[i]=minf(land.reservations[i],edge-1.)
				if edge>0.:
					if land.distance[i]>.5:
						var blend:float=(1.-smoothstep(0.,3.,edge))*smoothstep(.5,2.,land.distance[i])
						land.ground[i]=lerpf(land.ground[i],row[4],blend)
					continue
				if int(row[4])==23 and p.x>=178. and p.y> -147. and land.distance[i]<.7:continue
				land.ground[i]=row[4]
				land.material[i]=1
				var d:=edge+.72
				match int(row[4]):
					23:
						d=box(p,146.65,-158.65,179.35,-146.65)
						if absf(p.x-164.)<2.3:
							d=minf(d,absf(p.x-164.)-1.9)
						elif p.y> -146.7: d=1.
					27:
						d=edge+.82
					35:
						d=minf(edge+.32,land.distance[i])
					40:
						d=box(p,147.65,-187.65,180.35,-180.65)
					43:
						d=edge+.58
				land.distance[i]=d
				for r in EXCLUDE:
					if box(p,r[0],r[1],r[2],r[3])<=0.:land.holes[i]=1
	# Two low side galleries key into the hillside beside the great stair.
	for cx in [152.,176.]:
		for x in 25:
			for z in 14:
				var i:int=land.index_at(Vector2(cx-6+x*.5,-165.5+z*.5))
				land.reservations[i]=-2.
				if land.distance[i]<.75 and land.road_y[i]>28.:continue
				land.distance[i]=3.
				land.ground[i]=27.55
	for f in FLIGHTS:
		var half:float=f[4]*.5
		var a:float=f[0]
		var b:float=f[1]
		var rise:float=(f[3]-f[2])/f[5]
		var tops:=PackedFloat32Array()
		for j in f[5]:tops.append(f[2]+rise*(j+1)+.014)
		land.stairs.append({"start":Vector2(164.,a),"direction":Vector2.UP,
			"span":a-b,"half":half,"tops":tops,
			"bounds":Rect2(164.-half,b,2.*half,a-b).grow(.02)})
		for j in range(-2,int((a-b)*2)+3):
			var z:float=a-j*.5
			for k in range(-int(f[4])-3,int(f[4])+4):
				var i:int=land.index_at(Vector2(164.+k*.5,z))
				land.reservations[i]=-2.
				var lane:=absf(k*.5)-half+.6
				var on_flight:=z<=a and z>=b
				if on_flight:
					land.ground[i]=lerpf(f[2],f[3],(a-z)/(a-b))
					land.material[i]=1
				if z<a and z>b:
					land.distance[i]=lane
				else:
					land.distance[i]=minf(lane,land.distance[i])
	# The twin flights flank a fixed carved ramp beneath the hall doors.
	for sign_side in [-1.,1.]:
		var offset:float=sign_side*4.086
		var steps:=PackedFloat32Array()
		for j in 10: steps.append(40.8+.156*(j+1)+.018)
		land.stairs.append({"start":Vector2(164.+offset,-188.13),"direction":Vector2.UP,
			"span":3.43,"half":2.41,"tops":steps,
			"bounds":Rect2(164.+offset-2.41,-191.56,4.82,3.43).grow(.02)})
		for j in range(13):
			for k in range(-5,6):
				var x:float=164.+sign_side*(4.+.5*k)
				var z:float=-187.-j*.5
				var i:int=land.index_at(Vector2(x,z))
				var d:=maxf(absf(absf(x-164.)-4.086)-1.97,-192.1-z)
				land.distance[i]=minf(land.distance[i],d)
				land.ground[i]=40.8+1.56*clampf((-z-188.13)/3.43,0.,1.)
		land.reserve(Vector2(164.+sign_side*3.517,-192.126),.57,true)
	for bridge in BRIDGES:
		var x0:float=bridge[0]
		var x1:float=bridge[1]
		for j in range(int((x1-x0)*2)+1):
			var x:=x0+j*.5
			var t:float=(x-x0)/(x1-x0)
			var height:float=lerpf(bridge[3],bridge[4],t)
			for k in range(-18,19):
				var i:int=land.index_at(Vector2(x,bridge[2]+k*.5))
				if abs(k)<=6:land.reservations[i]=-1.
				var side:float=absf(k*.5)-bridge[5]*.5+.16
				if j>2 and x<x1-1. and (side<.16 or land.distance[i]>.75):
					var bank:=smoothstep(3.,9.,absf(k*.5))
					var ravine:=height-6.*sin(PI*t)
					land.ground[i]=lerpf(minf(land.ground[i],ravine),land.ground[i],bank)
				if side>.15:continue
				land.distance[i]=minf(land.distance[i],side)
				land.road_y[i]=height
				land.deck[i]=height
				land.material[i]=4

	for side in [-1.,1.]:
		for post in [[8.43,-170.38],[10.35,-181.48],[6.5,-157.8],[7.22,-172.85],[7.94,-181.]]:
			land.reserve(Vector2(164.+side*post[0],post[1]),.64,true)
		var cen:=Vector2(164.+side*13.55,-187.8)
		land.reserve(cen,.93,true)
		for dx in [-1.42,1.42]:
			land.reserve(cen+Vector2(dx,1.42),.46,true)
