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
				saved=saved or line[1]=="swerve"
		max_shift=maxf(max_shift,absf(b.shift))
		m.pos+=forward*16./60.
		check(not g.map.overlap(m.footprint(),b.box),"avoided predicted collision")
		passed=passed or (m.pos-b.p).dot(forward)>2.
	check(saved and max_shift>1.5 and b.fall==null and passed,"rider takes a clear escape")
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
	print("Rush hour ",count," checks, ",errors," failures, lateral escape ",max_shift)
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(.3).timeout
	quit(int(errors>0))
