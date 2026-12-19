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
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.home.options.sound=false
	for i in range(10):
		g.start()
		g.hud.held[0]="gas"
		for k in range(100+i*40):
			g._physics_process(1./60)
		var saved=g.m.pos
		g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		validate(g.page=="pause" and g.hud.held.is_empty(),"focus release")
		for k in range(720):
			g._physics_process(1./60)
		validate(g.m.pos==saved,"frozen")
		g.action("close")
		g.hud.held[0]="gas"
		for k in range(12):
			g._physics_process(1./60)
		validate(g.m.pos!=saved and g.home.credits==0,"resume")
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
	print("Focus interruption tests 10 cycles, storage, spawn, input, ",failures," failures")
	quit(1 if failures else 0)
