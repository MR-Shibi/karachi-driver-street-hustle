extends SceneTree
## Integration checks drive the same actions as the HUD. Endpoints are injected.
const Game=preload("res://scripts/main.gd")
const Career=preload("res://scripts/career.gd")
var failures=0
var count=0

func check(condition,task):
	count+=1
	if not condition:
		failures+=1
		printerr(task)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	var first=Career.new()
	var prefix="user://test-ownership-"+str(Time.get_ticks_usec())
	first.file=prefix
	g.home=first
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.action("career")
	check(not g.c.online and g.c.credits==0 and g.m.model==0,"new career")
	check(preload("res://tests/visit.gd").inspect_car(g),"on-site inspection")
	check(g.page=="garage","starter garage")
	g.action("shop_nav")
	check(g.goal==2,"dealership directions")
	check(preload("res://tests/visit.gd").showroom(g),"walk to sales")
	g.action("buy")
	check(not first.owns_sedan and first.credits==0,"insufficient funds")
	g.action("close")
	g.chapter.hide(g)
	g.spawn(0,Vector2(36,66),PI*.5)
	g.action("phone")
	g.action("online")
	check(first.offers().size()==3,"available")
	g.action("online")
	check(first.offers().is_empty(),"offline")
	g.action("online")
	g.action("select0")
	g.action("decline")
	check(g.page=="phone" and first.credits==0,"reject")
	for n in range(3):
		g.action("select0")
		g.action("accept")
		var id=g.c.ride.id
		var fare=g.c.ride.price
		var balance=g.c.credits
		check(g.c.stage=="pickup" and g.goal==g.c.ride.from,"offer to gps")
		var aligned=g.map.parking_pose(g.c.STOPS[g.goal])
		g.m.pos=aligned[0]
		g.m.yaw=aligned[1]
		g.action("use")
		check(g.c.stage=="drive" and g.goal==g.c.ride.to,"boarding")
		g.walk_guest(g.walk_duration+.05)
		g.c.bumps=4
		aligned= g.map.parking_pose(g.c.STOPS[g.goal])
		g.m.pos=aligned[0]
		g.m.yaw=aligned[1]
		g.action("use")
		check(g.page=="result" and g.c.credits==balance+fare,"payment")
		check(not g.c.settle(id),"duplicate blocked")
		g.walk_guest(g.walk_duration+.05)
		g.action("finish")
		check(g.can_phone(),"phone after drop-off")
		g.action("phone")
	g.action("wallet")
	g.action("shop_nav")
	check(g.goal==2 and first.credits>=1050,"three rides")
	check(preload("res://tests/visit.gd").showroom(g),"walk to sales")
	check(g.page=="shop","shop")
	var old=first.credits
	g.action("buy")
	g.action("buy")
	check(first.credits==old-1050 and first.owns_sedan,"one purchase")
	check(preload("res://tests/visit.gd").at_home(g,1),"delivery")
	check(g.m.model==1 and first.active==1 and first.offers()[2].kind=="Comfort","upgrade")
	g.action("menu")
	var reload=Career.new()
	check(reload.load_slots(prefix) and reload.owns_sedan and reload.active==1 and reload.credits==old-1050,"load disk")
	g.home=reload
	g.action("career")
	check(g.c.owns_sedan and g.m.model==1,"reload and drive")
	check(preload("res://tests/visit.gd").at_home(g,0),"switch in parking room")
	check(g.m.model==0 and g.c.active==0,"switch")
	check(preload("res://tests/visit.gd").at_home(g,1),"switch in parking room")
	g.action("phone")
	g.action("online")
	check(g.c.offers()[2].price>g.c.offers()[0].price,"premium")
	g.action("select3")
	g.action("accept")
	g.m.pos=g.c.STOPS[1]
	g.action("use")
	g.walk_guest(g.walk_duration+.01)
	g.m.pos=g.c.STOPS[4]
	g.action("use")
	g.walk_guest(g.walk_duration+.01)
	check(g.page=="result" and g.m.model==1,"direct family payment")
	g.action("finish")
	check(g.m.model==1 and g.m.pos==g.c.STOPS[4] and g.c.stage=="idle","sedan kept at destination")
	for i in range(60):
		g.action("camera")
		g.action("gear")
		g.action("pause")
		g.action("close")
	check(g.page=="" and g.camera_mode==0 and g.m.gear==1,"rapid input")
	for i in range(2):
		DirAccess.remove_absolute(prefix+str(i))
	print("Career integration ",count," checks, ",failures," failures")
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(0.3).timeout
	quit(1 if failures else 0)
