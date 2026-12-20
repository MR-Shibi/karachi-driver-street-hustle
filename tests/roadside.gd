extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0
var checks=0
var g

func _initialize():
	call_deferred("run")

func check(ok,why):
	checks+=1
	if not ok:
		print("FAIL ",why," at ",g.m.pos," angle ",g.m.yaw)
		failures+=1

func blocked():
	g.family_call.ring=10.
	for action in ["phone","wallet","online","select0","answer","later"]:
		g.action(action)
		check(g.page=="" and not g.c.online and g.c.stage=="idle" and g.family_call.ring==10.,"blocked "+action)
		g.page=""

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	for model in [0,1,3,4]:
		for bay in g.map.bays:
			check(g.map.signed_parking(bay[0],bay[1],g.m.SIZE[model]),"legal parking "+str(bay))
			check(not g.map.blocked(g.map.box(bay[0],bay[1],g.m.SIZE[model]),bay[0],[]),"clear bay "+str(bay))
		for stop in g.c.STOPS:
			var pose=g.map.parking_pose(stop)
			g.spawn(model,pose[0],pose[1])
			check(g.can_phone(),"resume "+str(stop))
			check(not g.map.blocked(g.m.footprint(),g.m.pos,[]),"clear")
		for axis in g.map.SIDE:
			for sign_side in [-1,1]:
				for direction in [0.,PI]:
					g.m.set_pose(model,Vector2(axis+sign_side*6.4,39),direction)
					check(g.map.roadside(g.m.pos,direction,g.m.SIZE[model]),"north/south")
					g.m.set_pose(model,Vector2(34,axis+sign_side*6.),direction+PI*.5)
					check(g.map.roadside(g.m.pos,direction+PI*.5,g.m.SIZE[model]),"east/west")
				for cross in g.map.SIDE:
					g.m.set_pose(model,Vector2(axis+sign_side*6.,cross-7),0.)
					check(not g.can_phone(),"intersection")
		for loc in [[Vector2(0,35),0.],[Vector2(3,35),0.],[Vector2(-3,91),0.],[Vector2(-6,35),PI*.5],[Vector2(-6,72),0.],[Vector2(6,62),0.],[Vector2(-78,108),0.],[Vector2(-108,78),PI*.5],[Vector2(-108,108),0.],[Vector2(-110,104),0.],[Vector2(-108,92),0.],[Vector2(-3,-151),0.]]:
			g.m.set_pose(model,loc[0],loc[1])
			blocked()
		for d in g.map.LANES:
			g.m.set_pose(model,g.map.CHOWK+12*d+2.15*d.orthogonal(),d.angle()+PI*.5)
			check(g.map.roadside(g.m.pos,g.m.yaw,g.m.SIZE[model]),"home kerb")
		g.m.set_pose(model,Vector2(6,20),0.)
		blocked()
		g.m.set_pose(model,g.map.START,PI*.5)
		for velocity in [-5.,-.001,.001,12.]:
			g.m.speed=velocity
			blocked()
		g.m.speed=0.
		g.crashes.player={}
		blocked()
		g.crashes.player=null
		g.action("phone")
		check(g.page=="phone","stopped at home")
		g.action("close")
		g.action("answer")
		check(g.page=="call","answer after pulling over")
		g.action("close")
	print("Roadside checks ",checks," failures ",failures)
	quit(1 if failures else 0)
