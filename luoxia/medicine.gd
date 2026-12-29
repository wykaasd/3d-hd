extends Node3D

# These reservations and their order are part of the original navigation mesh.
# Models keep their world pivots so either marker can clear independently.
const MARKERS={
	"HerbTrailLow": Vector2(151.64,-120.22),
	"HerbTrailHigh": Vector2(170.5,-138.6)
}

func build(ridge)->void:
	var trail:Node3D=ridge.arcade.placed(ridge,"waymarks")
	add_child(trail)
	for key in MARKERS:
		var p:Vector2=MARKERS[key]
		ridge.terrain.reserve(p,1.16)
		ridge.terrain.reserve(p,.36,true)
		var marker:MeshInstance3D=trail.find_child(key,true,false)
		marker.position=Vector3(p.x,ridge.terrain.surface(p),p.y)
		ridge.sign_at(marker,"旧 药 道",Vector3(0,1.791,.115),.0056,Color("ffe4a8"))
		marker.get_child(-1).double_sided=false
	ridge.terrain.reserve(Vector2(163.8,-131.6),3.63)
	ridge.terrain.reserve(Vector2(155.1,-137.7),3.87)
	for part:MeshInstance3D in trail.find_children("*","MeshInstance3D",true,false):
		ridge.scenery.append([part,(part.global_transform*part.get_aabb()).grow(.107)])
