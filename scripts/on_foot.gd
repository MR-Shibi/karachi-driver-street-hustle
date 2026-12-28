extends RefCounted
## World X/Z in the district, local X/Z upstairs. View heading is independent of the body.
const Flat=preload("res://scripts/apartment.gd")
const FEET=Vector2(.46,.46)
var p=Vector2.ZERO
var yaw=0.
var pitch=.17
var face=PI
var inside=false
var moving=false
var opening=false
var target=Vector2.ZERO

func place(at,heading,indoors):
	p=at
	yaw=heading
	face=PI-heading
	pitch=.17
	inside=indoors
	moving=false

func room_clear(q,r):
	if q.y>2.39-r or q.y< -12.71+r:
		return false
	if q.y> -2.1:
		if absf(q.x)>2.05-r:
			return false
		for item in [Rect2(-1.77,-1.87,1.26,2.95),Rect2(.55,-2.11,.10,1.08),Rect2(-2.1,-1.,.29,2.22)]:
			if item.grow(r).has_point(q):
				return false
	elif absf(q.x)>1.16-r or Rect2(.58,-4.88,.57,.58).grow(r).has_point(q) or (q.y> -3.84-r and q.x< -.98+r):
		return false
	if absf(q.y+2.1)<r+.081 and absf(q.x)>.59-r:
		return false
	if absf(q.y+6.68)<r+.06 and absf(q.x)>.6-r:
		return false
	return q.y> -6.95+r or (q.x>=-.651+r and q.x<=.91-r)

func clear_at(g,q,eye=false):
	if g.chapter.step=="yard":
		return g.yard.clear_at(g,q)
	if inside:
		return room_clear(q,.08 if eye else .235)
	var work=g.services.work
	if g.services.on_floor(q):
		if not g.services.floor_clear(q,.1 if eye else .235):
			return false
	elif work.in_bay(q):
		if not work.clear_at(q,.10 if eye else .235):
			return false
	elif g.map.blocked(g.map.box(q,0,Vector2.ONE*.19 if eye else FEET),q) and not g.world.market.accessible(q,.10 if eye else .235):
		return false
	if eye:
		return true
	var box=g.map.box(q,0,FEET)
	if g.map.overlap(box,g.m.footprint()) or (q.distance_squared_to(work.at)<.35 and q.distance_squared_to(work.at)<=p.distance_squared_to(work.at)):
		return false
	for rider in g.party.people:
		if rider.visible and q.distance_squared_to(g.party.location(rider))<.48:
			return false
	for other in g.traffic.physical_boxes(q,5.):
		if g.map.overlap(box,other):
			return false
	return true

func can_exit(g):
	return g.page=="" and g.m.model==g.c.active and g.c.stage in ["idle","pickup","drive"] and absf(g.m.speed)<.05 and g.walking<=0 and g.crashes.player==null and g.crashes.active.is_empty()

func leave(g):
	if not can_exit(g):
		g.notify("Stop safely and finish boarding before getting out.")
		return
	inside=false
	var garage=g.services.present(g,0)
	var across=Vector2.RIGHT.rotated(g.m.yaw)
	var forward=Vector2.UP.rotated(g.m.yaw)
	var edge=g.m.SIZE[g.m.model].x*.5
	var side=-1 if garage and across.x>0 else 1
	# At the bakery prefer the door facing the counter, subject to the
	# same clearance and pedestrian checks as every other exit.
	if g.services.present(g,2):
		side=1 if across.y<0. else -1
	if g.family_call.at_shop(g):
		side=1 if across.dot(g.world.market.milk_counter-g.m.pos)>=0. else -1
	for sign_side in [side,-side]:
		if g.m.model==0 and g.chapter.door.clear_angle(g,sign_side)<.54:
			continue
		for off in [.34,-.65,.82]:
			var door=g.m.pos+forward*off+across*sign_side*(edge+.54)
			if not clear_at(g,door) or not clear_at(g,door-across*sign_side*.18):
				continue
			g.m.speed=0.
			g.brake_light=false
			g.world.pose(g.cars[g.m.model],g.m,false,false)
			g.chapter.prepare(g)
			g.chapter.actor.body.visible=true
			g.chapter.step="street"
			g.chapter.remaining=0.
			g.page="chapter"
			g.hud.held.clear()
			opening=false
			place(door,-PI*.5 if garage else ((g.world.market.milk_counter-door).angle()+PI*.5 if g.family_call.at_shop(g) else g.m.yaw),false)
			if g.services.present(g,2):
				yaw=0.
			if garage:
				g.services.work.arrive(g)
			g.chapter.door.begin(g,false)
			g.chapter.tick(g,0.)
			return
	g.notify("Both doors are blocked. Move a little and try again.")

func by_door(g):
	var local=(p-g.m.pos).rotated(-g.m.yaw)
	var w=g.m.SIZE[g.m.model].x*.5
	return absf(local.y)<=1.18 and absf(local.x)>=w and absf(local.x)<w+1.36

func at_home(g):
	return g.c.stage=="idle" and p.distance_to(g.map.LANDING)<1.26 and not g.services.work.holds_keys()

func verb(g):
	if inside:
		return "Step outside" if p.y<=-11.86 else ""
	var work=g.services.work
	if g.services.can_shop(g):
		return "Talk to Imran"
	if work.nearby(g,p):
		return work.verb()
	if by_door(g) and not work.holds_keys():
		return "Get in"
	if at_home(g):
		return "Give milk to Mama" if g.c.errand==2 else ("My cars at home" if g.yard.parked(g) and not opening else "Go upstairs")
	var shop=g.chapter.retail.nearby(g)
	if not shop.is_empty():
		return "Ask for milk" if shop.kind==g.c.MILK else "Talk to shopkeeper"
	return ""

func use(g):
	var ch=g.chapter
	var action=verb(g)
	match action:
		"Talk to Imran": g.services.enter(g,true)
		"My cars at home": g.yard.enter(g)
		"Step outside":
			if g.c.gift or (g.c.celebrate>0 and g.yard.parked(g)):
				g.yard.enter(g)
				return
			# Avoid materialising in a car, parked across the gate.
			for d in [0.,.69,-.69,1.35,-1.35,2.,-2.,3.,-3.]:
				var pos=g.map.LANDING+Vector2(0,d)
				inside=false
				if clear_at(g,pos):
					place(pos,0.,false)
					ch.flat.room.visible=false
					ch.step="street"
					ch.speak(g,"chai")
					g.hud.held.clear()
					return
				inside=true
			ch.line="The lane is blocked. Try the gate again."
			ch.remaining=2.
		"Get in": ch.door.begin(g,true)
		"Go upstairs","Give milk to Mama": ch.begin(g,true)
		"Ask for milk","Talk to shopkeeper": ch.retail.begin(g)
		"":
			ch.line="Move closer to the gate." if inside else "Walk up to the counter, your car or the mechanic."
			ch.remaining=2.
		_: g.services.work.talk(g)

func look(delta):
	yaw=wrapf(yaw+delta.x*.005,-PI,PI)
	pitch=clampf(pitch+delta.y*.003,-.34,.67)

func advance(g,dir,dt):
	var before=p
	var displacement=dir.limit_length()*dt*((1.63 if p.y< -6.65 else 2.05) if inside else 2.08)
	var count=maxi(1,ceili(displacement.length()/.072))
	for i in count:
		for offset in [Vector2(displacement.x/count,0),Vector2(0,displacement.y/count)]:
			if offset!=Vector2.ZERO and clear_at(g,p+offset):
				p+=offset
	var distance=p.distance_to(before)
	moving=distance>.00001
	if moving:
		face=lerp_angle(face,atan2(p.x-before.x,p.y-before.y),1.-exp(-dt*17.))
	return distance

func tick(g,dt):
	var ch=g.chapter
	var hud=g.hud
	var left=Input.is_key_pressed(KEY_A) or hud.pressed("left")
	var right=Input.is_key_pressed(KEY_D) or hud.pressed("right")
	var back=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or hud.pressed("brake")
	yaw+=dt*2.2*(int(Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_LEFT)))
	var dir=(g.controls.walking(g.hud)+Vector2(int(right)-int(left),int(back)-int(g.gas()))).rotated(yaw)
	var distance=advance(g,dir,dt)
	ch.progress=.58-p.y if inside else p.distance_to(g.m.pos)
	if not inside and dt>0:
		var reserve=[g.map.box(g.services.work.at,0,FEET)]
		reserve.append_array(g.party.extra)
		if g.guest.visible:
			reserve.append(g.map.box(Vector2(g.guest.position.x,g.guest.position.z),0,Vector2.ONE*.84))
		for i in ceili(dt/.025):
			g.traffic.advance(dt/ceili(dt/.025),g.m,g.map.box(p,0,FEET),reserve)
		g.services.work.tick(g,dt)
	var base=ch.flat.room.position if inside else Vector3.ZERO
	var height=Flat.floor_height(p.y) if inside else g.services.work.floor_at(p)
	if not inside and (g.world.market.accessible(p,.18) or g.services.on_floor(p)):
		height=.209
	var at=base+Vector3(p.x,height,p.y)
	ch.actor.body.position=at
	ch.actor.body.rotation=Vector3(0,face,0)
	ch.actor.animate("walk" if moving else "idle",dt,g.home.options.motion,distance)
	ch.retail.carry(g)
	var forward=Vector2.UP.rotated(yaw)
	var boom=1.85 if inside else (2.51 if g.services.work.in_bay(p) else 3.38)
	var reach=.0
	while reach<boom and clear_at(g,p-forward*(reach+.135),true):
		reach+=.135
	var direction=Vector3(forward.x,0,forward.y)
	var down=pitch+(.45 if inside and p.y< -6.5 and p.y> -11.66 and forward.y<-.35 else 0.)
	var eye=at-direction*reach+Vector3.UP*(1.61+reach*.162)
	if not inside and p.distance_squared_to(g.m.pos)<15.:
		var lift=clampf((g.m.pos-p).dot(-forward),0.,1.)*smoothstep(4.,1.8,p.distance_to(g.m.pos))
		eye.y+=1.48*lift
		down+=.407*lift
	if inside:
		eye.y=base.y+Flat.floor_height(p.y-forward.y*reach)+1.67
	ch.actor.body.visible=reach>.78
	if not ch.actor.body.visible:
		eye=at+Vector3.UP*1.61
	ch.lens(g,eye,eye+direction-Vector3.UP*down,69 if inside else 64)

func draw(ui):
	var g=ui.g
	var ch=g.chapter
	var work=g.services.work
	var w=ui.W
	var h=ui.H
	var command=verb(g)
	var title=g.c.display_name()+"   /   On foot"
	var help="WASD   Walk     •     Drag to look     •     E   Interact"
	target=g.m.pos
	if inside:
		title="Walk downstairs" if p.y> -6.65 else "Head to the gate"
		help="Walk with WASD or the buttons below. Drag to look."
	elif g.services.present(g,2) and g.c.celebrate<0:
		title="Clifton Cars   /   Walk inside"
		help="Meet Imran at the gold desk. Press E to browse."
		target=g.services.COUNTER
	elif g.c.celebrate>0 and g.services.present(g,2):
		title="Mubarak ho!   /   Your car is at home"
		help="Get back in your car. Follow the route home for mithai."
	elif work.holds_keys() or (g.services.present(g,0) and not opening):
		title=work.title()
		help=work.hint(p)
		target=work.at
	elif work.in_bay(p):
		title="Gul Garage    /    Park your car outside"
		help="Return to your car. Use G for directions when off duty."
	elif g.c.errand==1 and p.distance_to(g.world.market.milk_counter)<24.:
		title="Bombay Bakers   /   Milk for Mama"
		help="Walk inside to the counter. Milk costs 30 Cr."
		target=g.world.market.milk_counter
	elif g.custom==10 and p.distance_to(g.map.LANDING)<30. and p.distance_to(g.map.LANDING)>1.25:
		title="Walk to the small brown door"
		target=g.map.LANDING
	elif g.c.errand==2:
		title="Milk for Mama   /   Return to the car"
	elif opening:
		title="Your car is around the corner"
	if not inside and (g.nav.find_car or g.nav.pin.is_finite()):
		target=g.nav.foot_target(g)
		title="Find my car" if g.nav.find_car else ("Waypoint reached" if p.distance_to(target)<2. else "Walk to waypoint")
		help="Follow the mint route. Open the map with M."
	if command in ["Talk to shopkeeper","Ask for milk"]:
		var sku=ch.retail.nearby(g).kind
		title=ch.retail.SIGNS[sku]+"   /   "+g.c.GOODS[sku][0]+"   •   "+str(g.c.GOODS[sku][1])+" Cr"
		help="Press E to ask. Check the price before paying."
	if g.touch():
		help=help.replace("WASD   Walk","Stick to walk").replace("E   Interact","Tap to interact").replace("WASD or the buttons below","the stick").replace("Press E","Tap the action").replace("Open the map with M.","Tap Map.").replace("Use G","Tap Garage")
	if command=="Get in" and not g.services.present(g,0) and target==g.m.pos:
		title="Parked    /    "+g.m.TITLES[g.m.model]
	ui.panel(25,22,563,86,ui.CARD,16)
	ui.txt(46,58,title,23,ui.PAPER,true,528)
	ui.txt(46,88,help,17,ui.MUTED,false,527)
	if not inside and target.distance_to(p)>.01:
		var delta=(target-p).rotated(-yaw)
		var center=Vector2(64,148)
		ui.panel(26,119,171,58,ui.CARD,18)
		var n=delta.normalized()
		ui.draw_colored_polygon(PackedVector2Array([center+n*17,center+n.rotated(2.43)*14,center-n*5,center+n.rotated(-2.43)*14]),ui.MINT)
		ui.txt(94,155,"%d m"%ceili(delta.length()),20,ui.PAPER,true)
	if not inside:
		ui.mini_map(w-215,94,182,1.9,p,g.c)
		ui.button(w-218,293,191,47,"Map   M","map",4,18)
		g.nav.car_arrow(ui)
	if opening:
		ui.button(w-326,24,186,50,"Skip to car    Space","skip",4,16)
	ui.button(w-130,24,102,50,"Pause","pause",4,17)
	if ch.remaining>0:
		var width=clampf(ui.font.get_string_size(ch.line,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+54,300.,w-100)
		var y=194 if g.c.errand==2 and not inside else h-226
		ui.panel((w-width)/2,y,width,48,ui.OIL,18)
		ui.txt((w-width)/2,y+31,ch.line,19,ui.PAPER,false,width,HORIZONTAL_ALIGNMENT_CENTER)
	g.controls.draw_walk(ui)
	if command != "":
		ui.button(w-326,h-109,298,73,command+("" if g.touch() else "     E"),"use",1,21)
	elif not g.touch():
		ui.panel(w-316,h-82,290,49,ui.CARD,15)
		ui.txt(w-295,h-51,"Drag or use Left / Right to look",16,ui.PAPER,true)
