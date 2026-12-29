extends Node
var clips := {}
var voices := []
var cursor := 0

func _ready():
	var random = RandomNumberGenerator.new()
	random.seed = 203
	for index in range(5):
		var duration = [.18,.28,.63,.85,1.18][index]
		var bytes = PackedByteArray()
		bytes.resize(int(duration*24000)*2)
		var filtered = 0.0
		for sample in range(bytes.size()/2):
			var time = sample/24000.0
			var ratio = time/duration
			var noise = random.randf_range(-1,1)
			filtered = lerpf(filtered,noise,.092)
			var value = filtered*sin(PI*ratio)*.64
			if index in [1,3]:
				var bass = 52 if index==3 else 103
				value = (.47*sin(TAU*(bass*time-.65*exp(-time*54)))+.74*filtered)*exp(-ratio*6)+noise*.36*exp(-time*85)
			elif index==4:
				value = (.057*sin(2664*time)+.042*sin(5420*time)+filtered*.48)*sin(PI*ratio)
			bytes.encode_s16(sample*2,int(clampf(value,-1,1)*30000))
		var clip = AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 24000
		clip.data = bytes
		clips[index] = clip
	for index in range(6):
		var voice = AudioStreamPlayer.new()
		voices.append(voice)
		add_child(voice)

func play(index,pitch=1.0):
	var voice = voices[cursor]
	cursor = (cursor+1)%voices.size()
	voice.stream = clips[index]
	voice.pitch_scale = pitch
	voice.play()
