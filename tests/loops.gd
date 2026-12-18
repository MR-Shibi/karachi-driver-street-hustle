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
		g.m.pos=Vector2(-3,-164)
		g.m.yaw=0.001*i
		g.action("use")
		var old=g.cars[0].node.transform
		var expected=g.m.footprint()
		check(g.page=="handoff" and g.parked==expected,"preserve")
		g.action("retry")
		check(g.cars[0].node.transform==old and g.m.model==2 and g.parked==expected,"handoff")
		g.m.pos=Vector2(-3,-169)
		g.action("use")
		check(g.page=="blocked","door sweep")
		g.action("repark")
		check(g.m.model==0 and g.m.footprint()==expected,"restore")
		g.m.pos.x=-5
		g.action("use")
		g.action("retry")
		g.m.pos=Vector2(3,-165)
		g.action("use")
		check(g.c.stage=="doors","unload")
		g.action("use")
		check(g.c.stage=="trolley" and g.trail.size()>1,"trolley")
		g.hud.held[-2]="gas"
		for frame in range(700):
			g._physics_process(1./60)
		g.hud.held.clear()
		check(g.page=="result" and g.c.credits==670*(i+1),"reward")
		check(not g.c.settle(i+1,true),"duplicate")
		g.action("finish")
		check(g.m.model==0 and g.m.pos.x==-5 and g.c.stage=="idle","return")
		g.action("practice")
		check(g.c!=g.home and g.home.credits==670*(i+1),"practice isolation")
		g.action("menu")
		g.action("career")
		check(g.c==g.home and get_node_count()==objects,"no node growth")
	print("Wedding cycles 100 / checks ",count," / failures ",errors," / elapsed ms ",Time.get_ticks_msec()-start_time)
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(0.3).timeout
	quit(1 if errors else 0)
