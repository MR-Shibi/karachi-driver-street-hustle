extends RefCounted
## A clockwise outer loop and a second, independent left-side circuit.
const District=preload("res://scripts/district.gd")
var agents=[]
var circuits=[]
var bodies=[]
var world
var labels=[]
var near_agents=[]
const Fall=preload("res://scripts/bike_fall.gd")
var landed=false
var bike_contacts=[]
var car_contacts=[]
var street
const Bikes=preload("res://scripts/bikes.gd")

var district
func _init(art,layout=null):
	district=layout if layout else District.new()
	world=art
	street=preload("res://scripts/kerbside.gd").new(art)
	street.layout=district
	for index in range(2):
		var curve=Curve2D.new()
		var rect=Rect2(-75,-75,150,150) if index==0 else Rect2(3,-69,66,138)
		var p=rect.position
		var b=rect.end
		var r=6
		var points=[Vector2(p.x+r,p.y),Vector2(b.x-r,p.y),Vector2(b.x,p.y+r),Vector2(b.x,b.y-r),Vector2(b.x-r,b.y),Vector2(p.x+r,b.y),Vector2(p.x,b.y-r),Vector2(p.x,p.y+r)]
		for k in range(9):
			var i=k%8 if index==0 else posmod(8-k,8)
			var dir=[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP][i/2]
			var left=-dir*3.35 if i%2==0 else Vector2.ZERO
			var right=dir*3.35 if i%2==1 else Vector2.ZERO
			curve.add_point(points[i],left if index==0 else right,right if index==0 else left)
		curve.bake_interval=0.35
		circuits.append(curve)
		for i in range(4):
			var along=curve.get_baked_length()*(i+0.4)/4.0
			var node=build_vehicle(i)
			var obj={"node":node,"curve":curve,"s":along,"v":0.,"cruise":5.4+i*0.7,"rick":i%2==0}
			obj.bike=false
			obj.mass=440. if obj.rick else 1230.
			obj.damage=[0,0,0,0]
			obj.finish=node.get_meta("finish")
			obj.stationary=false
			obj.size=Vector2(1.41,2.56) if obj.rick else Vector2(1.82,4.22)
			obj.home=curve.get_baked_length()*(i+(.24 if index==1 else .63))/4.
			obj.next=index*4+(i+1)%4
			agents.append(obj)
	for lane in range(2):
		var circuit=Bikes.make_path(1 if lane==0 else -1)
		circuits.append(circuit)
		for j in range(3):
			var id=lane*3+j
			var start=180. if lane==0 else 39.
			var s=start+circuit.get_baked_length()*j/3.
			agents.append({"node":Bikes.rig(world,id),"curve":circuit,"s":s,"home":s,
				"bike":true,"rick":false,"size":Vector2(.80,1.94),"next":8+lane*3+(j+1)%3,
				"v":0.,"cruise":[14.6,12.8,15.6,15.4,13.2,14.1][id]})
	reset()

func build_vehicle(index):
	var auto=world.part(world)
	var rick=index%2==0
	var paint=["18a481","ba4c37","f89a20","9abdd0"][index]
	var length=2.54 if rick else 4.18
	var w=1.37 if rick else 1.73
	var skin=world.traffic_skin(auto,Vector2(w,length),paint)
	world.piece(auto,Vector3(0,1.15,0.12),Vector3(w-0.14,0.79,length-0.88),"30414a")
	world.piece(auto,Vector3(0,1.57,0.12),Vector3(w-0.06,0.12,length-0.79),"f8c264" if rick else paint)
	for side in [-1,1]:
		world.piece(auto,Vector3(side*w/2,1.14,0.18),Vector3(0.08,0.81,0.09),paint)
		for end in [-1,1]:
			world.piece(auto,Vector3(side*(w/2-0.195),0.64,end*length/2),Vector3(0.27,0.134,0.04),"ffe497" if end==-1 else "ba3728")
			if rick and end==-1 and side<0:
				continue
			world.piece(auto,Vector3(side*(w/2-0.04) if end>0 or not rick else 0,0.32,end*(length/2-0.46)),Vector3(0.63,0.22,0.63),"162635",Vector3(0,0,PI/2),world.tube)
	if rick:
		world.piece(auto,Vector3(0,1.19,0.97),Vector3(w,0.83,0.08),"e7b356")
	auto.set_meta("finish",world.traffic_finish(auto,skin,Vector2(w,length)))
	return auto

func place(agent):
	var curve=agent.curve
	var pos=curve.sample_baked(agent.s)
	var dir=(curve.sample_baked(fposmod(agent.s+0.33,curve.get_baked_length()))-pos).normalized()
	pos+=dir.orthogonal()*agent.shift
	agent.node.position=Vector3(pos.x,0,pos.y)
	agent.node.rotation.y=-dir.angle()-PI/2
	agent.p=pos
	agent.forward=dir
	agent.box=District.box(pos,-agent.node.rotation.y,agent.size)

func reset(m=null):
	for i in range(agents.size()):
		var agent=agents[i]
		if agent.bike:
			Fall.reset_pose(agent)
		agent.hit=false
		agent.rest=0.
		agent.caution=0.
		agent.merge=null
		agent.fall=null
		agent.joining=false
		agent.shift=0.
		agent.detour=0.
		agent.remaining=0.
		agent.waiting=0.
		agent.s=agent.home
		agent.v=0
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
	var a=agents[id]
	for j in range(limit):
		if id==j:
			continue
		var other=agents[j]
		if a.p.distance_squared_to(other.p)<49 and District.overlap(a.box,other.box):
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

func set_pass(a,m,player):
	# Try a short, low-speed path around a parked car. Either side may be obstructed.
	var gap=m.pos-a.p
	var along=gap.dot(a.forward)
	if absf(m.speed)>.45 or along<=.3 or along>8. or absf(gap.cross(a.forward))>3.95:
		return
	var normal=a.forward.orthogonal()
	var offset=gap.dot(normal)
	var half_width=0.
	for corner in player:
		half_width=maxf(half_width,absf((corner-m.pos).dot(normal)))
	var margin=half_width+a.size.x*.5+.56
	var preferred=1 if offset<.15 else -1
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
				if person.p.distance_squared_to(p)<10 and District.overlap(b,person.box):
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
		if person.p.distance_squared_to(a.p)<12 and District.overlap(a.box,person.box):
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

func fall_clear(a,p,box,player,guest,reserved):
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

func tumble(a,dt,player,guest,reserved):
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

func merge_car(a,dt,player,guest,reserved):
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

func rejoin(a,dt,player,guest,reserved):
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

func add_near(a,m):
	if m.pos.distance_squared_to(a.p)<100:
		near_agents.append(a)
		bodies.append(a.box)
		labels.append("Motorcycle" if a.bike else ("Rickshaw" if a.rick else "Car"))

func advance(dt,m,guest=PackedVector2Array(),reserved=[]):
	# Existing circuit vehicles have priority at crossing points. Bikes brake later.
	landed=false
	bike_contacts.clear()
	car_contacts.clear()
	bodies.clear()
	labels.clear()
	near_agents.clear()
	street.advance(dt,m,guest,reserved,agents)
	var player=m.footprint()
	for i in range(agents.size()):
		var a=agents[i]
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
		var next=agents[a.next]
		var length=a.curve.get_baked_length()
		var ahead=fposmod(next.s-a.s,length)
		var gap=m.pos-a.p
		var range_to_car=gap.dot(a.forward)
		var width=1.48 if a.bike else 3.95
		if a.waiting>1.55 and is_zero_approx(a.shift):
			set_pass(a,m,player)
			a.waiting=0.
		if a.remaining<=0 and gap.length_squared()<324 and range_to_car>=0 and absf(gap.cross(a.forward))<width:
			ahead=minf(ahead,range_to_car)
		var desired=clampf((ahead-(4. if a.bike else 6.))*(1.5 if a.bike else .9),0,a.cruise)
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
				var other=agents[j]
				var delta=other.p-a.p
				var distance=delta.dot(a.forward)
				if delta.length_squared()>225 or distance<=0:
					continue
				if absf(delta.cross(a.forward))<(1.44 if not other.bike else .93):
					if i>j or other.forward.dot(a.forward)>.5:
						desired=minf(desired,maxf(0.,(distance-3.8)*1.4))
		var target=a.detour if a.remaining>0 else 0.
		var prev_shift=a.shift
		a.shift=move_toward(a.shift,target,dt*1.37)
		if a.remaining>0:
			desired=minf(desired,1.3 if absf(a.shift-target)>.12 else 4.8)
		a.v=move_toward(a.v,desired,dt*((8.4 if a.bike else 4.9) if desired<a.v else (4.4 if a.bike else 1.8)))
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
				var relative=Vector2.UP.rotated(m.yaw)*m.speed-a.forward*a.v
				if topple(a,axis,relative,m.MASS[m.model]):
					bike_contacts.append({"axis":axis,"relative":relative,"node":a.node})
			a.shift=prev_shift
			a.s=start
			a.v=0
			place(a)
		elif a.remaining>0:
			a.remaining=maxf(0.,a.remaining-a.v*dt)
		a.waiting=a.waiting+dt if a.v<.25 else 0.
		add_near(a,m)
	for person in street.people:
		if person.p.distance_squared_to(m.pos)<64:
			bodies.append(person.box)
			labels.append("Pedestrian")
	return bodies
