extends SceneTree
## Turn out of the home lane on ordinary steering, gas and brake inputs.
## Each test starts a fresh unmodified hatch and uses the opening skip.
## No pose injection during the drive.
const Game=preload("res://scripts/main.gd")
const DT=1./60.
var errors=0

func _initialize():
	call_deferred("run")

func test_exit(g,dir):
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Zara","29/02/2000")
	g.home.options.sound=false
	g.action("menu")
	g.action("chapter")
	g.action("skip")
	var origin=g.map.CHOWK
	var m=g.m
	var target=dir*26.5
	var backing=dir==Vector2.LEFT
	var turn=backing
	var hit=false
	for tick in 1050:
		var p=m.pos-origin
		var forward=Vector2.UP.rotated(m.yaw)
		var left=26.5-p.dot(dir)
		if p.x>=-4.45 or dir==Vector2.RIGHT:
			turn=true
		var aim=Vector2(p.x+4.,.28) if not turn else dir*maxf(4.0,4.1+p.dot(dir))
		var delta=forward.angle_to(p-aim if backing else aim-p)*(-1 if backing else 1)
		var command=delta-.38*m.steer
		g.hud.held.clear()
		if absf(command)>.022:
			g.hud.held[0]="right" if command>0 else "left"
		if turn and left<=m.speed*m.speed/12.4+.05:
			g.hud.held[1]="hand" if backing else "brake"
		elif absf(m.speed)<(3.55 if p.length()<8. or not turn else 5.8):
			g.hud.held[1]="brake" if backing else "gas"
		g._physics_process(DT)
		if m.impact or g.crashes.player!=null or g.map.blocked(m.footprint(),m.pos):
			hit=true
			break
		if turn and left<.25 and absf(m.speed)<.01:
			break
	var gap=(m.pos-origin).distance_to(target)
	var ok=not hit and gap<.45 and absf(m.speed)<=.01 and m.condition_percent()==100 and not g.c.online and g.c.credits==0
	print("Exit ",dir," position ",m.pos-origin," miss ",gap," speed ",m.speed," contact ",m.contact," pass ",ok)
	if not ok:
		errors+=1

func run():
	var g=Game.new()
	root.add_child(g)
	for dir in g.map.LANES:
		test_exit(g,dir)
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
