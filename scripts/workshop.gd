extends RefCounted
## The open shop occupies one recessed storefront. Cars stop at the kerb.
const Kit=preload("res://scripts/forms.gd")
const LIFT=Vector2(-12.83,90.11)
const BENCH=Vector2(-14.85,93.54)
const ENTRY=Vector2(-10.19,91.)
const ITEMS=[Rect2(-16.45,87.31,4.92,2.23),Rect2(-17.82,89.82,1.24,5.76),Rect2(-16.6,94.46,4.2,1.34),Rect2(-11.22,93.81,1.37,1.81)]
var worker
var fob
var at=LIFT
var duty="busy"
var clock=12.
var visits=0
var phase=0.
var model=-1
var position
var approach
var via=false
var exchange=0.

func in_bay(q):
	return q.x< -8.65 and q.x> -19 and q.y>86.25 and q.y<96.05

func clear_at(q,r):
	if q.x< -17.57+r or q.y<86.74+r or q.y>95.72-r:
		return false
	for item in ITEMS:
		if item.grow(r).has_point(q):
			return false
	return true

func floor_at(q):
	return .185 if in_bay(q) and q.x< -8.92 else .004

func holds_keys():
	return duty in ["going","checking","report"]

func nearby(g,p):
	return g.services.present(g,0) and p.distance_to(at)<=1.72 and duty not in ["going","checking"]

func valid(g):
	return g.c.active==model and g.m.pos==position and g.services.present(g,0)

func arrive(g):
	if visits>0 or holds_keys():
		return
	visits=1
	clock=maxf(0.,12.-fmod(phase,23.))
	duty="busy" if clock>0 else "free"
	pose(g,0.)

func reset_job():
	if not holds_keys():
		return
	model=-1
	exchange=0.
	visits+=1
	duty="free" if visits%2==0 else "busy"
	clock=0. if duty=="free" else 12.
	at=BENCH if duty=="free" else LIFT
	worker.node.position=Vector3(at.x,floor_at(at),at.y)
	fob.visible=false

func title():
	match duty:
		"going": return "Ustad is walking to your car"
		"checking": return "Inspecting the car   /   %d s"%ceili(clock)
		"report": return "Collect your keys from Ustad"
	return "Gul Garage    /    Find Ustad Rashid"

func hint(p):
	match duty:
		"busy":
			if p.distance_to(at)<3.:
				return "Bas do minute, bhai. Pehle yeh gaari nipta loon.   %d s"%ceili(clock)
			return "Look by the lift. Ustad is finishing another job."
		"free": return "Walk up to the man in the blue cap and give him your keys."
		"going": return "Keys with Ustad. Follow him back to the bay."
		"checking": return "Stay nearby. He’ll explain what needs fixing."
	return "Talk to Rashid beside your car to review his inspection."

func verb():
	match duty:
		"report": return "Collect keys"
		"busy": return "Ask Ustad"
	return "Hand over keys"

func talk(g):
	if g.page!="chapter" or g.chapter.step!="street" or not nearby(g,g.chapter.walk.p):
		return
	var ch=g.chapter
	if duty=="busy":
		ch.line="Bhai, abhi haath laga hua hai. Zara ruk jao."
		ch.remaining=2.7
	elif duty=="free":
		position=g.m.pos
		model=g.c.active
		ch.walk.opening=false
		var half=g.m.SIZE[model]*.5
		var local=(ENTRY-position).rotated(-g.m.yaw)
		var hit=local.clamp(-half,half)
		approach=position+(hit+hit.direction_to(local)*.52).rotated(g.m.yaw)
		duty="going"
		exchange=1.
		ch.actor.handover=1.
		var reach=at-ch.walk.p
		ch.walk.face=atan2(reach.x,reach.y)
		via=true
		g.services.say(g,0,"ustaad")
		ch.line=g.c.display_name()+"   •   Ustad, yeh chaabi. Zara gaari dekh lein."
		ch.remaining=3.
	elif duty=="report" and valid(g):
		g.services.enter(g,false)

func tick(g,dt):
	phase+=dt
	if duty=="busy":
		clock=maxf(0.,clock-dt)
		if clock<=0:
			duty="free"
	elif duty=="going":
		var dest=ENTRY if via else approach
		if exchange>0.:
			exchange=maxf(0.,exchange-dt)
			pose(g,dt)
			return
		var next=at.move_toward(dest,dt*1.72)
		var player=g.chapter.walk.p
		if next.distance_to(player)<.54 and next.distance_to(player)<at.distance_to(player):
			var around=at.direction_to(player).orthogonal()
			if around.dot(dest-at)<0:
				around=-around
			var detour=at+around*dt*1.49
			if (not in_bay(detour) or clear_at(detour,.24)) and not g.map.overlap(g.map.box(detour,0,Vector2.ONE*.48),g.m.footprint()):
				at=detour
			if dest.distance_to(player)<.58:
				g.chapter.line="Rashid   •   Bhai, thori jagah de do."
				g.chapter.remaining=1.5
		else:
			at=next
		if at==dest:
			if via:
				via=false
			else:
				duty="checking"
				clock=4.5
	elif duty=="checking":
		clock-=dt
		if clock<=0:
			duty="report"
			g.chapter.remaining=3.
			g.chapter.line="Ustad Rashid   •   Boss, dekh liya. Chaabi le lo."
	pose(g,dt)

func pose(g,_dt):
	var direction=Vector2.UP if duty=="busy" else Vector2.RIGHT
	if exchange>0.:
		direction=at.direction_to(g.chapter.walk.p)
	elif duty=="going":
		direction=at.direction_to(ENTRY if via else approach)
	elif duty=="checking":
		direction=at.direction_to(position)
	elif duty!="busy" and g.chapter.step=="street":
		direction=at.direction_to(g.chapter.walk.p)
	var working=duty in ["checking","busy"]
	var swing=sin(phase*8.)
	worker.node.position=Vector3(at.x,floor_at(at),at.y)
	worker.node.rotation.y=atan2(direction.x,direction.y)
	worker.node.rotation.x=.23+.037*swing if working else 0.
	worker.node.position-=worker.node.transform.basis.z*(.19 if working else 0.)
	for i in 2:
		var stride=swing*(1 if i==0 else -1)
		worker.limbs[i*2].rotation.x=.4*stride if duty=="going" else (-.23 if working else 0.)
		worker.limbs[i*2+1].rotation.x=(-1.29+.2*stride if working else (-.34*stride if duty=="going" else -.17))
	if exchange>0.:
		worker.limbs[1].rotation.x=-1.32*sin(PI*exchange)
	fob.visible=holds_keys() and exchange<=.43

func build(g):
	var w=g.world
	worker=g.services.person(w,w,0,Vector3(at.x,.18,at.y),PI)
	worker.node.name="Rashid"
	var k=Kit.new(w,54.)
	fob=k.mesh_node(worker.limbs[1],k.rounded,Vector3(-.071,-.69,.048),Vector3(.065,.11,.042),"ffb44c")
	k.mesh_node(fob,k.rod,Vector3(0,-.81,0),Vector3(.32,.72,.45),"e2ecec")
	fob.visible=false
	var plaster=k.texture(preload("res://assets/surfaces/plaster.png"),3.1,"acb5ac")
	var steel=k.material("96aab2",.3,.73)
	var neon=k.material("d6ffff",.28,0.,2.1)
	for z in [86.59,95.85]:
		k.put(Vector3(-13.46,1.82,z),Vector3(9.03,3.65,.24),plaster)
		k.put(Vector3(-13.46,.71,z),Vector3(9.08,1.1,.26),"156564")
	k.put(Vector3(-13.45,.175,91.21),Vector3(8.88,.018,9.12),k.texture(preload("res://assets/surfaces/plaster.png"),2.8,"69615b"))
	for z in [89.87,92.55]:
		k.put(Vector3(-12.08,.188,z),Vector3(6.19,.006,.06),"dbad51")
	k.put(Vector3(-17.9,1.85,91.25),Vector3(.23,3.9,9.4),plaster)
	k.put(Vector3(-13.53,3.88,91.25),Vector3(9.1,.26,9.63),"485654")
	for x in [-11.,-15.4]:
		k.put(Vector3(x,3.59,91.25),Vector3(.16,.12,3.04),neon)
		k.lamp(Vector3(x,2.94,91.25),"d8ffef",5.,2.36)
	for j in 3:
		k.put(Vector3(-17.25,.55+.72*j,92.86),Vector3(1.21,.06,5.44),steel)
		for i in 8:
			k.put(Vector3(-17.2,.81+.72*j,90.57+i*.64),Vector3(.3,.47,.29),["b95536","d1a249","273d52"][(i+j)%3],k.rod)
			k.put(Vector3(-17.2,.85+.72*j,90.57+i*.64),Vector3(.31,.104,.3),"ebd9bd",k.rod)
	for i in 5:
		k.put(Vector3(-10.54,.315+.26*i,94.55),Vector3(.9,.258,.90),"141b20",k.rod)
		k.put(Vector3(-10.54,.315+.26*i,94.55),Vector3(.92,.06,.92),"282e32",k.rod)
	k.put(Vector3(-14.57,.73,95),Vector3(3.92,1.08,.86),"94392f",k.rounded)
	for i in 5:
		k.put(Vector3(-14.57,.4+i*.175,94.55),Vector3(3.67,.055,.04),steel)
	for i in 12:
		var x=-16.21+.30*i
		k.line(Vector3(x,1.51,95.68),Vector3(x,1.85+.05*(i%4),95.68),.045,steel)
		k.put(Vector3(x,1.85+.05*(i%4),95.68),Vector3(.114,.103,.05),steel,k.egg)
	var car=w.car(1)
	car.node.position=Vector3(-14,1.04,88.49)
	car.node.rotation.y=-PI*.5
	car.node.visible=true
	for x in [-15.38,-12.62]:
		k.put(Vector3(x,.54,88.49),Vector3(.42,.79,1.33),"bf562a")
		k.put(Vector3(x,.953,88.49),Vector3(.67,.16,2.03),steel)
	k.lamp(Vector3(-8.87,2.69,91.16),"ffe8ba",7.41,1.89)
	k.lamp(Vector3(-4.1,3.56,91.1),"d0deff",7.93,2.45)
	k.lamp(Vector3(-13.5,2.75,88.85),"ffcca1",4.1,1.3)
	k.flush()
