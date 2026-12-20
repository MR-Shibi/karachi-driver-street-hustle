extends SceneTree
const Game=preload("res://scripts/main.gd")
const Visit=preload("res://tests/visit.gd")
var errors=0
var checks=0

func _initialize():
	call_deferred("run")

func check(ok,label):
	checks+=1
	if not ok:
		print("FAILED ",label)
		errors+=1

func run():
	var g=Game.new()
	root.add_child(g)
	var c=Game.Career.new()
	g.home=c
	g.c=c
	c.female=true
	c.lessons=6
	c.issue_licence("Hina","01/01/1999")
	c.first_keys()
	g.action("career")
	check(g.chapter.step=="yard" and g.yard.stage=="gift" and g.sound.voice.stream==g.sound.line("abbu"),"Abbu gives keys")
	check(g.chapter.actor.female and g.sound.line("agle")==preload("res://scripts/voices.gd").LINES.f_agle[1],"female model and voice")
	check(g.m.condition_percent()==50 and c.credits==0,"damaged starter")
	g.action("use")
	check(not c.gift,"received once")
	for i in 11:
		g.hud.held[0]="gas"
		g.chapter.tick(g,.1)
	g.hud.held.clear()
	g.action("use")
	check(g.yard.manual and g.yard.pilot.pos.y<0.,"stays inside until driven")
	var at=g.yard.pilot.pos
	g.action("use")
	# It is valid to get straight back out in the parked bay.
	check(g.c.inside and not g.yard.manual and g.page=="chapter","cancel without driving")
	g.chapter.walk.p=Vector2(g.yard.SLOTS[0],1.35)
	g.action("use")
	for i in 60:
		g._physics_process(1./60.)
	check(g.yard.manual and g.yard.pilot.pos==at,"no auto drive")
	for i in 160:
		g.yard.physics(g,1./60.,0,false,true,false)
	check(g.yard.pilot.speed==0. and g.yard.warning>0. and not g.yard.ready_to_leave(),"rear wall stops car")
	g.yard.pilot.set_pose(0,at,PI)
	check(Visit.manoeuvre(g,false),"drive through gate")
	check(g.page=="" and g.goal==0 and g.can_phone(),"walk to car and route to mechanic")
	g.action("horn")
	check(g.sound.my_horn.playing,"own horn")
	g.action("lights")
	check(not g.m.headlights(g.world.night),"toggle lights")
	g.action("lights")
	check(g.m.headlights(g.world.night),"lights back")
	var event=InputEventKey.new()
	event.keycode=KEY_R
	event.pressed=true
	g._unhandled_input(event)
	check(g.m.gear==1,"R no longer changes gear")
	g.spawn(0,Vector2(-5.8,91))
	g.action("exit_car")
	Visit.finish_door(g)
	var work=g.services.work
	g.chapter.walk.p=work.at+Vector2.RIGHT*.87
	g.action("use")
	check(work.duty=="busy" and g.sound.voice.stream==g.sound.line("busy"),"busy voice")
	check(Visit.inspect_car(g),"hands over keys")
	check(c.quote()==100,"quote")
	g.action("repair")
	g.action("repair")
	check(c.debt==100 and c.ledger.size()==1 and g.m.condition_percent()==100 and c.credits==0,"repair once on udhar")
	check(g.sound.voice.stream==g.sound.line("udhar"),"udhar voice")
	var copy=Game.Career.new()
	check(copy.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and copy.debt==100 and not copy.gift,"saved account")
	var forged=c.snapshot()
	forged.transactions[0].cost=-1
	check(not copy.restore(forged),"invalid debt")
	var position=g.m.pos
	g.action("close")
	check(g.page=="chapter" and g.m.pos==position and g.m.speed==0.,"leave workshop on foot, car untouched")
	g.chapter.hide(g)
	g.spawn(0,position)
	check(Visit.inspect_car(g) and g.services.debt_question,"ask again without any credits")
	g.action("pay_udhar")
	check(g.services.debt_question and c.credits==0 and c.debt==100,"empty wallet cannot pay")
	g.action("next_time")
	check(g.sound.spoken_key=="agle" and c.debt==100,"spoken promise with zero balance")
	check(copy.restore(c.snapshot()) and copy.female,"saved driver")
	copy.credits=32
	check(copy.pay_udhar()==32 and copy.credits==0 and copy.debt==68 and copy.pay_udhar()==0,"partial payment only once")
	g.action("close")
	g.chapter.hide(g)
	g.spawn(0,g.map.START,PI*.5)
	g.action("phone")
	g.action("online")
	check("available" in g.note,"ride alert")
	g.action("select1")
	check(c.ride.get("price")==560 and c.ride.get("from")==12,"560 lane request")
	g.action("ask200")
	check(g.page=="fare" and c.ride.price==560 and c.ride.last==760,"declined high bid")
	g.action("ask150")
	check(c.stage=="pickup" and c.ride.price==710 and g.goal==12,"710 accepted")
	g.spawn(0,c.STOPS[12],0.)
	g.action("use")
	check(c.stage=="drive","north lane pickup "+g.note)
	if c.stage=="drive":
		g.walk_guest(g.walk_duration+.05)
		g.m.pos=c.STOPS[8]
		g.m.yaw=0.
		g.action("use")
		check(c.stage=="result" and c.credits==780 and c.debt==100 and c.repaid==0,"fare does not take udhar")
		g.walk_guest(g.walk_duration+.05)
		g.action("finish")
		check(g.can_phone(),"drop-off exception")
		g.m.speed=.5
		g._physics_process(1./60.)
		g.m.speed=0.
		check(not g.can_phone(),"drop-off expires")
		check(copy.restore(c.snapshot()) and copy.debt==100 and copy.credits==780,"cash and debt restored")
		g.action("pay_udhar")
		check(c.debt==100,"no remote repayment")
		g.spawn(0,Vector2(-5.8,91))
		check(Visit.inspect_car(g) and g.services.debt_question and g.sound.spoken_key=="pichla","Ustad asks for last bill")
		g.action("next_time")
		check(c.debt==100 and c.credits==780 and g.sound.spoken_key=="agle","promise on next visit")
		g.action("close")
		g.chapter.hide(g)
		g.spawn(0,Vector2(-5.8,91))
		check(Visit.inspect_car(g) and g.services.debt_question,"asks again")
		g.action("pay_udhar")
		g.action("pay_udhar")
		check(c.debt==0 and c.credits==680 and copy.restore(c.snapshot()) and copy.debt==0 and copy.credits==680,"pay in person once")
	var d=Game.Career.new()
	d.online=true
	d.select(0)
	var key=d.ride.key
	check(d.counter(d.ride.price+200)=="counter" and d.counter(d.ride.price+150)=="declined","second rejection")
	check(d.offers().all(func(o):return o.key!=key),"declined ride gone")
	d.select(0)
	key=d.ride.key
	d.dismiss()
	check(d.offers().all(func(o):return o.key!=key),"driver rejection")
	for k in 4:
		d.refresh_offers()
		d.select(1)
		check(d.ride.from in [11,12] or d.ride.to in [11,12],"street rotation")
		d.dismiss()
	g.action("menu")
	for channel in g.sound.get_children():
		channel.stop()
	await create_timer(.3).timeout
	print("Homecoming and fares ",checks," checks, ",errors," failures")
	quit(1 if errors else 0)
