extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0
var samples=0

func _initialize():
	call_deferred("run")

func check(ok,label):
	samples+=1
	if not ok:
		failures+=1
		if failures<=4:
			printerr(label)

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	for i in range(3):
		for angle in [0,PI/2,-PI/2,PI]:
			for reverse in [false,true]:
				for tilt in [-0.31,0.0,0.31]:
					var p=Vector2(72,-146).rotated(angle)
					g.spawn(i,p,angle+tilt+(PI if reverse else 0))
					var bumps=g.c.bumps
					g.m.gear=-1 if reverse else 1
					g.m.auto_back=reverse
					g.m.speed=-3.6 if reverse else g.m.SPEED[i]
					g.hud.held[0]="brake" if reverse else "gas"
					for k in range(185):
						g._physics_process(1./60)
						if k%15==0:
							g.update_camera(1./60,true)
							check_camera(g)
					check(g.m.speed==0 and g.m.contact=="Boundary wall" and g.c.bumps==bumps+1,"one contact "+str(g.m.pos))
					check(g.bump_flash>0 and g.note.contains("Stopped"),"collision warning")
					g.camera_mode=3
					g.update_camera(1./60,true)
					check_camera(g)
					if reverse and tilt==0:
						var rear=g.m.pos+Vector2.DOWN.rotated(g.m.yaw)*g.m.SIZE[i].y*.5
						var bumper=Vector3(rear.x,.35,rear.y)
						check(g.camera.is_position_in_frustum(bumper),"rear bumper visible on wall contact")
						check(g.camera.is_position_in_frustum(Vector3(g.m.pos.x,1,g.m.pos.y)),"rear lens shows car")
					g.hud.held[0]="gas" if reverse else "brake"
					for k in range(80):
						g._physics_process(1./60)
					check(g.m.contact=="" and absf(g.m.speed)>0.8,"escape %s tilt %.2f reverse %s speed %.2f contact %s"%[g.m.TITLES[i],tilt,reverse,g.m.speed,g.m.contact])
					g.hud.held.clear()
	print("Impact and camera ",samples," checks / ",failures," failures")
	quit(1 if failures else 0)

func check_camera(g):
	var p=Vector2(g.camera.position.x,g.camera.position.z)
	check(not g.map.blocked(g.map.box(p,0,Vector2.ONE*0.10),p),"camera "+str(p))
