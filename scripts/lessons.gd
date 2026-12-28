extends RefCounted
## A separate driving range. The career vehicle, fare and world stay frozen.
const Kit=preload("res://scripts/forms.gd")
const Voice=preload("res://scripts/voices.gd")
const TITLES=["Start & stop","Reverse parking","Zebra crossing","School zone","Traffic lights","Heavy traffic"]
const RULES=[
	["Fasten your belt and check the mirrors.","Keep left. Speed adds stopping distance."],
	["Check behind and both blind spots.","Reverse slowly. Stop if anyone steps behind you."],
	["A zebra crossing gives people a safe path.","Stop before the stripes. Wait until everyone is clear."],
	["Stay at or below 20 km/h the whole way.","Tap the accelerator. Coast, then brake into the bay."],
	["Stop behind the line on red. Hold still.","On green, check the junction and drive across."],
	["Give the dumper room to roll back.","Stop in the bay with a clear gap to the truck."]]
const ORIGIN=Vector3(-550,0,0)
var motor=preload("res://scripts/motor.gd").new()
var phase=""
var index=0
var yard
var hatch
var stop_zone
var zebra
var walker
var student=preload("res://scripts/student.gd").new()
var coach
var return_to=""
var previous
var old_fov
var walk_time=0.
var settled=0.
var message=""
var cue=""
var remaining=0.
var prompted=false
var boards=[]
var limit_sign
var lights
var red
var green
var lorry
var tipper
const BAYS=[-17.,10.,-16.8,-17.,-16.8,-17.]
const Haulers=preload("res://scripts/haulers.gd")

func mark(world,car,id,passed):
	if id>1:
		return
	var pair=world.part(car.shell)
	pair.name="Learner"
	var kit=Kit.new(pair)
	for side in [-1,1]:
		var pos=Vector3(-.344,.559 if side<0 else .677,side*([1.92,2.291][id]))
		kit.place(pos,PI if side<0 else 0.)
		kit.put(Vector3.ZERO,Vector3(.307,.307,.02),"fffefa",kit.rounded)
		kit.put(Vector3(-.057,0,.015),Vector3(.053,.219,.011),"e00019")
		kit.put(Vector3(.009,-.085,.015),Vector3(.175,.05,.011),"e00019")
	kit.flush()
	boards.append(pair)
	pair.visible=passed<TITLES.size()

func build(g):
	var w=g.world
	yard=w.part(w,ORIGIN)
	hatch=w.car(0)
	hatch.node.reparent(yard,false)
	mark(w,hatch,0,g.home.lessons)
	var k=Kit.new(yard)
	k.put(Vector3(0,-.15,0),Vector3(135,.28,160),"b89970")
	k.put(Vector3(2,-.06,-9),Vector3(10,.12,78),"50565c")
	for j in range(-9,16):
		k.put(Vector3(2,.008,-3*j),Vector3(.12,.012,1.65),"f8dd82")
	for side in [-1,1]:
		for j in range(-30,48):
			k.put(Vector3(2+side*5,.09,-j),Vector3(.3,.18,1),"e2dac5" if j%2 else "232934")
		for j in range(-5,9):
			var x=2+side*10
			var z=-j*6.
			var height=4.56+1.27*cos(j*7.7+side)
			k.put(Vector3(x,height*.5,z),Vector3(.34,height,.34),"81553b",k.rod)
			var crown=Vector3(x,height,z)
			for leaf in 9:
				var a=leaf*2.4+j
				var axis=Vector3(sin(a),0,cos(a))
				var green=["447951","267357","628649","295640"][leaf%4]
				k.put(crown+axis*.83+Vector3.UP*.37,Vector3(.71,.16,2.24),green,k.egg,Vector3(-.4,a,0))
				k.put(crown+axis*2.11+Vector3.UP*.18,Vector3(.61,.13,1.78),green,k.egg,Vector3(.66,a,0))
			var veranda=Vector3(x+side*3.39,0,z)
			k.put(veranda+Vector3.UP*2.59,Vector3(1.49,.125,5.72),"e0c497")
			k.put(veranda+Vector3.UP*1.22,Vector3(.18,2.44,3.44),["584036","644f4a","3a544e"][posmod(j,3)])
			for slat in 9:
				k.put(veranda+Vector3(0,.14+.26*slat,0),Vector3(.2,.052,3.46),"8e8174")
			for bar in range(-3,4):
				k.put(veranda+Vector3(0,3.77,bar*.351),Vector3(.27,1.45,.041),"22212b")
			k.put(Vector3(2+side*8.,.014,z),Vector3(5.94,.14,6.),"a69981")
			k.put(Vector3(x+side*8,3,z),Vector3(9,6+(j%3)*1.5,5.8),["d7ae85","aa8975","bca580"][posmod(j,3)])
			k.put(Vector3(x+side*3.42,3.77,z),Vector3(.18,1.4,2.7),"394b54")
	k.put(Vector3(0,1.5,-48),Vector3(82,3,1),"b78961")
	k.put(Vector3(0,1.5,30),Vector3(82,3,1),"b78961")
	for end in [-1,1]:
		var at=Vector3(2,3,-44 if end==1 else 25)
		k.put(at,Vector3(10,1.6,.12),"0b5258")
		for x in [-4,4]:
			k.put(at+Vector3(x,-1.7,0),Vector3(.12,3,.12),"c1ced1")
		w.label3(yard,"KARACHI   /   DRIVING SCHOOL",at+Vector3(0,0,end*.08),0 if end==1 else PI,.51)
	k.flush()
	stop_zone=w.part(yard)
	k=Kit.new(stop_zone)
	k.put(Vector3(0,.007,0),Vector3(3.61,.01,8.),"287268")
	for side in [-1,1]:
		k.put(Vector3(1.8*side,.02,0),Vector3(.12,.012,8.),"99ffdc")
		k.put(Vector3(0,.02,side*4.),Vector3(3.72,.012,.12),"99ffdc")
		for z in [-4.,0.,4.]:
			var foot=Vector3(2.11*side,0,z)
			k.put(foot+Vector3.UP*.036,Vector3(.42,.07,.42),"282830")
			for j in 5:
				var d=.32-.058*j
				k.put(foot+Vector3.UP*(.103+.1*j),Vector3(d,.11,d),"fff4cf" if j==2 else "ff6325",k.rod)
	k.flush()
	zebra=w.part(yard,Vector3(0,0,-23.))
	k=Kit.new(zebra)
	for j in range(-3,9):
		k.put(Vector3(j*.8,.015,0),Vector3(.49,.02,3.),"fbf3e3")
	k.put(Vector3(2,.02,2.03),Vector3(9.6,.017,.28),"ffffff")
	k.put(Vector3(-3.4,1.36,-.135),Vector3(.09,2.7,.09),"35343a")
	k.put(Vector3(-3.4,2.44,-.08),Vector3(1.48,.91,.05),"ba3023",k.rounded)
	w.label3(zebra,"STOP",Vector3(-3.4,2.44,-.042),0,.39)
	k.flush()
	walker=w.human("9e4064")
	walker.reparent(zebra,false)
	walker.rotation.y=PI*.5
	coach=w.human("996939")
	coach.reparent(yard,false)
	coach.position=Vector3(-1.95,0,.31)
	coach.rotation.y=-2.64
	student.build(hatch.shell)
	student.body.position=Vector3(.36,-.255,.21)
	student.body.rotation.y=PI
	student.animate("drive",0.)
	build_exercises(w)
	w.web.prepare(yard)

func build_exercises(w):
	limit_sign=w.part(yard,Vector3(-3.53,0,-13.))
	var k=Kit.new(limit_sign)
	k.put(Vector3(0,1.35,0),Vector3(.1,2.7,.1),"424852")
	k.put(Vector3(0,2.55,0),Vector3(1.33,1.33,.08),"c63529",k.rounded)
	k.put(Vector3(0,2.55,.05),Vector3(1.12,1.12,.04),"fff5e1",k.rounded)
	w.label3(limit_sign,"20",Vector3(0,2.55,.09),0,.5,"17243a")
	k.flush()
	lights=w.part(yard,Vector3(0,0,-21.))
	k=Kit.new(lights)
	k.put(Vector3(2,.024,0),Vector3(9.63,.02,.31),"ffffff")
	k.put(Vector3(-3.48,2.,0),Vector3(.13,4.,.13),"272f36")
	k.put(Vector3(-1.83,4.,0),Vector3(3.42,.14,.14),"272f36")
	k.put(Vector3(-.16,3.18,0),Vector3(.82,1.96,.29),"171f22",k.rounded)
	for j in 3:
		k.put(Vector3(-.16,3.79-j*.61,.15),Vector3(.53,.53,.07),"47474a",k.egg)
	k.flush()
	red=w.part(lights)
	green=w.part(lights)
	for lamp in [red,green]:
		k=Kit.new(lamp)
		k.put(Vector3(-.16,3.79 if lamp==red else 2.57,.18),Vector3(.54,.54,.1),"ff2e30" if lamp==red else "18ff8e",k.egg)
		k.flush()
	lorry=Haulers.build(w,0)
	tipper=Haulers.build(w,1)
	lorry.reparent(yard,false)
	tipper.reparent(yard,false)
	tipper.position=Vector3(0,0,-25.5)
	lorry.position=Vector3(4.38,0,-22.)

func enter(g):
	return_to=g.page # return without dropping an active fare
	previous=g.camera.transform
	old_fov=g.camera.fov
	g.m.cancel_pedal()
	g.hud.held.clear()
	g.sound.stop_voice()
	g.sound.bikes([],Vector2.ZERO,0.,false)
	g.page="school"
	if not yard:
		build(g)
	g.world.lighting(false)
	yard.show()
	index=g.home.lessons%TITLES.size()
	setup(g)

func setup(g):
	motor.set_pose(0,Vector2.ZERO)
	stop_zone.position.z=BAYS[index]
	limit_sign.visible=index==3
	lights.visible=index==4
	red.show()
	green.hide()
	lorry.visible=index in [3,5]
	tipper.visible=index==5
	zebra.visible=index==2
	walker.position=Vector3(-3.12,0,0)
	phase="brief"
	coach.show()
	walk_time=0.
	settled=0.
	prompted=false
	message=""
	speak(g,"learn"+str(index+1))
	render(g,0.)

func speak(g,key):
	cue=Voice.LINES[key][0]
	remaining=Voice.LINES[key][1].get_length()+.35
	if g.home.options.sound:
		g.sound.speak(key)

func pause(g):
	if phase=="drive":
		phase="paused"
		g.controls.reset()
		g.hud.held.clear()
		motor.cancel_pedal()
		g.sound.voice.stream_paused=true

func action(g,key):
	if key=="leave" or (key=="close" and phase!="drive"):
		g.sound.stop_voice()
		g.hud.held.clear()
		yard.hide()
		g.world.lighting(g.home.options.night)
		g.page=return_to
		g.camera.transform=previous
		g.camera.fov=old_fov
		phase=""
		return
	if key=="close":
		pause(g)
	if key=="again" or (key=="use" and phase=="retry"):
		setup(g)
	elif key=="use" and phase=="passed":
		if index==TITLES.size()-1:
			action(g,"leave")
			if not g.home.licensed():
				g.action("licence")
		else:
			index+=1
			setup(g)
	elif key=="use" and phase in ["brief","paused"]:
		g.sound.voice.stream_paused=false
		coach.hide()
		phase="drive"

func distance():
	return motor.pos.y if index==1 else -motor.pos.y

func fail_attempt(g,why):
	phase="retry"
	message=why
	speak(g,"learnagain")

func tick(g,dt,axis,gas,brake,hand):
	if phase!="drive":
		return
	motor.drive(dt,axis,gas,brake,hand)
	var d=distance()
	var target=absf(stop_zone.position.z)
	if absf(motor.pos.x)>1.28 or absf(motor.yaw)>.42:
		fail_attempt(g,"Stay inside the left lane and straighten the wheels.")
		return
	if d< -1.:
		fail_attempt(g,"Reverse into the bay." if index==1 else "Use drive to move forward.")
		return
	if index==3 and motor.speed*3.6>20.:
		fail_attempt(g,"Over 20 km/h. Tap the pedal, then coast.")
		return
	if index==4 and walk_time>0.:
		if walk_time<3.:
			if motor.speed!=0.:
				fail_attempt(g,"Still red. Hold your stop until the light turns green.")
				return
			walk_time+=dt
			if walk_time>=3.:
				red.hide()
				green.show()
				stop_zone.hide()
				speak(g,"learnclear")
		elif d>=29.:
			pass_lesson(g)
		return
	if index==2 and walk_time>0:
		if walk_time<5.:
			if motor.speed!=0.:
				fail_attempt(g,"Wait at the line until the whole crossing is clear.")
				return
			walk_time+=dt
			walker.position.x=lerpf(-3.12,7.4,minf(1.,walk_time/5.))
			var parts=g.world.joints(walker)
			for j in 4:
				parts[j].rotation.x=sin(walk_time*9.)*[.48,-.37,-.48,.37][j] if walk_time<5. else 0.
			if walk_time>=5.:
				speak(g,"learnclear")
				stop_zone.hide()
		elif d>=29.:
			pass_lesson(g)
		return
	if d>target+2.:
		var why={2:"Stop before the stripes.",4:"Red light. Stop behind the line.",5:"Too close to the dumper. Leave a bigger gap."}
		fail_attempt(g,why.get(index,"Brake earlier and stop inside the mint bay."))
		return
	if not prompted and d>=target-(3.7 if index in [1,3] else 7.2):
		prompted=true
		speak(g,"learnstop")
	var parked=absf(d-target)<=2. and absf(motor.pos.x)<=.82 and absf(motor.yaw)<.15
	settled=settled+dt if parked and motor.speed==0. else 0.
	if settled>=.47:
		if index in [2,4]:
			walk_time=.001
		else:
			pass_lesson(g)

func pass_lesson(g):
	phase="passed"
	if g.home.lessons==index:
		g.home.lessons+=1
		g.home.save()
	for pair in boards:
		pair.visible=g.home.lessons<TITLES.size()
	message="All six passed. Learner plates removed." if index==5 else "Good control. Next up  •  "+TITLES[index+1]
	speak(g,"learnpass")

func render(g,dt):
	if phase!="paused":
		remaining-=dt
	g.world.pose(hatch,motor,motor.braking)
	student.animate("drive",dt,g.home.options.motion)
	if phase=="brief" and g.home.options.motion:
		var arm=g.world.joints(coach)[1]
		arm.rotation.x=-.51+.11*sin(remaining*4.)
		arm.get_meta("elbow").rotation.x=-1.03+.19*sin(remaining*3.)
	var center=ORIGIN+hatch.node.position
	var end=-1. if index==1 else 1.
	if phase=="brief":
		stop_zone.show() # reset on replay
		g.camera.position=center+Vector3(-4.9,1.59,-4.24)
		g.camera.look_at(center+Vector3(-2.1,1.01,1.92))
	else:
		g.camera.position=center+Vector3(0,4.15,6.5*end)
		g.camera.look_at(center+Vector3(0,.56,-3.3*end))
	g.camera.fov=56. # wide enough to see both edges of the practice lane
	g.sound.mix(motor,phase=="drive","school",g.home.options.sound,true,dt)

func draw(u):
	var x=u.W*.5
	var y=u.H
	var count=u.g.home.lessons
	if phase=="drive":
		u.panel(23,22,533,102,u.CARD)
		u.txt(44,54,"0%d   /   %s"%[index+1,TITLES[index].to_upper()],17,u.MINT,true)
		var gap=absf(stop_zone.position.z)-distance()
		var cmd="Hold S / Down to reverse" if index==1 else "W / Up   •   Start straight. Tap A / D to adjust."
		if u.g.touch():
			cmd="Hold Brake to reverse" if index==1 else ["Tap arrows to adjust.","Drag the wheel to steer.","Hold level, then tilt gently."][u.g.home.options.steering]
		if index==3:
			cmd="Tap Go  •  Maximum 20 km/h" if u.g.touch() else "Tap W and coast  •  Maximum 20 km/h"
		if prompted:
			cmd="Roll a little farther into the bay" if motor.speed==0. and gap>2. else "Brake and stop in the mint bay"
			if gap<=2.:
				cmd="Hold Stop" if u.g.touch() else "Hold Space to stop"
		if absf(motor.pos.x)>.82 or absf(motor.yaw)>=.15:
			cmd="Straighten up inside the mint bay"
		if walk_time>0.:
			cmd="Wait for the pedestrian" if walk_time<5. else "Clear  •  Drive past the crossing"
			if index==4:
				cmd="Stay stopped until green" if red.visible else "Green  •  Check and drive ahead"
		u.txt(44,97,cmd,23,u.PAPER,true)
		u.panel(u.W-312,22,215,102,u.CARD)
		u.txt(u.W-294,54,"20 km/h MAX" if index==3 else ("TO BAY" if walk_time==0 else ("SIGNAL" if index==4 else "CROSSING")),15,u.MUTED,true)
		var status="%.1f m"%maxf(0.,gap) if gap>2. else "STOP"
		if walk_time>0:
			status="WAIT" if walk_time<(3. if index==4 else 5.) else "GO"
		u.txt(u.W-294,98,status,30,u.AMBER if status in ["WAIT","STOP"] else u.MINT,true)
		u.button(u.W-83,22,60,55,"II","close",4)
		u.panel(x-105,y-94,210,64,u.CARD)
		u.txt(x-83,y-53,"%s    %02d km/h"%["R" if motor.gear<0 else "D",roundi(absf(motor.speed)*3.6)],24,u.PAPER,true)
		if u.g.touch():
			u.pedals()
		else:
			u.panel(24,y-91,308,56,u.CARD)
			u.txt(44,y-56,"S   Brake / reverse     Space   Stop",16,u.PAPER,true)
		if remaining>0:
			# Leave the signal, pedestrian and truck artwork unobstructed.
			u.panel(23,132,533,46,u.CARD,15)
			u.txt(44,162,cue,17,u.AMBER,true,498)
		return
	var left=u.W-611
	var top=y*.5-258
	u.panel(left,top,573,516,u.CARD,24)
	left+=30
	u.txt(left,top+49,"KARACHI   /   DRIVING SCHOOL",16,u.MINT,true)
	u.txt(left+438,top+49,"%d / 6"%count,18,u.PAPER,true)
	for j in TITLES.size():
		u.panel(left+j*86,top+74,80,6,u.MINT if j<count else (u.AMBER if j==index else u.SLATE),3)
	u.txt(left,top+137,TITLES[index],34,u.PAPER,true)
	u.txt(left,top+176,"USTAD SALEEM    /    "+{"brief":"LESSON 0"+str(index+1),"retry":"TRY AGAIN","paused":"PAUSED","passed":"PASSED"}[phase],17,u.AMBER,true)
	var rules=RULES[index]
	u.txt(left,top+224,rules[0],18,u.PAPER,true)
	u.txt(left,top+254,rules[1],18,u.PAPER)
	u.panel(left,top+279,513,91,u.SLATE,12)
	var hint="Go forward. Stop inside the mint bay."
	if index==1:
		hint="Hold Brake to reverse. Park inside the mint bay."
	if index==2:
		hint="Stop in the bay. Move off only when clear."
	if index>=3:
		hint=["Stay under the limit and park in the bay.","Stop on red. Wait for green, then drive on.","Stop in the mint bay behind the dumper."][index-3]
	u.txt(left+15,top+314,message if message else hint,17,u.RED if phase=="retry" else u.MINT,true)
	u.txt(left+15,top+348,"Go   /   Brake & reverse   /   Stop" if u.g.touch() else "W   Drive      S   Brake & reverse      Space   Stop",17,u.PAPER)
	var label={"brief":"Start lesson","passed":("Finish" if u.g.home.licensed() else "Get licence") if index==5 else "Next lesson","retry":"Try again","paused":"Resume"}[phase]
	u.button(left,top+391,313,57,label+("" if u.g.touch() else "    E"),"use",1,20)
	u.button(left+325,top+391,188,57,"Leave school","leave",0,18)
	u.txt(left,top+487,"Pass six lessons to remove the L and get your licence." if count<6 else "Course complete   •   6 of 6 passed",16,u.MUTED,true)
	if phase=="brief":
		u.panel(28,y-101,583,65,u.CARD)
		u.txt(46,y-61,cue,18,u.AMBER,true)
