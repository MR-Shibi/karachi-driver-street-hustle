extends RefCounted
## Save the errand separately from paid work. An interrupted call can ring again.
const Voice=preload("res://scripts/voices.gd")
const SCRIPT=["salaam","answer","fine","milk","sure"]
# A quick greeting, then a little more room before the request.
const GAPS=[.19,.27,.37,.24,.32]
const NAME="MAMA ❤️"
var delay=6.
var ring=0.
var phone_time=0.
var idx=-1
var remaining=0.

func reset():
	delay=6.
	ring=0.
	idx=-1
	remaining=0.

func play(g):
	if idx<SCRIPT.size():
		var key=SCRIPT[idx]
		remaining=Voice.LINES[key][1].get_length()+GAPS[idx]
		if g.home.options.sound:
			g.sound.speak(key)
	else:
		g.c.errand=1
		g.c.save()

func action(g,what):
	if g.page=="call":
		if idx>=SCRIPT.size() and what in ["use","close","route"]:
			g.page=""
			if what!="close":
				g.nav.reset()
				g.custom=7
				g.refresh()
			return true
		if what=="close" and idx<SCRIPT.size():
			g.sound.stop_voice()
			g.page=""
			delay=25.
			idx=-1
		return true
	if g.page!="" or g.c.stage!="idle":
		return false
	if what=="route" and g.c.errand in [1,2]:
		g.custom=7 if g.c.errand==1 else 10
		g.refresh()
		return true
	if what in ["answer","later"] and ring>0. and not g.can_phone():
		g.phone_blocked()
		return true
	if what=="later" and ring>0.:
		ring=0.
		delay=30.
		return true
	if what=="answer" and ring>0.:
		g.note_life=0.
		g.page="call"
		g.hud.held.clear()
		ring=0.
		idx=0
		phone_time=0.
		play(g)
		return true
	return false

func tick(g,dt):
	if g.page=="call":
		phone_time+=dt
		if idx<SCRIPT.size():
			remaining-=dt
			if remaining<=0.:
				idx+=1
				play(g)
		return
	if g.page!="" or g.c.stage!="idle" or g.c.errand!=0 or not g.c.intro_seen or g.walking>0:
		return
	if ring<=0:
		delay-=dt
		if delay<=0:
			ring=20.
			if g.home.options.sound:
				g.sound.feedback.pitch_scale=1.48
				g.sound.feedback.play()
	else:
		var old=ring
		ring=maxf(0.,ring-dt)
		if int(old)!=int(ring) and ring>=14. and g.home.options.sound:
			g.sound.feedback.pitch_scale=1.2 if int(old)%2==0 else 1.49
			g.sound.feedback.play()
		if ring<=0:
			delay=36.

func at_shop(g):
	return g.c.errand==1 and g.c.stage=="idle" and g.m.pos.distance_to(g.c.STOPS[7])<5.5 and absf(g.m.speed)<.15

func contact(ui,x,y):
	# Draw the heart independently of system emoji fonts, including on Web.
	ui.txt(x,y,NAME.split(" ")[0],23,ui.PAPER,true)
	var centre=Vector2(x+94,y-9)
	var path=PackedVector2Array()
	for i in 36:
		var t=TAU*i/36.
		path.append(centre+Vector2(16*pow(sin(t),3),-13*cos(t)+5*cos(2*t)+2*cos(3*t)+cos(4*t))*.69)
	ui.draw_colored_polygon(path,Color("ff6176"))

func badge(ui):
	var g=ui.g
	if g.c.stage!="idle":
		return
	var x=(ui.W-390)/2
	if ring>0. and g.c.errand==0:
		ui.panel(x,127,390,126,ui.OIL,21)
		contact(ui,x+24,166)
		var ready=g.can_phone()
		ui.txt(x+157,164,"Incoming call" if ready else "Park at the kerb first",17,ui.MUTED if ready else Color("ffbe51"))
		ui.button(x+14,185,166,53,"Later   N","later",3,18)
		ui.button(x+191,185,185,53,"Answer   Y","answer",2 if ready else 3,18)
	elif g.c.errand in [1,2]:
		var label="Bakery   •   Milk" if g.c.errand==1 else "Bring milk home"
		ui.button(x,130,390,43,"","route",4)
		contact(ui,x+21,159)
		ui.txt(x+148,157,label+"   ›",17,ui.MINT,true)

func draw(ui):
	var x=ui.W/2-215
	var y=(ui.H-534)*.5
	ui.panel(x-4,y-4,438,542,Color("486263"),38)
	ui.panel(x,y,430,534,ui.OIL,34)
	ui.panel(x+176,y+12,78,8,ui.SLATE,4)
	ui.txt(x,y+66,"HOME     /     00:%02d"%mini(59,int(phone_time)),16,ui.MUTED,true,430,HORIZONTAL_ALIGNMENT_CENTER)
	ui.dot(Vector2(x+215,y+143),52,ui.SLATE)
	ui.txt(x,y+159,"M",43,ui.MINT,true,430,HORIZONTAL_ALIGNMENT_CENTER)
	contact(ui,x+162,y+241)
	if idx<SCRIPT.size():
		var mama=idx in [1,3]
		ui.txt(x+32,y+300,"MAMA" if mama else "SHOAIB",16,ui.MINT if mama else ui.AMBER,true)
		var line=Voice.LINES[SCRIPT[idx]][0]
		ui.txt(x+32,y+343,line.left(line.left(31).rfind(" ")) if line.length()>31 else line,21,ui.PAPER)
		if line.length()>31:
			ui.txt(x+32,y+376,line.substr(line.left(31).rfind(" ")+1),21,ui.PAPER)
		ui.button(x+45,y+436,340,58,"End call    Esc","close",3)
	else:
		ui.txt(x+32,y+310,"Bring milk home",26,ui.PAPER,true)
		ui.txt(x+32,y+350,"Park and walk inside. Milk costs 30 Cr." if ui.g.c.credits>=30 else "Earn 30 Cr from a ride to pay for milk.",17,ui.MUTED)
		ui.button(x+32,y+388,366,56,"Route to bakery     E","route",2)
		ui.button(x+32,y+454,366,53,"Later","close",4)
