extends SceneTree
const District=preload("res://scripts/district.gd")
const Motor=preload("res://scripts/motor.gd")
const Skid=preload("res://scripts/skid.gd")
var d=District.new()
var bad=0
var checks=0

func check(value,label):
	checks+=1
	if not value:
		bad+=1
		if bad<8:
			printerr("FAILED ",label)

func islands():
	for c in d.CIRCLES:
		for k in 32:
			var dir=Vector2.from_angle(k*TAU/32.)
			var heading=dir.angle()-PI*.5
			var m=Motor.new()
			m.set_pose(4,c+dir*10.,heading)
			m.speed=m.SPEED[4]
			for frame in 30:
				m.drive(1./60.,0,true,false,false,d)
				check(not d.blocked(m.footprint(),m.pos),"swept island clearance")
				if m.impact:
					break
			check(m.contact=="Traffic island" and m.normal.dot(-dir)>.99,"radial collision "+str(c)+" "+str(dir))
			for frame in 75:
				m.drive(1./60.,0,false,true,false,d)
			check(m.speed<0. and m.contact=="","reverse free of island")
		for origin in d.LANES:
			for exit_dir in d.LANES:
				if exit_dir==origin:
					continue
				var path=d.route(c+origin*25.,c+exit_dir*25.)
				var swept=0.
				for k in range(1,path.size()):
					var a=path[k-1]-c
					var b=path[k]-c
					var delta=a.angle_to(b)
					check(delta>=-.001,"wrong way "+str(c))
					swept+=delta
					check(Geometry2D.get_closest_point_to_segment(Vector2.ZERO,a,b).length()>4.9,"chord cuts island")
				check(absf(swept-fposmod(origin.angle_to(exit_dir),TAU))<.001,"wrong exit")
				check(d.next_instruction(path,0.).contains("Clockwise"),"missing exit cue")

func slides():
	var skid=Skid.new()
	for model in 5:
		for signum in [-1,1]:
			for hz in [30,60,120]:
				var step=1./hz
				for counter in [true,false]:
					var m=Motor.new()
					m.set_pose(model,Vector2.ZERO)
					m.speed=minf(15.,m.SPEED[model])
					for i in roundi(.35*hz):
						m.drive(step,signum,true,false,true)
						skid.mark(m)
					check(m.drifting and m.slip*signum>.3 and absf(m.slip)<.47,"controllable slide")
					check(skid.multimesh.visible_instance_count>=2,"rear tracks")
					check(m.speed>10. and m.travel_axis().angle_to(Vector2.UP.rotated(m.yaw))*signum>.3,"body leads travel")
					for i in roundi(.2*hz):
						m.drive(step,-signum if counter else 0,false,false,false)
					check(absf(m.slip)<.02 if counter else absf(m.slip)>.1,"countersteer catches earlier")
					for i in hz:
						m.drive(step,0,true,false,false)
					check(m.slip==0. and m.steer==0. and m.pos.is_finite(),"straight recovery")
					m.set_pose(model,Vector2.ZERO)
					m.speed=5.
					for i in hz:
						m.drive(step,signum,false,false,true)
					check(m.slip==0.,"school speed handbrake")
					skid.clear()
	skid.free()

func _init():
	islands()
	slides()
	print("Chowrangis and drift ",checks," checks, ",bad," failures")
	quit(1 if bad else 0)
