extends Node
## 进入地图不重播同一段，换曲在两套播放器间交叉淡入淡出。
var songs:Dictionary={}
var current:=""
var voice=0
var channels=[]
var ramps=[0.,0.]
var volume:=5
var quiet:=false
var duck:=false
func _ready():
	for n in ["jade","kiln","blood"]:
		var stream=load("res://score/"+n+".ogg")
		stream.loop=true
		songs[n]=stream
	for i in 2:
		var p=AudioStreamPlayer.new()
		add_child(p)
		p.volume_db=-70.
		channels.append(p)
func cue(id:String):
	if current==id:return
	current=id
	voice=1-voice
	if id=="" or not songs.has(id):return
	var p=channels[voice]
	p.stream=songs[id]
	p.volume_db=-70.
	ramps[voice]=0.
	p.play()
func _process(delta:float):
	for j in 2:
		var p=channels[j]
		var target=1. if j==voice and current!="" else 0.
		ramps[j]=move_toward(ramps[j],target,delta*.84)
		var gain=float(volume)*.062*(.55 if duck else 1.)
		p.volume_db=linear_to_db(maxf(.0001,(0. if quiet else gain)*float(ramps[j])))
		if ramps[j]<=0 and p.playing:p.stop()
