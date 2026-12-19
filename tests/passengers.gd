extends SceneTree
const Game=preload("res://scripts/main.gd")
const Motor=preload("res://scripts/motor.gd")
var errors=0
var count=0

func check(ok,context):
	count+=1
	if not ok:
		errors+=1
		if errors<6:
			printerr(context)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.start()
	for id in g.c.STOCK:
		g.c.active=id
		g.c.titles=g.c.STOCK.duplicate()
		g.c.online=true
		g.c.ride=g.c.request("The Ali family",1,4,600,"Family")
		g.c.stage="pickup"
		g.spawn(id,g.c.STOPS[1])
		g.refresh()
		var n=mini(4,3+id)
		check(g.party.count==n and g.party.queue.size()==n,"family waiting")
		check(g.party.extra.size()==n-1,"waiting footprints")
		g.action("use")
		check(g.c.stage=="drive" and g.walking>0.,"started boarding")
		var weights=[]
		while g.walking>0.:
			g.walk_guest(.05)
			g.party.pose(g)
			if g.m.load_kg not in weights:
				weights.append(g.m.load_kg)
			var people=0
			for actor in g.party.people+g.party.seated:
				people+=int(actor.visible)
			check(people==n,"one body per rider")
		check(weights.size()==n+1 and weights.back()==68*n,"progressive payload")
		for i in n:
			for j in i:
				check(g.party.seated[i].position.distance_to(g.party.seated[j].position)>.35,"distinct seats")
		var solo=Motor.new()
		var full=Motor.new()
		for m in [solo,full]:
			m.set_pose(id,Vector2.ZERO)
		full.load_kg=g.m.load_kg
		for m in [solo,full]:
			m.tick(.1,0,true,false,false)
		check(full.speed<solo.speed and full.mass()>solo.mass(),"acceleration at capacity")
		for m in [solo,full]:
			m.speed=11.
			m.tick(.1,0,false,true,false)
		check(full.speed>solo.speed,"braking with passengers")
		g.spawn(id,g.c.STOPS[4])
		check(g.m.load_kg==68*n,"recover with riders")
		var balance=g.c.credits
		g.action("use")
		check(g.c.stage=="result" and g.walking>0.,"family gets out")
		g.walk_guest(g.walk_duration+.01)
		check(g.m.load_kg==0 and g.c.credits==balance+670,"family paid at destination")
		g.action("finish")
		for actor in g.party.people+g.party.seated:
			check(not actor.visible,"no ghost riders")
	print("Family seats and payload ",count," checks, ",errors," failures")
	g.action("menu")
	g.sound.engine.stop()
	g.sound.click.stop()
	g.sound.feedback.stop()
	await create_timer(.3).timeout
	quit(int(errors>0))
