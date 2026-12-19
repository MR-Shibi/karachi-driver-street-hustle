extends RefCounted
const District = preload("res://scripts/district.gd")
const TITLES = ["White hatch","Touring sedan","Studio van","Sahil Turbo","Falcon GT"]
const SIZE = [Vector2(1.70,3.82),Vector2(1.81,4.54),Vector2(2.04,5.10),Vector2(1.84,4.36),Vector2(1.92,4.78)]
const BASE = [2.45,2.72,3.10,2.65,2.86]
const MASS = [975,1280,2160,1230,1500]
const ENGINE = [3100,5260,5700,7350,10350]
const BRAKE = [6.2,7.6,5.4,8.6,9.6]
const LOCK = [0.61,0.59,0.63,.64,.565]
const SPEED = [13.9,16.7,12.5,23.33,29.17]
var load_kg=0.

# Time integral of the full-throttle acceleration curve, unloaded on level asphalt.
func time_to_forty(id):
	var k=.55/SPEED[id]
	return -log(1.-k*40./3.6)*MASS[id]/(ENGINE[id]*k)

func mass():
	return float(MASS[model])+load_kg

var model = 0
var pos = Vector2(-3,75)
var yaw = 0.0
var speed = 0.0
var steer = 0.0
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

# Keep R + accelerator for drivers using the explicit selector. Holding the
# brake alone also selects reverse, but only after resting at zero.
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
	load_kg=0.
	damage=[0,0,0,0]
	normal=Vector2.ZERO
	incoming=Vector2.ZERO
	pos=p
	yaw=angle
	speed=0
	steer=0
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

func tick(dt, axis, gas, brake, hand, map=null, others=[]):
	# No repeated nudging or repeat penalties while holding the same pedal.
	if not gas or stopped_gear!=gear:
		stopped_gear=0
	var before = speed
	var max_angle = LOCK[model] / (1+0.009*speed*speed)
	steer = move_toward(steer,axis*max_angle,dt*(1.8 if axis==0 else [1.37,1.58,1.06,1.82,1.64][model]))
	var target = 0.0
	var rate = 0.42+speed*speed*0.004
	wait = maxf(0,wait-dt)
	if hand or brake:
		rate = BRAKE[model] * sqrt(MASS[model]/mass()) * (1.28 if hand else 1.0)
	elif gas and wait == 0 and stopped_gear==0:
		target = SPEED[model]*(.7+.3*condition_percent()*.01) if gear>0 else -3.6
		rate = power()*ENGINE[model]/mass() * (1.0-0.55*clampf(absf(speed/target),0,1))
		if gear<0:
			rate *= 0.72
	speed = move_toward(speed,target,dt*rate)
	accel = lerpf(accel,(speed-before)/dt,minf(dt*9.0,1))
	var arc = speed*dt
	var offset = BASE[model]*0.5
	var delta = tan(steer)*arc/BASE[model]
	# Bound the displacement of the fastest corner, even with an unusually long tick.
	var steps = maxi(1,ceili((absf(arc)+absf(delta)*(offset+SIZE[model].length()*0.5))/0.14))
	impact=false
	parking_hit=null
	hit_speed=0.
	if is_zero_approx(arc):
		return
	for i in range(steps):
		var turn=delta/steps
		var travel=arc/steps
		var next=pos+Vector2.UP.rotated(yaw+turn*0.5)*travel+(Vector2.UP.rotated(yaw+turn)-Vector2.UP.rotated(yaw))*offset
		var corners=District.box(next,yaw+turn,SIZE[model])
		if map and map.blocked(corners,next,others):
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
			speed=0
			accel=0
			wait=0.22
			return
		contact=""
		struck=-1
		pos=next
		yaw=wrapf(yaw+turn,-PI,PI)
		distance+=absf(travel)
		spin-=travel/(.32 if model==0 else .334)
