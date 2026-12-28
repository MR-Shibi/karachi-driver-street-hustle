extends RefCounted
# The ground-floor parking room uses local coordinates, like the upstairs flat.
const ORIGIN=Vector3(-380,0,260)
const SLOTS=[-5.4,-1.8,0.,1.8,5.4]
var room
var fleet={}
var family=[]
var tray
var stage=""
var pilot=preload("res://scripts/motor.gd").new()
var warning=0.
var manual=false
var inbound=false
var parking=false
var bay_index=0
const ZONE=5.65
var elapsed=0.

func parked(g):
	return g.c.stage=="idle" and g.crashes.player==null and g.m.speed==0. and g.walking<=0. and g.m.pos.distance_to(g.map.START)<4.3 and g.map.signed_parking(g.m.pos,g.m.yaw,g.m.SIZE[g.m.model])

func build(g):
	var w=g.world
	room=w.part(w,ORIGIN)
	w.piece(room,Vector3(0,-.1,0),Vector3(16,.2,18),"887d72")
	w.piece(room,Vector3(0,2.3,-5),Vector3(16,4.6,.2),"efe1c5")
	for s in [-1,1]:
		w.piece(room,Vector3(7.7*s,2.3,0),Vector3(.22,4.6,12),"c39476")
		w.piece(room,Vector3(s*4.,4.18,7.25),Vector3(8.,.6,.18),"a46347")
	for z in [4.45,6.85]:
		for j in 22:
			w.piece(room,Vector3(-7.18+j*.68,.016,z),Vector3(.60,.016,.14),"ffd078" if j%2 else "272d31")
	for pos in [-7.2,-3.6,0.,3.6,7.2]:
		w.piece(room,Vector3(pos,.011,3.41),Vector3(.049,.015,6.1),"dfc491")
	for z in [-3.7,-2.2,-.7,.8,2.3,3.8]:
		w.piece(room,Vector3(0,.002,z),Vector3(15.4,.003,.018),"635b57")
	for x in [-7.2,-3.6,0.,3.6,7.2]:
		w.piece(room,Vector3(x,.009,-1.84),Vector3(.072,.01,5.9),"ffe4a1")
		w.piece(room,Vector3(x,2,-4.76),Vector3(.16,4,.22),"855240")
	for id in g.c.STOCK:
		var x=SLOTS[id]
		w.piece(room,Vector3(x,.078,-4.01),Vector3(1.9,.16,.23),"c3a569")
		w.piece(room,Vector3(x,2.5,-4.82),Vector3(3.2,.8,.09),"174542")
		w.piece(room,Vector3(x,3.41,-4.7),Vector3(2.8,.075,.14),"fff4cc")
		w.label3(room,"0"+str(g.c.STOCK.find(id)+1),Vector3(x,2.5,-4.74),0,.43,"ffdb87")
	for i in 2:
		var person=w.human(["8d513a","ab4974"][i])
		person.reparent(room,false)
		family.append(person)
	tray=w.part(family[1],Vector3(0,.94,.38))
	w.piece(tray,Vector3.ZERO,Vector3(.43,.045,.34),"e2ab58")
	for i in 9:
		w.piece(tray,Vector3((i%3-1)*.121,.051,(floori(i/3.)-1)*.096),Vector3(.1,.078,.081),["ffb221","fff1c1","ed792e"][i%3],Vector3.ZERO,w.tube)
	w.web.prepare(room)

func enter(g):
	if not parked(g) or g.services.work.holds_keys():
		return
	if not room:
		build(g)
	var ch=g.chapter
	ch.hide(g)
	ch.prepare(g)
	ch.step="yard"
	g.page="chapter"
	ch.actor.body.show()
	room.show()
	manual=false
	g.c.last_place=10
	g.c.intro_seen=true
	g.c.save()
	g.clear_gps()
	stage="gift" if g.c.gift else ("sweets" if g.c.celebrate>0 else "park")
	elapsed=0.
	var focus=0 if stage=="gift" else (g.c.celebrate if stage=="sweets" else g.c.active)
	ch.walk.place(Vector2(SLOTS[focus],3.12),0.,false)
	for id in g.c.titles:
		if not fleet.has(id):
			var car=g.world.car(id)
			car.node.reparent(room,false)
			car.node.position=Vector3(SLOTS[id],0,-1.52)
			car.node.rotation.y=PI
			car.badge=g.world.label3(car.node,g.m.TITLES[id],Vector3(0,2.01,0),PI,.26)
			g.world.web.prepare(car.node)
			fleet[id]=car
		var pose=g.c.spaces.get(str(id),[0.,-1.52,PI])
		fleet[id].node.position=Vector3(SLOTS[id]+pose[0],0,pose[1])
		fleet[id].node.rotation.y=-pose[2]
		fleet[id].finish.apply_damage(g.c.panels[id],g.world)
	for id in fleet:
		fleet[id].node.visible=g.c.owns(id)
		fleet[id].badge.show()
	for i in 2:
		family[i].visible=stage in ["gift","sweets"] and (i==0 or stage=="sweets")
		family[i].position=Vector3(SLOTS[focus]+(1.04 if i==0 else -1.04),0,1.65 if i==0 else .17)
		family[i].rotation.y=-.53 if i==0 else .64
	if not g.c.gift and not g.c.inside:
		drive(g,g.c.active,true)
		return
	tray.visible=stage=="sweets"
	if stage=="gift":
		ch.speak(g,"abbu")
	elif stage=="sweets":
		ch.speak(g,"mithai")
	tick(g,0.)

func clear_at(g,q):
	if absf(q.x)>7.3 or q.y< -4.5 or q.y>4.8:
		return false
	for id in g.c.titles:
		var car=fleet[id].node
		var d=(q-Vector2(car.position.x,car.position.z)).rotated(car.rotation.y).abs()
		if d.x<g.m.SIZE[id].x*.5+.26 and d.y<g.m.SIZE[id].y*.5+.26:
			return false
	return true

func nearest(g):
	var p=g.chapter.walk.p
	for id in g.c.titles:
		var node=fleet[id].node
		var gap=(p-Vector2(node.position.x,node.position.z)).rotated(node.rotation.y).abs()-g.m.SIZE[id]*.5
		if gap.max(Vector2.ZERO).length()<1.84:
			return id
	return -1

func action(g,a):
	if manual:
		if a=="use" and ready_to_leave():
			var id=bay_index
			manual=false
			g.c.inside=false
			g.c.save()
			room.hide()
			g.chapter.hide(g)
			g.spawn(id,g.map.START,PI*.5)
			if g.m.condition_percent()<100:
				g.custom=0
				g.refresh()
				g.notify("Gul Garage   •   Park and hand your keys to Ustad")
			else:
				g.notify("Driving   •   "+g.m.TITLES[id])
		elif a=="use" and in_slot(g):
			manual=false
			g.c.spaces[str(bay_index)]=[pilot.pos.x-SLOTS[bay_index],pilot.pos.y,pilot.yaw]
			g.c.inside=true
			g.c.save()
			enter(g)
		return
	if a=="upstairs" and stage=="park":
		room.hide()
		g.chapter.begin(g,true)
		return
	if a!="use":
		return
	if stage=="gift" or stage=="sweets":
		if stage=="sweets" and elapsed<1.1:
			return
		g.c.inside=true
		g.c.gift=false
		g.c.celebrate=-1
		g.c.save()
		stage="park"
		for p in family:
			p.hide()
		return
	var id=nearest(g)
	if id<0 or not parked(g) or not g.c.switch_car(id):
		return
	drive(g,id,false)

func drive(g,id,arriving):
	bay_index=id
	manual=true
	inbound=arriving
	stage="drive"
	parking=false
	warning=0.
	g.hud.held.clear()
	g.chapter.actor.body.hide()
	tray.hide()
	for who in family:
		who.hide()
	fleet[id].badge.hide()
	var n=fleet[id].node
	var spot=Vector2(SLOTS[id],ZONE) if arriving else Vector2(n.position.x,n.position.z)
	pilot.set_pose(id,spot,0. if arriving else -n.rotation.y)
	pilot.damage=g.c.panels[id]
	display(g,0.)

func in_slot(g):
	if pilot.speed!=0 or absf(pilot.pos.x-SLOTS[bay_index])>.65 or absf(sin(pilot.yaw))>=.2 or pilot.pos.y< -2.5 or pilot.pos.y>-.86:
		return false
	for p in pilot.footprint():
		if absf(p.x-SLOTS[bay_index])>1.67 or p.y< -4.08 or p.y>1.11:
			return false
	return true

func ready_to_leave():
	return manual and pilot.speed==0. and absf(pilot.pos.y-ZONE)<1.14 and absf(sin(pilot.yaw))<.3 and (not inbound or parking)

func physics(g,dt,turn,gas,brake,hand):
	if not manual or g.chapter.paused:
		return
	var old=pilot.pos
	var angle=pilot.yaw
	pilot.drive(dt,turn,gas,brake,hand)
	pilot.speed=clampf(pilot.speed,-2.7,2.7)
	var poly=pilot.footprint()
	var hit=false
	for p in poly:
		if absf(p.x)>7.53 or p.y< -4.08 or p.y>8.92:
			hit=true
	for id in g.c.titles:
		if id!=bay_index:
			var n=fleet[id].node
			if g.map.overlap(poly,g.map.box(Vector2(n.position.x,n.position.z),-n.rotation.y,g.m.SIZE[id])):
				hit=true
	if hit:
		pilot.pos=old
		pilot.yaw=angle
		pilot.speed=0.
		warning=1.1
	if pilot.pos.y<3.8:
		parking=true

func display(g,dt):
	warning=maxf(0.,warning-dt)
	var n=fleet[bay_index]
	g.world.pose(n,pilot,pilot.braking)
	var look=ORIGIN+Vector3(pilot.pos.x*.86,.2,clampf(pilot.pos.y*.61+.81,-1.7,4.8))
	g.chapter.lens(g,look+Vector3(0,8.9,2.65),look,61.)

func tick(g,dt):
	if manual:
		display(g,dt)
		return
	elapsed+=dt
	var ch=g.chapter
	var walk=ch.walk
	var stride=0.
	if stage=="park":
		walk.yaw+=dt*2.2*(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)))
		var right=Input.is_key_pressed(KEY_D) or g.hud.pressed("right")
		var left=Input.is_key_pressed(KEY_A) or g.hud.pressed("left")
		var back=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or g.hud.pressed("brake")
		stride=walk.advance(g,(g.controls.walking(g.hud)+Vector2(int(right)-int(left),int(back)-int(g.gas()))).rotated(walk.yaw),dt)
	elif stage=="sweets":
		family[1].position.z=lerpf(.17,1.99,smoothstep(0.,1.1,elapsed))
		var limbs=g.world.joints(family[1])
		for j in 4:
			if j%2:
				limbs[j].get_meta("elbow").rotation.x=-.91
				limbs[j].rotation.z=.24 if j==1 else -.24
			limbs[j].rotation.x=(sin(elapsed*9.)*.39*(1 if j==0 else -1) if elapsed<1.1 else 0.) if j%2==0 else -.34
	var pos=ORIGIN+Vector3(walk.p.x,0,walk.p.y)
	ch.actor.body.position=pos
	ch.actor.body.rotation=Vector3(0,walk.face,0)
	ch.actor.animate("walk" if stride>.001 else "idle",dt,g.home.options.motion,stride)
	var ahead=Vector3(sin(walk.yaw),0,-cos(walk.yaw))
	var eye=pos-ahead*3.3+Vector3.UP*2.67
	eye.x=clampf(eye.x,ORIGIN.x-7.4,ORIGIN.x+7.4)
	eye.z=clampf(eye.z,ORIGIN.z-4.62,ORIGIN.z+5.46)
	ch.lens(g,eye,pos+ahead*1.83+Vector3.UP*.88,64)

func draw(ui):
	var g=ui.g
	var h=ui.H
	var w=ui.W
	if manual:
		var out=ready_to_leave()
		var into=in_slot(g)
		var forward=(cos(pilot.yaw)<0.)!=inbound
		var verb="W  /  Go" if forward else "Hold S  /  Reverse"
		if g.touch():
			verb="Go" if forward else "Hold Brake to reverse"
		ui.panel(24,21,585,104,ui.CARD)
		ui.txt(45,55,"HOME   /   BAY 0%d     •     %s"%[g.c.STOCK.find(bay_index)+1,g.m.TITLES[bay_index]],21,ui.MINT,true)
		ui.txt(45,82,verb+(" to your bay" if inbound else " to the striped gate"),19,ui.PAPER,true)
		ui.txt(45,107,"Stop in the marked area, then tap to confirm." if g.touch() else "A / D   Steer      •      Space   Stop      •      E   Confirm",16,ui.MUTED)
		ui.button(w-147,23,121,54,"Pause","pause")
		ui.panel(w-323,21,165,56,ui.CARD)
		ui.txt(w-308,57,"%s   %02d km/h"%["D" if pilot.gear>0 else "R",roundi(absf(pilot.speed)*3.6)],20,ui.AMBER,true)
		ui.pedals()
		if out or into:
			ui.button(w*.5-155,h-230,310,58,"Leave through gate    E" if out else ("Park & step out    E" if inbound else "Step back out    E"),"use",1 if out else 2)
		else:
			ui.panel(w*.5-208,h-227,416,46,ui.CARD)
			ui.txt(w*.5-201,h-197,"Blocked   •   Change direction" if warning>0 else ("Stop between the bay lines" if inbound else "Stop on the yellow stripes"),18,ui.AMBER if warning>0 else ui.PAPER,true,402,HORIZONTAL_ALIGNMENT_CENTER)
		return
	ui.panel(25,22,436,70+g.c.titles.size()*29,ui.CARD,16)
	ui.txt(44,59,"HOME    /    Inside the gate",23,ui.MINT,true)
	for i in g.c.titles.size():
		var id=g.c.titles[i]
		ui.txt(45,94+i*29,"0%d     %s     •     %d%% condition"%[g.c.STOCK.find(id)+1,g.m.TITLES[id],100-mini(100,g.c.panels[id].reduce(func(a,b):return a+b,0))],17,ui.PAPER)
	ui.button(w-130,24,102,50,"Pause","pause",4,17)
	if stage!="park":
		ui.panel(w*.5-363,h-180,726,60,ui.CARD,15)
		ui.txt(w*.5-360,h-143,("Abbu     /     " if stage=="gift" else "Mama     /     ")+g.chapter.line,19,ui.PAPER,true,720,HORIZONTAL_ALIGNMENT_CENTER)
		if stage=="gift" or elapsed>=1.1:
			ui.button(w*.5-178,h-105,356,65,"Take the keys    E" if stage=="gift" else "Take mithai    E","use",1,21)
		return
	ui.button(w-308,24,161,50,"Go upstairs","upstairs",4,17)
	g.controls.draw_walk(ui)
	var id=nearest(g)
	if id>=0:
		ui.button(w-399,h-102,368,65,"Drive "+g.m.TITLES[id]+"    E","use",1,20)
	else:
		ui.panel(w-431,h-102,400,66,ui.CARD,16)
		ui.txt(w-411,h-62,"Walk up to a car and tap Drive" if g.touch() else "Walk up to a car and press E to drive",18,ui.PAPER,true)
