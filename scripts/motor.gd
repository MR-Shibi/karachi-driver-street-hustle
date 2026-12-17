extends RefCounted
const District = preload("res://scripts/district.gd")
const TITLES = ["City hatch","Touring sedan","Studio van"]
const SIZE = [Vector2(1.70,3.82),Vector2(1.81,4.54),Vector2(2.04,5.10)]
const BASE = [2.45,2.72,3.10]
const MASS = [975,1280,2160]
const ENGINE = [3100,5260,5700]
const BRAKE = [6.2,7.6,5.4]
const LOCK = [0.61,0.59,0.63]
const SPEED = [13.9,16.7,12.5]
var model = 0
var pos = Vector2(-3,75)
var yaw = 0.0
var speed = 0.0
var steer = 0.0
var distance = 0.0
var accel = 0.0
var spin = 0.0
var gear = 1
var impact = false
var wait = 0.0

func set_pose(i,p,angle=0.0):
	model=i
	pos=p
	yaw=angle
	speed=0
	steer=0
	gear=1
	wait=0
	accel=0
	impact=false

func footprint():
	return District.box(pos,yaw,SIZE[model])

func tick(dt, axis, gas, brake, hand, map=null, others=[]):
	var before = speed
	var max_angle = LOCK[model] / (1+0.009*speed*speed)
	steer = move_toward(steer,axis*max_angle,dt*(1.8 if axis==0 else [1.37,1.58,1.06][model]))
	var target = 0.0
	var rate = 0.42+speed*speed*0.004
	wait = maxf(0,wait-dt)
	if hand or brake:
		rate = BRAKE[model] * (1.28 if hand else 1.0)
	elif gas and wait == 0:
		target = SPEED[model] if gear>0 else -3.6
		rate = ENGINE[model]/float(MASS[model]) * (1.0-0.55*clampf(absf(speed/target),0,1))
		if gear<0:
			rate *= 0.72
	speed = move_toward(speed,target,dt*rate)
	accel = lerpf(accel,(speed-before)/dt,minf(dt*9.0,1))
	var arc = speed*dt
	var offset = BASE[model]*0.5
	var delta = tan(steer)*arc/BASE[model]
	var next = pos + Vector2.UP.rotated(yaw+delta*0.5)*arc + (Vector2.UP.rotated(yaw+delta)-Vector2.UP.rotated(yaw))*offset
	impact = false
	if map and map.blocked(District.box(next,yaw+delta,SIZE[model]),next,others):
		impact = absf(speed)>0.8
		speed=0
		wait=0.22
		return
	pos=next
	yaw=wrapf(yaw+delta,-PI,PI)
	distance+=absf(arc)
	spin-=arc/0.32
