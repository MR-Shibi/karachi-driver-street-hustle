extends SceneTree
const Game=preload("res://scripts/main.gd")
const Voice=preload("res://scripts/voices.gd")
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
	g.start()
	var c=g.c
	var s=g.services
	var streams={}
	for key in Voice.LINES:
		var line=Voice.LINES[key]
		check(not line[0].is_empty() and line[1].get_length()>.3 and line[1].get_length()<5.,key+" clip")
		check(not streams.has(line[1].resource_path),key+" separate recording")
		streams[line[1].resource_path]=true
	check(streams.size()==98,"all lines present")
	check(s.present(g,0) and not s.present(g,2),"garage at first spawn")
	for i in range(4):
		c.online=true
		c.select(0)
		c.accept()
		c.interact(c.STOPS[c.ride.from],0.)
		c.interact(c.STOPS[c.ride.to],0.)
		c.cancel()
	var cash=c.credits
	for j in range(4):
		g.spawn(0,g.map.parking_pose(c.STOPS[0])[0])
		g.m.damage.fill(0)
		g.m.damage[j]=31
		g.action("garage_nav")
		check(g.page=="","no remote menu")
		check(preload("res://tests/visit.gd").inspect_car(g),"on-site inspection")
		check(g.page=="garage" and s.line==Voice.LINES[["bonnet","boss","bumper","boss"][j]][0],"diagnosis")
		g.action("diagnose")
		g.action("repair")
		cash-=62
		check(g.m.condition_percent()==100 and c.credits==cash and s.line=="Lo boss, gaari fit hai. Aaraam se jaana!","proportional physical repair")
		g.action("close")
		g.action("menu")
		g.spawn(0,g.map.parking_pose(c.STOPS[0])[0])
	g.m.damage[0]=8
	check(preload("res://tests/visit.gd").inspect_car(g),"on-site inspection")
	check(s.line==Voice.LINES.plug[0],"plug line")
	g.action("shop_nav")
	check(g.goal==2 and not g.path.is_empty() and g.page=="","showroom route")
	g.action("buy")
	check(not c.owns_sedan and c.credits==cash,"cannot buy from GPS")
	for i in [0,2]:
		for distance in [0.,4.,5.5,5.51,12.,40.]:
			for v in [0.,.1,-1.,7.]:
				g.m.pos=c.STOPS[i]+Vector2.RIGHT*distance
				g.m.speed=v
				check(not s.present(g,i),"no service from the traffic lane")
		var spot=g.map.parking_pose(c.STOPS[i])
		g.m.pos=spot[0]
		g.m.speed=0.
		g.m.yaw=spot[1]
		check(s.present(g,i),"parked manually")
		g.m.yaw+=PI*.5
		check(not s.present(g,i),"no service across traffic")
	check(preload("res://tests/visit.gd").showroom(g),"entered on foot")
	check(g.page=="shop" and g.exhibit==1 and g.sound.voice.stream==Voice.LINES.welcome[1],"greeting and sales car")
	g.action("price")
	check(s.speaker==2 and g.sound.voice.stream==Voice.LINES.price[1],"second adviser")
	g.action("repair")
	check(g.m.damage[0]==8,"no repair at showroom")
	g.action("compare")
	g.action("buy")
	check(not c.owns_sedan,"cannot accidentally purchase while looking at hatch")
	g.action("specs")
	g.action("buy")
	g.action("buy")
	check(c.owns_sedan and c.credits==cash-1050,"single debit")
	g.action("sedan")
	check(c.active==0,"no showroom switch")
	g.action("close")
	check(g.goal==10 and g.page=="chapter","home route on foot")
	g.action("sedan")
	check(c.active==0,"no remote switch")
	g.chapter.hide(g)
	check(preload("res://tests/visit.gd").at_home(g,1),"choose car at home")
	check(c.active==1 and g.m.model==1 and c.panels[0][0]==8,"switch after travelling")
	c.online=true
	check(c.select(0),"online passenger selected")
	c.accept()
	g.refresh()
	var prior=g.goal
	g.action("garage_nav")
	check(g.goal==prior and g.page=="" and not s.present(g,0),"passenger takes priority")
	g.action("shop_nav")
	check(g.goal==prior and g.page=="","passenger route kept")
	g.action("menu")
	for p in g.sound.get_children():
		p.stop()
	await create_timer(.3).timeout
	print("Service gates and voices ",count," checks, failures ",faults)
	quit(1 if faults else 0)
