extends RefCounted
## A missed morning at the charpai, then a friend's voice note.
const Voice=preload("res://scripts/voices.gd")
const Kit=preload("res://scripts/forms.gd")
var handset
var timer=0.
var rise=0.

func start(g):
	var ch=g.chapter
	if not handset:
		var k=Kit.new(ch.actor.hands[0])
		handset=k.mesh_node(ch.actor.hands[0],k.rounded,Vector3(.018,-.105,.017),Vector3(.086,.171,.012),"121f24",Vector3(.12,.27,.14))
		k.mesh_node(handset,k.rounded,Vector3(0,0,-.55),Vector3(.91,.945,.09),k.material("5ed8d8",.45,0.,.65))
	g.world.web.prepare(ch.actor.hands[0])
	timer=0.
	rise=0.
	handset.visible=false
	if g.home.options.sound:
		g.sound.feedback.pitch_scale=1.47
		g.sound.feedback.play()

func use(g):
	var ch=g.chapter
	match ch.step:
		"room":
			ch.step="mobile"
			timer=0.
		"mobile":
			ch.step="note"
			timer=0.
			ch.speak(g,"wake")
		"note","reply":
			return
		"laptop":
			handset.visible=false

func tick(g,dt):
	var ch=g.chapter
	timer+=dt
	if ch.step=="note" and timer>=g.sound.line("wake").get_length()+.22:
		ch.step="reply"
		timer=0.
		ch.speak(g,"reply")
	elif ch.step=="reply" and timer>=Voice.LINES.reply[1].get_length()+.23:
		ch.step="laptop"
		ch.remaining=0.
		handset.visible=false
		return
	var a=ch.actor
	var base=ch.flat.room.position
	if ch.step!="room":
		rise=minf(1.,rise+dt*.93)
	elif timer<2.1 and timer-dt<1.3 and timer>=1.3 and g.home.options.sound:
		g.sound.feedback.play()
	var up=smoothstep(0.,1.,rise)
	var pelvis=Vector3(-.818,.688,-.135).lerp(Vector3(-1.14,.624,-.34),up)
	var angle=lerpf(-1.43,0.,up)
	a.animate("idle",0.,false)
	a.close_eyes(1.-smoothstep(.03,.39,rise))
	a.body.rotation=Vector3(angle,0,0)
	a.body.position=base+pelvis-Basis(Vector3.RIGHT,angle)*Vector3(0,.881,0)
	a.spine.rotation.x=.055+.032*sin(timer*2.)+.26*up
	a.neck.rotation=Vector3(.16+.235*up,.31*(1.-up),0.)
	a.shadow.visible=false
	a.pack.visible=false
	handset.visible=up>.62
	for i in 2:
		var s=2*i-1
		a.hips[i].rotation=Vector3(-.12-1.34*up,s*.79*up,0)
		a.knees[i].rotation=Vector3(.21,0,-s*2.39*up)
		a.shoes[i].visible=false
		a.shoulders[i].rotation=Vector3(-.09-(.64 if i==0 else .28)*up,0,s*.108)
		a.elbows[i].rotation=Vector3(-.21-(1.93 if i==0 else .59)*up,0,-s*lerpf(.105,.43,up))
	var eye=Vector3(.45,2.11,.72).lerp(Vector3(.34,1.54,.942),up)
	ch.lens(g,base+eye,base+Vector3(-1.055,.717+.34*up,-.358),52.)

func draw(ui):
	var ch=ui.g.chapter
	var awake=ch.step!="room"
	var x=ui.W-388
	var y=112
	ui.panel(x,y,350,350,ui.OIL,27)
	ui.panel(x+143,y+12,64,7,ui.SLATE,4)
	ui.txt(x+26,y+54,"08:10    /    FAST • KARACHI",15,ui.MINT,true)
	ui.txt(x+26,y+101,"Ahsan   •   Campus",26,ui.PAPER,true)
	ui.txt(x+26,y+136,"Voice note   /   0:%02d"%roundi(ui.g.sound.line("wake").get_length()) if awake else "1 new voice note",17,ui.MUTED)
	ui.panel(x+22,y+162,306,75,ui.SLATE,16)
	var t=clampf(timer/ui.g.sound.line("wake").get_length(),0.,1.) if ch.step=="note" else (1. if ch.step=="reply" else 0.)
	for j in 41:
		var height=9.+30.*absf(sin(j*.54)*cos(j*1.8))
		ui.panel(x+36+j*6.9,y+199-height*.5,3.6,height,ui.MINT if j<41*t else ui.MUTED,2)
	if ch.step in ["room","mobile"]:
		ui.button(x+22,y+259,306,64,"Play voice note    E" if awake else "Check phone    E","use",1,21)
	else:
		ui.txt(x+32,y+300,"Ahsan   /   Playing" if ch.step=="note" else ui.g.c.display_name()+"   /   Reply",19,ui.MINT,true,289)
		ui.panel(ui.W/2-413,ui.H-110,826,63,ui.OIL,17)
		ui.txt(ui.W/2-413,ui.H-70,ch.line,22,ui.PAPER,true,826,HORIZONTAL_ALIGNMENT_CENTER)
	ui.button(ui.W-326,24,186,50,"Skip to car    Space","skip",4,16)
	ui.button(ui.W-130,24,102,50,"Pause","pause",4,17)
