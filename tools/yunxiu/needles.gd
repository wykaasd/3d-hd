extends "res://tools/yunxiu/woodland.gd"
## Two individual sprays on a 128-square atlas. The same palette as the
## valley floor, lit independently in each radial fan on the ridge trees.

func _initialize()->void:
	leaves=palette(PIGMENTS.pine)
	paper=Image.create(128,128,false,Image.FORMAT_RGBA8)
	rng.seed=437016
	for k in 2:
		var y:=31.+k*64.
		for j in 4:
			var dir:=1 if j%2 else -1
			var p:=Vector2(64+dir*R(16.,40.),y+R(1.,10.))
			line(Vector2(64,y+11),p,leaf(.5))
		for j in [-1,1,0]:
			var rise:float=1.+absf(j)*5.
			pad(63.+j*25.,y+rise,21.6,R(7.1,10.4),2.36+.4*k,1)
		for j in [1,-1,0]:
			var off:float=-10.+absf(j)*R(2.,9.)
			pad(60.+j*24.,y+off,20.,R(6.56,9.04),R(4.04,5.31)+.35*k,1)
		pad(R(36.,77.),y-13.,14.,4.04,5.91,1)
	# Clear the gutters to prevent adjoining fans from leaking across mip levels.
	for row in [0,1,2,61,62,63,64,65,66,125,126,127]:
		paper.fill_rect(Rect2i(0,row,128,1),Color.TRANSPARENT)
	quit(paper.save_png("res://yunxiu/swatch/Needles.png"))
