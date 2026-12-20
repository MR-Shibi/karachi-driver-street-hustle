extends MultiMeshInstance3D
## Both rear tyres share one bounded, instanced strip buffer.
const COUNT=144
var cursor=0
var last=[]

func _init():
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	var mesh=BoxMesh.new()
	var rubber=StandardMaterial3D.new()
	rubber.albedo_color=Color("282a2d")
	mesh.material=rubber
	multimesh.mesh=mesh
	multimesh.instance_count=COUNT
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	clear()

func clear():
	cursor=0
	multimesh.visible_instance_count=0
	last.clear()

func mark(m):
	if absf(m.slip)<.08 or m.speed<3. or m.impact:
		last.clear()
		return
	var rear=m.pos+Vector2.DOWN.rotated(m.yaw)*m.BASE[m.model]*.5
	var lateral=Vector2.RIGHT.rotated(m.yaw)*m.SIZE[m.model].x*.41
	var now=[rear-lateral,rear+lateral]
	if not last.is_empty():
		if now[0].distance_squared_to(last[0])<.014:
			return
		for i in 2:
			var delta=now[i]-last[i]
			if delta.length()>1.5:
				continue
			var mid=(now[i]+last[i])*.5
			var basis=Basis(Vector3.UP,-delta.angle()-PI*.5).scaled_local(Vector3(.16,.009,delta.length()+.027))
			multimesh.set_instance_transform(cursor,Transform3D(basis,Vector3(mid.x,.028,mid.y)))
			cursor=(cursor+1)%COUNT
			multimesh.visible_instance_count=mini(COUNT,multimesh.visible_instance_count+1)
	last=now
