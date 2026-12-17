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
	print("Focus interruption tests 10 cycles, ",failures," failures")
	quit(1 if failures else 0)
