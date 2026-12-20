extends RefCounted
## Pehla Player. The opening and everyday exploration share one player and one parked car.
const Flat=preload("res://scripts/apartment.gd")
const Student=preload("res://scripts/student.gd")
const Voice=preload("res://scripts/voices.gd")
var opening=preload("res://scripts/opening.gd").new()
var door=preload("res://scripts/door_motion.gd").new()
var retail=preload("res://scripts/retail.gd").new()
var walk=preload("res://scripts/on_foot.gd").new()
var flat=Flat.new()
var actor=Student.new()
var step=""
var progress=0.
var paused=false
var line=""
var remaining=0.

func prepare(g):
	if actor.body and actor.female!=g.home.female:
		actor.body.hide()
		actor.body.queue_free()
		actor=Student.new()
	if not actor.body:
		actor.build(g.world,g.home.female)
		if not retail.stand:
			retail.build(g.world)
		g.world.web.prepare(actor.body)
		g.world.web.prepare(retail.stand)
		actor.body.visible=false

func speak(g,key):
	line=g.c.caption(key)
	remaining=maxf(6.,g.sound.line(key).get_length()+.2)
	if g.home.options.sound:
		g.sound.speak(key)

func begin(g,returning=false):
	prepare(g)
	if not flat.room:
		flat.build(g.world)
		g.world.web.prepare(flat.room)
	retail.reset()
	var visit=returning
	if not visit:
		g.start()
		g.spawn(g.c.active,g.map.START,PI*.5)
	elif g.m.pos.distance_to(g.map.CHOWK)<15.:
		g.c.last_place=10
		g.c.save()
	walk.opening=not visit or walk.opening
	g.c.online=false
	g.clear_gps()
	g.page="chapter"
	g.hud.held.clear()
	paused=false
	progress=0.
	line=""
	remaining=0.
	flat.keys.visible=not g.c.gift
	flat.room.visible=true
	actor.body.visible=true
	step="home" if visit else "room"
	if visit and g.c.has_family_fare() and not g.c.demo_played:
		step="test"
	if not visit:
		opening.start(g)
	elif g.c.errand==2:
		g.c.errand=3
		g.c.save()
		speak(g,"thanks")
	tick(g,0.)

func hide(g):
	if g.yard.room:
		g.yard.room.hide()
	retail.reset()
	g.nav.open_foot=false
	g.nav.find_car=false
	door.reset(g)
	if opening.handset:
		opening.handset.visible=false
	if flat.room:
		flat.room.visible=false
	if actor.body:
		actor.body.visible=false
	g.hud.held.clear()
	g.sound.stop_voice()
	step=""
	walk.opening=false
	paused=false

func depart(g):
	if g.c.gift or g.c.inside or (g.c.celebrate>0 and g.yard.parked(g)):
		g.yard.enter(g)
		return
	if g.services.work.holds_keys():
		return
	var intro=walk.opening
	hide(g)
	if intro:
		g.c.intro_seen=true
		g.c.last_place=10
		g.c.save()
	walk.opening=false
	g.page=""
	g.update_camera(1,true)
	g.refresh()
	g.notify("P   •   Go online for fares     /     M   •   Map     /     H   •   Home")

func respond(g,a):
	if retail.phase!="" and not paused and a in ["close","use","cancel_shop"]:
		retail.respond(g,a)
		return
	if a in ["pause","close"]:
		g.hud.held.clear()
		paused=not paused
		g.sound.voice.stream_paused=paused
	elif a=="menu":
		g.title()
	elif paused or door.active:
		return
	elif step=="yard":
		g.yard.action(g,a)
	elif a=="skip" and walk.opening:
		depart(g)
	elif a=="use":
		match step:
			"test":
				g.c.demo_played=true
				g.c.save()
				step="again"
				speak(g,"again")
			"room","mobile","note","reply":
				opening.use(g)
			"laptop","home","again":
				flat.keys.visible=false
				step="stairs"
				walk.place(Vector2(0,.58),0.,true)
			"stairs","street":
				walk.use(g)
				if g.page!="chapter":
					return
		tick(g,0.)

func lens(g,eye,aim,fov):
	g.camera.position=eye
	g.camera.look_at(aim)
	g.camera.fov=fov

func tick(g,dt):
	if paused or g.nav.open_foot:
		return
	if step=="yard":
		g.yard.tick(g,minf(.12,dt))
		return
	if retail.phase!="":
		retail.tick(g,dt)
		return
	if door.active:
		retail.stand.hide()
		door.tick(g,dt)
		return
	var base=flat.room.position if flat.room else Vector3.ZERO
	var motion=g.home.options.motion
	remaining-=dt
	if flat.room and flat.room.visible:
		flat.van.position.y=move_toward(flat.van.position.y,.0,.035*dt) if step=="again" and motion else (0. if step=="again" else -.054)
	if motion and flat.room and flat.room.visible:
		flat.fan.rotation.y+=11.*dt
	if step in ["room","mobile","note","reply"]:
		opening.tick(g,dt)
		return
	if step not in ["stairs","street"]:
		actor.body.position=base+Vector3(-1.14,-.26,-.34)
		actor.body.rotation=Vector3.ZERO
		actor.animate("work",dt,motion)
		if step in ["laptop","again"]:
			lens(g,base+Vector3(-1.005,1.139,-.047),base+Vector3(-1.126,.742,.311),51)
		else:
			lens(g,base+Vector3(.61,1.24,1.12),base+Vector3(-1.14,.918,.028),47)
		return
	walk.tick(g,minf(.12,dt))

func driver(g,dt):
	if g.m.model in g.c.STOCK and g.camera_mode!=1 and g.page not in ["menu","settings","help","inspect","shop","garage"]:
		prepare(g)
		actor.body.visible=true
		var shell=g.cars[g.m.model].shell
		var hip=Vector3(.36,-.255,.21) if g.m.model==0 else Vector3(.387,-.295,-.06)
		actor.body.global_transform=shell.global_transform*Transform3D(Basis(Vector3.UP,PI),hip)
		actor.animate("drive",dt,g.home.options.motion)
		if g.home.options.motion:
			var turn=clampf(g.m.steer*2.,-1.,1.)
			var lean=clampf(g.m.accel*.009,-.073,.073)
			actor.neck.rotation.y=-.28*turn
			actor.spine.rotation.z=.057*turn
			actor.spine.rotation.x-=lean
			for i in 2:
				actor.shoulders[i].rotation.x+=turn*(.29 if i==0 else -.29)+lean
				actor.elbows[i].rotation.x-=turn*(.18 if i==0 else -.18)
	elif actor.body:
		actor.body.visible=false

func draw(ui):
	if ui.g.nav.open_foot:
		ui.g.nav.draw_map(ui)
		return
	var w=ui.W
	var h=ui.H
	if paused:
		ui.panel(0,0,w,h,Color("07161da9"),0)
		ui.panel(w/2-204,h/2-116,408,232,ui.CARD,24)
		ui.txt(w/2-169,h/2-58,"Pehla Player",31,ui.PAPER,true)
		ui.button(w/2-169,h/2-26,338,55,"Resume    Esc","pause",1)
		ui.button(w/2-169,h/2+42,338,49,"Main menu","menu")
		return
	if step=="yard":
		ui.g.yard.draw(ui)
		return
	if retail.phase!="":
		retail.draw(ui)
		return
	if door.active:
		ui.button(w-130,24,102,50,"Pause","pause",4,17)
		return
	if step in ["room","mobile","note","reply"]:
		opening.draw(ui)
		return
	if step in ["stairs","street"]:
		walk.draw(ui)
		return
	var label="SHAH LATIF TOWN    /    KARACHI"
	var title=ui.g.c.display_name()+"   •   Game developer"
	var detail="FAST student by day. One game to share with the world."
	var verb="Check laptop"
	match step:
		"laptop":
			label=ui.g.c.display_name()+"’s LAPTOP    /    BUILD 01"
			title="Pehla Player"
			detail="My goal? Someone who asks to play a second round."
			verb="Meet Abbu" if ui.g.c.gift else "Take keys"
		"home":
			title="Back on the charpai"
			detail="Take the Ali family fare. Ahsan will test my game later."
			if ui.g.c.demo_played:
				detail="My first player came back for another round."
			verb="Take keys"
		"test":
			title="Rush hour on my street"
			detail="Can Ahsan find a gap through the bikes like I did?"
			verb="Run demo"
		"again":
			title="My first player"
			detail="He wants to play again. Tomorrow I’ll show the class."
			verb="Take keys"
	ui.panel(28,24,392,51,ui.CARD,14)
	ui.dot(Vector2(53,49),5,ui.MINT)
	ui.txt(70,55,label,16,ui.PAPER,true,340)
	if walk.opening:
		ui.button(w-326,24,186,50,"Skip to car    Space","skip",4,16)
	ui.button(w-130,24,102,50,"Pause","pause",4,17)
	if remaining>0:
		var width=clampf(ui.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+54,300.,w-76)
		ui.panel((w-width)/2,h-195,width,48,ui.OIL,18)
		ui.txt((w-width)/2,h-164,line,19,ui.PAPER,false,width,HORIZONTAL_ALIGNMENT_CENTER)
	ui.panel(28,h-128,650,101,ui.CARD,18)
	ui.txt(54,h-84,title,29,ui.AMBER,true)
	ui.txt(54,h-51,detail,18,ui.PAPER)
	ui.button(w-302,h-109,274,73,verb+"     E","use",1,23)
