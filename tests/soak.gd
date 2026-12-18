extends SceneTree
# Exercise the real renderer and physics clock. No save writes, no external requests.
const Game=preload("res://scripts/main.gd")
var g
var started=0
var last=0
var prev_us=0
var samples=[]
var cycle=-1
var base_nodes=0
var failures=0
var end=1800
var ticks=0
var interrupt=false
var resumed=0
var street=false
var collisions=0
var full_loads=0
var target

func load_game():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.home.options.quality=1
	g.settings()
	# The driver is built once on first use. Include the rig in the initial
	# node count, then require the exact same count at every checkpoint.
	var initial=get_node_count()
	g.chapter.prepare(g)
	var ready_count=get_node_count()
	g.chapter.prepare(g)
	if ready_count<=initial or get_node_count()!=ready_count:
		failures+=1
	print("Driver nodes ",ready_count-initial)
	full_loads+=1

func street_scene(index):
	# Bring one real circuit actor to a controlled stop at an angle.
	# Exercise both playable bodies without modifying the owner's save.
	g.spawn(index%2,Vector2(-3,68))
	g.m.speed=12.
	target=g.traffic.agents[1]
	var yaw=[.35,-.35,0.,.18][index%4]
	target.p=Vector2(-3,54)
	target.forward=Vector2.UP.rotated(yaw)
	target.node.rotation.y=-yaw
	target.node.position=Vector3(-3,0,54)
	target.box=g.map.box(target.p,yaw,target.size)
	target.rest=12.

func _initialize():
	call_deferred("launch")
func launch():
	load_game()
	base_nodes=get_node_count()
	started=Time.get_ticks_msec()
	prev_us=Time.get_ticks_usec()
	var args=OS.get_cmdline_user_args()
	if args.size()>0:
		end=maxi(10,int(args[0]))
	interrupt="interrupt" in args
	street="street" in args
	print("SOAK start ",end," s ",root.size," ", RenderingServer.get_video_adapter_name())

func _process(_dt):
	if started==0:
		return false
	var t=(Time.get_ticks_msec()-started)*0.001
	var now=Time.get_ticks_usec()
	samples.append((now-prev_us)*0.001)
	prev_us=now
	ticks+=1
	var second=int(t)
	var slot=second%45
	if second!=cycle and second<end:
		cycle=second
		match slot:
			0:
				if street and second>0 and second%360==0:
					g.queue_free()
					load_game()
				g.action("career")
				if street:
					street_scene(second/45)
			1: g.hud.held[0]="gas"
			4,8,10,14: g.action("camera")
			11: g.hud.held[0]="brake"
			15:
				g.hud.held.clear()
				if street:
					if g.m.damage.max()>0 and target.damage.max()>0 and g.crashes.active.is_empty() and g.reactions.shouts>0 and not g.map.blocked(g.m.footprint(),g.m.pos,g.traffic.physical_boxes(g.m.pos)):
						collisions+=1
					else:
						print("Crash checkpoint failed at ",t," damage ",g.m.damage," / ",target.damage," page ",g.page)
						failures+=1
				g.action("phone")
			16: g.action("close")
			17: g.action("practice")
			18:
				g.m.pos=g.c.STOPS[4]
				g.action("use")
			20:
				g.m.pos=Vector2(-3,-163)
				g.action("use")
			22: g.action("retry")
			23: g.hud.held[0]="gas"
			25: g.hud.held[0]="brake"
			27:
				g.hud.held.clear()
				g.m.pos=Vector2(3,-165)
				g.m.speed=0
				g.action("use")
			28:
				g.action("use")
				g.hud.held[0]="gas"
			37:
				if interrupt:
					# Reproduce the lost input seen shortly before the normal result deadline.
					var before=g.progress
					if g.page!="" or g.c.stage!="trolley" or not g.hud.pressed("gas"):
						print("Unexpected state before focus interruption ",g.page," ",g.c.stage)
						failures+=1
					g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
					if g.page!="pause" or not g.hud.held.is_empty() or g.progress!=before:
						print("Focus pause failed")
						failures+=1
					g.action("close")
					g.hud.held[0]="gas"
					resumed+=1
					print("Resumed after simulated focus loss at progress ",before)
			39:
				print("Checkpoint t ",t," stage ",g.c.stage," page ",g.page," progress ",g.progress," / ",g.trail.size()," held ",g.hud.held)
			40:
				if g.c.stage!="result" or get_node_count()!=base_nodes:
					print("Unexpected stage ",g.c.stage," page ",g.page," progress ",g.progress," / ",g.trail.size()," nodes ",get_node_count()," expected ",base_nodes," t ",t," held ",g.hud.held)
					failures+=1
				g.hud.held.clear()
				g.action("menu")
		if t-last>=60 or t>=end:
			samples.sort()
			print("SOAK ",second," fps ",snappedf(samples.size()/(t-last),0.01)," p95 ms ",snappedf(samples[int(samples.size()*0.95)],0.01)," static MiB ",int(Performance.get_monitor(Performance.MEMORY_STATIC)/1048576)," nodes ",get_node_count()," objects ",Performance.get_monitor(Performance.OBJECT_COUNT)," failures ",failures)
			last=t
			samples.clear()
	if t>=end:
		if street:
			print("Street impacts ",collisions," full district loads ",full_loads)
			if end%45!=0 or collisions!=floori(end/45.):
				failures+=1
		if interrupt and (end%45!=0 or resumed==0 or resumed!=floori(end/45.)):
			failures+=1
		print("SOAK finished ",ticks," frames, errors ",failures," deliberate resumes ",resumed)
		quit(1 if failures else 0)
	return false
