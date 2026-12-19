extends SceneTree
const District = preload("res://scripts/district.gd")
var checks=0
var failures=0

func verify(ok,id):
	checks+=1
	if not ok:
		failures+=1
		if failures<5:
			printerr("Clearance seed 7129 case ",id)

func _initialize():
	var d=District.new()
	var rng=RandomNumberGenerator.new()
	rng.seed=7129
	var p=Vector2(0,-165)
	for i in range(1200):
		var yaw=rng.randf_range(-PI,PI)
		var size=Vector2(rng.randf_range(1.6,2.),rng.randf_range(3.5,4.8))
		var side=-1 if i%2 else 1
		var a=p+Vector2(side*(size.x/2+.6),.35).rotated(yaw)
		var b=p+Vector2(-side*(size.x/2+.6),.35).rotated(yaw)
		var left=d.box(a,yaw,Vector2(.8,1.5))
		var right=d.box(b,yaw,Vector2(.8,1.5))
		verify(d.exit_clear(p,yaw,size,[left])==-side,i)
		verify(d.exit_clear(p,yaw,size,[left,right])==0,i)
		verify(d.walk_corridor([a,b],[d.box(p,yaw,size)]).is_empty(),i)
	print("Passenger clearance ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
