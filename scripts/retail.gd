extends RefCounted
## A counter visit owns a single quote. Recheck reach and funds on confirmation.
const Voice=preload("res://scripts/voices.gd")
const Kit=preload("res://scripts/forms.gd")
const SIGNS=["FABRICS","BAKERY","OPTICS","CHAI CORNER","MOTORS","MARKET","TYRE SHOP","PHOTO STUDIO"]
var site={}
var phase=""
var elapsed=0.
var parcel
var carton
var note
var stand
var carrying=-1
var greeted=false
var claimed=Vector2.INF

func build(w):
	stand=Node3D.new()
	w.add_child(stand)
	carton=Node3D.new()
	stand.add_child(carton)
	var k=Kit.new(carton)
	k.put(Vector3(0,.133,0),Vector3(.116,.265,.103),"faf7e9",k.rounded)
	for pair in [[.04,.061],[.184,.02],[.247,.031]]:
		k.put(Vector3(0,pair[0],0),Vector3(.118,pair[1],.106),"196297",k.rounded)
	for s in [-1.,1.]:
		k.put(Vector3(0,.287,s*.026),Vector3(.115,.012,.071),"fcf6ec",null,Vector3(.71*s,0,0))
		k.put(Vector3(0,.124,.052*s),Vector3(.062,.067,.008),"3297bb",k.egg)
		k.put(Vector3(0,.125,.057*s),Vector3(.026,.039,.003),"ffffff",k.egg)
	k.put(Vector3(0,.317,0),Vector3(.116,.018,.009),"176698")
	k.put(Vector3(0,.292,.036),Vector3(.041,.022,.041),"1b6589",k.rod,Vector3(.87,0,0))
	k.flush()
	parcel=Node3D.new()
	stand.add_child(parcel)
	k=Kit.new(parcel)
	k.put(Vector3(0,.104,0),Vector3(.219,.208,.143),"bd8854",k.rounded)
	k.put(Vector3(0,.207,0),Vector3(.222,.018,.148),"d9a575")
	for s in [-1.,1.]:
		k.put(Vector3(0,.102,s*.071),Vector3(.091,.093,.011),"28565a",k.egg)
		for j in range(10):
			var arc=func(t):return Vector3(.066*cos(t),.21+.105*sin(t),s*.048)
			k.line(arc.call(j*PI/10.),arc.call((j+1)*PI/10.),.007,"e6c18c")
	k.flush()
	note=k.mesh_node(stand,k.rounded,Vector3.ZERO,Vector3(.16,.004,.084),"6bbd93")
	k.mesh_node(note,k.egg,Vector3(0,.7,0),Vector3(.31,.6,.58),"ece0a0")
	reset()

func reset():
	site={}
	phase=""
	claimed=Vector2.INF
	greeted=false
	carrying=-1
	if stand:
		stand.hide()

func nearby(g):
	var ch=g.chapter
	if g.page!="chapter" or ch.step!="street" or ch.walk.inside or ch.door.active or ch.walk.opening or g.services.work.holds_keys():
		return {}
	if g.c.stage!="idle" or absf(g.m.speed)>.05:
		return {}
	var f=g.world.market.counter(ch.walk.p)
	if f.is_empty() or f.p==claimed or (f.kind==g.c.MILK and g.c.errand==2):
		return {}
	return f

func begin(g):
	site=nearby(g)
	if site.is_empty():
		return
	phase="request"
	elapsed=0.
	g.hud.held.clear()
	var w=g.chapter.walk
	w.moving=false
	w.face=site.a+PI
	stand.position=Vector3(site.p.x,0.,site.p.y)
	stand.rotation=Vector3(0,site.a,0)
	stand.show()
	note.hide()
	carton.hide()
	parcel.hide()
	g.chapter.speak(g,"demand" if site.kind==g.c.MILK else "retail")

func dismiss(g):
	phase=""
	site={}
	stand.hide()
	g.hud.held.clear()
	g.chapter.tick(g,0.)

func respond(g,a):
	if a in ["close","cancel_shop"] or (phase in ["paid","short"] and a=="use"):
		dismiss(g)
		return
	if a!="use" or phase!="quote":
		return
	if nearby(g)!=site:
		dismiss(g)
		return
	elapsed=0.
	if not g.c.purchase(site.kind):
		phase="short"
		g.chapter.speak(g,"unpaid")
	else:
		phase="paid"
		claimed=site.p
		carrying=site.kind
		g.chapter.speak(g,"cash")
		if site.kind==g.c.MILK and g.c.errand==2:
			g.nav.reset()
			g.custom=10
			g.refresh()
	tick(g,0.)

func carry(g):
	if claimed.distance_to(g.chapter.walk.p)>4.8:
		claimed=Vector2.INF
	if (g.c.errand!=2 and carrying<0) or g.chapter.walk.inside:
		stand.hide()
		return
	if g.c.errand==2 and not greeted and g.chapter.walk.p.distance_to(g.map.LANDING)<4.5:
		greeted=true
		g.chapter.speak(g,"brought")
	var actor=g.chapter.actor
	stand.show()
	note.hide()
	parcel.show()
	carton.visible=g.c.errand==2 or carrying==g.c.MILK
	stand.rotation=Vector3(0,actor.body.rotation.y,0)
	stand.position=actor.hands[0].global_position+stand.basis*Vector3(-.095,-.383,.035)
	parcel.position=Vector3.ZERO
	carton.position=Vector3(.013,.027,0)

func tick(g,dt):
	var ch=g.chapter
	var actor=ch.actor
	var milk=site.kind==g.c.MILK
	elapsed+=dt
	var request="demand" if milk else "retail"
	if phase=="request" and elapsed>=Voice.LINES[request][1].get_length()+.19:
		phase="quote"
		elapsed=0.
		ch.speak(g,"dairy" if milk else "quote")
	var q=ch.walk.p
	actor.body.position=Vector3(q.x,.21,q.y)
	actor.body.rotation=Vector3(0,site.a+PI,0)
	actor.body.show()
	actor.animate("idle",dt,g.home.options.motion)
	var slide=smoothstep(0.,.86,elapsed) if phase=="quote" else 1.
	var pay=smoothstep(0.,.61,elapsed) if phase=="paid" else 0.
	var reach=pay*(1.-smoothstep(.77,1.43,elapsed))
	actor.shoulders[1].rotation.x=-1.07*reach
	actor.elbows[1].rotation.x-=.52*reach
	carton.visible=milk and phase!="request"
	parcel.visible=not milk and phase!="request"
	carton.position=Vector3(.21,1.161,-4.1+.49*slide)
	parcel.position=carton.position
	note.visible=phase=="paid" and elapsed<1.53
	note.position=stand.to_local(actor.hands[1].global_position).lerp(Vector3(-.2,1.165,-4.08),pay)
	for person in g.world.market.staff:
		if person.visible and person.get_meta("site",Vector2.INF)==site.p:
			preload("res://scripts/portraits.gd").express(person.get_meta("head"),elapsed,g.sound.voice.playing and g.sound.spoken_key in ["dairy","quote","cash","unpaid"])
			person.get_meta("head").rotation.y=clampf(stand.to_local(actor.body.position).x*.42,-.6,.6)
			person.get_meta("joints")[3].rotation.x=-.45-.77*sin(slide*PI)
			person.get_meta("joints")[1].rotation.x=-.48-.69*reach
	var side=1. if stand.to_local(actor.body.position).x<=0. else -1.
	ch.lens(g,stand.to_global(Vector3(side*1.24,1.95,-1.82)),stand.to_global(Vector3(0,1.39,-4.21)),43)

func draw(ui):
	var g=ui.g
	var sku=site.kind
	var item=g.c.GOODS[sku]
	var x=ui.W*.5-362
	var y=ui.H-179
	ui.panel(x,y,724,157,ui.OIL,19)
	ui.txt(x+23,y+34,SIGNS[sku]+"     /     "+str(g.c.credits)+" Cr left",16,ui.MINT,true)
	ui.txt(x+23,y+72,item[0]+"    •    "+str(item[1])+" Cr",24,ui.PAPER,true)
	var caption=g.chapter.line
	if g.sound.queued_reply!="":
		caption=g.c.caption("dairy" if sku==g.c.MILK else "quote")
	ui.txt(x+23,y+102,caption,17,ui.PAPER,false,671)
	var hint=g.c.display_name()+" is placing the order"
	var label="Cancel"
	var act="cancel_shop"
	if phase=="quote":
		hint="Tap Pay to confirm or Cancel to leave." if g.touch() else "Confirm payment with E or cancel with Esc"
		label="Pay   "+str(item[1])+" Cr    E"
		act="use"
		ui.button(x+398,y+19,97,56,"Cancel","cancel_shop",4,16)
	elif phase in ["paid","short"]:
		hint="Earn a fare and come back. No payment taken." if phase=="short" else ("Paid. Take the milk home to Mama." if sku==g.c.MILK and g.c.errand==2 else "Paid. Receipt saved in your wallet.")
		label="Leave    E"
		act="use"
	ui.txt(x+23,y+135,hint,17,ui.AMBER,true,668)
	ui.button(x+508,y+19,193,56,label,act,1,18)
	ui.button(ui.W-130,24,102,50,"Pause","pause",4,17)
