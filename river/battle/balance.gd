extends SceneTree
const Match = preload("res://river/battle/current.gd")
func _initialize():
	var errs = 0
	for i in Match.ENEMIES.size():
		var id = Match.ENEMIES.keys()[i]
		for pair in [[0,""],[0,"zhu"],[0,"stone"],[[0,1,1,2,2,3][i],"zhu"],[[0,1,1,2,2,3][i],"stone"]]:
			var game = Match.new()
			game.setup(id,{"level":i+1,"power":pair[0],"armor":pair[0],"ally":pair[1],"potions":3})
			var log_s = ""
			while not game.done and game.turns < 50:
				var m = game.suggest()
				log_s += str(m+1)
				if game.resolve(m).is_empty():
					errs += 1
					break
			if not game.result().won: errs+=1
			print("%-6s %+d %-5s %2d turns  %3d HP, %d meds, foe %3d  %s" % [id,pair[0],pair[1],game.turns,game.hp,game.used,game.creature_hp,log_s])
	errs += journeys()
	quit(1 if errs else 0)

# Exercise the actual campaign progression without optional income or upgrades.
class FlatMap:
	func safe(coords):return coords

func journeys():
	var route=preload("res://river/route.gd").new()
	var ground=FlatMap.new()
	route.setup([ground,ground,ground,ground,ground])
	if route.fault!="":
		printerr(route.fault)
		return 1
	var errs=0
	var fights=0
	var seen={}
	for mask in 64:
		var reply=mask&1
		var i=1
		route.restore({},reply)
		route.state.ally="zhu" if reply else "stone"
		for j in 120:
			if route.state.done or route.active.is_empty():break
			var e=route.active
			if e.kind=="choice":
				route.state.flags[e.choices[(mask>>i)&1].flag]=true
				i+=1
			if e.kind=="battle":
				var game=Match.new()
				var stats=route.stats()
				game.setup(e.arg,stats)
				for step in 80:
					if game.done:break
					if game.resolve(game.suggest()).is_empty():break
				fights+=1
				if not game.result().won:
					printerr("Failed route ",mask," @ ",e.id," ",stats)
					errs+=1
					break
				route.state.potions-=game.used
				var key="%s - %s"%[stats.ally,game.id]
				if not seen.has(key):
					print(key," LV",stats.level," +",stats.power,": ",game.turns," turns, meds ",game.used,", left HP ",game.hp)
					seen[key]=true
			route.end_event(e,reply)
		if not route.state.done:errs+=1
	print("CAMPAIGN LOGIC routes=64 fights=",fights," errors=",errs)
	return errs
