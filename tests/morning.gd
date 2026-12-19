extends SceneTree
const Game=preload("res://scripts/main.gd")
var checks=0
var failed=0
func check(ok,what):
	checks+=1
	if not ok:
		printerr(what)
		failed+=1

func _initialize():
	call_deferred("run")
func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.home.options.sound=false
	g.action("chapter")
	var ch=g.chapter
	check(ch.step=="room" and ch.actor.body.rotation.x< -1.,"asleep")
	g.action("use")
	g.action("use")
	for i in ceili((g.sound.line("wake").get_length()+.3)*10.):
		ch.tick(g,.1)
	check(ch.step=="reply" and "Dekhte" in ch.line,"reply heard")
	g.action("skip")
	var fc=g.family_call
	fc.tick(g,7.)
	check(fc.ring>0 and g.c.errand==0,"incoming")
	g.m.speed=5.
	g.action("answer")
	check(g.page=="","park first")
	g.m.speed=0.
	g.action("later")
	check(fc.ring==0,"defer")
	fc.tick(g,31.)
	g.action("answer")
	check(g.page=="call" and fc.idx==0,"salaam")
	g.action("close")
	check(g.page=="" and g.c.errand==0,"cancel without errand")
	fc.tick(g,26.)
	g.action("answer")
	for step in 5:
		check(g.page=="call" and fc.idx==step,"exchange")
		fc.tick(g,fc.remaining+.01)
	check(g.c.errand==1,"order")
	g.action("use")
	check(g.goal==7 and g.context()!="Exit for bakery","gps")
	g.spawn(0,g.c.STOPS[7])
	g.action("use")
	check(g.c.errand==1 and ch.door.active,"leave car before purchase")
	preload("res://tests/visit.gd").finish_door(g)
	ch.walk.p=g.world.market.milk_counter
	check(ch.walk.verb(g)=="Ask for milk","bakery counter")
	g.action("use")
	ch.tick(g,3.1)
	g.action("use")
	check(ch.retail.phase=="short" and g.c.errand==1 and g.c.credits==0,"no free milk")
	g.action("use")
	g.action("menu")
	g.start()
	g.c.ride=g.c.request("Ali",1,7,500,"Solo")
	g.c.stage="drive"
	check(g.c.settle(1),"earn a fare")
	var before=g.c.credits
	g.start()
	g.action("exit_car")
	preload("res://tests/visit.gd").finish_door(g)
	ch.walk.p=g.world.market.milk_counter
	g.action("use")
	ch.tick(g,3.1)
	g.action("use")
	g.action("use")
	g.action("use")
	check(g.c.credits==before-30 and g.c.errand==2 and g.goal==10 and ch.retail.stand.visible,"one payment, bag and route")
	g.action("menu")
	var reloaded=Game.Career.new()
	check(reloaded.restore(JSON.parse_string(JSON.stringify(g.c.snapshot()))) and reloaded.errand==2,"pending delivery survives")
	g.home=reloaded
	g.start()
	g.spawn(0,g.map.CHOWK)
	g.action("exit_car")
	check(ch.door.active,"animated exit")
	ch.tick(g,.86)
	var pos=ch.actor.body.position
	g.action("pause")
	ch.tick(g,2.)
	check(pos==ch.actor.body.position,"freeze pose")
	g.action("pause")
	preload("res://tests/visit.gd").finish_door(g)
	check(ch.step=="street" and is_zero_approx(g.cars[0].hinges[1].rotation.y),"door closed")
	ch.walk.p=g.map.LANDING
	g.action("use")
	check(g.c.errand==3 and "Chai" in ch.line and g.c.credits==before-30 and not ch.retail.stand.visible,"home")
	var legacy=g.c.snapshot()
	legacy.erase("errand")
	check(reloaded.restore(legacy) and reloaded.errand==0,"old save")
	# Sample both front hinges, not just the end states. Park a second
	# vehicle alongside to make the driver choose the unobstructed door.
	g.action("menu")
	g.start()
	for side in [1.,-1.]:
		g.spawn(0,g.map.CHOWK)
		var car=g.cars[0]
		var blocker=g.traffic.agents[0]
		blocker.p=g.m.pos-Vector2(side*1.67,0.)
		blocker.box=g.map.box(blocker.p,0,blocker.size)
		check(ch.door.clear_angle(g,-side)<.54 and ch.door.clear_angle(g,side)>=.54,"door clearance")
		g.action("exit_car")
		check(ch.door.active and ch.door.side==side and not ch.door.entering,"clear side selected")
		var index=1 if side>0 else 0
		ch.tick(g,1.27)
		check(absf(car.hinges[index].rotation.y)>.52 and is_zero_approx(car.hinges[1-index].rotation.y),"single open hinge on exit")
		preload("res://tests/visit.gd").finish_door(g)
		var original=blocker.p
		blocker.p=g.m.pos+Vector2(side*1.66,-.58)
		blocker.box=g.map.box(blocker.p,0,blocker.size)
		g.action("use")
		check(not ch.door.active and ch.step=="street","no entry through blocked door")
		blocker.p=original
		blocker.box=g.map.box(blocker.p,0,blocker.size)
		g.action("use")
		ch.tick(g,1.22)
		check(ch.door.entering and absf(car.hinges[index].rotation.y)>.52,"opening before sitting down")
		ch.tick(g,1.05)
		var seated=car.shell.to_local(ch.actor.body.global_position)
		check(seated.distance_to(Vector3(.36,-.255,.21))<.012,"settles at driving position")
		preload("res://tests/visit.gd").finish_door(g)
		check(g.page=="" and is_zero_approx(car.hinges[index].rotation.y),"latch before driving")
	g.start()
	g.c.ride=g.c.request("Ali",1,4,600,"Family")
	g.c.stage="pickup"
	fc.tick(g,50.)
	check(fc.ring==0,"no calls during pickup")
	g.queue_free()
	await process_frame
	print("Morning ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
