extends SceneTree
const Game=preload("res://scripts/main.gd")
const Career=preload("res://scripts/career.gd")
var errors=0
var count=0
var start_time=0

func check(ok, context):
	count+=1
	if not ok:
		errors+=1
		if errors < 5:
			printerr(context)

func _initialize():
	call_deferred("run")

func run():
	start_time=Time.get_ticks_msec()
	var g=Game.new()
	root.add_child(g)
	g.home=Career.new()
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.start()
	var objects=get_node_count()
	for i in range(100):
		g.action("phone")
		if not g.c.online:
			g.action("online")
		g.action("select"+str(g.c.offers().size()-1))
		g.action("accept")
		check(g.c.stage=="pickup" and g.goal==1,"booking")
		g.m.pos=g.c.STOPS[1]
		g.action("use")
		check(g.c.stage=="drive" and g.goal==4,"board")
		g.walk_guest(g.walk_duration+.01)
		g.m.pos=g.c.STOPS[4]
		g.action("use")
		g.walk_guest(g.walk_duration+.01)
		check(g.page=="result" and g.c.credits==670*(i+1),"reward")
		check(not g.c.settle(i+1),"duplicate")
		g.action("finish")
		check(g.m.model==0 and g.m.pos==g.c.STOPS[4] and g.c.stage=="idle","return")
		g.action("menu")
		g.action("career")
		check(g.c==g.home and get_node_count()==objects,"no node growth")
	print("Family cycles 100 / checks ",count," / failures ",errors," / elapsed ms ",Time.get_ticks_msec()-start_time)
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(0.3).timeout
	quit(1 if errors else 0)
