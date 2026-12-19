extends RefCounted
## Short, non-combat street encounters. Existing residents notice nearby crashes.
const Map=preload("res://scripts/district.gd")
const Voice=preload("res://scripts/voices.gd")
const WARN=["warn","care","brake","what"]
const ANGRY=["road","outside","plane","problem","stop"]
var phrase=""
var helping=false
var speaker=null
var line=""
var ttl=0.
var cooldown=0.
var witnesses=[]
var visits=0
var shouts=0
var cause=Vector2.ZERO
var confrontation=false
var argued=false
var fixed_guest=null
var fixed_limbs=[]
var elapsed=0.
var visitor=null
var incident=0
var hurry_count=0
var road_delay=0.
var pass_count=0
var rider_count=0

func road(g,node,kind):
	if kind=="crash":
		if road_delay>1.9 and speaker==node and phrase.begins_with("rider"):
			return
		say(g,node,"rider"+str(rider_count%3+1),true)
		rider_count+=1
		road_delay=3.
	elif road_delay<=0 and ttl<=0 and not g.sound.voice.playing:
		if kind=="hurry":
			if g.family_call.ring>0.:
				return
			if g.home.options.sound:
				g.sound.horn.pitch_scale=[1.,.9,1.11][hurry_count%3]
				g.sound.horn.play()
			say(g,node,"hurry"+str(hurry_count%3+1),true)
			hurry_count+=1
		elif kind=="pass":
			say(g,node,"pass"+str(pass_count%4+1),true)
			pass_count+=1
		elif kind=="blocked":
			say(g,node,"swerve",true)
		else:
			return
		road_delay=2.65

func reset(people):
	for p in witnesses:
		p.p=p.origin
		p.box=Map.box(p.p,0,Vector2.ONE*.84)
		p.node.position=Vector3(p.p.x,.01,p.p.y)
		for limb in p.limbs:
			limb.rotation.x=0
		p.responding=false
	witnesses.clear()
	for limb in fixed_limbs:
		limb.rotation.x=0
	fixed_guest=null
	fixed_limbs=[]
	speaker=null
	visitor=null
	ttl=0.
	road_delay=0.
	cooldown=0.
	for p in people:
		p.responding=false

func say(g,node,key,cry):
	speaker=node
	phrase=key
	line=Voice.LINES[key][0]
	ttl=maxf(2.45 if cry else 3.25,Voice.LINES[key][1].get_length()+.08)
	shouts+=1
	if g.home.options.sound:
		var distance=0.
		if is_instance_valid(node) and node.is_inside_tree():
			var point=node.global_position
			distance=g.m.pos.distance_to(Vector2(point.x,point.z))
		g.sound.speak(key,distance)

func notice(g,kind,strength,victim=null,hurt="hit"):
	var direct=kind in ["Pedestrian","Passenger","Guest"]
	if (cooldown>0 and victim==null) or strength<(.7 if direct else 3.2):
		return
	var candidates=[]
	var closest=null
	var best=24.
	cause=g.m.pos
	var radius=clampf(strength*1.1+8.,10.,22.)
	for p in g.traffic.street.people:
		if p.responding:
			continue
		var d=p.p.distance_to(cause)
		if d<radius and not g.map.hard_edge(Map.box(p.p.lerp(cause,.5),0,Vector2.ONE*.6),p.p.lerp(cause,.5)):
			candidates.append(p)
			if d<best:
				best=d
				closest=p
	fixed_guest=null
	if victim!=null:
		if victim==g.guest or victim in g.world.venue_people:
			fixed_guest=victim
	elif kind=="Passenger" and g.guest.visible:
		fixed_guest=g.guest
	elif kind=="Guest" or closest==null:
		for node in g.world.venue_people:
			var d=cause.distance_to(Vector2(node.position.x,node.position.z))
			if d<best and d<radius:
				best=d
				fixed_guest=node
	if victim==null and closest==null and fixed_guest==null:
		return
	cooldown=10.5
	incident+=1
	argument_start(g,direct,closest,candidates,strength,victim,hurt)

func argument_start(g,direct,closest,candidates,strength,victim,hurt):
	elapsed=0.
	visitor=null
	argued=false
	confrontation=incident%3!=0 and (direct or strength>4.)
	helping=direct
	if fixed_guest!=null:
		fixed_limbs=g.world.joints(fixed_guest)
	if victim!=null:
		say(g,victim,hurt,true)
	elif fixed_guest!=null:
		say(g,fixed_guest,"hit" if direct else WARN[incident%WARN.size()],true)
	elif closest!=null:
		say(g,closest.node,"ouch" if direct else WARN[(incident-1)%WARN.size()],true)
	if closest==null:
		return
	candidates.sort_custom(func(a,b):return a.p.distance_squared_to(cause)<b.p.distance_squared_to(cause))
	for p in candidates.slice(0,3):
		p.origin=p.p
		p.responding=true
		p.turning_back=false
		p.blocked_for=0.
		witnesses.append(p)
		# A person hit directly recoils. Another witness may come over to argue.
		if confrontation and visitor==null and p.node!=victim and p.p.distance_to(cause)<14:
			visitor=p
			visits+=1
	g.traffic.street.has_visitors=true

func safe(g,p,at,guest,reserved):
	var box=Map.box(at,0,Vector2.ONE*.86)
	if g.map.blocked(box,at,[g.m.footprint()]) or (not guest.is_empty() and Map.overlap(box,guest)):
		return false
	for other in g.traffic.street.people:
		if other.node!=p.node and at.distance_squared_to(other.p)<2. and Map.overlap(box,other.box):
			return false
	for area in reserved:
		if Map.overlap(box,area):
			return false
	for a in g.traffic.agents:
		var gap=at-a.p
		if gap.length_squared()<16 and Map.overlap(box,a.box):
			return false
		if gap.dot(a.forward)>0 and gap.dot(a.forward)<a.v*1.25+2.6 and absf(gap.cross(a.forward))<a.size.x*.5+.65:
			return false
	return true

func update(g,dt,guest,reserved):
	ttl=maxf(0.,ttl-dt)
	road_delay=maxf(0.,road_delay-dt)
	cooldown=maxf(0.,cooldown-dt)
	elapsed+=dt
	var impact_playing=ttl>0. and (phrase in ["hit","pain","ouch"] or phrase.begins_with("rider"))
	if fixed_guest!=null:
		if g.safety.down(g,fixed_guest):
			fixed_guest=null
			fixed_limbs=[]
	if fixed_guest!=null:
		if not impact_playing and elapsed>1.6 and confrontation and not argued and visitor==null and cause.distance_to(g.m.pos)<8:
			say(g,fixed_guest,ANGRY[incident%ANGRY.size()],false)
			argued=true
		fixed_limbs[1].rotation.x=-1.85+.28*sin(9*elapsed)
		if elapsed>5 or not fixed_guest.visible:
			fixed_limbs[1].rotation.x=0.
			fixed_limbs=[]
			fixed_guest=null
	for k in range(witnesses.size()-1,-1,-1):
		var p=witnesses[k]
		var gap=g.m.pos-p.p
		var approach=visitor!=null and visitor.node==p.node
		var moving=absf(g.m.speed)>.45 or g.crashes.player!=null
		if elapsed>7.5 or g.m.pos.distance_to(cause)>8. or (moving and elapsed>1.5):
			p.turning_back=true
		var target=p.origin
		if not p.turning_back:
			if elapsed<.6:
				target=p.origin-gap.normalized()*.48
			elif approach and not moving:
				var normal=Vector2.RIGHT.rotated(g.m.yaw)
				var side=1. if (p.p-g.m.pos).dot(normal)>0 else -1.
				target=g.m.pos+normal*side*(g.m.SIZE[g.m.model].x*.5+1.25)+Vector2.UP.rotated(g.m.yaw)*.75
			else:
				target=p.p
			if approach and not impact_playing and not argued and elapsed>1.98 and not moving and (gap.length()<4.1 or elapsed>4.2):
				argued=true
				say(g,p.node,["watch","lift"][incident%2] if helping else ANGRY[(incident-1)%ANGRY.size()],false)
		var next=p.p.move_toward(target,dt*(2.55 if approach else 1.8))
		var walking=next.distance_squared_to(p.p)>.000001
		if walking and not safe(g,p,next,guest,reserved):
			walking=false
			p.blocked_for+=dt
			if p.turning_back and p.blocked_for>.65:
				for side in [1,-1]:
					var step=(target-p.p).normalized().rotated(side*1.22)
					next=p.p+step*dt*1.7
					if safe(g,p,next,guest,reserved):
						walking=true
						break
		elif walking:
			p.blocked_for=0.
		var face=(next-p.p) if walking else gap
		if walking:
			p.p=next
			p.box=Map.box(p.p,0,Vector2.ONE*.84)
		p.node.position=Vector3(p.p.x,.01,p.p.y)
		p.node.rotation.y=lerp_angle(p.node.rotation.y,-face.angle()+PI/2,minf(1.,dt*11.))
		var swing=.5*sin(elapsed*10.) if walking else 0.
		p.limbs[0].rotation.x=swing
		p.limbs[2].rotation.x=-swing
		p.limbs[1].rotation.x=-swing if p.turning_back else (-1.92+.38*sin(elapsed*9) if approach else -.98)
		p.limbs[3].rotation.x=swing if elapsed>.95 else -1.95
		if p.turning_back and p.p.distance_to(p.origin)<.025:
			p.responding=false
			p.p=p.origin
			p.box=Map.box(p.p,0,Vector2.ONE*.84)
			for limb in p.limbs:
				limb.rotation.x=0.
			witnesses.remove_at(k)
	g.traffic.street.has_visitors=not witnesses.is_empty()
