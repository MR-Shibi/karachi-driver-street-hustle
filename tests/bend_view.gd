extends SceneTree
## Repeat the same physical approach on either steering key, with and without
## the chase smoothing option. An optional output directory records real frames.
const Game=preload("res://scripts/main.gd")
var failures=0
var checks=0
var g
var shots=""

func check(ok,message):
	checks+=1
	if not ok:
		failures+=1
		if failures<8:
			printerr("FAILED ",message)

func _initialize():
	call_deferred("run")

func capture(title):
	g.hud.queue_redraw()
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(shots.path_join(title+".png"))==OK,"capture")

func test_school():
	g.action("pause")
	g.action("school")
	var sc=g.school
	sc.index=3
	for kph in [15,18,20]:
		for side in [-1,1]:
			sc.setup(g)
			sc.action(g,"use")
			sc.motor.speed=kph/3.6
			for i in 480:
				sc.tick(g,1./60.,side if i<9 else 0,false,false,sc.distance()>=15.8)
				if sc.phase!="drive":
					break
			check(sc.phase=="passed","150 ms correction in school %s km/h, x=%s phase=%s"%[kph,sc.motor.pos.x,sc.phase])
	sc.setup(g)
	sc.action(g,"use")
	sc.motor.speed=5.
	for i in 80:
		sc.tick(g,1./60.,1,false,false,false)
	check(sc.phase=="retry","sustained steering must still fail the lane test")
	sc.action(g,"leave")

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Sana","29/02/2000")
	g.home.options.sound=false
	g.home.options.night=false
	g.settings()
	g.start()
	g.set_process(false)
	g.set_physics_process(false)
	for plate in g.school.boards:
		plate.hide()
	var args=OS.get_cmdline_user_args()
	if args.size() and DisplayServer.get_name()!="headless":
		shots=args[0]
	var m=g.m
	g.spawn(0,Vector2(69,-80))
	g.clear_gps()
	g.world.lighting(false)
	m.speed=70./3.6
	for i in 90:
		m.drive(1./60.,0,true,false,false,g.map)
		m.follow_road(g.map.pavement,1./60.)
	g.world.pose(g.cars[0],m,false)
	g.update_camera(0.,true)
	check(g.objective()[1].contains("40 km/h"),"no GPS end guidance")
	if shots:
		await capture("approach")
	var max_rate=0.
	for smoothing in [true,false]:
		g.home.options.motion=smoothing
		for hz in [30,60,120]:
			var dt=1./hz
			for side in [-1,1]:
				m.set_pose(0,Vector2(69,-129))
				m.speed=51./3.6
				g.update_camera(dt,true)
				var prev=g.camera.transform.basis.z
				for i in 3*hz:
					m.drive(dt,side if absf(m.yaw)<deg_to_rad(88.) else 0,false,false,false,g.map)
					m.follow_road(g.map.pavement,dt)
					g.update_camera(dt)
					var eye=Vector2(g.camera.position.x,g.camera.position.z)
					check(not m.impact and not g.map.lens_blocked(eye),"clear sightline and turn")
					check(g.camera.is_position_in_frustum(Vector3(m.pos.x,.65,m.pos.y)),"car in view")
					check(absf(eye.distance_to(m.pos)-6.45)<.005,"stable open camera reach")
					max_rate=maxf(max_rate,rad_to_deg(prev.angle_to(g.camera.transform.basis.z))/dt)
					prev=g.camera.transform.basis.z
					if i==hz:
						check(g.chase_pan*side>.25 if smoothing else g.chase_pan==0.,"turn preview respects motion setting")
						if shots and hz==60 and smoothing and side==-1:
							g.world.pose(g.cars[0],m,false)
							await capture("mid-turn")
				check(absf(rad_to_deg(m.yaw)-90.*side)<4.,"straight exit")
	check(max_rate<90.,"no sharp camera snaps on corner")
	g.home.options.motion=true
	m.set_pose(0,Vector2(69,-150),PI)
	g.update_camera(0.,true)
	check(g.chase_reach<3.,"boom retracts at wall")
	for i in 40:
		m.pos.y+=.32
		var reach=g.chase_reach
		g.update_camera(1./60.)
		check(g.chase_reach<=reach+.201 and not g.map.lens_blocked(Vector2(g.camera.position.x,g.camera.position.z)),"bounded return")
	check(absf(g.chase_reach-6.45)<.01,"boom recovers")
	if shots:
		g.spawn(0,Vector2(-3,50))
		g.clear_gps()
		g.world.lighting(false)
		await capture("street")
		g.world.lighting(true)
		await capture("night")
	test_school()
	print("Bend view ",checks," checks, peak angular speed ",snappedf(max_rate,.1)," deg/s, failures ",failures)
	quit(1 if failures else 0)
