extends RefCounted
## Small original pixel tiles. Built on the first visit, then shared by the canvas.
var pic:Image
var rng=RandomNumberGenerator.new()
var landscape
var plots=[]
var plants=[]

func rect(x,y,w,h,c):
	pic.fill_rect(Rect2i(roundi(x),roundi(y),int(w),int(h)),Color(c))

func oval(x,y,w,h,c):
	for off in range(-h+1,h):
		var span=roundi(w*sqrt(1.-float(off*off)/(h*h)))
		rect(x-span,y+off,span*2+1,1,c)

func stroke(x,y,u,v,c,n=1):
	var length=maxi(1,maxi(abs(x-u),abs(y-v)))
	for j in length+1:
		rect(lerpf(x,u,float(j)/length),lerpf(y,v,float(j)/length),n,n,c)

func rand(a,b):
	return rng.randi_range(a,b)

func pine(x,y,h,pale=false):
	var dark="426669" if pale else "1e4943"
	var mid="568277" if pale else "346255"
	var bright="90ad85" if pale else "68915b"
	rect(x-1,y-h,3,h,"544e40")
	for i in range(7):
		var v=y-h+i*h*.112
		var w=2+floori((i+1)*.042*h)
		for side in [-1,1]:
			var t=v+rand(1,3)
			stroke(x,t-4,x+w*side,t+2,dark,2)
			for j in w:
				var k=x+side*j
				var yy=t+floori(j*.5)+rand(-1,1)
				rect(k,yy-3,2,5,dark)
				rect(k,yy-4,2,3,mid)
				if j%3:rect(k,yy-4,1,1,bright)

func bush(x,y,w):
	oval(x,y,w,roundi(w*.54),"204538")
	for i in 9:
		var a=x+rand(-w,w)
		var b=y-rand(0,roundi(w*.5))
		oval(a,b,5,4,"386043" if i<4 else "48763e")
		oval(a,b-2,4,2,"658a40" if i<6 else "8da844")
		rect(a-1,b-4,4,1,"c0c450")

func hut(x,y):
	rect(x-27,y-22,55,23,"643924")
	rect(x-25,y-21,51,20,"b47740")
	for a in range(-24,25,8):
		rect(x+a,y-18,7,14,"f1c589" if a<-9 else "80503a")
		rect(x+a,y-20,2,20,"613a2a")
	for j in range(4):
		rect(x-23,y-19+j*4,12,1,"8b5540")
	rect(x+3,y-14,10,14,"403329")
	rect(x+17,y-12,6,6,"ffe290")
	for j in 17:
		var w=14+int(j*1.15)
		rect(x-w,y-37+j,w*2,2,"344449")
		for k in range(-w,w,4):rect(x+k,y-37+j,2,1,"53737a" if j%3 else "739193")
	for side in [-1,1]:
		stroke(x+32*side,y-21,x+37*side,y-25,"293f48",2)
		stroke(x+13*side,y-37,x+16*side,y-40,"243c48",2)
		rect(x+26*side,y-19,1,4,"673222")
		oval(x+26*side,y-14,3,4,"bd5027")
		rect(x+26*side-1,y-16,2,5,"ffbb59")
	rect(x-13,y-38,28,2,"8da6a1")
	rect(x-32,y-20,66,3,"293834")
	rect(x-30,y,61,3,"765e45")

func scenery():
	pic=Image.create(640,360,false,Image.FORMAT_RGBA8)
	for y in 90:
		var f=y/90.
		pic.fill_rect(Rect2i(0,y,640,1),Color("4793a9").lerp(Color("ffe6a9"),f))
	oval(264,25,19,19,"ffe5a1")
	oval(264,25,15,15,"fff2b8")
	for i in 19:
		var x=rand(0,410)
		var y=rand(4,36)
		rect(x,y,rand(8,41),1,"f9e8c5")
		rect(x+12,y-2,rand(3,13),2,"ffecd0")
	for layer in 3:
		for x in 425:
			var t=x+layer*81.
			var y=int(39+12*layer+sin(t*.063)*6+cos(t*.113)*3+sin(t*.036)*7+rand(-1,1))
			rect(x,y,1,92-y,["84a6a1","689b90","467c73"][layer])
			if layer==2 and x%5==0:rect(x,y-2,1,4,"467c73")
	rect(0,68,640,29,"7eb69b")
	for i in 95:rect(rand(0,420),rand(68,84),rand(3,25),1,"aed5a1")
	for i in 22:rect(rand(241,276),rand(68,83),rand(2,13),1,"ffeba3")
	for j in 22:
		var x=rand(0,193)
		pine(x,74,rand(11,38),true)
	for j in 12:pine(rand(310,425),74,rand(17,39),true)
	hut(125,77)
	hut(59,83)
	hut(365,79)
	for j in 8:
		var x=rand(279,316)
		pine(x,83,rand(26,56))
	for i in range(90,360):rect(0,i,640,1,"7f993f" if i<180 else "637f35")
	rect(0,83,640,9,"a3b352")
	for i in 3700:
		var x=rand(0,421)
		var y=rand(85,332)
		var color=["91a544","526c38","7a8b3e","b0ba52","4d673e"][i%5]
		rect(x,y,rand(1,6),rand(1,2),color)
		if i%11==0:
			rect(x,y-1,1,3,"bdd15e")
			rect(x+2,y,1,2,"bfd362")
	for x in range(0,410,16):
		for j in 2:
			rect(x,78+j*6,17,3,"65402b")
			rect(x,78+j*6,17,1,"d3954e")
		rect(x,74,4,17,"68432e")
		rect(x,75,2,14,"c18245")
		rect(x,74,4,2,"fed888")
		if x%48==0:bush(x,88,8)
	for side in [0,1]:
		var x=7+side*392
		for y in range(95,314,20):
			bush(x+rand(-3,3),y,rand(7,12))
			for k in 6:
				rect(x+rand(-9,9),y+rand(-3,5),2,2,["ffe07b","fca055","fff5bf"][k%3])
	for i in range(0,407,27):bush(i,301+rand(-4,4),13)
	rect(0,307,640,53,"162f2b")
	landscape=ImageTexture.create_from_image(pic)

func plot(wet):
	pic=Image.create(86,52,false,Image.FORMAT_RGBA8)
	var palette=["714331","995331","b47540","d28b4b","edb469"] if not wet else ["50343b","663d37","89513c","98624c","bf8361"]
	for layer in 4:
		var k=layer*2
		var color=["425633","553521",palette[4],palette[1]][layer]
		rect(2+k,k,82-k*2,51-k*2,color)
		rect(k,2+k,86-k*2,47-k*2,color)
	for y in range(8,45,9):
		rect(6,y,74,4,palette[2])
		for j in 16:
			rect(rand(7,74),y+rand(-1,4),rand(2,5),1,palette[rand(1,3)])
		rect(7,y+5,72,1,palette[0])
	for i in 76:rect(rand(6,78),rand(6,43),rand(1,2),1,palette[rand(0,3)])
	for i in 30:
		var x=rand(2,80)
		var y=rand(1,3) if i%2 else rand(45,47)
		rect(x,y,rand(1,4),1,"ffc677" if i%3 else palette[2])
	if wet:
		for i in 13:rect(rand(9,74),rand(9,41),4,1,"d39977" if i%2 else "7aa4a4")
	plots.append(ImageTexture.create_from_image(pic))

func petal(id,x,y):
	var col=[["457971","fffbcc","ffd54a"],["7c3230","ff6e37","ffcc53"],["3a4687","988eff","6cf6ff"],["99572b","ffb337","fff69b"]][id]
	if id==3:
		for j in 6:
			var a=x+int(j*.55)
			var b=y-j
			rect(a-1,b,3,2,col[0])
			rect(a-1 if j%2 else a,b,2,1,col[1])
			rect(a,b-1,1,1,col[2])
		return
	if id==1:
		oval(x,y,4,4,col[0])
		oval(x,y-1,3,3,col[1])
		rect(x-2,y-2,2,1,col[2])
		rect(x,y-4,2,1,"83bc44")
		return
	for dx in [-1,1]:
		for dy in [-1,1]:
			oval(x+dx*2,y+dy,2,3,col[0])
			rect(x+dx*2-1,y+dy*2-1,3,2,col[1])
			rect(x+dx*3,y+dy*3,1,1,"fff6d4")
	rect(x-1,y-1,3,3,"d08431" if not id else "46429e")
	rect(x-1,y-1,2,2,col[2])

func herb(id,phase):
	pic=Image.create(40,40,false,Image.FORMAT_RGBA8)
	var mid=["60b748","9cb832","3aafa0","bfb63b"][id]
	var high=["d0f779","f8dc54","85f0b7","fff088"][id]
	var low=["275332","4a5628","184352","6b6423"][id]
	for k in [0,2,1]:
		var x=20+(k-1)*(5+phase*2)
		var y=29-phase*8+(4 if k!=1 else 0)
		stroke(19,37,x,y,low,3)
		stroke(20,36,x+1,y,mid)
		for j in range(2+phase):
			var xx=roundi(lerpf(20,x,j*.18))
			var yy=35-j*(3+phase)
			var sign_x=-1 if (j+k)%2 else 1
			var tx=xx+sign_x*(4+phase*2)
			var ty=yy-(2+phase)
			stroke(xx-1,yy,tx-1,ty,low,3)
			stroke(xx,yy,tx,ty,mid,2)
			stroke(xx,yy-1,tx,ty-1,high)
			rect(tx,ty-2,1,1,high)
		if phase==2:petal(id,x,y)
		elif phase==1:
			oval(x,y,2,3,low)
			rect(x-1,y-2,3,3,high)
	plants.append(ImageTexture.create_from_image(pic))

func prepare():
	if landscape:return
	rng.seed=34217
	scenery()
	plot(false)
	plot(true)
	for i in 4:
		for j in 3:herb(i,j)
	pic=null
