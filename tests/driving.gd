extends SceneTree
const Motor = preload("res://scripts/motor.gd")
const District = preload("res://scripts/district.gd")
var errors = 0
func check(b):
	if not b:
		errors += 1
		print_stack()

func _init():
	var d = District.new()
	var m = Motor.new()
	for i in range(3):
		m.set_pose(i,Vector2.ZERO)
		var ticks = 0
		while m.speed < 8.333:
			m.tick(1./60,0,true,false,false)
			ticks+=1
		var start = m.pos
		while m.speed>0:
			m.tick(1./60,0,false,true,false)
		var stop = start.distance_to(m.pos)
		check(stop>4.0 and stop<7.0)
		m.steer=m.LOCK[i]
		m.speed=0.4
		m.tick(1./60,1,false,false,false)
		var radius = m.BASE[i]/tan(m.steer)
		var diameter = 2*Vector2(radius+m.SIZE[i].x*0.5,m.BASE[i]).length()
		print(m.TITLES[i]," 0-30 km/h seconds ",ticks/60.0," stop m ",stop," outside wheel estimate m ",diameter)
		check(diameter > 9.0 and diameter < 14)
		m.set_pose(i,Vector2(-3,75))
		for frame in range(1800):
			m.tick(1./60,0,true,false,false,d)
			if frame==1349:
				print("Before extended approach ",m.pos)
		print("Wall ",m.pos)
		check(m.pos.y > -179 and m.pos.y < -175 and not d.blocked(m.footprint(),m.pos))
		m.gear=-1
		for frame in range(300):
			m.tick(1./60,0,true,false,false,d)
		check(m.pos.y > -170 and absf(m.speed+3.6)<0.01)
	for a in d.points:
		for b in d.points:
			var path = d.route(a,b)
			check(path.front()==a and path.back()==b)
			for i in range(1,path.size()):
				for k in range(20):
					var p = path[i-1].lerp(path[i],float(k)/20)
					check(not d.blocked(d.box(p,0,Vector2.ONE),p))
	var rng = RandomNumberGenerator.new()
	rng.seed = 5127
	for n in range(1000):
		var a = d.box(Vector2.ZERO,rng.randf_range(-PI,PI),Vector2(1.7,3.82))
		var b = d.box(Vector2(rng.randf_range(-4,4),rng.randf_range(-5,5)),rng.randf_range(-PI,PI),Vector2(2.04,5.1))
		if d.overlap(a,b)!=(not Geometry2D.intersect_polygons(a,b).is_empty()):
			print("Seed 5127 sample ",n," ",a," ",b)
			check(false)
	var car = d.box(Vector2(-3,-164),0,Vector2(1.7,3.82))
	for x in [0,3,7]:
		check(d.unloading(Vector2(x,-165),0,car).error=="")
	var bad = d.unloading(Vector2(-3,-169),0,car)
	print("Rear door case ",bad.error)
	check("door" in bad.error)
	print("Driving and geometry failures ",errors)
	quit(1 if errors else 0)
