extends RefCounted
## Small scenes that belong to particular households. Sprites are drawn in
## native pixels once, then lit and occluded by the same camera as the cast.
const CATS=[
	# x0, x1, z, coat, shifts (0 all / 1 day / 2 night)
	[1465,1560,645,0,2],[2477,2633,1952,1,2],[338,426,1890,2,0],
	[1638,1754,1397,1,0],[1774,1870,1397,0,1],[1834,1917,1806,2,0],
	[2024,2132,1380,0,0],[1031,1070,1873,1,2],[217,337,374,2,0]]
const SPARROWS=[[1534,360],[1611,366],[1997,311],[1176,1342],[2477,1544],[1911,328],[1443,388],[571,487]]
const FLOCKS=[[1646,1804,817],[2098,2324,870],[2630,2784,769]]
const INK="221c2b"
const FUR=[["a34629","df7730","ffbd60","fff6d1"],["282038","3c3953","706985","f6d9b2"],["967567","dac6ac","fff4d5","faf6e4"]]
var img:Image

func bar(x,y,w,h,c):
	img.fill_rect(Rect2i(x,y,w,h),Color(c))
func draw_cat(x,y,k,i):
	var pal=FUR[k]
	var up=[0,1,0,1,0,0,0,0][i]
	# Thin crook at the tail with a pale brush end.
	var tail=[0,1,2,1,0,1,1,0][i]
	for j in 11:
		var u=x+7-roundi(sin(minf(j,7.)*.225)*4)+(tail if j>7 else 0)
		bar(u-1,y-7-j,4,3,INK)
		bar(u,y-6-j,2,2,pal[3 if j>=9 else 1 if j%4>1 else 0])
	for j in 4:
		var a=(j%2)*8
		var dx=[-1,0,2,0][(i+j*2+int(j/2))%4] if i<4 else 0
		var u=x+8+a+dx+2*int(j/2)
		bar(u-1,y-6,4,6,INK)
		bar(u,y-5,2,4,pal[0 if j<2 else 2])
		bar(u,y-2,2,1,pal[3])
	y-=up
	bar(x+6,y-11,14,8,INK)
	bar(x+7,y-12,11,8,INK)
	bar(x+7,y-10,11,6,pal[1])
	bar(x+8,y-11,10,3,pal[2])
	bar(x+9,y-6,8,2,pal[3])
	for j in 2:
		bar(x+9+j*3,y-11,1,3-j,pal[0])
		bar(x+14+j*6,y-18,3,5,INK)
		bar(x+15+j*6,y-17,1,4,"edaa87")
	bar(x+13,y-14,11,6,INK)
	bar(x+14,y-15,9,8,INK)
	bar(x+14,y-13,9,4,pal[1])
	bar(x+15,y-14,7,4,pal[2])
	bar(x+18,y-14,1,2,pal[0])
	bar(x+15,y-9,8,1,pal[3])
	bar(x+17,y-10,5,2,pal[3])
	for j in [16,21]:
		bar(x+j,y-12,1,1 if i==7 else 2,INK)
	bar(x+19,y-10,1,1,"984439")
	bar(x+16,y-7,4,1,"c13c23")
	bar(x+19,y-7,1,2,"ffd450")

func waterfowl(x,y,i):
	bar(x+1,y-3,24,2,"7fcdce")
	bar(x+2,y-1,18,1,"c1e7e0")
	bar(x+5,y-9,15,7,INK)
	bar(x+3,y-10,6,4,INK)
	bar(x+4,y-9,5,2,"f9edcc")
	bar(x+6,y-8,13,5,"c4a987")
	bar(x+7,y-8,12,3,"fff8d9")
	bar(x+7,y-5,7,1,"81614a")
	bar(x+9,y-6,6,1,"ebc88a")
	var bob=1 if i==2 else 0
	for j in 2:bar(x+6+3*j,y-2,2,1,"fff5cf")
	bar(x+14,y-15+bob,8,10,INK)
	bar(x+15,y-16+bob,6,2,INK)
	bar(x+15,y-14+bob,6,9-bob,"faedcb")
	bar(x+16,y-15+bob,4,4,"fffcdb")
	bar(x+19,y-13+bob,1,2,INK)
	bar(x+21,y-11+bob,4,2,"d96818")
	bar(x+21,y-11+bob,3,1,"ffb435")

func sparrow(x,y,i):
	bar(x+8,y-2,5,2,"bd6424")
	bar(x+3,y-9,15,7,INK)
	bar(x+1,y-10,5,4,INK)
	bar(x+7,y-7,10,4,"f3d2a1")
	bar(x+3,y-9,10,3,"875337")
	bar(x+11,y-12,7,8,INK)
	bar(x+12,y-11,5,6,"e3bc8e")
	bar(x+12,y-11,5,2,"a1673b")
	bar(x+15,y-9,1,2,INK)
	bar(x+17,y-8,3,1,"f8b232")
	if i>0:
		for j in 7:
			var u=x+10-j
			var v=y-8+roundi([0.,-1.43,-.32,.68][i]*j)
			bar(u-1,v-2,3,6,INK)
			bar(u,v-1,2,4,"bc824a")
			bar(u,v,1,2,"eec180")

func texture():
	img=Image.create(208,120,false,Image.FORMAT_RGBA8)
	for k in 3:
		for i in 8:draw_cat(i*26,k*24+23,k,i)
	for i in 4:
		waterfowl(i*26,95,i)
		sparrow(i*26,119,i)
	return ImageTexture.create_from_image(img)

func draw(c,p,t,night):
	for j in CATS.size():
		var r=CATS[j]
		if absf(r[2]-p.y)>340. or absf(r[0]-p.x)>540.:continue
		if (r[4]==2 and not night) or (r[4]==1 and night):continue
		var u=fposmod(t*(.079+j*.002)+j*.347,1.)
		var k=clampf(1.69*cos(u*TAU),-1.,1.)
		var at=Vector2(lerpf(r[0],r[1],.5+.5*k),r[2])
		var active=absf(k)<1.
		var frame=int(t*(9. if active else 1.6)+j)%4+(0 if active else 4)
		var body=c.sprite("cat"+str(j),16,at,1.,.91,8*r[3]+frame)
		body.flip_h=u<.5
		body.offset.y=11.
	if not night:
		if c.g.mode=="walk":
			var faces:Array[Vector2]=[c.stage.uv(p,37.)]
			for row in c.g.residents():
				if p.distance_squared_to(row[2])<330.*330. and c.g.visible_npc(row):
					faces.append(c.stage.uv(row[2],37.))
			if c.g.stage_actor:faces.append(c.stage.uv(c.g.stage_actor[2],37.))
			for j in SPARROWS.size():
				var a=Vector2(SPARROWS[j][0],SPARROWS[j][1])
				if a.distance_squared_to(p)>330.*330.:continue
				for v in 3:
					var at=a+Vector2(13*v,4*(v%2))
					var d=at.distance_to(p)
					var flight=1.-smoothstep(5.,52.-v*4.,d)
					var hop=maxf(0.,sin(3.*t+v*2.4))*.96
					at.x+=(1 if v==1 else -1)*flight*(46+10*v)+hop*2.
					var frame=32+(1+int(t*14.+v)%3 if flight>.03 else 0)
					# A bird close to the lens can otherwise fly right across
					# a face. Route its arc above people in the current shot.
					var height=1.+flight*59.+hop
					var uv=c.stage.uv(at,height)
					var lift=0.
					for head in faces:
						var gap=(uv-head)*c.stage.width/1280.
						# Leave birds feeding on the ground. While taking off,
						# clear the entire head including the top of the hair.
						var cross_face=1.-smoothstep(24.,50.,absf(gap.x))
						var under=1.-smoothstep(32.,68.,gap.y)
						var rise=maxf(0.,gap.y+32.)*1.42
						lift=maxf(lift,rise*cross_face*under)
					var body=c.sprite("finch%d_%d"%[j,v],16,at,height+lift*smoothstep(0.,.25,flight),.48,frame,false)
					body.offset.y=11.
					body.flip_h=v!=1
		for j in FLOCKS.size():
			var f=FLOCKS[j]
			if absf(f[2]-p.y)>322. or absf(f[0]-p.x)>618.:continue
			for v in 4:
				var u=t*.319+j*1.73-v*.32
				var a=Vector2(lerpf(f[0],f[1],.5+.5*cos(u)),f[2]+sin(u*2.)*15.+(v%2)*4.)
				var body=c.sprite("duck%d_%d"%[j,v],16,a,-18.2+sin(u*11.)*.34,.95 if v==0 else .57,24+int(t*4.+v)%4,false)
				body.flip_h=sin(u)>0.
				body.offset.y=11.
