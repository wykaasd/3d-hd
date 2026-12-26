extends RefCounted

# One cycle returns to the same supporting foot. The player's body is
# scaled to 1.64 m, but the rig and the boot contact points use model metres.
const WALK_CYCLE := 1.78
const RUN_CYCLE := 2.54
const UPPER := .3401
const LOWER := .3101

# Ankle path in character space, starting at touchdown. Each key holds
# forward travel, height above ground and the pitch of the sole in radians.
# During support the boot moves back at ground speed. As the heel lifts,
# keep the tip of the boot in place; swing the heel up under the tunic.
const RUN := [
	Vector3(.200,.100,-.14), Vector3(.026,.090,0.),
	Vector3(-.144,.117,.16), Vector3(-.268,.174,.59),
	Vector3(-.398,.233,.99), Vector3(-.445,.327,1.28),
	Vector3(-.395,.420,1.40), Vector3(-.289,.466,1.35),
	Vector3(-.162,.440,1.18), Vector3(-.032,.382,.97),
	Vector3(.090,.316,.72), Vector3(.211,.270,.44),
	Vector3(.310,.234,.15), Vector3(.348,.218,-.09),
	Vector3(.345,.205,-.24), Vector3(.308,.164,-.27)
]
const WALK := [
	Vector3(.312,.106,-.24), Vector3(.182,.093,-.04),
	Vector3(.058,.090,0.), Vector3(-.064,.090,0.),
	Vector3(-.186,.094,.02), Vector3(-.291,.129,.23),
	Vector3(-.369,.174,.58), Vector3(-.400,.209,.87),
	Vector3(-.342,.243,1.02), Vector3(-.239,.251,.96),
	Vector3(-.112,.232,.79), Vector3(.016,.208,.56),
	Vector3(.134,.183,.26), Vector3(.243,.169,-.04),
	Vector3(.331,.150,-.23), Vector3(.367,.131,-.30)
]

static func sample(keys: Array, step: float) -> Vector3:
	var cursor := step*keys.size()
	var i := floori(cursor)
	var pose: Vector3 = keys[i]
	return pose.cubic_interpolate(keys[(i+1)%16],keys[(i+15)%16],keys[(i+2)%16],cursor-i)

# Solve the two rigid segments in the sagittal plane. The unposed knee
# is already 8 mm forward of the hip and ankle in the imported skeleton.
static func leg(step: float, run: float, hip_height: float) -> Vector3:
	var ankle := sample(WALK,step).lerp(sample(RUN,step),run)
	var fall := hip_height-ankle.y
	var cosine := (ankle.x*ankle.x+fall*fall-UPPER*UPPER-LOWER*LOWER)/(2.*UPPER*LOWER)
	# Ease the last few degrees of extension to avoid locking the knee.
	if cosine>.90:
		cosine=.90+.084*(1.-exp(-11.90*(cosine-.90)))
	var flex := acos(clampf(cosine,-.97,.984))
	var thigh := atan2(-ankle.x,fall)-atan2(LOWER*sin(flex),UPPER+LOWER*cos(flex))+.0235
	var knee := flex-.0493
	return Vector3(thigh,knee,ankle.z-thigh-knee)
