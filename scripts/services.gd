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
var check_count=0
var comparison=1

func present(g,stop):
	return g.c.stage=="idle" and g.m.model==g.c.active and g.walking<=0 and g.crashes.player==null and absf(g.m.speed)<.05 and g.m.pos.distance_to(g.c.STOPS[stop])<=RADIUS

func at_counter(g,stop):
	return g.page==("shop" if stop==SHOP else "garage") and present(g,stop) and (stop==SHOP or (work.duty=="report" and work.valid(g)))

func say(g,id,key):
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
	if not shop and (work.duty!="report" or not work.valid(g) or g.page!="chapter" or not work.nearby(g,g.chapter.walk.p)):
		return
	if not shop:
		g.chapter.hide(g)
	g.page="shop" if shop else "garage"
	comparison=1
	g.exhibit=1 if shop else g.c.active
	g.rotation_view=-2.42
	g.custom=-1
	g.refresh()
	check_count=0
	say(g,1,"owned" if g.c.owns_sedan else "welcome") if shop else say(g,0,"check" if g.m.condition_percent()==100 else diagnosis(g))

func handle(g,a):
	var shop=at_counter(g,SHOP)
	var garage=at_counter(g,GARAGE)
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
				g.m.damage.fill(0)
				g.exhibit=g.c.active
				g.c.save()
				say(g,0,"fixed")
				if g.home.options.sound:
					g.sound.clatter.play()
		"hatch","sedan","turbo","gt":
			var id={"hatch":0,"sedan":1,"turbo":3,"gt":4}[a]
			if garage and g.c.switch_car(id):
				work.reset_job()
				g.spawn(g.c.active,g.map.parking_pose(g.c.STOPS[GARAGE])[0])
				g.notify("Now driving the "+g.m.TITLES[g.c.active])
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
			if shop and not g.c.owns(g.exhibit):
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
	var at=g.c.STOPS[SHOP if shop else GARAGE]
	var color=GOLD if shop else JADE
	var yaw=0. if shop else PI*.5
	var bay=w.part(w,Vector3(at.x,.025,at.y))
	bay.rotation.y=yaw
	for x in [-1,1]:
		for z in [-1,1]:
			w.piece(bay,Vector3(x*2.6,0,z*1.55),Vector3(1.75,.012,.115),color)
			w.piece(bay,Vector3(x*3.42,0,z*1.06),Vector3(.12,.012,.98),color)
	var stand=w.part(bay,Vector3(0,0,-6.29))
	var trim="845231" if shop else "13514e"
	w.piece(stand,Vector3(0,3.05,-.08),Vector3(10,1.15,.26),trim)
	w.piece(stand,Vector3(0,2.47,.04),Vector3(10,.09,.13),color)
	w.label3(stand,"CLIFTON   CARS" if shop else "GUL   GARAGE",Vector3(0,3.05,.066),0,.67)
	for i in [-1,1]:
		w.piece(stand,Vector3(i*4.83,1.29,-.03),Vector3(.17,2.42,.16),trim)
		w.piece(stand,Vector3(i*4.83,1.74,.06),Vector3(.07,1.43,.02),color)
	# Both workers stand on the protected pavement behind the kerb.
	if shop:
		person(w,stand,1,Vector3(-1.42,.17,-.55),.17)
		person(w,stand,2,Vector3(1.42,.17,-.55),-.17)
		w.piece(stand,Vector3(0,.65,-.63),Vector3(1.5,1,.62),"253748")
		w.piece(stand,Vector3(0,1.17,-.63),Vector3(1.63,.08,.7),GOLD)
	else:
		work.build(g)
	var locator=w.label3(bay,"SHOWROOM  •  BUY" if shop else "GARAGE  •  PARK",Vector3(0,3.1,0),0,.66,color)
	locator.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	locator.visibility_range_begin=8.
	locator.visibility_range_end=48.
	locator.outline_size=9

func build(g):
	var w=g.world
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
	rooms[0].visible=page=="garage"
	rooms[1].visible=page=="shop"
	for i in range(staff.size()):
		var worker=staff[i]
		var talking=i==speaker and g.sound.voice.playing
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
