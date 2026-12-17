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
		m.model=i
		var vehicle=world.car(i)
		world.pose(vehicle,m,true)
		assert(vehicle.wheels.size()==4)
	print("Instanced district, guests and three working vehicle rigs")
	quit()
