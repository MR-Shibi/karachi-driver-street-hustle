extends SceneTree
const Game=preload("res://scripts/main.gd")
var checks=0
var errors=0

func check(ok,msg):
	checks+=1
	if not ok:
		errors+=1
		printerr(msg)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	var c=Game.Career.new()
	g.home=c
	c.options.sound=false
	var path="user://collision-test-"+str(Time.get_ticks_usec())
	c.file=path
	g.start()
	var m=g.m
	var pristine=g.cars[0].finish.original
	var legacy=c.snapshot()
	legacy.erase("panels")
	check(c.restore(legacy) and c.panels[0].max()==0,"0.2 save migration")
	var invalid=c.snapshot()
	invalid.panels[0][1]=-1
	check(not c.restore(invalid),"reject invalid damage")
	for model in range(3):
		for axis in range(4):
			m.set_pose(model,Vector2.ZERO,.34)
			var n=Vector2.UP.rotated(.34+axis*PI/2.)
			check(m.dent(n,n*.7,INF)==-1 and m.condition_percent()==100,"ignore small nudges")
			check(m.dent(n,n*8,INF)==axis,"correct panel")
			var direct=m.damage[axis]
			m.damage.fill(0)
			m.dent(n,n.rotated(1.1)*8,INF)
			check(m.damage[axis]<direct,"less damage when glancing")
			m.damage.fill(0)
			m.dent(n,n*14,195.)
			check(m.damage[axis]<direct,"lower transferred energy to a bike")
			m.damage.fill(0)
			m.dent(n,n*14,INF)
			check(m.damage[axis]>direct and m.power()<1.,"severity and power")
			g.world.pose(g.cars[model],m,false)
			check(g.cars[model].finish.skin.mesh!=g.cars[model].finish.original,"skin deformed")
			check(g.cars[model].finish.wear[axis].visible,"scuff on impacted side")
	c.panels[0].fill(0)
	g.spawn(0,Vector2(-3,150),PI)
	g.hud.held[0]="gas"
	m.speed=13.9
	for step in range(75):
		g._physics_process(1./60)
	g.hud.held.clear()
	var after=m.condition_percent()
	check(after<60 and c.bumps==1 and c.serial==1,"one hard front crash / one save")
	var reload=Game.Career.new()
	check(reload.load_slots(path) and reload.panels[0]==m.damage,"disk roundtrip")
	g.action("recover")
	check(m.condition_percent()==after,"cannot recover to repair")
	g.start()
	check(m.condition_percent()==after,"return to damaged car")
	g.action("repair")
	check(m.condition_percent()==after,"no repair outside garage")
	check(preload("res://tests/visit.gd").inspect_car(g),"on-site inspection")
	g.action("repair")
	g.world.pose(g.cars[0],m,false)
	check(m.condition_percent()==100 and c.credits==0 and g.cars[0].finish.skin.mesh==pristine,"garage restores body and performance")
	check(reload.load_slots(path) and reload.panels[0].max()==0,"repair saved")
	g.action("menu")
	g.start()
	# Buy the sedan using valid test fares. Each physical car keeps its own wear.
	for i in range(3):
		c.online=true
		c.select(0)
		c.accept()
		c.interact(c.STOPS[c.ride.from],0.)
		c.interact(c.STOPS[c.ride.to],0.)
		c.cancel()
	check(c.buy() and c.switch_car(0),"sedan fixture")
	g.spawn(0,g.map.parking_pose(c.STOPS[0])[0])
	m.dent(Vector2.UP,Vector2.UP*12,INF)
	var hatch=m.damage.duplicate()
	check(preload("res://tests/visit.gd").at_home(g,1),"switch at home")
	check(m.model==1 and m.condition_percent()==100,"new sedan pristine")
	m.dent(Vector2.LEFT,Vector2.LEFT*8,INF)
	var sedan=m.damage.duplicate()
	check(preload("res://tests/visit.gd").at_home(g,0),"switch at home")
	check(m.damage==hatch and sedan!=hatch,"hatch damage after switching")
	check(reload.load_slots(path) and reload.panels[0]==hatch and reload.panels[1]==sedan,"independent damage on disk")
	g.spawn(0,g.map.parking_pose(c.STOPS[0])[0])
	check(preload("res://tests/visit.gd").inspect_car(g),"on-site inspection")
	check(g.services.debt_question,"prior repair must be discussed")
	g.action("pay_udhar")
	g.action("repair")
	check(c.panels[0].max()==0 and c.panels[1]==sedan,"repair active only")
	for model in range(3):
		var good=Game.Motor.new()
		var poor=Game.Motor.new()
		good.set_pose(model,Vector2.ZERO)
		poor.set_pose(model,Vector2.ZERO)
		poor.damage[0]=100
		for step in range(1200):
			good.tick(1./60,0,true,false,false)
			poor.tick(1./60,0,true,false,false)
			if step==59:
				check(poor.speed<good.speed*.75,"acceleration loss")
		check(absf(poor.speed-good.SPEED[model]*.7)<.01 and is_equal_approx(good.speed,good.SPEED[model]),"speed limit")
		good.speed=6.
		poor.speed=6.
		for step in range(90):
			good.tick(1./60,0,false,true,false)
			poor.tick(1./60,0,false,true,false)
		check(good.speed==0. and poor.speed==0.,"brakes preserved")
	for i in range(2):
		DirAccess.remove_absolute(path+str(i))
	print("Damage and repair ",checks," checks, ",errors," failures. Hard hit condition ",after,"%")
	quit(1 if errors else 0)
