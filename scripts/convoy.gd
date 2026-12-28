extends RefCounted
## Free drives have their own unsaved motor damage and no career actions.
const Room=preload("res://scripts/friend_room.gd")
const COLORS=[Color("ffbf52"),Color("71e5c4"),Color("9fc5ff"),Color("ffa7c2")]
var room=Room.new()
var active=false
var cars={}
var address=""
var code=""
var field=0
var details=false
var local_ip=""
var horn=0.
var waiting=false

func addresses():
	var found=[]
	for ip in IP.get_local_addresses():
		if ":" in ip or ip.begins_with("127.") or ip.begins_with("169.254."):
			continue
		if ip.begins_with("192.168.") or ip.begins_with("10.") or (ip.begins_with("172.") and int(ip.get_slice(".",1)) in range(16,32)):
			found.append(ip)
	return "   /   ".join(found) if found else "Use your Wi-Fi address"

func begin(g):
	active=true
	waiting=false
	details=room.hosting
	local_ip=addresses() if room.hosting else ""
	g.hud.held.clear()
	g.controls.reset()
	g.family_call.reset()
	g.crashes.new_session(g)
	g.clear_gps()
	g.c=g.Career.new()
	g.c.lessons=g.home.lessons
	g.c.female=g.home.female
	g.c.active=g.home.active
	g.c.options=g.home.options.duplicate()
	g.spawn(g.c.active,Vector2(-2.8,98+room.slot*7))
	g.note_life=0.
	horn=0.

func leave(g,message=""):
	for item in cars.values():
		item.car.node.queue_free()
	cars.clear()
	room.stop(message)
	g.hud.held.clear()
	g.controls.reset()
	g.sound.stop_voice()
	active=false
	waiting=false
	details=false
	code=""
	field=0
	g.note_life=0.
	g.title()
	if message!="":
		g.page="friends"

func handle(g,a):
	if active:
		match a:
			"room_leave": leave(g)
			"room_info","pause","close": details=not details
			"horn":
				horn=.32
				return false
			"camera","lights","recover": return false
		return true
	if g.page=="menu" and a=="friends" and g.home.licensed() and not OS.has_feature("web"):
		g.page="friends"
		g.hud.held.clear()
		room.error=""
		return true
	if g.page!="friends":
		return false
	if a in ["close","menu"]:
		leave(g)
		return true
	if waiting:
		return true
	room.error=""
	match a:
		"host":
			if room.host():
				begin(g)
		"join": waiting=room.join(address,code)
		"ip": field=0
		"pin": field=1
		_:
			if a.begins_with("type_"):
				var key=a.substr(5)
				var value=address if field==0 else code
				if key=="erase":
					value=value.left(-1)
				elif key=="clear":
					value=""
				elif field==0 and value.length()<15 and (key.is_valid_int() or key=="."):
					value+=key
				elif field==1 and value.length()<6 and key.is_valid_int():
					value+=key
				if field==0:
					address=value
				else:
					code=value
	return true

func tick(g,dt):
	if not active and not waiting:
		return
	var state={}
	if active:
		horn=maxf(0.,horn-dt)
		state={"pos":g.m.pos,"yaw":wrapf(g.m.yaw,-PI,PI),"speed":g.m.speed,"model":g.m.model,
			"bits":int(g.brake_light)+2*int(g.m.headlights(g.world.night))+4*int(horn>0.)}
	room.tick(dt,state)
	if room.peer==null:
		leave(g,room.error)
		return
	if waiting:
		if room.slot<0:
			return
		begin(g)
	sync(g,dt)

func sync(g,dt):
	for id in cars.keys():
		if not room.remote.has(id) or room.remote[id].model!=cars[id].model:
			cars[id].car.node.queue_free()
			cars.erase(id)
	for id in room.remote:
		var s=room.remote[id]
		if not cars.has(id):
			var car=g.world.car(s.model)
			g.world.web.prepare(car.node)
			g.finish_pass.mark(car.node,g.finish_pass.LANE)
			var label=Label3D.new()
			label.text="DRIVER  "+str(id+1)
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			label.modulate=COLORS[id]
			label.font_size=44
			label.outline_size=10
			label.position.y=2.35
			label.pixel_size=.005
			car.node.add_child(label)
			car.gauge.hide()
			cars[id]={"car":car,"pos":s.pos,"yaw":s.yaw,"model":s.model,"bits":-1,"cool":0.}
		var item=cars[id]
		var weight=1.-exp(-dt*17.) if s.pos.distance_squared_to(item.pos)<225. else 1.
		item.pos=item.pos.lerp(s.pos,weight)
		item.yaw=lerp_angle(item.yaw,s.yaw,weight)
		item.car.node.position=Vector3(item.pos.x,0,item.pos.y)
		item.car.node.rotation.y=-item.yaw
		for wheel in item.car.wheels:
			wheel.rotation.x-=s.speed*dt/.31
		item.cool=maxf(0.,item.cool-dt)
		if item.bits!=s.bits:
			if s.bits&4 and item.cool<=0. and g.home.options.sound and item.pos.distance_to(g.m.pos)<36.:
				g.sound.my_horn.play()
				item.cool=1.1
			item.bits=s.bits
			for lamp in item.car.tail:
				lamp.material_override=g.world.mat("ff1735" if s.bits&1 else "a72536")
			for lamp in item.car.finish.front_lights:
				lamp.material_override=g.world.mat("fff3c1" if s.bits&2 else "abb6bd")

func lobby(u):
	var x=(u.W-990)*.5
	var y=(u.H-580)*.5
	u.panel(0,0,u.W,u.H,Color("06141dcc"),0)
	u.panel(x,y,990,580,u.CARD,27)
	u.panel(x+38,y+39,6,42,u.MINT,3)
	u.txt(x+61,y+72,"Drive with friends",35,u.PAPER,true)
	u.button(x+893,y+28,62,58,"×","close",0,26)
	u.txt(x+40,y+123,"FREE DRIVE     /     UP TO 4 DRIVERS",16,u.MINT,true)
	u.txt(x+40,y+161,"Invite friends to your Wi-Fi or hotspot.",19)
	u.txt(x+40,y+191,"Share the host address and room code.",19)
	u.txt(x+40,y+221,"Internet play needs a reachable host.",18,u.MUTED)
	u.txt(x+40,y+248,"Direct connection    •    UDP "+str(Room.PORT),16,u.MUTED)
	u.txt(x+40,y+313,"Your career stays on this device.",20,u.PAPER,true)
	u.txt(x+40,y+347,"Drive together in your current cars.",18,u.MUTED)
	u.txt(x+40,y+375,"Traffic runs locally. Friends pass through",18,u.MUTED)
	u.txt(x+40,y+403,"each other and do not cause damage.",18,u.MUTED)
	if waiting:
		u.txt(x+550,y+258,"Connecting to host…",28,u.MINT,true)
		u.button(x+548,y+308,346,60,"Cancel","close",0)
		return
	u.button(x+40,y+466,418,68,"Host a drive","host",1,23)
	var l=x+504
	u.txt(l,y+68,"JOIN A ROOM",17,u.MINT,true)
	for i in 2:
		var v=address if i==0 else code
		u.button(l+292*i,y+94,278 if i==0 else 156,65,v if v!="" else ("Host IPv4" if i==0 else "Code"),"ip" if i==0 else "pin",2 if field==i else 0,21)
	for i in 12:
		var key=["1","2","3","4","5","6","7","8","9",".","0","erase"][i]
		u.button(l+152*(i%3),y+175+65*floori(i/3.),143,57,"Delete" if key=="erase" else key,"type_"+key,3,22)
	u.button(l,y+466,143,68,"Clear","type_clear",0)
	u.button(l+152,y+466,296,68,"Join drive","join",2,22)
	u.txt(l,y+451,room.error,17,u.RED,true,447)

func drive(u):
	var g=u.g
	var w=u.W
	u.panel(24,24,394,83,u.CARD)
	u.txt(45,56,"DRIVER  %d     /     %d OF 4 HERE"%[room.slot+1,room.remote.size()+1],17,COLORS[room.slot],true)
	u.txt(45,91,"%02d km/h     •     %s"%[roundi(absf(g.m.speed)*3.6),g.m.TITLES[g.m.model]],23,u.PAPER,true)
	u.button(24,120,130,57,"Room","room_info",1)
	u.button(166,120,121,57,"Camera","camera",4)
	u.button(24,190,130,57,"Horn","horn",4)
	u.button(166,190,121,57,"Lights","lights",4)
	if details:
		u.panel(24,266,464,206,u.CARD)
		u.txt(44,306,"ROOM   "+str(room.pin),23,u.MINT,true)
		u.txt(44,340,local_ip if room.hosting else address,21,u.PAPER,true,424)
		u.txt(44,372,"Tap Room to hide these details.",17,u.MUTED)
		u.button(44,393,192,56,"Recover","recover",0)
		u.button(248,393,218,56,"End drive" if room.hosting else "Leave drive","room_leave",1)
	var center=Vector2(w-138,138)
	u.mini_map(w-240,36,204,.60,Vector2.ZERO,g.c)
	var row=0
	for id in cars:
		var offset=cars[id].pos-g.m.pos
		var place=Vector2(w-240,257+row*48)
		u.panel(place.x,place.y,205,40,u.CARD)
		var n=offset.normalized().rotated(-g.m.yaw)
		var tip=place+Vector2(22,20)
		if offset.length()>.5:
			u.draw_colored_polygon(PackedVector2Array([tip+n*13,tip+n.rotated(2.5)*10,tip-n*4,tip+n.rotated(-2.5)*10]),COLORS[id])
		else:
			u.dot(tip,5,COLORS[id])
		u.txt(place.x+44,place.y+26,"Driver %d    •    %d m"%[id+1,roundi(offset.length())],17,COLORS[id],true)
		row+=1
		var p=center+cars[id].pos*.60
		u.dot(p,10,u.OIL)
		u.dot(p,7,COLORS[id])
		u.txt(p.x+9,p.y-7,str(id+1),16,COLORS[id],true)
	if g.touch():
		u.pedals()
