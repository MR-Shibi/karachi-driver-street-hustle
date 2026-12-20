extends RefCounted
const District = preload("res://scripts/district.gd")
const TITLES = ["White hatch","Touring sedan","Studio van","Sahil Turbo","Falcon GT"]
const SIZE = [Vector2(1.70,3.82),Vector2(1.81,4.54),Vector2(2.04,5.10),Vector2(1.84,4.36),Vector2(1.92,4.78)]
const BASE = [2.45,2.72,3.10,2.65,2.86]
const MASS = [975,1280,2160,1230,1500]
# kW, peak crank torque (Nm), tyre radius (m) and final drive.
const KW=[40.,82.,78.,125.,193.]
const TORQUE=[75.,153.,185.,222.,320.]
const TYRE=[.28,.308,.34,.313,.332]
const FINAL=[4.45,4.12,4.85,4.1,3.92]
const RATIOS=[3.55,2.12,1.48,1.13,.88,.71]
const GRIP=[6.6,7.5,5.7,8.65,9.35]
const CDA=[.64,.61,1.35,.63,.59]
const BRAKE = [6.2,7.6,5.4,8.6,9.6]
const LOCK = [.695,.665,.63,.685,.645]
# Original 0.10 steering curve in radians. The longer wheelbases have
# their own lock and taper so they can hold a tight urban line too.
const ROAD_LOCK=[.61,.64,.63,.645,.64]
const TAPER=[.009,.0084,.011,.008,.0076]
var slip=0.0
var drift_time=0.0
var drifting=false

func travel_axis():
	return Vector2.UP.rotated(yaw-slip)

func reset_slide():
	slip=0.
	drifting=false
	drift_time=0.

func steering_limit(v):
	var road=ROAD_LOCK[model]/(1.+TAPER[model]*v*v)
	return lerpf(LOCK[model],road,smoothstep(3.5,7.,v))
const SPEED = [70./3.6,80./3.6,12.5,104./3.6,125./3.6]
var load_kg=0.
var rpm=850.
var ratio_index=0
var shift=0.
var lights_override=-1
static var times={}

func time_to_forty(id):
	if not times.has(id):
		var test=get_script().new()
		test.set_pose(id,Vector2.ZERO)
		var ticks=0
		while test.speed<40./3.6 and ticks<1800:
			test.tick(1./60.,0,true,false,false)
			ticks+=1
		times[id]=ticks/60.
	return times[id]

func headlights(night):
	return night if lights_override<0 else lights_override==1

func transmission(dt,throttle):
	var wheel=absf(speed)*9.5493/ TYRE[model]*FINAL[model]
	shift=maxf(shift-dt,0.)
	if gear<0 or absf(speed)<.1:
		ratio_index=0
	elif shift==0.:
		var rev=wheel*RATIOS[ratio_index]
		if rev> (5300. if throttle else 3800.) and ratio_index<5:
			ratio_index+=1
			shift=.18
		elif rev< (2450. if throttle else 1550.) and ratio_index>0:
			ratio_index-=1
			shift=.14
	var ratio=RATIOS[ratio_index]*FINAL[model]
	# Torque converter lets the crank spin up from rest without stalling.
	rpm=lerpf(rpm,clampf(wheel*RATIOS[ratio_index],1900. if throttle else 850.,6600.),1.-exp(-dt*19.))
	var curve=1.-.23*pow((rpm-3700.)/2850.,2)
	var torque=minf(TORQUE[model]*curve,KW[model]*9549.3/rpm)
	var thrust=torque*ratio*.88*power()/TYRE[model]
	# Extra passenger load is distributed across both axles. Only a
	# fraction transfers to the driven wheels at launch.
	return minf(thrust,GRIP[model]*(MASS[model]+.5*load_kg)*.8)*(.28 if shift>0. else 1.)

func mass():
	return float(MASS[model])+load_kg

var model = 0
var pos = Vector2(-3,75)
var yaw = 0.0
var speed = 0.0
var steer = 0.0
var input_lock=0.
var last_axis=0
var distance = 0.0
var accel = 0.0
var spin = 0.0
var gear = 1
var reverse_hold=0.
var auto_back=false
var braking=false
const REVERSE_DELAY=.38

func cancel_pedal():
	reverse_hold=0.
	braking=false

func select_gear(value):
	cancel_pedal()
	auto_back=false
	gear=value

# Automatic reverse requires a continuous hold at rest.
func drive(dt,axis,forward,back,hand,map=null,others=[]):
	braking=back or hand
	var power_on=forward and not back
	if hand or (forward and back):
		reverse_hold=0.
		power_on=false
	elif back:
		if speed>0. or wait>0.:
			reverse_hold=0.
		elif speed==0. and not auto_back:
			reverse_hold+=dt
			if reverse_hold>=REVERSE_DELAY:
				gear=-1
				auto_back=true
		if auto_back and speed<=0.:
			power_on=true
			braking=false
	else:
		reverse_hold=0.
		if auto_back and (forward or speed==0.):
			if speed!=0.:
				braking=true
				power_on=false
			else:
				select_gear(1)
	tick(dt,axis,power_on,braking,hand,map,others)

var impact = false
var wait = 0.0
var contact = ""
var struck = -1
var parking_hit=null
var hit_speed = 0.0
var stopped_gear = 0
var normal=Vector2.ZERO
var incoming=Vector2.ZERO
var incoming_spin=0.
var time_used=0.
var rejected=PackedVector2Array()
var damage=[0,0,0,0]

func condition_percent():
	return 100-mini(100,damage[0]+damage[1]+damage[2]+damage[3])

func power():
	return .52+.48*condition_percent()*.01

func dent(axis,velocity,other_mass):
	# Approximate dissipated energy per unit of vehicle mass. A glancing scrape
	# couples only a fraction of tangential speed. A wall has infinite mass.
	var closing=maxf(0.,velocity.dot(axis))
	var tangent=velocity.cross(axis)
	var share=1. if other_mass==INF else other_mass/(mass()+other_mass)
	var energy=.5*(closing*closing+.075*tangent*tangent)*share
	if energy<.65:
		return -1
	var side=posmod(roundi(Vector2.UP.rotated(yaw).angle_to(axis)/(PI*.5)),4)
	damage[side]=mini(100,damage[side]+maxi(1,roundi(energy*.48)))
	return side
var dips=[0.,0.,0.,0.]
var drop=0.
var pitch=0.
var roll=0.
var rattle=0.
var rough_hit=false

func set_pose(i,p,angle=0.0):
	model=i
	ratio_index=0
	shift=0.
	rpm=850.
	load_kg=0.
	damage=[0,0,0,0]
	normal=Vector2.ZERO
	incoming=Vector2.ZERO
	pos=p
	yaw=angle
	speed=0
	steer=0
	reset_slide()
	input_lock=0.
	last_axis=0
	select_gear(1)
	wait=0
	accel=0
	impact=false
	contact=""
	struck=-1
	hit_speed=0.
	stopped_gear=0
	dips.fill(0.)
	drop=0.
	pitch=0.
	roll=0.
	rattle=0.
	rough_hit=false
	scrape_time=0.
	scraping=false

func follow_road(road,dt):
	var forward=Vector2.UP.rotated(yaw)*(BASE[model]/2.)
	var right=Vector2.RIGHT.rotated(yaw)*(SIZE[model].x/2.-.055)
	var peak=0.
	for k in range(4):
		var wheel=pos+(forward if k<2 else -forward)+(right if k%2 else -right)
		dips[k]=road.dip(wheel)
		peak=maxf(peak,dips[k])
	rattle=maxf(0.,rattle-dt)
	rough_hit=peak>.043 and absf(speed)>5. and rattle==0.
	if rough_hit:
		rattle=.68
		speed*=[.962,.977,.962,.97,.982][model]
	var filter=1.-exp(-dt*[18.,12.,18.,16.,10.][model])
	var front=dips[0]+dips[1]
	var rear=dips[2]+dips[3]
	drop=lerpf(drop,(front+rear)*.25,filter)
	pitch=lerpf(pitch,(rear-front)/BASE[model]*.6,filter)
	roll=lerpf(roll,(dips[0]+dips[2]-dips[1]-dips[3])/SIZE[model].x*.55,filter)

func footprint():
	return District.box(pos,yaw,SIZE[model])

var scrape_time=0.
var scraping=false

func tick(dt, axis, gas, brake, hand, map=null, others=[]):
	# No repeated nudging or repeat penalties while holding the same pedal.
	if not gas or stopped_gear!=gear:
		stopped_gear=0
	time_used=0.
	var before = speed
	var v=absf(speed)
	var v2=v*v
	scrape_time=maxf(0.,scrape_time-dt)
	scraping=false
	# Track the wheel as a fraction of available grip. Fast centring and
	# counter-steer prevent long key tails, especially when braking into a bend.
	# Small taps stay precise. A held key takes up lock quickly, and a
	# direction change unwinds the old lock first. Taper on fast roads.
	var fast=smoothstep(5.,18.,v)
	var limit=steering_limit(v)
	# One continuous ramp rather than a sudden 2.6x increase after a tap.
	# Give lane corrections more travel below 20 km/h, keep parking lock
	# and reach full deflection within ten 60 Hz ticks at junction speed.
	var fine=smoothstep(2.8,4.,v)*(1.-smoothstep(5.55,7.,v))
	var base_rate=lerpf(5.25,6.65,smoothstep(3.,6.8,v))
	var steering_rate=lerpf(lerpf(base_rate,5.55,fast),3.55,fine)
	if axis==0 or axis*input_lock<0.:
		steering_rate=12.5
	if last_axis==0 and input_lock==0. and steer!=0.:
		input_lock=clampf(steer/limit,-1.,1.)
	last_axis=axis
	input_lock=move_toward(input_lock,float(axis),dt*steering_rate)
	var progressive=lerpf(lerpf(.42,.58,fast),.82,fine)
	steer=limit*input_lock*(1.-progressive*(1.-absf(input_lock)))
	# Turning with the handbrake rotates the body further than its
	# velocity vector. Releasing it progressively hooks the rear back up.
	var old_slip=slip
	var opposite=axis*slip<0.
	drifting=hand and axis!=0 and speed>(5.4 if drifting else 7.) and not opposite and wait<=0.
	var slide_target=axis*.46*smoothstep(5.,11.,speed) if drifting else 0.
	slip=move_toward(slip,slide_target,dt*(2.6 if opposite else (1.7 if drifting else 1.14)))
	drift_time=drift_time+dt if drifting else 0.
	wait=maxf(0,wait-dt)
	var throttle=gas and not (hand or brake) and wait==0. and stopped_gear==0
	var force=transmission(dt,throttle)
	var resistance=.014*9.81*mass()+.6125*CDA[model]*v2
	var utilisation=absf(steer)/limit
	if hand or brake:
		var decel=BRAKE[model]*sqrt(MASS[model]/mass())*(.86+.0014*condition_percent())
		var available=sqrt(1.-.65*utilisation*utilisation)
		var rate=minf(9.8,decel*(1.12 if hand else 1.))*available
		if drifting:
			rate=lerpf(2.8,rate,smoothstep(.4,1.,drift_time))
		speed=move_toward(speed,0.,dt*rate)
	else:
		# An ordinary bend should carry speed. Reserve big losses for
		# the handbrake instead of actively slowing on every held turn.
		var scrub=smoothstep(8.5,11.5,v)*smoothstep(.55,1.,utilisation)
		if throttle:
			var target=SPEED[model]*(.7+.003*condition_percent()) if gear>0 else -3.6
			var rate=(force*(1. if gear>0 else .72)-resistance)/mass()
			speed=move_toward(speed,target,dt*maxf(0.,rate)*(1.-.77*scrub))
		else:
			speed=move_toward(speed,0.,dt*(resistance/mass()+.28+v*.017))
		speed=move_toward(speed,0.,dt*.46*scrub)
		steer=clampf(steer,-steering_limit(absf(speed)),steering_limit(absf(speed)))
	accel = lerpf(accel,(speed-before)/dt,minf(dt*9.0,1))
	var arc = speed*dt
	var offset = BASE[model]*0.5
	var course_turn=tan(steer)*arc/BASE[model]
	var delta=course_turn+slip-old_slip
	var course=yaw-old_slip
	# Bound the displacement of the fastest corner, even with an unusually long tick.
	var steps = maxi(1,ceili((absf(arc)+absf(course_turn)*offset+absf(delta)*SIZE[model].length()*.5)/.14))
	impact=false
	parking_hit=null
	hit_speed=0.
	if is_zero_approx(arc):
		reset_slide()
		return
	for i in range(steps):
		var turn=delta/steps
		var travel=arc/steps
		var bend=course_turn/steps
		var next=pos+Vector2.UP.rotated(course+bend*.5)*travel+(Vector2.UP.rotated(course+bend)-Vector2.UP.rotated(course))*offset
		var corners=District.box(next,yaw+turn,SIZE[model])
		if map and map.blocked(corners,next,others):
			# Only slide along a flat kerb face. The redirected substep
			# still has to clear every wall, prop and dynamic obstacle.
			if absf(speed)>.65 and map.describe(corners,next)=="Kerb":
				var face=map.surface_normal(corners,next)
				if glide(map,others,corners,face,travel,turn,dt/steps,next):
					reset_slide()
					course=yaw
					delta=course_turn
					continue
			time_used=dt*i/steps
			rejected=corners
			hit_speed=absf(speed)
			impact=contact=="" or hit_speed>0.8
			contact=map.describe(corners,next)
			struck=-1
			for j in range(others.size()):
				if District.overlap(corners,others[j]):
					struck=j
					break
			parking_hit=map.parked_at(corners,next)
			normal=District.contact_axis(corners,others[struck]) if struck>=0 else map.surface_normal(corners,next)
			incoming=(next-pos)/(dt/steps)
			incoming_spin=delta/dt
			if normal.is_zero_approx():
				normal=incoming.normalized()
			stopped_gear=gear
			scraping=false
			scrape_time=0.
			speed=0
			accel=0
			wait=0.22
			reset_slide()
			return
		contact=""
		struck=-1
		pos=next
		course+=bend
		yaw=wrapf(yaw+turn,-PI,PI)
		distance+=absf(travel)
		spin-=travel/TYRE[model]

func glide(map,others,corners,face,travel,turn,dt,next):
	var along=Vector2.UP.rotated(yaw)
	var approach=along.dot(face)*signf(travel)
	# Only the component INTO the kerb is hazardous. The nose can still
	# sweep it while the rear axle is already travelling away in reverse.
	if approach>.43 or maxf(absf(face.x),absf(face.y))<.99999:
		return false
	for other in others:
		if District.overlap(corners,other):
			return false
	var tangent=(along-face*along.dot(face)).normalized()
	var angle=rotate_toward(yaw,Vector2.UP.angle_to(tangent),dt*1.45)
	var push=.12*absf(travel)
	# Backing away swings the nose into the kerb. Let the car pivot
	# around that corner instead of cancelling the driver's steering.
	var new_axis=Vector2.UP.rotated(yaw+turn)
	if (new_axis-along).dot(face)*signf(travel)<0.:
		angle=yaw+turn
		var half=SIZE[model]*.5
		var old_width=absf(along.cross(face))*half.x+absf(along.dot(face))*half.y
		var new_width=absf(new_axis.cross(face))*half.x+absf(new_axis.dot(face))*half.y
		push+=maxf(0.,new_width-old_width)
	if push>=absf(travel):
		return false
	var move=signf(travel)*sqrt(travel*travel-push*push)
	var slide=pos+tangent*move-face*push
	if map.blocked(District.box(slide,angle,SIZE[model]),slide,others):
		return false
	if scrape_time<=0.:
		incoming=(next-pos)/dt
		normal=face
		rejected=corners
		hit_speed=absf(speed)
		impact=true
		scraping=true
		speed*=.92*sqrt(1.-pow(maxf(0.,approach),2))
	scrape_time=.24
	speed=move_toward(speed,0.,dt*3.)
	contact=""
	struck=-1
	pos=slide
	yaw=wrapf(angle,-PI,PI)
	distance+=absf(move)
	spin-=move/TYRE[model]
	return true
