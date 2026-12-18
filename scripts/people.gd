extends RefCounted
## Predict only the nearest threat. Once a person is down their full space
## stays reserved until they are upright, even if a second impact occurs.
const Map=preload("res://scripts/district.gd")
const PANIC=["help","panic","alarm"]
const HURT=["hit","ouch","pain"]
const SAVED=["avoid","slow","close"]
var risk={}
var wait=0.
var warnings=0
var misses=0
var strikes=0

func location(node):
	return Vector2(node.position.x,node.position.z)

func down(g,node):
	for fall in g.map.fallen:
		if fall.node==node:
			return true
	return false

func restore(f):
	f.node.position=f.start
	f.node.rotation=Vector3(0,f.yaw,0)
	for limb in f.limbs:
		limb.rotation.x=0.
	if f.walker!=null:
		f.walker.responding=false

func reset(g):
	var active=g.map.fallen.duplicate()
	if not risk.is_empty():
		active.append(risk)
	for item in active:
		restore(item)
		if item.walker!=null:
			var p=item.walker
			p.p=item.home
			p.box=Map.box(p.p,0,Vector2.ONE*.84)
			p.node.position=Vector3(p.p.x,.01,p.p.y)
	g.map.fallen.clear()
	risk={}
	wait=0.

func pose(g,node,walker):
	return {"node":node,"walker":walker,"start":node.position,"yaw":node.rotation.y,
		"limbs":g.world.joints(node),"age":0.,"home":location(node)}

func release(g,item):
	# A walker may have sidestepped or been interrupted while approaching.
	var p=item.walker
	if p!=null and item.home!=p.p:
		p.origin=item.home
		p.turning_back=true
		p.responding=true
		p.blocked_for=0.
		g.reactions.witnesses.append(p)
		p.node.position=Vector3(p.p.x,.01,p.p.y)

func predict(g):
	var m=g.m
	var speed=absf(m.speed)
	if speed<4 or wait>0 or g.walking>0 or g.reactions.cooldown>0:
		return
	var forward=Vector2.UP.rotated(m.yaw)*signf(m.speed)
	if g.crashes.player!=null:
		forward=g.crashes.player.v.normalized()
	var nose=m.SIZE[m.model].y*.5
	var width=m.SIZE[m.model].x*.5+.51
	var soon=.98
	var best=null
	var walker=null
	for p in g.traffic.street.people:
		if p.responding or p.p.distance_squared_to(m.pos)>484:
			continue
		var gap=p.p-m.pos
		var t=(gap.dot(forward)-nose-.42)/speed
		if t>=0 and t<soon and absf(gap.cross(forward))<width:
			soon=t
			best=p.node
			walker=p
	if m.pos.y< -134. or g.guest.visible:
		for node in g.world.venue_people+g.party.people:
			if not node.visible or down(g,node):
				continue
			var gap=location(node)-m.pos
			var t=(gap.dot(forward)-nose-.42)/speed
			if t>=0 and t<soon and absf(gap.cross(forward))<width:
				soon=t
				best=node
				walker=null
	if best==null:
		return
	risk=pose(g,best,walker)
	risk.forward=forward
	risk.side=Vector2(-forward.y,forward.x)
	if (risk.home-m.pos).dot(risk.side)<0:
		risk.side*=-1
	risk.nearest=INF
	risk.done=false
	risk.flipped=false
	if walker!=null:
		walker.responding=true
	g.reactions.say(g,best,PANIC[warnings%PANIC.size()],true)
	warnings+=1

func avoid(g,dt,guest,reserved):
	var r=risk
	r.age+=dt
	var gap=r.home-g.m.pos
	var p=r.walker
	r.nearest=minf(r.nearest,gap.length())
	if not r.done and r.age>.12:
		var passed=gap.dot(r.forward)<0.
		var receding=gap.length()>r.nearest+.65
		var stopped=absf(g.m.speed)<.4
		if passed or stopped or receding or r.age>2.1:
			if r.nearest<g.m.SIZE[g.m.model].y*.5+2.45 and r.age>.18 and g.reactions.cooldown<=0:
				g.reactions.say(g,r.node,SAVED[misses%SAVED.size()],false)
				misses+=1
			r.done=true
			r.age=0.
	if r.done and r.age>1.55:
		# Keep the new position while the normal, collision-checked return runs.
		r.start=r.node.position
		restore(r)
		release(g,r)
		risk={}
		wait=.75
		return
	var swing=0.
	if p!=null and not r.done and r.age>.24:
		var next=p.p.move_toward(r.home+r.side*1.98,dt*3.65)
		if next!=p.p and g.reactions.safe(g,p,next,guest,reserved):
			p.p=next
			p.box=Map.box(next,0,Vector2.ONE*.84)
			p.node.position=Vector3(next.x,.01,next.y)
			swing=.62*sin(r.age*16)
		elif not r.flipped and p.p.distance_to(r.home)<.09:
			r.side*=-1
			r.flipped=true
	r.node.rotation.y=lerp_angle(r.node.rotation.y,PI*.5-(-gap).angle(),dt*12)
	r.limbs[0].rotation.x=swing
	r.limbs[2].rotation.x=-swing
	r.limbs[1].rotation.x=-1.84+.25*sin(r.age*12.)
	r.limbs[3].rotation.x=-.36 if r.done else -1.91

func space(g,body,area,guest,reserved):
	var map=g.map
	if map.outside(area) or Map.overlap(area,g.m.footprint()):
		return false
	if not guest.is_empty() and body.node!=g.guest and Map.overlap(area,guest):
		return false
	if not g.parked.is_empty() and Map.overlap(area,g.parked):
		return false
	for rect in map.blocks+map.edges+map.fixtures:
		if not rect.grow(3.4).has_point(body.at):
			continue
		if rect.has_point(body.at) and body.node in g.world.venue_people:
			continue
		if Map.overlap(area,Map.box(rect.get_center(),0,rect.size)):
			return false
	for other in g.traffic.agents+map.lot:
		if other.p.distance_squared_to(body.at)<40 and Map.overlap(area,other.box):
			return false
	for p in g.traffic.street.people:
		if p.node!=body.node and p.p.distance_squared_to(body.at)<12 and Map.overlap(area,p.box):
			return false
	for other in map.fallen:
		if Map.overlap(area,other.area):
			return false
	for step in reserved:
		if Map.overlap(area,step):
			return false
	return true

func victim(g,kind,box):
	if kind=="Passenger" and g.guest.visible:
		for node in g.party.people:
			if node.visible and Map.overlap(box,Map.box(location(node),0,Vector2.ONE*.88)):
				return [node,null]
		return [g.guest,null]
	if kind=="Pedestrian":
		for p in g.traffic.street.people:
			if Map.overlap(box,p.box):
				return [p.node,p]
	if kind=="Guest":
		for node in g.world.venue_people:
			if Map.overlap(box,Map.box(location(node),0,Vector2.ONE*.83)):
				return [node,null]
	return []

func impact(g,kind,box,velocity,guest,reserved):
	var match_actor=victim(g,kind,box)
	if match_actor.is_empty() or velocity.length()<.7:
		return false
	var node=match_actor[0]
	var p=match_actor[1]
	if down(g,node):
		return true
	var f=pose(g,node,p)
	f.at=location(node)
	if not risk.is_empty() and risk.node==node:
		f.home=risk.home
		f.yaw=risk.yaw
		risk={}
	if p!=null:
		for k in range(g.reactions.witnesses.size()-1,-1,-1):
			if g.reactions.witnesses[k].node==node:
				f.home=p.origin
				g.reactions.witnesses.remove_at(k)
		p.responding=true
	# Prefer to fall away from the bumper. Try the kerb tangent when blocked.
	f.dir=velocity.normalized()
	f.slide=clampf(velocity.length()*.066,.08,.74)
	f.area=Map.box(f.at,0,Vector2.ONE*.83)
	f.room=false
	for length in [f.slide,0.]:
		for turn in [0,1,-1,2,-2,3,-3,4,-4,5,-5,6,-6]:
			var direction=velocity.normalized().rotated(turn*PI/12.)
			var area=Map.box(f.at+direction*(.79+length*.5),direction.angle()+PI*.5,Vector2(.85,2.16+length))
			if space(g,f,area,guest,reserved):
				f.dir=direction
				f.area=area
				f.slide=length
				f.room=true
				break
		if f.room:
			break
	f.angle=0.
	f.omega=clampf(velocity.length()*.48,1.65,6.)
	f.distance=0.
	f.speed=sqrt(2.*6.4*f.slide) if f.room else 0.
	f.rest=1.95+minf(.95,velocity.length()*.065)
	g.map.fallen.append(f)
	g.reactions.notice(g,kind,velocity.length(),node,HURT[strikes%HURT.size()])
	strikes+=1
	wait=1.7
	return true

func tumble(g,f,dt):
	f.age+=dt
	var getting_up=f.age>f.rest
	var target=PI*.5 if f.room else .41
	if getting_up:
		var t=smoothstep(0.,1.,f.age-f.rest)
		f.angle=target*(1.-t)
		f.distance=move_toward(f.distance,0.,dt*1.45)
	else:
		f.omega+=dt*9.81*sin(f.angle+.13)/.91
		f.angle=minf(target,f.angle+dt*f.omega)
		f.distance=minf(f.slide,f.distance+f.speed*dt)
		f.speed=move_toward(f.speed,0.,6.4*dt)
	var tilt=sin(f.angle)
	var pos=f.at+f.dir*f.distance
	var height=.235*tilt
	if not f.room:
		# Fold into a stagger in a completely confined gap.
		height=-.26*tilt
	f.node.position=Vector3(pos.x,f.start.y+height,pos.y)
	f.node.rotation=Vector3(-f.angle,PI*.5-(-f.dir).angle(),0.)
	var brace=sin(f.angle*2.)
	f.limbs[0].rotation.x=.52*brace
	f.limbs[2].rotation.x=-.26*brace
	f.limbs[1].rotation.x=-.13-.85*brace
	f.limbs[3].rotation.x=-.18-1.24*brace
	return f.age>=f.rest+1.

func update(g,dt,guest,reserved):
	wait=maxf(0.,wait-dt)
	for i in range(g.map.fallen.size()-1,-1,-1):
		var f=g.map.fallen[i]
		if tumble(g,f,dt):
			restore(f)
			g.map.fallen.remove_at(i)
			release(g,f)
	if risk.is_empty():
		predict(g)
	if not risk.is_empty():
		avoid(g,dt,guest,reserved)
	if not risk.is_empty() or not g.map.fallen.is_empty():
		g.traffic.street.has_visitors=true
