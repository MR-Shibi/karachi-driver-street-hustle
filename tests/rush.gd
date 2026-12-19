extends SceneTree
const Game=preload("res://scripts/main.gd")
var errors=0
var count=0

func check(ok,context):
	count+=1
	if not ok:
		errors+=1
		if errors<7:
			printerr(context)

func _initialize():
	call_deferred("run")

# A fixture moves two actors off their usual paths. Clear any unrelated
# starting positions first so a passing bike cannot inherit an overlap.
func clear_queue(t,m,keep):
	for j in t.agents.size():
		if j in keep:
			continue
		var other=t.agents[j]
		for attempt in 12:
			if other.p.distance_to(m.pos)>16. and not t.occupied(j,t.agents.size()):
				break
			other.s=fposmod(other.s+18.,other.curve.get_baked_length())
			t.place(other)
		if other.p.distance_to(m.pos)<28.:
			other.rest=8.
	for j in t.agents.size():
		check(not t.occupied(j,t.agents.size()),"no overlap in queue fixture")
		check(not t.district.overlap(m.footprint(),t.agents[j].box),"player starts clear")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	var t=g.traffic
	var m=g.m
	var r=g.reactions
	check(t.agents.size()>=20 and t.street.people.size()>=84,"rush population")
	var b=t.agents[8]
	b.s=b.curve.get_closest_offset(Vector2(1,-55))
	t.place(b)
	b.v=8.
	b.cruise=8.
	var start=b.p
	var forward=b.forward
	m.set_pose(0,start-forward*9.,forward.angle()+PI/2)
	m.speed=16.
	var saved=false
	var passed=false
	var max_shift=0.
	for tick in 105:
		t.advance(1./60,m)
		for line in t.remarks:
			if line[0]==b.node:
				saved=saved or line[1] in ["blocked","swerve"]
		max_shift=maxf(max_shift,absf(b.shift))
		m.pos+=forward*16./60.
		check(not g.map.overlap(m.footprint(),b.box),"avoided predicted collision")
		passed=passed or (m.pos-b.p).dot(forward)>2.
	check(not saved and max_shift>1.5 and b.fall==null and passed,"rider takes a clear escape")
	t.reset()
	b.s=b.curve.get_closest_offset(Vector2(1,-55))
	t.place(b)
	b.v=6.
	b.look_gap=6.
	m.set_pose(0,b.p+b.forward*9.,b.forward.angle()+PI*.5)
	clear_queue(t,m,[8])
	var stops=0
	for frame in 225:
		t.advance(1./60,m)
		for event in t.remarks:
			if event[0]==b.node and event[1]=="blocked":
				stops+=1
				check(b.v<=.05 and not g.map.overlap(m.footprint(),b.box),"only at a clean stop")
	check(stops==1,"one shout when blocked by player")
	for index in [1,8]:
		t.reset()
		var a=t.agents[index]
		a.v=6.
		var side=a.forward.orthogonal()
		var yaw=a.forward.angle()+PI*.5
		for sign_ in [1,-1]:
			m.set_pose(0,a.p,yaw+(PI if sign_<0 else 0.))
			m.speed=11.
			t.remarks.clear()
			for d in range(-9,10):
				m.pos=a.p+side*3.+a.forward*d
				t.anticipate(a,m,.1,[],[])
			if sign_>0:
				check(t.remarks.size()==1 and t.remarks[0][1]=="pass","one call per completed overtake")
			else:
				check(t.remarks.is_empty(),"ignore oncoming traffic")
			a.pause_line=0.
	for category in ["pass","crash"]:
		var said=[]
		for i in (3 if category=="crash" else 4):
			r.road_delay=0.
			r.ttl=0.
			r.road(g,b.node,category)
			check(r.speaker==b.node and not r.line.is_empty() and r.phrase not in said,"speech variety")
			said.append(r.phrase)
			r.road(g,b.node,category)
			check(r.phrase==said.back(),"no repeat on contact")
	t.reset()
	b.v=8.
	m.set_pose(0,b.p-b.forward*2.,b.forward.angle()+PI/2)
	m.speed=20.
	t.anticipate(b,m,.016,[],[])
	check(b.evade_time==0 and t.topple(b,b.forward,b.forward*12.,m.mass()),"no impossible escape after a late hit")
	# Construct a two-car queue on the straight. The centreline is obstructed,
	# but 1.5 metres between the doors is enough for a rider.
	for width in [3.35,2.28]:
		t.reset()
		b.s=b.curve.get_closest_offset(Vector2(1,-55))
		t.place(b)
		var anchor=b.p
		var axis=b.forward
		var right=axis.orthogonal()
		var center=anchor+axis*8.
		var other=t.agents[1]
		other.p=center+right*(width-.66)
		other.forward=axis
		other.box=g.map.box(other.p,axis.angle()+PI*.5,other.size)
		other.rest=9.
		m.set_pose(0,center-right*.66,axis.angle()+PI*.5)
		clear_queue(t,m,[1,8])
		var planning=t.filter_gap(b,m,m.footprint(),[],[])
		check(planning==(width>3.),"respect both door clearances")
		if planning:
			check(b.detour>.74 and b.detour<1.22,"choose the gap")
			var through=false
			for frame in 250:
				t.advance(1./60,m)
				check(not g.map.overlap(b.box,other.box) and not g.map.overlap(b.box,m.footprint()),"no contact while filtering")
				if (b.p-center).dot(axis)>3.2:
					through=true
					break
			check(through,"clear the rear of both cars")
	t.reset()
	var driver=t.agents[1]
	driver.s=driver.curve.get_closest_offset(Vector2(18,-75))
	t.place(driver)
	m.set_pose(0,driver.p+driver.forward*7.45,driver.forward.angle()+PI*.5)
	clear_queue(t,m,[1])
	var calls=0
	var pulled=false
	for frame in 225:
		t.advance(1./60,m)
		pulled=pulled or absf(driver.shift)>.3
		for event in t.remarks:
			if event[1]=="hurry":
				calls+=1
				r.ttl=0.
				r.road_delay=0.
				r.road(g,event[0],event[1])
	check(calls==1 and "jaldi niklo" in r.line and not g.sound.horn.playing,"queue caption and cooldown while muted")
	check(pulled,"driver pulls around stationary traffic")
	g.home.options.sound=true
	r.road_delay=0.
	r.ttl=0.
	r.road(g,driver.node,"hurry")
	check(g.sound.voice.playing and g.sound.horn.playing and r.phrase=="hurry2","horn and different voice")
	g.sound.mix(m,false,"idle",false)
	check(not g.sound.horn.playing,"no lingering horn")
	print("Rush hour ",count," checks, ",errors," failures, lateral escape ",max_shift)
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(.3).timeout
	quit(int(errors>0))
