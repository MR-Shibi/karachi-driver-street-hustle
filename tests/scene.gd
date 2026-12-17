extends SceneTree
const Art = preload("res://scripts/art.gd")
const District = preload("res://scripts/district.gd")
const Motor = preload("res://scripts/motor.gd")

func _initialize():
	var world = Art.new()
	root.add_child(world)
	world.district(District.new())
	var m = Motor.new()
	for i in range(3):
		m.set_pose(i,Vector2.ZERO)
		m.steer=0.35
		var vehicle=world.car(i)
		world.pose(vehicle,m,true)
		if vehicle.wheels.size()!=4:
			quit(1)
			return
		for n in range(4):
			var pivot=vehicle.wheels[n].get_parent()
			var expected=m.BASE[i]*(-0.5 if n<2 else 0.5)
			var angle=-m.steer if n<2 else 0.0
			if not is_equal_approx(pivot.position.z,expected) or not is_equal_approx(pivot.rotation.y,angle):
				printerr("Wheel alignment ",i," / ",n)
				quit(1)
				return
	print("Instanced district, verified four wheels and steer pivots on each of three vehicles")
	quit()
