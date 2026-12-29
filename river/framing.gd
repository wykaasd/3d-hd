extends RefCounted
## x,z of the landmark, half sizes of the hold zone, approach distance,
## lens (width, elevation angle, azimuth, vertical offset), lead in map units.
## Blend on either side of the hold zone so turning back never snaps the lens.
const RAILS={
	1:[
		[Vector2(617,367),Vector2(37,39),119.,Vector4(545,39,2,31),Vector2(-8,-19)],
		[Vector2(670,161),Vector2(44,24),102.,Vector4(485,30,14,33),Vector2(-8,-17)],
		[Vector2(340,612),Vector2(119,45),125.,Vector4(559,39,0,25),Vector2(16,-21)],
		[Vector2(964,293),Vector2(36,28),112.,Vector4(479,33,10,29),Vector2(2,-12)]],
	2:[
		[Vector2(567,378),Vector2(88,48),135.,Vector4(501,32,0,31),Vector2(0,-14)],
		[Vector2(927,153),Vector2(39,102),143.,Vector4(563,34,3,24),Vector2(0,-25)],
		[Vector2(686,800),Vector2(53,72),146.,Vector4(608,34,-14,31),Vector2(16,-35)],
		[Vector2(222,782),Vector2(39,67),153.,Vector4(512,30,10,29),Vector2(23,-21)],
		[Vector2(1150,786),Vector2(44,96),144.,Vector4(479,41,-8,22),Vector2(-19,-6)],
		[Vector2(672,985),Vector2(648,29),107.,Vector4(564,40,1,21),Vector2(0,-19)],
		[Vector2(1582,357),Vector2(156,67),101.,Vector4(573,32,8,30),Vector2(9,-15)],
		[Vector2(2026,322),Vector2(132,55),119.,Vector4(549,31,-7,29),Vector2(5,-18)],
		# Look down the gap between the two flues, keeping the bell maker
		# and the sidestep in front of the forge in view.
		[Vector2(2535,373),Vector2(154,39),135.,Vector4(554,47,-12,24),Vector2(8,-10)],
		[Vector2(1970,789),Vector2(54,63),119.,Vector4(631,32,15,27),Vector2(-8,-23)],
		[Vector2(414,1277),Vector2(84,32),87.,Vector4(486,34,7,28),Vector2(3,-8)],
		[Vector2(1150,1330),Vector2(78,56),106.,Vector4(575,29,3,38),Vector2(-2,-18)],
		[Vector2(1150,1555),Vector2(49,55),114.,Vector4(662,33,14,34),Vector2(11,-25)],
		[Vector2(1930,1500),Vector2(92,51),129.,Vector4(627,32,-14,31),Vector2(-22,8)],
		[Vector2(2529,1557),Vector2(67,41),108.,Vector4(568,30,9,36),Vector2(0,-27)]],
	3:[
		[Vector2(848,433),Vector2(48,57),132.,Vector4(582,34,-6,34),Vector2(8,-17)],
		[Vector2(372,372),Vector2(36,30),126.,Vector4(571,35,12,33),Vector2(-15,-14)],
		[Vector2(995,248),Vector2(39,36),120.,Vector4(512,33,-3,34),Vector2(6,-14)]],
	4:[
		[Vector2(660,812),Vector2(36,43),139.,Vector4(600,30,0,31),Vector2(0,-22)],
		[Vector2(408,320),Vector2(45,31),140.,Vector4(547,30,8,33),Vector2(8,-12)],
		[Vector2(660,148),Vector2(67,62),124.,Vector4(608,29,0,51),Vector2(0,-12)]]
}

static func frame(zone:int,p:Vector2,lens:Vector4):
	var lead=Vector2.ZERO
	for rail in RAILS.get(zone,[]):
		var gap=((p-rail[0]).abs()-rail[1]).max(Vector2.ZERO).length()
		if gap>=rail[2]:continue
		var w=1.-smoothstep(0.,rail[2],gap)
		lens=lens.lerp(rail[3],w)
		lead=lead.lerp(rail[4],w)
	return [p+lead,lens]
