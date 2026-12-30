extends Node
## 不依赖总线设置的离线拟音器。stage(0, "") 将场景淡出。
## 所有源素材都是本脚本产生的噪声、撞击、衰减模态和早期反射。

const BEDS := ["_wind", "_rain", "_fire"]
const LEVELS := [
	Vector3.ZERO,
	Vector3(.082,.005,0), # 石阶
	Vector3(.043,.024,.011), # 药圃
	Vector3(.049,.066,0), # 湿林
	Vector3(.047,.009,.021), # 外堡
	Vector3(.008,.011,.013), # 秘室
	Vector3(.035,.009,.014), # 地窖
]
const TEMPO := [1., .97, .86, .72, 1.11, .69, .57]
const CUES := {
	"move":.076, "step":.105, "open":.138, "cancel":.101, "confirm":.146,
	"alert":.162, "hit":.195, "poison":.124, "flame":.174, "soul":.143,
	"bell":.141, "knock":.178, "false_knock":.153, "paper":.108, "end":.146,
	"warp":.132, "shot":.159, "lock":.163
}
const MAX_GAIN := .20
const BED_BUDGET := .135
const ACCENT_GAIN := .060
const VOICES := 4
var _level := .8
var _map := 0
var _fx := ""
var _elapsed := 0.
var _next_detail := 2.
var _target := Vector3.ZERO
var _blend := Vector3.ZERO
var _wind_speed := 1.
var _beds: Array[AudioStreamPlayer] = []
var _voices: Array[AudioStreamPlayer] = []
var _volume_by_voice: Array[float] = []
var _detail: AudioStreamPlayer
var _detail_gain := 0.
var _bank := {}
var _last := {}
var _early := {}
var _side := false
var _rng := RandomNumberGenerator.new()
var _thread := Thread.new()
var _maker := Maker.new()
var _busy := false

func _ready() -> void:
	_rng.randomize()
	for i in BEDS.size():
		_beds.append(_player())
	for i in VOICES:
		_voices.append(_player())
		_volume_by_voice.append(0.)
	_detail = _player()
	# 先发布短促的界面拟音，再制作长音效与环境底。主线程只接收成品。
	_busy = _thread.start(_maker.generate, Thread.PRIORITY_LOW) == OK
	if not _busy:
		_maker.generate()
		_collect()

func _player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = -80.
	add_child(p)
	return p

func _exit_tree() -> void:
	if _busy:
		_maker.cancel()
		_thread.wait_to_finish()
		_busy = false

func _collect() -> void:
	for key in _maker.take():
		var stream: AudioStreamWAV = key[1]
		var name_ := str(key[0])
		_bank[name_] = stream
		var i := BEDS.find(name_)
		if i >= 0:
			_beds[i].stream = stream
			_beds[i].play()
			_beds[i].stream_paused = true
	if not _early.is_empty():
		var now := Time.get_ticks_msec()
		for key in _early.keys():
			if _bank.has(key) or now - _early[key] > 450:
				var valid: bool = now - _early[key] <= 450
				_early.erase(key)
				if valid:
					play(key)

func stage(map_number: int, fx: String) -> void:
	var scene := clampi(map_number, 0, 6)
	if scene == _map and _fx == fx:
		return
	_map = scene
	_fx = fx
	_target = LEVELS[_map]
	if _map == 0:
		return
	match fx:
		"雨": _target.y += .086
		"火": _target.z += .101
		"毒": _target += Vector3(.013,.021,0)
		"魂": _target = Vector3(.065,.004,0)
		"夜": _target *= .76
		"晨": _target *= .63
		"血": _target *= .72
	_target *= minf(1., BED_BUDGET / maxf(.00001, _target.x + _target.y + _target.z))
	_next_detail = _rng.randf_range(.8, 3.)

func volume(level: float) -> void:
	_level = clampf(level,0.,1.) if is_finite(level) else 0.
	for i in _voices.size():
		_gain(_voices[i],_volume_by_voice[i])
	for i in _beds.size():
		_gain(_beds[i],_blend[i])
	if _detail != null:
		_gain(_detail, _detail_gain)

func _gain(p: AudioStreamPlayer, amount: float) -> void:
	p.volume_linear = _level * amount

func play(key: String) -> void:
	if not CUES.has(key) or _level == 0.:
		return
	var now := Time.get_ticks_msec()
	if now - _last.get(key, -5000) < (105 if key == "step" else 42):
		return
	if not _bank.has(key):
		_early[key] = now
		return
	var slot := -1
	var quietest := 99.
	for i in _voices.size():
		var p := _voices[i]
		if not p.playing:
			slot = i
			break
		if key in ["step","move"]:
			continue
		if p.stream == _bank.get("knock") or p.stream == _bank.get("false_knock"):
			continue
		var weight := _volume_by_voice[i] / (.07 + p.get_playback_position())
		if weight < quietest:
			slot = i
			quietest = weight
	if slot < 0:
		return
	_last[key] = now
	var v := _voices[slot]
	var clip := key
	var pitch := 1.
	if key == "step":
		_side = not _side
		var surface := "step" if _side else "_toe"
		if _map in [3,5]:
			surface = "_plank" if _side else "_board"
		elif _fx == "雨" or _map == 6:
			surface = "_wet" if _side else "_mud"
		if _bank.has(surface):
			clip = surface
		pitch = _rng.randf_range(.96,1.04) * (.97 if _side else 1.04)
	elif key in ["hit","shot","paper","lock","flame"]:
		pitch = _rng.randf_range(.95,1.05)
	v.stop()
	v.stream = _bank[clip]
	v.pitch_scale = pitch
	_volume_by_voice[slot] = minf(MAX_GAIN, CUES[key])
	_gain(v, _volume_by_voice[slot])
	v.play()

func _process(delta: float) -> void:
	if _busy:
		_collect()
		if not _thread.is_alive():
			_thread.wait_to_finish()
			_busy = false
			_collect()
	_elapsed += delta
	var k := 1. - exp(-delta * 2.45)
	_blend = _blend.lerp(_target, k)
	_wind_speed = lerpf(_wind_speed, .51 if _fx == "魂" else TEMPO[_map], k)
	for i in _beds.size():
		var player := _beds[i]
		if player.stream == null:
			continue
		var pause := _blend[i] < .00003 or _level <= 0.
		if player.stream_paused != pause:
			player.stream_paused = pause
		if not pause:
			var swell := .84 + .09 * sin(_elapsed * (.54 + .22*i)) + .07 * cos(_elapsed * (.24 + i*.09))
			_gain(player, _blend[i] * swell)
			if i == 0:
				player.pitch_scale = _wind_speed
	if _map > 0 and _level > 0.:
		_next_detail -= delta
		if _next_detail < 0.:
			_random_detail()

func _random_detail() -> void:
	_next_detail = _rng.randf_range(2.4,7.9)
	var pool: Array = [
		[], ["_bug","_twig"], ["_drop","_bug","_twig"], ["_drop","_bug","_drop"],
		["_jar","_twig"], ["_drop","_drop","_jar"], ["_drop","_pulse"]
	][_map]
	match _fx:
		"雨": pool = ["_drop","_drop","_twig"]
		"火":
			pool = ["_ember","_ember","_twig"]
			_next_detail *= .38
		"夜": pool = ["_bug","_drop","_bug"] if _map < 5 else ["_drop"]
		"魂","血": pool = ["_pulse","_drop","_pulse"]
		"毒": pool = ["_drop","_bug"] if _map < 5 else ["_drop","_pulse"]
	var clip: String = pool[_rng.randi_range(0,pool.size()-1)]
	if _bank.has(clip) and not _detail.playing:
		_detail.stream = _bank[clip]
		_detail.pitch_scale = _rng.randf_range(.82,1.16)
		_detail_gain = ACCENT_GAIN * (.60 if clip == "_bug" else .93)
		_gain(_detail, _detail_gain)
		_detail.play()

# 独立合成器只触及自己的缓冲与未发布的资源，不在线程里访问场景树。
class Maker:
	const HZ := 24000
	const LENGTHS := {
		"move":.07, "step":.202, "open":.295, "cancel":.15, "confirm":.22,
		"knock":.99, "false_knock":.99, "lock":.44, "bell":1.48, "hit":.43,
		"shot":.36, "paper":.33, "poison":.90, "alert":.63, "_plank":.26,
		"_board":.251, "_toe":.23, "_wet":.256, "_mud":.29,
		"flame":1.01, "soul":1.7, "warp":.75, "end":1.75,
		"_wind":5.33, "_rain":4.72, "_fire":3.91,
		"_drop":.54,"_bug":.78, "_ember":.36, "_jar":.54,"_twig":.36,"_pulse":.95
	}
	var mutex := Mutex.new()
	var queue: Array = []
	var done := false
	var rng := RandomNumberGenerator.new()
	var wave := PackedFloat32Array()

	func take() -> Array:
		mutex.lock()
		var batch := queue
		queue = []
		mutex.unlock()
		return batch

	func cancel() -> void:
		mutex.lock()
		done = true
		mutex.unlock()

	func generate() -> void:
		for name_ in LENGTHS.keys():
			mutex.lock()
			var finish := done
			mutex.unlock()
			if finish:
				return
			var a := bake(name_)
			mutex.lock()
			queue.append([name_, a])
			mutex.unlock()

	# 衰减振动。sweep 为起音和收束之间的频率差，急促下弯模拟敲击木石后的回弹。
	func mode(start: float, amp: float, hz: float, decay: float, sweep := 0., rise := .0012) -> void:
		var first := int(start*HZ)
		var phase := 0.
		var freq := TAU*hz/HZ
		var bend := TAU*sweep/HZ
		var fall := exp(-1./(decay*HZ))
		var inc := 1./maxf(1.,rise*HZ)
		var env := 0.
		for i in range(first,mini(wave.size(),first+int((6.*decay+rise)*HZ))):
			wave[i] += sin(phase) * amp * env
			phase += freq+bend
			bend *= fall
			if env < 1.:
				env = minf(1.,env+inc)
			else:
				amp *= fall

	# 两个时间常数不同的低通之差构成带通。快速碎响、摩擦和较缓的风都是噪声塑形。
	func rub(start: float, amp: float, low: float, high: float, decay: float, rise := .001, sustain := 0.) -> void:
		var first := int(start*HZ)
		var a := 1.-exp(-TAU*high/HZ)
		var b := 1.-exp(-TAU*low/HZ)
		var fast := 0.
		var slow := 0.
		var fall := exp(-1./(decay*HZ))
		var flat := first+int((rise+sustain)*HZ)
		var inc := 1./maxf(1.,rise*HZ)
		var env := 0.
		amp /= sqrt(maxf(.00001,a/(2.-a)+b/(2.-b)-2.*a*b/(a+b-a*b)))
		for i in range(first,mini(wave.size(),flat+int(5.*decay*HZ))):
			var sample := 2.*rng.randf()-1.
			fast += a*(sample-fast)
			slow += b*(sample-slow)
			wave[i] += (fast-slow)*amp*env
			if i >= flat:
				amp *= fall
			elif env < 1.:
				env = minf(1.,env+inc)

	func wood(t: float, a: float, weight := 1.) -> void:
		rub(t, .43*a, 440, 6300, .009*weight)
		mode(t,.56*a,361./weight,.019*weight,58)
		mode(t,.43*a,758./weight,.014*weight)
		mode(t,.26*a,179./weight,.026*weight,44)

	func bronze(t: float, a: float, hz: float, length: float) -> void:
		rub(t,.28*a,740.,6430.,.012)
		mode(t,.67*a,hz,length)
		mode(t,.16*a,hz*1.011,length*.79)
		mode(t,.43*a,hz*2.37,length*.60)
		mode(t,.24*a,hz*3.89,length*.28)
		mode(t,.13*a,hz*5.18,length*.14)

	func drop(t: float, a: float, f: float) -> void:
		rub(t,a*.41,650.,6030.,.011)
		mode(t,a*.51,f,.013,-f*.33,.001)
		mode(t+.008,a*.27,f*.67,.023,-f*.14)
		rub(t+.004,a*.19,680.,4500.,.039,.006)
		rub(t+.019,a*.1,145.,710.,.062,.017)

	func embers(t: float, length: float, count: int, a: float) -> void:
		for j in count:
			var time := t + rng.randf()*length
			var weight := a*rng.randf_range(.3,1.)
			rub(time,weight,540.,6700.,rng.randf_range(.002,.009),.00034)
			mode(time,weight*.73,rng.randf_range(180,1200),.008,430,.00031)

	func bake(key: String) -> AudioStreamWAV:
		rng.seed = 51887 + key.hash()
		var loop: bool = key in ["_wind","_rain","_fire"]
		var n := int(HZ * LENGTHS[key])
		var overlap := int(HZ*.23) if loop else 0
		wave.resize(n+overlap)
		wave.fill(0.)
		match key:
			"move":
				wood(.0,.75,.58)
			"step","_toe","_plank","_board","_wet","_mud":
				# 脚跟落地，鞋底压地，脚尖蹭砂。
				var roll := rng.randf_range(.033,.061)
				rub(.0,.22,30.,510.,.039,.005)
				rub(roll,.21,30.,450.,.036,.012)
				rub(.018,.117,760.,2370.,.035,.024)
				mode(.006,.23,85.,.031,42.,.006)
				if key in ["_plank","_board"]:
					wood(.001,.29,rng.randf_range(1.9,2.34))
					mode(.002,.21,138.,.044,19.)
				elif key in ["_wet","_mud"]:
					rub(roll-.022,.16,990.,6030.,.037,.008)
					for i in 8:
						drop(roll+rng.randf_range(0.,.083),.12,rng.randf_range(710.,2560.))
				else:
					embers(.018,.112,16,.104)
			"open":
				rub(.001,.34,340.,2350.,.041,.04)
				rub(.065,.1,2000.,7200.,.045,.022)
				wood(.12,.86,1.04)
			"cancel":
				wood(.001,.5,1.4)
				rub(.0,.25,400.,2900.,.027,.018)
			"confirm":
				wood(.001,.87,.8)
				bronze(.017,.37,1130.,.038)
			"alert":
				# 铜片抵住齿轮后滑移，刮擦中断。
				rub(.002,.3,370.,4800.,.044,.012)
				for i in 7:
					wood(.028*i,.49,.57)
				mode(.085,.32,1150.,.076,-180.,.018)
				mode(.087,.24,1618.,.061,-90.,.016)
				bronze(.21,.46,719.,.081)
			"hit":
				rub(.0,.25,200.,3250.,.029,.011)
				mode(.022,.82,67.,.051,126.)
				rub(.019,.67,50.,440.,.038)
				rub(.021,.61,1500.,8220.,.012)
				wood(.03,.51,1.63)
				rub(.038,.21,190.,2040.,.075)
			"poison":
				rub(0.,.32,3100.,9680.,.179,.06,.11)
				rub(.034,.28,720.,3170.,.145,.074)
				for i in 14:
					drop(rng.randf_range(.005,.67),rng.randf_range(.09,.42),rng.randf_range(460.,2000.))
			"flame":
				mode(.026,.35,53.,.076,144.)
				rub(.007,.47,48.,465.,.194,.047)
				rub(.015,.32,185.,1620.,.20,.079)
				rub(.053,.15,2460.,7370.,.167,.06)
				embers(.067,.57,30,.42)
			"soul":
				rub(0.,.19,90.,800.,.223,.26)
				rub(.042,.17,1600.,5020.,.273,.41)
				mode(.0,.26,91.,.27,36.,.22)
				mode(.1,.21,97.,.26,41.,.29)
				mode(.016,.13,292.,.22,-115.,.45)
				rub(.47,.19,29.,172.,.236,.035)
			"bell":
				bronze(.002,.77,812.,.315)
				mode(.001,.29,379.,.165)
			"knock","false_knock":
				for i in 3:
					var last: bool = i == 2 and key == "knock"
					var t := [.0,.194,.448][i] as float
					var gain := .92 if last else .45
					wood(t,gain,.96 if last else .88)
					bronze(t,gain*.56,1043.,.094 if last else .031)
					mode(t+.003,gain*.7,238.,.068 if last else .023)
			"paper":
				for i in 3:
					var t := [.0,.048,.181][i] as float
					rub(t,.19,1920.,7930.,.024,.021)
					rub(t+.013,.21,420.,2400.,.034,.009)
				embers(.055,.139,17,.21)
			"end":
				# 木匣落定后，谷风和余响一起散去。
				wood(.002,.69,1.65)
				mode(.003,.47,129.,.18,12.)
				rub(.0,.19,74.,1200.,.244,.15)
				rub(.035,.07,1300.,4130.,.308,.17)
				bronze(.165,.21,524.,.32)
			"warp":
				rub(.0,.26,1250.,5310.,.094,.186)
				rub(.0,.45,93.,921.,.15,.208)
				mode(.197,.41,92.,.072,66.)
			"shot":
				mode(.001,.33,287.,.039,95.)
				rub(.001,.43,630.,6040.,.013)
				wood(.0,.77,.64)
				rub(.007,.26,2560.,9300.,.06,.036)
				mode(.018,.13,1490.,.04,1211.,.013)
				rub(.02,.15,470.,3160.,.049,.008)
			"lock":
				rub(.001,.38,1220.,5200.,.051,.011)
				for i in 4:
					bronze(.006+.026*i,.31,1544.,.019)
				wood(.131,.75,1.36)
				mode(.137,.64,138.,.056,53.)
				bronze(.149,.52,607.,.063)
			"_drop":
				drop(.001,.59,1430.)
				drop(.055,.21,2100.)
				drop(.09,.086,1321.)
				rub(.011,.045,240.,2340.,.094)
			"_bug":
				# 草丛短促振翅，间隔随个体轻微错开。
				for i in 6:
					var t := i*.066 + (.15 if i > 3 else 0.) + rng.randf_range(.0,.012)
					var strength := .35+.26*sin(.72*i)
					mode(t,strength,3580.+rng.randf_range(-38,38),.014,-142.,.011)
					mode(t+.002,strength*.36,3757.,.009,-57.,.009)
					rub(t,.26,2930.,5800.,.018,.008)
			"_jar":
				bronze(.002,.47,1183.,.102)
				wood(.01,.25,1.12)
				mode(.0,.31,457.,.082)
			"_ember":
				embers(.0,.2,8,.7)
				rub(.001,.19,93.,660.,.061)
			"_twig":
				wood(.002,.52,.6)
				wood(.043,.33,.92)
				rub(0.,.17,700.,4410.,.05,.011)
				embers(.02,.08,6,.29)
			"_pulse":
				for t: float in [.0,.156]:
					mode(t,.62,64.,.067,23.,.018)
					rub(t,.28,45.,168.,.064,.017)
			"_wind","_rain","_fire":
				var duration := wave.size()/float(HZ)
				if key == "_wind":
					rub(0.,.5,44.,225.,.1,.01,duration)
					rub(0.,.18,238.,937.,.1,.01,duration)
					rub(0.,.072,1200.,3800.,.1,.01,duration)
					for i in 4:
						rub(rng.randf_range(0.,duration-.95),.2,285.,1320.,.33,.48)
				elif key == "_rain":
					rub(0.,.23,160.,1730.,.1,.01,duration)
					rub(0.,.18,850.,6730.,.1,.01,duration)
					for i in 234:
						rub(rng.randf()*duration,.24,1700.,7900.,rng.randf_range(.007,.021))
				else:
					rub(0.,.42,33.,321.,.1,.01,duration)
					rub(0.,.16,230.,1850.,.1,.01,duration)
					embers(.0,duration,161,.77)
		return encode(n,overlap)

	func encode(n: int, overlap: int) -> AudioStreamWAV:
		# 循环交界把延伸段等功率交叠到起点。一次性拟音收尾缓降至零。
		if overlap > 0:
			for i in overlap:
				var angle := PI*.5*i/overlap
				wave[i] = wave[n+i]*cos(angle)+wave[i]*sin(angle)
		else:
			var fade := mini(700,int(n*.14))
			for i in fade:
				wave[n-1-i] *= i/float(fade)
		var peak := 0.
		for i in n:
			peak = maxf(peak,absf(wave[i]))
		var scale := 29000./(maxf(peak,.00001)*1.26)
		# 左右早反射错开 7 毫秒。直达声与反射合计不会超过 .89 满量程。
		var data := PackedByteArray()
		data.resize(4*n)
		for i in n:
			var a := i-409
			var b := i-577
			var c := i-989
			var left := wave[a+n if a < 0 else a] if a >= 0 or overlap else 0.
			var right := wave[b+n if b < 0 else b] if b >= 0 or overlap else 0.
			var room := wave[c+n if c < 0 else c] if c >= 0 or overlap else 0.
			var mid := wave[i]+room*.08
			var gain := scale
			if overlap == 0 and n-1-i < 320:
				gain *= (n-1-i)/320.
			data.encode_s16(4*i,roundi((mid+left*.18)*gain))
			data.encode_s16(4*i+2,roundi((mid+right*.18)*gain))
		var stream := AudioStreamWAV.new()
		stream.mix_rate = HZ
		stream.stereo = true
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.data = data
		if overlap > 0:
			stream.loop_begin = 0
			stream.loop_end = n
			stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		return stream
