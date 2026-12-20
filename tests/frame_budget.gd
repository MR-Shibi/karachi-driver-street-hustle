extends SceneTree
## Keep the same geometry, colours, distance transitions and collision results.
const Forms=preload("res://scripts/forms.gd")
const District=preload("res://scripts/district.gd")
# The headless dummy driver does not store MultiMesh buffers. Validate the
# submitted data there and additionally read it back on a graphics adapter.
class Capture:
	extends Forms
	var submitted=[]
	func emit_batch(parent,key,list,reach):
		submitted.append_array(list)
		super.emit_batch(parent,key,list,reach)

var failures=0
var checks=0

func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<4:
			printerr(label)

func _initialize():
	call_deferred("run")

func reference(a,b):
	for corners in [a,b]:
		for k in 2:
			var axis=corners[k+1]-corners[k]
			var lo=INF
			var hi=-INF
			var other_lo=INF
			var other_hi=-INF
			for j in 4:
				var x=axis.dot(a[j])
				var y=axis.dot(b[j])
				lo=minf(x,lo)
				hi=maxf(x,hi)
				other_lo=minf(y,other_lo)
				other_hi=maxf(y,other_hi)
			if lo>=other_hi or other_lo>=hi:
				return false
	return true

func run():
	var room=Node3D.new()
	root.add_child(room)
	room.position=Vector3(-108.,0.,108.)
	var camera=Camera3D.new()
	root.add_child(camera)
	camera.make_current()
	var kit=Capture.new(room,42.)
	kit.cell_size=11.
	var original={}
	for i in 80:
		var pos=Vector3(i-40,0.,0.)
		var color="ff0000" if i%2 else "00ff00"
		kit.put(pos,Vector3.ONE,color)
		original[pos]=Color(color)
	kit.flush()
	var cluster=room.get_child(0)
	check(cluster is Forms.StreetBatch and cluster.get_child_count()>=6,"subdivision")
	var expected=original.duplicate()
	for item in kit.submitted:
		var source:Transform3D=item[0]
		check(source.basis==Basis.IDENTITY and expected.has(source.origin) and item[1]==expected[source.origin],"changed submission")
		expected.erase(source.origin)
	check(expected.is_empty(),"missing submission")
	var hardware=DisplayServer.get_name()!="headless"
	for cell in cluster.get_children():
		var multi=cell.multimesh
		check(multi.mesh==kit.box and multi.use_colors,"original mesh and colours")
		if not hardware:
			continue
		for j in multi.instance_count:
			var tr=multi.get_instance_transform(j)
			check(tr.basis==Basis.IDENTITY and original.has(tr.origin) and multi.get_instance_color(j).is_equal_approx(original[tr.origin]),"changed instance")
			original.erase(tr.origin)
	if hardware:
		check(original.is_empty(),"missing instances")
	for d in [41.99,42.01,10.,90.,5.]:
		camera.position=room.position+Vector3(-.5,0.,d)
		cluster._process(0.)
		check(cluster.visible==(d<=42.),"aggregate draw distance")
	var rng=RandomNumberGenerator.new()
	rng.seed=450240
	for i in 12000:
		var p=Vector2(rng.randf_range(-165,165),rng.randf_range(-165,165))
		var q=p+Vector2(rng.randf_range(-6,6),rng.randf_range(-6,6))
		var a=District.box(p,rng.randf_range(-PI,PI),Vector2(1.98,4.76))
		var b=District.box(q,rng.randf_range(-PI,PI),Vector2(.89,2.28) if i%2 else Vector2(2.32,6.48))
		check(reference(a,b)==District.overlap(a,b),"collision equivalence")
	for edge in [.99999,1.,1.00001]:
		var a=District.box(Vector2.ZERO,0.,Vector2.ONE)
		var b=District.box(Vector2(edge,0),0.,Vector2.ONE)
		check(District.overlap(a,b)==(edge<1.),"exact touching edges")
	print("Render and collision equivalence ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
