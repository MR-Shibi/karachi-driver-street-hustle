extends Node3D
const Motor=preload("res://scripts/motor.gd")
const District=preload("res://scripts/district.gd")
const Career=preload("res://scripts/career.gd")
const Art=preload("res://scripts/art.gd")
const HUD=preload("res://scripts/hud.gd")
var licence=preload("res://scripts/licence.gd").new()
var school=preload("res://scripts/lessons.gd").new()
var nav=preload("res://scripts/navigation.gd").new()
var family_call=preload("res://scripts/family_call.gd").new()
var chapter=preload("res://scripts/chapter.gd").new()
var sound=preload("res://scripts/sound.gd").new()
var home=Career.new()
var c=home
var m=Motor.new()
var map=District.new()
var world=Art.new()
var skid_marks=preload("res://scripts/skid.gd").new()
var hud=HUD.new()
var convoy=preload("res://scripts/convoy.gd").new()
var controls=preload("res://scripts/touch_drive.gd").new()
var mobile=OS.has_feature("android")
var compact=mobile or OS.has_feature("web")
var camera=Camera3D.new()
var camera_mode=0
var chase_yaw=0.
var chase_pan=0.
var chase_pace=0.
var chase_reach=0.
var cars=[]
var traffic
var safety=preload("res://scripts/people.gd").new()
var yard=preload("res://scripts/yard.gd").new()
var drop_at=Vector2.INF
var services=preload("res://scripts/services.gd").new()
var reactions=preload("res://scripts/reactions.gd").new()
var crashes=preload("res://scripts/collisions.gd").new()
var showroom
var exhibits=[]
var exhibit=0
var rotation_view=0.
var marker
var party=preload("res://scripts/passengers.gd").new()
var guest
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

var view:SubViewport
var canvas:TextureRect
var finish_pass=preload("res://scripts/finish_pass.gd").new()
var frozen=false
var overlay_key=[]
var cpu_ticks=0
var cpu_us=0
var cpu_traffic=0
var start_us=0
var street_us=0
var last_route_pos=Vector2.INF
var last_route_target=Vector2.INF
var last_route_yaw=0.

# Keep the last completed 3D render on the GPU during a modal. The HUD and
# audio stay live. No readPixels, texture upload, or lower resolution.
func make_view():
	view=SubViewport.new()
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.handle_input_locally=false
	view.size=get_window().size
	finish_pass.wrap(self,view)
	canvas=TextureRect.new()
	canvas.mouse_filter=Control.MOUSE_FILTER_IGNORE
	canvas.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	canvas.texture=view.get_texture()
	canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(canvas)
	view.add_child(world)
	view.add_child(skid_marks)
	view.add_child(camera)
	get_viewport().size_changed.connect(render_scale)

func _ready():
	if OS.has_feature("web"):
		inspect_run=str(JavaScriptBridge.get_interface("window").location.hash)=="#qa"
	if compact:
		home.options.quality=0
	var timer=Time.get_ticks_msec()
	home.load_slots()
	add_child(sound)
	make_view()
	world.district(map)
	traffic=preload("res://scripts/traffic.gd").new(world,map)
	traffic.street.deferred_pose=DisplayServer.get_name()!="headless"
	for i in range(1 if compact else 3):
		cars.append(world.car(i))
		school.mark(world,cars[i],i,home.lessons)
	showroom=world.part(world,Vector3(390,0,0))
	world.piece(showroom,Vector3(0,-0.24,0),Vector3(65,0.25,50),"14323d").set_meta("no_mirror",true)
	var turntable=world.tube.duplicate()
	turntable.radial_segments=96
	var platform=world.piece(showroom,Vector3(0,-0.01,0),Vector3(6.2,0.05,6.2),"54646a",Vector3.ZERO,turntable)
	world.piece(showroom,Vector3(0,-0.069,0),Vector3(6.27,0.05,6.27),"ffb446",Vector3.ZERO,turntable).set_meta("no_mirror",true)
	var studio=preload("res://scripts/forms.gd").new(showroom)
	for side in [-1,1]:
		studio.lamp(Vector3(2.4*side,3.45,1.6),"ffe7c0" if side<0 else "dcefff",7.,2.3)
		world.piece(showroom,Vector3(side*3.42,2.62,-5.23),Vector3(.078,4.64,.07),"ffe497")
	world.piece(showroom,Vector3(-5,5,-6),Vector3(55,12,0.5),"294650")
	for side in range(-4,6):
		world.piece(showroom,Vector3(side*1.5,3,-5.6),Vector3(0.045,6,0.1),"e7a84d")
	for i in range(0 if compact else 3):
		var display=world.car(i)
		display.node.reparent(showroom,false)
		exhibits.append(display)
		school.mark(world,display,i,home.lessons)
	map.place_bays(home.STOPS)
	services.build(self)
	showroom.visible=false
	party.build(self)
	guest=party.people[0]
	guest.visible=false
	marker=world.part(world)
	for i in range(28):
		var a=i*TAU/28
		world.piece(marker,Vector3(sin(a)*4.5,0.04,cos(a)*4.5),Vector3(0.76,0.05,0.18),"ffbc3e",Vector3(0,a,0))
	for i in range(34):
		var obj=world.piece(world.part(world),Vector3.ZERO,Vector3(0.24,0.042,1.17),"54ffba")
		dots.append(obj)
	camera.near=0.06
	camera.far=137 if compact else 280
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.g=self
	world.web.prepare(world)
	add_child(finish_pass)
	finish_pass.install(self,platform)
	settings()
	title()
	print("Karachi Driver Street Hustle ",ProjectSettings.get_setting("application/config/version")," | district ready in ",Time.get_ticks_msec()-timer," ms")

func settings():
	var preset=int(home.options.quality)
	if mobile:
		Engine.max_fps=30 if preset==0 else 60
	if compact:
		camera.far=[98.,124.,150.][preset]
	world.get_node("Evening").shadow_enabled=preset>0
	world.lighting(home.options.night)
	render_scale()
	view.msaa_3d=Viewport.MSAA_2X if preset==2 else Viewport.MSAA_DISABLED

func render_scale():
	var viewport=view
	viewport.size=get_window().size.max(Vector2i.ONE)
	finish_pass.resize(viewport.size)
	if page=="menu":
		title_framing()
	if frozen:
		view.render_target_update_mode=SubViewport.UPDATE_ONCE
	overlay_key=[]
	var level=int(home.options.quality)
	var scale=[.75,.9,1.][level]
	if mobile:
		scale=clampf(float([960,1200,1600][level])/viewport.size.x,.25,1.)
	elif OS.has_feature("web"):
		# Retina and 4K displays otherwise ask an integrated GPU to draw
		# millions of extra pixels. The map and HUD keep native resolution.
		var width=viewport.get_window().size.x
		if width>0:
			scale=clampf(float([960,1440,1920][level])/width,.33,1.)
	viewport.scaling_3d_scale=scale

func touch():
	return mobile or home.options.touch or DisplayServer.is_touchscreen_available()

func title():
	chapter.hide(self)
	services.work.reset_job()
	safety.reset(self)
	reactions.reset(traffic.street.people)
	page="menu"
	c=home
	c.cancel()
	c.online=false
	var hub=map.CHOWK
	m.set_pose(0,hub+Vector2(-1.14,1.39),-.555)
	world.pose(cars[0],m,false)
	for board in school.boards:
		board.visible=home.lessons<Career.COURSE_SIZE
	for i in cars.size():
		if cars[i]!=null:
			cars[i].node.visible=i==0
	reset_doors()
	guest.visible=false
	walking=0
	clear_gps()
	var center=Vector3(hub.x,0,hub.y)
	camera.position=center+Vector3(-6.57,1.31,-2.53)
	camera.look_at(center+Vector3(.35,1.37,-1.08))
	title_framing()

func title_framing():
	# Frame the whole car on 4:3 displays when the viewport grows vertically.
	var aspect=maxf(.1,float(view.size.x)/maxi(1,view.size.y))
	camera.fov=clampf(rad_to_deg(2.*atan(tan(deg_to_rad(24.))*maxf(1.,16./(9.*aspect)))),48.,132.)

func clear_gps():
	nav.reset()
	path=[]
	goal=-1
	custom=-1
	marker.visible=false
	for obj in dots:
		obj.visible=false

func reset_doors():
	party.clear(self)
	chapter.door.reset(self)

# On Web build only the starter at launch. Each other model is created once
# when a player first needs it, including the separate inspection turntable.
func ensure_model(id,display):
	var pool=exhibits if display else cars
	if pool.size()<=id:
		pool.resize(id+1)
	if pool[id]==null:
		pool[id]=world.car(id)
		school.mark(world,pool[id],id,home.lessons)
		if display:
			pool[id].node.reparent(showroom,false)
		world.web.prepare(pool[id].node)
		finish_pass.mark(pool[id].node,finish_pass.STAND if display else finish_pass.LANE)

func spawn(id,p,angle=0.0):
	skid_marks.clear()
	ensure_model(id,false)
	safety.reset(self)
	sound.stop_voice()
	# Re-evaluate the waiting spot against the recovered car and the reset traffic.
	guest.visible=false
	walking=0.
	# A previously safe point can now be occupied by a displaced parked car.
	var extra=[]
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
	drop_at=Vector2.INF
	m.set_pose(id,p,angle)
	m.damage=c.panels[id]
	bump_flash=0
	bike_view=0.
	impact_text=""
	safe_pos=p
	safe_yaw=angle
	camera_mode=0
	for i in cars.size():
		if cars[i]!=null:
			cars[i].node.visible=i==id
	reset_doors()
	reactions.reset(traffic.street.people)
	traffic.street.has_visitors=false
	traffic.reset(m)
	crashes.reset(self)
	world.pose(cars[id],m,false)
	if c.stage=="drive":
		party.count=c.ride.get("seats",1)
		party.pose(self)
	page=""
	update_camera(1,true)
	refresh()

func start():
	family_call.reset()
	crashes.new_session(self)
	c=home
	c.stage="idle"
	c.ride={}
	c.turn=0
	guest.visible=false
	walking=0
	clear_gps()
	var parked=map.parking_pose(c.STOPS[c.last_place])
	spawn(c.active,parked[0],parked[1])
	if c.celebrate>0:
		custom=10
		refresh()
	elif c.errand in [1,2]:
		custom=7 if c.errand==1 else 10
		refresh()
	note_life=0

func notify(message):
	note=message
	note_life=3.3

func _notification(what):
	if not is_node_ready():
		return
	if what==NOTIFICATION_WM_GO_BACK_REQUEST:
		if page=="menu":
			get_tree().quit()
		else:
			action("pause" if page=="" else "close")
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
		controls.reset()
		hud.held.clear()
		m.cancel_pedal()
		if convoy.active or convoy.waiting:
			convoy.leave(self,"Drive closed while away. Rejoin when ready.")
			return
		if page=="school":
			school.pause(self)
		elif page=="":
			page="pause"
		elif page=="chapter" and not chapter.paused and not nav.open_foot:
			chapter.respond(self,"pause")

func _unhandled_input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if page=="licence":
			if ev.keycode==KEY_ESCAPE:
				action("close")
			elif ev.keycode==KEY_ENTER:
				action("use")
		elif page=="school":
			if ev.keycode in [KEY_E,KEY_ENTER,KEY_ESCAPE,KEY_TAB]:
				action("use" if ev.keycode in [KEY_E,KEY_ENTER] else "close")
		elif page in ["menu","pause",""] and ev.keycode==KEY_L:
			action("school")
		elif page=="chapter":
			var choice={KEY_M:"map",KEY_E:"use",KEY_ENTER:"use",KEY_ESCAPE:"close" if chapter.retail.phase!="" else "pause",KEY_TAB:"pause",KEY_SPACE:"skip"}.get(ev.keycode,"")
			if choice!="":
				action(choice)
		elif page=="call" and ev.keycode in [KEY_E,KEY_ENTER]:
			action("use")
		elif page=="menu" and ev.keycode in [KEY_ENTER,KEY_Q]:
			action("career" if home.intro_seen or ev.keycode==KEY_Q else "chapter")
		elif page=="map" and ev.keycode in [KEY_H,KEY_G,KEY_B]:
			action({KEY_H:"home_nav",KEY_G:"garage_nav",KEY_B:"shop_nav"}[ev.keycode])
		elif ev.keycode==KEY_ESCAPE:
			if page!="menu":
				action("pause" if page=="" else "close")
		elif page=="":
			var key={KEY_Y:"answer",KEY_N:"later",KEY_X:"exit_car",KEY_H:"home_nav",KEY_G:"garage_nav",KEY_B:"shop_nav",KEY_P:"phone",KEY_M:"map",KEY_C:"camera",KEY_I:"inspect",KEY_V:"overhead",KEY_E:"use",KEY_J:"lights",KEY_K:"horn",KEY_TAB:"pause"}.get(ev.keycode,"")
			if key!="":
				action(key)
		elif ev.keycode in [KEY_P,KEY_M,KEY_TAB] and page in ["pause","map","phone","wallet"]:
			action("close")

func can_phone():
	return m.speed==0. and crashes.player==null and walking<=0. and (m.pos.distance_to(drop_at)<.25 or map.signed_parking(m.pos,m.yaw,m.SIZE[m.model]))

func phone_blocked():
	if m.speed!=0. or crashes.player!=null:
		notify("Pull over and stop completely to use your phone.")
	elif walking>0.:
		notify("Let your passengers finish boarding first.")
	else:
		notify("Stop beside a blue P sign. Use M to find parking.")

func ride_alert():
	if c.online and c.celebrate<0 and c.stage=="idle" and c.offers().size()>0:
		notify("%d rides available   •   Check your phone at a P sign"%c.offers().size())
		if home.options.sound:
			sound.feedback.pitch_scale=1.16
			sound.feedback.play()

func action(a):
	if controls.handle(self,a) or convoy.handle(self,a):
		return
	if page=="licence":
		licence.action(self,a)
		return
	if page=="menu" and not home.licensed():
		if a in ["chapter","career","school","licence"]:
			if home.lessons==Career.COURSE_SIZE:
				licence.open(self)
			else:
				school.enter(self)
			return
		if a not in ["settings","help","menu"]:
			return
	if a=="licence":
		if home.licensed() and page in ["menu","phone"]:
			licence.open(self)
		return
	if page=="school":
		school.action(self,a)
		return
	if a=="school":
		if page in ["menu","pause"] or (page=="" and m.speed==0 and crashes.player==null and walking<=0):
			school.enter(self)
		elif page=="":
			notify("Stop first to start a driving lesson.")
		return
	if nav.handle(self,a):
		return
	if a=="map" and page=="":
		note_life=0.
		hud.held.clear()
		page="map"
		return
	if a in ["phone","wallet","online","refresh","accept","ask50","ask100","ask150","ask200","decline"] or a.begins_with("select"):
		if page not in ["","phone","fare","wallet","map"]:
			return
		if not can_phone():
			phone_blocked()
			return
	if a in ["home_nav","garage_nav","shop_nav","route"] and c.stage=="idle" and page in ["","map","phone","call","garage","shop","wallet"]:
		nav.reset()
	if family_call.action(self,a):
		return
	if page=="shop" and a in ["close","home_nav"]:
		services.leave_shop(self,a=="home_nav" or c.celebrate>0)
		return
	if a in ["close","menu","shop_nav","garage_nav"] and page in ["shop","garage"]:
		sound.stop_voice()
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
		if c.celebrate>0:
			notify("Return home for the new car first.")
			return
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
		"chapter":
			if home.celebrate>0:
				start()
			else:
				chapter.begin(self)
		"exit_car": chapter.walk.leave(self)
		"career":
			home.intro_seen=true
			start()
			if c.gift or c.inside:
				yard.enter(self)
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
				_: page=""
		"phone","map":
			hud.held.clear()
			page=a
		"wallet": page="wallet"
		"online":
			if c.stage=="idle":
				c.online=not c.online
				ride_alert()
			else:
				notify("Finish or end the current trip first.")
		"refresh":
			c.refresh_offers()
			ride_alert()
		"accept","ask50","ask100","ask150","ask200":
			if c.stage!="offer":
				return
			var result="accepted"
			if a=="accept":
				c.accept()
			else:
				result=c.counter(c.ride.price+int(a.substr(3)))
			if result=="accepted":
				page=""
				custom=-1
				notify("Fare agreed   •   %d Cr"%c.ride.price)
				refresh()
			elif result=="declined":
				page="phone"
				notify("Passenger declined. Choose another ride.")
		"decline":
			c.dismiss()
			page="phone"
		"abandon": page="abandon"
		"end":
			c.cancel()
			start()
		"home_nav":
			if c.stage!="idle":
				notify("Finish your current ride first.")
			else:
				custom=10
				page=""
				refresh()
				notify("Home   •   Park at the blue P by the gate")
		"shop_nav","garage_nav":
			var stop=2 if a=="shop_nav" else 0
			if c.stage!="idle":
				notify("Finish your current ride first.")
			elif stop==2 and services.present(self,stop):
				chapter.walk.leave(self)
			else:
				custom=stop
				page=""
				refresh()
				notify("GPS   •   "+c.NAMES[stop]+"   /   Park in the marked bay")
		"turn_left": rotation_view-=0.66
		"turn_right": rotation_view+=0.66
		"buy","repair","pay_udhar","next_time","compare","show1","show3","show4","specs","price","diagnose":
			services.handle(self,a)
		"inspect":
			if absf(m.speed)>.05 or walking>0:
				notify("Stop first to inspect the bodywork.")
			elif page=="":
				page="inspect"
				exhibit=m.model
				rotation_view=PI+.28+PI*.5*m.damage.find(m.damage.max())
		"finish","deal_after":
			if c.stage!="result":
				return
			party.clear(self)
			walking=0.
			var family=c.ride.kind=="Family"
			c.cancel()
			page=""
			if a=="deal_after":
				custom=2
			elif not family:
				ride_alert()
			elif family and not c.demo_played:
				custom=10
				notify("Ahsan wants to try the demo. Follow GPS home.")
			refresh()
		"recover":
			spawn(m.model,safe_pos,safe_yaw)
		"camera","overhead":
			camera_mode=2 if a=="overhead" else (camera_mode+1)%4
			update_camera(1,true)
		"horn":
			if page=="" and home.options.sound:
				sound.my_horn.play()
		"lights":
			if page=="":
				m.lights_override=0 if m.headlights(world.night) else 1
				notify("Headlights on" if m.lights_override else "Headlights off")
		"use": use()

func objective():
	var d=str(distance)+" m   •   "
	var stop="Stop in the gold ring and press E" if distance<=18 else instruction
	match c.stage:
		"pickup": return ["Pick up "+c.ride.name,d+c.NAMES[c.ride.from]+"   /   "+("Stop and press E" if distance<=18 else instruction)]
		"drive": return ["Drop off at "+c.NAMES[c.ride.to],d+stop]
	if nav.routing(self):
		return ["Waypoint   /   City map",d+("Nearest road to pin" if nav.pin.distance_to(nav.curb)>3. else "Waypoint reached")] if distance<=6 else ["Waypoint   /   City map",d+instruction]
	if custom==7 and c.errand==1:
		return ["Bakery   /   Milk for Mama   •   30 Cr",d+("Park, exit and walk inside" if distance<=18 else instruction)]
	if custom==10:
		return ["Bring milk to Mama" if c.errand==2 and c.celebrate<0 else ("Mithai awaits   /   Park at home" if c.celebrate>0 else "Home   /   My cars"),d+(("Press E at the P sign, then drive into your bay" if c.errand!=2 or c.celebrate>0 else "Exit and walk to the brown door") if distance<=18 else instruction)]
	if custom>=0:
		var service="Stop in the bay and tap the gold button" if touch() else "Park in the marked bay and press E"
		if custom==0:
			service="Park, exit and find Ustad inside"
		return [c.NAMES[custom]+("   /   Repairs" if custom==0 else "   /   Buy a car"),d+(service if distance<=18 else instruction)]
	var approach=map.end_guidance(m)
	if approach!="":
		return ["End of road",approach]
	if not can_phone():
		return ["Explore Karachi","M   •   Find a blue P and park there for phone access"]
	return ["Explore Karachi",("P   •   View nearby requests" if c.online else "P   •   Go online to receive fares")+"     /     M   •   Map"]

func context():
	if absf(m.speed)>0.25 or crashes.player!=null or party.blocked(self):
		return ""
	match c.stage:
		"pickup","drive":
			return ("Pick up passenger" if c.stage=="pickup" else "Drop off") if c.at_stop(m.pos,m.speed) else ""
		"idle":
			if family_call.at_shop(self):
				return "Exit for bakery"
			if yard.parked(self) and (c.errand!=2 or c.celebrate>0):
				return "Enter home gate"
			if m.pos.distance_to(map.CHOWK)<=5.5 or yard.parked(self):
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
			if act=="Enter home gate":
				yard.enter(self)
			else:
				chapter.walk.leave(self)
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
					drop_at=m.pos
					page="result"
				if pickup:
					if c.ride.to==3 and c.rides==0:
						notify(c.caption("campus"))
						note_life=5.3
						if home.options.sound:
							sound.speak("campus")
					else:
						notify("Passenger aboard   •   Follow the mint route")
			refresh()

func refresh():
	last_route_pos=m.pos
	last_route_yaw=m.yaw
	last_route_target=nav.curb
	route_tick=0.32
	goal=c.goal_index()
	var to_pin=nav.routing(self)
	if goal<0 and c.stage=="idle" and not to_pin:
		goal=custom
	var target=nav.curb if to_pin else (c.STOPS[goal] if goal>=0 else m.pos)
	if goal==10 and c.stage=="idle":
		target=map.START
	marker.visible=to_pin or goal>=0
	path=map.route(m.pos,target) if marker.visible else []
	if marker.visible:
		marker.position=Vector3(target.x,0,target.y)
		if c.stage=="pickup" and walking<=0 and not guest.visible:
			var axis=target.snapped(Vector2.ONE*map.SPACE)
			var side=Vector2.RIGHT if absf(axis.x-target.x)<absf(axis.y-target.y) else Vector2.DOWN
			var edge=7.63
			if map.local_lane(target):
				axis=map.CHOWK
				side=Vector2.RIGHT if absf(axis.x-target.x)<absf(axis.y-target.y) else Vector2.DOWN
				edge=3.44
			var sign_side=-1 if (target-axis).dot(side)<=0 else 1
			var extra=traffic.physical_boxes(target,16.)
			extra.append(m.footprint())
			for lateral in [sign_side,-sign_side]:
				for along in [1.,-2.5,4.,-5.]:
					var p=target+side*((axis-target).dot(side)+edge*lateral)+side.orthogonal()*along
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
	instruction=map.next_instruction(path,m.yaw,m)
	while j<dots.size():
		dots[j].visible=false
		j+=1

func gas():
	return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or hud.pressed("gas")

func _physics_process(dt):
	if page not in ["","school"] and not (page=="chapter" and chapter.step=="yard" and yard.manual):
		m.cancel_pedal()
		return
	var left=Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or hud.pressed("left")
	var right=Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or hud.pressed("right")
	brake_light=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN) or hud.pressed("brake")
	var hand=Input.is_key_pressed(KEY_SPACE) or hud.pressed("hand")
	var turn=controls.axis(self,dt,int(right)-int(left))
	if page=="chapter":
		yard.physics(self,dt,turn,gas(),brake_light,hand)
		return
	if page=="school":
		school.tick(self,dt,turn,gas(),brake_light,hand)
		return
	if inspect_run:
		start_us=Time.get_ticks_usec()
	var person_box=PackedVector2Array()
	if guest.visible:
		var person=Vector2(guest.position.x,guest.position.z)
		person_box=map.box(person,0,Vector2.ONE*.88)
	reactions.update(self,dt,person_box,reserved if walking>0 else party.extra)
	safety.update(self,dt,person_box,reserved if walking>0 else party.extra)
	var extra=traffic.advance(dt,m,person_box,reserved if walking>0 else party.extra)
	if inspect_run:
		street_us=Time.get_ticks_usec()
	for remark in traffic.remarks:
		reactions.road(self,remark[0],remark[1])
	if guest.visible and walking<=0:
		extra.append_array(party.extra)
		extra.append(person_box)
	if m.speed!=0. or crashes.player!=null:
		drop_at=Vector2.INF
	var old_speed=m.speed
	m.impact=false
	var vehicle_hit=false
	for arrival in traffic.car_contacts:
		if walking<=0 and crashes.strike(self,arrival.agent,arrival.axis,m.travel_axis()*m.speed,arrival.velocity,false):
			vehicle_hit=true
	if crashes.player==null:
		m.drive(dt,turn,gas() and walking<=0,brake_light,hand or walking>0,map,extra)
		brake_light=m.braking
		if m.impact:
			var target=m.parking_hit
			if m.struck>=0 and m.struck<traffic.near_agents.size():
				target=traffic.near_agents[m.struck]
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
		impact_text="Kerb" if m.scraping else m.contact
		if m.struck>=0:
			var body=extra[m.struck]
			impact_text=traffic.labels[m.struck] if m.struck<traffic.labels.size() else "Traffic"
			if guest.visible and (body==extra.back() or body in party.extra):
				impact_text="Passenger"
		var agent=traffic.near_agents[m.struck] if m.struck>=0 and m.struck<traffic.near_agents.size() else null
		var velocity=m.incoming
		var mass=INF
		if agent!=null:
			velocity-=agent.forward*agent.v
			mass=195. if agent.bike else agent.mass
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
		brake_light=brake_light or not m.scraping
		bump_flash=.14 if m.scraping else (0.55 if m.hit_speed>0.8 else 0.2)
		var escape="Hold S or Down to reverse." if m.gear>0 else "Hold W to drive forward."
		if touch():
			escape="Hold Brake to reverse." if m.gear>0 else "Hold Go to drive forward."
		if impact_text in ["Guest","Pedestrian","Passenger"] and m.hit_speed>.7:
			bike_view=2.8
		var label="Motorcycle down" if agent!=null and agent.fall!=null else impact_text
		if agent!=null and agent.fall!=null:
			bike_view=4.3
		notify("Kerb scrape   •   Ease off and steer away." if m.scraping else label+"   •   Stopped. "+escape)
	if c.stage=="drive" and absf(old_speed)>2:
		c.roughness+=maxf(0,absf(m.accel)-4.8)*dt*10
		c.roughness+=maxf(0,absf(m.steer*m.speed)-2.1)*dt*4
	skid_marks.mark(m)
	safe_age+=dt
	if crashes.player==null and safe_age>3 and absf(m.speed)>2 and not map.blocked(map.box(m.pos,m.yaw,m.SIZE[m.model]+Vector2(1.5,1.5)),m.pos,extra):
		safe_pos=m.pos
		safe_yaw=m.yaw
		safe_age=0
	route_tick-=dt
	if route_tick<0:
		if m.pos.distance_squared_to(last_route_pos)>.0025 or absf(m.yaw-last_route_yaw)>.005 or (c.stage=="pickup" and not guest.visible) or nav.curb!=last_route_target:
			refresh()
		else:
			route_tick=.32
	if inspect_run:
		cpu_ticks+=1
		cpu_traffic+=street_us-start_us
		cpu_us+=Time.get_ticks_usec()-start_us

func update_camera(dt,snap=false):
	var center=Vector3(m.pos.x,0,m.pos.y)
	var forward=Vector3.FORWARD.rotated(Vector3.UP,-m.yaw)
	camera.fov=63
	match camera_mode:
		0:
			# Dampen yaw independently of translation. World-space chase
			# smoothing used to stretch the boom as speed increased.
			var smooth=home.options.motion
			var reset=snap or not smooth
			var rate=m.speed*tan(m.steer)/m.BASE[m.model]
			var side=Vector3.RIGHT.rotated(Vector3.UP,-m.yaw)
			var look=clampf(rate*1.45,-1.25,1.25) if m.speed>0. and smooth else 0.
			chase_pan=lerpf(chase_pan,look,1. if reset else 1.-exp(-dt*9.))
			chase_yaw=lerp_angle(chase_yaw,m.yaw-m.slip*.85,1. if reset else 1.-exp(-dt*14.))
			var pace=smoothstep(4.,16.,m.speed) if smooth else 0.
			chase_pace=lerpf(chase_pace,pace,1. if reset else 1.-exp(-dt*4.))
			var back=7.9 if m.model==2 else 6.45
			# Keep a fallen bike visible behind the bonnet. Respect reduced motion.
			var reveal=smoothstep(0.,1.,bike_view) if smooth else 0.
			var height=lerpf((4.5 if m.model==2 else 3.24)+.73*chase_pace,8.2,reveal)
			var target_length=lerpf(back,3.6,reveal)
			# Retract immediately and only ease out after the obstruction clears.
			chase_reach=target_length if reset else move_toward(chase_reach,target_length,12.*dt)
			if not hud.pressed(""):
				controls.glance=move_toward(controls.glance,0.,dt*3.8)
			var boom=Vector2.DOWN.rotated(chase_yaw+controls.glance)
			var delta=boom*chase_reach
			var steps=maxi(1,ceili(delta.length()/0.24))
			for j in range(1,steps+1):
				var probe=m.pos+delta*(float(j)/steps)
				if map.lens_blocked(probe):
					chase_reach*=float(j-1)/steps
					break
			camera.position=center+Vector3(boom.x*chase_reach,height,boom.y*chase_reach)
			var aim=forward.rotated(Vector3.UP,m.slip*.8)*(3.5+.8*chase_pace)+side*chase_pan+Vector3.UP*.86
			camera.look_at(center+aim.lerp(forward*2.1*m.gear,reveal))
		1:
			camera.position=cars[m.model].node.to_global(cars[m.model].eye)
			if home.options.motion:
				camera.position.y-=m.drop
			camera.look_at(camera.position+forward-Vector3.UP*(0.226-(m.pitch if home.options.motion else 0.)))
			camera.fov=78
		2:
			var altitude=15.0
			camera.position=center+Vector3(0,altitude,0.01)
			camera.look_at(center,Vector3.FORWARD)
		3:
			var rear=Vector2(center.x,center.z)-Vector2(forward.x,forward.z)*(m.SIZE[m.model].y/2+0.13)
			# If the bumper lens would sit against a wall, show the car and stop line
			# together. A raised, level lens sees over the wall into empty space.
			var close=false
			for k in range(6):
				var probe=rear-Vector2(forward.x,forward.z)*(.22*k)
				if map.lens_blocked(probe):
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
	convoy.tick(self,dt)
	if boot_frames < 3:
		boot_frames+=1
		if boot_frames==3 and OS.has_feature("web"):
			JavaScriptBridge.eval("window.mtvReady?.()",true)
	var lock=page in ["phone","fare","wallet","map","pause","call"]
	if lock!=frozen:
		frozen=lock
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED if lock else SubViewport.UPDATE_ALWAYS
		overlay_key=[]
		if lock:
			controls.reset()
			hud.held.clear()
	if frozen:
		note_life-=dt
		family_call.tick(self,dt)
		sound.bikes(traffic.agents,m.pos,dt,false)
		sound.mix(m,false,c.stage,home.options.sound,page=="call",dt)
		var key=[page,hud.hover,note_life>0,note,c.online,c.stage,c.credits,c.turn,c.ride.get("last",0),home.issue]
		if key!=overlay_key or page in ["map","call"]:
			hud.queue_redraw()
			overlay_key=key
		if inspect_run:
			trace(dt)
		return
	if page in ["school","licence"]:
		if page=="school":
			school.render(self,dt)
		else:
			licence.layout(hud)
		hud.queue_redraw()
		if inspect_run:
			trace(dt)
		return
	var outside=page=="chapter" and chapter.step=="street" and not chapter.paused and not nav.open_foot and chapter.retail.phase==""
	sound.bikes(traffic.agents,chapter.walk.p if outside else m.pos,dt,(page=="" or outside) and home.options.sound)
	services.update_floor(self)
	world.market.update(camera.position,dt if home.options.motion else 0.)
	if not convoy.active:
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
		services.animate(self,dt)
		if home.options.motion:
			rotation_view+=dt*0.105
		ensure_model(exhibit,true)
		for i in exhibits.size():
			if exhibits[i]!=null:
				exhibits[i].node.visible=exhibit==i
		exhibits[exhibit].finish.apply_damage([0,0,0,0] if page=="shop" else c.panels[exhibit],world)
		exhibits[exhibit].node.rotation.y=rotation_view
		var shift=3.1*maxf(1.0,get_viewport().get_visible_rect().size.aspect()/(16.0/9.0))
		camera.position=Vector3(390.0-shift,3.13,10.0)
		camera.look_at(Vector3(390.0-shift,0.8,0))
		camera.fov=39 if page=="inspect" else 46
	elif page=="chapter":
		chapter.tick(self,dt)
	elif page not in ["menu","settings","help","friends"] and is_node_ready():
		world.pose(cars[m.model],m,brake_light,camera_mode==1)
		update_camera(dt,was_preview)
		if page=="" and traffic.street.deferred_pose:
			traffic.street.render(m.pos,camera)
		if walking>0 and page in ["","result"]:
			walk_guest(dt)
	if page!="menu":
		party.pose(self)
	if page!="chapter":
		chapter.driver(self,dt)
	var manoeuvre=page=="chapter" and chapter.step=="yard" and yard.manual and not chapter.paused
	sound.mix(yard.pilot if manoeuvre else m,page=="" or manoeuvre,c.stage,home.options.sound,page in ["shop","garage","chapter","call"],dt)
	hud.queue_redraw()
	if inspect_run:
		trace(dt)

func trace(dt):
	# Local release testing observes the normal game. No commands or mutations.
	run_time+=dt
	trace_time-=dt
	frame_ms.append(dt*1000)
	if trace_time<=0:
		print("MTV ",JSON.stringify([page,c.stage,snappedf(m.pos.x,0.01),snappedf(m.pos.y,0.01),snappedf(m.speed,0.01),m.yaw,c.credits,c.active,c.rides,c.owns_sedan,c.online,c.ride.get("price",0),c.options.touch,m.condition_percent(),chapter.step,chapter.progress,chapter.walk.p.x,chapter.walk.p.y,services.work.duty,services.work.at.x,services.work.at.y,chapter.walk.verb(self) if page=="chapter" else "",nav.open_foot,nav.pin.is_finite(),nav.find_car,chapter.retail.phase,c.errand,goal,distance,can_phone(),family_call.ring>0.,family_call.idx,school.phase,school.distance(),school.motor.speed,home.lessons,exhibit,snappedf(sound.voice.stream.get_length(),.001) if sound.voice.playing else 0.,sound.spoken_key,yard.manual,yard.pilot.pos.y,yard.pilot.speed,yard.ready_to_leave(),home.female]))
		trace_time=0.11
	if run_time>=report_due:
		frame_ms.sort()
		print("Perf ",frame_ms.size()/5.0," FPS / p95 ms ",frame_ms[int(frame_ms.size()*0.95)])
		if cpu_ticks>0:
			print("CPU us per step ",cpu_us/cpu_ticks," incl traffic ",cpu_traffic/cpu_ticks," draws ",view.get_render_info(Viewport.RENDER_INFO_TYPE_VISIBLE,Viewport.RENDER_INFO_DRAW_CALLS_IN_FRAME))
			cpu_us=0
			cpu_traffic=0
			cpu_ticks=0
		frame_ms.clear()
		report_due+=5.0
