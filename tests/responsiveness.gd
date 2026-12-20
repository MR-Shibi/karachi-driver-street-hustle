extends SceneTree
## Exercise the profile change, steering and paused scene without touching a player's files.
const Game=preload("res://scripts/main.gd")
const Career=Game.Career
var checks=0
var failed=0

func _initialize():
	call_deferred("run")

func check(ok,msg):
	checks+=1
	if not ok:
		failed+=1
		if failed<10:
			printerr("FAILED ",msg)

func fresh():
	var old=Career.new()
	var prefix="user://test-reset-%s-"%Time.get_ticks_usec()
	var prior=prefix+"karachi-1-"
	var current=prefix+Career.PROFILE.trim_prefix("user://")
	old.load_slots(prior)
	old.lessons=6
	old.issue_licence("Ayan","04/06/2000")
	old.first_keys()
	old.save()
	var slot=prior+str(old.serial%2)
	var original=FileAccess.get_file_as_string(slot)
	var clean=Career.new()
	check(not clean.load_slots(current) and not clean.licensed() and clean.lessons==0 and clean.credits==0 and clean.titles==[0],"one clean start")
	clean.lessons=1
	clean.save()
	var resume=Career.new()
	check(resume.load_slots(current) and resume.lessons==1,"new progress survives reload")
	check(original!="" and FileAccess.get_file_as_string(slot)==original,"old save intact")
	var restored=Career.new()
	check(restored.load_slots(prior) and restored.licensed(),"old slots recoverable")
	for base in [prior,current]:
		for i in 2:
			var p=base+str(i)
			if FileAccess.file_exists(p):
				DirAccess.remove_absolute(p)

func steering():
	var m=Game.Motor.new()
	for model in Career.STOCK:
		for hz in [30,60,120]:
			for signum in [-1,1]:
				for speed in [2.,8.,m.SPEED[model]]:
					m.set_pose(model,Vector2.ZERO)
					m.speed=speed
					for j in roundi(.1*hz):
						m.drive(1./hz,signum,false,false,false)
					check(m.steer*signum>0. and absf(m.steer)<.33,"short tap")
					for j in ceili(.09*hz):
						m.drive(1./hz,0,false,false,false)
					check(m.steer==0.,"release centring")
					for j in ceili(.4*hz):
						m.drive(1./hz,signum,false,false,false)
					for j in ceili(.18*hz):
						m.drive(1./hz,-signum,false,false,false)
					check(m.steer*signum<0.,"counter-steer")

		# A held steering input must bite early and stay tight on a 25 km/h turn.
		m.set_pose(model,Vector2.ZERO)
		m.speed=7.
		for j in 10:
			m.drive(1./60.,1,false,false,false)
		check(m.yaw>.09 and m.input_lock>.96,"cut within 167 ms")
		check(m.BASE[model]/tan(m.steer)<6.35,"tight low-speed radius")
		for j in 5:
			m.drive(1./60.,0,false,false,false)
		check(m.steer==0.,"return to centre in five ticks")

func cells(d):
	var rng=RandomNumberGenerator.new()
	rng.seed=19465
	for i in 6000:
		var p=Vector2(rng.randf_range(-157.,157.),rng.randf_range(-182.,157.))
		var box=d.box(p,rng.randf_range(-PI,PI),Game.Motor.SIZE[i%5])
		var old=d.outside(box) or d.touches_rect(box,p,d.blocks) or d.touches_rect(box,p,d.edges) or d.touches_rect(box,p,d.fixtures)
		for c in d.CIRCLES:
			for edge in 4:
				if c.distance_to(Geometry2D.get_closest_point_to_segment(c,box[edge],box[(edge+1)%4]))<d.ISLAND or Geometry2D.is_point_in_polygon(c,box):
					old=true
		check(d.hard_edge(box,p)==old,"indexed collision parity")
		check(d.lens_blocked(p)==d.blocked(d.box(p,0.,Vector2.ONE*.36),p),"camera clearance parity")

func run():
	fresh()
	steering()
	var g=Game.new()
	root.add_child(g)
	g.home=Career.new()
	g.home.lessons=6
	g.home.issue_licence("Mina","04/06/2000")
	g.home.options.sound=false
	g.start()
	g.spawn(0,g.map.START,PI*.5)
	cells(g.map)
	var ui=g.hud
	ui.buttons=[[Rect2(0,0,60,60),"left"],[Rect2(70,0,60,60),"right"],[Rect2(160,0,60,60),"phone"]]
	ui.held={0:"left",1:"gas"}
	ui.slide(0,Vector2(80,20))
	check(ui.pressed("gas") and ui.pressed("right") and not ui.pressed("left"),"slide steer while holding gas")
	ui.slide(0,Vector2(180,20))
	check(not ui.pressed("right") and g.page=="","slide out releases")
	ui.slide(0,Vector2(15,20))
	check(ui.pressed("left"),"slide back")
	var car=g.m.pos
	var nodes=get_node_count()
	for i in 120:
		g.action("phone")
		g._process(.016)
		check(g.page=="phone" and g.hud.held.is_empty() and g.view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"freeze and release")
		g.action("close")
		g._process(.016)
		check(g.page=="" and g.view.render_target_update_mode==SubViewport.UPDATE_ALWAYS and g.m.pos==car,"return")
		if i==0:
			nodes=get_node_count()
	check(nodes==get_node_count(),"no node leak")
	print("Controls, parking, profile and collision grid ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
