extends SceneTree
const District=preload("res://scripts/district.gd")
const Motor=preload("res://scripts/motor.gd")
var d=District.new()
var m=Motor.new()
var failures=0
var runs=0
var notes={}
func check(ok,key):
	if not ok:
		failures+=1
		if not notes.has(key):
			printerr("FAIL ",key," at ",m.pos," yaw ",m.yaw)
		notes[key]=notes.get(key,0)+1

func inside():
	for q in m.footprint():
		if absf(q.x)>153.001 or q.y>153.001 or q.y< -179.001 or (q.y< -153.001 and absf(q.x)>19.001):
			return false
	return true

func crash(model,p,yaw,back,objects,dt,label):
	m.set_pose(model,p,yaw+(PI if back else 0))
	m.gear=-1 if back else 1
	m.speed=m.SPEED[model]*m.gear
	if d.blocked(m.footprint(),p,objects):
		check(false,"fixture "+label)
		return
	runs+=1
	var hit=false
	for i in range(ceili(1.4/dt)):
		m.tick(dt,0,true,false,false,d,objects)
		if m.impact:
			hit=true
			break
	check(hit and is_zero_approx(m.speed),label)
	check(inside() and not d.blocked(m.footprint(),m.pos,objects),"overlap "+label)
	var at=m.pos
	for i in range(30):
		m.tick(1./60,0,true,false,false,d,objects)
	check(inside() and m.pos.distance_to(at)<0.36 and not d.blocked(m.footprint(),m.pos,objects),"held throttle "+label)
	m.gear*=-1
	for i in range(90):
		m.tick(1./60,0,true,false,false,d,objects)
	check(m.pos.distance_to(at)>0.4,"escape "+label)

func _init():
	for model in range(3):
		for reverse in [false,true]:
			for yaw in [0,PI/2,PI,-PI/2]:
				for k in range(-2,3):
					var p=Vector2(k*72,-146).rotated(yaw)
					if yaw==0 and k==0:
						p=Vector2(0,-171)
					for tilt in [-0.33,0.,0.33]:
						for dt in [1./60,1./20]:
							crash(model,p,yaw+tilt,reverse,[],dt,"outer")
			for angle in range(0,360,15):
				var yaw=deg_to_rad(angle)
				crash(model,Vector2(0,-7).rotated(yaw),yaw+PI,reverse,[d.box(Vector2.ZERO,0,Vector2(.1,.1))],1./60,"pole")
			for size in [Vector2(.6,.6),Vector2(.75,2),Vector2(1.4,2.54),Vector2(1.81,4.54),Vector2(2.04,5.1)]:
				for angle in [0,0.58,PI/2]:
					crash(model,Vector2(0,8),0,reverse,[d.box(Vector2.ZERO,angle,size)],1./60,"road user")
			crash(model,Vector2(0,36),PI/2,reverse,[],1./60,"block")
			crash(model,Vector2(-5,-160),-PI/2,reverse,[],1./60,"parked")
			crash(model,Vector2(3,-161.7),PI/2,reverse,[],1./60,"guest")
			crash(model,Vector2(12,-155),PI/2,reverse,[],1./60,"planter")
			crash(model,Vector2(12.1,-152),PI/2,reverse,[],1./60,"marquee post")
			crash(model,Vector2(5,-171),0,reverse,[],1./60,"column")
			crash(model,Vector2(0,147),PI,reverse,[],1.5,"long step wall")
			crash(model,Vector2(0,7),0,reverse,[d.box(Vector2.ZERO,0,Vector2(0.32,0.32))],0.85,"long step pedestrian")
	check(d.blocked(d.box(Vector2(180,0),0,Vector2.ONE),Vector2(180,0)),"outside world")
	check(d.blocked(d.box(Vector2(9,-178.49),0,Vector2.ONE*0.2),Vector2(9,-178.49)),"visible columns")
	print("Crash trials ",runs," failures ",failures," ",notes)
	quit(1 if failures else 0)
