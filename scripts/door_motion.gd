extends RefCounted
## All measurements are in the stationary car's local axes. Run the same
## keyframes backwards when exiting, including the latch and arm reach.
const DURATION=2.62
var elapsed=0.
var entering=false
var side=1.
var angle=0.
var outside=Vector3.ZERO
var facing=0.
var view=Vector3.ZERO
var active=false

func clear_angle(g,sign_side):
	var size=Vector2.ONE*.21
	var others=g.traffic.physical_boxes(g.m.pos,7.)
	if g.guest.visible:
		others.append(g.map.box(Vector2(g.guest.position.x,g.guest.position.z),0,Vector2.ONE*.9))
	var available=0.
	for j in range(0,13):
		var turn=j*.09
		for i in range(1,7):
			var p=Vector2(sign_side*(.81+sin(turn)*i*.181),-.87+cos(turn)*i*.181)
			var q=g.m.pos+p.rotated(g.m.yaw)
			if g.map.blocked(g.map.box(q,0,size),q,others):
				return available
		available=turn
	return available

func begin(g,getting_in):
	var ch=g.chapter
	var m=g.m
	if m.model!=0:
		if getting_in:
			ch.depart(g)
		return
	var root=g.cars[0].node
	outside=root.to_local(Vector3(ch.walk.p.x,0,ch.walk.p.y))
	side=signf(outside.x)
	angle=clear_angle(g,side)
	if angle<.54:
		ch.line="Not enough space to open this door. Try the other side."
		ch.remaining=3.
		return
	# Pick a shoulder view with an unobstructed line back to the sill.
	var focus=Vector3(.93*side,.92,0.)
	var best=-1.
	for offset in [Vector3(2.76*side,.79,2.23),Vector3(2.69*side,.94,1.12),Vector3(1.28*side,1.1,2.94),Vector3(.73*side,1.21,2.87),Vector3(2.63*side,1.14,-1.31)]:
		for j in range(1,23):
			var spot=focus+offset*(j/22.)
			var point=g.m.pos+Vector2(spot.x,spot.z).rotated(m.yaw)
			if g.map.blocked(g.map.box(point,0,Vector2.ONE*.28),point):
				break
			var score=spot.distance_to(focus)+minf(absf(spot.x)*.23,.68)
			if score>best:
				view=spot
				best=score
	if best<1.:
		view=Vector3(side*1.55,2.27,1.95)
	entering=getting_in
	elapsed=0.
	facing=ch.walk.face+m.yaw
	active=true
	ch.step="door"
	ch.remaining=0.
	g.hud.held.clear()
	tick(g,0.)

func reset(g):
	active=false
	for hinge in g.cars[0].hinges:
		hinge.rotation.y=0.

# Two-link arm solve. The palm ends at the moving handle while the elbow
# bends down and away from the body, with reach limited by arm length.
func grasp(actor,target,weight):
	var index=0 if side>0 else 1
	var upper=actor.shoulders[index]
	var lower=actor.elbows[index]
	var start=upper.global_position
	var axis=start.direction_to(target)
	var length=clampf(start.distance_to(target),.115,.61)
	var pole=(Vector3.DOWN+actor.body.global_basis.x*(index*2-1)*.45).slide(axis).normalized()
	var elbow=start+axis*length*.50+pole*sqrt(maxf(.0001,.307*.307-length*length*.25))
	var old=upper.global_basis
	var solve=Basis(Quaternion(-old.y, start.direction_to(elbow)))*old
	var forearm=solve*lower.basis
	var distal=Basis(Quaternion(-forearm.y,elbow.direction_to(start+axis*length)))*forearm
	upper.global_basis=old.slerp(solve,weight)
	lower.basis=lower.basis.slerp(solve.inverse()*distal,weight)

func tick(g,dt):
	var ch=g.chapter
	elapsed+=dt
	var t=clampf(elapsed/DURATION,0.,1.)
	if not entering:
		t=1.-t
	var reach=smoothstep(.0,.19,t)*(1.-smoothstep(.36,.52,t))
	var opened=smoothstep(.17,.396,t)*(1.-smoothstep(.801,.981,t))
	var sit=smoothstep(.425,.694,t)
	var tuck=smoothstep(.58,.80,t)
	var cross=smoothstep(.642,.82,t)
	var approach=smoothstep(0.,.18,t)
	var car=g.cars[0]
	var actor=ch.actor
	var hinge=car.hinges[1 if side>0 else 0]
	hinge.rotation.y=side*angle*opened
	var stand=Vector3(1.237*side,0,.338)
	var at=outside.lerp(stand,approach)
	at+=Vector3(side*.182,0,.074)*sin(PI*smoothstep(.169,.45,t))
	at=at.lerp(Vector3(.979*side,0.,.025),smoothstep(.35,.524,t))
	at=at.lerp(Vector3(.49*side,-.255,.202),sit)
	at=at.lerp(Vector3(.36,-.255,.21),cross)
	var turn=lerp_angle(facing,-side*PI*.58,approach)
	turn=lerp_angle(turn,side*PI*.61,smoothstep(.37,.53,t))
	turn=lerp_angle(turn,PI,tuck)
	actor.body.visible=true
	actor.body.global_transform=car.shell.global_transform*Transform3D(Basis(Vector3.UP,turn),at)
	actor.animate("idle",0.,false)
	actor.pack.visible=t<.405
	actor.shadow.visible=t<.475
	var bend=sin(smoothstep(.35,.77,t)*PI)
	actor.spine.rotation.x=.024+.44*bend+.319*reach-.094*tuck
	actor.spine.position.y=.925-.103*bend
	actor.neck.rotation.x=.18*bend
	actor.neck.rotation.y=-side*.36*reach
	for i in 2:
		var lead=(i==1)==(side>0)
		var leg=smoothstep(.43 if lead else .533,.68 if lead else .786,t)
		actor.hips[i].rotation=Vector3(-1.46*leg-.37*bend,side*.38*bend*(1 if lead else -1),0)
		actor.knees[i].rotation.x=.07+leg*1.17+.395*bend
		actor.shoes[i].rotation.x=.2*leg
		var hand=reach if not lead else smoothstep(.68,.81,t)*(1.-smoothstep(.95,1.,t))
		actor.shoulders[i].rotation=Vector3(-.42*tuck-.89*hand-.32*bend,0,(i*2-1)*(.075+.65*hand))
		actor.elbows[i].rotation=Vector3(-.14-.97*tuck-.34*hand,0,-.37*(2*i-1)*tuck)
	var pull=smoothstep(.698,.801,t)*(1.-smoothstep(.955,1.,t))
	var grip=Vector3(-.137*side,.735,.63) if t>.6 else Vector3(.059*side,.84,.953)
	grasp(actor,hinge.to_global(grip),maxf(pull,reach))
	var target=Vector3(side*(.97-.39*sit),.908,.05)
	ch.lens(g,car.node.to_global(view),car.node.to_global(target),clampf(125./view.distance_to(target),41.,72.))
	if elapsed>=DURATION:
		reset(g)
		if g.home.options.sound:
			g.sound.click.play()
		if entering:
			ch.depart(g)
		else:
			ch.step="street"
			ch.walk.tick(g,0.)
