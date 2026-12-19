extends SceneTree
## Exercise the same new-game, walk, GPS and return-home actions as keyboard and touch.
const Game=preload("res://scripts/main.gd")
var checks=0
var failures=0

func verify(ok,why):
	checks+=1
	if not ok:
		printerr(why)
		failures+=1

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.home.options.sound=false
	g.home.options.quality=0
	g.title()
	var alleys=0
	for person in g.traffic.street.people:
		if person.span>=14.5:
			continue
		if person.alley:
			alleys+=1
		for offset in 81:
			var point=person.anchor+person.axis*person.span*(offset/40.-1.)
			var box=g.map.box(point,0,Vector2.ONE*.84)
			verify(not g.map.blocked(box,point) and g.map.parked_at(box,point)==null,"neighbour must clear walls, poles and parked cars")
	verify(alleys==4,"one resident route on each lane")
	g.action("set_night")
	verify(not g.home.options.night and not g.world.night,"brighter light option")
	g.action("set_night")
	verify(g.home.options.night and g.world.night,"night option")
	var ch=g.chapter
	var initial=get_node_count()
	ch.prepare(g)
	var populated=get_node_count()
	ch.prepare(g)
	verify(populated>initial and populated==get_node_count(),"single driver instance")
	var enter=InputEventKey.new()
	enter.pressed=true
	enter.keycode=KEY_ENTER
	g._unhandled_input(enter)
	verify(g.page=="chapter" and ch.step=="room" and ch.flat.room.visible,"start at home")
	verify(ch.actor.body.visible and not ch.actor.pack.visible and ch.flat.keys.visible,"charpai outfit and keys")
	var p=g.m.pos
	g.action("use")
	verify(ch.step=="mobile","check mobile")
	g.action("use")
	verify(ch.step=="note" and "campus" in ch.line,"wake voice note")
	for i in 80:
		ch.tick(g,.1)
	verify(ch.step=="laptop" and g.m.pos==p,"look at game")
	g.action("use")
	verify(ch.step=="stairs" and ch.actor.pack.visible and not ch.flat.keys.visible,"pick up keys")
	g.action("use")
	verify(ch.step=="stairs","gate cannot open early")
	g.hud.held[2]="gas"
	ch.tick(g,.1)
	g._notification(MainLoop.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var previous=ch.progress
	ch.tick(g,.1)
	verify(ch.paused and g.hud.held.is_empty() and previous==ch.progress,"focus pause")
	g.action("pause")
	g.hud.held[0]="brake"
	ch.tick(g,.1)
	verify(ch.progress<previous,"back step")
	for stage in ["stairs","street"]:
		g.hud.held[0]="gas"
		for i in 120:
			if stage=="street":
				if ch.walk.p.y>g.m.pos.y+1.52:
					g.hud.held[0]="gas"
				elif ch.walk.p.x>g.m.pos.x+.22:
					g.hud.held[0]="left"
				else:
					g.hud.held.clear()
			ch.tick(g,.1)
			g._physics_process(.016)
			verify(ch.step==stage and g.m.pos==p and g.c.credits==0 and g.camera.position.is_finite(),"walking freezes the vehicle")
			if stage=="street":
				var pos=Vector2(ch.actor.body.position.x,ch.actor.body.position.z)
				verify(not g.map.overlap(g.map.box(pos,0,Vector2(.42,.42)),g.m.footprint()),"walk clear of car")
		g.hud.held.clear()
		if stage=="street":
			verify(ch.actor.body.position.z>g.m.pos.y+1.,"right hand drive")
		g.action("use")
	preload("res://tests/visit.gd").finish_door(g)
	verify(g.page=="" and g.m.pos.distance_to(g.map.START)<.02 and g.c.intro_seen and not g.c.online,"arrive offline")
	g._process(.01)
	verify(ch.actor.body.visible and not ch.flat.room.visible,"driver moved to hatch")
	g.action("camera")
	g._process(.01)
	verify(not ch.actor.body.visible,"no clipping through cockpit")
	g.action("phone")
	g.action("online")
	g.action("select0")
	g.action("ask50")
	verify(g.c.ride.to==3 and g.goal==1 and g.path.size()>1,"first ride directions")
	g.m.pos=g.c.STOPS[1]
	g.m.yaw=0
	g.action("use")
	verify(g.c.stage=="drive" and "Zara" in g.note,"campus passenger")
	g.m.pos=g.c.STOPS[3]
	g.action("use")
	verify(g.c.rides==1 and not g.c.has_family_fare(),"ordinary trip")
	g.action("finish")
	g.action("home_nav")
	verify(g.goal==10 and g.path.size()>1,"GPS to chowk")
	g.spawn(0,g.map.CHOWK)
	g.action("use")
	preload("res://tests/visit.gd").finish_door(g)
	verify(ch.step=="street","exit at chowk")
	ch.walk.p=g.map.LANDING
	g.action("use")
	verify(ch.step=="home","no early finale")
	g.action("menu")
	g.start()
	g.c.ride=g.c.request("Family",1,4,600,"Family")
	g.c.stage="drive"
	verify(g.c.interact(g.c.STOPS[4],0.),"complete family trip")
	var balance=g.c.credits
	g.page="result"
	g.action("finish")
	verify(g.goal==10 and g.c.has_family_fare(),"new demo route")
	g.spawn(0,g.map.CHOWK)
	g.action("use")
	preload("res://tests/visit.gd").finish_door(g)
	verify(ch.step=="street","exit at chowk")
	ch.walk.p=g.map.LANDING
	g.action("use")
	verify(ch.step=="test","test unlock")
	g.action("use")
	verify(ch.step=="again" and g.c.demo_played and "ek aur" in ch.line,"first player asks again")
	g.action("menu")
	var saved=Game.Career.new()
	var data=g.c.snapshot()
	verify(saved.restore(JSON.parse_string(JSON.stringify(data))) and saved.intro_seen and saved.demo_played and saved.credits==balance,"persist story without rewards")
	data.erase("intro")
	data.erase("demo")
	var legacy=Game.Career.new()
	verify(legacy.restore(data) and legacy.intro_seen and not legacy.demo_played and legacy.credits==balance,"legacy career")
	g.action("menu")
	g.home=saved
	g._unhandled_input(enter)
	verify(g.page=="" and g.m.pos.distance_to(g.map.START)<.02,"continue after intro")
	var stable=get_node_count()
	for cycle in 5:
		g.action("menu")
		g.action("chapter")
		g.action("pause")
		g.action("menu")
		verify(g.page=="menu" and not ch.flat.room.visible and not ch.actor.body.visible,"clean replay")
		verify(get_node_count()==stable,"room and rig reused on replay")
	g.action("practice")
	verify(g.page=="menu" and saved.credits==balance,"retired mode unavailable")
	g.queue_free()
	await process_frame
	print("Pehla Player checks ",checks,", failures ",failures)
	quit(1 if failures else 0)
