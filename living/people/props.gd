extends RefCounted

# Small low-poly props reuse Qinghe vertex paint, so a passing shower doesn't
# introduce another shader or another atlas. All parasols share four meshes.
const SILKS=[Color("b2442a"),Color("38786d"),Color("d59030"),Color("8d4762")]
const RIB=Color("59371f")
const TRIM=Color("f0cb82")
const WATCH=["巡丁韩武","东门卫"]
const HandProps=preload("res://people/hand_props.gd")
const STREET_CALLS={
	"货郎高福":"早市开张！青溪新米！",
	"苗嫂":"新蒸的包子，趁热吃！",
	"卖鱼翁":"头一网鲜鲫鱼！",
	"陈夫子":"收心，翻到昨日那一页。",
	"小砚":"放学啦！",
	"巡丁韩武":"天干物燥，小心火烛。",
	"东门卫":"入夜闭市，早些归家。",
	"周戏倌":"《踏云归》开场喽。",
	"舟子阿榆":"船靠岸喽！慢些上跳板。",
	"顾行商":"茶箱卸在东仓，轻放！",
}
var _st:SurfaceTool
var _residents:Dictionary
var _umbrellas:Array=[]
var _watch:Array=[]
var _boats:Array=[]
var _bunting:Array=[]
var _festival_lamps:Array=[]
var _call:=Label3D.new()
var _speaker:Dictionary={}
var _bell:=AudioStreamPlayer.new()
var _storm:=-1
var _last_hour:=-1
var _last_banner:=-1
var _last_festival:=-1
var _last_call:=-1
var _last_center:=Vector2.INF

func _face(a:Vector3,b:Vector3,c:Vector3,tint:Color):
	var normal=(b-a).cross(c-a).normalized()
	_st.set_normal(normal)
	_st.set_color(tint.srgb_to_linear())
	_st.add_vertex(a)
	_st.add_vertex(c)
	_st.add_vertex(b)

func _ring(low:float,lo:float,high:float,hi:float,n:int,tint:Color,accent:bool=false):
	for i in n:
		var p=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/n)
		var q=Vector3.RIGHT.rotated(Vector3.UP,(i+1)*TAU/n)
		var a=p*lo+Vector3.UP*low
		var b=q*lo+Vector3.UP*low
		var c=q*hi+Vector3.UP*high
		var d=p*hi+Vector3.UP*high
		var shade=tint.lightened(.075) if accent and i%2==0 else tint
		_face(a,b,c,shade)
		_face(a,c,d,shade)
		if accent:
			var side=Vector3.UP.cross(p)*.009
			_face(a+side,d+side,d-side,RIB)
			_face(a+side,d-side,a-side,RIB)

func _canopy(material:Material,tint:Color)->ArrayMesh:
	_st=SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ring(-.45,.017,.95,.017,7,RIB)
	_ring(.64,.735,.67,.735,16,RIB)
	_ring(.67,.735,.696,.692,16,TRIM)
	_ring(.696,.692,.798,.475,16,tint,true)
	_ring(.798,.475,.812,.44,16,TRIM)
	_ring(.812,.44,.9,.077,16,tint,true)
	_ring(.899,.085,.966,.019,12,RIB)
	_st.set_material(material)
	return _st.commit()

func _lantern(material:Material, hanging:=false)->ArrayMesh:
	_st=SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_ring(.48,.022,.63,.035,6,Color("cb3c18"))
	_ring(.63,.042,.79,.017,6,Color("fcc177"))
	_ring(.79,.114,.85,.128,10,RIB)
	_ring(.85,.159,.895,.21,10,Color("e75621"))
	_ring(.895,.21,1.18,.21,10,Color("ff5624"),true)
	_ring(1.18,.21,1.22,.155,10,Color("e75424"))
	_ring(1.22,.143,1.28,.1,10,RIB)
	_ring(1.28,.014,2.04 if hanging else 1.47,.014,6,TRIM)
	_st.set_material(material)
	return _st.commit()

func _garland(material:Material)->ArrayMesh:
	_st=SurfaceTool.new()
	_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var x=-1.63+i*.36
		var a=Vector3(x,2.47-.21*sin(i*PI/9.),.932)
		var b=Vector3(x+.354,2.47-.21*sin((i+1)*PI/9.),.932)
		var c=(a+b)*.5+Vector3(0,-.36,.032)
		_face(a,b,c,[Color("b53c21"),TRIM,Color("3f796b")][i%3])
		_face(a+Vector3.UP*.032,a,b,TRIM)
		_face(b,b+Vector3.UP*.032,a+Vector3.UP*.032,TRIM)
	_st.set_material(material)
	return _st.commit()

func _piece(parent:Node, mesh:Mesh, point:Vector3)->MeshInstance3D:
	var shape=MeshInstance3D.new()
	shape.mesh=mesh
	shape.position=point
	shape.visibility_range_end=38.
	shape.visibility_range_end_margin=2.
	shape.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(shape)
	return shape

func setup(game,actors:Dictionary):
	_residents=actors
	var town=game.town
	var material=town.assets.Stand0.surface_get_material(0)
	var canopies=[]
	for tint in SILKS:canopies.append(_canopy(material,tint))
	var lamp=_lantern(town.assets.Lamp.surface_get_material(0))
	for a in actors.values():
		if a.name in WATCH:
			var light=_piece(a.sprite,lamp,Vector3.ZERO)
			light.scale=Vector3.ONE*.72
			a.hand_prop=light
			var glow=OmniLight3D.new()
			glow.position=Vector3(0,1.04,0)
			glow.light_color=Color("ff9c35")
			glow.omni_range=2.55
			glow.omni_attenuation=1.36
			glow.light_energy=1.8
			light.add_child(glow)
			light.hide()
			_watch.append([a,light,glow])
			continue
		if a.name in ["值门弟子","卫执事","苏师姐","陌生少年","何玉麒"]:continue
		var item=_piece(a.sprite,canopies[posmod(hash(a.name),canopies.size())],Vector3.ZERO)
		item.scale=Vector3.ONE*clampf(a.height/1.7,.74,1.1)
		a.hand_prop=item
		item.hide()
		_umbrellas.append([a,item])
	var garland=_garland(material)
	for i in [1,2,3,4,5,8,10,16,17,19]:
		var stall=town.layout.stalls[i]
		var at=Vector2(stall[0],stall[1])
		var pennants=_piece(town,garland,Vector3(at.x,town.ground(at),at.y))
		pennants.rotation.y=stall[2]*PI*.5
		pennants.hide()
		_bunting.append(pennants)
	# Hang festival lanterns from the existing gate beams at the southern quay.
	var hanging=_lantern(town.assets.Lamp.surface_get_material(0),true)
	for anchor in [Vector2(182,38),Vector2(182,65)]:
		for i in range(-4,5):
			var pivot=Vector3(anchor.x+.93*i,town.ground(anchor)+2.34+.033*i*i,anchor.y+.29)
			var bulb=_piece(town,hanging,pivot)
			bulb.scale=Vector3.ONE*(.96 if i%2 else 1.17)
			bulb.hide()
			_festival_lamps.append(bulb)
	# The two vessels at Qinghe wharf can sail into open water. Leave the
	# smaller boats between fixed bridges in their original moorings.
	for n in [6,7]:
		var row=town.boats[n]
		_boats.append([row,row[1]])
		var cargo=_piece(row[0],town.assets.Cargo,Vector3(-2.03,.5,-.11))
		cargo.scale=Vector3.ONE*.48
	var font=FontVariation.new()
	font.base_font=town.typeface
	font.variation_embolden=.65
	_call.font=font
	_call.font_size=68
	_call.pixel_size=.0052
	_call.outline_size=22
	_call.modulate=Color("fff1ce")
	_call.outline_modulate=Color("241716")
	_call.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	_call.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_call.hide()
	game.add_child(_call)
	_bell.stream=preload("res://audio/tap.wav")
	_bell.pitch_scale=.57
	_bell.volume_db=-10.
	game.add_child(_bell)

func _sail(clock,event:String,delta:float):
	var m=clock.hour*60.
	for i in _boats.size():
		var slot=_boats[i]
		var row=slot[0]
		var arrival=338.+86.*i
		var departure=975.+46.*i
		if event=="商队入镇":departure+=128.
		var moored=smoothstep(arrival,arrival+44.,m)*(1.-smoothstep(departure,departure+50.,m))
		if event=="河汛":moored=1.
		var course=Vector3((17. if i==1 else -18.)*(1.-moored),0.,(1.-moored)*10.2+.57)
		var dock:Vector3=slot[1]
		var next:Vector3=dock+course
		var pos:Vector3=row[1]
		# Ease schedule changes, including accelerated time and flood warnings.
		row[1]=next if delta<=0 else pos.move_toward(next,delta*4.5)
		var vessel=row[0]
		vessel.position.x=row[1].x
		vessel.position.z=row[1].z
		vessel.rotation.y=(.1*PI*.5 if i==1 else 0.)+(1.-moored)*(.49 if i==0 else -.49)

func _in_call(a:Dictionary,minute:int,event:String)->bool:
	if not a.get("life_working",false):return false
	match a.name:
		"货郎高福","苗嫂","卖鱼翁":return minute>=320 and minute<(1070 if event=="丰收节" else 640)
		"巡丁韩武","东门卫":return a.life_shift==1
		"陈夫子":return minute>=470 and minute<665 and event not in ["赏枫会","山道积雪","丰收节"]
		"小砚":return minute>=1015 and minute<1065 and event not in ["赏枫会","山道积雪","丰收节"]
		"周戏倌":return minute>=1080
		"舟子阿榆":return minute>=380 and minute<515 and event!="河汛"
		"顾行商":return event=="商队入镇"
	return false

func _street(game,clock,event:String):
	if game.overview or game.shop.visible or game.dialogue.speaker or game.ui.mode or game.ui.clean or game.arriving or not game.ui.visible or game.farewell or game.bridge_scene:
		_call.hide()
		return
	var point=game.hero.here()
	var beat=floori(game.clock*3.)
	if beat!=_last_call or point.distance_squared_to(_last_center)>4. or (not _speaker.is_empty() and not _in_call(_speaker,clock.minute,event)):
		_last_call=beat
		_last_center=point
		_speaker={}
		var d=72.
		for key in STREET_CALLS:
			var a=_residents[key]
			var dist:float=a.point.distance_squared_to(point)
			if dist<d and dist>1.64 and _in_call(a,clock.minute,event):
				_speaker=a
				d=dist
		if _speaker:
			_call.text="夜雨路滑，当心脚下。" if _speaker.name in WATCH and _storm==1 else STREET_CALLS[_speaker.name]
	var can_show=not _speaker.is_empty() and fposmod(game.clock,14.)<4.
	_call.visible=can_show
	if can_show:
		_call.position=_speaker.sprite.position+Vector3.UP*(_speaker.height+.54+float(_storm==1)*.24)
	var hour=floori(clock.hour)
	if hour!=_last_hour and _last_hour>=0 and clock.preview<0 and not game.muted:
		for row in _watch:
			if row[0].life_shift==1 and row[0].point.distance_squared_to(point)<144.:
				_bell.play()
				break
	_last_hour=hour

# The prop stays upright in the actor's local space and follows the posed
# hand. Camera rotation has no bearing on which side the actor holds it on.
func follow_hand(a:Dictionary):
	var item:MeshInstance3D=a.hand_prop
	var grip=HandProps.grip(a.sprite,".R")
	var lift=-1.42*item.scale.y if a.name in WATCH else maxf(.06,a.height+.09-grip.y-.64*item.scale.y)
	item.position=grip+Vector3.UP*lift

func tick(game,clock,event:String,wet:bool,delta:float):
	if _storm!=int(wet):
		_storm=int(wet)
		if not wet:
			for row in _umbrellas:
				row[0].sprite.carrying=false
				row[1].hide()
	if wet:
		for row in _umbrellas:
			var a=row[0]
			var near=a.point.distance_squared_to(game.hero.here())<38.*38.
			var staged=game.bridge_scene and a.name=="石头"
			a.sprite.carrying=near and not staged and (a.shelter==null or a.point.distance_squared_to(a.shelter)>.15)
			row[1].visible=a.sprite.carrying
	for row in _watch:
		var a=row[0]
		var light=row[1]
		light.visible=a.get("life_shift",0)==1 and a.point.distance_squared_to(game.hero.here())<784.
		a.sprite.carrying=light.visible
		if light.visible:
			row[2].light_energy=1.85+.17*sin(game.clock*4.1)
	var market=(clock.minute>=300 and clock.minute<680) or event in ["丰收节","冬至灯会","商队入镇"]
	if int(market)!=_last_banner:
		_last_banner=int(market)
		for node in _bunting:node.visible=market
	var festival=event in ["丰收节","冬至灯会","赏枫会"] and (clock.hour>=16.75 or clock.hour<5.)
	if int(festival)!=_last_festival:
		_last_festival=int(festival)
		for lamp in _festival_lamps:lamp.visible=festival
	_sail(clock,event,delta)
	_street(game,clock,event)
