extends RefCounted
## Pixel masks authored at 128 × 96. Frame offsets move the fins, feathers,
## ribbons, whiskers and other secondary forms without scaling the silhouette.
const OUT="17162f"
const DEEP="242445"
const INK="313352"
const PUR="514577"
const DUSK="8665a1"
const LILAC="bf9fdb"
const BLUE="155778"
const CYAN="169699"
const MINT="62e3c9"
const PALE="c2ffe0"
const RED="9e3042"
const FIRE="ed5937"
const HONEY="ffa348"
const GOLD="ffdd72"
const WHITE="fff9db"
var pic:Image
var inks={}
var pulse: int

func make(id:String, frame:int) -> ImageTexture:
	pic = Image.create(128,96,false,Image.FORMAT_RGBA8)
	pulse = [0,1,0,-1][frame]
	match id:
		"reed": raccoon()
		"kite": kite()
		"stag": stag()
		"bell": turtle()
		"tide","surge": whale(id=="surge")
		"shade": reflection()
	var source = pic.duplicate()
	for y in range(1,95):
		for x in range(1,127):
			if source.get_pixel(x,y).a > .5: continue
			if source.get_pixel(x+1,y).a+source.get_pixel(x-1,y).a+source.get_pixel(x,y+1).a+source.get_pixel(x,y-1).a>0.0:
				pic.set_pixel(x,y,Color(OUT))
	return ImageTexture.create_from_image(pic)

func ink(k):
	if not inks.has(k): inks[k]=Color(k)
	return inks[k]

func dot(x,y,k):
	if x>=0 and y>=0 and x<128 and y<96: pic.set_pixel(x,y,ink(k))

func oval(x,y,rx,ry,k):
	for j in range(-ry,ry+1):
		var d=roundi(rx*sqrt(maxf(0.,1.-float(j*j)/(ry*ry))))
		pic.fill_rect(Rect2i(x-d,y+j,2*d+1,1),ink(k))

func line(x,y,u,v,k,r=0):
	var n=maxi(1,maxi(abs(x-u),abs(y-v)))
	for i in n+1:
		var f=float(i)/n
		var xx=roundi(lerpf(x,u,f))
		var yy=roundi(lerpf(y,v,f))
		if r: oval(xx,yy,r,r,k)
		else: dot(xx,yy,k)

func path(k,coords,r=0):
	for i in range(2,coords.size(),2):
		line(coords[i-2],coords[i-1],coords[i],coords[i+1],k,r)

func poly(k,c):
	var lo=96
	var hi=0
	for i in range(1,c.size(),2):
		lo=mini(lo,c[i])
		hi=maxi(hi,c[i])
	for y in range(lo,hi+1):
		var xs=[]
		for j in range(0,c.size(),2):
			if (c[j-1]>y)==(c[j+1]>y): continue
			xs.append(roundi(c[j-2]+float(y-c[j-1])*(c[j]-c[j-2])/(c[j+1]-c[j-1])))
		xs.sort()
		for p in range(0,xs.size(),2):
			pic.fill_rect(Rect2i(xs[p],y,maxi(1,xs[p+1]-xs[p]+1),1),ink(k))
	path(k,c)
	line(c[-2],c[-1],c[0],c[1],k)

func gem(x,y,r,k=GOLD):
	poly(RED,[x,y-r-1,x+r+1,y,x,y+r+1,x-r-1,y])
	poly(k,[x,y-r,x+r,y,x,y+r,x-r,y])
	line(x-1,y,x,y-r+1,WHITE)

func eye(x,y):
	oval(x,y,4,3,OUT)
	line(x-4,y-4,x+4,y-6,WHITE,1)
	oval(x-1,y,2,2,HONEY)
	line(x-3,y,x-2,y-2,WHITE)
	dot(x,y,OUT)
	dot(x-1,y+1,FIRE)

func raccoon():
	# A reed spirit wearing a split lacquer mask and a jade bell.
	var p=pulse*3
	for m in [[17,OUT],[15,"814145"],[12,"b85632"],[9,FIRE]]:
		path(m[1],[74,65,94,57,99+p,37,88+p,27,77+p,32],m[0])
	for i in 3:
		var x=95+p-7*i
		var y=24+15*i
		path(DEEP,[x-12,y+13,x,y+8,x+10,y+9],3)
		path(HONEY,[x-11,y+9,x-1,y+4,x+10,y+5],1)
	oval(78+p,30,11,9,WHITE)
	poly(GOLD,[68+p,30,57+p,22,74+p,21,83+p,31])
	for x in [40,76]:
		oval(x,80,5,10,DEEP)
		oval(x-4,89,7,3,INK)
	oval(62,62,30,20,DEEP)
	oval(65,58,26,17,"9c4439")
	oval(65,55,22,13,FIRE)
	path(HONEY,[51,49,65,44,77,48,84,57],2)
	for x in [38,72]:
		oval(x+6,70,10,10,"9e3933")
		path(INK,[x+6,71,x+2,82,x,89],5)
		oval(x-3,90,8,3,DEEP)
		for n in 3: line(x-10+4*n,91,x-9+4*n,89,GOLD)
		path(FIRE,[x-1,80,x+5,81,x+9,78],1)
	poly(WHITE,[22,52,19,34,33,39,44,35,61,29,55,50,60,62,50,63,47,75,40,72,36,79,32,68,15,63])
	poly(FIRE,[24,49,21,35,31,40,43,37,59,31,53,50,58,54,47,60,35,54,31,55,22,60])
	poly(DEEP,[22,51,27,51,30,55,35,51,51,47,45,56,36,62,28,57,21,57])
	poly(RED,[49,39,57,34,52,45])
	eye(37,55)
	dot(24,53,GOLD)
	oval(25,59,4,2,OUT)
	gem(32,46,3)
	path(BLUE,[45,70,54,68,60,60,61,50],3)
	path(MINT,[44,67,54,66,60,57],1)
	gem(49,72,4,MINT)
	# Tall seed heads trail behind the collar.
	for x in [43,57]:
		path(CYAN,[49,43,x,26,x+6+p,12])
		line(x+6+p,12,x+10+p,6,PALE,2)
		poly(MINT,[x,28,x-7,24,x-10,18,x-4,20])

func kite():
	# Fan of long flame feathers, contrasted by a pearl lantern.
	for i in 5:
		var x=83+i*8
		var y=85-i*5+pulse*2
		poly(RED,[58,47,x-14,y-5,x,y,x-4,y-13,70,42])
		path(FIRE,[61,45,x-6,y-10,x,y],1)
		line(x-7,y-5,x,y,GOLD)
	for side in [-1,1]:
		var base=60+side*3
		for i in 7:
			var x=base+side*(22+i*5)
			var y=8+i*5+pulse*(2+i)
			poly(OUT,[base-6,47,x-side*10,y+18,x,y-4,x+side*2,y+9,base+side*17,54,base,57])
			poly(RED if side<0 else "bd3932",[base,47,x-side*10,y+15,x,y,x-side*2,y+12,base+side*14,50])
			path(FIRE,[base,45,x-side*7,y+13,x,y],2)
			path(HONEY,[x,y,x-side*2,y+8,x-side*11,y+15],1)
			line(x,y,x,y+4,GOLD)
			line(x-side*11,y+19,x-side*8,y+17,PALE)
		for i in 5:
			var x=base+side*(9+i*5)
			oval(x,39+i*2,6,6,RED)
			oval(x,36+i*2,5,4,HONEY)
			oval(x,38+i*2,3,3,FIRE)
	oval(56,50,17,11,DEEP)
	oval(52,48,14,10,RED)
	oval(49,47,11,9,FIRE)
	poly(HONEY,[35,48,43,36,54,33,71,22,65,33,77,31,56,46,52,54,43,57])
	poly(WHITE,[32,46,41,36,48,36,58,32,55,38,65,36,50,46,44,54,34,50])
	poly(GOLD,[38,51,26,53,29,47,37,43])
	poly(OUT,[26,53,34,48,38,49,30,51,29,56])
	eye(43,44)
	for x in [49,62]:
		path(GOLD,[x,58,x-3,63,x-9,64,x-7,67])
	var u=37+pulse*3
	path(GOLD,[30,51,u,64,u,81])
	oval(u,70,10,11,RED)
	oval(u-1,68,8,9,FIRE)
	oval(u-2,66,5,5,GOLD)
	for y in [60,79]: line(u-6,y,u+6,y,GOLD,1)
	for i in [-1,0,1]: line(u+i*3,81,u+i*4+pulse*2,90-abs(i)*3,FIRE,1)

func stag():
	for i in 4:
		var x=[52,80,48,85][i]
		var k=BLUE if i<2 else CYAN
		var d=[8,-5,-6,6][i]
		path(DEEP,[x,54,x+d,73,x+d-3,89,x+d-7,91],3)
		path(k,[x,54,x+d,73,x+d-3,86],2)
		line(x+d-6,90,x+d-2,88,GOLD,1)
		line(x+d-2,77,x+d+1,76,MINT,1)
	poly(CYAN,[81,49,92,42,101,44,109,35+pulse*3,106,49,92,55])
	path(PALE,[89,48,99,46,108,38+pulse*3],1)
	oval(68,54,25,13,BLUE)
	oval(66,51,25,12,CYAN)
	path(MINT,[41,51,58,45,78,42,85,44],3)
	for i in 9:
		oval(58+i*3,48+(i*5)%7,1+i%2,1,WHITE)
		line(63+i*3,55+i%3,61+i*3,57+i%3,MINT)
	poly(BLUE,[35,32,28,43,35,48,43,69,51,64,60,45,50,51,48,35])
	poly(MINT,[35,32,28,43,34,48,42,62,48,51,54,50,49,43,53,39,42,32])
	poly(WHITE,[35,38,31,48,40,59,40,50,45,52,42,39])
	for i in [-1,1]:
		var x=35+i*5
		var q=12 if i==1 else 5
		path("9b6748",[x,35,x+i*11,26,x+i*10,14,x+i*18,6],2)
		path(GOLD,[x,35,x+i*11,26,x+i*10,14,x+i*18,6],1)
		path(GOLD,[x+i*5,31,x+i*21,24,x+i*23,14],1)
		path(GOLD,[x+i*10,18,x+i*q,14,x+i*q,8],1)
		for r in [[x+i*18,6],[x+i*23,14],[x+i*q,8]]:
			oval(r[0],r[1],2,2,PALE)
			line(r[0],r[1]-2,r[0]+2+pulse,r[1]-4,MINT)
	poly(WHITE,[20,45,30,31,42,30,58,27,53,35,43,36,42,42,32,49,21,49])
	poly(CYAN,[34,40,44,32,55,29,50,34])
	eye(33,40)
	oval(21,46,3,2,OUT)
	gem(31,32,2)
	path(GOLD,[40,56,48,51,52,43],1)
	gem(44,56,3)
	for i in 4:
		var y=54+i*4
		path(PALE,[53,y,67,y+3,85,y-1,100,y+4,110,y+2+pulse*4])

func turtle():
	for x in [44,90]:
		oval(x,76,13,16,DEEP)
		oval(x-5,84,13,8,INK)
		for j in range(3): line(x-15+j*7,92,x-12+j*7,88,GOLD,2)
		line(x-12,79,x+8,80,RED,3)
		line(x-12,77,x+8,78,GOLD)
	poly(DEEP,[34,66,39,42,47,31,63,26,77,26,94,35,102,54,118,67,110,76,40,76])
	for a in [[68,24,12],[68,30,22],[68,40,29],[68,53,34],[68,68,44]]:
		var x=a[0]
		var y=a[1]
		var w=a[2]
		poly("9f6137",[x-w,y+4,x-w+8,y-6,x+w-8,y-6,x+w,y+4,x,y+10])
		poly(BLUE,[x-w,y,x-w+7,y-6,x+w-7,y-6,x+w,y,x,y+6])
		path(GOLD,[x-w,y,x-4,y+6,x+3,y+6,x+w,y],1)
		for p in range(x-w+8,x+w-3,9): oval(p,y-1,2,2,HONEY)
	for a in [[64,14],[74,14]]:
		var x=a[0]
		var y=a[1]
		oval(x,y,6,6,HONEY)
		oval(x,y,4,4,RED)
		oval(x,y,3,3,OUT)
	gem(69,23,5)
	oval(69,52,16,18,OUT)
	oval(69,52,14,16,HONEY)
	oval(69,51,12,13,BLUE)
	oval(69,50,10,12,DEEP)
	gem(69,51,8,MINT)
	for x in [90,105]:
		line(x,56,x+pulse*2,72,RED,2)
		gem(x+pulse*2,72,4)
	oval(29,57,18,15,INK)
	poly(CYAN,[14,53,15,38,23,46,31,39,35,45,50,39,45,53,54,50,50,65,44,66,37,73,20,67])
	poly(DEEP,[9,60,19,50,29,48,44,47,38,61,28,67,11,66])
	path(GOLD,[10,65,28,65,34,60],1)
	for x in [14,23]: line(x,64,x,69,WHITE,1)
	oval(11,59,5,3,OUT)
	eye(27,53)
	gem(21,44,3)

func whale(rage:bool):
	var deep=PUR if rage else BLUE
	var body=DUSK if rage else CYAN
	var rim=HONEY if rage else MINT
	var tip=GOLD if rage else PALE
	var a=pulse*4
	# Deep fins frame a long, ridged ventral surface.
	poly(deep,[30,61,48,28,56,21,53,6,64,15,70,25,78,38,76,60,52,85,45,86,50,61])
	poly(body,[44,53,55,23,54,9,64,20,62,35])
	poly(deep,[76,49,99,35,98,21,86,13+a,78,3+a,99,7+a,107,16,119,8+a,125,6+a,121,20+a,111,25,106,50,89,62])
	poly(rim,[80,5+a,98,8+a,107,17,122,9+a,119,16+a,108,20,96,13+a])
	path(tip,[100,47,106,33,106,23,115,17+a],1)
	oval(50,49,39,25,deep)
	oval(47,47,38,23,body)
	poly(INK,[8,52,11,39,27,29,50,33,78,42,89,37,84,55,59,64,22,67])
	poly(deep,[10,47,17,35,28,32,42,34,59,44,79,48,66,56,46,48,31,48,13,53])
	poly(WHITE,[8,56,29,54,44,58,82,60,69,71,51,77,32,74,16,67])
	poly("d9b993",[13,63,31,68,45,71,67,67,52,77,27,73])
	for i in 7:
		var x=13+i*5
		path("a2777d",[x,57+i/2,x+3,63+i,x+10,68+i])
	path(OUT,[8,55,27,53,41,56,58,58],1)
	for i in range(6): line(13+4*i,55,13+4*i,57+(i%2),GOLD)
	for i in range(7):
		oval(42+i*6,39+roundi(sin(i*.9)*5),1+i%2,1,rim)
		oval(44+i*6,33+roundi(sin(i*.9)*4),1,1,WHITE)
	poly(deep,[54,58,72,50,88,69+a,110,80+a,92,82+a,101,89+a,73,82+a,61,72+a])
	path(rim,[59,58,76,74+a,91,81+a,100,88+a],1)
	path(body,[68,54,78,67+a,90,75+a,107,79+a],2)
	path(tip,[13,39,28,27,41,27,51,31],2)
	eye(34,48)
	for q in [[26,29,17,12],[34,29,42,6],[56,34,76,19]]:
		var x=q[0]
		var y=q[1]
		poly(HONEY,[x-2,y,x,y-9,q[2]-pulse*2,q[3],x+6,y-7,x+4,y])
		path(GOLD,[x-2,y,x,y-9,q[2]-pulse*2,q[3]],1)
	gem(28,34,4)
	for i in 3:
		path(rim,[13,54,7,60+i*2,8,66+i*4,20,74+i*4,37+a,77+i*5,55+a,74+i*5])

func reflection():
	var p=pulse*3
	for d in [0,1]:
		var r=34-d*5
		oval(67,44,r,r,MINT if d==0 else PUR)
		oval(67,44,r-1,r-1,DEEP)
	for i in 8:
		gem(67+roundi(34*cos(i*PI*.25)),44+roundi(34*sin(i*PI*.25)),3,LILAC)
	poly(INK,[50,41,70,39,78,44,110,33+p,97,53+p,81,57,104,80+p,78,74,84,92,63,87,45,92,51,79,37,74])
	poly(PUR,[56,41,70,47,90,72,66,61,74,86,60,75,49,88,54,61,36,71,38,54])
	path(DUSK,[54,45,71,60,79,80],2)
	path(GOLD,[44,51,55,55,78,53],1)
	poly(OUT,[44,28,62,18,77,32,67,44,48,43])
	poly(WHITE,[46,28,60,32,65,39,50,44,45,38])
	line(45,34,55,35,RED,1)
	poly(DEEP,[27,29,56,9,86,29,72,33,42,33])
	path(LILAC,[27,29,56,9,86,29,72,33,42,33,27,29])
	for i in [42,53,64]: line(i,23,56,11,DUSK)
	gem(55,26,3)
	path(CYAN,[60,41,83,36,107,22+p,115,25+p],2)
	path(GOLD,[22,75,41,61,47,55],2)
	poly(PALE,[12,79,32,55,44,52,35,63])
	path(MINT,[12,79,35,63,44,52])
	for x in [25,94]: gem(x,54+p,4,MINT)
