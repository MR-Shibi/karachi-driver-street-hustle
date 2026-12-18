extends SceneTree
## Test the full controller, world colliders, skin and career together.
const Game=preload("res://scripts/main.gd")
var g
var checks=0
var fails={}

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		fails[label]=fails.get(label,0)+1
		if fails[label]==1:
			printerr(label," ",g.m.pos," ",g.impact_text)

func waiting(a,p,yaw=0.):
	a.p=p
	a.forward=Vector2.UP.rotated(yaw)
	a.node.rotation.y=-yaw
	a.node.position=Vector3(p.x,0,p.y)
	a.box=g.map.box(p,yaw,a.size)
	a.rest=12.

func launch(speed,targets):
	var m=g.m
	m.speed=speed
	g.hud.held[0]="gas"
	var bumps=g.c.bumps
	var min_spin=0.
	var max_spin=0.
	var speed_after=0.
	for i in range(180):
		g._physics_process(1./60)
		check(not g.map.blocked(m.footprint(),m.pos,g.traffic.physical_boxes(m.pos)),"free player")
		for a in targets:
			check(not g.map.hard_edge(a.box,a.p),"target inside city")
			check(not g.map.overlap(m.footprint(),a.box),"player separation")
			for b in targets:
				if a.node!=b.node:
					check(not g.map.overlap(a.box,b.box),"pair separation")
		if targets[0].hit:
			var state=g.crashes.active[g.crashes.key(targets[0])]
			min_spin=minf(state.w,min_spin)
			max_spin=maxf(state.w,max_spin)
			speed_after=maxf(speed_after,state.v.length())
	check(m.damage.max()>0 and m.speed==0 and g.crashes.active.is_empty(),"driver dent and settle")
	check(g.c.bumps==bumps+1,"one driving penalty")
	g.hud.held.clear()
	for a in targets:
		check(a.damage.max()>0 and a.finish.levels==a.damage and a.finish.skin.mesh!=a.finish.original,"visible target damage")
	return [speed_after,min_spin,max_spin]

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	var a=g.traffic.agents[1]
	var b=g.traffic.agents[3]
	for angle in [0.,.35,-.35,PI*.5]:
		var speed=0.
		var damage=0
		for v in [6.,13.9]:
			g.start()
			g.spawn(0,Vector2(-3,42))
			waiting(a,Vector2(-3,35),angle)
			var result=launch(v,[a])
			print("angle ",angle," speed ",v," outgoing ",result," target ",a.damage)
			check(result[0]>speed and a.damage.max()>damage,"speed changes impulse and damage")
			check(a.p.distance_to(Vector2(-3,35))>.1 and g.m.pos.y<39.,"displacement")
			if angle==.35 or angle==-.35:
				check((result[1]+result[2])*angle<0.,"mirror spin")
			speed=result[0]
			damage=a.damage.max()
	g.start()
	g.spawn(0,Vector2(-3,42))
	waiting(a,Vector2(-3,35))
	waiting(b,Vector2(-3,30))
	var prior=g.crashes.impacts
	launch(13.9,[a,b])
	print("Chain ",a.p," ",b.p," panels ",a.damage," ",b.damage)
	check(g.crashes.impacts-prior>=2 and b.p.y<29.8 and a.damage[0]>0 and a.damage[2]>0,"chain transfer")
	var stopped=a.p
	for k in range(315):
		g._physics_process(1./60)
		check(stopped==a.p,"avoid sliding into a stopped driver during argument")
	# A real circuit car starts offset from its lane. Verify the forward merge.
	g.start()
	g.spawn(0,Vector2(-3,126))
	a.s=a.curve.get_closest_offset(Vector2(-75,38))
	g.traffic.place(a)
	waiting(a,a.p+Vector2(1.3,0),.24)
	a.rest=0.
	a.joining=true
	for k in range(380):
		var origin=a.p
		var heading=a.forward
		g._physics_process(1./60)
		var delta=a.p-origin
		check(delta.length()<.15 and delta.dot(heading)>=-.001,"forward merge")
		check(absf(delta.cross(heading))<.004,"no lateral slide")
		check(not g.map.blocked(a.box,a.p),"merge stays on road")
	check(not a.joining and a.v>0 and a.p.y<31,"lane recovered")
	g.start()
	g.spawn(0,Vector2(3,-167),PI*.5)
	var parked=g.map.lot.filter(func(x):return x.p==Vector2(13,-167)).front()
	launch(12.,[parked])
	check(parked.p.x>13.4 and g.map.parked_at(parked.box,parked.p)==parked,"lot car moved with collider")
	g.safe_pos=parked.p
	g.action("recover")
	check(not g.map.blocked(g.m.footprint(),g.m.pos),"recover clear of displaced car")
	g.start(true)
	g.m.pos=g.c.STOPS[4]
	g.action("use")
	g.m.pos=Vector2(-3,-167)
	g.action("use")
	g.action("retry")
	g.spawn(2,Vector2(3,-167),-PI*.5)
	var family=g.crashes.family
	check(family!=null and g.c.stage=="van","shared car enabled")
	if family!=null:
		launch(10.,[family])
		check(g.first_pos.x< -3.4 and g.first_pos==family.p and g.parked==family.box,"shared car pushed")
		check(g.c.panels[0][1]>0 and g.c.panels[2][0]>0,"side and front dents")
		var moved=g.first_pos
		g.action("retry")
		check(g.crashes.family.p==moved and g.c.panels[0][1]>0,"handoff keeps car state")
		g.action("repark")
		check(g.m.pos==moved and g.m.damage[1]>0,"repark after push")
	# The traffic controller reaches the player before the player's own tick.
	# Compare a stationary rear-end strike with an oncoming player.
	var rear_damage=0
	for incoming in [false,true]:
		g.start()
		var axis=a.forward
		var gap=(g.m.SIZE[0].y+a.size.y)*.5+.065
		var pos=a.p+axis*gap
		g.spawn(0,pos,axis.angle()+PI*.5+(PI if incoming else 0.))
		g.m.damage.fill(0)
		g.m.speed=6. if incoming else 0.
		a.v=7.5
		var bumps=g.c.bumps
		g._physics_process(1./60)
		check(a.hit and g.crashes.player!=null and g.traffic.car_contacts.size()==1,"traffic initiated")
		check(g.m.damage[0 if incoming else 2]>0 and a.damage[0]>0,"opposing impact panels")
		check(g.c.bumps==bumps,"no duplicate penalty on arrival")
		if incoming:
			check(g.m.damage[0]>rear_damage,"closing speed raises damage")
		else:
			rear_damage=g.m.damage[2]
		for tick in range(180):
			g._physics_process(1./60)
			check(not g.map.overlap(g.m.footprint(),a.box),"incoming separation")
		check((g.m.pos-pos).dot(axis)>.2 and not a.hit and g.crashes.player==null,"incoming deflection and rest")
	print("Traffic, courtyard and handoff checks ",checks," failures ",fails)
	quit(0 if fails.is_empty() else 1)
