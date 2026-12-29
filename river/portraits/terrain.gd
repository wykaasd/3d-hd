extends RefCounted
## Height of the village lanes away from the old arched bridge.
## Keep in step with village.py / terrace_y. Both values are in native map pixels.
static func altitude(p: Vector2) -> float:
	var home = clampf((356.-p.y)/80.,0.,1.) * clampf((463.-p.x)/100.,0.,1.)
	var hill = clampf((364.-p.y)/90.,0.,1.) * clampf((p.x-765.)/112.,0.,1.)
	var south = clampf((p.y-459.)/112.,0.,1.) * clampf((453.-p.x)/88.,0.,1.)
	return 21.6*maxf(home,hill) + 15.*south
