extends SceneTree
## Real-time, no save writes. Run with a graphics adapter, not --headless.
## 12 approaches, all four buyer cars, both camera modes. Reset at the
## start of a lane or after a collision has left the driver immobile.
const Game=preload("res://scripts/main.gd")
var g
var failed=0
var samples=[]
var frames=0
var total=0.
var moving=0
var prior=0
var first=0
var slot=-1
var stopped=0.
var car=-1
var last=Vector2.ZERO
var started_at=0.
var attempt=0
var traffic_count=0
var people_count=0
var turns=0
var cuts=0

func _initialize():
	call_deferred("start")

func start():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Sana","29/02/2000")
	g.home.female=true
	g.home.options.quality=1
	g.settings()
	g.start()
	traffic_count=g.traffic.agents.size()
	people_count=g.traffic.street.people.size()
	print("Traffic ",traffic_count," pedestrians ",people_count," adapter ",RenderingServer.get_video_adapter_name()," ",root.size)
	if traffic_count<20 or people_count<84:
		failed+=1
	prior=Time.get_ticks_usec()
	first=prior

func approach(t):
	car=g.c.STOCK[slot%4]
	g.c.active=car
	var road=[-75.,-3.,69.][(slot+attempt)%3]
	var angle=(slot+attempt)%4*PI*.5
	g.spawn(car,Vector2(road,125.).rotated(angle),angle)
	g.camera_mode=int(slot/4)%2
	g.m.speed=7.
	last=g.m.pos
	g.hud.held.clear()
	g.hud.held[0]="gas"
	started_at=t
	stopped=0.
	attempt+=1

func _process(_dt):
	if not first:
		return false
	var now=Time.get_ticks_usec()
	var t=(now-first)*.000001
	var dt=(now-prior)*.000001
	prior=now
	if dt>.05:
		print("Long frame ms ",snappedf(dt*1000.,.1)," at ",snappedf(t,.01)," s, approach ",slot," model ",car," mode ",g.camera_mode)
	samples.append(dt*1000.)
	frames+=1
	var index=floori(t/10.)
	if index>=12:
		samples.sort()
		if moving<frames*.48 or total<600. or cuts<8 or turns<4:
			failed+=1
		print("RUSH frames ",frames," FPS ",snappedf(frames/t,.01)," p95 ms ",snappedf(samples[int(.95*samples.size())],.01)," p99 ms ",snappedf(samples[int(.99*samples.size())],.01)," worst ",snappedf(samples.back(),.01))
		print("Distance ",roundi(total)," m, moving frames ",moving," steer events ",turns," changes ",cuts," errors ",failed)
		quit(1 if failed else 0)
		return false
	if index!=slot:
		slot=index
		attempt=0
		approach(t)
		return false
	if g.page!="" or not g.m.pos.is_finite() or not g.m.footprint().size()==4 or g.traffic.agents.size()!=traffic_count or g.traffic.street.people.size()!=people_count:
		failed+=1
	var delta=g.m.pos.distance_to(last)
	last=g.m.pos
	total+=delta
	if absf(g.m.speed)>1.:
		moving+=1
		stopped=0.
	else:
		stopped+=dt
	if stopped>1.2:
		approach(t)
		return false
	var phase=fmod(t-started_at,3.2)
	var key="left" if phase>1.1 and phase<1.36 else ("right" if phase>=1.36 and phase<1.73 else "")
	if key!=g.hud.held.get(1,""):
		if key=="left":
			turns+=1
		elif key=="right":
			cuts+=1
		g.hud.held[1]=key
	return false
