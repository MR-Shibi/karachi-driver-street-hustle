extends RefCounted
## Pehla Player. Guided walking uses the real stair profile and the home crossing.
const Flat=preload("res://scripts/apartment.gd")
const Student=preload("res://scripts/student.gd")
const Voice=preload("res://scripts/voices.gd")
const DOOR=12.57
const CORNER=6.96
const CAR=18.25
var flat=Flat.new()
var actor=Student.new()
var step=""
var progress=0.
var paused=false
var line=""
var remaining=0.
var turning=0.

func prepare(g):
	if not actor.body:
		actor.build(g.world)
		actor.body.visible=false

func speak(g,key):
	line=Voice.LINES[key][0]
	remaining=6.
	if g.home.options.sound:
		g.sound.speak(key)

func begin(g,returning=false):
	prepare(g)
	if not flat.room:
		flat.build(g.world)
	var visit=returning
	if not visit:
		g.start()
	g.c.online=false
	g.clear_gps()
	g.spawn(g.c.active,g.map.START,PI*.5)
	g.page="chapter"
	g.hud.held.clear()
	paused=false
	progress=0.
	turning=0.
	line=""
	remaining=0.
	flat.keys.visible=true
	flat.room.visible=true
	actor.body.visible=true
	step="home" if visit else "room"
	if visit and g.c.has_wedding() and not g.c.demo_played:
		step="test"
	if not visit:
		speak(g,"demo")
	tick(g,0.)

func hide(g):
	if flat.room:
		flat.room.visible=false
	if actor.body:
		actor.body.visible=false
	g.hud.held.clear()
	g.sound.voice.stop()
	g.sound.voice.stream_paused=false
	step=""
	paused=false

func depart(g):
	hide(g)
	g.c.intro_seen=true
	g.c.last_place=10
	g.c.save()
	g.spawn(g.c.active,g.map.START,PI*.5)
	g.notify("P   •   Go online for fares     /     M   •   Map     /     H   •   Home")

func respond(g,a):
	if a in ["pause","close"]:
		g.hud.held.clear()
		paused=not paused
		g.sound.voice.stream_paused=paused
	elif a=="menu":
		g.title()
	elif paused:
		return
	elif a=="skip":
		depart(g)
	elif a=="use":
		match step:
			"room","test":
				if step=="test":
					g.c.demo_played=true
					g.c.save()
					step="again"
					speak(g,"again")
				else:
					step="laptop"
			"laptop","home","again":
				flat.keys.visible=false
				step="stairs"
				progress=0.
			"stairs":
				if progress>=DOOR:
					flat.room.visible=false
					progress=0.
					step="street"
					speak(g,"chai")
			"street":
				if progress>=CAR:
					depart(g)
					return
		tick(g,0.)

func lens(g,eye,aim,fov):
	g.camera.position=eye
	g.camera.look_at(aim)
	g.camera.fov=fov

func tick(g,dt):
	if paused:
		return
	var base=flat.room.position
	var motion=g.home.options.motion
	remaining-=dt
	if flat.room.visible:
		flat.van.position.y=move_toward(flat.van.position.y,.0,.035*dt) if step=="again" and motion else (0. if step=="again" else -.054)
	if motion and flat.room.visible:
		flat.fan.rotation.y+=11.*dt
	if step not in ["stairs","street"]:
		actor.body.position=base+Vector3(-1.14,-.26,-.34)
		actor.body.rotation=Vector3.ZERO
		actor.animate("work",dt,motion)
		if step in ["laptop","again"]:
			lens(g,base+Vector3(-1.005,1.139,-.047),base+Vector3(-1.126,.742,.311),51)
		else:
			lens(g,base+Vector3(.18,1.17,1.62),base+Vector3(-1.10,.945,-.058),51)
		return
	var reverse=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or g.hud.pressed("brake")
	var stride=int(g.gas())-int(reverse)
	var was=progress
	var inside=step=="stairs"
	var pace=1.81 if inside and progress>7.5 else 2.45
	progress=clampf(progress+stride*minf(.12,dt)*pace,0.,DOOR if inside else CAR)
	actor.animate("walk" if was!=progress else "idle",dt,motion)
	var pan=int(Input.is_key_pressed(KEY_D) or g.hud.pressed("right"))-int(Input.is_key_pressed(KEY_A) or g.hud.pressed("left"))
	turning=move_toward(turning,pan*.73,dt*2.)
	if inside:
		var z=.58-progress
		var at=base+Vector3(0,Flat.floor_height(z),z)
		actor.body.position=at
		actor.body.rotation=Vector3(0,PI if stride>=0 else 0.,0)
		var eye=base+Vector3(.31,Flat.floor_height(z+1.63)+1.78,z+1.63)
		var aim=base+Vector3(0,Flat.floor_height(z-.87)+1.16,z-.87)
		lens(g,eye,aim,68)
	else:
		# Keep the four neighbours moving while the car is parked.
		g.traffic.street.advance(minf(.12,dt),g.m,PackedVector2Array())
		# Follow the front of the house, then turn past the chowk to the driver's door.
		var corner=g.map.CHOWK+Vector2(1.65,.61)
		var target=g.map.START+Vector2(0,1.37)
		var turn=g.map.CHOWK+Vector2(-5.66,3.42)
		var pos=g.map.LANDING.lerp(corner,minf(1.,progress/CORNER))
		var bend=CAR-(target-turn).length()
		if progress>CORNER:
			pos=corner.lerp(turn,minf(1.,(progress-CORNER)/(bend-CORNER)))
		if progress>bend:
			pos=turn.lerp(target,(progress-bend)/(CAR-bend))
		var heading=atan2(turn.x-corner.x,turn.y-corner.y)
		var angle=lerpf(-PI+.219,heading,smoothstep(CORNER-1.,CORNER+1.,progress))
		angle=lerpf(angle,-PI*.5,smoothstep(bend-1.,bend+1.,progress))
		var forward=Vector3(sin(angle),0,cos(angle))
		var at=Vector3(pos.x,.044,pos.y)
		actor.body.position=at
		actor.body.rotation=Vector3(0,angle+(PI if stride<0 else 0.),0)
		var eye=at-forward*3.12+Vector3.UP*1.86
		eye.x=minf(g.map.CHOWK.x+3.42,eye.x)
		lens(g,eye,at+forward*1.15+Vector3.UP*1.09+Vector3(0,0,-.68*smoothstep(CORNER,CAR,progress)),61)
	g.camera.rotate_y(-turning)

func driver(g,dt):
	if g.m.model==0 and g.camera_mode!=1 and g.page not in ["menu","settings","help","inspect","shop","garage"]:
		prepare(g)
		actor.body.visible=true
		var shell=g.cars[0].shell
		actor.body.global_transform=shell.global_transform*Transform3D(Basis(Vector3.UP,PI),Vector3(.36,-.255,.21))
		actor.animate("drive",dt,g.home.options.motion)
	elif actor.body:
		actor.body.visible=false

func draw(ui):
	var w=ui.W
	var h=ui.H
	if paused:
		ui.panel(0,0,w,h,Color("07161da9"),0)
		ui.panel(w/2-204,h/2-116,408,232,ui.CARD,24)
		ui.txt(w/2-169,h/2-58,"Pehla Player",31,ui.PAPER,true)
		ui.button(w/2-169,h/2-26,338,55,"Resume    Esc","pause",1)
		ui.button(w/2-169,h/2+42,338,49,"Main menu","menu")
		return
	var inside=step=="stairs"
	var route=inside or step=="street"
	var end=DOOR if inside else CAR
	var ready=not route or progress>=end
	var label="SHAH LATIF TOWN    /    KARACHI"
	var title="Shoaib   •   Game developer"
	var detail="FAST student by day. One game to share with the world."
	var verb="Check laptop"
	match step:
		"laptop":
			label="SHOAIB’S LAPTOP    /    BUILD 01"
			title="Pehla Player"
			detail="My goal? Someone who asks to play a second round."
			verb="Take keys"
		"stairs":
			title="Head downstairs" if not ready else "Open the gate"
			detail="Hold W to walk. S goes back. A and D turn your view."
			verb="Step outside"
		"street":
			title="Walk to your car" if not ready else "Ready for a ride?"
			detail="Drive anywhere, or go online for your first fare." if ready else "Your car is parked around the corner in the next gali."
			verb="Get in"
		"home":
			title="Back on the charpai"
			detail="Try the wedding fare. A photographer needs help parking."
			if ui.g.c.demo_played:
				detail="My first player came back for another round."
			verb="Take keys"
		"test":
			title="One car. One van. One gate."
			detail="That wedding gave me an idea. Time to test it."
			verb="Run demo"
		"again":
			title="My first player"
			detail="He wants to play again. Tomorrow I’ll show the class."
			verb="Take keys"
	ui.panel(28,24,392,51,ui.CARD,14)
	ui.dot(Vector2(53,49),5,ui.MINT)
	ui.txt(70,55,label,16,ui.PAPER,true)
	ui.button(w-326,24,186,50,"Skip to car    Space","skip",4,16)
	ui.button(w-130,24,102,50,"Pause","pause",4,17)
	if remaining>0:
		var width=clampf(ui.font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+54,300.,w-76)
		ui.panel((w-width)/2,h-195,width,48,ui.OIL,18)
		ui.txt((w-width)/2,h-164,line,19,ui.PAPER,false,width,HORIZONTAL_ALIGNMENT_CENTER)
	ui.panel(28,h-128,650,101,ui.CARD,18)
	ui.txt(54,h-84,title,29,ui.AMBER,true)
	ui.txt(54,h-51,detail,18,ui.PAPER)
	if route:
		ui.panel(54,h-38,596,4,ui.SLATE,2)
		ui.panel(54,h-38,596*progress/end,4,ui.MINT,2)
	if ready:
		ui.button(w-302,h-109,274,73,verb+"     E","use",1,23)
	else:
		ui.button(w-532,h-109,74,73,"A","left",4,22)
		ui.button(w-448,h-109,74,73,"D","right",4,22)
		ui.button(w-364,h-109,136,73,"Back    S","brake",0,20)
		ui.button(w-218,h-109,190,73,"Walk    W","gas",2,22)
