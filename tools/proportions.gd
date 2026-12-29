extends RefCounted
## Art rig for the 80 x 112 refined pack. Values are in texture pixels.
## These anchors belong to the individual drawings, not to actor slots.
const SOURCE := "res://tools/cast_source/standing.png"
const SOLE := 106
const JUNIORS := [58,59] # Lin Xiaozhu and Shitou share Ahe's story cohort.
const JAWS := {
	4:35,20:35,28:33,32:33,33:37,58:36,59:36,63:38,79:30,89:32,108:29,
	117:36,129:26,132:29,145:30,165:38,168:38,177:34,188:32,190:31
}
# Hair mass is not face width. Do not shrink straw hats, long braids,
# hairpins or large side knots as if they were part of the skull.
const HEAD_WIDTH := {
	4:1.05,20:.95,28:1.,32:.84,33:.86,58:.82,59:.89,63:.845,79:1.,
	89:.98,108:.84,117:.96,129:1.10,132:1.20,145:.95,165:.81,168:.83,
	177:.95,188:.93,190:.9,173:.97,153:1.,77:.94,151:.96,164:.86
}
const BODY_WIDTH := {132:1.14,63:.94,58:.97,59:1.1,108:.91,188:.94,28:.95}
const SASH := {132:61,63:62,58:78,59:78,108:75,188:77,33:80,32:76,117:62,28:63,79:60}
var stature:int
var crown:int
var chin:int
var waist:int
var jaw:int
var belt:int
var head_x:float
var body_x:float
var source_y:=PackedInt32Array()
var scale_x:=PackedFloat32Array()

func _init(pic:Image,id:int):
	crown=pic.get_used_rect().position.y
	var child:=crown==25
	var teen:=crown==13 or id in JUNIORS
	stature=91 if teen else 78 if child else 96
	var best:=INF
	var neck:=32
	# Locate the collar between the jaw and the shoulder. Score the
	# connected central run so long hair doesn't force a low neckline.
	for y in range(crown+25,crown+39):
		var l:=43
		var r:=43
		while l>0 and pic.get_pixel(l-1,y).a>.5:l-=1
		while r<79 and pic.get_pixel(r+1,y).a>.5:r+=1
		var score:=float(r-l)+.5*absf(y-crown-32.)
		if r-l<8:score+=30.
		if score<best:
			neck=y-crown
			best=score
	chin=crown+int(JAWS.get(id,neck))
	waist=int(SASH.get(id,roundi(lerpf(chin,SOLE,.34))))
	# Use three separate vertical spans; retain the widths of individual
	# robes and preserve the soles when the character shifts weight.
	jaw=SOLE-stature+(33 if teen else 30 if child else 34)
	belt=64 if teen else 72 if child else 62
	var mass:=0.
	for y in range(chin-17,chin-5):
		var n:=0
		for x in range(14,66):
			if pic.get_pixel(x,y).a>.5:n+=1
		mass+=n/12.
	var narrow:bool=(id>=119 and id<=150) or id>=191
	var typical:=1.10 if narrow else .935
	var width:=lerpf(typical,clampf(34./maxf(mass,1.),.79,1.22),.49)
	head_x=HEAD_WIDTH.get(id,width)
	var shoulder:=0
	for y in range(chin+9,waist+8):
		var a:=0
		for x in range(8,72):
			if pic.get_pixel(x,y).a>.5:a+=1
		shoulder=maxi(shoulder,a)
	var target:=35. if teen else 31. if child else 40.
	body_x=BODY_WIDTH.get(id,clampf(lerpf(1.,target/maxf(shoulder,1.),.61),.85,1.1))
	source_y.resize(SOLE)
	scale_x.resize(SOLE)
	for y in range(SOLE-stature,SOLE):
		var sy:=0.
		if y<jaw:
			# Where the source is taller, keep the brows, eyes and lips
			# on consecutive pixel rows. Thin the hair above them.
			var intact:=15 if chin-crown>jaw-(SOLE-stature) else 0
			if y>=jaw-intact:sy=chin+y-jaw+.5
			else:sy=remap(y+.5,SOLE-stature,jaw-intact,crown,chin-intact)
		elif y<belt:
			sy=remap(y+.5,jaw,belt,chin,waist)
		else:
			sy=remap(y+.5,belt,SOLE,waist,SOLE)
		source_y[y]=floori(sy)
		scale_x[y]=lerpf(head_x,body_x,smoothstep(jaw-2.,jaw+6.,y))

func pose(pic:Image,bounce:=0)->Image:
	# Reuse the same registration for every animation frame. Recover
	# the offset of the bob at the crown, tapering to zero at the foot.
	var result:=Image.create(80,112,false,Image.FORMAT_RGBA8)
	for y in range(SOLE-stature-bounce,SOLE):
		var motion:=roundi(bounce*(1.-smoothstep(76.,99.,y)))
		var row:=y+motion
		var from:=source_y[row]-motion
		var factor:=scale_x[row]
		for x in 80:
			var sx:=floori(40.+(x-39.5)/factor)
			if sx<0 or sx>=80:continue
			var ink:=pic.get_pixel(sx,from)
			if ink.a>0.:result.set_pixel(x,y,ink)
	return result
