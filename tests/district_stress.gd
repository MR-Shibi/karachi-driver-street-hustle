extends SceneTree
## Accelerated endurance on the real physics path. No wall-clock or GPU claims.
const Game=preload("res://scripts/main.gd")
const DT=1./60.
var g
var failures=0
var impacts={}
var distance=0.
var checks=0

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		failures+=1
		if failures<6:
			printerr(label," ",g.m.pos," ",g.m.model," ",g.m.speed)

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	for model in [3,4]:
		g.ensure_model(model,false)
		g.cars[model].node.hide()
	var nodes=get_node_count()
	var args=OS.get_cmdline_user_args()
	var repeats=60 if args.is_empty() else maxi(1,int(args[0]))
	var start=Time.get_ticks_msec()
	for run_id in range(repeats):
		var model=run_id%5
		var angle=(run_id%4)*PI*.5
		var lane=[-3.,3.,-75.,69.,-141.][(run_id+floori(run_id/5.))%5]
		g.spawn(model,Vector2(lane,126).rotated(angle),angle)
		var m=g.m
		var last=m.distance
		g.hud.held[0]="gas"
		var hold=0
		for k in range(1800):
			if hold>0:
				hold-=1
				if hold==0:
					g.hud.held[0]="brake" if m.gear>0 else "gas"
			if k>1050 and k%67==0:
				g.hud.held[1]=["left","right","","right","left",""][int(k/67)%6]
			if k%240==0:
				g.action("camera")
			var before=m.pos
			g._physics_process(DT)
			if k%12==0:
				g.update_camera(DT*12,false)
			if m.impact:
				hold=25
				impacts[g.impact_text]=impacts.get(g.impact_text,0)+1
			check(m.pos.is_finite() and is_finite(m.yaw) and absf(m.speed)<=m.SPEED[model]+.01,"speed")
			check(before.distance_to(m.pos)<maxf(.4,m.SPEED[model]*DT+.028),"jump")
			check(not g.map.blocked(m.footprint(),m.pos,g.traffic.physical_boxes(m.pos)),"overlap")
		g.hud.held.clear()
		check(get_node_count()==nodes and g.c.credits==0 and g.c.rides==0,"leaked node or credit")
		distance+=m.distance-last
		if (run_id+1)%10==0:
			print("Simulated ",(run_id+1)*30," s, ",roundi(distance)," metres, static MiB ",int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576)," failures ",failures)
	check(not impacts.is_empty() and distance>repeats*40.,"insufficient driving coverage")
	print("District ",repeats*1800," ticks, impacts ",impacts," checks ",checks," errors ",failures," elapsed ms ",Time.get_ticks_msec()-start)
	quit(1 if failures else 0)
