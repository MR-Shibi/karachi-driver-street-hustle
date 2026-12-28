extends RefCounted
## One physical bay for each service. All game actions go through the same gate.
const Voice=preload("res://scripts/voices.gd")
const GARAGE=0
const SHOP=2
const RADIUS=5.5
const NAMES=["Ustad Rashid","Imran  •  Sales","Hina  •  Sales"]
const JADE="51e3be"
const GOLD="ffbe51"
var work=preload("res://scripts/workshop.gd").new()
var staff=[]
var rooms=[]
var speaker=0
var line=""
var time=0.
var debt_question=false
var driver_reply=false
var check_count=0
var comparison=1

func present(g,stop):
	return g.c.stage=="idle" and g.m.model==g.c.active and g.walking<=0 and g.crashes.player==null and g.m.speed==0. and g.m.pos.distance_to(g.c.STOPS[stop])<=RADIUS and g.map.signed_parking(g.m.pos,g.m.yaw,g.m.SIZE[g.m.model])

func at_counter(g,stop):
	return g.page==("shop" if stop==SHOP else "garage") and present(g,stop) and (can_shop(g) if stop==SHOP else (work.duty=="report" and work.valid(g)))

func say(g,id,key):
	driver_reply=false
	speaker=id
	line=g.c.caption(key)
	if not g.home.licensed() and Voice.LINES[key][0].begins_with("{driver}, "):
		line=Voice.LINES[key][0].trim_prefix("{driver}, ")
		line=line.left(1).to_upper()+line.substr(1)
	time=0.
	if g.home.options.sound:
		g.sound.speak(key)

func diagnosis(g):
	var d=g.m.damage
	if d.max()==0:
		return "ustaad"
	if d[0]>=18:
		return "bonnet"
	if d[0]>0:
		return "plug"
	if d[2]>0:
		return "bumper"
	return "boss"

func enter(g,shop):
	if not present(g,SHOP if shop else GARAGE):
		return
	if shop and (g.page!="chapter" or not can_shop(g)):
		return
	if not shop and (work.duty!="report" or not work.valid(g) or g.page!="chapter" or not work.nearby(g,g.chapter.walk.p)):
		return
	if not shop:
		g.chapter.hide(g)
	else:
		g.chapter.actor.body.hide()
	g.page="shop" if shop else "garage"
	comparison=1
	g.exhibit=1 if shop else g.c.active
	g.rotation_view=-2.42
	g.custom=-1
	g.refresh()
	check_count=0
	debt_question=not shop and g.c.debt>0
	if debt_question:
		say(g,0,"pichla")
		return
	say(g,1,"owned" if g.c.owns_sedan else "welcome") if shop else say(g,0,"check" if g.m.condition_percent()==100 else diagnosis(g))

func handle(g,a):
	var shop=at_counter(g,SHOP)
	var garage=at_counter(g,GARAGE)
	if garage and debt_question:
		if a not in ["pay_udhar","next_time"]:
			return
		var paid=g.c.pay_udhar() if a=="pay_udhar" else 0
		if a=="pay_udhar" and not paid:
			return
		debt_question=false
		say(g,0,"paynow" if paid else "agle")
		driver_reply=true
		if paid and g.c.debt==0 and g.home.options.sound:
			g.sound.queued_reply="settled"
		return
	match a:
		"diagnose":
			if garage:
				var key=diagnosis(g)
				if check_count%2==0:
					key="check" if g.m.condition_percent()==100 else ("side" if g.m.damage[1]+g.m.damage[3]>0 else "boss")
				check_count+=1
				say(g,0,key)
		"repair":
			if garage and g.m.condition_percent()<100:
				var short=g.c.credits<g.c.quote()
				if not g.c.repair():
					return
				g.exhibit=g.c.active
				say(g,0,"udhar" if short else "fixed")
				if g.home.options.sound:
					g.sound.clatter.play()
		"compare":
			if shop:
				if g.exhibit:
					comparison=g.exhibit
					g.exhibit=0
					say(g,1,"hatch")
				else:
					handle(g,"show"+str(comparison))
		"show1","show3","show4":
			if shop:
				g.exhibit=int(a.right(1))
				say(g,1,{1:"features",3:"turbo",4:"gt"}[g.exhibit])
		"specs","price":
			if shop:
				if g.exhibit==0:
					g.exhibit=comparison
				var id=g.exhibit
				if a=="price":
					say(g,2,{1:"price",3:"turbo_price",4:"gt_price"}[id])
				else:
					say(g,2 if id==1 else 1,{1:"comfort",3:"turbo",4:"gt"}[id])
		"buy":
			if shop and g.c.celebrate<0 and not g.c.owns(g.exhibit):
				if g.c.buy(g.exhibit):
					say(g,1,"sold")
				else:
					say(g,1,"short")

func person(world,parent,id,p,yaw):
	var node=world.human(["235c6e","263346","9e4064"][id])
	if node.get_parent()!=parent:
		node.reparent(parent,false)
	node.position=p
	node.rotation.y=yaw
	var head=node.get_meta("head")
	var kit=preload("res://scripts/forms.gd").new(node,23.)
	if id==0:
		kit.mesh_node(head,kit.egg,Vector3(0,.117,-.013),Vector3(.233,.127,.261),"1c3b50")
		kit.mesh_node(head,kit.egg,Vector3(0,.089,.122),Vector3(.20,.014,.152),"17394c",Vector3(.10,0,0))
		kit.put(Vector3(0,.79,.156),Vector3(.403,.168,.053),"975e3e",kit.rounded)
		for dx in [-.13,.08]:
			kit.put(Vector3(dx,.923,.176),Vector3(.023,.156,.026),"cdd6dd",kit.rod)
	elif id==1:
		kit.put(Vector3(0,1.27,.128),Vector3(.118,.153,.014),"fff7ec",kit.rounded,Vector3(-.39,0,0))
		for s in [-1,1]:
			kit.put(Vector3(.063*s,1.308,.122),Vector3(.05,.119,.015),"f1e8d8",kit.rounded,Vector3(-.38,0,-s*.61))
			kit.line(Vector3(.109*s,1.324,.086),Vector3(.036*s,1.199,.164),.007,"667189")
		kit.put(Vector3(0,1.172,.157),Vector3(.042,.269,.011),"963e36",kit.rounded)
		kit.put(Vector3(0,1.303,.151),Vector3(.039,.031,.021),"bc5942",kit.rounded)
	kit.put(Vector3(-.111,1.176,.141),Vector3(.091,.044,.009),"fff2ce",kit.box,Vector3(0,-.32,0))
	kit.put(Vector3(-.111,1.175,.147),Vector3(.056,.01,.01),"11645c",kit.box,Vector3(0,-.32,0))
	kit.flush()
	return {"node":node,"limbs":world.joints(node),"head":head}

func street(g,shop):
	var w=g.world
	var stop=g.c.STOPS[SHOP if shop else GARAGE]
	var at=g.map.parking_pose(stop)[0]
	var color=GOLD if shop else JADE
	var yaw=0. if shop else PI*.5
	var bay=w.part(w,Vector3(at.x,.025,at.y))
	bay.rotation.y=yaw
	for x in [-1,1]:
		for z in [-1,1]:
			w.piece(bay,Vector3(x*2.6,0,z*1.55),Vector3(1.75,.012,.115),color)
			w.piece(bay,Vector3(x*3.42,0,z*1.06),Vector3(.12,.012,.98),color)
	var stand=w.part(bay,Vector3(0,0,-6.29+at.distance_to(stop)))
	if shop:
		build_floor(g)
		return
	var trim="845231" if shop else "13514e"
	w.piece(stand,Vector3(0,3.05,-.08),Vector3(10,1.15,.26),trim)
	w.piece(stand,Vector3(0,2.47,.04),Vector3(10,.09,.13),color)
	w.label3(stand,"CLIFTON   CARS" if shop else "GUL   GARAGE",Vector3(0,3.05,.066),0,.67)
	for i in [-1,1]:
		w.piece(stand,Vector3(i*4.83,1.29,-.03),Vector3(.17,2.42,.16),trim)
		w.piece(stand,Vector3(i*4.83,1.74,.06),Vector3(.07,1.43,.02),color)
	work.build(g)
	var locator=w.label3(bay,"SHOWROOM  •  BUY" if shop else "GARAGE  •  PARK",Vector3(0,3.1,0),0,.66,color)
	locator.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	locator.visibility_range_begin=8.
	locator.visibility_range_end=48.
	locator.outline_size=9

func build(g):
	var w=g.world
	parking(g)
	for shop in [false,true]:
		street(g,shop)
		var room=w.part(g.showroom)
		rooms.append(room)
		var shade="204758" if shop else "184843"
		var trim=GOLD if shop else JADE
		w.piece(room,Vector3(0,1.61,-4.77),Vector3(18,5,.15),shade)
		for k in range(-4,5):
			w.piece(room,Vector3(2*k,1.91,-4.67),Vector3(.035,4.1,.02),"47616b")
		w.piece(room,Vector3(0,.52,-4.60),Vector3(17,.05,.05),trim)
		if shop:
			for side in [-1,1]:
				var parent=w.human("8d513a" if side<0 else "ab4974")
				parent.reparent(room,false)
				parent.position=Vector3(side*3.,0,-.38)
				parent.rotation.y=-side*.68
			staff.append(person(w,room,1,Vector3(-2.58,0,1.38),.43))
			staff.append(person(w,room,2,Vector3(2.92,0,1.45),-.62))
		else:
			staff.append(person(w,room,0,Vector3(-2.53,0,1.44),.47))
			for i in range(4):
				w.piece(room,Vector3(3.16,.145+i*.281,-.32),Vector3(.86,.27,.86),"141d28",Vector3.ZERO,w.tube)
			w.piece(room,Vector3(2.44,.6,-2.7),Vector3(2.4,1.18,.7),"b75636")
			for k in range(4):
				w.piece(room,Vector3(2.44,.32+k*.23,-2.335),Vector3(2.27,.036,.04),"eab979")

func animate(g,dt):
	var page=g.page
	time+=dt
	if driver_reply and g.sound.spoken_key=="settled" and g.sound.voice.playing:
		driver_reply=false
		line=g.c.caption("settled")
	rooms[0].visible=page=="garage"
	rooms[1].visible=page=="shop"
	for i in range(staff.size()):
		var worker=staff[i]
		var talking=not driver_reply and i==speaker and g.sound.voice.playing
		var breath=sin(time*2.13+i*1.6)
		var wave=sin(time*5.1+i)*sin(time*2.24) if talking else 0.
		var lift=smoothstep(.05,.5,time)*(1.-smoothstep(1.16,2.26,time)) if i==speaker else 0.
		preload("res://scripts/portraits.gd").express(worker.head,time+i*1.82,talking)
		worker.head.rotation.x=.037*wave+.014*breath
		worker.head.rotation.y=.078*wave+.056*sin(time*1.43+i)
		worker.limbs[1].rotation.x=-.085-.62*lift+.026*breath
		worker.limbs[1].get_meta("elbow").rotation.x=-.16-.47*lift+.14*wave
		worker.limbs[1].rotation.z=-.056-.27*lift
		worker.limbs[3].rotation.x=-.113-.105*wave
		worker.node.rotation.z=.011*wave+.008*breath
const COUNTER=Vector2(36,58.65)
const DISPLAY=[Vector2(29.45,58.9),Vector2(41.1,58.9),Vector2(44.4,58.9)]
var showroom_floor
var tiles
var displayed=[]

func on_floor(q):
	return absf(q.x-36.)<10.65 and q.y>54.5 and q.y<63.4

func floor_clear(q,r):
	if absf(q.x-36.)>10.46-r or q.y<54.85+r:
		return false
	if q.y>62.25 and absf(q.x-36.)>2.15-r:
		return false
	if q.y<57.86+r and absf(q.x-36.)<2.21+r:
		return false
	for car in DISPLAY:
		var d=(q-car).abs()
		if d.x<1.22+r and d.y<2.57+r:
			return false
	for x in [-2.8,2.8]:
		if q.distance_to(Vector2(36+x,59.15))<.32+r:
			return false
	return true

func can_shop(g):
	return present(g,SHOP) and g.chapter.step=="street" and not g.chapter.door.active and g.chapter.walk.p.distance_to(COUNTER)<2.03

func leave_shop(g,route_home):
	g.page="chapter"
	g.chapter.actor.body.show()
	g.sound.stop_voice()
	g.hud.held.clear()
	if route_home:
		g.custom=10
		g.refresh()
	g.chapter.tick(g,0.)

func build_floor(g):
	var w=g.world
	var hall=w.part(w,Vector3(36,.18,63))
	showroom_floor=hall
	tiles=w.piece(hall,Vector3(0,-.06,-4.2),Vector3(21.6,.16,9.),"c4cecf")
	var lighting=preload("res://scripts/forms.gd").new(hall,40.)
	for x in [-6.1,0.,6.1]:
		lighting.lamp(Vector3(x,3.5,-2.8),"fff0dc",6.4,1.64)
	w.piece(hall,Vector3(0,1.93,-8.54),Vector3(21.65,4,.18),"162f40")
	w.piece(hall,Vector3(0,3.93,-4.3),Vector3(21.85,.14,9.25),"25445a")
	for x in range(-10,11,2):
		w.piece(hall,Vector3(x,3.81,-4.2),Vector3(.11,.06,7.6),"ffe497")
		w.piece(hall,Vector3(x,.026,-4.2),Vector3(.025,.009,8.4),"738a94")
	for side in [-1,1]:
		w.piece(hall,Vector3(side*10.76,2,-4.22),Vector3(.18,4,8.7),"19384a")
		for x in [2.27,6.45,10.67]:
			w.piece(hall,Vector3(side*x,1.6,-.19),Vector3(.15,3.2,.3),"203b50")
			w.piece(hall,Vector3(side*x,1.8,-.03),Vector3(.05,2.7,.035),"ffe497")
		w.piece(hall,Vector3(side*6.48,.18,-.19),Vector3(8.4,.36,.35),"264557")
		w.piece(hall,Vector3(side*6.48,2.7,-.19),Vector3(8.4,.06,.19),"759eae")
		var parent=w.human("8d513a" if side<0 else "ab4974")
		parent.reparent(hall,false)
		parent.position=Vector3(2.8*side,.03,-3.85)
		parent.rotation.y=-side*1.06
	w.piece(hall,Vector3(0,3.44,.03),Vector3(21.84,1.06,.62),"0e293d")
	w.piece(hall,Vector3(0,2.94,.37),Vector3(21.84,.065,.06),"ffe497")
	w.label3(hall,"C L I F T O N     /     C A R S",Vector3(0,3.48,.36),0,.71)
	w.label3(hall,"TOURING",Vector3(-7.2,3.46,.36),0,.39,GOLD)
	w.label3(hall,"TURBO    •    GT",Vector3(7.2,3.46,.36),0,.39,GOLD)
	w.label3(hall,"NEW   VEHICLES",Vector3(0,2.32,-8.411),0,.64)
	w.piece(hall,Vector3(0,.56,-5.65),Vector3(4.3,1.08,.78),"16374c")
	w.piece(hall,Vector3(0,1.115,-5.65),Vector3(4.39,.085,.85),GOLD)
	w.label3(hall,"SALES   /   IMRAN",Vector3(0,.72,-5.24),0,.245)
	for i in 2:
		person(w,hall,i+1,Vector3(-.88+i*1.76,.04,-6.33),0.)
	for i in 3:
		var x=DISPLAY[i].x-36
		var id=[1,3,4][i]
		w.piece(hall,Vector3(x,.074,-4.1),Vector3(2.83,.11,5.41),"264357")
		w.piece(hall,Vector3(x,.125,-4.1),Vector3(2.73,.05,5.3),"527082")
		w.label3(hall,g.m.TITLES[id],Vector3(x,2.36,-3.2),0,.295,GOLD)
		w.label3(hall,"%d Cr"%g.c.PRICES[id],Vector3(x,2.02,-3.2),0,.22)

func update_floor(g):
	# Amortise creating the three detailed display cars over approach frames.
	if displayed.size()>=3 or g.page not in ["","chapter"] or not showroom_floor:
		return
	if minf(g.m.pos.distance_to(COUNTER),g.chapter.walk.p.distance_to(COUNTER))>58.:
		return
	var i=displayed.size()
	var car=g.world.car([1,3,4][i])
	car.node.reparent(showroom_floor,false)
	car.node.position=Vector3(DISPLAY[i].x-36,.156,-4.1)
	car.node.rotation.y=PI
	g.world.web.prepare(car.node)
	g.finish_pass.mark(car.node,g.finish_pass.HALL)
	displayed.append(car)

func parking(g):
	var w=g.world
	var paint=preload("res://scripts/forms.gd").new(w)
	for bay in g.map.bays:
		var center=bay[0]
		var side=Vector2.RIGHT.rotated(bay[1])
		var local=g.map.local_lane(center)
		var axis=g.map.CHOWK if local else center.snapped(Vector2.ONE*g.map.SPACE)
		side*=signf((center-axis).dot(side))
		var at=center+side*((3.58 if local else 8.91)-absf((center-axis).dot(side)))
		if center.distance_to(g.c.STOPS[SHOP])<5. or center.distance_to(g.c.STOPS[GARAGE])<5.:
			at+=side.orthogonal()*3.6
		var board=w.part(w,Vector3(at.x,.02,at.y))
		var stamp=w.label3(board,"P",Vector3(center.x-at.x,.026,center.y-at.y),-bay[1],1.35,"ffeeb9")
		stamp.rotation.x=-PI*.5
		stamp.visibility_range_end=34.
		paint.place(board.position)
		paint.put(Vector3(0,1.24,0),Vector3(.07,2.48,.07),"65757f")
		var sign=w.part(board,Vector3(0,2.42,0))
		sign.rotation.y=atan2(-side.x,-side.y)
		paint.place(board.position+sign.position,sign.rotation.y)
		paint.put(Vector3.ZERO,Vector3(1.04,1.23,.06),"f9f4e8")
		paint.put(Vector3(0,0,.035),Vector3(.95,1.14,.03),"1458bb")
		w.label3(sign,"P",Vector3(0,.1,.06),0,.84)
		w.label3(sign,"PARK",Vector3(0,-.38,.06),0,.165)
		for end in [-1,1]:
			var line=center+side.orthogonal()*end*4.15
			paint.place(board.position)
			paint.put(Vector3(line.x-at.x,.019,line.y-at.y),Vector3(2.62,.018,.1),"e4e7d5",null,Vector3(0,-bay[1],0))
	paint.flush()
