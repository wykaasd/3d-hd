extends SceneTree
var stage
func _initialize():
	call_deferred("check_controls")

func key(code,down):
	var event = InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func press(code):
	key(code,true)
	key(code,false)

func advance(count):
	for index in range(count):
		stage.arena.update(1./60)

func check_controls():
	stage = load("res://stage.tscn").instantiate()
	root.add_child(stage)
	await process_frame
	stage.set_process(false)
	var arena = stage.arena
	key(KEY_J,true)
	advance(22)
	assert(not arena.active and arena.strikes==1)
	key(KEY_J,false)
	advance(18)
	press(KEY_J)
	assert(arena.active and stage.move==0)
	advance(4)
	press(KEY_J)
	assert(arena.pending.size()==1 and arena.pending[0]==1)
	advance(3)
	press(KEY_J)
	assert(arena.pending.size()==2 and arena.pending[1]==2)
	advance(13)
	assert(stage.move==1 and arena.strikes==1)
	advance(18)
	assert(stage.move==2 and arena.strikes==2)
	advance(28)
	assert(not arena.active and arena.strikes==3)
	press(KEY_J)
	assert(stage.move==0)
	advance(22)
	press(KEY_J)
	assert(stage.move==1)
	advance(30)
	assert(not arena.active and arena.strikes==2)
	advance(10)
	press(KEY_J)
	assert(stage.move==0)
	advance(25)
	print("HOLD / RESET / TRIPLE / DOUBLE OK")
	press(KEY_O)
	advance(163)
	assert(arena.strikes==1)
	advance(120)
	var start = stage.actor.position
	key(KEY_A,true)
	key(KEY_W,true)
	advance(34)
	assert(abs(stage.actor.position.distance_to(start)-1.326)<.001)
	for index in 48:
		advance(1)
		for suffix in [".L",".R"]:
			var hand = stage.actor.pose("hand"+suffix).origin
			var shoulder = stage.actor.pose("upper_arm"+suffix).origin
			assert(hand.is_finite() and hand.y<shoulder.y and abs(hand.x)>.13)
	press(KEY_J)
	press(KEY_J)
	press(KEY_J)
	advance(19)
	assert(stage.move==1)
	advance(18)
	assert(stage.move==2)
	advance(34)
	assert(not arena.active and arena.motion>0)
	print("RUN / MOVING COMBO OK")
	key(KEY_A,false)
	key(KEY_W,false)
	press(KEY_J)
	advance(89)
	assert(arena.strikes==0)
	advance(70)
	key(KEY_Q,true)
	advance(82)
	advance(82)
	key(KEY_Q,false)
	assert(abs(arena.yaw-.16)<.01)
	key(KEY_R,true)
	advance(41)
	key(KEY_R,false)
	assert(arena.yaw< -1)
	var last = stage.actor.position
	key(KEY_S,true)
	advance(20)
	key(KEY_S,false)
	assert((stage.actor.position-last).dot(stage.lens.basis.z)>.53)
	key(KEY_D,true)
	advance(420)
	key(KEY_D,false)
	assert(stage.actor.position.x<=4.19 and stage.actor.position.z<=3.641)
	press(KEY_B)
	assert(not stage.live)
	stage.draw_frame()
	press(KEY_B)
	assert(stage.live)
	press(KEY_V)
	assert(not stage.use_ink)
	press(KEY_V)
	assert(stage.use_ink)
	print("CONTROLS OK")
	quit()
