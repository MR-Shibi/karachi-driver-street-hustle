extends SceneTree
const Game=preload("res://scripts/main.gd")
const DT=1./60
var g
var count=0
var faults={}
var seen=0
var evasions=0

func _initialize():
	call_deferred("run")

func check(ok,label):
	count+=1
	if not ok:
		faults[label]=faults.get(label,0)+1
		if faults[label]==1:
			printerr(label," ",g.m.pos," ",g.impact_text," ",g.reactions.phrase)

func drive(model,reverse,from,speed):
	g.spawn(model,from,PI*.5 if reverse else -PI*.5)
	g.m.gear=-1 if reverse else 1
	g.m.speed=-speed if reverse else speed

func test_fall(model,reverse,speed):
	var walker=g.traffic.street.people.filter(func(p):return p.anchor.distance_to(Vector2(-8.03,54))<.01).front()
	var before=g.safety.strikes
	var origin=walker.p
	drive(model,reverse,origin+Vector2(1.95+g.m.SIZE[model].y*.5,0),speed)
	var warning=-1
	var hit=-1
	var max_angle=0.
	var previous=0.
	var bumps=g.c.bumps
	for i in range(310):
		g._physics_process(DT)
		if warning==-1 and g.reactions.phrase in g.safety.PANIC:
			warning=i
		if g.m.impact and hit==-1:
			hit=i
			check(g.impact_text=="Pedestrian" and g.reactions.phrase in g.safety.HURT,"direct hit and spoken pain")
			check(g.reactions.speaker==walker.node and g.safety.down(g,walker.node),"right person")
			check(g.m.speed==0,"stop at pedestrian")
		if g.safety.down(g,walker.node):
			var f=g.map.fallen[0]
			check(f.room,"sideways space along kerb")
			check(not g.map.overlap(g.m.footprint(),f.area),"fallen clear of player")
			check(g.map.blocked(f.area,f.at),"reserved ground")
			for vehicle in g.traffic.agents:
				check(not g.map.overlap(f.area,vehicle.box),"no car through fallen person")
			check(absf(walker.node.rotation.x-previous)<.24,"continuous roll")
			previous=walker.node.rotation.x
			max_angle=maxf(max_angle,absf(previous))
			if i==60:
				g.page="pause"
				var saved=walker.node.transform
				g._physics_process(.4)
				check(walker.node.transform==saved,"freeze on pause")
				g.page=""
		check(not g.map.blocked(g.m.footprint(),g.m.pos,g.traffic.physical_boxes(g.m.pos)),"player separation")
	check(max_angle>1.53 and hit>=0,"person reaches ground")
	if speed>=4.5:
		check(warning>=0 and warning<hit,"advance warning before contact")
	check(g.safety.strikes==before+1 and g.c.bumps==bumps+1,"one fall, one penalty")
	check(g.map.fallen.is_empty() and absf(walker.node.rotation.x)<.01 and walker.node.position.y<.05,"upright again")
	seen+=1

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	for model in range(3):
		for speed in [5.,9.,12.]:
			test_fall(model,false,speed)
		test_fall(model,true,3.6)
	for model in range(3):
		g.start()
		drive(model,false,Vector2(.8,54),6.85)
		var before=g.safety.misses
		var reacted=false
		var dodge=0.
		var angry=false
		var bumps=g.c.bumps
		for i in range(115):
			g._physics_process(DT)
			var r=g.safety.risk
			if not r.is_empty() and r.walker!=null:
				reacted=true
				dodge=maxf(dodge,r.walker.p.distance_to(r.home))
			var braking=g.m.speed*g.m.speed/(2.*g.m.BRAKE[model])
			if g.m.pos.x-braking< -6.05:
				g.hud.held[0]="brake"
			if g.reactions.phrase in g.safety.SAVED:
				angry=true
			check(g.map.fallen.is_empty(),"no fall on miss")
			check(g.c.bumps==bumps,"no penalty on miss")
		g.hud.held.clear()
		print("Evasion ",model," at ",g.m.pos," step ",dodge," line ",g.reactions.line)
		check(reacted and dodge>1.35 and angry and g.safety.misses==before+1,"dodge and reply")
		evasions+=1
		g.action("recover")
		check(g.safety.risk.is_empty() and g.map.fallen.is_empty(),"clear forecast on recovery")
	g.start()
	drive(2,false,Vector2(.8,54),6.85)
	var prior=g.c.bumps
	for i in range(110):
		g._physics_process(DT)
		if g.m.pos.x< -3.95:
			g.hud.held[0]="brake"
	g.hud.held.clear()
	check(g.c.bumps==prior+1 and g.impact_text=="Kerb" and g.map.fallen.is_empty(),"late braking still counts kerb after evasion")
	g.start()
	g.c.online=true
	g.action("select0")
	g.action("accept")
	var q=Vector2(g.guest.position.x,g.guest.position.z)
	drive(0,false,q+Vector2(4,0),7.)
	for i in range(44):
		g._physics_process(DT)
	check(g.safety.down(g,g.guest) and g.context()=="","passenger cannot board while down")
	g.action("use")
	check(g.c.stage=="pickup" and g.c.credits==0,"no phantom payment")
	g.action("recover")
	check(g.guest.visible and g.map.fallen.is_empty() and absf(g.guest.rotation.x)<.001,"reset passenger pose")
	g.start(true)
	drive(0,false,Vector2(-6,-157),6.)
	for i in range(50):
		g._physics_process(DT)
	check(g.safety.down(g,g.world.venue_people[0]),"venue guest falls")
	g.start()
	check(g.map.fallen.is_empty() and absf(g.world.venue_people[0].rotation.x)<.001,"restore venue")
	var base=g.safety.warnings
	drive(0,false,Vector2(-3,54),2.)
	for i in range(20):
		g._physics_process(DT)
	check(base==g.safety.warnings,"slow vehicle no panic")
	print("Pedestrian falls ",seen," dodges ",evasions," checks ",count," failures ",faults)
	quit(1 if faults else 0)
