extends SceneTree
const Game=preload("res://scripts/main.gd")
var checks=0
var failures={}
var g
const DT=1./60

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		failures[label]=failures.get(label,0)+1
		if failures[label]==1:
			printerr(label," ",g.m.pos," ",g.reactions.line)

func run():
	g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=true
	g.start()
	var r=g.reactions
	for sample in [g.sound.startle.stream]:
		var data=sample.data
		var peak=0
		for i in range(0,data.size(),2):
			peak=maxi(peak,absi(data.decode_s16(i)))
		check(peak>=29000 and peak<=30000 and sample.get_length()>.5,"audible bounded PCM")
		check(data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"silent edges")
	g.spawn(0,Vector2(-3,54))
	r.notice(g,"Car",2.)
	check(r.shouts==0,"quiet tap")
	r.notice(g,"Car",10.)
	check(r.ttl>0 and r.speaker!=null and g.sound.voice.stream==r.Voice.LINES.warn[1],"immediate audible cry")
	check(r.visitor!=null and r.witnesses.size()<=3,"bounded response")
	r.notice(g,"Car",12.)
	check(r.shouts==1,"avoid repeating the same shout")
	g.page="pause"
	var life=r.ttl
	g._physics_process(.5)
	check(life==r.ttl,"paused reaction")
	g.page=""
	var closest=INF
	if r.visitor!=null:
		var target=r.visitor
		var p=target.p
		for tick in range(780):
			g._physics_process(DT)
			check(p.distance_to(target.p)<.05,"walking speed")
			p=target.p
			closest=minf(closest,p.distance_to(g.m.pos))
			check(not g.map.blocked(target.box,p,[g.m.footprint()]),"safe path")
			for a in g.traffic.agents:
				check(not g.map.overlap(a.box,target.box),"safe from traffic")
		check(closest<3 and r.argued and r.phrase in r.ANGRY and g.sound.voice.stream==r.Voice.LINES[r.phrase][1],"verbal confrontation")
		check(r.ttl==0 and not target.responding and not g.traffic.street.has_visitors and target.p==target.origin,"visitor returns home")
	g.home.options.sound=false
	g.sound.mix(g.m,true,g.c.stage,false)
	var before=g.sound.voice.stream
	g.spawn(0,Vector2(-3,54),-PI*.5)
	g.m.speed=7.
	for tick in range(60):
		g._physics_process(DT)
		if g.m.impact:
			break
	check(g.impact_text=="Pedestrian" and r.line.begins_with("Aah!") and r.ttl>0,"direct pedestrian reaction")
	check(g.sound.voice.stream==before and not g.sound.voice.playing,"mute with captions")
	var who=r.speaker
	check(r.visitor==null or r.visitor.node!=who,"person struck does not chase")
	g.spawn(0,Vector2(-6,-157),-PI*.5)
	g.m.speed=6.
	for tick in range(60):
		g._physics_process(DT)
		if g.m.impact:
			break
	check(r.fixed_guest==g.world.venue_people[0] and r.line.begins_with("Aah!"),"wedding guest cries out")
	check(not r.confrontation,"some residents only cry out")
	g.spawn(0,Vector2(144,144))
	r.notice(g,"Car",13.)
	check(r.ttl==0 and r.witnesses.is_empty() and r.fixed_guest==null,"no remote voices")
	print("Residents closest m ",closest," checks ",checks," failures ",failures)
	quit(0 if failures.is_empty() else 1)
