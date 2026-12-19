extends SceneTree
const Game=preload("res://scripts/main.gd")
const DT=1./60
var g
var errors={}
var checks=0
var longest=0.
var cases=0

func check(ok,label):
	checks+=1
	if not ok:
		errors[label]=errors.get(label,0)+1
		if errors[label]<=1:
			printerr(label," ",g.m.pos," ",g.impact_text)

func _initialize():
	call_deferred("run")

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	var t=g.traffic
	var m=g.m
	var a=t.agents[8]
	check(not t.topple(a,Vector2.UP,Vector2.UP*.5,975.),"gentle bump")
	for model in range(3):
		for id in [8,11]:
			for reverse in [false,true]:
				a=t.agents[id]
				t.reset()
				var yaw=a.forward.angle()-PI/2
				var gap=(a.size.y+m.SIZE[model].y)*.5+1.4
				g.spawn(model,a.p+a.forward*gap,yaw+(PI if reverse else 0))
				m.gear=-1 if reverse else 1
				m.speed=-3.6 if reverse else m.SPEED[model]
				g.hud.held[0]="gas"
				for tick in range(60):
					g._physics_process(DT)
					if a.fall!=null:
						break
				check(a.fall!=null and g.impact_text=="Motorcycle","bike struck")
				check(g.reactions.speaker==a.node and g.reactions.phrase.begins_with("rider"),"struck rider speaks without a witness")
				g.hud.held.clear()
				if a.fall==null:
					continue
				cases+=1
				var f=a.fall
				check(not t.topple(a,Vector2.UP,Vector2.UP*15.,975.),"single fall")
				var peak=f.velocity.length()
				var location=a.p
				var ground=false
				var slid=false
				var stayed=false
				var frames=0
				for k in range(720):
					var before=a.p
					g._physics_process(DT)
					check(before.distance_to(a.p)<.28,"teleport")
					check(not g.map.blocked(a.box,a.p,[m.footprint()]),"fallen bike clearance")
					for b in t.agents:
						if a.node!=b.node and a.p.distance_squared_to(b.p)<42:
							check(not g.map.overlap(a.box,b.box),"other traffic overlap")
					check(f.velocity.length()<=peak+.001,"drag")
					peak=f.velocity.length()
					if k==22:
						check(f.roll>0. and f.rider_roll>0.,"fall responds to gravity")
					if f.rest>0 and not f.lifting:
						frames+=1
						ground=absf(f.bike.rotation.z)>1.42 and absf(f.rider.rotation.z)>1.42
						slid=f.distance>.1 and a.p.distance_to(location)>.1
						stayed=f.velocity.is_zero_approx() and f.span>1.9
						check(t.physical_boxes(a.p).has(a.box),"solid on ground")
					if a.fall==null and not a.joining:
						break
				longest=maxf(longest,f.distance)
				check(ground and frames>=235,"lies on ground")
				check(stayed and slid,"slide then stop")
				check(a.fall==null and not a.joining and f.bike.transform==Transform3D.IDENTITY and f.rider.transform==Transform3D.IDENTITY,"safe return")
	# Force a side strike at street speed with a stationary player.
	g.start()
	a=t.agents[8]
	g.spawn(0,a.p+a.forward*1.95,a.forward.angle())
	a.v=13.
	var before=g.c.bumps
	for i in range(8):
		g._physics_process(DT)
	check(a.fall!=null and g.c.bumps==before,"bike initiated side strike")
	t.reset(m)
	check(a.fall==null and not a.joining and a.node.get_node("Rider").transform==Transform3D.IDENTITY,"reset")
	print("Bike impacts ",cases," / longest slide ",longest," m / ",checks," checks / failures ",errors)
	quit(1 if errors else 0)
