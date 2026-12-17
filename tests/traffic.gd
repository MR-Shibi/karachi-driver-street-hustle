extends SceneTree
const Traffic=preload("res://scripts/traffic.gd")
const Art=preload("res://scripts/art.gd")
const Motor=preload("res://scripts/motor.gd")
const District=preload("res://scripts/district.gd")
func _initialize():
	var district=District.new()
	var art=Art.new()
	root.add_child(art)
	var traffic=Traffic.new(art)
	var m=Motor.new()
	m.pos=Vector2(3,-13)
	var errors=0
	var held=0
	for tick in range(5400):
		if tick==2900:
			m.pos=Vector2(-3,35)
		traffic.advance(1./60,m)
		for i in range(8):
			var agent=traffic.agents[i]
			if agent.v<0.5 and tick>500:
				held+=1
			if agent.p.distance_to(m.pos)<5 and district.overlap(m.footprint(),agent.box):
				errors+=1
			if tick%12==0 and district.blocked(agent.box,agent.p):
				errors+=1
			for j in range(i):
				var b=traffic.agents[j]
				if b.p.distance_to(agent.p)<6 and district.overlap(agent.box,b.box):
					errors+=1
	for a in traffic.agents:
		if a.v < 1:
			errors+=1
	if held==0:
		errors+=1
	print("90s traffic test / blocked ticks ",held," / overlaps or recovery faults ",errors)
	quit(1 if errors else 0)
