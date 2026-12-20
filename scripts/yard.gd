extends RefCounted
# The ground-floor parking room uses local coordinates, like the upstairs flat.
const ORIGIN=Vector3(-380,0,260)
const SLOTS=[-5.4,-1.8,0.,1.8,5.4]
var room
var fleet={}
var family=[]
var tray
var stage=""
var elapsed=0.

func parked(g):
	return g.c.stage=="idle" and g.crashes.player==null and g.m.speed==0. and g.walking<=0. and g.m.pos.distance_to(g.map.START)<4.3 and g.map.signed_parking(g.m.pos,g.m.yaw,g.m.SIZE[g.m.model])

func build(g):
	var w=g.world
	room=w.part(w,ORIGIN)
	w.piece(room,Vector3(0,-.1,0),Vector3(16,.2,14),"887d72")
	w.piece(room,Vector3(0,2.3,-5),Vector3(16,4.6,.2),"efe1c5")
	for s in [-1,1]:
		w.piece(room,Vector3(7.7*s,2.3,0),Vector3(.22,4.6,12),"c39476")
		w.piece(room,Vector3(s*6.2,2,5.75),Vector3(3.,4.,.18),"a46347")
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
			car.node.position=Vector3(SLOTS[id],0,-1.87)
			car.node.rotation.y=PI
			g.world.label3(car.node,g.m.TITLES[id],Vector3(0,2.01,0),PI,.26)
			g.world.web.prepare(car.node)
			fleet[id]=car
		fleet[id].finish.apply_damage(g.c.panels[id],g.world)
	for id in fleet:
		fleet[id].node.visible=g.c.owns(id)
	for i in 2:
		family[i].visible=stage in ["gift","sweets"] and (i==0 or stage=="sweets")
		family[i].position=Vector3(SLOTS[focus]+(1.04 if i==0 else -1.04),0,1.65 if i==0 else .17)
		family[i].rotation.y=-.53 if i==0 else .64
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
		var d=(q-Vector2(SLOTS[id],-1.87)).abs()
		if d.x<g.m.SIZE[id].x*.5+.26 and d.y<g.m.SIZE[id].y*.5+.26:
			return false
	return true

func nearest(g):
	var p=g.chapter.walk.p
	for id in g.c.titles:
		var gap=(p-Vector2(SLOTS[id],-1.87)).abs()-g.m.SIZE[id]*.5
		if gap.max(Vector2.ZERO).length()<1.84:
			return id
	return -1

func action(g,a):
	if a=="upstairs" and stage=="park":
		room.hide()
		g.chapter.begin(g,true)
		return
	if a!="use":
		return
	if stage=="gift" or stage=="sweets":
		if stage=="sweets" and elapsed<1.1:
			return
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
	room.hide()
	g.chapter.hide(g)
	g.spawn(id,g.map.START,PI*.5)
	if g.m.condition_percent()<100:
		g.custom=0
		g.refresh()
		g.notify("Gul Garage   •   Park and hand your keys to Ustad")
	else:
		g.notify("Driving   •   "+g.m.TITLES[id])

func tick(g,dt):
	elapsed+=dt
	var ch=g.chapter
	var walk=ch.walk
	var stride=0.
	if stage=="park":
		walk.yaw+=dt*2.2*(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)))
		var right=Input.is_key_pressed(KEY_D) or g.hud.pressed("right")
		var left=Input.is_key_pressed(KEY_A) or g.hud.pressed("left")
		var back=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or g.hud.pressed("brake")
		stride=walk.advance(g,Vector2(int(right)-int(left),int(back)-int(g.gas())).rotated(walk.yaw),dt)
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
	for b in [[0,-1,"W","gas"],[-1,0,"A","left"],[0,0,"S","brake"],[1,0,"D","right"]]:
		ui.button(109+b[0]*82,h-99+b[1]*79,76,72,b[2],b[3],4,23)
	var id=nearest(g)
	if id>=0:
		ui.button(w-399,h-102,368,65,"Drive "+g.m.TITLES[id]+"    E","use",1,20)
	else:
		ui.panel(w-431,h-102,400,66,ui.CARD,16)
		ui.txt(w-411,h-62,"Walk up to a car and press E to drive",18,ui.PAPER,true)
