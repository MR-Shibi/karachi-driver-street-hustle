extends RefCounted
## One booking, one payment and one reserved corridor. Family members line
## up on the kerb, enter at intervals and occupy different seats.
var people=[]
var seated=[]
var queue=[]
var count=0
var pickup=false
var interval=.54
var seconds=0.
var extra=[]
var curve=Curve2D.new()

func build(g):
	for colour in ["9e4064","326783","c48c35","406553"]:
		var body=g.world.human(colour)
		var passenger=g.world.human(colour)
		passenger.get_node("GroundShade").hide()
		people.append(body)
		seated.append(passenger)
		for i in [0,2]:
			g.world.joints(passenger)[i].visible=false
			g.world.joints(passenger)[i+1].rotation.x=-.58
		body.visible=false
		passenger.visible=false

func clear(g):
	for actor in people+seated:
		actor.visible=false
	queue.clear()
	extra.clear()
	count=0
	g.m.load_kg=0.

func location(node):
	return Vector2(node.position.x,node.position.z)

func assemble(g,p,axis,nearby):
	var n=g.c.ride.get("seats",1)
	for sign_side in [1,-1]:
		var end=p+axis*sign_side*(n-1)*1.06
		if n>1 and g.map.walk_corridor([p,end],nearby).is_empty():
			continue
		count=n
		queue.clear()
		extra.clear()
		for i in n:
			var q=p+axis*sign_side*i*1.06
			var node=people[i]
			node.position=Vector3(q.x,0,q.y)
			node.rotation.y=people[0].rotation.y
			node.visible=true
			queue.append(q)
			if i>0:
				extra.append(g.map.box(q,0,Vector2.ONE*.88))
			seated[i].visible=false
		return true
	return false

func blocked(g):
	for node in people:
		if node.visible and g.safety.down(g,node):
			return true
	return false

func start(g,boarding,route):
	count=g.c.ride.get("seats",1)
	pickup=boarding
	extra.clear()
	curve.clear_points()
	if boarding and count>1:
		for i in range(count-1,0,-1):
			curve.add_point(queue[i])
			g.reserved.append(g.map.box(queue[i],0,Vector2.ONE*1.04))
	for p in route.points:
		curve.add_point(p)
	seconds=clampf(g.footsteps.get_baked_length()/2.05,.74,4.4)
	interval=.53 if boarding else maxf(.58,seconds)
	g.walk_duration=seconds+interval*(count-1)
	g.walking=g.walk_duration
	g.m.load_kg=0 if boarding else 68*count
	advance(g)

func advance(g):
	var elapsed=g.walk_duration-g.walking
	var aboard=0
	var lead_in=1.06*(count-1) if pickup else 0.
	for i in count:
		var actor=people[i]
		var t=elapsed-i*interval
		var done=t>=seconds-.0001 or g.walking<=0.
		var sitting=done if pickup else t<0.
		seated[i].visible=sitting
		aboard+=int(sitting)
		actor.visible=not done and (pickup or t>=0.)
		if not actor.visible:
			continue
		var travel=lead_in+minf(t,0.)*2. if pickup else 0.
		travel+=g.footsteps.get_baked_length()*clampf(t/seconds,0.,1.)
		var point=curve.sample_baked(travel)
		var tangent=curve.sample_baked(travel+.035)-curve.sample_baked(maxf(0.,travel-.035))
		actor.position=Vector3(point.x,-.02-.044*pow(cos(5.1*travel),2),point.y)
		actor.get_node("GroundShade").position.y=.019-actor.position.y
		actor.rotation.y=PI*.5-tangent.angle()
		var limbs=g.world.joints(actor)
		preload("res://scripts/portraits.gd").stride(limbs,travel*5.1,true)
	g.m.load_kg=68*aboard

func pose(g):
	if g.c.stage!="drive" and g.walking<=0:
		return
	var shell=g.cars[g.m.model].shell
	for i in count:
		if g.walking<=0:
			seated[i].visible=true
		if seated[i].visible:
			var p=[Vector3(-.369,0.,.135),Vector3(-.404,0.,.987),Vector3(.402,0.,.987),Vector3(0,0.,.987)][i]
			if g.m.model in [1,3,4]:
				p.z-=.19
			var scale=.82 if g.m.model in [1,3,4] else .87
			p.y=-.038
			seated[i].global_transform=shell.global_transform*Transform3D(Basis(Vector3.UP,PI).scaled(Vector3.ONE*scale),p)
	if g.walking<=0:
		g.m.load_kg=68*count
