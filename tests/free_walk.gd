extends SceneTree
const Game=preload("res://scripts/main.gd")
var count=0
var faults=0
func check(ok,label):
	count+=1
	if not ok:
		faults+=1
		if faults<14:
			printerr(label)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.home.options.sound=false
	g.start()
	var ch=g.chapter
	var w=ch.walk
	var work=g.services.work
	var car=g.m.pos
	g.m.speed=4.
	g.action("exit_car")
	preload("res://tests/visit.gd").finish_door(g)
	check(g.page=="","no jump from a moving car")
	g.m.speed=0.
	g.action("garage_nav")
	g.m.damage[0]=32
	g.action("repair")
	check(g.page=="" and g.m.damage[0]==32,"GPS never opens garage")
	g.action("exit_car")
	preload("res://tests/visit.gd").finish_door(g)
	check(g.page=="chapter" and ch.step=="street" and w.by_door(g),"exit on foot")
	g.action("skip")
	check(g.page=="chapter","no teleport to vehicle")
	var start=w.p
	g.hud.held[1]="gas"
	for i in 38:
		ch.tick(g,.1)
		check(g.m.pos==car and not g.map.overlap(g.map.box(w.p,0,w.FEET),g.m.footprint()),"parked car stays solid")
	g.hud.held.clear()
	check(w.p.x< -10.8 and work.in_bay(w.p) and start.distance_to(w.p)>3.5,"walk into the workshop")
	check(work.duty=="busy" and work.nearby(g,w.p),"found busy mechanic")
	g.action("use")
	check(not work.holds_keys() and "ruk" in ch.line,"busy response")
	g.action("pause")
	var t=work.clock
	ch.tick(g,4.)
	check(work.clock==t,"inspection pauses")
	g.action("pause")
	for i in 125:
		ch.tick(g,.1)
	check(work.duty=="free","finite wait")
	g.action("use")
	check(work.holds_keys() and work.duty=="going","give keys")
	w.p=start
	g.action("use")
	g.action("repair")
	check(g.page=="chapter" and g.m.damage[0]==32,"cannot enter or repair with keys away")
	w.p=Vector2(-11.,92.5)
	for i in 145:
		ch.tick(g,.1)
	check(work.duty=="report" and work.at.distance_to(car)<2.8,"Ustad reached the parked vehicle")
	g.action("use")
	check(g.page=="chapter","cannot receive keys remotely")
	w.p=work.at+Vector2.LEFT*.92
	g.action("use")
	check(g.page=="garage" and "bon" in g.services.line.to_lower(),"receive report")
	g.action("repair")
	g.action("close")
	check(g.m.damage[0]==0 and g.page=="chapter" and not work.holds_keys(),"return to street on foot")
	w.p=start
	g.action("use")
	preload("res://tests/visit.gd").finish_door(g)
	check(g.page=="" and g.m.pos==car and g.m.speed==0,"re-enter the parked car")
	g.action("exit_car")
	preload("res://tests/visit.gd").finish_door(g)
	check(work.duty=="free" and work.at==work.BENCH,"different station on next job")
	g.action("use")
	for model in [0,1]:
		g.c.active=model
		for lane in 4:
			var at=g.map.CHOWK+g.map.LANES[lane]*10.
			for a in 16:
				g.spawn(model,at,a*PI/8)
				g.action("exit_car")
				preload("res://tests/visit.gd").finish_door(g)
				check(g.page=="chapter" and w.by_door(g),"rotated car exit")
				if g.page!="chapter":
					continue
				var door=w.p
				for i in 15:
					w.advance(g,w.p.direction_to(at),.12)
					check(not g.map.overlap(g.map.box(w.p,0,w.FEET),g.m.footprint()),"cannot walk through car")
				w.p=door
				g.action("use")
				preload("res://tests/visit.gd").finish_door(g)
				check(g.page=="" and g.m.pos==at and g.m.yaw==a*PI/8,"pose preserved")
	g.c.active=0
	g.spawn(0,g.map.START,PI*.5)
	g.action("exit_car")
	preload("res://tests/visit.gd").finish_door(g)
	var rng=RandomNumberGenerator.new()
	rng.seed=12379
	for lane in 4:
		w.p=g.map.CHOWK
		for i in 440:
			var heading=g.map.LANES[lane].rotated(rng.randf_range(-.43,.43))
			w.advance(g,heading,.118)
			check(not g.map.blocked(g.map.box(w.p,0,w.FEET),w.p),"free walk avoids all four alley walls")
		check(w.p.distance_to(g.map.CHOWK)>12.,"walked down street "+str(lane))
	g.action("menu")
	g.action("chapter")
	g.action("use")
	g.action("use")
	for j in 80:
		ch.tick(g,.1)
	g.action("use")
	check(w.inside and ch.step=="stairs","walk upstairs after phone")
	for j in 2300:
		w.advance(g,Vector2.RIGHT.rotated(rng.randf_range(0,TAU)),.12)
		check(w.room_clear(w.p,.235),"indoor clearance")
	g.queue_free()
	await process_frame
	print("Free walking and key custody ",count," checks, failures ",faults)
	quit(1 if faults else 0)
