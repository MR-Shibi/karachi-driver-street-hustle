extends RefCounted
## A planar rigid body in metres, seconds, kg and radians. +Z is map down.
const District=preload("res://scripts/district.gd")
var p:Vector2
var angle:float
var size:Vector2
var mass:float
var inertia:float
var v:Vector2
var w=0.
var owner_data
var damage
var box
var fixed_brake=false
var delay=0.
var interval=0.
var proposed
var step_pos:Vector2
var step_angle:float
var stop=false

func _init(center,yaw,dimensions,kg,velocity,panels,actor=null):
	p=center
	angle=yaw
	size=dimensions
	mass=kg
	inertia=kg*size.length_squared()/12.
	v=velocity
	damage=panels
	box=District.box(p,angle,size)
	owner_data=actor
	fixed_brake=actor!=null and actor.stationary

func energy():
	return .5*(mass*v.length_squared()+inertia*w*w)

func speed_at(point):
	var arm=point-p
	return v+Vector2(-arm.y,arm.x)*w

func effective(arm,n):
	var lever=arm.cross(n)
	return 1./mass+lever*lever/inertia

func apply(j,arm):
	v+=j/mass
	w+=arm.cross(j)/inertia

func panel(normal,lost):
	var scale=lost/mass
	if scale<.4:
		return false
	var index=posmod(roundi(Vector2.UP.rotated(angle).angle_to(normal)/(PI*.5)),4)
	damage[index]=mini(100,damage[index]+maxi(1,roundi(scale*.68)))
	return true

# The intersection of the supporting faces gives the contact patch. A corner
# against a door uses the actual corner, not the average of the two centres.
func support(n,t):
	var edge=-INF
	for pt in box:
		edge=maxf(edge,pt.dot(n))
	var lo=INF
	var hi=-INF
	for pt in box:
		if edge-pt.dot(n)<.075:
			lo=minf(lo,pt.dot(t))
			hi=maxf(hi,pt.dot(t))
	return Vector3(edge,lo,hi)

func contact(b,n):
	var t=Vector2(-n.y,n.x)
	var a_face=support(n,t)
	var b_face=b.support(-n,t)
	var lo=maxf(a_face.y,b_face.y)
	var hi=minf(a_face.z,b_face.z)
	return n*(a_face.x-b_face.x)*.5+t*(lo+hi)*.5

func resolve(b,n):
	# Sequential equal-and-opposite impulses. Less rebound at high closure.
	var point=contact(b,n)
	var ra=point-p
	var rb=point-b.p
	var closing=(speed_at(point)-b.speed_at(point)).dot(n)
	if closing<=.001:
		return 0.
	var start=energy()+b.energy()
	var restitution=clampf(.31-.013*closing,.09,.28)
	var j=closing*(1.+restitution)/(effective(ra,n)+b.effective(rb,n))
	apply(-n*j,ra)
	b.apply(n*j,rb)
	var t=Vector2(-n.y,n.x)
	var slip=(speed_at(point)-b.speed_at(point)).dot(t)
	var friction=clampf(slip/(effective(ra,t)+b.effective(rb,t)),-.42*j,.42*j)
	apply(-t*friction,ra)
	b.apply(t*friction,rb)
	return maxf(0.,start-energy()-b.energy())

func drag(dt,braking):
	var forward=Vector2.UP.rotated(angle)
	var along=v.dot(forward)
	var slip=v-forward*along
	var rate=7.3 if fixed_brake or braking else 4.5
	v=forward*move_toward(along,0.,rate*dt)+slip.move_toward(Vector2.ZERO,6.8*dt)
	w=move_toward(w,0.,dt*(2.8+absf(w)*.52))
	if v.length_squared()<.0025:
		v=Vector2.ZERO
	if absf(w)<.018:
		w=0.

func propose(dt):
	# A newly struck pair starts sliding at the impact substep. Other
	# vehicles in the district still integrate the whole physics frame.
	interval=maxf(0.,dt-delay)
	delay=maxf(0.,delay-dt)
	step_pos=p+v*interval
	step_angle=wrapf(angle+w*interval,-PI,PI)
	proposed=District.box(step_pos,step_angle,size)
	stop=false

func accept():
	p=step_pos
	angle=step_angle
	box=proposed
