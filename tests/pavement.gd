extends SceneTree
const District=preload("res://scripts/district.gd")
const Motor=preload("res://scripts/motor.gd")
func _init():
	var road=District.new().pavement
	var m=Motor.new()
	var faults=0
	var impacts=0
	var copy=District.new().pavement
	if road.holes!=copy.holes or road.holes.size()<30 or road.dip(Vector2(0,0))!=0:
		faults+=1
	for h in road.holes.values():
		if not is_equal_approx(road.dip(h.point),h.depth) or road.dip(h.point+Vector2(2,0))>0:
			faults+=1
		for id in range(3):
			for v in [2.,11.]:
				m.set_pose(id,h.point+Vector2(m.SIZE[id].x*.5-.055,m.BASE[id]*.5))
				m.speed=v
				m.follow_road(road,1./60)
				if m.dips[0]<.06 or m.drop<=0 or not is_finite(m.pitch):
					faults+=1
				if v>5:
					if m.rough_hit and m.speed<v:
						impacts+=1
					else:
						faults+=1
				elif m.rough_hit or m.speed!=v:
					faults+=1
				var after=m.speed
				m.follow_road(road,1./60)
				if m.rough_hit or m.speed!=after:
					faults+=1
	if road.mesh().get_surface_count()!=1:
		faults+=1
	print("Pavement ",road.holes.size()," hollows / ",road.cracks," crack traces / ",impacts," fast tyre contacts / failures ",faults)
	quit(1 if faults else 0)
