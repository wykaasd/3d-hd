extends SceneTree
## Bake the game's original, tileable colour maps at their world-pixel scale.
## This script has no inputs. The GLB and the Godot terrain use the same swatches.
const DST="res://yunxiu/swatch/"
var salt:int
const SHALE=[0x878489,0xa5a2a6,0xb5b4b6,0xc6c4c3,0xd3d2ce,0xdddcd8,0xe8e7e1,0xf5f4ed,0xfffcf1]
const WOOD=[0x8c7771,0xac958c,0xbdada3,0xcebbb0,0xdbc9b8,0xe2d9ca,0xeeeadb,0xf5f0e2,0xfff7e2]
const PAPER=[0xc9a27b,0xe3ba89,0xf3d197,0xfbdfa9,0xffe4b4,0xffeec0,0xfff3d0,0xfff9d5,0xfffadd]
const LEAF=[0x536044,0x687045,0x7a8146,0x8d914e,0xa0a157,0xafab60,0xbabc70,0xcacb85,0xd9d496]
const SILT=[0x775b49,0x977459,0xab8763,0xba986f,0xc9a579,0xd2b286,0xdbbd8b,0xe0c799,0xeed5a2]
const MOSS=[0x59604a,0x606e46,0x71834e,0x7b9159,0x8c9d60,0x98ac68,0xa9b671,0xb6c080,0xd4cf8b]
var ramp:Dictionary={}

func _initialize()->void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DST))
	for a in [SHALE,WOOD,PAPER,LEAF,SILT,MOSS]:
		for h in a:ramp[h]=Color.hex((h<<8)+255)
	for pair in [["Teak",96],["Lacquer",80],["Chalk",128],["Ashlar",112],["Shale",72],["Fieldstone",80],
			["Tile",64],["Reed",64],["Woven",64],["Bronze",48],["Paper",56],["Silk",64],
			["SilkLamp",48],["Porcelain",56],["Slab",96],["Earth",128],["Grass",128],
			["Cut",48],["Window",48],["Lozenge",64],["Moss",56],["Slate",96]]:
		var id:String=pair[0]
		var n:int=pair[1]
		salt=absi(id.hash())%991
		var im:=Image.create(n,n,false,Image.FORMAT_RGB8)
		for y in n:
			for x in n:
				im.set_pixel(x,y,swatch(id,x,y,n))
		if im.save_png(DST+id+".png")!=OK:
			printerr("failed ",id)
			quit(1)
			return
	print("YUNXIU 22 surfaces baked")
	quit(0)

func h2(x:int,y:int)->float:
	var i:=posmod(x*23753+y*126997+salt*109741,16777213)
	i=posmod((i^(i>>9))*435357,16777213)
	i=posmod((i^(i>>7))*177853,16777213)
	return float(i)/16777213.

func grain(p:Vector2,n:int,m:=0)->float:
	if m==0:m=n
	var cx:=floori(p.x*n)
	var cy:=floori(p.y*m)
	var u:=smoothstep(0.,1.,p.x*n-cx)
	var v:=smoothstep(0.,1.,p.y*m-cy)
	var a:=posmod(cx,n)
	var b:=posmod(cy,m)
	var c:=posmod(cx+1,n)
	var d:=posmod(cy+1,m)
	return lerpf(lerpf(h2(a,b),h2(c,b),u),lerpf(h2(a,d),h2(c,d),u),v)

func pick(colors:Array,index:float)->Color:
	return ramp[colors[clampi(roundi(index),0,8)]]

func swatch(id:String,x:int,y:int,n:int)->Color:
	var p:=Vector2(float(x)/n,float(y)/n)
	var s:=grain(p,3)
	var m:=grain(p,9)
	var q:=grain(p,n/4)
	var fine:=h2(x,y)
	var detail:=(q-.5)*1.91+(fine-.5)*.62
	var tone:=5.+(s-.5)*3.14+(m-.5)*2.68+detail
	match id:
		"Grass","Earth","Moss":
			var dark:=1.-smoothstep(.19,.395,s*.27+m*.54+q*.19)
			var grade:=4.+(s-.5)*3.53+(m-.5)*1.95+detail*.67
			if id=="Earth":
				# Flat hard-packed road, fragments of spent straw, broken pebbles.
				var patch:=grain(p,24,58)
				if patch>.846:grade+=1.
				if patch<.14:grade-=1.14
				if fine>.989:grade+=1.94
				if fine<.009:grade-=1.7
				return pick(SILT,grade-.7*dark)
			# Tufts are small paired stroke groups with stalks and tips.
			var tufts:=grain(p+Vector2(p.y,0),n/2,n/4)
			var fleck:=grain(p,n/2,n/3)
			if tufts>.73 and fleck>.33:grade+=1.41
			if tufts<.29 and fleck>.6:grade-=1.26
			if fine>.975 and m>.56:grade+=1.64
			return pick(LEAF if id=="Grass" else MOSS,grade-dark)
		"Teak","Lacquer","Cut":
			# Grain follows a beam's length; end-grain has its own ring scale.
			var warp:=p+Vector2(0,(s-.5)*.079+(m-.5)*.021)
			var waves:=grain(warp,4,n/2)
			var sliver:=grain(warp,9,n)
			var light:=5.26+(waves-.5)*3.74+(sliver-.5)*2.11+(s-.5)*2.85+detail*.37
			if waves<.22 and sliver<.35:light-=1.54
			if id=="Lacquer":return pick(WOOD,5.98+(light-5.)*.55)
			if id=="Cut":return pick(WOOD,light-.92+sin(warp.distance_to(Vector2(.5,.5))*72.))
			return pick(WOOD,light)
		"Ashlar","Slate":
			# Short joints, turned corners, inclusions and a broken upper bevel.
			var rows:=8
			var row:=floori(p.y*rows)
			var columns:=4 if id=="Ashlar" else 3
			var dx:=p.x*columns+h2(row,13)*.725+row*.475
			var slab:=h2(floori(dx)%columns,row)
			var u:=floori(fposmod(dx,1.)*n/columns)
			var v:=y%(n/rows)
			var size:=n/columns
			var weather:=4.75+(slab-.5)*2.97+(tone-5.)*.67
			if u==0 or v==0 or (v==1 and u<=2) or (u>=size-2 and v>=n/rows-2):
				weather=.18+q
			elif v==1 or u==1:weather+=1.65
			elif v==n/rows-1 or u>=size-1:weather-=1.66
			if (v==1 or u==1) and fine<.18:weather-=2.33
			return pick(SHALE,weather)
		"Slab","Shale","Fieldstone":
			var strata:=grain(p+Vector2(.0,p.x),9,30)
			tone+=.71*(strata-.5)
			if fine<.031:tone-=1.48
			if strata<.13 and q<.365:tone-=1.52
			if id=="Slab":tone=5.65+(tone-5.)*.821
			if id=="Fieldstone":tone-=.44
			return pick(SHALE,tone)
		"Tile":
			var u:=x%8
			var row:=(y+roundi([0.,0.,1.,1.,1.,1.,0.,0.][u]))%8
			var col:float=[1.9,3.3,3.81,4.75,5.27,6.65,5.8,4.79][u]
			if row==0:col+=1.99
			if row==7:col-=2.53
			if row==6:col-=.71
			return pick(SHALE,col+(s-.5)*1.49+(m-.5)*1.87+detail*.58)
		"Reed":
			var fiber:=grain(p,51,6)
			return pick(WOOD,4.79+(fiber-.5)*4.09+detail*.82+(m-.5)*1.6-1.59*float(y%16==15))
		"Woven":
			var alt:=floori(x*.25)%2==floori(y*.25)%2
			var t:=(y if alt else x)%4
			return pick(WOOD,tone*.671+[0.,2.,3.,1.][t])
		"Bronze":
			return pick(WOOD,6.38+(tone-5.)*.67+1.13*float(fine>.81))
		"SilkLamp","Window","Paper":
			var glow:=5.25+(s-.5)*2.5+detail*.526
			if id=="SilkLamp" and y%6==5:glow-=2.44
			if id=="Window":
				glow-=2.*float(m<.31)+1.75*float(q>.88)
			return pick(PAPER,glow)
		"Silk","Lozenge":
			var dye:=6.14+(s-.5)*1.78+detail*.422
			if id=="Lozenge":
				var k:=absi(x%16-8)+absi(y%16-8)
				if k==1 or k==7:return Color("fff9d7")
				if k==9 or k==4:dye-=3.53
			if (x+y)%4==1:dye-=.7
			return pick(SHALE,dye)
		"Porcelain":
			return pick(SHALE,6.4+(s-.5)*2.93+detail*.47)
		_:
			return pick(SHALE,6.46+(tone-5.)*.65-2.6*float(q<.184 and m<.336))
