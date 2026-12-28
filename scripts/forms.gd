extends RefCounted
## Procedural surfaces and colour batches in metres, local +Z facing the viewer.
var group
var frame=Transform3D.IDENTITY
var batches={}
var finishes={}
var box=BoxMesh.new()
var rod=CylinderMesh.new()
var egg=SphereMesh.new()
var rounded
static var shared_round
var limit=0.
var cell_size=0.

func _init(parent,reach=0.):
	group=parent
	limit=reach
	rod.top_radius=.5
	rod.bottom_radius=.5
	rod.height=1.
	rod.radial_segments=16
	# Straight cylinder sides need only the end loops. Keep every radial
	# segment, cap, material, prop and UV, without four coplanar subdivisions.
	rod.rings=0
	egg.radial_segments=16
	egg.rings=8
	if not shared_round:
		shared_round=loft([[-.50,.82,-.43,.43],[-.478,.951,-.478,.478],[-.42,1.,-.50,.50],[.42,1.,-.50,.50],[.478,.951,-.478,.478],[.5,.82,-.43,.43]],.29,24,true,true,false,true)
	rounded=shared_round

func place(origin,angle=0.):
	frame=Transform3D(Basis(Vector3.UP,angle),origin)

func material(col,rough=.84,metal=0.,glow=0.):
	var key=[col,rough,metal,glow]
	if finishes.has(key):
		return finishes[key]
	var m=StandardMaterial3D.new()
	m.albedo_color=Color(col)
	m.roughness=rough
	m.metallic=metal
	if glow>0:
		m.emission_enabled=true
		m.emission=Color(col)
		m.emission_energy_multiplier=glow
	finishes[key]=m
	return m

func texture(tex,period,col="ffffff"):
	var m=StandardMaterial3D.new()
	m.albedo_texture=tex
	m.albedo_color=Color(col)
	m.uv1_triplanar=true
	m.uv1_world_triplanar=true
	m.uv1_scale=Vector3.ONE/period
	m.roughness=.91
	m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

func mesh_node(parent,mesh,p,dim,finish,rot=Vector3.ZERO):
	var o=MeshInstance3D.new()
	o.mesh=mesh
	o.material_override=material(finish) if finish is String else finish
	parent.add_child(o)
	o.transform=Transform3D(Basis.from_euler(rot).scaled_local(dim),p)
	return o

func put(p,dim,tint,shape=null,rot=Vector3.ZERO):
	var tr=frame*Transform3D(Basis.from_euler(rot).scaled_local(dim),p)
	var key=[shape if shape else box,null if tint is String else tint]
	# Separate dense street furniture by corner. A single visible railing
	# used to submit the geometry of every gate in the neighbourhood.
	if group.name==&"FourLanes" and tint is String and shape!=null:
		key.append(Vector2i(floori(tr.origin.x/14.),floori(tr.origin.z/14.)))
	if not batches.has(key):
		batches[key]=[]
	batches[key].append([tr,Color(tint) if tint is String else Color.WHITE])

func line(a,b,d,tint):
	var delta=b-a
	var n=delta.normalized()
	var side=n.cross(Vector3.UP if absf(n.y)<.9 else Vector3.FORWARD).normalized()
	put((a+b)*.5,Vector3(d,delta.length(),d),tint,rod,Basis(side,n,side.cross(n)).get_euler())

func lamp(p,hue,reach,energy,shadows=false):
	var l=OmniLight3D.new()
	group.add_child(l)
	l.position=frame*p
	l.light_color=Color(hue)
	l.light_energy=energy
	l.light_specular=.30
	l.omni_range=reach
	l.omni_attenuation=1.4
	l.shadow_enabled=shadows
	l.distance_fade_enabled=limit>0
	l.distance_fade_begin=30
	l.distance_fade_length=12
	return l

# A split batch keeps the original aggregate centre and distance cutoff.
# Independent per-cell ranges would make the ends of a shop disappear early.
class StreetBatch:
	extends Node3D
	var centre:Vector3
	var reach_sq:float
	func _process(_dt):
		var camera=get_viewport().get_camera_3d()
		if camera:
			var inside=camera.global_position.distance_squared_to(to_global(centre))<=reach_sq
			if visible!=inside:
				visible=inside

static var palette:StandardMaterial3D
func flush():
	if not palette:
		palette=StandardMaterial3D.new()
		palette.vertex_color_use_as_albedo=true
		palette.vertex_color_is_srgb=true
		palette.roughness=.77
	for key in batches:
		var list=batches[key]
		if limit>0 and cell_size>0 and list.size()>=64:
			var cells={}
			var bounds=key[0].get_aabb()
			var whole=list[0][0]*bounds
			var span=cell_size
			for item in list:
				var p:Vector3=item[0].origin
				var cell=Vector2i(floori(p.x/span),floori(p.z/span))
				if not cells.has(cell):
					cells[cell]=[]
				cells[cell].append(item)
				whole=whole.merge(item[0]*bounds)
			if cells.size()>1:
				var cluster=StreetBatch.new()
				cluster.centre=whole.get_center()
				cluster.reach_sq=limit*limit
				cluster.process_priority=100
				group.add_child(cluster)
				for cell in cells:
					emit_batch(cluster,key,cells[cell],0.)
				continue
		emit_batch(group,key,list,limit)
	batches.clear()

func emit_batch(parent,key,list,reach):
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_colors=key[1]==null
	mm.mesh=key[0]
	mm.instance_count=list.size()
	for i in list.size():
		mm.set_instance_transform(i,list[i][0])
		if mm.use_colors:
			mm.set_instance_color(i,list[i][1])
	var obj=MultiMeshInstance3D.new()
	parent.add_child(obj)
	obj.multimesh=mm
	obj.material_override=palette if mm.use_colors else key[1]
	obj.visibility_range_end=reach

func contact(parent,dimensions,alpha):
	var m=StandardMaterial3D.new()
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo=true
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for v in [0,i+1,i]:
			st.set_color(Color(.015,.012,.024,alpha if v==0 else 0.))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3.ZERO if v==0 else Vector3(sin(v*TAU/24),0,cos(v*TAU/24)))
	var o=mesh_node(parent,st.commit(),Vector3(0,.019,0),dimensions,m)
	o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return o

static func power(n,e):
	return signf(n)*pow(absf(n),e)

# Section = elevation, full width, minimum and maximum depth, optional X centre.
# Separate rings allow the bonnet, brow and jaw to curve independently.
static func loft(sections,exponent=.8,count=24,top=true,bottom=true,smooth=false,share_faces=false):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prior=[]
	for s in sections:
		var ring=[]
		for i in count:
			var a=TAU*i/count
			ring.append(Vector3(power(sin(a),exponent)*s[1]*.5+(s[4] if s.size()>4 else 0.),s[0],lerpf(s[2],s[3],.5+.5*power(cos(a),exponent))))
		if prior.is_empty():
			for i in range(1,count-1 if bottom else 1):
				for j in [0,i,i+1]:
					st.add_vertex(ring[j])
		else:
			for i in count:
				var j=(i+1)%count
				for v in [prior[i],ring[i],ring[j],prior[i],ring[j],prior[j]]:
					st.add_vertex(v)
		prior=ring
	for i in range(1,count-1 if top else 1):
		for j in [0,i+1,i]:
			st.add_vertex(prior[j])
	if smooth:
		st.index()
	st.generate_normals()
	# Keep each flat normal. Weld only vertices that are already identical.
	if share_faces:
		st.index()
	return st.commit()
