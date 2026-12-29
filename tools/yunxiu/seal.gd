extends SceneTree
## Draw the Cloud Pass game icon from pixel coordinates. No font or input file.
const C=["102331","172c35","295164","4a8389","68adb2","9fccc0","ffcf7c",
		"fff2c2","ffe195","e57442","b2382a","622231","307277","11404b",
		"82d7be","eaaa55","b69869","1d3742"]
var art:=Image.create(64,64,false,Image.FORMAT_RGBA8)
var inks:Array[Color]=[]

func stroke(y:int,x:int,z:int,c:int)->void:
	for u in range(maxi(0,x),mini(64,z+1)):
		if y>=0 and y<64:art.set_pixel(u,y,inks[c])

func box(x:int,y:int,w:int,h:int,c:int)->void:
	for v in range(y,y+h):stroke(v,x,x+w-1,c)

func disc(x:int,y:int,r:int,c:int)->void:
	for v in range(-r,r+1):
		var w:=floori(sqrt(float(r*r-v*v))+.33)
		stroke(y+v,x-w,x+w,c)

func pine(x:int,y:int,r:int,c:int)->void:
	box(x,y-2*r,2,2*r,c)
	for v in 6:
		var w:=roundi((2+v*.54)*r/6.)
		var h:=y-roundi(r*(2.7-.37*v))
		for j in 3:
			stroke(h+j,maxi(3,x-w-j+1),mini(60,x+w+j-1),c)

func _initialize()->void:
	for swatch in C:inks.append(Color(swatch))
	for y in 64:
		var corner:=maxi(0,9-mini(63-y,y))
		var inset:=[0,0,0,0,1,1,2,3,5,7][corner] as int
		stroke(y,inset,63-inset,0)
		if y in [0,63]:continue
		inset+=1
		stroke(y,inset,63-inset,6 if y<26 else 16)
		if y in [1,62]:continue
		inset+=1
		stroke(y,inset,63-inset,0)
		if y<4 or y>=60:continue
		stroke(y,inset+2,61-inset,3 if y<10 else 4 if y<17 else 5 if y<25 else 8 if y<41 else 13)
	disc(37,21,13,6)
	disc(37,21,11,7)
	for piece in [[7,17,20],[12,16,24],[19,14,31],[39,19,55],[45,17,51],[29,25,38],[27,26,33]]:
		stroke(piece[1],piece[0],piece[2],7)
	for x in range(4,60):
		var y:=mini(17+roundi(absf(x-19)*1.08),24+abs(x-30))
		y=mini(y,15+roundi(absf(x-51)*1.28))
		if y<36:
			box(x,y,1,38-y,3)
			if x<19 or x>=36 and x<51:box(x,y,1,4,5)
		y=mini(21+roundi(absf(x-13)*.76),22+roundi(absf(x-49)*1.17))
		if y<42:
			box(x,y,1,42-y,2)
			if x>49 or x>13 and x<31:box(x,y,1,4,12)
		if x<25 or x>40:
			box(x,32+(x%4),1,9-(x%4),13)
	for y in range(40,60):
		var w:=[25,26,27,22,25,20,23,26,24,21,22,20,22,24,21,16,13,16,12,10][y-40] as int
		stroke(y,32-w,32+w,12 if y<51 else 2)
		if y%3!=2:stroke(y,31-(y*7%5),35+(y*9%5),8 if y<49 else 6)
		if y%3==1:
			stroke(y,14+y%6,18+y%5,4)
			stroke(y,42+y%4,47+y%6,14)
	pine(7,43,9,1)
	pine(53,40,6,13)
	pine(57,47,11,1)
	pine(13,43,5,13)
	for x in range(4,60):
		var d:=absf(31.5-x)
		var y:=33+floori(d*d*.011)
		var leg:=maxi(0,roundi(d-17.)*2)
		box(x,y,1,mini(9+leg,51-y),0)
		box(x,y+1,1,2,10)
		stroke(y,x,x,9)
		if x%5==1:
			box(x,y-1,1,7,11)
			stroke(y-1,x,x,15)
		box(x,y+4,1,3,10)
		stroke(y+4,x,x,6)
		stroke(y+7,x,x,11)
	for x in [15,48]:
		box(x-1,28,3,15,0)
		box(x,29,1,12,9)
		box(x-3,26,7,6,0)
		box(x-2,27,5,4,15)
		box(x-1,33,3,1,10)
		box(x-1,27,3,3,7)
		box(x-4,25,9,1,0)
		box(x-2,24,5,1,1)
		box(x,23,1,1,6)
	for x in [6,10,13,50,53,57]:
		disc(x,48+(x%3)*2,3,1)
		box(x-2,46+x%3*2,4,1,3)
	for bird in [[23,11],[27,14]]:
		var u:int=bird[0]
		var v:int=bird[1]
		stroke(v,u-2,u-1,1)
		stroke(v,u+1,u+2,1)
		stroke(v+1,u,u,1)
	var icon:=art.duplicate() as Image
	icon.resize(256,256,Image.INTERPOLATE_NEAREST)
	if icon.save_png("res://yunxiu/seal.png")!=OK:
		quit(1)
		return
	var dir:=OS.get_environment("RESULTS")
	if dir:
		var sizes:=[16,24,32,48,64,128,256]
		var file:=FileAccess.open(dir.path_join("yunxiu.ico"),FileAccess.WRITE)
		file.store_16(0)
		file.store_16(1)
		file.store_16(sizes.size())
		var offset:=6+16*sizes.size()
		var data:=PackedByteArray()
		for scale in sizes:
			var tile:=icon.duplicate() as Image
			tile.resize(scale,scale,Image.INTERPOLATE_LANCZOS if scale<64 else Image.INTERPOLATE_NEAREST)
			var png:=tile.save_png_to_buffer()
			file.store_8(scale%256)
			file.store_8(scale%256)
			file.store_16(0)
			file.store_16(1)
			file.store_16(32)
			file.store_32(png.size())
			file.store_32(offset+data.size())
			data.append_array(png)
		file.store_buffer(data)
		file.close()
	quit()
