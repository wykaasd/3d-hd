extends SceneTree
## Godot 4.8 --headless --path <游戏工程> --script res://sound/test.gd
const Ambient = preload("ambient.gd")

func _initialize() -> void:
	run.call_deferred()

func _energy(stream: AudioStreamWAV, t: float, duration: float) -> float:
	var pcm := stream.data
	var i0 := int(t*stream.mix_rate)
	var i1 := mini(int((t+duration)*stream.mix_rate), pcm.size()>>2)
	var accum := 0.
	for i in range(i0,i1):
		var f := pcm.decode_s16(4*i)/32768.
		accum += f*f
	return sqrt(accum/(i1-i0))

func run() -> void:
	var start := Time.get_ticks_usec()
	var env := Ambient.new()
	env.stage(2,"夜")
	env.volume(.73)
	root.add_child(env)
	var start_ms := (Time.get_ticks_usec()-start)/1000.
	env.play("move")
	env.play("knock")
	var frames := 0
	var last := Time.get_ticks_usec()
	var longest := 0.
	while env._busy:
		await process_frame
		var elapsed := Time.get_ticks_usec()-last
		last = Time.get_ticks_usec()
		longest = maxf(longest,elapsed/1000.)
		frames += 1
		assert(frames < 1000)
	var done_ms := (Time.get_ticks_usec()-start)/1000.
	print("ready %.2f ms  full bank %.2f ms  %d frames  max frame %.2f ms" % [start_ms,done_ms,frames,longest])
	assert(env._bank.size() == Ambient.Maker.LENGTHS.size())
	assert(env._voices.size()==env.VOICES)
	assert(env._beds.size()==3)
	assert(env._early.is_empty())
	assert(env._last.has("move") and env._last.has("knock"))
	var total := 0
	var hashes := {}
	for key in env._bank.keys():
		var wav: AudioStreamWAV = env._bank[key]
		assert(wav.format == AudioStreamWAV.FORMAT_16_BITS and wav.stereo)
		assert(wav.mix_rate == 24000)
		var pcm := wav.data
		var frames_ := pcm.size() >> 2
		var peak := 0.
		var power := 0.
		var delta_max := 0
		for idx in range(0,pcm.size(),2):
			var v := pcm.decode_s16(idx)
			power += v*v
			peak = maxf(peak,absf(v))
			if idx >= 4:
				delta_max = maxi(delta_max,absi(v-pcm.decode_s16(idx-4)))
		var rms := sqrt(power/(frames_*2))/32768.
		total += pcm.size()
		assert(peak <= 29000. and peak > 12000. and rms > .015, str(key))
		if key in env.BEDS:
			assert(wav.loop_mode==AudioStreamWAV.LOOP_FORWARD and wav.loop_end==frames_)
			for ch in [0,2]:
				assert(absi(pcm.decode_s16(ch)-pcm.decode_s16(pcm.size()-4+ch)) <= delta_max)
		else:
			assert(wav.loop_mode==AudioStreamWAV.LOOP_DISABLED)
			assert(pcm.decode_s16(0)==0 and pcm.decode_s16(pcm.size()-4)==0)
		assert(not hashes.has(hash(pcm)))
		hashes[hash(pcm)] = true
		print("%-15s  %.3f s  peak %.2f dB  rms %.2f dB" % [key,wav.get_length(),linear_to_db(peak/32768.),linear_to_db(rms)])
	for key in ["knock","false_knock"]:
		var a := _energy(env._bank[key],.0,.125)
		var b := _energy(env._bank[key],.194,.125)
		var c := _energy(env._bank[key],.448,.125)
		print(key," strength ", [a,b,c])
		assert(absf(a-b)<a*.16)
		assert(c>2.*a if key=="knock" else absf(c-a)<a*.16)
		assert(_energy(env._bank[key],.143,.04)<a*.1)
	assert(env._voices.size()*env.MAX_GAIN + env.BED_BUDGET+env.ACCENT_GAIN < 1.01)
	env.volume(1.)
	var count := 0
	var first := 0
	var maxcost := 0
	for map in range(1,7):
		for fx in ["","雨","晨","毒","夜","血","魂","火"]:
			first = Time.get_ticks_usec()
			env.stage(map,fx)
			var delay := env._next_detail
			for i in 100:
				env.stage(map,fx)
			assert(env._next_detail==delay)
			for t in 8:
				env._process(.11)
				var v := env._blend
				assert(v.x+v.y+v.z<=env.BED_BUDGET+.00001)
			for key in env.CUES.keys():
				env.play(key)
			env.play("unregistered")
			assert(env.get_child_count()==env.VOICES+env.BEDS.size()+1)
			maxcost = maxi(maxcost,Time.get_ticks_usec()-first)
			count += 1
			await process_frame
	env.volume(0.)
	env._process(.1)
	for p in env.get_children():
		assert(is_zero_approx(p.volume_linear))
	env.volume(1.2)
	assert(env._level == 1.)
	env._process(.1)
	assert(env._beds[0].volume_linear>0.)
	env.stage(0,"")
	for i in 40:
		env._process(.1)
	for bed in env._beds:
		assert(bed.stream_paused)
	env.queue_free()
	await process_frame
	# 若用户在缓存尚未生成时就返回桌面，也须回收后台工作线程。
	var quick := Ambient.new()
	root.add_child(quick)
	quick.play("lock")
	quick.queue_free()
	await process_frame
	# 混音器有独立的工作周期，等待退场后的最后一组音频请求释放。
	await create_timer(.4).timeout
	print("PASS ",total," bytes  ",hashes.size()," unique clips  ",count," transitions  max folded update ", maxcost," us")
	quit(0)
