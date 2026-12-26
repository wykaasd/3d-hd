extends Node
# Short object sounds generated locally, no file dependencies.
const RATE=22050
var bank={}
var player=[]
var cursor=0
var r=RandomNumberGenerator.new()
func _ready():
	r.seed=444
	for i in 5:
		var a=AudioStreamPlayer.new()
		a.volume_db=-9.
		add_child(a)
		player.append(a)
	for id in ["till","sow","water","harvest","fill","sell","night","morning","tap","step"]:
		bank[id]=effect(id)

func play_fx(kind):
	if not bank.has(kind):return
	var a=player[cursor]
	cursor=(cursor+1)%player.size()
	a.stream=bank[kind]
	a.play()

func effect(kind):
	var clip=AudioStreamWAV.new()
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate=RATE
	var len_sec={"tap":.09,"step":.078,"till":.22,"sow":.24,"water":.38,"fill":.47,"harvest":.2,"sell":.32,"night":.49,"morning":.33}[kind]
	var samples=int(RATE*len_sec)
	var arr=PackedByteArray()
	arr.resize(samples*2)
	var soft=0.
	for j in samples:
		var t=float(j)/RATE
		var n=r.randf_range(-1,1)
		soft=lerpf(soft,n,.28)
		var signal_value=0.
		match kind:
			"tap","step":
				signal_value=(.26*sin(TAU*t*(630.-t*2180.))+.11*soft)*exp(-t*53.)
			"till":
				signal_value=(.9*soft+.47*sin(TAU*t*(178.-t*548.)))*exp(-t*21.)
			"sow":
				var u=fposmod(t,.068)
				signal_value=(soft*.9+.16*sin(6200.*t))*exp(-u*49.)
			"water","fill":
				var u=fposmod(t,.063)
				signal_value=soft*.36+n*.073+.126*exp(-u*41.)*sin(TAU*u*(710.+sin(t*21.)*305.+u*2054.))
			"harvest":signal_value=(.57*sin(TAU*t*(210.+t*2970.))+.35*soft)*exp(-t*20.)
			"sell":signal_value=(.33*sin(10360.*t)+.22*sin(15190.*t)+.21*soft)*exp(-t*15.)
			"night":signal_value=soft*.24*sin(PI*t/len_sec)
			"morning":signal_value=sin(t*14600.+sin(t*43.)*23.)*.12*pow(sin(t*23.),2)
		var env=smoothstep(0.,.004,t)*(1.-smoothstep(len_sec*.58,len_sec,t))
		arr.encode_s16(j*2,int(clampf(signal_value*env,-1.,1.)*28200.))
	clip.data=arr
	return clip
