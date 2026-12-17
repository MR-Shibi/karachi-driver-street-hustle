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
	# Analytic fixtures rotated as a pair to avoid picking special bays.
	for i in range(1000):
		var yaw=rng.randf_range(-PI,PI)
		var right=Vector2.RIGHT.rotated(yaw)
		var back=Vector2.DOWN.rotated(yaw)
		var pivot=p+right*rng.randf_range(-1.4,1.4)
		var length=3.82 if i%2==0 else 4.54
		var size=Vector2(1.70 if i%2==0 else 1.81,length)
		var gap=[-0.03,0.28,0.72,1.67,2.27][i%5]
		var obstacle=pivot+back*(2.55+gap+length*0.5)
		var car=d.box(obstacle,yaw,size)
		var fault=d.unloading(pivot,yaw,car).error
		if gap<0:
			verify("overlap" in fault,i)
		elif gap<1:
			verify("door" in fault,i)
		else:
			verify("2.3" in fault,i)
	# The trolley also needs clearance at the very first sample behind the doors.
	for i in range(16):
		var yaw=i*TAU/16
		var rear=p+Vector2.DOWN.rotated(yaw)*2.55
		for x in [0.0,0.3]:
			var car=d.box(rear+Vector2(x,2.40+1.91).rotated(yaw),yaw,Vector2(1.70,3.82))
			var result=d.unloading(p,yaw,car)
			verify("trolley" in result.error,"initial footprint "+str(i)+" x "+str(x))
	var start=Vector2(-3,-161)
	var inside=d.box(start+Vector2(0.81,0),0,Vector2(0.3,0.3))
	verify(d.trolley_path(start,[inside]).is_empty(),"starting envelope")
	# A wall across the walking corridor defeats unloading even with clear doors.
	var sedan=d.box(Vector2(-6,-170),0,Vector2(1.81,4.54))
	d.edges.append(Rect2(-19,-173,38,0.3))
	verify("trolley" in d.unloading(p,0,sedan).error,"wall")
	d.edges.pop_back()
	for i in range(5):
		var angle=0.19*(i-2)
		var result=d.unloading(p,angle,sedan)
		verify(result.error=="","open "+str(i))
		if result.error=="":
			verify(result.path.back().distance_to(d.GATE)<0.55,"entrance")
			for pt in result.path:
				verify(not Geometry2D.is_point_in_polygon(pt,sedan),"path")
	var player=d.box(Vector2(-3,-161),0,Vector2(1.70,3.82))
	var side=d.exit_clear(Vector2(-3,-161),0,Vector2(1.7,3.82),[player])
	verify(side!=0,"edge contact")
	print("Clearance sweeps and path ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)
