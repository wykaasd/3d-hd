extends SceneTree
## Freeze the visual rail positions and riverbank anchors at the exact spacing of
## the old quay mesh. The game only needs these samples in Blender and the
## water-contact subset to paint the boat wakes. No navigation data is changed.
const Town=preload("res://qinghe.gd")
const Water=preload("res://qinghe_banks.gd")
class Survey extends "res://luoxia/masonry.gd":
	var data:={"banks":[],"rail":[],"shore":[],"outcrops":[],"steps":[]}
	var contact:=[]
	var outer:=false
	var normal:Vector3
	func point(p:Vector3)->Array:return [p.x,p.y,p.z]

	func rock(p:Vector3,r:float,h:float):
		if outer:data.outcrops.append([point(p),r,h])
		else:
			data.shore.append([point(p),r,h,point(normal)])
			if absf(p.y+.38)<r:contact.append([p.x,p.z,r])
		super.rock(p,r,h)

	func bank(water,style:int,start:Vector2,along:Vector2,count:int,north:bool)->void:
		var samples=[]
		var raw=[]
		for i in count+1:
			var t=float(i)/count
			var station=water.ground_point(style,start.x+along.x*t,start.y+along.y*t)
			samples.append(station)
			raw.append(point(station))
		normal=Vector3.LEFT if along.y else Vector3.BACK if north or samples[0].z>61 else Vector3.FORWARD
		data.banks.append([raw,point(normal)])
		for i in count:
			# Advance the two original tint draws before placing each railing.
			rng.randf()
			rng.randf()
			if i%3!=0 or i+3>count:continue
			var a:Vector3=samples[i]
			var b:Vector3=samples[i+3]
			var center:=a.lerp(b,.5)
			if along.x:
				if absf(center.x-182)<4.35 or absf(center.x-135)<3.9 or absf(center.x-235)<3.95:continue
				if center.z>62 and (absf(center.x-172)<3.85 or absf(center.x-192)<3.85):continue
			elif absf(center.z-3)<4.65:continue
			if (center.x>116 and center.x<129) or (center.x>200 and center.x<219) or (center.z< -10) or (i/3)%9>=6:
				if i%6==0:
					for k in 3:
						var r=rng.randf_range(.34,1.23)
						var foot=center+normal*r+Vector3(rng.randf()-.5,-.61,rng.randf()-.5)
						rock(foot,r,r*.89)
				continue
			data.rail.append([point(a),point(b),north,i%27==15,point(normal)])

	func stairs_survey(a:Vector2,b:Vector2,width:float):
		var dir:=Vector3(b.x-a.x,0,b.y-a.y).normalized()
		var right:=UP.cross(dir)
		var count:=ceili(a.distance_to(b)/.358)
		for i in count:
			var pos:=a.lerp(b,(i+.5)/count)
			var p:=Vector3(pos.x,0.,pos.y)
			for side in [-1,1]:
				var base:Vector3=p+right*(width*.25*side)
				base.y=land.ground(Vector2(base.x,base.z))
				data.steps.append([point(base),point(right),point(dir),width,side])
				rng.randf()

	func outer_rocks():
		for group in [[86,-37,10,5],[82,-18,6,3],[98,-64,8,6],[94,24,9,4],[84,39,13,7],[92,62,16,7],[126,83,12,6],[225,89,9,3],[268,68,11,6],[274,19,15,8],[276,-16,18,9],[264,-59,16,9],[241,-69,12,7],[119,-69,8,5]]:
			for i in 13:
				var p=Vector2(group[0],group[1])+Vector2.RIGHT.rotated(rng.randf()*TAU)*rng.randf_range(0.,group[2]*.72)
				var r=rng.randf_range(1.3,group[2]*.54)
				var height=group[3]*rng.randf_range(.45,1.43)
				var y=land.ground(p)-.9
				if p.x>land.west_edge(p.y)-.5 and p.x<267 and p.y> -66 and p.y<76:
					if p.y< -55 or p.x<110:continue
					r=minf(r,1.1)
					height=minf(height,1.)
				rock(Vector3(p.x,y,p.y),r,height)

func _initialize()->void:
	var survey:=Survey.new()
	var water:=Water.new()
	var region:=Town.new()
	water.town=region
	water.plan=Town.layout
	survey.land=region
	survey.rng.seed=112019
	survey.st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for style in [Water.LAND_N,Water.LAND_S]:
		survey.bank(water,style,Vector2.DOWN,Vector2.RIGHT,254,style==Water.LAND_N)
		survey.bank(water,style,Vector2.ZERO,Vector2.DOWN,164 if style==Water.LAND_N else 35,false)
		if style==Water.LAND_S:survey.bank(water,style,Vector2.ZERO,Vector2.RIGHT,254,false)
	for i in 285:survey.rng.randf()
	survey.stairs_survey(Vector2(186.8,-26.6),Vector2(183.5,-34.2),3.73)
	survey.stairs_survey(Vector2(182.4,-35.2),Vector2(177.95,-43.2),3.72)
	survey.outer=true
	survey.outer_rocks()
	for key in survey.data:print(key," ",survey.data[key].size())
	print("contacts ",survey.contact.size())
	var file:=FileAccess.open("res://blender/yunxiu/town/waterfront.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(survey.data))
	file.close()
	file=FileAccess.open("res://yunxiu/bank_contacts.json",FileAccess.WRITE)
	file.store_string(JSON.stringify(survey.contact))
	file.close()
	region.free()
	quit()
