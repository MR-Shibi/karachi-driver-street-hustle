extends SceneTree
const Motor=preload("res://scripts/motor.gd")
const District=preload("res://scripts/district.gd")
const Body=preload("res://scripts/impulse.gd")
var errors=0
var checks=0
func check(b,label):
	checks+=1
	if not b:
		errors+=1
		if errors<10:
			print("FAILED ",label)

func _init():
	var map=District.new()
	var m=Motor.new()
	var wall=map.box(Vector2(-3,64),0.,Vector2(7.,.05))
	for id in [0,1,3,4]:
		m.set_pose(id,Vector2.ZERO)
		var top=m.SPEED[id]
		for frame in 1200:
			m.tick(1./60.,0,true,false,false)
		check(is_equal_approx(top,m.speed) and m.ratio_index>0 and m.rpm>1800,"accelerate & shift")
		var clean=0.
		for kg in [0.,272.]:
			for damage in [0,60]:
				for dt in [1./120.,1./60.,1./30.,.1]:
					for axis in [-1.,0.,1.]:
						m.set_pose(id,Vector2.ZERO)
						m.load_kg=kg
						m.damage[0]=damage
						m.speed=top
						var distance=m.distance
						for i in 1800:
							var v=m.speed
							m.tick(dt,axis,false,true,false)
							check(m.pos.is_finite() and m.speed>=0. and m.speed<v and absf(m.speed*m.speed*tan(m.steer)/m.BASE[id])<lerpf(m.CORNER[id],m.GRIP[id],smoothstep(5.,18.,v))+.01,"stable deceleration")
							if m.speed==0.:
								break
						var metres=m.distance-distance
						check(m.speed==0. and metres>0. and metres<top*top/m.BRAKE[id]*1.2,"bounded stop")
						if axis==0 and kg==0 and damage==0:
							var ideal=top*top/(2.*m.BRAKE[id])
							check(absf(metres-ideal)<top*dt,"stopping distance")
							if dt==1./60.:
								clean=metres
						for step in range(-6,7):
							m.set_pose(id,Vector2(-3,68),step*.09)
							m.speed=top
							m.load_kg=kg
							m.damage[0]=damage
							for i in 100:
								m.tick(dt,axis,false,false,false,map,[wall])
								if m.impact:
									break
							check(m.impact and m.struck==0 and not map.overlap(m.footprint(),wall) and m.pos.y>64 and m.incoming.is_finite(),"thin barrier")
							var b=Body.new(Vector2.ZERO,0.,m.SIZE[1],1280.,Vector2.DOWN*13.,[0,0,0,0])
							var a=Body.new(Vector2(step*.13,4.),step*.09,m.SIZE[id],m.mass(),m.incoming,[0,0,0,0])
							var e=a.energy()+b.energy()
							var p=a.mass*a.v+b.mass*b.v
							var lost=a.resolve(b,Vector2.UP)
							check(lost>0. and a.energy()+b.energy()<e and (p-(a.mass*a.v+b.mass*b.v)).length()<.05,"impact energy & momentum")
							check(a.panel(Vector2.UP,lost*.5) and b.panel(Vector2.DOWN,lost*.5),"two damaged vehicles")
		print(m.TITLES[id]," ",roundi(top*3.6)," km/h, clean braking ",snappedf(clean,.1)," m at 60 Hz")
	print("Peak speed ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
