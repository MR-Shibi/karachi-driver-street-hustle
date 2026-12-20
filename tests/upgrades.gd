extends SceneTree
const Game=preload("res://scripts/main.gd")
const Visit=preload("res://tests/visit.gd")
var faults=0
var count=0

func check(ok,label):
	count+=1
	if not ok:
		faults+=1
		printerr(label)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.lessons=6
	g.home.issue_licence("Shoaib","01/01/2001")
	g.home.intro_seen=true
	g.start()
	var c=g.c
	var s=g.sound
	var base=s.Voice.LINES
	for key in base:
		if "{driver}" not in base[key][0]:
			continue
		var clip=s.line(key)
		check(clip!=base[key][1] and clip.get_length()>base[key][1].get_length()+.23,key+" spoken")
		check(s.line(key)==clip and "Shoaib" in c.caption(key),key+" cached and captioned")
		check(clip.data.slice(-2048)==base[key][1].data.slice(-2048),key+" ending intact")
		if "--examples" in OS.get_cmdline_user_args():
			clip.save_to_wav(ProjectSettings.globalize_path("res://../../work/drive12/"+key+".wav"))
	var original=s.line("answer")
	check(s.names.words("شعیب خان")==PackedStringArray(["shoaib","khan"]),"Urdu spelling")
	for example in ["Zara Khan","Ali","Aroosh","Ayan Qureshi","A-X","Moosa Nawaz","J"]:
		check(c.set_pronunciation(example),"change pronunciation")
		var clip=s.line("answer")
		check(clip.data!=original.data and clip.get_length()>base.answer[1].get_length(),example+" waveform")
		if example=="Zara Khan" and "--examples" in OS.get_cmdline_user_args():
			clip.save_to_wav(ProjectSettings.globalize_path("res://../../work/drive12/zara.wav"))
	check(c.driver_name=="Shoaib" and not c.set_pronunciation("a4"),"name unchanged")
	c.set_pronunciation("")
	g.action("menu")
	g.action("licence")
	g.action("listen")
	check(s.voice.playing and s.voice.stream.data==original.data,"card previews same sound")
	g.action("tune")
	g.licence.fields[0].text="Shoeb"
	g.action("listen")
	g.action("use")
	check(c.pronunciation=="Shoeb" and c.driver_name=="Shoaib","tune pronunciation only")
	g.action("close")
	check(not s.voice.playing,"stop preview")
	g.start()
	g.family_call.tick(g,7.)
	g.action("answer")
	g.family_call.tick(g,g.family_call.remaining+.001)
	check(s.voice.stream.data==original.data and g.family_call.remaining>original.get_length(),"personalised real call")
	g.family_call.tick(g,base.answer[1].get_length()+.29)
	check(g.family_call.idx==1,"room for name")
	for i in 4:
		g.family_call.tick(g,g.family_call.remaining+.01)
	g.action("use")
	s.speak("dairy")
	s.speak("cash")
	check(s.queued_reply=="cash" and s.voice.stream==s.line("dairy"),"named greeting before payment")
	s.stop_voice()
	for bad in [-1,0,2,3,4,5,null,1.7]:
		check(not c.buy(bad) and c.credits==0,"invalid stock or insufficient funds")
	var speed=0.
	for id in c.STOCK:
		if id:
			while c.credits<c.PRICES[id]:
				c.online=true
				c.select(0)
				c.accept()
				c.interact(c.STOPS[c.ride.from],0.)
				c.interact(c.STOPS[c.ride.to],0.)
				c.cancel()
			var before=c.credits
			var action={1:"sedan",3:"turbo",4:"gt"}[id]
			g.action("show"+str(id))
			g.action("buy")
			check(not c.owns(id),"no remote sale")
			check(Visit.showroom(g),"walk to Imran")
			g.action("show"+str(id))
			g.action("compare")
			check(g.exhibit==0,"compare hatch")
			g.action("compare")
			check(g.exhibit==id,"return to selected upgrade")
			g.action("price")
			g._process(.016)
			check(g.page=="shop" and g.exhibit==id and g.exhibits[id].node.visible,"view stock")
			g.action("buy")
			g.action("buy")
			check(c.owns(id) and c.credits==before-c.PRICES[id] and s.voice.stream==s.line("sold"),"one named sale")
			g.action(action)
			check(c.active!=id,"no showroom switch")
			check(Visit.at_home(g,id),"collect at home")
			check(c.active==id and g.m.model==id,"home switch")
			c.online=true
			check(c.offers()[2].price==c.PREMIUM[id] and c.offers()[2].kind==c.CLASSES[id],"upgrade fare")
		g.m.damage[0]=id+1
		var car=g.cars[id]
		g.m.speed=10.
		g.world.pose(car,g.m,false,true)
		var panel=car.dash
		check(car.shell.visible and panel.root.visible and panel.speed.text=="36" and panel.gear.text=="D1","live instruments")
		var rev_angle=panel.needles[0].rotation.z
		g.m.rpm=4700.
		g.m.speed=-2.
		g.m.gear=-1
		g.world.pose(car,g.m,false,true)
		check(panel.needles[0].rotation.z<rev_angle and panel.gear.text=="R" and panel.speed.text=="7","tachometer and reverse")
		g.m.gear=1
		g.m.speed=0.
		g.world.pose(car,g.m,false)
		check(not panel.root.visible and not panel.spokes.visible,"hide driver-only details")
		g.sound.mix(g.m,true,"idle",true)
		var model=preload("res://scripts/motor.gd").new()
		model.set_pose(id,Vector2.ZERO)
		for i in 720:
			model.tick(1./60.,0,true,false,false)
		check(model.speed>speed and is_equal_approx(model.speed,model.SPEED[id]),"real attainable speed")
		speed=model.speed
		var peak=model.speed
		model.tick(.2,0,false,true,false)
		check(is_equal_approx(peak-model.speed,model.BRAKE[id]*.2),"upgraded brakes")
		for angle in [-.14,0.,.14]:
			model.set_pose(id,Vector2(-3,68),angle)
			model.speed=peak
			var wall=g.map.box(Vector2(-3,64),0.,Vector2(5.,.1))
			model.tick(.25,0,true,false,false,g.map,[wall])
			check(model.impact and not g.map.overlap(model.footprint(),wall),"no tunnelling at peak")
		print(model.TITLES[id]," peak km/h ",snappedf(speed*3.6,.1))
		var snapshot=JSON.parse_string(JSON.stringify(c.snapshot()))
		var copy=Game.Career.new()
		check(copy.restore(snapshot) and copy.active==id and copy.pronunciation=="Shoeb","save active and voice")
		for owned in c.titles:
			check(copy.owns(owned) and copy.panels[owned][0]==owned+1 and not copy.buy(owned),"independent title and wear")
		if id==1:
			snapshot.transactions.back().erase("vehicle")
			snapshot.panels.resize(2)
			check(copy.restore(snapshot) and copy.owns_sedan,"legacy 0.10.0")
		if id:
			snapshot.transactions.back().vehicle=3 if id!=3 else 4
			check(not copy.restore(snapshot),"wrong price rejected")
	g.spawn(4,g.map.parking_pose(c.STOPS[0])[0])
	check(Visit.inspect_car(g),"GT inspection")
	g.action("repair")
	check(g.m.condition_percent()==100 and c.panels[3][0]==4,"independent repair")
	g.action("menu")
	s.stop_voice()
	for player in s.get_children():
		player.stop()
	await create_timer(.45).timeout
	print("Voices and upgrades ",count," checks, ",faults," failures")
	quit(int(faults>0))
