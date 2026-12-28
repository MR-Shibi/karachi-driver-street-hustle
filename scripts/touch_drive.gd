extends RefCounted
## Pointer IDs live in HUD. Losing a touch, focus or a modal always releases it.
const MODES=["Buttons","Wheel","Tilt"]
const FEEL=["Gentle","Normal","Quick"]
const GAIN=[.78,1.,1.32]
const LOCK=2.05
var wheel=0.
var button_axis=0.
var stick=Vector2.ZERO
var previous=Vector2.ZERO
var neutral=0.
var calibrated=false
var filtered=0.
var sensor=false
var glance=0.

func reset():
	wheel=0.
	button_axis=0.
	stick=Vector2.ZERO
	filtered=0.
	calibrated=false
	glance=0.

func center(ui):
	return Vector2(140,ui.H-113)

func grab(ui,act,at):
	previous=at-center(ui)
	if act=="walk":
		stick=(previous/69.).limit_length()
	else:
		wheel=0.

func drag(ui,act,at):
	var p=at-center(ui)
	if act=="walk":
		stick=(p/69.).limit_length()
	else:
		var change=previous.angle_to(p) if minf(previous.length(),p.length())>26. else (p.x-previous.x)/77.
		wheel=clampf(wheel+change,-LOCK,LOCK)
	previous=p

func walking(ui):
	return stick if ui.pressed("walk") else Vector2.ZERO

func tilt(gravity,dt,gain):
	sensor=gravity.length_squared()>1. and gravity.is_finite()
	if not sensor:
		filtered=0.
		return 0.
	var sample=gravity.normalized().x
	if not calibrated:
		neutral=sample
		calibrated=true
		filtered=0.
	var delta=sample-neutral
	var goal=signf(delta)*clampf((absf(delta)-.037)*gain/.43,0.,1.)
	filtered=lerpf(filtered,goal,1.-exp(-dt*16.))
	return filtered if absf(filtered)>.008 else 0.

func axis(g,dt,buttons):
	var opts=g.home.options
	if not g.touch():
		return float(buttons)
	if buttons!=0:
		if signf(button_axis)!=buttons:
			button_axis=0.
		button_axis=move_toward(button_axis,float(buttons),dt*[4.5,12.,60.][opts.sensitivity])
		return button_axis
	button_axis=0.
	var gain=GAIN[opts.sensitivity]
	if opts.steering==1:
		if not g.hud.pressed("wheel"):
			wheel=move_toward(wheel,0.,dt*12.)
		return clampf(wheel*gain/LOCK,-1.,1.)
	if opts.steering==2:
		return tilt(Input.get_accelerometer(),dt,gain)*(-1. if opts.invert else 1.)
	return 0.

func handle(g,a):
	if a not in ["next_mode","sensitivity","invert","calibrate"]:
		return false
	var opts=g.home.options
	if a=="calibrate":
		calibrated=false
		return true
	if a=="next_mode":
		opts.steering=(opts.steering+1)%3
		reset()
		g.hud.held.clear()
		if opts.steering==2:
			sensor=Input.get_accelerometer().length_squared()>1.
	elif a=="sensitivity":
		opts.sensitivity=(opts.sensitivity+1)%3
	else:
		opts.invert=not opts.invert
	g.home.save()
	return true

func draw_walk(u):
	if not u.g.touch():
		for b in [[0,-1,"W","gas"],[-1,0,"A","left"],[0,0,"S","brake"],[1,0,"D","right"]]:
			u.button(109+b[0]*82,u.H-99+b[1]*79,76,72,b[2],b[3],4,23)
		return
	var p=center(u)
	u.dot(p,89,Color("081b27bc"))
	u.draw_arc(p,82,0,TAU,64,u.SLATE,4,true)
	for i in 4:
		var d=Vector2.UP.rotated(i*PI*.5)
		u.draw_line(p+d*65,p+d*76,u.MUTED,4,true)
	var thumb=p+walking(u)*59.
	u.dot(thumb,34,u.MINT if u.pressed("walk") else u.PAPER)
	u.dot(thumb,24,u.SLATE)
	u.buttons.append([Rect2(p-Vector2.ONE*101,Vector2.ONE*202),"walk"])

func draw(u):
	var opt=u.g.home.options
	var m=opt.steering
	var p=center(u)
	var y=u.H-143
	u.button(294,y,142,55,MODES[m]+"   ›","next_mode",4,18)
	if m==2:
		u.button(294,y+62,142,53,"Recenter","calibrate",0,17)
	if m==0 or (m==2 and not sensor):
		u.button(24,y,120,115,"‹","left",4,49)
		u.button(159,y,120,115,"›","right",4,49)
		if m==2:
			u.txt(27,y-11,"Tilt unavailable • use buttons",16,u.AMBER,true)
	elif m==1:
		u.dot(p,97,Color("0c1a21c9"))
		u.draw_arc(p,84,0,TAU,80,u.SLATE,20,true)
		u.draw_arc(p,94,0,TAU,80,u.MUTED,2,true)
		for angle in [1.35,PI,TAU-1.35]:
			u.draw_line(p,p+Vector2.UP.rotated(wheel+angle)*81,u.SLATE,16,true)
		u.draw_arc(p,84,wheel-1.74,wheel-1.40,10,u.AMBER,18,true)
		u.dot(p,32,u.MINT if u.pressed("wheel") else u.MUTED)
		u.dot(p,29,u.DARK)
		u.txt(p.x-25,p.y+6,"KD",17,u.PAPER,true,50,HORIZONTAL_ALIGNMENT_CENTER)
		u.buttons.append([Rect2(p-Vector2.ONE*103,Vector2.ONE*206),"wheel"])
	else:
		u.panel(24,y,249,115,u.CARD)
		u.txt(24,y+38,"Tilt to steer",20,u.PAPER,true,249,HORIZONTAL_ALIGNMENT_CENTER)
		u.panel(49,y+76,199,5,u.SLATE)
		u.panel(147,y+65,3,27,u.MUTED)
		u.dot(Vector2(148+filtered*92*(-1 if opt.invert else 1),y+78),12,u.MINT)
