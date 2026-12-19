extends SceneTree
const Student=preload("res://scripts/student.gd")
const Gait=preload("res://scripts/gait.gd")
var failures=0
var checks=0

func _initialize():
	call_deferred("run")

func check(ok,why):
	checks+=1
	if not ok:
		if failures<5:
			print("FAIL ",why)
		failures+=1

func run():
	var shoaib=Student.new()
	var world=Node3D.new()
	root.add_child(world)
	shoaib.build(world)
	var longest=0.
	var highest=0.
	for hz in [24,30,60,120]:
		var dx=Gait.LENGTH/hz
		shoaib.phase=0.
		shoaib.stride=1.
		for frame in range(1,hz+1):
			shoaib.animate("walk",1./hz,true,dx)
			for side in 2:
				var shoe=shoaib.shoes[side]
				var phase=TAU*frame/hz+PI*side
				var target=Gait.foot(phase)
				var ankle=shoe.global_position
				var height=minf(shoe.to_global(Vector3(0,-.068,-.089)).y,shoe.to_global(Vector3(0,-.068,.183)).y)
				check(height>-.009,"ground penetration "+str(height))
				check(ankle.is_finite(),"finite foot")
				highest=maxf(highest,height)
				if fposmod(phase,TAU)<PI:
					longest=maxf(longest,absf(ankle.z-target.x))
					check(absf(ankle.z-target.x)<.007,"sliding foot")
					check(height<.012,"floating foot")
		check(shoaib.pack.visible and shoaib.shadow.visible,"walking costume")
		for frame in hz:
			shoaib.animate("idle",1./hz)
		check(shoaib.stride==0. and is_zero_approx(shoaib.spine.position.x),"settle after stopping")
		shoaib.animate("drive",.016)
		check(not shoaib.pack.visible and shoaib.hips[0].rotation.x< -1.4,"seated")
	check(highest>.08,"toe clearance")
	print("Gait checks ",checks," failures ",failures," max stance error ",longest," peak clearance ",highest)
	quit(1 if failures else 0)
