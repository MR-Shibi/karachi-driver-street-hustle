extends SceneTree
## A repeatable northbound approach in the left lane. Keep the real district,
## kerbs and road surface but isolate the car from unpredictable traffic.
const Motor=preload("res://scripts/motor.gd")
const District=preload("res://scripts/district.gd")
const DT=1./60.
var map=District.new()
var failures=0
var checks=0

func check(ok,message):
	checks+=1
	if not ok:
		failures+=1
		if failures<12:
			printerr("FAILED ",message)

func corner(kph,condition,side,lead=15.,gas=false,hz=60,id=0):
	var m=Motor.new()
	m.set_pose(id,Vector2(69.,-144.+lead))
	m.damage[0]=100-condition
	m.speed=kph/3.6
	var dt=1./hz
	var straight_at=INF
	var radius=0.
	var status="timeout"
	for frame in range(6*hz):
		# Same steering policy at every entry speed. Release just before 90°
		# to allow for centring. Check the whole vehicle on the outgoing road.
		var axis=side if absf(m.yaw)<deg_to_rad(88.) else 0
		m.drive(dt,axis,gas,false,false,map)
		m.follow_road(map.pavement,dt)
		check(not map.blocked(m.footprint(),m.pos),"corner penetration")
		if radius==0. and absf(m.input_lock)>.999:
			radius=m.BASE[id]/absf(tan(m.steer))
		if m.impact:
			m.dent(m.normal,m.incoming,INF)
			status="scrape" if m.scraping else m.contact
			break
		if axis==0 and is_inf(straight_at):
			straight_at=m.distance
		if m.distance-straight_at>=10. and side*(m.pos.x-72.)>11.:
			status="clear"
			break
	return [status,m.condition_percent(),snappedf(radius,.1),roundi(rad_to_deg(absf(m.yaw))),snappedf(m.pos.y,.1)]

func tap(kph,count):
	var m=Motor.new()
	m.set_pose(0,Vector2.ZERO)
	m.speed=kph/3.6
	for frame in 360:
		m.drive(DT,int(frame<count),false,false,false)
		if -m.pos.y>=12. or m.speed==0.:
			break
	return [snappedf(rad_to_deg(m.yaw),.01),snappedf(m.pos.x,.01)]

func kerbs():
	for id in [0,1,3,4]:
		for side in [-1,1]:
			for reverse in [false,true]:
				var m=Motor.new()
				var sign_gear=-1 if reverse else 1
				m.set_pose(id,Vector2(side*7.,43.),side*.22+(PI if reverse else 0.))
				m.select_gear(sign_gear)
				m.auto_back=reverse
				m.speed=-3.6 if reverse else 11.
				var scrapes=0
				var after=0
				for frame in 200:
					m.drive(DT,0,not reverse,reverse,false,map)
					check(not map.blocked(m.footprint(),m.pos),"kerb intrusion")
					if m.impact:
						check(m.scraping and m.normal.x*side>.99 and absf(m.speed)>2.,"shallow hit retains speed")
						scrapes+=1
					if scrapes:
						after+=1
						if after==45:
							break
				check(scrapes==1 and m.contact=="" and m.stopped_gear==0,"single scrape with free pedals")
				var x=absf(m.pos.x)
				# In reverse the front pivots toward the kerb first.
				for frame in (54 if reverse else 20):
					m.drive(DT,-side*sign_gear,not reverse,reverse,false,map)
					check(not map.blocked(m.footprint(),m.pos),"recovery clearance")
				check(absf(m.pos.x)<x and m.speed!=0.,"steer away model=%d reverse=%s from=%.2f to=%s yaw=%.2f speed=%.2f"%[id,reverse,x,m.pos,m.yaw,m.speed])
			var direct=Motor.new()
			direct.set_pose(id,Vector2(side*5.,43.),side*PI*.5)
			direct.speed=11.
			for frame in 50:
				direct.drive(DT,0,true,false,false,map)
			check(direct.contact=="Kerb" and direct.speed==0. and not direct.scraping,"square kerb impact")
			for frame in 85:
				direct.drive(DT,0,false,true,false,map)
			check(direct.speed<0. and direct.contact=="" and absf(direct.pos.x)<6.,"reverse off kerb")

func guidance():
	var m=Motor.new()
	m.set_pose(0,Vector2(69,-105))
	m.speed=70./3.6
	check(map.end_guidance(m).contains("40 km/h"),"warning before edge")
	for side in [-1,1]:
		var path=map.route(m.pos,Vector2(72.+side*48.,-144.))
		var cue=map.next_instruction(path,0.,m)
		check(cue.begins_with("Left" if side<0 else "Right") and cue.contains("40 km/h"),"early GPS cue "+cue)
	m.pos.x=-3.
	check(map.end_guidance(m)=="","court is open")
	m.pos=Vector2(69,-110)
	m.speed=35./3.6
	check(map.end_guidance(m)=="","no needless speed warning")
	m.speed=70./3.6
	var gap=map.turn_advice(m,56.,40)
	m.damage[0]=80
	m.load_kg=272.
	check(gap=="" and map.turn_advice(m,56.,40)!="","longer braking lead for load and damage")

func brake_on_cue(side,condition):
	var m=Motor.new()
	m.set_pose(0,Vector2(69,-82))
	m.speed=70./3.6
	m.damage[0]=100-condition
	var warned=false
	var delay=0.
	var braking=false
	var turn=false
	for i in 420:
		if not warned and map.end_guidance(m).contains("Slow"):
			warned=true
			delay=.55
		delay-=DT
		braking=warned and delay<=0. and m.speed*3.6>40.
		turn=turn or m.pos.y<=-131.
		m.drive(DT,side if turn and absf(m.yaw)<deg_to_rad(88.) else 0,false,braking,false,map)
		m.follow_road(map.pavement,DT)
		check(not m.impact and not map.blocked(m.footprint(),m.pos),"brake before bend")
		if absf(m.yaw)>deg_to_rad(87.) and side*(m.pos.x-72.)>14.:
			check(warned and m.condition_percent()==condition,"guided exit without damage")
			return
	check(false,"did not finish after braking")

func _init():
	kerbs()
	guidance()
	for side in [-1,1]:
		for condition in [100,54,20]:
			brake_on_cue(side,condition)
	for kph in [15,18,20]:
		print("tap ",kph," km/h, 100/150ms (angle deg, drift m over 12m) ",tap(kph,6)," ",tap(kph,9))
		check(tap(kph,9)[1]<.6 and tap(kph,6)[1]>.01,"lane correction")
	for kph in [30,35,40,45,49,50,51,55,60,70]:
		for side in [-1,1]:
			var full=corner(kph,100,side)
			var damaged=corner(kph,20,side)
			check(full[0]==damaged[0] and full.slice(2)==damaged.slice(2),"coasting parity at equal speed")
			check(full[0]==("Kerb" if kph<=35 else "clear"),"turn outcome %s"%kph)
			check(corner(kph,100,side,12.)[0]=="clear","shared entry %s"%kph)
			if kph==70:
				var late=corner(70,100,side,5.)
				check(late[0]=="Boundary wall" and late[1]<100 and corner(70,20,side,5.)[1]<20,"late input still damages")
			var window=[]
			for lead in range(8,31):
				if corner(kph,100,side,lead)[0]=="clear":
					window.append(lead)
			print(kph," ","L" if side<0 else "R"," 100/20 ",full," ",damaged," leads ",window," gas ",corner(kph,100,side,15.,true)[0])
	for hz in [30,60,120]:
		for side in [-1,1]:
			for condition in [20,54,100]:
				check(corner(51,condition,side,15.,true,hz)[0]=="clear","power on")
				check(corner(70,condition,side,5.,false,hz)[0]=="Boundary wall","late input")
				check(corner(55,condition,side,16.,false,hz)[0]=="clear","early input")
				for id in [0,1,3,4]:
					check(corner(40,condition,side,13.,false,hz,id)[0]=="clear","advisory speed, model %s"%id)
	print("Corner handling ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
