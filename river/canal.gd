extends RefCounted
## Native map units. Ramps meet the treads at their centre line.
static func altitude(p:Vector2)->float:
	var x=p.x
	var z=p.y
	if z>=1020.:return preload("res://river/south_ground.gd").altitude(p)
	if z>=676. and z<=908.:
		var u=(z-676.)/232.
		if absf(x-688.)<=51.:return 128.*u*(1.-u)
		if absf(x-224.)<=46.:return 52.*u*(1.-u)
		if absf(x-1150.)<=48.:return 18.*u*(1.-u)
		if absf(x-1510.)<=36.:return 36.*u*(1.-u)
		if absf(x-1970.)<=49.:return 116.*u*(1.-u)
		if absf(x-2530.)<=38.:return 48.*u*(1.-u)
		return 0.
	if z>521.:return minf(clampf((x-320.)/72.,0.,1.),clampf((814.-x)/72.,0.,1.))*clampf((593.-z)/72.,0.,1.)*24.
	var court=minf(clampf((x-320.)/72.,0.,1.),clampf((814.-x)/72.,0.,1.))*24.
	if x<790. or x>1046.:return court
	# The cross lane meets the landing at z=192. The upper gate apron is
	# full height, including the two shoulders beside the watch houses.
	var left=clampf((x-790.)/60.,0.,1.)
	var right=clampf((1046.-x)/40.,0.,1.)
	var lower=clampf((292.-z)/72.,0.,1.)*left*right
	var upper=clampf((192.-z)/72.,0.,1.)*left*right
	return maxf(court,lerpf(lower+upper,2.,(1.-smoothstep(120.,171.,z))*smoothstep(805.,844.,x)) * 25.)
