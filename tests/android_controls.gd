extends SceneTree
const Game=preload("res://scripts/main.gd")
const DT=1./60.
var failures=0
var checks=0
var g

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		printerr(label)
		failures+=1

func tap(id,p,down=true):
	var e=InputEventScreenTouch.new()
	e.index=id
	e.position=p*g.hud.scale_ui+g.hud.origin
	e.pressed=down
	g.hud._input(e)

func drag(id,p):
	var e=InputEventScreenDrag.new()
	e.index=id
	e.position=p*g.hud.scale_ui+g.hud.origin
	g.hud._input(e)

func run():
	g=Game.new()
	g.mobile=true
	g.compact=true
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.home.options.quality=0
	g.c=g.home
	g.settings()
	check(g.touch() and Engine.max_fps==30 and g.traffic.agents.size()>=20,"Eco preserves rush")
	g.home.options.quality=1
	g.settings()
	check(Engine.max_fps==60,"Balanced frame target")
	g.action("friends")
	check(g.page=="menu","licence gate")
	g.action("school")
	g.action("use")
	var ui=g.hud
	ui.origin=Vector2(28,5)
	ui.scale_ui=.87
	ui.buttons=[[Rect2(24,577,120,115),"left"],[Rect2(159,577,120,115),"right"],[Rect2(1126,555,129,137),"gas"]]
	tap(1,Vector2(1180,601))
	tap(0,Vector2(76,601))
	g._physics_process(DT)
	check(g.school.motor.steer<0 and g.school.motor.speed>0,"school steer and accelerate")
	drag(0,Vector2(200,600))
	for i in 12:
		g._physics_process(DT)
	check(g.school.motor.steer>0 and ui.pressed("gas"),"slide turns right")
	g.action("next_mode")
	check(g.home.options.steering==1 and ui.held.is_empty(),"mode releases old inputs")
	ui.buttons[0]=[Rect2(37,504,206,206),"wheel"]
	tap(3,Vector2(140,524))
	tap(4,Vector2(1180,601))
	drag(3,Vector2(219,607))
	for i in 15:
		g._physics_process(DT)
	check(g.school.motor.steer>0 and g.controls.wheel>1.4 and ui.pressed("gas"),"wheel control")
	tap(5,Vector2(140,524))
	drag(5,Vector2(74,609))
	check(g.controls.wheel>1.4,"second finger cannot steal wheel")
	tap(3,Vector2.ZERO,false)
	for i in 20:
		g._physics_process(DT)
	check(g.controls.wheel==0. and ui.pressed("gas"),"wheel returns independently")
	g.action("next_mode")
	check(g.home.options.steering==2,"tilt setting")
	var con=g.controls
	check(con.tilt(Vector3.ZERO,DT,1.)==0. and not con.sensor,"absent sensor")
	check(con.tilt(Vector3(.5,-9.,-3.),DT,1.)==0.,"automatic zero")
	check(con.tilt(Vector3(.6,-9.,-3.),DT,1.)==0.,"tilt dead zone")
	for i in 70:
		con.tilt(Vector3(5.5,-8.,-3.),DT,1.)
	check(con.filtered>.97 and con.filtered<=1.,"right tilt")
	for i in 70:
		con.tilt(Vector3(-5.,-8.,-3.),DT,1.)
	check(con.filtered< -.97 and con.filtered>=-1.,"left tilt")
	g.action("calibrate")
	check(con.tilt(Vector3(-5.,-8.,-3.),DT,1.)==0.,"manual recenter")
	g.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	check(g.school.phase=="paused" and not con.calibrated and ui.held.is_empty(),"app pause")
	g.action("leave")
	g.home.lessons=6
	g.home.issue_licence("Zara","01012000")
	g.action("invert")
	g.action("sensitivity")
	var file="user://test-touch-"+str(Time.get_ticks_usec())+"-"
	g.home.file=file
	g.home.save()
	var copy=Game.Career.new()
	check(copy.load_slots(file) and copy.licensed() and copy.options.steering==2 and copy.options.invert and copy.options.sensitivity==2,"persist control options")
	var data=copy.snapshot()
	data.settings.steering=999
	data.settings.sensitivity=false
	copy.restore(data)
	check(copy.options.steering==2 and copy.options.sensitivity==2,"reject invalid settings")
	DirAccess.remove_absolute(file+str(g.home.serial%2))
	g.home.file=""
	g.start()
	g.action("next_mode")
	ui.buttons[0]=[Rect2(37,504,206,206),"walk"]
	tap(0,Vector2(140,607))
	drag(0,Vector2(200,530))
	check(con.walking(ui).x>.5 and con.walking(ui).y<-.5 and con.walking(ui).length()<1.001,"analogue stick")
	tap(0,Vector2.ZERO,false)
	check(con.walking(ui)==Vector2.ZERO,"walk released")
	g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(g.page=="pause","back pauses drive")
	g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(g.page=="","back resumes drive")
	print("Android controls • ",checks," checks • ",failures," failures")
	quit(1 if failures else 0)
