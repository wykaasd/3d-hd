extends RefCounted

var game
var yaw := .16
var phase := 0.0
var motion := 0.0
var active := false
var facing := Vector3.RIGHT
var focus := Vector3.ZERO
var strikes := 0
var hit_age := -1.0
var hit_kind := 0
var current := -1
var power := 0.0
var armed := false
var reach := 0.0
var pull := 0.0
var combo_step := -1
var combo_timer := 0.0
var pending: Array[int] = []
const COMBO_WINDOW := .55
const BARE_HAND := [0,1,2]
const DURATION := [.28,.30,.42]
const LINK_AT := [.21,.225,.42]
const START = Vector3(-.44,0,0)
var start := Vector3(-.44,0,0)
var columns := []
var garden := Node3D.new()

func setup(stage):
	game = stage
	game.scene.add_child(garden)
	for side in [-1,1]:
		add_rail(Vector3(side*4.64,0,.25),PI/2)
	add_rail(Vector3(0,0,4.1),0)
	for side in [1,-1]:
		for location in [Vector3(side*5.4,-1,4.8),Vector3(side*7.5,-1,-.7)]:
			game.scene.tree("maple",location,6.8,side<0)
			game.scene.tree("bamboo",location+Vector3(.46,-.12,-.3),3.3)
	for child in game.scene.get_children():
		if child is Sprite3D:
			columns.append(child)
			child.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y

func add_rail(point,angle):
	var fence = Node3D.new()
	garden.add_child(fence)
	fence.position = point
	fence.rotation.y = angle
	var spacing = 1.16 if angle==0 else .97
	for index in range(-4,5):
		var base = Vector3(index*spacing,0,0)
		game.scene.post(fence,base+Vector3.UP*.42,.082,.84,"542e24",1,8)
		game.scene.post(fence,base+Vector3.UP*.135,.142,.27,"544a43",.9,8)
		game.scene.post(fence,base+Vector3.UP*.832,.107,.059,"ba8048",1,8)
		game.scene.post(fence,base+Vector3.UP*.924,.115,.14,"49362e",.1,8)
	for level in [.35,.69]:
		game.scene.block(fence,Vector3.UP*level,Vector3(spacing*8,.092,.105),"713e2a")

func reset():
	active = false
	game.tick = 0.0
	game.move = 4
	game.stopped = 0.0
	game.paused = false
	game.slow = false
	game.looping = not game.live
	start = START
	game.actor.position = start
	game.actor.rotation.y = PI/2
	game.scene.dummy.rotation = Vector3.ZERO
	facing = Vector3.RIGHT
	phase = 0
	motion = 0
	yaw = .16
	strikes = 0
	combo_step = -1
	combo_timer = 0.0
	pending.clear()
	armed = false
	hit_age = -1
	game.sword.transform = Transform3D.IDENTITY
	game.sword.update_sword(0,false)
	game.sword.impact(-1,0,false)
	garden.visible = game.live
	for tree in columns:
		tree.visible = game.live or (tree.position.z<0 and absf(tree.position.x)<7.42)
		tree.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if game.live else BaseMaterial3D.BILLBOARD_DISABLED
	for voice in game.sounds.voices:
		voice.stop()
		voice.stream_paused = false
	game.panel.sync()

func axis(plus,minus):
	return float(Input.is_physical_key_pressed(plus))-float(Input.is_physical_key_pressed(minus))

func heading():
	return Vector3(axis(KEY_D,KEY_A),0,axis(KEY_S,KEY_W)).normalized().rotated(Vector3.UP,yaw)

func bounded(point):
	point.x = clampf(point.x,-4.19,4.19)
	point.z = clampf(point.z,-3.13,3.64)
	for center in [game.scene.dummy.position,Vector3(-3.93,0,-2.82),Vector3(3.93,0,-2.82),Vector3(0,0,-2.82)]:
		var radius = .755 if center.z==0 else .54
		var delta = point-center
		if delta.length()<radius:
			point = center+delta.normalized()*radius
	return point.clamp(Vector3(-4.19,0,-3.13),Vector3(4.19,0,3.64))

func travel(step):
	var direction = heading()
	var before = game.actor.position
	if direction.length_squared()>.01:
		facing = direction
		game.actor.position = bounded(before+direction*step*2.34)
		game.actor.rotation.y = rotate_toward(game.actor.rotation.y,atan2(facing.x,facing.z),step*23)
	elif facing.length_squared()>.01:
		game.actor.rotation.y = rotate_toward(game.actor.rotation.y,atan2(facing.x,facing.z),step*23)
	var distance = game.actor.position.distance_to(before)
	var running = distance>.00001
	if running and is_zero_approx(motion):
		phase = 0.0
	phase = wrapf(phase+distance*TAU/game.Actor.CYCLE_LENGTH,0,TAU)
	motion = move_toward(motion,1.0 if running else 0.0,step*(10 if running else 7.5))
	game.actor.walk(phase,smoothstep(0,1,motion),game.clock)

func camera():
	var magic = active and game.move==3
	var wide = smoothstep(.28,1.76,game.tick)-smoothstep(3.18,4.18,game.tick) if magic else 0.0
	var orbit = Vector3(0,.92 if game.overhead else .485,1).rotated(Vector3.UP,yaw).normalized()
	focus = game.actor.position+Vector3.UP*(.8+wide*1.63)
	if magic:
		focus += facing*(reach*.49)*wide
	else:
		focus.x += clampf((.505-focus.x)*.24,-.45,.45)
		focus.z += clampf(-focus.z*.24,-.45,.45)
	if game.effects and hit_age>=0:
		focus += power*.113*Vector3(sin(hit_age*130),sin(hit_age*150),0)
	game.lens.size = lerpf(5.75 if game.overhead else 4.45,8.9,wide)
	game.lens.position = focus+orbit*12
	game.lens.look_at(focus)
	game.lens.far = 32
	for tree in columns:
		var relative = tree.position-focus
		var toward = Vector3(orbit.x,0,orbit.z).normalized().dot(relative)
		tree.visible = toward<.2 or absf(game.lens.basis.x.dot(relative))>game.lens.size*.85+3.6

func attack(action):
	if active or game.paused:
		return
	if action == 3:
		combo_step = -1
		combo_timer = 0.0
		pending.clear()
	start = game.actor.position
	var input = heading()
	if input.length_squared()>.01:
		facing = input
	var to_post = game.scene.dummy.position-start
	var magic = action==3
	var distance = to_post.length()
	armed = distance<=(4.6 if magic else 1.065) and facing.dot(to_post.normalized())>=(.55 if magic else .33)
	if armed:
		facing = to_post.normalized()
	reach = distance if armed else (3.25 if magic else .945)
	pull = 0
	if magic:
		var desired = clampf(3.12-reach,0,1.97)
		for index in range(1,21):
			var back = desired*index/20
			var spot = start-facing*back
			if bounded(spot).distance_to(spot)>.002:
				break
			pull = back
	game.actor.rotation.y = atan2(facing.x,facing.z)
	game.sword.rotation.y = game.actor.rotation.y-PI/2
	game.sword.position = start+facing*(reach-.505)
	active = true
	game.move = action
	game.tick = 0
	game.stopped = 0
	hit_age = -1
	if action == 0 or action >= 3:
		strikes = 0
	current = -1
	game.panel.sync()

func combo_input():
	if game.paused or (active and game.move == 3):
		return
	if active and (game.move==2 or pending.size()>=2 or combo_step==2):
		return
	combo_step = 0 if combo_timer<=0 or combo_step==2 else combo_step+1
	combo_timer = COMBO_WINDOW
	if active:
		pending.append(BARE_HAND[combo_step])
		return
	attack(BARE_HAND[combo_step])

func animate(step):
	var previous = game.tick
	var melee = game.move<3
	var rate = game.length_of_action()/DURATION[game.move] if melee else 1.0
	game.tick += step*rate
	for index in game.Actor.HITS[game.move].size():
		var contact = game.Actor.HITS[game.move][index]
		var kind = index if game.move==4 else game.move
		var magic = kind==3
		var lead = .425 if magic else .12
		if previous<contact-lead and game.tick>=contact-lead:
			game.sounds.play(2 if magic else 0,1.1-kind*.094)
		if previous<contact and game.tick>=contact:
			current = index
			if armed or magic:
				hit_kind = kind
				hit_age = 0
				game.stopped = [.017,.024,.038,.076][kind]
				game.tick = contact
				game.sounds.play(3 if magic else 1,1.12-kind*.12)
				if armed:
					strikes += 1
	if game.move==3 and previous<.62 and game.tick>=.62:
		game.sounds.play(4)
	var retreat = smoothstep(.125,.63,game.tick)-smoothstep(3.56,4.145,game.tick) if game.move==3 else 0.0
	var adjustment = 0.0
	if melee and armed:
		var fraction = game.tick/game.length_of_action()
		adjustment = (reach-.945)*(smoothstep(.0,.36,fraction)-smoothstep(.52,.74,fraction))
	game.actor.position = start+facing*(adjustment-pull*retreat)+Vector3.UP*.36*sin(PI*retreat)*minf(1,pull)
	game.actor.sample_action(game.move,game.tick,game.clock)
	var linking = melee and not pending.is_empty() and game.tick>=LINK_AT[game.move]*rate
	if linking or game.tick>=game.length_of_action():
		game.actor.position = start
		if linking:
			active = false
			attack(pending.pop_front())
			return
		if game.move==2:
			combo_step = -1
			combo_timer = 0.0
		active = false
		game.move = 4
		motion = 0
		game.tick = 0
		game.panel.sync()

func update(delta):
	var step = minf(.06,delta)
	yaw = wrapf(yaw+axis(KEY_Q,KEY_R)*step*2.3,-PI,PI)
	if not game.paused:
		combo_timer = maxf(0.0,combo_timer-step)
		step *= .35 if game.slow else 1.0
		if game.stopped>0:
			game.stopped -= step
		else:
			if hit_age>=0:
				hit_age += step
			game.clock += step
			if active:
				animate(step)
			else:
				travel(step)
	power = 0.0
	if hit_age>=0:
		power = [.085,.143,.215,.465][hit_kind]*exp(-hit_age*(5 if hit_kind==3 else 9))
	var angle = sin(hit_age*(21 if hit_kind==3 else 36))*power if armed else 0.0
	game.scene.dummy.basis = Basis(Vector3.UP.cross(facing),angle)
	game.scene.track_feet(game.actor)
	game.scene.wind(game.clock)
	game.sword.update_sword(game.tick if active and game.move==3 else 0,game.effects)
	game.sword.impact(hit_age,hit_kind,game.effects)
	if game.use_ink:
		game.sword.light.position = game.sword.to_global(game.sword.light.position)
		game.sprite.render(hit_age,hit_kind)
	camera()
	game.panel.bar.value = game.tick*100/game.length_of_action()
	var status = "自由练习"
	if active:
		status = ["一拳","二拳","踢腿","巨剑","连招"][game.move]
		if strikes>0:
			status += "  ·  %d 击" % strikes
		elif current>=0:
			status += "  ·  未中"
	elif heading().length_squared()>.1:
		status = "行走"
	game.panel.title.text = "演武台   /   "+("暂停" if game.paused else status)
