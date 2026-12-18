extends RefCounted
## Rebuild only the damaged body skin, always from its pristine local vertices.
var skin
var original
var size
var trim=[]
var wear=[]
var marks=[]
var levels=[0,0,0,0]
var front_lights=[]

func _init(world,shell,outer,dimensions,lights):
	skin=outer
	original=skin.mesh
	size=dimensions
	front_lights=lights
	for child in shell.get_children():
		if child!=skin and (child is MeshInstance3D or child is Label3D) and child.position.y>.1 and child.position.y<.96:
			trim.append([child,child.transform])
	for index in range(4):
		var side=index%2==1
		var reach=(size.x if side else size.y)*.5
		var group=world.part(shell)
		group.rotation.y=-index*PI/2.
		group.visible=false
		# Jagged paint loss and exposed metal around a crushed bumper or sill.
		for i in range(13):
			var pos=Vector3((i%3-1)*.055,.32+i*.038,-reach-.024)
			var width=(.25+.04*(i%5))*(1.45 if side else 1.)
			var stripe=world.piece(group,pos,Vector3(width,.019+i%4*.008,.021),"3a3937" if i%3 else "a49786",Vector3(0,0,.09*sin(i*1.7)))
			marks.append([stripe,pos,index])
		wear.append(group)

func distort(v):
	var p=v
	for k in range(4):
		if levels[k]<=0:
			continue
		var n=Vector3.FORWARD.rotated(Vector3.UP,-k*PI/2.)
		var end=(size.x if k%2 else size.y)*.5
		var gap=end-v.dot(n)
		if gap>.67:
			continue
		var offset=v.dot(n.cross(Vector3.UP))
		var dent=clampf(.07+levels[k]*.004,.07,.31)
		var profile=clampf(1.-maxf(0.,gap)/.67,0.,1.)*clampf((1.03-v.y)/.24,0.,1.)
		var crease=1.-.36*minf(1.,absf(offset))+.11*sin(v.y*19.+offset*3.)
		p-=n*(dent*profile*crease)
		p.y+=profile*dent*(.3*sin(offset*7.+1.)+.54*maxf(0.,v.y-.67)*3.)
	return p

func apply_damage(panels,world):
	if levels==panels:
		return
	levels=panels.duplicate()
	if levels.max()==0:
		skin.mesh=original
	else:
		var surface=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points=original.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
		for i in range(0,points.size(),3):
			split_face(surface,points[i],points[i+1],points[i+2],0 if points.size()>1200 else 2)
		surface.generate_normals()
		skin.mesh=surface.commit()
	for entry in trim:
		var node=entry[0]
		node.transform=entry[1]
		node.position=distort(node.position)
		var end=0 if node.position.z<0 else 2
		if absf(node.position.z) > size.y*.5-.46 and levels[end]>0:
			node.rotate_z(.12*minf(1.,levels[end]/35.))
	for k in range(4):
		wear[k].visible=levels[k]>0
	for entry in marks:
		var node=entry[0]
		var k=entry[2]
		var angle=-k*PI/2.
		node.position=distort(entry[1].rotated(Vector3.UP,angle)).rotated(Vector3.UP,-angle)
		node.visible=node.position.y<.4+levels[k]*.012
	for lamp in front_lights:
		lamp.material_override=world.mat("53443d" if levels[0]>22 else "ffe497")

func split_face(surface,a,b,c,depth):
	if depth<=0:
		surface.add_vertex(distort(a))
		surface.add_vertex(distort(b))
		surface.add_vertex(distort(c))
		return
	var ab=(a+b)*.5
	var bc=(b+c)*.5
	var ca=(c+a)*.5
	split_face(surface,a,ab,ca,depth-1)
	split_face(surface,ab,b,bc,depth-1)
	split_face(surface,ca,bc,c,depth-1)
	split_face(surface,ab,bc,ca,depth-1)
