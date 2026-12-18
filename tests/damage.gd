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
	g.start(true)
	check(m.condition_percent()==100,"practice isolation")
	g.start()
	check(m.condition_percent()==after,"return to damaged car")
	g.action("repair")
	check(m.condition_percent()==after,"no repair outside garage")
	g.action("use")
	g.action("repair")
	g.world.pose(g.cars[0],m,false)
	check(m.condition_percent()==100 and c.credits==0 and g.cars[0].finish.skin.mesh==pristine,"garage restores body and performance")
	check(reload.load_slots(path) and reload.panels[0].max()==0,"repair saved")
	for i in range(2):
		DirAccess.remove_absolute(path+str(i))
	print("Damage and repair ",checks," checks, ",errors," failures. Hard hit condition ",after,"%")
	quit(1 if errors else 0)
