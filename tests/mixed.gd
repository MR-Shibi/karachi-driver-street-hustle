extends SceneTree
const Art=preload("res://scripts/art.gd")
const District=preload("res://scripts/district.gd")
const Motor=preload("res://scripts/motor.gd")
const Traffic=preload("res://scripts/traffic.gd")
const Career=preload("res://scripts/career.gd")
var failures={}
var checks=0
var fastest=0.
var max_wait=0.
func check(ok,desc):
	checks+=1
	if not ok:
		failures[desc]=failures.get(desc,0)+1
		if failures[desc]<=2:
			printerr(desc)
func _initialize():
	var d=District.new()
	var world=Art.new()
	root.add_child(world)
	var t=Traffic.new(world)
	var m=Motor.new()
	var bikes=t.agents.filter(func(a):return a.bike)
	check(bikes.size()==6,"bike population")
	var waited=[]
	var travel=[]
	for actor in t.agents:
		waited.append(0.)
		travel.append(0.)
	for model in range(3):
		for stop in Career.STOPS:
			m.set_pose(model,stop)
			t.reset(m)
			for other in t.physical_boxes(m.pos):
				check(not d.overlap(m.footprint(),other),"unsafe initial state")
	# Validate every vehicle type along its full baked route, including the
	# longest trucks as the rear axle swings past a chowrangi.
	var sampled={}
	for actor in t.agents:
		var circuit=actor.curve
		var key=[circuit,actor.size]
		if sampled.has(key):
			continue
		sampled[key]=true
		for i in range(ceili(circuit.get_baked_length()*5.)):
			var p=circuit.sample_baked(i*.2)
			var heading=circuit.sample_baked(fposmod(i*.2+.33,circuit.get_baked_length()))-p
			check(not d.blocked(d.box(p,heading.angle()+PI/2,actor.size),p),"vehicle intersects static geometry "+str(actor.size)+" at "+str(p.round()))
	m.set_pose(0,Vector2(-3,75))
	t.reset(m)
	var person_0=t.street.people[0].p
	var moved=false
	for tick in range(10800):
		t.advance(1./60,m)
		for i in range(t.agents.size()):
			var a=t.agents[i]
			travel[i]+=a.v/60.
			waited[i]=waited[i]+1./60 if a.v<.02 else 0.
			max_wait=maxf(max_wait,waited[i])
			if a.bike:
				fastest=maxf(fastest,a.v)
			if a.p.distance_squared_to(m.pos)<36:
				check(not d.overlap(a.box,m.footprint()),"vehicle and player")
			for j in range(i):
				var b=t.agents[j]
				if b.p.distance_squared_to(a.p)<36:
					check(not d.overlap(a.box,b.box),"vehicle and vehicle")
		if tick%30==0:
			for person in t.street.people:
				check(not d.blocked(person.box,person.p),"pedestrian and street")
				check(not d.overlap(person.box,m.footprint()),"pedestrian and player")
				for a in t.agents:
					if a.p.distance_squared_to(person.p)<20:
						check(not d.overlap(person.box,a.box),"pedestrian and traffic")
			moved=moved or t.street.people[0].p.distance_to(person_0)>3
	for i in range(travel.size()):
		check(travel[i]>350,"agent stalled "+str(i))
	check(max_wait<20,"unresolved queue")
	check(moved and fastest>12.,"pedestrians walk and bikes pass")
	print("Mixed 180 s simulated, ",t.agents.size()," vehicles, ",t.street.people.size()," pedestrians, fastest ",fastest*3.6," km/h, max wait ",max_wait," s")
	print("Travel ",travel)
	print("Checks ",checks," failures ",failures)
	quit(1 if failures else 0)
