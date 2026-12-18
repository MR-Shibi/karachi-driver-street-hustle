extends RefCounted
## One impact, then a damped tip under gravity, pavement drag, rest and recovery.
## Positions and velocities stay in metres and seconds on the district ground plane.
const GRAVITY=9.81
const BIKE_LIMIT=1.50
const RIDER_LIMIT=1.535
var side=1.
var velocity=Vector2.ZERO
var roll=0.
var spin=0.
var rider_roll=0.
var rider_spin=0.
var rest=0.
var lifting=false
var settled=false
var span=0.
var distance=0.
var ground_sound=false
var bike
var rider

func _init(a,normal,closing,mass):
	bike=a.node.get_node("Bike")
	rider=a.node.get_node("Rider")
	var right=a.forward.rotated(PI/2)
	side=1. if normal.dot(right)>=0 else -1.
	var impulse=(1.+.09)*closing*mass/(mass+195.)
	# Contact locks the wheels. The initial impulse and pre-impact momentum
	# determine skid direction, with a cap for this short urban play area.
	velocity=((a.forward*a.v+normal*impulse)*.54).limit_length(7.2)
	var lateral=absf(normal.dot(right))
	spin=clampf(.62+impulse*(.18+.2*lateral),.9,5.5)
	rider_spin=spin*.74
	a.v=0.

static func reset_pose(a):
	a.node.get_node("Bike").transform=Transform3D.IDENTITY
	a.node.get_node("Rider").transform=Transform3D.IDENTITY

func width_needed():
	return maxf(0.,maxf(1.12*sin(roll),2.35*sin(rider_roll))-.30)

func bounds(a,p,width):
	var axis=a.forward.rotated(PI/2)
	return preload("res://scripts/district.gd").box(p+axis*side*width*.5,a.forward.angle()+PI/2,a.size+Vector2(width,0))

func simulate(dt):
	ground_sound=false
	if lifting:
		# The rider gets up first, then lifts the machine.
		rider_roll=move_toward(rider_roll,0,dt*1.75)
		if rider_roll<.75:
			roll=move_toward(roll,0,dt*1.43)
		return
	if not settled:
		spin+=(GRAVITY/.68*sin(roll)-.78*spin)*dt
		roll+=spin*dt
		if roll>=BIKE_LIMIT:
			roll=BIKE_LIMIT
			if spin>1.:
				ground_sound=true
			spin=-spin*.105
			if absf(spin)<.22:
				settled=true
				spin=0.
	if rider_roll<RIDER_LIMIT:
		rider_spin+=(GRAVITY/.92*sin(rider_roll)-.85*rider_spin)*dt
		rider_roll=minf(RIDER_LIMIT,rider_roll+rider_spin*dt)
	velocity=velocity.move_toward(Vector2.ZERO,dt*GRAVITY*(.38+.28*sin(roll)))
	if settled and rider_roll>=RIDER_LIMIT and velocity.is_zero_approx():
		rest+=dt
		lifting=rest>=4.2

func pose():
	bike.rotation.z=-side*roll
	var s=sin(roll)
	bike.position.y=maxf(.11*s,.38*s-.94*cos(roll))
	rider.rotation.z=-side*rider_roll
	var t=sin(rider_roll)
	rider.position=Vector3(side*.54*t,.32*t+.09*sin(2*rider_roll),-.05*t)
