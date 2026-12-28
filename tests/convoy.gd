extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0
var host
var guest

func _initialize():
	call_deferred("run")

func check(ok,label):
	if not ok:
		printerr(label)
		failures+=1

func player():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.c=g.home
	g.home.lessons=6
	g.home.issue_licence("Zara","01012000")
	g.home.options.sound=false
	g.home.options.touch=true
	g.action("friends")
	return g

func pump():
	for i in 65:
		host._process(.016)
		guest._process(.016)
		OS.delay_msec(2)

func run():
	host=player()
	guest=player()
	var saved=host.home.snapshot()
	var saved_guest=guest.home.snapshot()
	check(host.page=="friends" and guest.page=="friends","open lobby")
	host.action("host")
	check(host.convoy.active and host.c!=host.home and host.c.file=="","unsaved free drive")
	for key in "127.0.0.1":
		guest.action("type_"+key)
	guest.action("pin")
	for key in str(host.convoy.room.pin):
		guest.action("type_"+key)
	guest.action("join")
	pump()
	check(guest.convoy.active and guest.c!=guest.home and guest.c.file=="","join from keypad")
	check(host.convoy.cars.size()==1 and guest.convoy.cars.size()==1,"two friend models created")
	if guest.convoy.cars.has(0):
		host.hud.held[1]="gas"
		for i in 60:
			host._physics_process(1./60.)
		host.action("horn")
		pump()
		check(host.m.pos.distance_to(guest.convoy.cars[0].pos)<.1 and host.m.speed>0,"moving host visible on guest")
	host.c.panels[0][0]=25
	host.c.save()
	for action in ["phone","buy","repair","online","map","exit_car","school","career","menu"]:
		host.action(action)
		check(host.convoy.active and host.c!=host.home and host.page=="","career action blocked")
	guest.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	pump()
	check(guest.c==guest.home and guest.page=="friends" and host.convoy.cars.is_empty(),"disconnection cleanup")
	host.action("room_leave")
	check(host.home.snapshot()==saved and guest.home.snapshot()==saved_guest and host.c==host.home,"offline careers untouched")
	check(not host.convoy.active and host.page=="menu" and host.hud.held.is_empty(),"menu restored")
	print("Two full districts • guest join, motion, separation, focus loss • ",failures," failures")
	quit(1 if failures else 0)
