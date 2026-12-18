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

func present(g,stop):
	return not g.practice and g.c.stage=="idle" and g.m.model==g.c.active and g.walking<=0 and g.crashes.player==null and absf(g.m.speed)<.05 and g.m.pos.distance_to(g.c.STOPS[stop])<=RADIUS

func at_counter(g,stop):
	return g.page==("shop" if stop==SHOP else "garage") and present(g,stop) and (stop==SHOP or (work.duty=="report" and work.valid(g)))

func say(g,id,key):
	speaker=id
	line=Voice.LINES[key][0]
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
		"hatch","sedan":
			if garage and g.c.switch_car(0 if a=="hatch" else 1):
				work.reset_job()
				g.spawn(g.c.active,g.c.STOPS[GARAGE])
				g.notify("Now driving the "+g.m.TITLES[g.c.active])
		"compare":
			if shop:
				g.exhibit=1-g.exhibit
				say(g,1,"hatch" if g.exhibit==0 else "features")
		"specs","price":
			if shop:
				g.exhibit=1
				say(g,2,"price" if a=="price" else "comfort")
		"buy":
			if shop and g.exhibit==1 and not g.c.owns_sedan:
				if g.c.buy():
					say(g,1,"sold")
				else:
					say(g,1,"short")

func person(world,parent,id,p,yaw):
	var node=world.human(["235c6e","263346","9e4064"][id])
	if node.get_parent()!=parent:
		node.reparent(parent,false)
	node.position=p
	node.rotation.y=yaw
	if id==0:
		world.piece(node,Vector3(0,1.7,0),Vector3(.36,.135,.383),"1c3b50",Vector3.ZERO,world.tube)
		world.piece(node,Vector3(0,1.655,.225),Vector3(.34,.04,.16),"1c3b50")
		world.piece(node,Vector3(0,.70,.22),Vector3(.49,.20,.07),"a56a3e")
		for dx in [-.13,.08]:
			world.piece(node,Vector3(dx,.82,.255),Vector3(.04,.22,.04),"cdd6dd")
	elif id==1:
		world.piece(node,Vector3(0,1.17,.202),Vector3(.16,.29,.023),"fff7ec")
		world.piece(node,Vector3(0,1.093,.225),Vector3(.066,.378,.024),"bc5942")
	else:
		world.piece(node,Vector3(0,1.515,-.085),Vector3(.369,.53,.387),"451f36",Vector3.ZERO,world.ball)
		world.piece(node,Vector3(0,1.318,.04),Vector3(.52,.16,.391),"dd965e",Vector3.ZERO,world.ball)
	world.piece(node,Vector3(-.146,1.14,.212),Vector3(.136,.075,.021),"fff2ce")
	world.piece(node,Vector3(-.146,1.143,.226),Vector3(.092,.022,.01),"11645c")
	var lips=world.piece(node,Vector3(0,1.448,.18),Vector3(.088,.015,.021),"64302a")
	return {"node":node,"limbs":world.joints(node),"mouth":lips}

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

func animate(page,dt):
	time+=dt
	rooms[0].visible=page=="garage"
	rooms[1].visible=page=="shop"
	for i in range(staff.size()):
		var worker=staff[i]
		var talking=i==speaker and time<3.2
		var wave=sin(time*6.) if talking else 0.
		worker.mouth.scale.y=.015+(.041*absf(sin(time*15.)) if talking else 0.)
		worker.limbs[1].rotation.x=-.24-(.85+.38*wave if talking else 0.)
		worker.limbs[3].rotation.x=-.13-.21*wave
		worker.node.rotation.z=.026*wave
