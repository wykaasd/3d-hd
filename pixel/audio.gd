extends Node
var game
var song
var water
var square
var coda_player
var all={}
var effects=[]
var cursor=0
var end_music=false
var battle_music
var mountain_music
var silent=false
const NAMES={"step":"audio/walk","bell":"audio/story/bell","leaves":"audio/story/leaves","cloth":"farewell/sound/cloth","wood":"audio/story/wood","jade":"audio/story/jade","skim":"audio/story/skim","plop":"audio/story/plop","page":"audio/paper","finish":"audio/finish","chime":"audio/chime","bowl":"audio/bowl"}

func setup(host):
	game=host
	silent=game.test_mode or DisplayServer.get_name()=="headless"
	for id in NAMES:all[id]=load("res://"+NAMES[id]+".wav")
	for i in 8:
		var p=AudioStreamPlayer.new()
		effects.append(p)
		add_child(p)
	song=player("audio/village.wav")
	water=player("audio/story/springs.ogg")
	square=player("audio/story/square.ogg")
	coda_player=player("audio/story/answer.ogg")
	battle_music=player("river/music/current.ogg")
	mountain_music=player("river/music/temple.ogg")
	battle_music.stream.loop=true
	mountain_music.stream.loop=true
	coda_player.finished.connect(func():end_music=false)

func player(path):
	var p=AudioStreamPlayer.new()
	add_child(p)
	p.stream=load("res://"+path)
	p.volume_db=-70.
	return p

func focus(away):
	for p in get_children():p.stream_paused=away or silent

func mute(value):
	silent=value or game.test_mode or DisplayServer.get_name()=="headless"
	focus(false)

func fx(id,pitch=1.,db=-6.):
	if silent:return
	cursor=(cursor+1)%effects.size()
	var p=effects[cursor]
	p.stream=all[id]
	p.volume_db=db
	p.pitch_scale=pitch
	p.play()

func coda():
	if silent:return
	end_music=true
	coda_player.volume_db=-16.
	coda_player.play()

func fade(p,target,dt):
	var volume=move_toward(db_to_linear(p.volume_db),target,dt*.37)
	if volume<=.0005:
		if p.playing:p.stop()
		p.volume_db=-80.
		return
	p.volume_db=linear_to_db(volume)
	if not p.playing:p.play()

func tick(dt):
	if silent:return
	if game.mode not in ["talk","chapter","credits"]:end_music=false
	if coda_player.playing:fade(coda_player,.25 if end_music else 0.,dt)
	var peak=game.mode in ["knock","trial","skip"]
	var main=game.mode in ["title","new","load","replace"]
	var combat=game.mode=="battle"
	var high=not main and (game.land==4 or game.mode=="passage")
	fade(battle_music,.33 if combat else 0.,dt*1.4)
	fade(mountain_music,.42 if high and not end_music and not combat else 0.,dt)
	fade(song,0. if end_music or high or combat else .12 if peak else .245 if game.mode=="talk" else .34,dt)
	fade(square,.55 if not main and game.land==2 and not peak and game.mode=="walk" else 0.,dt)
	var river=game.land==1 and absf(game.pos.x-615)<111
	fade(water,.15 if not main and not end_music and (game.land==3 or river) else 0.,dt)
