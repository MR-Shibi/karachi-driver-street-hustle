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
	check(g.home.issue_licence("Zara","01/02/2000")!="" and not g.home.licensed(),"no early licence")
	for key in [KEY_Q,KEY_ENTER]:
		var shortcut=InputEventKey.new()
		shortcut.keycode=key
		shortcut.pressed=true
		g._unhandled_input(shortcut)
		check(g.page=="school","no quick drive bypass")
		g.action("leave")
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
	for i in 6:
		check(sc.index==i and sc.phase=="brief","correct briefing")
		g.action("use")
		if i in [3,4,5]:
			for k in 300:
				sc.tick(g,DT,0,true,false,false)
			check(sc.phase=="retry" and g.home.lessons==i,"speed / red / tailgating")
			g.action("use")
			g.action("use")
		for attempt in (2 if i in [2,4] else 1):
			for k in 660:
				var slow=sc.distance()>[11.2,9.,11.2,16.2,11.2,11.2][i]
				var coast=i==3 and sc.motor.speed>4.5
				sc.tick(g,DT,0,i!=1 and not slow and not coast,i==1 and not slow,slow)
				if sc.phase!="drive" or sc.walk_time>0.:
					break
			if i in [2,4]:
				check(sc.walk_time>0 and sc.motor.speed==0.,"stopped at line")
				if attempt==0:
					sc.tick(g,DT,0,true,false,false)
					check(sc.phase=="retry" and g.home.lessons==i,"never move early")
					g.action("use")
					g.action("use")
					continue
				for k in 310:
					sc.tick(g,DT,0,false,false,true)
				check((sc.walker.position.x>7. if i==2 else sc.green.visible) and sc.motor.speed==0.,"wait until clear")
				for k in 240:
					sc.tick(g,DT,0,true,false,false)
		check(sc.phase=="passed" and g.home.lessons==i+1,"pass "+str(i)+" "+sc.phase+" at "+str(sc.distance()))
		var copy=Game.Career.new()
		check(copy.restore(JSON.parse_string(JSON.stringify(g.home.snapshot()))) and copy.lessons==i+1,"persistent")
		for pair in sc.boards:
			check(pair.visible==(i<5),"L on every car")
		g.action("use")
	check(g.page=="licence" and not g.home.licensed(),"licence required")
	g.action("close")
	g.action("career")
	check(g.page=="licence","cannot skip details")
	var fields=g.licence.fields
	fields[0].text="   "
	g.licence.digits("29/02/2000",1)
	g.action("use")
	check(not g.home.licensed(),"no blank name")
	fields[0].text="  Zara Khan  "
	for invalid in ["28/13/2020","29/02/1900","01/01/2999","31/04/2007","xyz","00/00/0000"]:
		g.licence.digits(invalid,1)
		g.action("use")
		check(not g.home.licensed(),"invalid date")
	g.licence.digits("29022000",1)
	g.action("use")
	check(g.home.licensed() and g.home.driver_name=="Zara Khan" and g.home.birthdate=="29/02/2000","issued")
	var saved=Game.Career.new()
	var data=JSON.parse_string(JSON.stringify(g.home.snapshot()))
	check(saved.restore(data) and saved.licensed() and "Zara Khan" in saved.caption("answer"),"persistent name")
	data.lessons=3
	check(saved.restore(data) and not saved.licensed() and saved.lessons==3 and saved.driver_name=="","legacy progress")
	g.action("menu")
	check(g.page=="menu" and g.m.pos==at and g.c.credits==0,"back to career unmodified")
	g.start()
	g.action("pause")
	g.action("school")
	check(sc.index==0,"replay")
	g.action("leave")
	check(g.page=="pause" and g.c.lessons==6,"back to pause")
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
	for i in [14,15,17,18,19]:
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
