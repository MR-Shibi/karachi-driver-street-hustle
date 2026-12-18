extends RefCounted
## Only vehicles in an impact leave the driving controller or traffic path.
const Body=preload("res://scripts/impulse.gd")
const District=preload("res://scripts/district.gd")
var active={}
var integrating={}
var family=null
var recent={}
var player=null
var impacts=0

func reset(g):
	active.clear()
	integrating.clear()
	player=null
	recent.clear()
	family=null
	for a in g.map.lot:
		a.hit=false
	if g.m.model==2 and not g.parked.is_empty():
		var id=g.c.active
		family={"node":g.cars[id].node,"p":g.first_pos,"forward":Vector2.UP.rotated(g.first_yaw),
			"size":g.m.SIZE[id],"box":g.parked.duplicate(),"v":0.,"bike":false,"rick":false,
			"mass":float(g.m.MASS[id]),"stationary":true,"hit":false,"damage":g.c.panels[id],
			"finish":g.cars[id].finish}

func new_session(g):
	for a in g.map.lot:
		a.p=a.home_pos
		var angle=a.get("home_angle",PI*.5)
		a.forward=Vector2.UP.rotated(angle)
		a.box=District.box(a.p,angle,a.size)
		a.node.position=Vector3(a.p.x,0,a.p.y)
		a.node.rotation.y=-angle
	for a in g.map.lot+g.traffic.agents:
		if not a.bike:
			a.damage.fill(0)
			a.finish.apply_damage(a.damage,g.world)

func key(actor):
	return 0 if actor==null else actor.node.get_instance_id()

func vehicle(g,a,velocity=null):
	var id=key(a)
	if active.has(id):
		return active[id]
	if a==null:
		var m=g.m
		var v=velocity if velocity!=null else Vector2.UP.rotated(m.yaw)*m.speed
		return Body.new(m.pos,m.yaw,m.SIZE[m.model],m.MASS[m.model],v,m.damage)
	return Body.new(a.p,a.forward.angle()+PI*.5,a.size,a.mass,velocity if velocity!=null else a.forward*a.v,a.damage,a)

func engage(b):
	var a=b.owner_data
	active[key(a)]=b
	if a==null:
		player=b
	else:
		a.hit=true
		a.v=0.
		if not a.stationary:
			a.joining=false
			a.remaining=0.
			a.detour=0.
			a.waiting=0.

func label(a):
	if a==null:
		return "Your car"
	if a.stationary:
		return "Parked car" if family!=null and a.node==family.node else "Parked vehicle"
	return "Rickshaw" if a.rick else "Car"

func collide(g,a,b,normal,driver_caused=true):
	var at=a.contact(b,normal)
	var closing=(a.speed_at(at)-b.speed_at(at)).dot(normal)
	var lost=a.resolve(b,normal)
	if lost<=.001:
		return false
	engage(a)
	engage(b)
	var left=key(a.owner_data)
	var right=key(b.owner_data)
	var pair=Vector2i(mini(left,right)%2147483647,maxi(left,right)%2147483647)
	var own=a.owner_data==null or b.owner_data==null
	if not recent.has(pair):
		recent[pair]=.75
		impacts+=1
		var save=false
		for body in [a,b]:
			var other=body.owner_data
			if body.panel(normal if body==a else -normal,lost*.5):
				if other!=null:
					other.finish.apply_damage(other.damage,g.world)
				if (other==null and g.m.model!=2) or (other!=null and family!=null and other.node==family.node):
					save=true
		if save:
			g.c.save()
		if own:
			var actor=b.owner_data if a.owner_data==null else a.owner_data
			g.impact_text=label(actor)
			g.m.impact=true
			g.m.hit_speed=absf(closing)
			g.bump_flash=clampf(.12+closing*.034,.15,.55)
			if closing>.8:
				g.reactions.notice(g,g.impact_text,closing)
				if driver_caused:
					g.c.bumps+=1
				if g.home.options.sound:
					g.sound.thud.play()
			if closing>2.:
				g.bike_view=2.65
			g.notify(g.impact_text+"   •   Impact. Release the pedal, then steer clear.")
	if own:
		g.m.stopped_gear=g.m.gear
		g.m.contact=""
		g.m.wait=.17
		g.m.accel=0.
	return true

func strike(g,a,n,own_velocity,other_velocity,driver_caused):
	if a==null or a.bike:
		return false
	var driver=vehicle(g,null,own_velocity)
	if driver_caused and player==null:
		driver.w=g.m.incoming_spin
	return collide(g,driver,vehicle(g,a,other_velocity),n,driver_caused)

func blocked(g,b,guest,reserved):
	var box=b.proposed
	var p=b.step_pos
	if g.map.hard_edge(box,p):
		return true
	if not guest.is_empty() and District.overlap(box,guest):
		return true
	for step in reserved:
		if District.overlap(box,step):
			return true
	for walker in g.traffic.street.people:
		if p.distance_squared_to(walker.p)<16 and District.overlap(box,walker.box):
			return true
	return false

func press(g,b,other):
	if other!=null and other.hit:
		if integrating.has(key(other)):
			return false
		return b.step_pos.distance_squared_to(other.p)<49 and District.overlap(b.proposed,other.box)
	var p=g.m.pos if other==null else other.p
	if p.distance_squared_to(b.step_pos)>49:
		return false
	var box=g.m.footprint() if other==null else other.box
	if not District.overlap(b.proposed,box):
		return false
	var normal=District.contact_axis(b.proposed,box)
	if other!=null and other.bike:
		g.traffic.topple(other,normal,b.v-other.forward*other.v,b.mass)
	else:
		collide(g,b,vehicle(g,other),normal,false)
	return true

func project(g,b):
	var a=b.owner_data
	if a==null:
		var m=g.m
		var dist=m.pos.distance_to(b.p)
		m.distance+=dist
		m.spin-=dist*signf(b.v.dot(Vector2.UP.rotated(b.angle)))/.32
		m.pos=b.p
		m.yaw=b.angle
		m.speed=b.v.length()*(-1. if b.v.dot(Vector2.UP.rotated(b.angle))<0 else 1.)
	else:
		a.p=b.p
		a.forward=Vector2.UP.rotated(b.angle)
		a.box=b.box
		a.node.position=Vector3(b.p.x,0,b.p.y)
		a.node.rotation.y=-b.angle
		if family!=null and family.node==a.node:
			g.first_pos=b.p
			g.first_yaw=b.angle
			g.parked=b.box.duplicate()

func advance(g,dt,guest,reserved,brake):
	for id in recent.keys():
		recent[id]-=dt
		if recent[id]<=0:
			recent.erase(id)
	if active.is_empty():
		return
	integrating=active.duplicate()
	var participants=integrating.values()
	var count=1
	for b in participants:
		count=maxi(count,ceili(dt*(b.v.length()+absf(b.w)*b.size.length()*.5)/.075))
	var h=dt/count
	for substep in range(count):
		for b in participants:
			b.propose(h)
		# Do not let update order pin the following car to the leading one.
		for b in participants:
			if blocked(g,b,guest,reserved):
				b.stop=true
				b.v=Vector2.ZERO
				b.w=0.
				continue
			if not integrating.has(0) and b.owner_data!=null and press(g,b,null):
				b.stop=true
			for other in g.traffic.agents:
				if not b.stop and press(g,b,other):
					b.stop=true
			for other in g.map.lot:
				if not b.stop and press(g,b,other):
					b.stop=true
			if not b.stop and family!=null and press(g,b,family):
				b.stop=true
		# Propagate rejected moves back through a queue until every pair is safe.
		for pass_id in range(participants.size()):
			var changed=false
			for i in range(participants.size()):
				var a=participants[i]
				for j in range(i):
					var b=participants[j]
					if a.stop and b.stop:
						continue
					var x=a.box if a.stop else a.proposed
					var y=b.box if b.stop else b.proposed
					if District.overlap(x,y):
						var normal=District.contact_axis(x,y)
						collide(g,a,b,normal,false)
						a.stop=true
						b.stop=true
						changed=true
			if not changed:
				break
		for b in participants:
			if not b.stop:
				b.accept()
			b.drag(h,brake if b==player else false)
	for b in participants:
		project(g,b)
		if b.v.is_zero_approx() and b.w==0.:
			var a=b.owner_data
			active.erase(key(a))
			if a==null:
				player=null
				g.m.speed=0.
			else:
				a.hit=false
				if not a.stationary:
					a.s=a.curve.get_closest_offset(a.p)
					a.shift=0.
					a.rest=1.8
					a.caution=9.5 if a.damage.max()>0 else 0.
					a.merge=null
					a.joining=true
