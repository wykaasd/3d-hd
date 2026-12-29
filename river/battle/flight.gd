extends RefCounted
## A continuous ascent, 9.8 seconds. All motion is derived from the caller's
## local time, so skipping this interlude never changes the world or the save.
const People = preload("res://xianxia/people.gd")
const INK = Color("111933")
const DEEP = Color("13283e")
const BLUE = Color("23506a")
const JADE = Color("238687")
const AQUA = Color("61e6c2")
const MIST = Color("a1eeda")
const GLOW = Color("fff7c9")
const GOLD = Color("ffd377")
const AMBER = Color("d98948")
const WOOD = Color("894138")
const LACQUER = Color("52283b")
const CORAL = Color("ee5c40")
const THREAD = Color("be3237")
const SKY = Rect2(0,0,640,360)
var mountains=[]
var clouds=[]
var draw_target
var t=0.
var p=0.
var wind=0.
var stars=[]
var sky
var rng=RandomNumberGenerator.new()

func ridge(layer):
	var width=1760
	var strip=Image.create(width,211,false,Image.FORMAT_RGBA8)
	var rock=[Color("827799"),Color("57577f"),Color("344066"),Color("182d4d")][layer]
	var light=[Color("e8a58e"),Color("c28b91"),Color("847690"),Color("556182")][layer]
	var sky_edge=Color("fcc29b")
	var seed_angle=layer*176.34
	var ridge_y=[]
	for x in width:
		var h=45.*sin(x*.023+seed_angle)+26.*cos(x*.062+seed_angle)+9.*sin(x*.093)+5.*sin(x*.186)
		h+=3.*sin(x*.463)+rng.randf_range(-2.,2.)
		ridge_y.append(clampi(roundi(h)+90,5,182))
	for x in width:
		var y=ridge_y[x]
		var d=ridge_y[mini(width-1,x+2)]-y
		var color=rock.lerp(light,clampf(.18+d*.023+rng.randf_range(-.23,.08),0.,.74))
		if d>=4 and rng.randf()<.46: color=rock.lerp(light,.55)
		strip.fill_rect(Rect2i(x,y,1,211-y),color)
		var v=clampi(11+rng.randi_range(-10,25)+d*2,1,211-y)
		if d>1:
			strip.fill_rect(Rect2i(x,y,1,v),color.lerp(light,.23))
			strip.set_pixel(x,y,sky_edge)
		if rng.randf()<.13 and y>18 and x>=2 and x<width-2:
			var tree=rng.randi_range(3,9)+layer
			strip.fill_rect(Rect2i(x,y-tree,1,tree+6),rock)
			for j in range(2,tree,3):
				var w=mini(2,1+j/7)
				strip.fill_rect(Rect2i(x-w,y-tree+j,2*w+1,1),rock)
				strip.fill_rect(Rect2i(x-w+1,y-tree+j-1,2*w-1,1),rock)
	return ImageTexture.create_from_image(strip)

func cloudbank():
	# Overlapping irregular shelves, a sunlight rim, wispy streaks and shadow.
	var buf=Image.create(344,92,false,Image.FORMAT_RGBA8)
	var puffs=[]
	for i in 21:
		var x=rng.randi_range(23,321)
		var r=rng.randf_range(12.,48.)
		var strength=1.-absf(x-172.)/162.
		var y=rng.randf_range(55.,70.)-18.*strength
		puffs.append([x,y,r,r*(.2+strength*.4)])
	for x in 344:
		var h=83.
		for q in puffs:
			var f=(x-q[0])/q[2]
			if absf(f)<1.:
				h=minf(h,q[1]-q[3]*sqrt(1.-f*f))
		var edge=clampi(roundi(h+sin(x*.11)+sin(x*.44)*.8+rng.randf_range(-.6,.6)),2,85)
		var opacity=clampf((1.-absf(x-171.)/173.)*3.,0.,1.)
		for y in range(edge,91):
			var r=float(y-edge)/(91-edge)
			var distance=roundf(12.*r)/12.
			var c=GLOW.lerp(Color("ffcfa3"),minf(1.,distance*4.))
			c=c.lerp(Color("987e99"),clampf(distance*1.6-.32,0.,1.))
			c.a=opacity*(1.-smoothstep(.3,.86,r))
			buf.set_pixel(x,y,c)
	for i in 83:
		var x=rng.randi_range(5,264)
		var y=rng.randi_range(49,82)
		var w=rng.randi_range(11,74)
		if buf.get_pixel(x,y).a<.76:
			buf.fill_rect(Rect2i(x,y,w,1),Color(GLOW,rng.randf_range(.08,.42)))
	return ImageTexture.create_from_image(buf)

func build():
	rng.seed=20140111
	var strip=Image.create(2,360,false,Image.FORMAT_RGBA8)
	var stops=[0,58,107,165,208,247,303,359]
	var colors=[Color("142c5e"),Color("415789"),Color("9987a2"),Color("eea580"),
		Color("ffd292"),Color("d48b80"),Color("836482"),Color("23365b")]
	for i in range(stops.size()-1):
		for y in range(stops[i],stops[i+1]+1):
			var f=float(y-stops[i])/(stops[i+1]-stops[i])
			var c=colors[i].lerp(colors[i+1],f)
			strip.fill_rect(Rect2i(0,y,2,1),c)
	sky=ImageTexture.create_from_image(strip)
	for i in 4: mountains.append(ridge(i))
	for i in 3: clouds.append(cloudbank())
	for i in 175:
		stars.append(Vector2(rng.randi_range(2,638),rng.randi_range(1,113)))

func pose(x=0.,y=0.,zoom=1.,angle=0.):
	draw_target.draw_set_transform(Vector2(x,y)*2.,angle,Vector2.ONE*2.*zoom)

func box(x,y,w,h,k):
	draw_target.draw_rect(Rect2(x,y,w,h),k)

func line(k,x,y,u,v,width=1.):
	draw_target.draw_line(Vector2(x,y),Vector2(u,v),k,width)

func trace(k,coords,width=1.):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2):
		points.append(Vector2(coords[i],coords[i+1]))
	draw_target.draw_polyline(points,k,width)

func poly(k,coords):
	var points=PackedVector2Array()
	for i in range(0,coords.size(),2):points.append(Vector2(coords[i],coords[i+1]))
	draw_target.draw_colored_polygon(points,k)

func wash(x,y,w,h,a,b):
	draw_target.draw_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w,y+h),Vector2(x,y+h)]),PackedColorArray([a,a,b,b]))

func disk(x,y,r,k):
	draw_target.draw_circle(Vector2(x,y),r,k)

func halo(x,y,r,k,alpha):
	for i in range(15,0,-1):
		disk(x,y,r*i/15.,Color(k,(1.-i/16.)*alpha*.19))

func sparkle(x,y,r,k):
	box(x-r,y,2.*r+1,1,k)
	box(x,y-r,1,2.*r+1,k)
	box(x-1,y-1,2,2,GLOW)

func jewel(x,y,a,b,k):
	poly(k,[x-a,y,x,y-b,x+a,y,x,y+b])
	poly(Color("fffbda8f"),[x-a,y,x,y-b,x,y+b])
	box(x-1,y-1,2,2,GLOW)

func atmosphere():
	pose()
	draw_target.draw_texture_rect(sky,SKY,false)
	var sun=Vector2(460.-p*86.,132.-p*75.)
	for i in stars.size():
		var s=stars[i]
		var a=clampf(1.-s.y/120.+sin(t*1.9+i*3.)*.27,.08,1.)
		var x=fposmod(s.x-2.*t,640.)
		if i%16==0:sparkle(x,s.y,1.+int(a*2.),Color(GLOW,a))
		else:box(x,s.y,1,1,Color(GLOW,a))
	halo(sun.x,sun.y,131.,Color("ffd68e"),.54)
	halo(sun.x,sun.y,68.,Color("ffebc7"),.74)
	disk(sun.x,sun.y,31.,GOLD)
	disk(sun.x,sun.y,30.,Color("fff9d5"))
	for j in 37:
		var y=23.+fposmod(j*67.,130.)
		var x=fposmod(j*178.38-t*(4+j%4),820.)-128.
		var w=24+int(fposmod(j*8.2,70.))
		box(x,y,w,1,Color("ffd7ac21"))
		box(x-13,y+3,w*.43,1,Color("ffdbba2e"))
	for i in range(9):
		box(sun.x-34.+sin(i*4.2)*21.-p*20.,sun.y+16+i*2.,26.+i*5,1,Color("ffcfa792"))

func hills(i,x,y):
	draw_target.draw_texture(mountains[i],Vector2(-x,y))
	var c=[Color("ffcea8"),Color("ffbd99"),Color("d69a90"),Color("a2748f")][i]
	wash(0,y+80,640,127,Color(c,0.),Color(c,.68))
	if y+207<360:
		box(0,y+207,640,360-y-207,c.lerp(Color("684d6b"),.33))

func mist(x,y,scale_factor,tone):
	for j in range(-2,6):
		var xx=j*241*scale_factor-fposmod(x,241*scale_factor)
		if xx>640 or xx+344*scale_factor<0:continue
		var n=posmod(j+floori(x/(241*scale_factor)),3)
		draw_target.draw_texture_rect(clouds[n],Rect2(xx,y+[0.,7.,-6.][n]*scale_factor,344*scale_factor,92*scale_factor),false,tone)

func pagoda(x,y,s):
	pose(x,y,s)
	for i in 5:
		var w=20-i*3
		var f=-i*12
		box(-w*.56,f-11,w*1.12,12,Color("3e3552"))
		for j in range(-2,3):
			box(j*w*.18,f-7,1.5,4,Color("ffdea0") if j!=1 else AMBER)
		poly(Color("253956"),[-w,f-12,-w*.6,f-11,0,f-18,w*.6,f-11,w,f-12,w*.65,f-8,-w*.65,f-8])
		line(AMBER,-w*.7,f-8,w*.7,f-8)
	box(-1,-75,2,13,INK)
	halo(0,-75,7,AMBER,.45)
	sparkle(0,-75,2,GOLD)
	pose()

func distant():
	var rise=smoothstep(0.,6.5,t)
	hills(0,19.*t,34.+rise*26.)
	mist(13.*t,135.+19.*rise,.78,Color("ffe5d59f"))
	hills(1,37.*t,64.+rise*29.)
	mist(45.*t,152.+30.*rise,1.,Color("ffdbc5d5"))
	hills(2,66.*t,86.+rise*66.)
	for i in 3:
		var x=496.-66.*t+i*390.
		var y=163.+rise*70.+i*8.
		if x<-85 or x>720:continue
		poly(Color("32415f"),[x-43,y+120,x-27,y+43,x-23,y+10,x-13,y,x+20,y,x+29,y+59,x+40,y+120])
		pagoda(x,y,.69+.11*i)
	mist(71.*t,166.+rise*42.,1.25,Color("ffe7d9e0"))
	hills(3,106.*t,134.+rise*51.)
	mist(115.*t,196.+rise*35.,1.2,Color("eddbe8ec"))
	mist(145.*t,245.+rise*24.,1.4,Color("b9c6e2f8"))

func streamer(x,y,length,height,k,flip=1):
	var prev_top=Vector2(x,y-height)
	var prev_low=Vector2(x,y+height)
	for i in range(1,34):
		var u=i/33.
		var base=Vector2(x-u*length*flip,y+sin(u*9.-wind+x*.24)*u*8.+sin(u*3.)*4.)
		var off=Vector2(0.,height*(1.-.56*u))
		var top=base-off
		var low=base+off
		draw_target.draw_colored_polygon(PackedVector2Array([prev_top,top,low,prev_low]),k.lightened((sin(u*9.-wind)+1.)*.12))
		draw_target.draw_line(prev_top,top,GOLD,.7)
		draw_target.draw_line(prev_low,low,Color("711d38"),.7)
		prev_top=top
		prev_low=low

func gateway(x,y,s):
	if x>920:return
	pose(x,y,s)
	# Long granite spires under the terraced landing.
	for i in range(-9,10):
		var u=i*10.
		var deep=33.+26.*sin(i*11.2)+41.*cos(i*7.31)
		poly(DEEP,[u-12,11,u+10,6,u+8,73,u-3,92.+deep*.52,u-6,68])
		poly(Color("344963"),[u-11,19,u-2,27,u-6,69+deep*.28])
		poly(Color("1a354d"),[u-4,22,u+4,25,u+4,54+deep*.27,u-2,90.+deep*.47])
		line(Color("284866"),u+4,31,u+3,58.+deep*.28)
		if i%3==0:
			line(Color("6dc9cdaa"),u+1,26,u,85.+deep*.22)
			jewel(u,79.+deep*.22+3.*sin(i+t*2.),1.8,4.,AQUA)
	for j in 3:
		var w=92.-j*9.
		var v=18.-j*9.
		poly(INK,[-w-8,v,-w,v-8,w,v-8,w+8,v,w,v+5,-w,v+5])
		box(-w,v-5,w*2.,4,BLUE)
		line(GOLD,-w,v-1,w,v-1)
	for j in 13:
		var w=16.+j*1.9
		box(-w,-3+j*4.,w*2.,4,DEEP)
		box(-w,-3+j*4.,w*2.,1.3,Color("af8d74"))
	for sign_x in [-1,1]:
		var u=44*sign_x
		box(u-6,-82,12,81,INK)
		box(u-4,-80,8,75,BLUE)
		for i in [-5,5]:box(u+i,-80,1,78,AMBER)
		for i in [-80,-70,-18,-5]:box(u-8,i,16,4,GOLD)
		jewel(u,-51,4,12,AQUA)
		var z=64*sign_x
		box(z-4,-47,8,43,DEEP)
		box(z-5,-46,10,3,GOLD)
		box(z-6,-6,12,5,AMBER)
		jewel(z,-52,5,8,GOLD)
		streamer(z,-40,42.,2.6,THREAD,-sign_x)
		lantern(z,-11,.7)
	# Armillary ring with counter-rotating engraved circles.
	disk(0,-38,37,DEEP)
	halo(0,-38,51,JADE,.69)
	for r in [36,33,28,20,9]:
		draw_target.draw_arc(Vector2(0,-38),r,0.,TAU,88,AMBER if r%2 else GOLD,1.2)
	for j in 24:
		var a=t*.28+j*TAU/24.
		var d=Vector2.from_angle(a)
		line(GOLD,d.x*31,d.y*31-38,d.x*34,d.y*34-38,.8)
		if j%3==0:jewel(d.x*31,d.y*31-38,1.9,2.5,AQUA)
	for j in 8:
		var a=-t*.39+j*TAU/8.
		jewel(cos(a)*24,sin(a)*24-38,1.6,2.4,AQUA)
	halo(0,-38,28,AQUA,.83)
	jewel(0,-38,5,15,AQUA)
	for i in range(2):
		var y0=-78-i*13
		var w=69.-i*10
		poly(DEEP,[-w,y0-14,-w+8,y0-5,-43,y0-3,0,y0-11,43,y0-3,w-8,y0-5,w,y0-14,w-3,y0,w-15,y0+6,-w+15,y0+6,-w+3,y0])
		trace(GOLD,[-w,y0-14,-w+8,y0-5,-43,y0-3,0,y0-11,43,y0-3,w-8,y0-5,w,y0-14],1.4)
		box(-w+12,y0+3,w*2-24,1,AMBER)
		for j in range(-7,8):jewel(j*6.,y0,1.5,1.6,GOLD)
	jewel(0,-96,6,9,AQUA)
	for j in range(22):
		var a=fposmod(t*.27+j*.738,1.)
		var u=sin(t*.49+j*8.34)*(32.+j*1.7)
		line(Color(MIST,sin(a*PI)*.54),u,-a*111,u,-a*111+6.)
	pose()

func lantern(x,y,s):
	halo(x,y,13*s,AMBER,.75)
	box(x-4*s,y-5*s,8*s,10*s,THREAD)
	box(x-3*s,y-5*s,6*s,10*s,CORAL)
	box(x-2*s,y-4*s,4*s,7*s,GOLD)
	box(x-1*s,y-3*s,2*s,5*s,GLOW)
	for v in [-6,5]:box(x-3*s,y+v*s,6*s,1*s,AMBER)
	line(GOLD,x,y+6*s,x+sin(t*6.+x)*1.6-1.6,y+10*s)

func sail(x,y,h,w,sway,back):
	var cotton=Color("ffb970") if not back else Color("a43834")
	var thread=Color("de4334") if not back else Color("86253a")
	var high=Color("ffeeb3") if not back else Color("ffac55")
	var coords=[]
	# Cut cloth into individually bulging horizontal panels, with a shared
	# spar at each seam. The free edge bends farther than the mast edge.
	for j in range(25):
		var u=j/24.
		var xa=x-14.*u+sin(PI*u)*(w*.23+sway*2.)
		var ya=y+u*h
		var xb=x+w*(.51+.49*u)+sin(u*PI)*(w*.23+sway*2.)
		var yb=y+u*h*.91-10.+sin(u*PI)*sway*3.
		coords.append([xa,ya,xb,yb])
	for j in 24:
		var a=coords[j]
		var b=coords[j+1]
		var tone=cotton.lerp(thread,.23+(j%4)*.1+sin(t*2.1+j*.23)*.07)
		if j<=1 or j>=22:tone=thread
		poly(tone,[a[0],a[1]-.3,a[2],a[3]-.3,b[2],b[3]+.3,b[0],b[1]+.3])
		if j%4==0:
			line(LACQUER,a[0]-2,a[1],a[2]+3,a[3],1.8)
			line(high,a[0]-1,a[1]-1,a[2]+2,a[3]-1,.65)
		line(thread,a[2]-4,a[3],b[2]-4,b[3],5.)
		line(GOLD,a[2]-2,a[3],b[2]-2,b[3],1.)
		line(high,a[0],a[1],b[0],b[1])
	var q=coords[-1]
	line(LACQUER,q[0]-3,q[1],q[2]+5,q[3],3.)
	line(GOLD,q[0],q[1]-1,q[2]+5,q[3]-1)
	if not back:
		var midway=coords[12]
		var u=(midway[0]+midway[2])*.5
		var v=(midway[1]+midway[3])*.5
		disk(u,v,17,thread)
		draw_target.draw_arc(Vector2(u,v),16,0.,TAU,40,GOLD,1.5)
		draw_target.draw_arc(Vector2(u,v),12,0.,TAU,40,high,.8)
		for i in 8:
			var angle=i*TAU/8.
			jewel(u+cos(angle)*11,v+sin(angle)*11,1.6,1.6,GOLD)
		jewel(u,v,4,9,GLOW)

func boat(x,y,zoom,slope):
	pose(x,y,zoom,slope)
	# Wake, mainmast and standing rig.
	for j in 23:
		var age=fposmod(t*.98+j*.517,1.)
		var sx=-85.-age*134.
		var sy=25.+sin(j*8.1+age*3.)*(4.+age*19.)+age*7.
		line(Color(AQUA,1.-age),sx,sy,sx+2.+age*11.,sy,.9)
		if j%5==0 and age<.67:sparkle(sx,sy,1,MIST)
	for mast in [[-89,-101],[-29,-145]]:
		var mx=mast[0]
		var top=mast[1]
		box(mx-3,top,6,-top+4,INK)
		box(mx-2,top,4,-top+4,WOOD)
		box(mx+1,top,1,-top+4,GOLD)
		for j in [7,16,44,70,93]:
			box(mx-4,top+j,8,2,AMBER)
		jewel(mx,top-3,4,7,GOLD)
		line(LACQUER,mx,top+3,-134,-8)
		line(LACQUER,mx,top+10,mx+135,2)
		line(AMBER,mx+1,top+10,mx+136,2,.6)
		streamer(mx,top+4,66. if mx==-29 else 43.,3.8,THREAD)
	sail(-88,-83,57.,40.,sin(t*4.),true)
	sail(-28,-126,84.,73.,sin(t*4.6),false)
	# Dragon-spined cabin and bay windows on the upper deck.
	box(-114,-31,54,33,WOOD)
	for i in range(5):
		var u=-112+i*10
		box(u,-30,8,27,LACQUER)
		box(u+1,-26,6,19,AMBER)
		for k in range(3):
			box(u+1,-26+k*6,6,5,GOLD)
			box(u+2,-25+k*6,4,3,GLOW)
		box(u+3,-28,1,23,WOOD)
	poly(DEEP,[-128,-43,-117,-38,-83,-47,-54,-37,-46,-41,-52,-31,-59,-29,-118,-29,-125,-34])
	trace(GOLD,[-128,-43,-117,-38,-83,-47,-54,-37,-46,-41],1.6)
	for k in range(12):
		var u=-115+k*5
		var v=-38.-(1.-absf(u+85.)/32.)*7.
		line(BLUE,u,v+1,u+(u+85.)*.16,-32,1.5)
	box(-117,-31,59,1,GOLD)
	jewel(-83,-46,3,5,AQUA)
	line(INK,-125,-34,-125,-20)
	lantern(-125,-16,1.)
	# The passengers move independently, with a short forward stride.
	var step=smoothstep(1.4,2.25,t)
	var walking=step>0. and step<1.
	People.draw(draw_target,22,Vector2(-44,1),2,0,.5)
	People.draw(draw_target,1,Vector2(18.+step*24.,0.),2,4+int(t*9.)%8 if walking else 0,.5)
	# Swept hull, golden plank ends, strakes and a carved whale's head.
	poly(INK,[-146,-13,-126,-2,-53,1,47,0,111,-8,139,-25,155,-27,144,-10,112,22,87,34,62,41,-64,41,-101,32,-129,10])
	poly(WOOD,[-139,-7,-117,3,1,7,107,-3,144,-20,115,10,88,31,63,36,-60,36,-99,27,-124,10])
	poly(LACQUER,[-136,-6,-117,8,-51,18,42,16,112,2,133,-11,110,15,61,31,-59,31,-102,23])
	trace(GOLD,[-142,-9,-120,3,-67,8,55,7,107,-2,144,-19],2.4)
	trace(AMBER,[-122,11,-83,20,-58,24,48,24,103,13,125,-1],1.5)
	trace(GOLD,[-88,29,-59,36,62,36,90,28,119,11],1.8)
	box(-53,39,115,3,DEEP)
	box(-48,40,97,1,AQUA)
	for i in range(-5,6):
		var dx=i*17
		var dy=16.-absf(i)*1.3
		jewel(dx,dy,5,4,GOLD)
		jewel(dx,dy,3,2,JADE)
	for i in range(-6,7):
		var u=i*15
		var v=-4.-absf(i)*.54
		line(LACQUER,u,v-5,u,4.,2.)
		jewel(u,v-4.,1.8,2.1,GOLD)
	trace(AMBER,[-116,-11,-67,-7,55,-7,103,-14],1.7)
	trace(GOLD,[-116,-12,-67,-8,55,-8,103,-15],.65)
	poly(DEEP,[99,-8,113,-20,103,-35,122,-30,133,-40,140,-31,155,-33,164,-20,152,-14,138,-15,123,2,106,14,111,3])
	trace(GOLD,[100,-8,115,-21,105,-34,122,-28,133,-39,141,-30,155,-32,163,-21,150,-16,140,-17],1.9)
	poly(JADE,[113,-12,125,-24,138,-25,124,-14,114,0,108,3])
	halo(145,-25,12,GOLD,.84)
	jewel(145,-25,5,3,AQUA)
	for k in [0,5]:
		trace(GOLD,[159,-19+k,169,-17+k,173,-21+k,175,-20+k],.7)
	line(WOOD,112,-21,112,-49,1.8)
	lantern(112,-47,1.1)
	streamer(-101,15.,61.,3.1,JADE)
	streamer(-116,6.,78.,2.3,THREAD)
	# Oscillating fins run from the two supports below the keel.
	for wing in [-1,1]:
		var root_x=-32.+wing*34.
		var angle=sin(t*4.2+wing*.6)
		for i in range(5):
			var u=root_x+i*5
			var v=24.+i
			var ext=42.-i*3.
			var down=10.+i*5.+angle*6.
			poly(DEEP,[u,v,u+8,v+2,u-ext+6,v+down+2,u-ext-8,v+down])
			poly(BLUE,[u,v+1,u+5,v+3,u-ext+1,v+down,u-ext-6,v+down])
			line(AQUA,u,v,u-ext-6,v+down,1.4)
		jewel(root_x+8,27,8,5,GOLD)
		jewel(root_x+8,27,4,3,JADE)
	halo(-119,13,20,AQUA,.45)
	pose()

func birds():
	for j in 7:
		var x=704.-t*88.+j*15.
		var y=139.-t*9.+absf(j-3.)*7.+sin(t*2.+j)*2.
		if x<0 or x>640:continue
		var v=sin(t*4.7+j*.9)*3.
		trace(INK,[x-6,y-2+v,x-3,y-1+v,x,y,x+3,y-1+v,x+6,y-2+v],1.)

func draw(g,elapsed:float):
	draw_target=g
	t=clampf(elapsed,0.,9.8)
	p=t/9.8
	wind=t*5.
	if not sky:build()
	atmosphere()
	distant()
	var approach=smoothstep(3.65,9.65,t)
	gateway(847.-approach*437.,226.-approach*26.,.62+approach*.91)
	pose()
	mist(t*159.,206.+sin(t*.73)*6.,1.28,Color("ffdfc9af"))
	birds()
	var depart=smoothstep(.0,2.9,t)
	var takeoff=smoothstep(1.5,5.8,t)
	var landing=smoothstep(6.4,9.8,t)
	var x=53.+depart*213.-takeoff*83.+landing*129.
	var y=298.-depart*61.-takeoff*14.-landing*53.+sin(t*2.3)*4.
	var zoom=1.57-depart*.29-takeoff*.29-landing*.69
	var tilt=-.12+sin(t*1.64)*.033+landing*.12
	boat(x,y,zoom,tilt)
	for j in range(58):
		var q=fposmod(j*13.723-t*(1.21+j%4*.2),11.)/11.
		var a=sin(q*PI)*.9
		var u=q*640.
		var v=fposmod(j*71.93+t*(8+j%5),348.)
		box(u,v,1.+j%3,1.,Color(GOLD,a))
		if j%7==0 and a>.67:sparkle(u,v,1.2,Color(GLOW,a))
	mist(t*238.,291.+sin(t)*7.,1.6,Color("f4efffd4"))
	# Passing wisps occlude both the ship and the nearer scenery.
	for j in range(3):
		var left=660.+j*433.-t*293.
		if left>640. or left < -702.:continue
		draw_target.draw_texture_rect(clouds[j],Rect2(left,157.+31.*j+sin(t)*11.,702,169),false,Color("fff4ee79"))
	wash(0,275,640,85,Color("11243b00"),Color("172749bb"))
	var fade_in=1.-smoothstep(0.,.55,t)
	var fade_out=smoothstep(9.08,9.8,t)
	if fade_in>0.:box(0,0,640,360,Color(INK,fade_in))
	if fade_out>0.:box(0,0,640,360,Color(GLOW,fade_out))
	draw_target.draw_set_transform(Vector2.ZERO,0.,Vector2.ONE)
	draw_target=null
