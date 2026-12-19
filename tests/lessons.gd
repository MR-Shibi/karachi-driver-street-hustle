extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0
var count=0
const DT=1./60.
func check(ok,label):
	count+=1
	if not ok:
		failures+=1
		printerr("Failed ",label)

func _initialize():
	call_deferred("run")

func run():
	var m=Game.Motor.new()
	m.speed=5.
	for j in 50:
		m.drive(DT,0,false,true,false)
		check(m.speed>=0.,"brake first")
	check(m.speed==0 and m.gear==1,"stop")
	for j in 32:
		m.drive(DT,0,false,true,false)
	check(m.speed<0 and m.gear==-1,"reverse from S")
	for j in 60:
		m.drive(DT,0,true,false,false)
	check(m.speed>0 and m.gear==1,"forward again")
	for j in 120:
		m.drive(DT,0,false,false,true)
	check(m.speed==0,"stop only")
	m.select_gear(-1)
	m.drive(DT,0,true,false,false)
	check(m.speed<0,"manual reverse")
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.c=g.home
	g.home.options.sound=false
	var sc=g.school
	var save=g.home.snapshot()
	save.erase("lessons")
	check(g.home.restore(save) and g.home.lessons==0,"old save")
	save.lessons=3.1
	check(g.home.restore(save) and g.home.lessons==0,"invalid save")
	var at=g.m.pos
	g.action("school")
	check(g.page=="school" and sc.index==0 and sc.phase=="brief","from menu")
	g.action("use")
	g.action("close")
	check(sc.phase=="paused","pause")
	g.action("use")
	check(sc.phase=="drive","resume")
	# Running past the bay must never issue a pass.
	for k in 300:
		sc.tick(g,DT,0,true,false,false)
	check(sc.phase=="retry" and g.home.lessons==0,"no award for overshoot")
	g.action("use")
	for i in 3:
		check(sc.index==i and sc.phase=="brief","correct briefing")
		g.action("use")
		for k in 600:
			var slow=sc.distance()>[12.7,9.,12.7][i]
			sc.tick(g,DT,0,i!=1 and not slow,i==1 and not slow,slow)
			if sc.phase!="drive" or sc.walk_time>0.:
				break
		if i==2:
			check(sc.walk_time>0 and sc.motor.speed==0.,"stopped for walker")
			sc.tick(g,DT,0,true,false,false)
			check(sc.phase=="retry" and g.home.lessons==2,"never run crossing")
			g.action("use")
			g.action("use")
			for k in 600:
				var slow=sc.distance()>12.7
				sc.tick(g,DT,0,not slow,false,slow)
				if sc.walk_time>=5.:
					break
			check(sc.walker.position.x>7. and sc.motor.speed==0.,"wait until clear")
			for k in 240:
				sc.tick(g,DT,0,true,false,false)
		check(sc.phase=="passed" and g.home.lessons==i+1,"pass "+str(i)+" "+sc.phase+" at "+str(sc.distance()))
		var copy=Game.Career.new()
		check(copy.restore(JSON.parse_string(JSON.stringify(g.home.snapshot()))) and copy.lessons==i+1,"persistent")
		for pair in sc.boards:
			check(pair.visible==(i<2),"L on every car")
		g.action("use")
	check(g.page=="menu" and g.m.pos==at and g.c.credits==0,"back to career unmodified")
	g.start()
	g.action("pause")
	g.action("school")
	check(sc.index==0,"replay")
	g.action("leave")
	check(g.page=="pause" and g.c.lessons==3,"back to pause")
	g.action("close")
	var spot=g.m.pos
	g.hud.held[0]="brake"
	for frame in 30:
		g._physics_process(DT)
	check(g.m.speed<0 and g.m.pos!=spot,"touch reverse")
	g.hud.held[0]="hand"
	for frame in 50:
		g._physics_process(DT)
	check(g.m.speed==0,"touch stop")
	g.hud.held.clear()
	var t=g.traffic
	for i in [14,15,17]:
		var a=t.agents[i]
		check(a.mass>2000. and a.size.y>5. and a.node.find_children("*","Label3D",true,false).size()==2,"heavy body and verse")
		for j in 1200:
			a.s=j*a.curve.get_baked_length()/1200.
			t.place(a)
			check(not g.map.blocked(a.box,a.p),"truck clearance")
	check(g.sound.bike_channels.size()==3,"three motor types")
	var samples=[]
	for channel in g.sound.bike_channels:
		check(channel.stream.data not in samples,"unique engine sound")
		samples.append(channel.stream.data)
	g.sound.bikes(t.agents,t.agents[8].p,DT,true)
	check(g.sound.bike_channels[0].playing,"nearby engine")
	g.sound.bikes(t.agents,t.agents[8].p,DT,false)
	check(not g.sound.bike_channels[0].playing,"mute")
	print("Learner and fleet ",count," checks, ",failures," failures")
	quit(int(failures>0))
