extends SceneTree
# Original pixel cutouts. Integer stamps make small isolated leaves, heavier
# interior boughs and a quiet, irregular sky silhouette at 30-36 pixels/metre.
const DEST="res://yunxiu/grove/"
var paper:Image
var rng:=RandomNumberGenerator.new()
var leaves:Array[Color]=[]
var bark:Array[Color]=[]
var species:=""
var stamps:=0
var trim:=Vector2.ONE
const PIGMENTS={
"camphor":"182c34 203a3c 224c45 2d5b48 386e50 50804e 74954e 9cac58 bdc96d dfdb88 f5e4a5",
"willow":"192f35 203f3c 245349 306649 49834f 60995c 78ad68 91be72 b1ce7d d3db8b e7e8a6",
"maple":"302335 50283b 762d37 973d33 b74730 d15b30 ee7631 f49039 ffa848 fdb35b ffd48c",
"bamboo":"152e32 193737 204737 285943 3a6945 557f4b 74944f 92a35a aec367 d7d877 f0e19c",
"pine":"192634 1e343b 244342 20514b 286153 397354 4c845f 71965f 9eb568 c4ce78 dfdb8d",
"plum":"422b43 63364b 85435b 9d5065 b76376 d87e85 e99593 f3aa9d f9c6b0 ffdabf fff1dc"
}
func palette(code:String)->Array[Color]:
	var out:Array[Color]=[]
	for swatch in code.split(" "):out.append(Color(swatch))
	return out

func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	bark=palette("211e2b 302432 3c303a 523a39 67473c 825846 966b51 b1845c cb9a68")
	for key in PIGMENTS:
		species=key
		leaves=palette(PIGMENTS[key])
		rng.seed=850713+key.hash()
		paper=Image.create(192,192,false,Image.FORMAT_RGBA8)
		trim=Vector2.ONE
		if key=="willow":trim=Vector2(.862,.972)
		if key=="pine":trim=Vector2(.883,1.)
		if key=="bamboo":trim=Vector2(.84,.817)
		match key:
			"bamboo":bamboo()
			"pine":pine()
			"willow":willow()
			_:crown()
		var used:=paper.get_used_rect()
		print(key," ",used," pixels ",stamps)
		if paper.save_png(DEST+key+".png")!=OK:
			quit(2)
			return
	make_herbs()
	quit(0)

func R(a:float,b:float)->float:return rng.randf_range(a,b)
func I(a:int,b:int)->int:return rng.randi_range(a,b)
func leaf(v:float)->Color:return leaves[clampi(roundi(v),0,leaves.size()-1)]
func mark(p:Vector2,c:Color)->void:
	var at:=Vector2(96.,185.)
	var q:=Vector2i(((p-at)*trim+at).round())
	if q.x<1 or q.x>paper.get_width()-2 or q.y<1 or q.y>paper.get_height()-2:return
	paper.set_pixelv(q,c)
	stamps+=1
func line(a:Vector2,b:Vector2,c:Color)->void:
	var n:=maxi(1,ceili(maxf(absf(a.x-b.x),absf(a.y-b.y))))
	for i in n+1:mark(a.lerp(b,float(i)/n),c)

func limb(points:Array,from:float,to:float,tint:=0)->void:
	var list:Array[Vector2]=[]
	for pt in points:list.append(Vector2(pt[0],pt[1]))
	for i in range(1,list.size()):
		var a:=list[i-1]
		var b:=list[i]
		var edge:=(b-a).normalized().orthogonal()
		if edge.x<-.01:edge=-edge
		var count:=maxi(2,roundi(a.distance_to(b)*2.))
		for j in count+1:
			var s:=float(j)/count
			var t:=(i-1+s)/(list.size()-1)
			var size:=lerpf(from,to,t)
			var mid:=a.lerp(b,s)
			for u in range(-ceili(size),ceili(size)+1):
				var f:=u/(size+.01)
				var groove:=.89*sin(u*2.67+i*.7+t*13.)+.87*sin(u+t*41.)
				var value:=4.2-1.3*f-absf(f)*1.46+groove+tint
				if absf(f)>.9:value=1. if f<0. else .0
				if size<1.56:value=1.+tint
				mark(mid+edge*u,bark[clampi(roundi(value),0,8)])
		if from>=3.2:
			var p:=a.lerp(b,.46)
			for j in 4:
				var u:=p+Vector2(I(-2,1),I(-3,3))
				line(u,u+Vector2(1.,-1.),leaf(I(1,3)))
func roots(x:int)->void:
	for d in [-1,1]:
		limb([[x,166],[x+d*6,177],[x+d*14,182],[x+d*23,183]],4.1,.1)
		limb([[x+2*d,172],[x+d*6,181],[x+d*12,185]],3.,.1)
	for i in 41:
		var o:=Vector2(x+I(-23,22),I(181,185))
		line(o,o+Vector2(I(-3,3),I(-6,-2)),leaf(I(0,4)))
func bud(p:Vector2,col:float,dir:int,style:=0)->void:
	var c:=leaf(col)
	if style==0:
		mark(p,c)
		mark(p+Vector2(dir,0),c)
		if rng.randf()<.79:
			mark(p+Vector2(dir*2,-1),c)
			mark(p+Vector2(dir,-1),leaf(col+.85))
		if rng.randf()<.56:mark(p+Vector2(0,1),leaf(col-1.))
	else:
		line(p,p+Vector2(dir*I(2,4),I(-2,-1)),c)
		mark(p+Vector2(0,1),leaf(col-1.))
		line(p,p+Vector2(-dir*I(1,3),-1),leaf(col+.67))

func pad(cx:float,cy:float,rx:float,ry:float,tone:float,style:=0)->void:
	# Scallop clusters with space between the underside and the next bough.
	var area:=rx*ry
	var clumps:Array[Vector4]=[]
	for i in range(ceili(area*.069)+9):
		var a:=R(0.,TAU)
		var radius:=sqrt(rng.randf())
		var u:=cos(a)*radius
		var v:=sin(a)*radius
		var r:=R(.59,1.26)*clampf(ry*.39,2.83,7.26)
		var value:=tone+(.34-u)*.83-v*2.13+R(-1.58,.93)
		clumps.append(Vector4(cx+u*rx,cy+v*ry,r,value))
	clumps.sort_custom(func(a,b):return a.w<b.w)
	for clump in clumps:
		var r:=clump.z
		var p:=Vector2(clump.x,clump.y)
		var rise:=r*(.71 if style==0 else .491)
		for y in range(-roundi(rise),roundi(rise)+1):
			var width:=r*sqrt(maxf(0.,1.-float(y*y)/(rise*rise)))
			var tint:=clump.w-1.37-float(y)/rise
			line(p+Vector2(-width*.83,y),p+Vector2(width,y),leaf(tint))
		for j in range(ceili(r*2.64)):
			var a:=R(0,TAU)
			var k:=R(.52,1.27)
			var v:=Vector2(cos(a)*r,sin(a)*rise)*k
			bud(p+v,clump.w-sin(a)*1.28+R(-1.26,.81),-1 if cos(a)<0. else 1,style)
	for i in range(ceili(rx*.77)):
		var a:=R(0.,TAU)
		var p:=Vector2(cx+rx*1.152*cos(a),cy+ry*1.24*sin(a))
		bud(p,tone-1.3*sin(a)+R(-2.,1.),1 if p.x>=cx else -1,style)

func crown()->void:
	var lean:=8 if species=="maple" else -6 if species=="plum" else 0
	# Dark foliage behind the fork.
	for a in [[58,95,31,22],[114,83,45,22],[88,55,36,19],[53,73,31,13]]:
		pad(a[0]+lean*.42,a[1],a[2],a[3],1.08)
	limb([[96,183],[97+lean,162],[91+lean,145],[86,124],[97,105],[93,76],[88,47],[94,30]],9.3,.46)
	limb([[91+lean,146],[76,132],[68,117],[58,115],[31,107],[25,92]],4.7,.42)
	limb([[71,122],[64,102],[59,83],[43,71]],3.3,.4)
	limb([[92+lean,152],[103,135],[126,124],[137,102],[159,85]],5.8,.26)
	limb([[117,128],[143,117],[157,119],[171,103]],2.87,.5)
	limb([[90,117],[72,102],[77,77],[58,56],[60,28]],4.8,.64)
	limb([[92,109],[120,91],[127,71],[142,64],[147,44]],3.94,.45)
	limb([[93,87],[102,61],[122,48],[122,31]],2.63,.4)
	limb([[66,96],[48,97],[31,88],[20,83]],2.1,.3)
	limb([[91+lean,144],[96+lean,155],[91,167],[96,185]],3.,.51,-1)
	roots(96)
	var groups=[
		[36,103,21,10,2.8],[65,112,19,9,3.1],[142,104,23,13,2.67],[120,94,19,13,2.64],[164,94,14,11,3.1],
		[48,77,24,16,3.08],[26,84,11,12,3.7],[144,71,24,16,3.73],[91,84,23,12,3.15],
		[74,56,35,17,4.42],[35,59,17,12,4.9],[56,42,18,13,4.97],[135,52,20,17,4.07],
		[108,39,29,18,5.29],[80,31,23,16,5.48],[92,19,13,7,5.87],
		[58,91,18,8,4.],[122,78,16,9,4.71],[102,61,23,13,5.52],[154,82,13,9,4.91],[80,79,13,8,5.08]
	]
	for a in groups:
		var v:=.803 if species=="plum" else .93 if species=="maple" else 1.
		pad(a[0]+R(-3.,3.),a[1]+R(-3.,3.),a[2]*v,a[3]*v,a[4])

func willow()->void:
	for i in 7:
		pad(37+i*18,62+I(-11,9),13.,17.,1.74)
	limb([[96,184],[89,165],[93,147],[111,128],[107,104],[86,80],[97,57],[117,39]],8.4,.4)
	limb([[102,144],[124,113],[138,78],[149,68],[153,53]],3.17,.6)
	limb([[99,141],[90,113],[60,94],[43,62]],3.93,.48)
	limb([[99,115],[86,89],[61,66],[56,37]],3.2,.54)
	limb([[107,103],[127,71],[125,51],[113,24]],3.51,.23)
	roots(96)
	for i in 17:
		var x:=16.+i*9.91
		var t:=(x-96.)/84.
		var y:=30.+t*t*46.+R(-8.,5.)
		var w:=R(10.,18.)
		var end:=R(111.,150.)-36.*(1.-absf(t))
		pad(x,y,w,R(9.,17.),R(3.,5.6))
		for j in 10:
			var base:=x+R(-w*.79,w*.79)
			var drift:=R(-4.,8.)
			var h:=maxf(10.,end-y+R(-29.,24.))
			var hue:=R(2.58,6.)+.613*float(j%2)
			var angle:=R(0.,TAU)
			for k in range(roundi(h)):
				var u:=k/h
				var a:=base+drift*u+sin(angle+u*4.46)*1.89+2.95*u*u
				var p:=Vector2(a,y+k)
				mark(p,leaf(hue-2.*u))
				if k%2==1 and rng.randf()<1.1-.31*u:
					var signx:=(-1 if I(0,1)==1 else 1)
					var tip:=p+Vector2(signx*I(1,3),I(1,3))
					line(p,tip,leaf(hue+R(-1.3,1.9)-1.3*u))
					mark(tip,leaf(hue+1.74-u))
	for a in [[52,49,17,10],[79,34,22,13],[105,31,18,13],[145,62,16,8],[121,48,16,8]]:
		pad(a[0],a[1],a[2],a[3],5.73)
func pine()->void:
	limb([[96,185],[90,160],[91,134],[104,119],[111,95],[108,68],[95,43],[95,22]],7.7,.46)
	roots(96)
	var arms=[
		[95,150,55,135,46,122,32,8],
		[89,147,124,142,136,127,28,8],
		[104,112,150,101,148,93,24,9],
		[99,124,72,106,50,92,31,10],
		[111,102,100,92,90,75,29,8],
		[108,88,134,74,143,55,21,8],
		[104,69,79,67,61,54,25,9],
		[109,91,124,80,114,64,26,8],
		[109,66,101,51,91,30,23,12]
	]
	var j:=0
	for a in arms:
		limb([[a[0],a[1]],[a[2],a[3]],[a[4],a[5]]],3.1,.72)
		for s in range(-1,2):
			var x:float=a[4]+a[6]*.47*s
			var y:float=a[5]+absf(s)*4.
			limb([[a[2],a[3]],[x,y]],1.47,.42)
			pad(x,y+4.,a[6]*.657,a[7]*.678,1.61+.145*j,1)
		pad(a[4],a[5]-3.,a[6]*.84,a[7],3.77+.224*j,1)
		j+=1
	pad(94,20,14,6,5.8,1)

func bamboo()->void:
	for j in 11:
		var x:=R(66.,126.)
		var p:=Vector2(x,184.)
		var turn:=(x-96.)*.0078+R(-.122,.093)
		var hue:=R(2.34,5.51)
		var n:=I(9,13)
		for t in n:
			var dest:=p+Vector2(turn*13.,-R(10.9,13.8))
			var width:=3.1*(1.-.63*float(t)/n)
			for a in range(-roundi(width),roundi(width)+1):
				line(p+Vector2(a,0),dest+Vector2(a,0),leaf(hue+a*.916))
			line(dest-Vector2(width,0),dest+Vector2(width,0),leaf(hue-1.74))
			line(dest-Vector2(width,1),dest+Vector2(width,-1),leaf(hue+1.87))
			if t>1 and (t%2==0 or t==n-1):
				var side:=1 if (t/2+j)%2==0 else -1
				var tip:=dest+Vector2(side*R(9.,24.),-R(7.,18.))
				line(dest,tip,leaf(hue-1.))
				for k in 16:
					var origin:=tip.lerp(dest,R(0.,.53))
					var delta:=Vector2(R(-12.,16.),R(-9.,19.))
					var a:=origin+delta*.511-Vector2(0,3)
					var c:=leaf(hue+R(-1.84,2.74))
					line(origin,a,c)
					line(a,origin+delta,c)
					line(origin+delta*.151,a-Vector2(.98,0),c)
					line(a-Vector2(.98,0),origin+delta*.875,c)
			p=dest
	roots(96)
func make_herbs()->void:
	trim=Vector2.ONE
	# Self-contained single-object cutouts, each with the same centre sole.
	for kind in ["sedge","pampas","anemone","iris","fern","millet","wheat","mugwort","azalea","aster"]:
		var size:=64 if kind in ["millet","wheat"] else 48
		paper=Image.create(size,size,false,Image.FORMAT_RGBA8)
		var c:=size*.5
		var base:=Vector2(c,size-2)
		leaves=palette(PIGMENTS.camphor)
		if size==64:
			leaves=palette("714234 905333 9c652f b37c33 cd9342 d4a555 e2b660 f7cd71 fed88a ffe09d fff0c1")
		for j in range(31 if size==64 else 19):
			var v:=R(-1.,1.)
			var frac:=float(j)/(31. if size==64 else 19.)
			var start:=base+Vector2(v*c*(.839 if size==64 else .428),-I(0,2))
			var tip:=start+Vector2(v*R(3.,13.),-R(size*.337,size*(.794 if size==64 else .624))+absf(v)*5.)
			var m:=start.lerp(tip,.684)-Vector2(v*4.,4.)
			var t:=2.8+frac*1.8+R(-1.5,1.71)
			line(start,m,leaf(t))
			line(m,tip,leaf(t+1.15))
			line(start+Vector2(1,0),m+Vector2(1,0),leaf(t+1.))
			if kind in ["fern","mugwort"]:
				for i in 6:
					bud(start.lerp(tip,.28+i*.126),t+i*.27,1 if i%2 else -1)
			if j%3==0 or size==64:
				if kind in ["sedge","mugwort","fern"]:continue
				var end:=tip+Vector2(v*1.1,-R(3.,7.))
				if kind=="pampas":end.y-=4.
				line(tip,end,leaf(t+2.))
				if size==64 or kind=="pampas":
					var hue:=R(5.1,8.1)
					for b in 7:
						var head:=tip.lerp(end,b/6.)
						var q:=head+Vector2((-1 if b%2 else 1)*2.,-2.)
						var pigment:=leaf(hue+b*.22) if size==64 else Color("e2c785")
						line(head,q,pigment)
						if b>=3:mark(q+Vector2(0,-1),Color("fff0ba"))
				else:
					var color:Color={"iris":Color("9fa0ee"),"anemone":Color("fff3c1"),"azalea":Color("ed6570"),"aster":Color("f7b532")}[kind]
					for i in 5:
						line(end,end+Vector2.RIGHT.rotated(i*TAU/5.)*2.12,color if i<3 else color.lightened(.364))
					mark(end,Color("e38225"))
		if paper.save_png(DEST+kind+".png")!=OK:push_error(kind)
