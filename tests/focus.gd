extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0

func _initialize():
	call_deferred("run")

func validate(ok,label):
	if not ok:
		failures+=1
		printerr(label)

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	for i in range(10):
		g.action("practice")
		g.m.pos=g.c.STOPS[4]
		g.action("use")
		g.m.pos=Vector2(-3,-163)
		g.action("use")
		g.action("retry")
		g.m.pos=Vector2(3,-165)
		g.action("use")
		g.action("use")
		g.hud.held[0]="gas"
		for k in range(100+i*40):
			g._physics_process(1./60)
		var saved=g.progress
		g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		validate(g.page=="pause" and g.hud.held.is_empty(),"focus release")
		for k in range(720):
			g._physics_process(1./60)
		validate(g.c.stage=="trolley" and saved==g.progress,"frozen")
		g.action("close")
		g.hud.held[0]="gas"
		for k in range(720):
			g._physics_process(1./60)
		validate(g.c.stage=="result" and g.c.rides==1 and g.home.credits==0,"resume")
		g.hud.held.clear()
		g.action("menu")
	g.action("career")
	var missing="user://unavailable-"+str(Time.get_ticks_usec())+"/wallet-"
	validate(not g.c.load_slots(missing),"missing profile")
	g.c.save()
	validate(g.c.issue!="" and g.c.credits==0,"unavailable storage")
	g.c.file=""
	for model in range(2):
		for loc in g.c.STOPS:
			g.spawn(model,loc)
			var obstacles=[]
			for a in g.traffic.agents:
				obstacles.append(a.box)
			validate(not g.map.blocked(g.m.footprint(),loc,obstacles),"spawn")
	g.start()
	g.hud.held={0:"left",1:"right",2:"gas",3:"brake"}
	for i in range(120):
		g._physics_process(1./60)
	validate(g.m.speed==0 and g.m.steer==0,"brake priority and opposing inputs")
	g.hud.held.erase(3)
	for i in range(240):
		g.hud.held[1]="left" if i%8<4 else "right"
		g.hud.held[0]=g.hud.held[1]
		g._physics_process(1./60)
		validate(g.m.pos.is_finite() and absf(g.m.steer)<=g.m.LOCK[0],"input bounds")
	g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	validate(g.page=="pause" and g.hud.held.is_empty(),"multi-touch interruption")
	g.action("recover")
	validate(g.page=="" and g.m.speed==0 and g.m.pos==g.safe_pos,"reset pose")
	g.action("practice")
	g.m.pos=g.c.STOPS[4]
	g.action("use")
	for bad in [Vector2(-3,-148),Vector2(-3,-151),Vector2(0,-176)]:
		g.m.pos=bad
		g.action("use")
		validate(g.c.stage=="park" and g.parked.is_empty(),"outside, partial or gate parking")
	print("Focus interruption tests 10 cycles, storage, spawn, input and parking, ",failures," failures")
	quit(1 if failures else 0)
