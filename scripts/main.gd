extends Node3D
const Motor=preload("res://scripts/motor.gd")
const District=preload("res://scripts/district.gd")
const Career=preload("res://scripts/career.gd")
const Art=preload("res://scripts/art.gd")
const HUD=preload("res://scripts/hud.gd")
var family_call=preload("res://scripts/family_call.gd").new()
var chapter=preload("res://scripts/chapter.gd").new()
var sound=preload("res://scripts/sound.gd").new()
var home=Career.new()
var c=home
var m=Motor.new()
var map=District.new()
var world=Art.new()
var hud=HUD.new()
var camera=Camera3D.new()
var camera_mode=0
var cars=[]
var traffic
var safety=preload("res://scripts/people.gd").new()
var services=preload("res://scripts/services.gd").new()
var reactions=preload("res://scripts/reactions.gd").new()
var crashes=preload("res://scripts/collisions.gd").new()
var showroom
var exhibits=[]
var exhibit=0
var rotation_view=0.
var marker
var cross
var party=preload("res://scripts/passengers.gd").new()
var guest
var trolley
var dots=[]
var page="menu"
var last="menu"
var note=""
var note_life=0.0
var goal=-1
var custom=-1
var path=[]
var route_tick=0.0
var distance=0
var instruction=""
var practice=false
var parked=PackedVector2Array()
var first_pos=Vector2.ZERO
var first_yaw=0.
var before_car=[]
var before_van=[]
var first_issue=""
var blocker=""
var trail=[]
var open_angle=0.
var progress=0.
var safe_pos=Vector2.ZERO
var safe_yaw=0.
var safe_age=0.
var footsteps=Curve2D.new()
var reserved=[]
var walk_duration=1.
var walking=0.
var brake_light=false
var bump_flash=0.
var bike_view=0.
var impact_text=""
var inspect_run=false
var boot_frames=0
var run_time=0.0
var trace_time=0.0
var frame_ms=[]
var report_due=5.0

func _ready():
	if OS.has_feature("web"):
		inspect_run=str(JavaScriptBridge.get_interface("window").location.hash)=="#qa"
	if OS.has_feature("web"):
		home.options.quality=0
	var timer=Time.get_ticks_msec()
	home.load_slots("user://karachi-1-")
	add_child(sound)
	add_child(world)
	world.district(map)
	traffic=preload("res://scripts/traffic.gd").new(world,map)
	for i in range(3):
		cars.append(world.car(i))
	showroom=world.part(world,Vector3(390,0,0))
	world.piece(showroom,Vector3(0,-0.24,0),Vector3(65,0.25,50),"14323d")
	world.piece(showroom,Vector3(0,-0.01,0),Vector3(6.2,0.05,6.2),"54646a",Vector3.ZERO,world.tube)
	world.piece(showroom,Vector3(0,-0.069,0),Vector3(6.27,0.05,6.27),"ffb446",Vector3.ZERO,world.tube)
	world.piece(showroom,Vector3(-5,5,-6),Vector3(55,12,0.5),"294650")
	for side in range(-4,6):
		world.piece(showroom,Vector3(side*1.5,3,-5.6),Vector3(0.045,6,0.1),"e7a84d")
	for i in range(3):
		var display=world.car(i)
		display.node.reparent(showroom,false)
		exhibits.append(display)
	services.build(self)
	showroom.visible=false
	party.build(self)
	guest=party.people[0]
	guest.visible=false
	trolley=world.part(world)
	world.piece(trolley,Vector3(0,0.39,0),Vector3(0.76,0.47,0.83),"243347")
	for h in [0.21,0.51,0.89]:
		world.piece(trolley,Vector3(0,h,0),Vector3(0.79,0.043,0.86),"ffc254")
	world.piece(trolley,Vector3(0,0.75,0),Vector3(0.69,0.33,0.78),"683e36")
	for s in [-1,1]:
		for k in [-1,1]:
			world.piece(trolley,Vector3(0.31*s,0.11,0.31*k),Vector3(0.108,0.23,0.23),"151827",Vector3(0,0,PI/2),world.tube)
	trolley.visible=false
	marker=world.part(world)
	for i in range(28):
		var a=i*TAU/28
		world.piece(marker,Vector3(sin(a)*4.5,0.04,cos(a)*4.5),Vector3(0.76,0.05,0.18),"ffbc3e",Vector3(0,a,0))
	cross=world.part(world)
	for s in [-1,1]:
		world.piece(cross,Vector3.ZERO,Vector3(1.1,0.17,0.13),"ff3136",Vector3(0,0,0.79*s))
	cross.visible=false
	for i in range(34):
		var obj=world.piece(world.part(world),Vector3.ZERO,Vector3(0.24,0.042,1.17),"54ffba")
		dots.append(obj)
	camera.near=0.06
	camera.far=280
	add_child(camera)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.g=self
	settings()
	title()
	print("Mind The Van 0.5.0 | district ready in ",Time.get_ticks_msec()-timer," ms")

func settings():
	var preset=int(home.options.quality)
	world.get_node("Evening").shadow_enabled=preset>0
	world.lighting(home.options.night)
	get_viewport().scaling_3d_scale=[0.75,0.90,1.0][preset]
	get_viewport().msaa_3d=Viewport.MSAA_2X if preset==2 else Viewport.MSAA_DISABLED

func touch():
	return home.options.touch or DisplayServer.is_touchscreen_available()

func title():
	chapter.hide(self)
	services.work.reset_job()
	safety.reset(self)
	reactions.reset(traffic.street.people)
	page="menu"
	parked.clear()
	c=home
	c.cancel()
	c.online=false
	practice=false
	var hub=map.CHOWK
	m.set_pose(0,hub+Vector2(-1.14,1.39),-.555)
	world.pose(cars[0],m,false)
	for i in 3:
		cars[i].node.visible=i==0
	reset_doors()
	guest.visible=false
	walking=0
	clear_gps()
	var center=Vector3(hub.x,0,hub.y)
	camera.position=center+Vector3(-6.57,1.31,-2.53)
	camera.look_at(center+Vector3(.35,1.91,-.14))
	camera.fov=52

func clear_gps():
	path=[]
	goal=-1
	custom=-1
	marker.visible=false
	for obj in dots:
		obj.visible=false

func reset_doors():
	party.clear(self)
	chapter.door.reset(self)
	trolley.visible=false
	cross.visible=false
	open_angle=0
	for door in cars[2].doors:
		door.rotation.y=0

func spawn(id,p,angle=0.0):
	safety.reset(self)
	sound.voice.stop()
	sound.startle.stop()
	# Re-evaluate the waiting spot against the recovered car and the reset traffic.
	guest.visible=false
	walking=0.
	# A previously safe point can now be occupied by a displaced parked car.
	var extra=[parked] if id==2 and not parked.is_empty() else []
	if map.blocked(map.box(p,angle,m.SIZE[id]),p,extra):
		var clear=false
		for radius in range(1,15):
			for index in range(8):
				var candidate=p+Vector2.UP.rotated(angle+PI*.25*index)*radius
				if not map.blocked(map.box(candidate,angle,m.SIZE[id]),candidate,extra):
					p=candidate
					clear=true
					break
			if clear:
				break
	m.set_pose(id,p,angle)
	m.damage=c.panels[id]
	bump_flash=0
	bike_view=0.
	impact_text=""
	safe_pos=p
	safe_yaw=angle
	camera_mode=0
	for i in range(3):
		cars[i].node.visible=i==id or (id==2 and i==c.active)
	reset_doors()
	reactions.reset(traffic.street.people)
	traffic.street.has_visitors=false
	traffic.reset(m)
	crashes.reset(self)
	world.pose(cars[id],m,false)
	if c.stage=="drive" and not practice:
		party.count=c.ride.get("seats",1)
		party.pose(self)
	page=""
	update_camera(1,true)
	refresh()

func start(special=false):
	family_call.reset()
	crashes.new_session(self)
	practice=special
	c=Career.new() if practice else home
	c.stage="idle"
	c.ride={}
	c.turn=0
	guest.visible=false
	walking=0
	parked.clear()
	clear_gps()
	before_car=[]
	before_van=[]
	first_issue=""
	trail=[]
	if practice:
		c.ride=c.request("The Ali family",1,4,600,"Wedding")
		c.stage="drive"
		spawn(0,Vector2(-3,-143))
	else:
		var p=c.STOPS[c.last_place]
		if c.last_place==10:
			spawn(c.active,map.START,PI*.5)
		else:
			spawn(c.active,p,PI if c.last_place==4 else 0)
		note_life=0

func notify(message):
	note=message
	note_life=3.3

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready():
		hud.held.clear()
		if page=="":
			page="pause"
		elif page=="chapter" and not chapter.paused:
			chapter.respond(self,"pause")

func _unhandled_input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if page=="chapter":
			var choice={KEY_E:"use",KEY_ENTER:"use",KEY_ESCAPE:"pause",KEY_TAB:"pause",KEY_SPACE:"skip"}.get(ev.keycode,"")
			if choice!="":
				action(choice)
		elif page=="call" and ev.keycode in [KEY_E,KEY_ENTER]:
			action("use")
		elif page=="menu" and ev.keycode in [KEY_ENTER,KEY_Q]:
			action("career" if home.intro_seen or ev.keycode==KEY_Q else "chapter")
		elif ev.keycode==KEY_ESCAPE:
			if page!="menu":
				action("pause" if page=="" else "close")
		elif page=="":
			var key={KEY_Y:"answer",KEY_N:"later",KEY_X:"exit_car",KEY_H:"home_nav",KEY_G:"garage_nav",KEY_B:"shop_nav",KEY_P:"phone",KEY_M:"map",KEY_C:"camera",KEY_I:"inspect",KEY_V:"overhead",KEY_E:"use",KEY_R:"gear",KEY_F:"forward",KEY_TAB:"pause"}.get(ev.keycode,"")
			if key!="":
				action(key)
		elif ev.keycode in [KEY_P,KEY_M,KEY_TAB] and page in ["pause","map","phone","wallet"]:
			action("close")

func action(a):
	if family_call.action(self,a):
		return
	if a in ["close","menu","shop_nav","garage_nav","hatch","sedan"] and page in ["shop","garage"]:
		sound.voice.stop()
		if page=="garage" and a in ["close","shop_nav","garage_nav"]:
			services.work.reset_job()
			if a=="close":
				world.pose(cars[m.model],m,false,false)
				chapter.step="street"
				chapter.walk.opening=false
				chapter.line="Keys returned. Walk up to either front door to drive."
				chapter.remaining=3.
				page="chapter"
				chapter.tick(self,0.)
				return
	if home.options.sound:
		sound.click.play()
	note_life=0
	if page=="chapter":
		chapter.respond(self,a)
		return
	if a.begins_with("select"):
		if c.select(a.right(1).to_int()):
			page="fare"
		return
	if a.begins_with("set_"):
		var k=a.substr(4)
		home.options[k]=(int(home.options[k])+1)%3 if k=="quality" else not home.options[k]
		settings()
		home.save()
		return
	match a:
		"menu": title()
		"chapter": chapter.begin(self)
		"exit_car": chapter.walk.leave(self)
		"career":
			home.intro_seen=true
			start()
		"practice": start(true)
		"pause": page="pause"
		"help","settings":
			last=page
			page=a
		"close":
			match page:
				"settings","help": page=last
				"fare":
					c.cancel()
					page="phone"
				"wallet": page="phone"
				"result": action("finish")
				"handoff": action("retry")
				_: page=""
		"phone","map":
			if absf(m.speed)>0.25:
				notify("Stop before opening "+("your phone." if a=="phone" else "the map."))
			elif c.stage not in ["doors","trolley"]:
				page=a
		"wallet": page="wallet"
		"online":
			if c.stage=="idle":
				c.online=not c.online
			else:
				notify("Finish or end the current trip first.")
		"refresh": c.turn+=1
		"accept","ask50","ask100":
			var result="accepted"
			if a=="accept":
				c.accept()
			else:
				result=c.counter(c.ride.price+(50 if a=="ask50" else 100))
			if result=="accepted":
				page=""
				custom=-1
				notify("Fare agreed   •   %d Cr"%c.ride.price)
				refresh()
			elif result=="declined":
				page="phone"
				notify("Passenger declined. Choose another ride.")
		"decline":
			c.cancel()
			page="phone"
		"abandon": page="abandon"
		"end":
			if practice:
				title()
			else:
				c.cancel()
				start()
		"home_nav":
			if practice or c.stage!="idle":
				notify("Finish your current ride first.")
			else:
				custom=10
				page=""
				refresh()
				notify("Home   •   Stop at the crossing to go upstairs")
		"shop_nav","garage_nav":
			var stop=2 if a=="shop_nav" else 0
			if practice or c.stage!="idle":
				notify("Finish your current ride first.")
			elif stop==2 and services.present(self,stop):
				services.enter(self,stop==2)
			else:
				custom=stop
				page=""
				refresh()
				notify("GPS   •   "+c.NAMES[stop]+"   /   Park in the marked bay")
		"turn_left": rotation_view-=0.66
		"turn_right": rotation_view+=0.66
		"buy","repair","hatch","sedan","compare","specs","price","diagnose":
			services.handle(self,a)
		"inspect":
			if absf(m.speed)>.05 or walking>0:
				notify("Stop first to inspect the bodywork.")
			elif page=="" and c.stage not in ["doors","trolley"]:
				page="inspect"
				exhibit=m.model
				rotation_view=PI+.28+PI*.5*m.damage.find(m.damage.max())
		"finish","deal_after":
			party.clear(self)
			walking=0.
			if practice:
				start()
			else:
				var wedding=c.ride.kind=="Wedding"
				c.cancel()
				parked.clear()
				if wedding:
					spawn(c.active,first_pos,first_yaw)
					if not c.demo_played and a=="finish":
						custom=10
						notify("An idea for the demo! Follow GPS home, then press E.")
				else:
					page=""
				before_car=[]
				before_van=[]
				first_issue=""
				trail=[]
				if a=="deal_after":
					custom=2
				refresh()
		"retry":
			c.panels[2].fill(0)
			c.stage="van"
			spawn(2,Vector2(3,-145))
		"repark":
			c.stage="park"
			parked.clear()
			spawn(c.active,first_pos,first_yaw)
		"recover":
			spawn(m.model,safe_pos,safe_yaw)
			if c.stage in ["trolley","doors"]:
				action("retry")
		"camera","overhead":
			camera_mode=2 if a=="overhead" else (camera_mode+1)%4
			update_camera(1,true)
		"gear","forward":
			if absf(m.speed)<0.25 and crashes.player==null:
				m.gear=1 if a=="forward" else -m.gear
			else:
				notify("Brake to a stop before changing gear.")
		"use": use()

func objective():
	var d=str(distance)+" m   •   "
	var stop="Stop in the gold ring and press E" if distance<=18 else instruction
	match c.stage:
		"pickup": return ["Pick up "+c.ride.name,d+c.NAMES[c.ride.from]+"   /   "+("Stop and press E" if distance<=18 else instruction)]
		"drive": return ["Drop off at "+c.NAMES[c.ride.to],d+stop]
		"park": return ["Park inside the wedding courtyard","Leave the gate clear. The photographer is next."]
		"van": return ["Park the photographer’s van","Leave 2.3 m at the rear, then open the doors."]
		"doors": return ["Doors open","Press E to unload the photography trolley."]
		"trolley": return ["Deliver equipment","Hold W or Go to push the trolley along the path."]
	if custom==7 and c.errand==1:
		return ["Bakery   /   Milk for Mama",d+stop]
	if custom==10:
		return ["Head home   /   Pehla Player",d+("Park, exit and walk to the brown door" if distance<=18 else instruction)]
	if custom>=0:
		var service="Stop in the bay and tap the gold button" if touch() else "Park in the marked bay and press E"
		if custom==0:
			service="Park, exit and find Ustad inside"
		return [c.NAMES[custom]+("   /   Repair & switch" if custom==0 else "   /   Buy a car"),d+(service if distance<=18 else instruction)]
	return ["Explore Karachi",("P   •   View nearby requests" if c.online else "P   •   Go online to receive fares")+"     /     M   •   Map"]

func context():
	if absf(m.speed)>0.25 or crashes.player!=null or party.blocked(self) or (c.stage=="van" and not map.fallen.is_empty()):
		return ""
	match c.stage:
		"pickup","drive":
			return ("Pick up passenger" if c.stage=="pickup" else "Drop off") if c.at_stop(m.pos,m.speed) else ""
		"park": return "Confirm parking" if map.COURT.has_point(m.pos) else ""
		"van": return "Open rear doors" if map.COURT.has_point(m.pos) else ""
		"doors": return "Unload equipment"
		"idle":
			if family_call.at_shop(self):
				return "Collect milk for Mama"
			if not practice and m.pos.distance_to(map.CHOWK)<=5.5:
				return "Walk home"
			for i in [0,2]:
				if services.present(self,i):
					return "Exit to find Ustad" if i==0 else "Visit showroom"
	return ""

func use():
	var act=context()
	if act=="":
		notify("Stop at your destination first.")
		return
	match c.stage:
		"idle":
			if act=="Collect milk for Mama":
				family_call.collect(self)
			elif act in ["Walk home","Exit to find Ustad"]:
				chapter.walk.leave(self)
			else:
				services.enter(self,act=="Visit showroom")
		"pickup","drive":
			var pickup=c.stage=="pickup"
			if walking>0. and party.count>1:
				notify("Give everyone time to board or get out.")
				return
			if pickup and not guest.visible:
				refresh()
				if not guest.visible:
					notify("Wait for a clear pickup spot.")
					return
			var origin=Vector2(guest.position.x,guest.position.z)
			var route=map.doorway(m.pos,m.yaw,m.SIZE[m.model],traffic.physical_boxes(m.pos,16.),origin,pickup)
			if route.is_empty():
				notify("Wait for a clear path or move closer to the passenger side.")
				return
			if c.interact(m.pos,m.speed):
				m.speed=0
				footsteps.clear_points()
				for point in route.points:
					footsteps.add_point(point)
				reserved=route.reserved
				party.start(self,pickup,route)
				if c.stage=="result":
					page="result"
				if c.stage=="park":
					notify("Family dropped off. Drive into the courtyard.")
				if pickup:
					if c.ride.to==3 and c.rides==0:
						notify(preload("res://scripts/voices.gd").LINES["campus"][0])
						note_life=5.3
						if home.options.sound:
							sound.speak("campus")
					else:
						notify("Passenger aboard   •   Follow the mint route")
			refresh()
		"park":
			for corner in m.footprint():
				if not map.COURT.has_point(corner):
					notify("Move fully into the courtyard.")
					return
			if map.overlap(m.footprint(),map.box(map.GATE,0,Vector2(4.3,4.6))):
				notify("Leave the carpet clear for guests.")
				return
			first_pos=m.pos
			first_yaw=m.yaw
			parked=m.footprint()
			world.pose(cars[m.model],m,false)
			c.stage="handoff"
			page="handoff"
		"van":
			for corner in m.footprint():
				if not map.COURT.has_point(corner):
					notify("Bring the whole van into the courtyard.")
					return
			if not crashes.active.is_empty():
				notify("Wait until both vehicles stop.")
				return
			var result=map.unloading(m.pos,m.yaw,parked)
			if before_car.is_empty():
				before_car=parked.duplicate()
				before_van=m.footprint()
				first_issue=result.error
			if result.error!="":
				blocker=result.error
				page="blocked"
				camera_mode=2
				cross.visible=result.has("point")
				cross.rotation.x=-PI/2
				if cross.visible:
					cross.position=Vector3(result.point.x,2.7,result.point.y)
				return
			cross.visible=false
			trail=result.path
			c.stage="doors"
			camera_mode=2
			progress=0
			refresh()
		"doors":
			c.stage="trolley"
			trolley.visible=true
			progress=0
			refresh()

func refresh():
	route_tick=0.32
	goal=c.goal_index()
	if goal<0 and c.stage=="idle":
		goal=custom
	path=map.route(m.pos,c.STOPS[goal]) if goal>=0 else []
	if c.stage in ["park","van"]:
		path=[m.pos,Vector2(m.pos.x,-164)]
	if c.stage in ["doors","trolley"]:
		path=trail
	marker.visible=goal>=0
	if goal>=0:
		var target=c.STOPS[goal]
		marker.position=Vector3(target.x,0,target.y)
		if c.stage=="pickup" and walking<=0 and not guest.visible:
			var axis=target.snapped(Vector2.ONE*map.SPACE)
			var side=Vector2.RIGHT if absf(axis.x-target.x)<absf(axis.y-target.y) else Vector2.DOWN
			var sign_side=-1 if (target-axis).dot(side)<=0 else 1
			var extra=traffic.physical_boxes(target,16.)
			extra.append(m.footprint())
			for lateral in [sign_side,-sign_side]:
				for along in [1.,-2.5,4.,-5.]:
					var p=target+side*((axis-target).dot(side)+6.25*lateral)+side.orthogonal()*along
					if not map.blocked(map.box(p,0,Vector2.ONE*.94),p,extra):
						guest.position=Vector3(p.x,0,p.y)
						guest.rotation.y=(-side*lateral).angle()*-1+PI/2
						if party.assemble(self,p,side.orthogonal(),extra):
							break
				if guest.visible:
					break
	var j=0
	var length=0.
	for i in range(1,path.size()):
		var a=path[i-1]
		var vec=path[i]-a
		var count=ceili(vec.length()/3.)
		for k in range(count):
			if j>=dots.size():
				break
			var q=a+vec*(k/float(count))
			dots[j].position=Vector3(q.x,0.047,q.y)
			dots[j].rotation.y=-vec.angle()-PI/2
			dots[j].visible=true
			j+=1
		length+=vec.length()
	distance=roundi(length)
	instruction=map.next_instruction(path,m.yaw)
	while j<dots.size():
		dots[j].visible=false
		j+=1

func gas():
	return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or hud.pressed("gas")

func _physics_process(dt):
	if page!="":
		return
	if c.stage in ["doors","trolley"]:
		open_angle=move_toward(open_angle,deg_to_rad(105),dt*2)
		for j in range(2):
			cars[2].doors[j].rotation.y=open_angle*(2*j-1)
		if c.stage=="trolley":
			if gas() and open_angle>=deg_to_rad(104):
				progress=minf(trail.size()-1,progress+dt*4)
			var idx=int(progress)
			var p=trail[idx].lerp(trail[mini(idx+1,trail.size()-1)],progress-idx)
			trolley.position=Vector3(p.x,0,p.y)
			if progress>=trail.size()-1:
				c.settle(c.ride.id,true)
				page="result"
		return
	var left=Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or hud.pressed("left")
	var right=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or hud.pressed("right")
	brake_light=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or hud.pressed("brake")
	var hand=Input.is_key_pressed(KEY_SPACE) or hud.pressed("hand")
	var person_box=PackedVector2Array()
	if guest.visible:
		var person=Vector2(guest.position.x,guest.position.z)
		person_box=map.box(person,0,Vector2.ONE*.88)
	reactions.update(self,dt,person_box,reserved if walking>0 else party.extra)
	safety.update(self,dt,person_box,reserved if walking>0 else party.extra)
	var extra=traffic.advance(dt,m,person_box,reserved if walking>0 else party.extra)
	for remark in traffic.remarks:
		reactions.road(self,remark[0],remark[1])
	if c.stage=="van":
		extra.append(parked)
	if guest.visible and walking<=0:
		extra.append_array(party.extra)
		extra.append(person_box)
	var old_speed=m.speed
	m.impact=false
	var vehicle_hit=false
	for arrival in traffic.car_contacts:
		if walking<=0 and crashes.strike(self,arrival.agent,arrival.axis,Vector2.UP.rotated(m.yaw)*m.speed,arrival.velocity,false):
			vehicle_hit=true
	if crashes.player==null:
		m.tick(dt,int(right)-int(left),gas() and walking<=0,brake_light,hand or walking>0,map,extra)
		if m.impact:
			var target=m.parking_hit
			if m.struck>=0 and m.struck<traffic.near_agents.size():
				target=traffic.near_agents[m.struck]
			elif m.struck>=0 and extra[m.struck]==parked:
				target=crashes.family
			if target!=null and not target.bike:
				vehicle_hit=crashes.strike(self,target,m.normal,m.incoming,null,true)
	var driving_impact=m.impact and not vehicle_hit
	crashes.advance(self,dt,person_box,reserved if walking>0 else party.extra,brake_light or hand)
	m.follow_road(map.pavement,dt)
	if traffic.landed and home.options.sound:
		sound.clatter.play()
	# An incoming motorcycle can reach the player before our own movement step.
	for contact in traffic.bike_contacts:
		if m.impact and m.struck>=0 and m.struck<traffic.near_agents.size() and traffic.near_agents[m.struck].node==contact.node:
			continue
		if m.dent(contact.axis,contact.relative,195.)>=0 and m.model!=2:
			c.save()
		bike_view=4.3
		bump_flash=.45
		reactions.road(self,contact.node,"crash")
		notify("Motorcycle down   •   Give the rider space.")
		if home.options.sound:
			sound.thud.play()
	if m.rough_hit and home.options.sound:
		sound.rumble.play()
	if driving_impact:
		impact_text=m.contact
		if m.struck>=0:
			var body=extra[m.struck]
			impact_text=traffic.labels[m.struck] if m.struck<traffic.labels.size() else "Traffic"
			if body==parked:
				impact_text="Parked car"
			elif guest.visible and (body==extra.back() or body in party.extra):
				impact_text="Passenger"
		var agent=traffic.near_agents[m.struck] if m.struck>=0 and m.struck<traffic.near_agents.size() else null
		var velocity=m.incoming
		var mass=INF
		if agent!=null:
			velocity-=agent.forward*agent.v
			mass=195. if agent.bike else (440. if agent.rick else 1230.)
			if agent.bike:
				for event in traffic.bike_contacts:
					if event.node==agent.node:
						velocity=event.relative
						m.normal=event.axis
				traffic.topple(agent,m.normal,velocity,m.mass())
		elif impact_text in ["Guest","Pedestrian","Passenger"]:
			mass=75.
		elif impact_text in ["Parked vehicle","Parked car"]:
			mass=1280.
		if impact_text in ["Guest","Pedestrian","Passenger"]:
			safety.impact(self,impact_text,m.rejected,velocity,person_box,reserved if walking>0 else party.extra)
		elif agent!=null and agent.bike:
			reactions.road(self,agent.node,"crash")
		elif impact_text!="Person down":
			reactions.notice(self,impact_text,velocity.length())
		var panel=m.dent(m.normal,velocity,mass)
		if panel>=0 and m.model!=2:
			c.save()
		if m.hit_speed>0.8:
			c.bumps+=1
			if home.options.sound:
				sound.thud.play()
		brake_light=true
		bump_flash=0.55 if m.hit_speed>0.8 else 0.2
		var escape="Press R to reverse." if m.gear>0 else "Press F to drive forward."
		if touch():
			escape="Tap D to reverse." if m.gear>0 else "Tap R to drive forward."
		if impact_text in ["Guest","Pedestrian","Passenger"] and m.hit_speed>.7:
			bike_view=2.8
		var label="Motorcycle down" if agent!=null and agent.fall!=null else impact_text
		if agent!=null and agent.fall!=null:
			bike_view=4.3
		notify(label+"   •   Stopped. "+escape)
	if c.stage=="drive" and absf(old_speed)>2:
		c.roughness+=maxf(0,absf(m.accel)-4.8)*dt*10
		c.roughness+=maxf(0,absf(m.steer*m.speed)-2.1)*dt*4
	safe_age+=dt
	if crashes.player==null and safe_age>3 and absf(m.speed)>2 and not map.blocked(map.box(m.pos,m.yaw,m.SIZE[m.model]+Vector2(1.5,1.5)),m.pos,extra):
		safe_pos=m.pos
		safe_yaw=m.yaw
		safe_age=0
	route_tick-=dt
	if route_tick<0:
		refresh()

func update_camera(dt,snap=false):
	var center=Vector3(m.pos.x,0,m.pos.y)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,-m.yaw)
	var lerp_speed=1.0 if snap or not home.options.motion else 1.0-exp(-dt*11)
	camera.fov=63
	match camera_mode:
		0:
			var back=7.9 if m.model==2 else 6.45
			var dest=center-forward*back+Vector3.UP*(4.5 if m.model==2 else 3.24)
			# Keep a fallen bike visible behind the bonnet. Respect reduced motion.
			var reveal=smoothstep(0.,1.,bike_view) if home.options.motion else 0.
			dest=dest.lerp(center-forward*3.6+Vector3.UP*8.2,reveal)
			var goal_cam=camera.position.lerp(dest,lerp_speed)
			# Clip the full boom from the car, including smoothing across corners.
			var delta=Vector2(goal_cam.x-center.x,goal_cam.z-center.z)
			var steps=maxi(1,ceili(delta.length()/0.24))
			for j in range(1,steps+1):
				var probe=m.pos+delta*(float(j)/steps)
				if map.blocked(map.box(probe,0,Vector2.ONE*0.36),probe):
					var clipped=m.pos+delta*(float(j-1)/steps)
					goal_cam=Vector3(clipped.x,maxf(3.3,goal_cam.y),clipped.y)
					break
			camera.position=goal_cam
			camera.look_at(center+forward*lerpf(3.5,2.1*m.gear,reveal)+Vector3.UP*lerpf(.86,0.,reveal))
		1:
			camera.position=cars[m.model].node.to_global(cars[m.model].eye)
			if home.options.motion:
				camera.position.y-=m.drop
			camera.look_at(camera.position+forward-Vector3.UP*(0.115-(m.pitch if home.options.motion else 0.)))
			camera.fov=78
		2:
			var altitude=15.0
			if page=="blocked":
				# Keep the doors and the obstruction visible beside the retry panel.
				center.x-=7.6
				center.z+=cos(m.yaw)*1.8
			if c.stage in ["trolley","doors"]:
				# Fit the complete trolley path in the portion above the action button.
				var extents=Rect2(m.pos,Vector2.ZERO)
				for pt in trail:
					extents=extents.expand(pt)
				for pt in m.footprint():
					extents=extents.expand(pt)
				altitude=maxf(18,maxf(extents.size.y+4,extents.size.x*0.7+5)*1.25)
				center=Vector3(extents.get_center().x,0,extents.get_center().y+0.5)
			camera.position=center+Vector3(0,altitude,0.01)
			camera.look_at(center,Vector3.FORWARD)
		3:
			var rear=Vector2(center.x,center.z)-Vector2(forward.x,forward.z)*(m.SIZE[m.model].y/2+0.13)
			# If the bumper lens would sit against a wall, show the car and stop line
			# together. A raised, level lens sees over the wall into empty space.
			var close=false
			for k in range(6):
				var probe=rear-Vector2(forward.x,forward.z)*(.22*k)
				if map.blocked(map.box(probe,0,Vector2.ONE*.36),probe):
					close=true
					break
			if close:
				camera.position=center+Vector3.UP*6.4
				camera.look_at(center-forward*(m.SIZE[m.model].y*.5+.25))
				camera.fov=55
			else:
				camera.position=Vector3(rear.x,1.19,rear.y)
				camera.look_at(camera.position-forward-Vector3.UP*.27)
				camera.fov=83

func walk_guest(dt):
	walking=maxf(0.,walking-dt)
	party.advance(self)

func _process(dt):
	if boot_frames < 3:
		boot_frames+=1
		if boot_frames==3 and OS.has_feature("web"):
			JavaScriptBridge.eval("window.mtvReady?.()",true)
	family_call.tick(self,dt)
	note_life-=dt
	bump_flash=maxf(0,bump_flash-dt)
	if page=="":
		services.work.phase+=dt
		bike_view=maxf(0,bike_view-dt)
	if page!="menu" and last=="menu" and page=="":
		last=""
	var was_preview=showroom.visible
	showroom.visible=page in ["shop","garage","inspect"]
	if showroom.visible:
		services.animate(page,dt)
		if home.options.motion:
			rotation_view+=dt*0.105
		for i in range(exhibits.size()):
			exhibits[i].finish.apply_damage([0,0,0,0] if page=="shop" else c.panels[i],world)
			exhibits[i].node.visible=exhibit==i
			exhibits[i].node.rotation.y=rotation_view
		var shift=3.1*maxf(1.0,get_viewport().get_visible_rect().size.aspect()/(16.0/9.0))
		camera.position=Vector3(390.0-shift,3.13,10.0)
		camera.look_at(Vector3(390.0-shift,0.8,0))
		camera.fov=39 if page=="inspect" else 46
	elif page=="chapter":
		chapter.tick(self,dt)
	elif page not in ["menu","settings","help"] and is_node_ready():
		world.pose(cars[m.model],m,brake_light,camera_mode==1 and page!="handoff")
		update_camera(dt,was_preview)
		if walking>0 and page in ["","result"]:
			walk_guest(dt)
	if page!="menu":
		party.pose(self)
	if page!="chapter":
		chapter.driver(self,dt)
	sound.mix(m,page=="" and c.stage not in ["doors","trolley"],c.stage,home.options.sound,page in ["shop","garage","chapter","call"])
	hud.queue_redraw()
	if inspect_run:
		trace(dt)

func trace(dt):
	# Local release testing observes the normal game. No commands or mutations.
	run_time+=dt
	trace_time-=dt
	frame_ms.append(dt*1000)
	if trace_time<=0:
		print("MTV ",JSON.stringify([page,c.stage,snappedf(m.pos.x,0.01),snappedf(m.pos.y,0.01),snappedf(m.speed,0.01),m.yaw,c.credits,c.active,c.rides,c.owns_sedan,c.online,c.ride.get("price",0),c.options.touch,m.condition_percent(),chapter.step,chapter.progress,chapter.walk.p.x,chapter.walk.p.y,services.work.duty,services.work.at.x,services.work.at.y,chapter.walk.verb(self) if page=="chapter" else ""]))
		trace_time=0.11
	if run_time>=report_due:
		frame_ms.sort()
		print("Perf ",frame_ms.size()/5.0," FPS / p95 ms ",frame_ms[int(frame_ms.size()*0.95)])
		frame_ms.clear()
		report_due+=5.0
