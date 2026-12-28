extends Node
## A single reflected view for three disjoint locations. Layer 1 stays the
## normal game. The mirror can see only the explicitly selected geometry.
const HALL=2
const STAND=3
const LANE=4
const HOME=Vector3(-108.,0.,108.)
var mirror=SubViewport.new()
var reflected=Camera3D.new()
var eye:Camera3D
var scene:SubViewport
var hall:Node3D
var stand:Node3D
var pools=[]
var surfaces={}
var active=0
var previous=[]
var shots=0
var haze=MeshInstance3D.new()
var air=ShaderMaterial.new()
var last_lights=Vector3.INF
var last_reach=0.
var bright=SubViewport.new()
var bloom=SubViewport.new()

func screen(target,shader,input,source):
	target.disable_3d=true
	target.handle_input_locally=false
	target.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	var quad=ColorRect.new()
	quad.mouse_filter=Control.MOUSE_FILTER_IGNORE
	quad.material=ShaderMaterial.new()
	quad.material.shader=shader
	quad.material.set_shader_parameter(input,source.get_texture())
	target.add_child(quad)
	quad.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func wrap(game,view):
	# Render the scene, extract highlights, then diffuse them. The full
	# resolution HUD is outside the chain.
	game.add_child(bloom)
	bloom.add_child(bright)
	bright.add_child(view)
	screen(bright,preload("res://scripts/bright.gdshader"),"source_view",view)
	screen(bloom,preload("res://scripts/bloom.gdshader"),"highlights",bright)
	resize(view.size)

func resize(size):
	var width=mini(size.x,1920)
	var h=maxi(1,roundi(width*float(size.y)/size.x))
	bright.size=(Vector2i(width,h)/4).max(Vector2i.ONE)
	bloom.size=(Vector2i(width,h)/8).max(Vector2i.ONE)

func mark(node,layer):
	for item in node.find_children("*","VisualInstance3D",true,false):
		if item.has_meta("no_mirror") or item is Label3D:
			continue
		item.set_layer_mask_value(layer,true)

func panel(node,layer,color,water=false):
	var m=ShaderMaterial.new()
	m.shader=preload("res://scripts/polish.gdshader")
	m.set_shader_parameter("reflected",mirror.get_texture())
	m.set_shader_parameter("relief",preload("res://assets/surfaces/mineral.png"))
	m.set_shader_parameter("floor_color",Color(color))
	m.set_shader_parameter("water",water)
	node.material_override=m
	node.set_meta("no_mirror",true)
	node.layers=1
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surfaces[layer]=m

func install(game,platform):
	process_priority=120
	eye=game.camera
	scene=game.view
	stand=game.showroom
	hall=game.services.showroom_floor
	mirror.name="PlanarMirror"
	mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
	mirror.handle_input_locally=false
	mirror.positional_shadow_atlas_size=0
	mirror.world_3d=scene.find_world_3d()
	scene.add_child(mirror)
	mirror.add_child(reflected)
	reflected.far=52.
	reflected.near=.045
	reflected.current=true
	panel(platform,STAND,"415164")
	panel(game.services.tiles,HALL,"94aaba")
	mark(stand,STAND)
	mark(hall,HALL)
	var lane=game.world.get_node("FourLanes")
	# Only catch the taller vertical batches. Keep the sand, footings, litter
	# and contact shadows out of the below-ground view.
	for node in lane.find_children("*","MultiMeshInstance3D",true,false):
		var box=node.get_aabb()
		if box.size.y>1.35 and box.end.y>2.:
			node.set_layer_mask_value(LANE,true)
	var shape=PlaneMesh.new()
	shape.size=Vector2.ONE
	for spec in [Vector4(-2.85,1.44,1.38,4.11),Vector4(-2.33,2.69,1.05,1.71),Vector4(3.07,5.91,.83,2.51),Vector4(-3.16,-1.14,.62,1.28)]:
		var pool=MeshInstance3D.new()
		pool.mesh=shape
		lane.add_child(pool)
		pool.position=Vector3(spec.x,-.006,spec.y)
		pool.scale=Vector3(spec.z,1.,spec.w)
		pool.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if pools.is_empty():
			panel(pool,LANE,"473e36",true)
		else:
			pool.material_override=surfaces[LANE]
		pool.visible=false
		pools.append(pool)
	for item in game.cars:
		if item!=null:
			mark(item.node,LANE)
	haze.name="CoastalHaze"
	haze.mesh=QuadMesh.new()
	haze.mesh.size=Vector2(2.,2.)
	haze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	haze.position.z=-1.
	haze.extra_cull_margin=8.
	haze.layers=1
	air.shader=preload("res://scripts/coastal_haze.gdshader")
	air.set_shader_parameter("sun",game.world.get_node("Evening").basis.z)
	air.render_priority=-110
	haze.material_override=air
	eye.add_child(haze)
	game.canvas.material=ShaderMaterial.new()
	game.canvas.material.shader=preload("res://scripts/grade.gdshader")
	game.canvas.material.set_shader_parameter("glow",bloom.get_texture())

func atmosphere():
	# Keep the apartment, training yard and studio clear. The optical depth
	# integral only applies outdoors in the street district.
	var pos=eye.global_position
	haze.visible=absf(pos.x)<260. and absf(pos.z)<235.
	if not haze.visible:
		return
	if eye.far!=last_reach:
		last_reach=eye.far
		air.set_shader_parameter("reach",minf(eye.far,170.))
	if pos.distance_squared_to(last_lights)<1.:
		return
	last_lights=pos
	var nearest=Vector3(900.,0.,0.)
	var second=nearest
	var d1=INF
	var d2=INF
	for light in get_parent().world.lamp_centers:
		var d=pos.distance_squared_to(light)
		if d<d1:
			d2=d1
			second=nearest
			d1=d
			nearest=light
		elif d<d2:
			d2=d
			second=light
	air.set_shader_parameter("lamp_a",nearest)
	air.set_shader_parameter("lamp_b",second)

static func reflect_pose(tr:Transform3D,height:float):
	var b=tr.basis
	var flip=Vector3(1.,-1.,1.)
	return Transform3D(Basis(b.x*flip,-b.y*flip,b.z*flip),tr.origin*flip+Vector3.UP*height*2.)

func choose():
	var p=eye.global_position
	if stand.visible and absf(p.x-390.)<22.:
		return STAND
	if absf(p.x-36.)<14. and p.z>52. and p.z<74. and p.y>.22:
		return HALL
	if p.distance_squared_to(HOME)<163. and p.y>.05:
		for pool in pools:
			var to_pool=pool.global_position-p
			if -eye.global_basis.z.dot(to_pool)>-2.1:
				return LANE
	return 0

func _process(_dt):
	if scene.render_target_update_mode!=bright.render_target_update_mode:
		bright.render_target_update_mode=scene.render_target_update_mode
		bloom.render_target_update_mode=scene.render_target_update_mode
	if scene.render_target_update_mode==SubViewport.UPDATE_DISABLED:
		mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	atmosphere()
	var here=choose()
	if here!=active:
		if active:
			surfaces[active].set_shader_parameter("coverage",0.)
		active=here
		previous=[]
		for pool in pools:
			pool.visible=here==LANE
		if active:
			reflected.cull_mask=1<<(here-1)
	if !here:
		mirror.render_target_update_mode=SubViewport.UPDATE_DISABLED
		return
	var driver=get_parent()
	var size=scene.size
	var key=[eye.global_transform,eye.fov,size,driver.world.night,driver.m.model,driver.page]
	# The title camera is stationary. Do not draw its reflection repeatedly.
	if here==LANE and driver.page=="menu" and previous==key:
		return
	previous=key
	var width=mini(size.x,352 if (OS.has_feature("web") or OS.has_feature("android")) else 576)
	mirror.size=Vector2i(width,maxi(1,roundi(width*float(size.y)/size.x)))
	reflected.keep_aspect=eye.keep_aspect
	reflected.fov=eye.fov
	var h=.2 if here==HALL else (.015 if here==STAND else -.006)
	reflected.global_transform=reflect_pose(eye.global_transform,h)
	var amount=1.
	if here==LANE:
		amount=1.-smoothstep(9.5,12.7,eye.position.distance_to(HOME))
	elif here==HALL:
		amount=(1.-smoothstep(67.,74.,eye.position.z))*(1.-smoothstep(11.,14.,absf(eye.position.x-36.)))
	surfaces[here].set_shader_parameter("coverage",amount)
	mirror.render_target_update_mode=SubViewport.UPDATE_ONCE
	shots+=1
