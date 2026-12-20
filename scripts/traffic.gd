extends RefCounted
const Haulers=preload("res://scripts/haulers.gd")
## A clockwise outer loop and a second, independent left-side circuit.
const District=preload("res://scripts/district.gd")
# Typed records keep the per-tick hot path out of string-keyed dictionaries.
class Agent:
	var node:Node3D
	var curve:Curve2D
	var s:float
	var v:float
	var cruise:float
	var rick:bool
	var bike:bool
	var stationary:bool
	var mass:float
	var size:Vector2
	var damage:Array
	var finish
	var next:int
	var home:float
	var shift:float
	var detour:float
	var remaining:float
	var waiting:float
	var look_gap:float
	var filtering:bool
	var impatient:float
	var horn_wait:float
	var shifting:float
	var ratio_index:int
	var rpm:float
	var p:Vector2
	var forward:Vector2
	var box:PackedVector2Array
	var hit:bool
	var trailing:bool
	var pause_line:float
	var braking_for_player:bool
	var slow:float
	var evade_time:float
	var escape:float
	var rest:float
	var caution:float
	var merge:Curve2D
	var fall
	var joining:bool
	var exit_heading:Vector2
	var travelled:float
	var engine_type:int
	var engine_pitch:float
	var parts:Array

	func _init(body,path,first,velocity,leader):
		node=body
		curve=path
		s=first
		home=first
		cruise=velocity
		next=leader

var agents=[]
var circuits=[]
var bodies=[]
var world
var labels=[]
var near_agents=[]
const Fall=preload("res://scripts/bike_fall.gd")
var landed=false
var bike_contacts=[]
var remarks=[]
var horn_delay=0.
var car_contacts=[]
var street
const Bikes=preload("res://scripts/bikes.gd")

# Clockwise in X/Z. Cubic entries meet each arc tangentially.
static func arc(curve,c,r,angle,steps):
	for i in range(steps+1):
		var radial=Vector2.from_angle(angle+i*PI/12.)
		var tangent=radial.rotated(PI*.5)
		curve.add_point(c+radial*r,-tangent*(3.4 if i==0 else .48),tangent*(3.4 if i==steps else .48))

static func outer_loop():
	var curve=Curve2D.new()
	for i in 4:
		var c=[Vector2(-72,-72),Vector2(72,-72),Vector2(72,72),Vector2(-72,72)][i]
		var dir=Vector2.UP.rotated(i*PI*.5)
		var out=dir.rotated(PI*.5)
		curve.add_point(c-dir*15.+dir.orthogonal()*3.,-dir*4.,dir*4.)
		arc(curve,c,5.6,(-dir).angle()+PI/3.,10)
		curve.add_point(c+out*15.+out.orthogonal()*3.,-out*4.,out*4.)
	curve.add_point(curve.get_point_position(0),curve.get_point_in(0))
	return curve

var district
func _init(art,layout=null):
	district=layout if layout else District.new()
	world=art
	street=preload("res://scripts/kerbside.gd").new(art)
	street.layout=district
	for index in range(2):
		var curve=outer_loop() if index==0 else Curve2D.new()
		if index==1:
			var points=[Vector2(14,-69),Vector2(3,-58),Vector2(3,58),Vector2(14,69),
				Vector2(58,69),Vector2(69,58),Vector2(69,-58),Vector2(58,-69)]
			for k in range(9):
				var dir=[Vector2.LEFT,Vector2.DOWN,Vector2.RIGHT,Vector2.UP][((k+1)/2)%4]
				curve.add_point(points[k%8],-dir*6.08,dir*6.08)
				if k==1:
					# Wide vehicles open their line before the bend, leaving a
					# continuous inner lane for riders through Gul Chowrangi.
					for signum in [-1,1]:
						var handle=Vector2(-.38*signum,4.)
						curve.add_point(Vector2(4.95,signum*15.),-handle,handle)
						if signum<0:
							arc(curve,Vector2.ZERO,6.77,-PI/6.,4)
		curve.bake_interval=0.35
		circuits.append(curve)
		for i in range(4):
			var along=curve.get_baked_length()*(i+0.4)/4.0
			var node=build_vehicle(i)
			var obj=Agent.new(node,curve,along,5.4+i*.7,index*4+(i+1)%4)
			obj.rick=i%2==0
			obj.bike=false
			obj.mass=440. if obj.rick else 1230.
			obj.damage=[0,0,0,0]
			obj.finish=node.get_meta("finish")
			obj.stationary=false
			obj.size=Vector2(1.41,2.56) if obj.rick else Vector2(1.82,4.22)
			# Stagger spawns between crossings, clear of both bike lanes.
			obj.home=curve.get_baked_length()*(i+(.24 if index==1 else .77))/4.
			agents.append(obj)
	for lane in range(2):
		var circuit=Bikes.make_path(1 if lane==0 else -1)
		circuits.append(circuit)
		for j in range(3):
			var id=lane*3+j
			var start=180. if lane==0 else 39.
			var s=start+circuit.get_baked_length()*j/3.
			var rider=Agent.new(Bikes.rig(world,id),circuit,s,[14.6,12.8,15.6,15.4,13.2,14.1][id],8+lane*3+(j+1)%3)
			rider.bike=true
			rider.engine_type=id%3
			rider.engine_pitch=id*.024
			rider.size=Vector2(.80,1.94)
			rider.parts=rider.node.get_children()
			agents.append(rider)
	# Fill the gaps in the two circuits, preserving the leader chain.
	for i in [0,1,2,3,4,6]:
		var original=agents[i]
		var a=Agent.new(null,original.curve,original.home,original.cruise,original.next)
		var heavy={0:0,1:1,3:2,4:0,6:1}.get(i,-1)
		a.rick=false
		if heavy>=0:
			a.node=Haulers.build(world,heavy)
			a.mass=Haulers.MASS[heavy]
			a.size=Haulers.SIZE[heavy]
			a.cruise=[6.7,6.1,8.6][heavy]
		else:
			a.node=build_vehicle(5 if i%2==0 else 7)
			a.mass=1230.
			a.size=Vector2(1.82,4.22)
		a.damage=[0,0,0,0]
		a.finish=a.node.get_meta("finish")
		a.home=fposmod(a.home+a.curve.get_baked_length()*.125,a.curve.get_baked_length())
		# First encounter at the garage junction, still behind agent 2.
		if i==1:
			a.home=a.curve.get_closest_offset(Vector2(17.,75.))
		original.next=agents.size()
		agents.append(a)
	reset()

func build_vehicle(index):
	var auto=world.part(world)
	var rick=index%2==0
	var paint=["18a481","ba4c37","f89a20","9abdd0","cf6948","eceddf","b64b24","465275"][index]
	var length=2.54 if rick else 4.18
	var w=1.37 if rick else 1.73
	var skin=preload("res://scripts/fleet.gd").fit(auto,Vector2(w,length),paint,rick)
	auto.set_meta("finish",world.traffic_finish(auto,skin,Vector2(w,length)))
	return auto

func place(agent:Agent):
	var curve=agent.curve
	var pos=curve.sample_baked(agent.s)
	var dir=(curve.sample_baked(fposmod(agent.s+0.33,curve.get_baked_length()))-pos).normalized()
	pos+=dir.orthogonal()*agent.shift
	# Avoid propagating unchanged transforms through stationary traffic.
	var at=Vector3(pos.x,0,pos.y)
	if agent.node.position!=at:
		agent.node.position=at
	var heading=-dir.angle()-PI/2
	if agent.node.rotation.y!=heading:
		agent.node.rotation.y=heading
	agent.p=pos
	agent.forward=dir
	agent.box=District.box(pos,-agent.node.rotation.y,agent.size)

func reset(m=null):
	horn_delay=0.
	for i in range(agents.size()):
		var agent:Agent=agents[i]
		if agent.bike:
			Fall.reset_pose(agent)
		agent.hit=false
		agent.trailing=false
		agent.pause_line=0.
		agent.braking_for_player=false
		agent.slow=0.
		agent.evade_time=0.
		agent.escape=0.
		agent.rest=0.
		agent.caution=0.
		agent.merge=null
		agent.fall=null
		agent.joining=false
		agent.shift=0.
		agent.detour=0.
		agent.remaining=0.
		agent.waiting=0.
		agent.look_gap=0.
		agent.filtering=false
		agent.impatient=0.
		agent.horn_wait=0.
		agent.s=agent.home
		agent.v=0
		agent.shifting=0.
		agent.ratio_index=0
		agent.rpm=950.
		place(agent)
		if m!=null:
			for attempt in range(60):
				if not District.overlap(m.footprint(),agent.box) and not occupied(i,i):
					break
				agent.s=fposmod(agent.s+8.,agent.curve.get_baked_length())
				place(agent)
	for person in street.people:
		if m!=null and District.overlap(person.box,m.footprint()):
			# A saved clear pose can be revisited after a walker has moved there.
			person.step=0. if person.still else (-1. if person.step>=0 else 1.)*minf(13.,person.span)
			person.p=person.anchor+person.axis*person.step
			person.box=District.box(person.p,0,Vector2.ONE*.84)
			person.node.position=Vector3(person.p.x,0,person.p.y)

func occupied(id,limit):
	var a:Agent=agents[id]
	var center:Vector2=a.p
	for j in range(limit):
		if id==j:
			continue
		var other:Agent=agents[j]
		if center.distance_squared_to(other.p)<49 and District.overlap(a.box,other.box):
			return true
	return false

func physical_boxes(pos,radius=10.):
	var close=[]
	for a in agents:
		if pos.distance_squared_to(a.p)<radius*radius:
			close.append(a.box)
	for person in street.people:
		if pos.distance_squared_to(person.p)<radius*radius:
			close.append(person.box)
	return close

# Project slow queues onto the lateral axis. Prefer a gap bounded by two
# vehicles, then a clear shoulder. Validate the approach and exit at bike scale.
func filter_gap(a:Agent,m,player,guest,reserved):
	var side=a.forward.orthogonal()
	var bands=[]
	var lead=INF
	var reach=0.
	for i in range(-1,agents.size()):
		var o=agents[i] if i>=0 else null
		if i>=0 and (o.bike or o.v>3.6 or o.forward.dot(a.forward)<.78):
			continue
		if i<0 and (absf(m.speed)>3.6 or Vector2.UP.rotated(m.yaw).dot(a.forward)<.78):
			continue
		var delta=(m.pos if i<0 else o.p)-a.p
		var along=delta.dot(a.forward)
		if along<2.9 or along>12. or absf(delta.dot(side))>5.:
			continue
		var lo=INF
		var hi=-INF
		for corner in (player if i<0 else o.box):
			var x=(corner-a.p).dot(side)
			lo=minf(lo,x)
			hi=maxf(hi,x)
		bands.append(Vector2(lo-.54,hi+.54))
		lead=minf(lead,along)
		reach=maxf(reach,along+4.)
	if bands.is_empty():
		return false
	var tight=false
	var choices=[]
	for band in bands:
		if band.x<.38 and band.y>-.38:
			tight=true
		for other in bands:
			if other.x>band.y and other.x-band.y<2.7:
				choices.append((other.x+band.y)*.5)
	if not tight and choices.is_empty():
		return false
	if choices.is_empty():
		# Don't dive across another lane when a pair is too close.
		if bands.size()>1:
			return false
		var band=bands[0]
		choices=[band.x-.18,band.y+.18]
		if absf(choices[0])>absf(choices[1]):
			choices.reverse()
	for shift in choices:
		if absf(shift)>2.85:
			continue
		var clear=true
		var yaw=a.forward.angle()+PI*.5
		for k in range(1,ceili(reach/.55)+1):
			var distance=.55*k
			var p=a.p+a.forward*distance+side*shift*clampf(distance/maxf(.6,lead-3.25),0.,1.)
			if not fall_clear(a,p,District.box(p,yaw,a.size+Vector2(.20,.08)),player,guest,reserved):
				clear=false
				break
		if clear:
			a.detour=shift
			a.remaining=reach
			a.filtering=true
			return true
	return false

func set_pass(a:Agent,m,player):
	# Try a short, low-speed path around a parked car. Either side may be obstructed.
	var gap=m.pos-a.p
	var along=gap.dot(a.forward)
	if absf(m.speed)>.45 or along<=.3 or along>(8. if a.bike else 11.) or absf(gap.cross(a.forward))>3.95:
		return
	# Before committing to a slow pass, let cross traffic clear the junction.
	if not a.bike:
		for other in agents:
			if not other.bike:
				continue
			var delta=a.p-other.p
			if absf(delta.cross(other.forward))<11. and delta.dot(other.forward)>-3. and delta.dot(other.forward)<21.:
				return
	var normal=a.forward.orthogonal()
	var offset=gap.dot(normal)
	var half_width=0.
	for corner in player:
		half_width=maxf(half_width,absf((corner-m.pos).dot(normal)))
	var margin=half_width+a.size.x*.5+.56
	var preferred=1 if offset<.15 else -1
	# In the middle of a crossroad prefer the road centre over the kerb.
	# That leaves space for the oncoming cycle lane behind a stopped driver.
	if not a.bike and absf(offset)<.15:
		var centre=Vector2(roundf(a.p.x/72.),roundf(a.p.y/72.))*72.
		preferred=1 if (centre-a.p).dot(normal)>0 else -1
	for dir in [preferred,-preferred]:
		var amount=offset+margin*dir
		if absf(amount)>4.25:
			continue
		var ok=true
		for k in range(9):
			var p=a.p+normal*amount+a.forward*k*2.
			var b=District.box(p,a.forward.angle()+PI/2,a.size+Vector2(.36,.12))
			if district.blocked(b,p,[player]):
				ok=false
				break
			for person in street.people:
				if person.p.distance_squared_to(p)<18 and District.overlap(b,person.box):
					ok=false
					break
			if not ok:
				break
		if ok:
			a.detour=amount
			a.remaining=along+6.
			return

func clear_lane(a):
	if district.blocked(a.box,a.p):
		return false
	for person in street.people:
		if person.p.distance_squared_to(a.p)<18 and District.overlap(a.box,person.box):
			return false
	return true

func topple(a,normal,relative,mass):
	if not a.bike or a.fall!=null:
		return false
	var closing=maxf(0.,relative.dot(normal))
	var transfer=sqrt(closing*closing+.08*pow(relative.cross(normal),2))
	if transfer<1.45:
		return false
	a.fall=Fall.new(a,normal,transfer,mass)
	a.joining=false
	a.waiting=0.
	return true

func fall_clear(a:Agent,p,box,player,guest,reserved):
	if district.blocked(box,p,[player]) or (not guest.is_empty() and District.overlap(box,guest)):
		return false
	for step in reserved:
		if District.overlap(box,step):
			return false
	for other in agents:
		if other.node!=a.node and p.distance_squared_to(other.p)<49 and District.overlap(box,other.box):
			return false
	for person in street.people:
		if p.distance_squared_to(person.p)<16 and District.overlap(box,person.box):
			return false
	return true

func tumble(a:Agent,dt,player,guest,reserved):
	var f=a.fall
	# Prefer the impulse side. If space is crowded, try the free side once.
	if f.roll==0 and not f.lifting:
		if not fall_clear(a,a.p,f.bounds(a,a.p,2.05),player,guest,reserved):
			f.side*=-1
	var prev=[f.roll,f.rider_roll,f.spin,f.rider_spin,f.settled]
	f.simulate(dt)
	var width=f.width_needed()
	var next=a.p+f.velocity*dt
	var trial=f.bounds(a,next,width)
	if not fall_clear(a,next,trial,player,guest,reserved):
		next=a.p
		trial=f.bounds(a,next,width)
		if not fall_clear(a,next,trial,player,guest,reserved):
			# Don't swing a rider through a car, wall or passing pedestrian.
			f.roll=prev[0]
			f.rider_roll=prev[1]
			f.spin=prev[2]
			f.rider_spin=prev[3]
			f.settled=prev[4]
			f.ground_sound=false
			width=f.span
			next=a.p+f.velocity*dt
			trial=f.bounds(a,next,width)
			if not fall_clear(a,next,trial,player,guest,reserved):
				next=a.p
				trial=a.box
		if next==a.p:
			f.velocity=Vector2.ZERO
	f.span=width
	f.distance+=next.distance_to(a.p)
	a.p=next
	a.box=trial
	a.node.position=Vector3(next.x,0,next.y)
	f.pose()
	landed=landed or f.ground_sound
	if f.lifting and f.roll==0 and f.rider_roll==0:
		# Walk the machine back into the lane without teleporting onto another car.
		a.fall=null
		a.joining=true
		a.s=a.curve.get_closest_offset(a.p)
		a.shift=0.
		a.remaining=0.

func merge_car(a:Agent,dt,player,guest,reserved):
	# Pull forward along a tangent-matched curve instead of sliding sideways.
	if a.merge==null:
		var offset=a.p.distance_to(a.curve.sample_baked(a.s))
		a.s=fposmod(a.s+clampf(4.+offset*1.6,4.,12.),a.curve.get_baked_length())
		var end=a.curve.sample_baked(a.s)
		var tangent=(a.curve.sample_baked(fposmod(a.s+.33,a.curve.get_baked_length()))-end).normalized()
		a.exit_heading=tangent
		var reach=maxf(.7,end.distance_to(a.p)*.36)
		a.merge=Curve2D.new()
		a.merge.bake_interval=.08
		a.merge.add_point(a.p,Vector2.ZERO,a.forward*reach)
		a.merge.add_point(end,-tangent*reach)
		a.travelled=0.
	var length=a.merge.get_baked_length()
	var speed=move_toward(a.v,2.8,dt*1.7)
	var step=minf(length,a.travelled+dt*speed)
	var point=a.merge.sample_baked(step)
	var heading=(a.merge.sample_baked(minf(length,step+.08))-a.merge.sample_baked(maxf(0,step-.08))).normalized()
	if step>=length:
		heading=a.exit_heading
	var angle=rotate_toward(a.forward.angle(),heading.angle(),dt*1.25)
	var box=District.box(point,angle+PI/2,a.size)
	if not fall_clear(a,point,box,player,guest,reserved):
		a.v=0.
		return
	a.p=point
	a.v=speed
	a.forward=Vector2.from_angle(angle)
	a.box=box
	a.node.position=Vector3(point.x,0,point.y)
	a.node.rotation.y=-angle-PI/2
	a.travelled=step
	if step>=length and absf(a.forward.angle_to(heading))<.002:
		a.joining=false
		a.merge=null

func rejoin(a:Agent,dt,player,guest,reserved):
	if not a.bike:
		merge_car(a,dt,player,guest,reserved)
		return
	var target=a.curve.sample_baked(a.s)
	var next=a.p.move_toward(target,dt*1.45)
	var tangent=(a.curve.sample_baked(fposmod(a.s+.33,a.curve.get_baked_length()))-target).normalized()
	var angle=rotate_toward(a.forward.angle(),tangent.angle(),dt*1.6)
	var box=District.box(next,angle+PI/2,a.size)
	if not fall_clear(a,next,box,player,guest,reserved):
		return
	a.p=next
	a.box=box
	a.forward=Vector2.from_angle(angle)
	a.node.position=Vector3(next.x,0,next.y)
	a.node.rotation.y=-angle-PI/2
	a.joining=next!=target or absf(a.forward.angle_to(tangent))>.001

func add_near(a:Agent,m):
	if m.pos.distance_squared_to(a.p)<100:
		near_agents.append(a)
		bodies.append(a.box)
		labels.append("Motorcycle" if a.bike else ("Rickshaw" if a.rick else "Car"))

func anticipate(a:Agent,m,dt,guest,reserved):
	var gap:Vector2=m.pos-a.p
	a.pause_line=maxf(0.,a.pause_line-dt)
	a.evade_time=maxf(0.,a.evade_time-dt)
	if gap.length_squared()>32.*32. or m.speed<1.:
		a.trailing=false
		return
	var speed=m.travel_axis()*m.speed
	var along=gap.dot(a.forward)
	var lateral=absf(gap.cross(a.forward))
	# An overtake has a trailing phase, a shared direction and a completed pass.
	var lead=(m.SIZE[m.model].y+a.size.y)*.5
	if speed.normalized().dot(a.forward)>.78 and speed.dot(a.forward)>a.v+.3 and lateral<5.8:
		if along< -lead:
			a.trailing=true
		elif a.trailing and along>lead:
			if a.pause_line<=0.:
				remarks.append([a.node,"pass"])
				a.pause_line=7.
			a.trailing=false
	else:
		a.trailing=false
	if not a.bike or a.evade_time>0 or a.remaining>0. or a.v<1.5:
		return
	var relative=speed-a.forward*a.v
	var t=-gap.dot(relative)/maxf(.01,relative.length_squared())
	if t<.34 or t>1.65:
		return
	var near=gap+relative*t
	if near.length()>1.75:
		return
	# Test a lateral escape on the actual curved road, including the recovery margin.
	var side=a.forward.orthogonal()
	var first=-1. if near.dot(side)>0 else 1.
	for direction in [first,-first]:
		var aim=direction*2.24
		var free=true
		for j in range(1,6):
			var when=t*j/5.
			var point=a.curve.sample_baked(fposmod(a.s+a.v*when,a.curve.get_baked_length()))
			point+=side*move_toward(a.shift,aim,2.85*when)
			var box=District.box(point,a.forward.angle()+PI/2,Vector2(1.06,2.1))
			if not fall_clear(a,point,box,District.box(m.pos+speed*when,m.yaw,m.SIZE[m.model]),guest,reserved):
				free=false
				break
		if free:
			a.evade_time=t+.57
			a.escape=aim
			return
	# No shoulder available. Brake if the conflict is in front of the rider.
	if along>0:
		a.slow=.54

# A near miss or a lane change alone is silent. Arm on deceleration,
# consume once at rest, and discard if the obstruction clears or we collide.
func blocked_rider(a:Agent,blocked,previous):
	if not blocked or a.fall!=null:
		a.braking_for_player=false
	elif previous>1. and a.v<previous:
		a.braking_for_player=true
	elif a.braking_for_player and a.v<=.05:
		a.braking_for_player=false
		if a.pause_line<=0.:
			remarks.append([a.node,"blocked"])
			a.pause_line=8.

# Traffic still follows a path, but the driver asks the engine for a
# bounded acceleration. Heavy vehicles have lower gearing and longer shifts.
func drive_rate(a:Agent,dt,desired):
	if a.bike:
		return 8.4 if desired<a.v else 4.4
	var truck=a.mass>2400.
	var wheels=a.v/(.49 if truck else .306)*9.5493
	var final=6.55 if truck else 4.24
	var ratios=[3.52,2.15,1.46,1.02,.79]
	var idx=a.ratio_index
	var rev=wheels*final*ratios[idx]
	var delay=maxf(0.,a.shifting-dt)
	if delay==0. and idx<4 and rev>(2550. if truck else 3700.):
		idx+=1
		delay=.38 if truck else .19
	elif delay==0. and idx>0 and rev<(1200. if truck else 1550.):
		idx-=1
		delay=.17
	a.ratio_index=idx
	a.shifting=delay
	a.rpm=maxf(950.,wheels*final*ratios[idx])
	var health=1.-.005*minf(100.,a.damage[0]+a.damage[1]+a.damage[2]+a.damage[3])
	if desired<a.v:
		return (4.35 if truck else 4.9)*(.8+.2*health)
	var kw=175. if truck else (14. if a.rick else 73.)
	var torque=minf(kw*9549.3/a.rpm,740. if truck else (27. if a.rick else 134.))
	var drive=torque*final*ratios[idx]*.86/(.49 if truck else .306)
	var output=drive*health/a.mass*(.37 if delay>0 else 1.)
	return clampf(output-.14-.0003*a.v*a.v,.12,1.8)

func advance(dt,m,guest=PackedVector2Array(),reserved=[]):
	# Existing circuit vehicles have priority at crossing points. Bikes brake later.
	landed=false
	horn_delay=maxf(0.,horn_delay-dt)
	remarks.clear()
	bike_contacts.clear()
	car_contacts.clear()
	bodies.clear()
	labels.clear()
	near_agents.clear()
	street.advance(dt,m,guest,reserved,agents)
	var player=m.footprint()
	for i in range(agents.size()):
		var a:Agent=agents[i]
		a.caution=maxf(0.,a.caution-dt)
		var waiting=a.joining and a.caution>0. and a.merge==null and a.p.distance_squared_to(m.pos)<100 and absf(m.speed)<.5
		if a.hit or a.rest>0. or waiting:
			a.rest=maxf(0.,a.rest-dt)
			add_near(a,m)
			continue
		if a.fall!=null or a.joining:
			if a.fall!=null:
				tumble(a,dt,player,guest,reserved)
			else:
				rejoin(a,dt,player,guest,reserved)
			add_near(a,m)
			continue
		anticipate(a,m,dt,guest,reserved)
		var next:Agent=agents[a.next]
		var length=a.curve.get_baked_length()
		var ahead=fposmod(next.s-a.s,length)
		var gap=m.pos-a.p
		var crossing_limit=INF
		var range_to_car=gap.dot(a.forward)
		var width=1.48 if a.bike else 3.95
		if a.bike:
			a.look_gap-=dt
			if a.remaining<=0.:
				a.filtering=false
				if a.look_gap<=0. and absf(a.shift)<.02 and a.evade_time<=0.:
					a.look_gap=.24
					filter_gap(a,m,player,guest,reserved)
		else:
			a.horn_wait=maxf(0.,a.horn_wait-dt)
			var queued=a.v<1.6 and (ahead<8.5 or (range_to_car>0 and range_to_car<12. and absf(gap.cross(a.forward))<2.55 and absf(m.speed)<2.))
			a.impatient=(a.impatient+dt) if queued else 0.
			if a.impatient>.85 and a.horn_wait<=0 and horn_delay<=0 and gap.length_squared()<22.*22.:
				remarks.append([a.node,"hurry"])
				a.horn_wait=16.
				horn_delay=6.
		if a.waiting>1.55 and is_zero_approx(a.shift) and a.remaining<=0.:
			set_pass(a,m,player)
			a.waiting=0.
		var player_first=range_to_car<ahead and range_to_car>0. and range_to_car<14. and absf(gap.cross(a.forward))<1.32
		if a.remaining<=0 and gap.length_squared()<324 and range_to_car>=0 and absf(gap.cross(a.forward))<width:
			var stand_off=3.7 if not a.bike and absf(m.speed)<.45 else 0.
			ahead=minf(ahead,range_to_car-stand_off)
		var headway=4. if a.bike else maxf(6.,(a.size.y+next.size.y)*.5+1.)
		var desired=clampf((ahead-headway)*(1.5 if a.bike else .9),0,a.cruise)
		var behind_player=desired
		if a.bike and player_first and range_to_car<4.08:
			desired=0.
		if not a.bike:
			desired*=1.-.003*minf(100.,a.damage.max())
		if a.bike:
			var lead=a.curve.sample_baked(fposmod(a.s+11.,length))
			if absf(a.forward.angle_to(lead-a.p))>.28:
				desired=minf(desired,7.5)
			# A rider can pass a slower car through a clear gap. Yield to a crossing vehicle.
			for j in range(agents.size()):
				if j==i:
					continue
				var other:Agent=agents[j]
				var delta:Vector2=other.p-a.p
				if delta.length_squared()>506.:
					continue
				var distance=delta.dot(a.forward)
				# Leave a gap beside a crossing vehicle. Braking right up
				# against its flank can lock both vehicles on the next tick.
				if not other.bike and distance>1.6 and absf(a.forward.dot(other.forward))<.28:
					var approaching=-delta.dot(other.forward)
					var reach=(a.size.x+other.size.y)*.5+.45
					if approaching>-reach and approaching<reach+other.v*minf(1.25,distance/maxf(a.v,3.)):
						var stop_line=maxf(0.,distance-(a.size.y+other.size.x)*.5-.45)
						desired=minf(desired,sqrt(9.*stop_line))
						crossing_limit=minf(crossing_limit,stop_line/dt)
				if not other.bike and other.remaining>0. and absf(other.forward.dot(a.forward))<.5:
					if distance>0. and distance<21. and absf(delta.cross(a.forward))<8. and delta.dot(other.forward)<3.:
						desired=minf(desired,maxf(0.,(distance-9.)*1.3))
				if delta.length_squared()>225 or distance<=0:
					continue
				if a.filtering and not other.bike and other.forward.dot(a.forward)>.78:
					continue
				if absf(delta.cross(a.forward))<(1.44 if not other.bike else .93):
					if i>j or other.forward.dot(a.forward)>.5:
						desired=minf(desired,maxf(0.,(distance-3.8)*1.4))
		var target=a.detour if a.remaining>0 else 0.
		if a.slow>0:
			desired=0.
			a.slow-=dt
		var evading=a.evade_time>0.
		if evading:
			target=a.escape
		var prev_shift=a.shift
		a.shift=move_toward(a.shift,target,dt*(2.85 if evading else (2.05 if a.filtering else 1.37)))
		if a.remaining>0:
			desired=minf(desired,1.3 if absf(a.shift-target)>.12 else 4.8)
		var previous_speed=a.v
		a.v=move_toward(a.v,desired,dt*drive_rate(a,dt,desired))
		a.v=minf(a.v,crossing_limit)
		var start=a.s
		a.s=fposmod(start+a.v*dt,length)
		place(a)
		var touches_car=a.p.distance_squared_to(m.pos)<49 and District.overlap(a.box,player)
		var stop=touches_car or occupied(i,agents.size())
		if not stop and not guest.is_empty() and District.overlap(a.box,guest):
			stop=true
		if not stop and (gap.length_squared()<324 or not guest.is_empty()):
			for step in reserved:
				if District.overlap(a.box,step):
					stop=true
					break
		if not stop and (street.has_visitors or not is_zero_approx(a.shift) or not is_zero_approx(prev_shift)):
			stop=not clear_lane(a)
		if stop:
			if touches_car and not a.bike and a.v>.12 and reserved.is_empty():
				car_contacts.append({"agent":a,"axis":District.contact_axis(player,a.box),"velocity":a.forward*a.v})
			if touches_car and a.bike:
				var axis=District.contact_axis(player,a.box)
				var relative=m.travel_axis()*m.speed-a.forward*a.v
				if topple(a,axis,relative,m.mass()):
					bike_contacts.append({"axis":axis,"relative":relative,"node":a.node})
			a.shift=prev_shift
			a.s=start
			a.v=0
			place(a)
		elif a.remaining>0:
			a.remaining=maxf(0.,a.remaining-a.v*dt)
		if not a.bike and a.remaining>0. and not stop:
			a.node.rotation.y+=clampf((prev_shift-a.shift)/maxf(.001,dt)*.12,-.2,.2)
		if a.bike:
			var blocked=player_first and not stop and not evading and a.remaining<=0. and (desired>=behind_player or range_to_car<4.08)
			blocked_rider(a,blocked,previous_speed)
			if a.fall==null:
				var lean=clampf((prev_shift-a.shift)*3.5,-.19,.19)
				for child in a.parts:
					if lean!=0. or child.rotation.z!=0.:
						child.rotation.z=lerpf(child.rotation.z,lean,minf(1.,dt*9))
		a.waiting=a.waiting+dt if a.v<.25 else 0.
		add_near(a,m)
	for person in street.people:
		if person.p.distance_squared_to(m.pos)<64:
			bodies.append(person.box)
			labels.append("Pedestrian")
	return bodies
