extends SceneTree
const Game=preload("res://scripts/main.gd")
const Finish=preload("res://scripts/finish_pass.gd")
var failures=0
var checks=0

func check(ok,msg):
	checks+=1
	if not ok:
		failures+=1
		printerr(msg)

func _initialize():
	call_deferred("run")

func run():
	for pitch in [-.49,0.,.31]:
		for yaw in [-2.9,-1.5,-.31,.4,1.3,2.4]:
			var pose=Transform3D(Basis.from_euler(Vector3(pitch,yaw,.09)),Vector3(-11.,1.97,5.))
			for height in [-.006,.015,.20]:
				var flip=Finish.reflect_pose(pose,height)
				check(flip.basis.is_conformal() and is_equal_approx(flip.basis.determinant(),1.),"mirror winding")
				check(Finish.reflect_pose(flip,height).is_equal_approx(pose),"mirror involution")
				var p=Vector3(-7.,height,-2.)
				check((pose.inverse()*p*Vector3(1.,-1.,1.)).is_equal_approx(flip.inverse()*p),"screen registration")
	var g=Game.new()
	root.add_child(g)
	g.set_process(false)
	g.set_physics_process(false)
	g.home=Game.Career.new()
	g.c=g.home
	g.settings()
	g.title()
	var pass_node=g.finish_pass
	pass_node._process(0.)
	check(pass_node.active==Finish.LANE and pass_node.pools.size()==4,"entrance")
	var shots=pass_node.shots
	pass_node._process(0.)
	check(shots==pass_node.shots,"idle title cache")
	g.camera.position=Vector3(0.,1.,35.)
	pass_node._process(0.)
	check(!pass_node.active and pass_node.mirror.render_target_update_mode==SubViewport.UPDATE_DISABLED,"street mirror budget")
	g.camera.position=Vector3(36.,1.64,61.)
	g.page=""
	for i in 3:
		g.chapter.walk.p=Vector2(36.,58.)
		g.services.update_floor(g)
	pass_node._process(0.)
	check(pass_node.active==Finish.HALL and g.services.displayed.size()==3,"dealership")
	check((g.services.tiles.layers & pass_node.reflected.cull_mask)==0,"no recursion")
	for car in g.services.displayed:
		check(car.finish.skin.get_layer_mask_value(Finish.HALL),"late show car")
	g.ensure_model(4,true)
	g.showroom.visible=true
	g.camera.position=Vector3(390.,2.,7.)
	pass_node._process(0.)
	check(pass_node.active==Finish.STAND and g.exhibits[4].finish.skin.get_layer_mask_value(Finish.STAND),"inspection platform")
	g.view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	pass_node._process(0.)
	check(pass_node.mirror.render_target_update_mode==SubViewport.UPDATE_DISABLED,"paused mirror")
	var mineral=g.world.get_node("BrokenAsphalt").material_override
	for source in ["relief","grain"]:
		check(mineral.get_shader_parameter(source).get_size()==Vector2(256,256),"PBR "+source)
	for x in [-550.,390.,520.,0.,-108.]:
		g.camera.position=Vector3(x,1.4,36.)
		pass_node.atmosphere()
		check(pass_node.haze.visible==(absf(x)<260.),"outdoor fog bounds")
	check(pass_node.haze.layers==1 and pass_node.air.get_shader_parameter("lamp_a") in g.world.lamp_centers,"volume placement")
	check(g.hud.material==null and g.canvas.material is ShaderMaterial,"grade only scene")
	g.home.options.night=true
	g.settings()
	check(pass_node.bright.render_target_update_mode==SubViewport.UPDATE_DISABLED and pass_node.bloom.render_target_update_mode==SubViewport.UPDATE_DISABLED,"pause bloom")
	pass_node.resize(Vector2i(1280,720))
	check(pass_node.bright.size==Vector2i(320,180) and pass_node.bloom.size==Vector2i(160,90),"reduced bloom buffers")
	g.home.options.night=false
	g.settings()
	check(!g.world.night and g.canvas.material.get_shader_parameter("glow")==pass_node.bloom.get_texture(),"grade samples glow")
	check(g.world.mat("fff3c1").emission_enabled and g.world.mat("ff1735").emission_enabled,"active lights")
	check(!g.world.mat("53443d").emission_enabled,"damaged lights")
	print("Visual pass ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
