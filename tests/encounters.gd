extends SceneTree
## Drive towards actual scene actors, including the player-controlled van in free motion.
const Game=preload("res://scripts/main.gd")
var g
var fails={}
var counts={}
var checks=0
const DT=1./60

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		fails[label]=fails.get(label,0)+1
		if fails[label]==1:
			printerr(label," at ",g.m.pos," model ",g.m.model," gear ",g.m.gear," impact ",g.impact_text)

func hit(model,point,heading,reverse,label):
	var yaw=heading+(PI if reverse else 0.)
	g.spawn(model,point,yaw)
	var m=g.m
	var prior=g.c.bumps
	m.gear=-1 if reverse else 1
	m.speed=-3.6 if reverse else m.SPEED[model]
	g.hud.held[0]="gas"
	check(not g.map.blocked(m.footprint(),m.pos,g.traffic.physical_boxes(m.pos)),"initial "+label)
	for tick in range(100):
		g._physics_process(DT)
		check(not g.map.blocked(m.footprint(),m.pos,g.traffic.physical_boxes(m.pos)),"penetration "+label)
		if m.impact:
			break
	var exchange=label in ["Car","Rickshaw"]
	check(m.impact and g.impact_text==label,"impact "+label)
	var stopped=m.pos
	if exchange:
		var other=g.traffic.near_agents[m.struck]
		var start=other.p
		check(g.crashes.player!=null and other.hit,"both bodies engaged")
		# Coasting drag after impact is 4.5 m/s². Give the fastest car its
		# measured post-impact runout plus half a second for angular settling.
		var remaining=maxi(180,ceili(g.crashes.player.v.length()/4.5/DT)+30) if g.crashes.player else 180
		for tick in range(remaining):
			g._physics_process(DT)
			check(not g.map.overlap(m.footprint(),other.box),"post-impact separation")
			if tick>=179 and g.crashes.player==null:
				break
		check(m.pos.distance_to(stopped)>.025 and start.distance_to(other.p)>.025,"both bodies move")
		check(other.damage.max()>0 and m.damage.max()>0,"damage to both")
		check(g.crashes.player==null and m.speed==0,"tyres bring vehicle to rest")
	else:
		check(m.speed==0.,"immediate stop "+label)
		for k in range(16):
			g._physics_process(DT)
		check(m.pos==stopped,"no creep "+label)
	check(g.c.bumps==prior+1,"one penalty "+label)
	g.hud.held.clear()
	counts[label]=counts.get(label,0)+1

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	for model in [0,1,2,3,4]:
		for reverse in [false,true]:
			for i in [0,1,8,11]:
				g.traffic.reset()
				var a=g.traffic.agents[i]
				var gap=(a.size.y+g.m.SIZE[model].y)*.5+1.4
				hit(model,a.p+a.forward*gap,a.forward.angle()-PI/2,reverse,"Motorcycle" if i>=8 else ("Rickshaw" if i==0 else "Car"))
			for waiting in [true,false]:
				var person=g.traffic.street.people.filter(func(p):return p.still==waiting and is_equal_approx(p.anchor.x,-8.03) and p.anchor.y>20).front()
				hit(model,person.p+Vector2(2.+g.m.SIZE[model].y*.5,0),-PI/2,reverse,"Pedestrian")
	g.start()
	g.c.online=true
	g.action("phone")
	g.action("select0")
	g.action("accept")
	var waiting=Vector2(g.guest.position.x,g.guest.position.z)
	hit(0,waiting+Vector2(4,0),-PI/2,false,"Passenger")
	g.safe_pos=waiting
	g.safe_yaw=0.
	g.action("recover")
	var p=Vector2(g.guest.position.x,g.guest.position.z)
	check(g.guest.visible and not g.map.overlap(g.m.footprint(),g.map.box(p,0,Vector2.ONE*.88)),"passenger on recovery")
	# A car facing south has its right side towards the waiting passenger.
	g.spawn(0,g.c.STOPS[1],PI)
	g.action("use")
	check(g.c.stage=="drive","board opposite heading")
	for frame in range(245):
		g._physics_process(DT)
		g._process(DT)
		p=Vector2(g.guest.position.x,g.guest.position.z)
		if g.guest.visible:
			check(not g.map.overlap(g.m.footprint(),g.map.box(p,0,Vector2.ONE*.88)),"walk through car")
	check(not g.guest.visible and g.walking<=0.,"boarding ends")
	# Test both doors at an open intersection, away from the new island at the origin.
	var bay=Vector2(0,72)
	for model in [0,1]:
		for angle in range(0,360,5):
			var yaw=deg_to_rad(angle)
			var car=g.map.box(bay,yaw,g.m.SIZE[model])
			for pickup in [false,true]:
				var route=g.map.doorway(bay,yaw,g.m.SIZE[model],[],bay+Vector2(-4.,.5),pickup)
				check(not route.is_empty(),"reachable door at "+str(angle))
				if not route.is_empty():
					for box in route.reserved:
						check(not g.map.overlap(box,car),"clear boarding sweep")
	var walls=[g.map.box(bay+Vector2(-1.6,0),0,Vector2(1.,3.)),g.map.box(bay+Vector2(1.6,0),0,Vector2(1.,3.))]
	check(g.map.doorway(bay,0,g.m.SIZE[0],walls,bay+Vector2(-4.,0),true).is_empty(),"blocked doors")
	print("Real actors ",counts," checks ",checks," failures ",fails)
	quit(1 if fails else 0)
