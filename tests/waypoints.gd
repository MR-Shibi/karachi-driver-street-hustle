extends SceneTree

const Game=preload("res://scripts/main.gd")
const Visit=preload("res://tests/visit.gd")
var failed=0
var checks=0

func check(ok,label):
	checks+=1
	if not ok:
		if failed<6:
			printerr(label)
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
	g.action("career")
	var n=g.nav
	var c=g.c
	g.action("map")
	n.panel_rect=Rect2(193,106,560,560)
	var centre=n.panel_rect.get_center()
	check(not n.tap(g,Vector2.ZERO) and not n.pin.is_finite(),"outside tap")
	for x in range(-150,151,8):
		for z in range(-177,153,8):
			var point=Vector2(x,z)
			check(n.tap(g,centre+(point-n.FOCUS)*n.SCALE),"map hit")
			check(n.pin.distance_to(point)<.001 and g.path.back()==n.curb,"exact pin and street destination")
			check(not g.map.blocked(g.map.box(n.curb,0.,Vector2(2.2,4.2)),n.curb),"usable road "+str(n.curb))
	n.set_pin(g,Vector2(37,36))
	check(n.curb.distance_to(n.pin)>20. and g.marker.visible,"pin inside building")
	g.action("close")
	g.action("exit_car")
	g.action("map")
	check(not n.open_foot,"do not interrupt door")
	Visit.finish_door(g)
	var p=g.chapter.walk.p
	g.action("map")
	check(n.open_foot and n.on_foot(g),"walking map opens")
	g.hud.held[-1]="gas"
	g.chapter.tick(g,.1)
	g.action("use")
	check(g.chapter.walk.p==p and n.open_foot and not g.chapter.door.active,"frozen car and player")
	n.tap(g,centre)
	check(n.pin==n.FOCUS and n.foot_path(g).back()==n.FOCUS,"replace pin")
	g.action("find_car")
	check(n.foot_target(g)==g.m.pos and n.foot_path(g).back()==g.m.pos and not n.open_foot,"return to car")
	g.action("use")
	Visit.finish_door(g)
	check(g.page=="" and n.pin==n.FOCUS and not n.find_car,"drive to walking pin")
	c.ride=c.request("Ali",1,7,500,"Solo")
	c.stage="pickup"
	g.refresh()
	g.action("map")
	n.tap(g,centre+Vector2(50,80))
	check(g.goal==1 and g.path.back()==c.STOPS[1],"keep booking GPS")
	g.action("clear_pin")
	check(g.goal==1 and not n.pin.is_finite(),"no cancellation")
	g.action("close")
	c.cancel()
	c.errand=1
	g.action("route")
	n.set_pin(g,Vector2(78.,-10.))
	check(g.goal==-1 and c.errand==1 and g.custom==7,"suspend errand GPS")
	g.action("map")
	g.action("clear_pin")
	check(g.goal==7 and g.path.back()==c.STOPS[7],"resume milk route")
	g.action("menu")
	check(not n.open_foot and not n.pin.is_finite(),"session reset")
	g.queue_free()
	await process_frame
	print("Waypoints ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
