extends RefCounted
const People=preload("res://xianxia/people.gd")
const FOLK_SCALE=.48
var stage
var g
var figures={}
var riverside=preload("res://diorama/riverside.gd").new()
var atlas={}
var shade
var shadow_tex
var used={}
var time=0.
var actors_in_light={}
var outside_ink={}

# Project both feet and crown. The camera is perspective and looks down,
# so correcting just the angle still makes foreground actors much taller.
# Solve for the world height that yields the same pixel scale across all depth planes.
func fit_actor(body:Sprite3D,number:int):
	var pixels:=People.height(number)
	var camera:Camera3D=stage.camera
	var relative:=camera.to_local(body.position)
	var depth:float=-relative.z
	var lens:=360./tan(deg_to_rad(camera.fov*.5))
	var goal:float=1280.*pixels*FOLK_SCALE/stage.width
	var dy:=camera.basis.y.y
	var dz:=camera.basis.z.y
	if depth<.1:return
	var rise:=goal*depth/maxf(.2*lens,lens*(dy+relative.y/depth*dz)+goal*dz)
	var pixel_size:=body.pixel_size
	var k:=goal*depth/(lens*pixels*pixel_size)
	body.scale=Vector3(k,rise/(pixels*pixel_size),1.)
	body.set_meta("sole_height",pixels)

func outdoor_light(body:Sprite3D):
	if not outside_ink.has(body):
		var paint=ShaderMaterial.new()
		paint.shader=preload("res://diorama/pixel_light.gdshader")
		outside_ink[body]=paint
	var ink=outside_ink[body]
	ink.set_shader_parameter("sheet",body.texture)
	ink.set_shader_parameter("step_px",Vector2.ONE/body.texture.get_size())
	ink.set_shader_parameter("tile_height",float(body.vframes))
	ink.set_shader_parameter("moon",stage.night_mix)
	ink.set_shader_parameter("sun_side",stage.camera.basis.inverse()*stage.sun.basis.z)
	ink.set_shader_parameter("mirror",-1. if body.flip_h else 1.)
	body.material_override=ink

func indoor_light(body,foot,hero_frame):
	# Only the host and the player share an interior. Reuse their materials
	# so earlier hosts do not keep every visited room's light volumes alive.
	var is_host=hero_frame<0
	if not actors_in_light.has(is_host):
		var paint=ShaderMaterial.new()
		paint.shader=preload("res://diorama/figure.gdshader")
		actors_in_light[is_host]=paint
	var ink=actors_in_light[is_host]
	var field=stage.library[stage.key].surface
	var room=stage.plan(stage.key)
	var ray=room.window_ray
	ink.set_shader_parameter("atlas",body.texture)
	ink.set_shader_parameter("transmission",field.transmission)
	ink.set_shader_parameter("lamps",field.lamps)
	ink.set_shader_parameter("grid_origin",field.origin)
	ink.set_shader_parameter("grid_extent",field.extent)
	ink.set_shader_parameter("window_ray",Vector4(ray[0],ray[1],ray[2],ray[3]))
	ink.set_shader_parameter("shutter",int(room.shutter))
	ink.set_shader_parameter("moon",stage.night_mix)
	body.material_override=ink
	if hero_frame>=0:
		var tile=Vector2(hero_frame%20,floorf(hero_frame/20.))
		for surface in stage.mats.values():
			surface.set_shader_parameter("traveller",body.texture)
			surface.set_shader_parameter("sole",foot)
			surface.set_shader_parameter("pose",tile)
			surface.set_shader_parameter("traveller_pixel",Vector2(body.scale.x,body.scale.y)*body.pixel_size)

func setup(game,set3d):
	stage=set3d
	g=game
	for key in 3:atlas[key]=People.HEROES[key]
	atlas[3]=People.STANDING
	atlas[20]=load("res://pixel/items.png")
	atlas[16]=riverside.texture()
	var grad=Gradient.new()
	grad.offsets=PackedFloat32Array([0.,.27,.66,1.])
	grad.colors=PackedColorArray([Color("100e22ae"),Color("17112598"),Color("130d2544"),Color("100d2700")])
	shadow_tex=GradientTexture2D.new()
	shadow_tex.gradient=grad
	shadow_tex.fill=GradientTexture2D.FILL_RADIAL
	shadow_tex.fill_from=Vector2(.5,.5)
	shadow_tex.fill_to=Vector2(.96,.5)
	shadow_tex.width=96
	shadow_tex.height=96
	shade=StandardMaterial3D.new()
	shade.albedo_texture=shadow_tex
	shade.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.cull_mode=BaseMaterial3D.CULL_DISABLED

func begin():
	time=g.clock
	used.clear()

func finish():
	for key in figures:
		if key not in used:
			figures[key][0].visible=false
			figures[key][1].visible=false

func sprite(tag,style,point,y,scale,frame=0,shadow=true,strip=null,number=132,mirrored=false):
	if not figures.has(tag):
		var pic=Sprite3D.new()
		pic.name="Sprite_"+str(tag)
		stage.add_child(pic)
		pic.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		pic.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		pic.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		pic.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		var blob=MeshInstance3D.new()
		blob.name="Shade_"+str(tag)
		blob.mesh=PlaneMesh.new()
		blob.mesh.size=Vector2(1.38,.82)
		blob.material_override=shade
		blob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(blob)
		figures[tag]=[pic,blob]
	used[tag]=true
	var body=figures[tag][0]
	var dot=figures[tag][1]
	body.visible=true
	body.rotation=Vector3.ZERO
	body.modulate=Color(1.,.985,.97).lerp(Color(.806,.865,.982),stage.night_mix)
	body.scale=Vector3.ONE
	body.flip_h=mirrored
	body.position=stage.xyz(point,y)
	var cloth=strip if strip else atlas[style]
	if body.texture!=cloth:
		body.frame=0
		body.texture=cloth
		body.hframes=8 if strip or style==16 else 12 if style==20 else 20
		body.vframes=1 if strip or style==20 else 5 if style==16 else 8 if style<3 else 10
		if style==16:dot.mesh.size=Vector2(.82,.39)
	body.offset.y=0. if style==20 else 11. if style==16 else 50.
	body.pixel_size=scale*.04
	body.frame=frame
	# An upright card keeps the head over the feet. A tilted billboard would
	# stick into a wall behind it, and a camera offset would bypass foreground props.
	if style<=3:
		body.billboard=BaseMaterial3D.BILLBOARD_DISABLED
		body.rotation.y=deg_to_rad(stage.yaw)
		fit_actor(body,number)
	if stage.key>=6 and stage.key<206 and stage.library[stage.key].surface.has_windows:
		indoor_light(body,body.position,frame if style<3 else -1)
	elif style<=3:
		outdoor_light(body)
	else:
		body.material_override=null
	dot.visible=shadow
	if shadow:
		dot.position=stage.xyz(point,1.1)
		var d=Vector2(3,0)
		var n=(stage.xyz(point+d)-stage.xyz(point-d)).normalized()
		var f=(stage.xyz(point+d.orthogonal())-stage.xyz(point-d.orthogonal())).normalized()
		dot.basis=Basis(n,f.cross(n).normalized(),f).orthonormalized()
	return body

func prop(tag,kind,point,y,size,theta=0.):
	var item=sprite("prop"+str(tag),20,point,y,size/40.,kind,false)
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	item.rotation.z=theta
	return item

func person(id,point,face,action=0,offset=0.,tag=null,speaker=""):
	var number=People.number(id,speaker)
	assert(number>0,"No casting for "+str([id,speaker]))
	var key=tag if tag!=null else id
	var phase=time+id*.723
	if id==3 and g.mode=="drying":action=4
	if id==3 and g.mode=="talk" and g.after=="pack":action=3
	var strip=null
	if action==1:strip=People.walking(number,face==3)
	elif action in [2,3,4,5]:strip=People.gesture(number)
	var frame=int(phase*(10. if action==1 else 6. if action==3 else 3.5))%8 if strip else number-1
	var body=sprite(key,3,point,offset,FOLK_SCALE,frame,offset>=0.,strip,number,face==1)
	body.set_meta("costume",number)
	body.set_meta("actor",id)
	body.set_meta("speaker",speaker)
	return body

func hero(point,dir8,motion,offset=0.,squash=1.,pose=0):
	var frame=2 if fposmod(time,4.2)>4.08 else int(sin(time*3.1)>.38)
	if motion:frame=4+(int(g.foot/6.75)%8)+(8 if 'sprinting' in g and g.sprinting else 0)
	if pose:frame=pose
	var body=sprite("hero",g.avatar(),point,offset,FOLK_SCALE,dir8*20+frame,offset>=0. and offset<6.)
	body.scale.y*=clampf(squash,.975,1.025)
	return body
