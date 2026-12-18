extends SceneTree
const Body=preload("res://scripts/impulse.gd")
const Motor=preload("res://scripts/motor.gd")
var errors={}
var checks=0
var hits=0

func check(ok,label):
	checks+=1
	if not ok:
		errors[label]=errors.get(label,0)+1
		if errors[label]<=1:
			printerr(label)

func momentum(a,b):
	return a.mass*a.v+b.mass*b.v

func angular(a,b):
	return a.inertia*a.w+b.inertia*b.w+a.p.cross(a.v)*a.mass+b.p.cross(b.v)*b.mass

func _initialize():
	var rng=RandomNumberGenerator.new()
	rng.seed=65017
	var size=Vector2(1.8,4.2)
	var damage=[0,0,0,0]
	for i in range(12000):
		var index=i%3
		var n=Vector2.UP.rotated(rng.randf_range(-PI,PI))
		var t=n.rotated(PI*.5)
		var yaw=n.angle()+PI*.5
		var a=Body.new(Vector2.ZERO,yaw,Motor.SIZE[index],Motor.MASS[index],n*rng.randf_range(.3,17.)+t*rng.randf_range(-4,4),damage)
		var b=Body.new(n*3.9+t*rng.randf_range(-1.45,1.45),yaw+rng.randf_range(-PI,PI),size,rng.randf_range(410.,2200.),n*rng.randf_range(-12.,9.)+t*rng.randf_range(-8,8),damage)
		a.w=rng.randf_range(-.9,.9)
		b.w=rng.randf_range(-.85,.85)
		var k=a.energy()+b.energy()
		var p=momentum(a,b)
		var l=angular(a,b)
		var at=a.contact(b,n)
		var closing=(a.speed_at(at)-b.speed_at(at)).dot(n)
		var loss=a.resolve(b,n)
		if loss>.001:
			hits+=1
		check(a.v.is_finite() and b.v.is_finite() and is_finite(a.w+b.w),"finite")
		check(momentum(a,b).distance_to(p)<.03,"momentum")
		check(absf(angular(a,b)-l)<.06,"angular momentum")
		check(a.energy()+b.energy()<=k+.08,"no kinetic energy gain")
		check(loss==0. if closing<=.001 else loss>0,"separating contact")
		var energy=a.energy()+b.energy()
		a.drag(.016,false)
		b.drag(.016,true)
		check(a.energy()+b.energy()<=energy+.05,"loss to tyres")
	var speeds=[]
	for kg in [975,1280,2160]:
		var a=Body.new(Vector2.ZERO,0,size,kg,Vector2.UP*12,damage)
		var b=Body.new(Vector2.UP*4.2,0,size,1280.,Vector2.ZERO,damage)
		a.resolve(b,Vector2.UP)
		check(is_zero_approx(a.w) and is_zero_approx(b.w),"centred strike stays straight")
		speeds.append(b.v.length())
	check(speeds[0]<speeds[1] and speeds[1]<speeds[2],"mass transfer")
	var spin=[]
	for offset in [-.9,.9]:
		var a=Body.new(Vector2.ZERO,0,size,975.,Vector2.UP*12,damage)
		var b=Body.new(Vector2(offset,-4.2),0,size,1280.,Vector2.ZERO,damage)
		a.resolve(b,Vector2.UP)
		spin.append(b.w)
	check(spin[0]*spin[1]<0 and absf(spin[0]+spin[1])<.001,"mirrored torque")
	check(hits>8000,"active impacts")
	print("Impulse trials 12000 / closing ",hits," / checks ",checks," / target speeds ",speeds," / yaw ",spin," / failures ",errors)
	quit(1 if errors else 0)
