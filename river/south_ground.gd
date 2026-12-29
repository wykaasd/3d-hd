extends RefCounted
## Same crowns and step centre lines as tools/diorama/southcity.py.
static func altitude(p: Vector2) -> float:
	var x := p.x
	var z := p.y
	if x >= 2410. and z >= 1250.:
		return 42.
	if x >= 2310. and z >= 1150.:
		if z < 1250. and absf(x - 2530.) <= 44.:
			return (z - 1150.) * .42
		if absf(z - 1322.) <= 41. or absf(z - 1584.) <= 36. or absf(z - 1908.) <= 39.:
			return minf(42., (x - 2310.) * .42)
		return 0.
	if z < 1430.:
		return 0.
	var u := (z - 1430.) / 130.
	if absf(x - 1150.) <= 45.5 and z <= 1690.:
		u *= .5
		return 112. * u * (1. - u)
	if z <= 1560.:
		if absf(x - 220.) <= 35.:return 72. * u * (1. - u)
		if absf(x - 690.) <= 36.:return 32. * u * (1. - u)
		if absf(x - 1510.) <= 33.:return 44. * u * (1. - u)
	return 0.
