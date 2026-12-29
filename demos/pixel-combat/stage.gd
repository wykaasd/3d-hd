extends Node3D
const Actor = preload("res://actor.gd")
const KEYS = [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5,KEY_TAB,KEY_S,KEY_F,KEY_H,KEY_SPACE,KEY_P,KEY_LEFT,KEY_RIGHT,KEY_A]
var actor = Actor.new()
var scene = preload("res://terrace.gd").new()
var sword = preload("res://sword.gd").new()
var panel = preload("res://panel.gd").new()
var sounds = preload("res://sounds.gd").new()
var lens = Camera3D.new()
var sprite = preload("res://ink.gd").new()
var use_ink = true
var style_button = Button.new()
var move := 4
var tick := -.52
var clock := 0.0
var stopped := 0.0
var paused := false
var looping := true
var overhead := false
var slow := false
var effects := true
var recording := false
var capture := false
var live := true
var arena = preload("res://arena.gd").new()

func _ready():
	add_child(scene)
	add_child(actor)
	add_child(lens)
	add_child(sword)
	sword.craft(scene)
	add_child(sounds)
	add_child(sprite)
	sprite.setup(self)
	add_child(panel)
	panel.build(self)
	panel.add_child(style_button)
	style_button.position = Vector2(318,23)
	style_button.size = Vector2(178,55)
	style_button.focus_mode = Control.FOCUS_NONE
	style_button.add_theme_font_override("font",panel.font)
	style_button.add_theme_font_size_override("font_size",18)
	style_button.add_theme_stylebox_override("normal",panel.normal)
	style_button.pressed.connect(flip)
	use_ink = "--original" in OS.get_cmdline_user_args()
	flip()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	recording = "--movie" in OS.get_cmdline_user_args()
	capture = "--capture" in OS.get_cmdline_user_args()
	live = not (capture or recording)
	arena.setup(self)
	arena.reset()
	tick = 0.0 if live else -.52
	if recording:
		panel.visible = false
	if capture:
		inspect_frames()
	elif live:
		arena.update(0.0)
	else:
		draw_frame()

func flip():
	use_ink = not use_ink
	style_button.text = "V    像素版" if use_ink else "V    三维版"
	sprite.visible = use_ink
	sword.visible = not use_ink
	if use_ink:
		sword.remove_child(sword.light)
		add_child(sword.light)
	else:
		if sword.light.get_parent() == self:
			remove_child(sword.light)
			sword.add_child(sword.light)
	for part in actor.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if use_ink else GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func _unhandled_key_input(event):
	if event.pressed and not event.echo:
		if event.keycode == KEY_V:
			flip()
		if event.keycode == KEY_ESCAPE:
			get_tree().quit()
		if event.keycode == KEY_B:
			live = not live
			arena.reset()
			return
		if live:
			match event.physical_keycode if event.physical_keycode else event.keycode:
				KEY_J: arena.combo_input()
				KEY_O: arena.attack(3)
				KEY_TAB: command(5)
				KEY_F: command(7)
				KEY_H: command(8)
				KEY_P: command(10)
			return
		var index = KEYS.find(event.keycode)
		if index>=0:
			command(index)

func length_of_action():
	return Actor.TRACKS[move].back()[0]

func command(index):
	if live and index in [0,1,2,3,4,6]:
		match index:
			1: arena.combo_input()
			2: arena.attack(3)
			4:
				live = false
				arena.reset()
			6:
				arena.reset()
		return
	if index<5 or index==9:
		if index<5:
			move = index
		looping = false
		paused = false
		tick = 0
		stopped = 0
		for voice in sounds.voices:
			voice.stop()
	elif index==5:
		overhead = not overhead
	elif index==6:
		slow = not slow
	elif index==7:
		effects = not effects
	elif index==8:
		panel.visible = not panel.visible
	elif index==10:
		if tick>=length_of_action() and not looping:
			tick = 0
			paused = false
		else:
			paused = not paused
	elif index in [11,12]:
		paused = true
		stopped = 0
		tick = clampf(clampf(tick,0,length_of_action())+(1.0 if index==12 else -1.0)/60,0,length_of_action())
	elif index==13:
		looping = not looping
		paused = false
	for voice in sounds.voices:
		voice.stream_paused = paused
	panel.sync()

func _process(delta):
	if capture:
		return
	if live:
		arena.update(delta)
		return
	if not paused:
		var step = delta*(.35 if slow else 1.0)
		if stopped>0:
			stopped -= step
		else:
			clock += step
			var previous = tick
			tick += step
			for index in Actor.HITS[move].size():
				var contact = Actor.HITS[move][index]
				var kind = index if move==4 else move
				var lead = .425 if kind==3 else .12
				if previous<contact-lead and tick>=contact-lead:
					sounds.play(2 if kind==3 else 0,1.1-kind*.094)
				if previous<contact and tick>=contact:
					stopped = [.025,.042,.063,.076][kind]
					tick = contact
					sounds.play(3 if kind==3 else 1,1.12-kind*.12)
			if move==3 and previous<.62 and tick>=.62:
				sounds.play(4)
			if tick>=length_of_action()+.52 and looping:
				if recording and move==3:
					get_tree().quit()
					return
				move = 4 if move==3 else 3
				tick = 0
				panel.sync()
			elif not looping:
				tick = minf(tick,length_of_action())
	draw_frame()

func draw_frame():
	var magic = move==3
	var retreat = smoothstep(.125,.63,tick)-smoothstep(3.56,4.145,tick) if magic else 0.0
	actor.position = Vector3(-.44-retreat*1.97,.36*sin(PI*retreat),0)
	actor.sample_action(move,tick,clock)
	scene.track_feet(actor)
	var kind = move
	var age = -1.0
	for index in Actor.HITS[move].size():
		var hit = Actor.HITS[move][index]
		if tick>=hit:
			age = tick-hit
			kind = index if move==4 else move
	var strength = 0.0
	if age>=0:
		strength = [.085,.143,.215,.465][kind]*exp(-age*(5 if magic else 9))
	scene.dummy.rotation.z = -sin(age*(21 if magic else 36))*strength
	scene.wind(clock)
	sword.update_sword(tick if magic else 0.0,effects)
	sword.impact(age,kind,effects)
	var wide = smoothstep(.34,1.74,tick)-smoothstep(3.22,4.1,tick) if magic else 0.0
	var focus = Vector3(-.07-.944*retreat+.731*wide,.84+wide*1.68,0)
	if effects:
		focus += strength*.127*Vector3(sin(age*132),sin(age*160),0)
	var offset = Vector3(4.35,7.85,9) if overhead else Vector3(2.4,1.86,9)
	offset.x *= 1-wide*.72
	lens.size = lerp(4.09 if overhead else 2.94,7.65,wide)
	lens.far = 32.0
	lens.position = focus+offset
	lens.look_at(focus)
	if use_ink:
		sprite.render(age,kind)
	panel.bar.value = tick*100/length_of_action()

func inspect_frames():
	flip()
	assert(not use_ink and sword.visible)
	flip()
	assert(use_ink and not sword.visible)
	for index in range(5):
		command(index)
		command(10)
		command(12)
		assert(paused and is_equal_approx(tick,1.0/60))
		command(11)
		assert(is_zero_approx(tick))
	command(6)
	command(7)
	assert(slow and not effects)
	command(6)
	command(7)
	for shot in [[0,.002,"idle"],[0,.286,"jab"],[1,.385,"cross"],[2,.59,"kick"],[3,1.16,"raise"],[3,2.21,"sword"],[3,2.706,"slash"],[3,2.85,"burst"],[4,.68,"above"]]:
		command(shot[0])
		tick = shot[1]
		clock = tick
		if shot[2]=="above":
			command(5)
		draw_frame()
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		print(shot[2]," ",actor.fists)
		get_viewport().get_texture().get_image().save_png("res://"+shot[2]+".png")
	get_tree().quit()
