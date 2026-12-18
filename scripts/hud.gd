extends Control
const OIL=Color("101f29")
const DARK=Color("152b36")
const SLATE=Color("26414b")
const CARD=Color("11232afa")
const PAPER=Color("fff6df")
const AMBER=Color("ffbf52")
const MINT=Color("71e5c4")
const MUTED=Color("adc1c8")
const RED=Color("ff927f")
var font=ThemeDB.fallback_font
var bold=FontVariation.new()
var g
var buttons=[]
var held={}
var scale_ui=1.0
var origin=Vector2.ZERO
var hover=""
var W=1280.0
var H=720.0

func _ready():
	bold.base_font=font
	bold.variation_embolden=0.72
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func panel(x,y,w,h,color,r=14):
	var shape=StyleBoxFlat.new()
	shape.bg_color=color
	shape.set_corner_radius_all(r)
	shape.corner_detail=6
	draw_style_box(shape,Rect2(x,y,w,h))

func txt(x,y,s,sz=20,col=PAPER,heavy=false,limit=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	draw_string(bold if heavy else font,Vector2(x,y),str(s),align,limit,sz,col)

func button(x,y,w,h,s,action,style=0,sz=19):
	var rect=Rect2(x,y,w,h)
	var bg=[SLATE,AMBER,MINT,OIL,Color("13232be0")][style]
	if hover==action:
		bg=bg.lightened(0.12)
	if held.values().has(action):
		bg=bg.lightened(0.27)
	panel(x,y,w,h,bg,mini(15,int(h/3)))
	txt(x,y+h/2+sz*0.34,s,sz,OIL if style in [1,2] else PAPER,true,w,HORIZONTAL_ALIGNMENT_CENTER)
	buttons.append([rect,action])

func hit(at):
	for i in range(buttons.size()-1,-1,-1):
		if buttons[i][0].has_point((at-origin)/scale_ui):
			return buttons[i][1]
	return ""

func pressed(key):
	return key in held.values()

func _input(ev):
	if ev is InputEventMouseMotion:
		hover=hit(ev.position)
		if ev.device!=-1 and held.get(-2)=="":
			pan_view(ev.relative)
	elif ev is InputEventScreenDrag:
		if held.get(ev.index)=="":
			pan_view(ev.relative)
	elif ev is InputEventMouseButton or ev is InputEventScreenTouch:
		if ev is InputEventMouseButton and (ev.button_index!=MOUSE_BUTTON_LEFT or ev.device==-1):
			return
		var index=ev.index if ev is InputEventScreenTouch else -2
		if ev.pressed:
			var act=hit(ev.position)
			held[index]=act
			if act!="" and act not in ["left","right","gas","brake","hand"]:
				g.action(act)
		else:
			held.erase(index)

func pan_view(delta):
	if g.page=="chapter" and not g.chapter.paused and g.chapter.step in ["stairs","street"]:
		g.chapter.walk.look(delta/scale_ui)

func dot(p,r,col):
	draw_circle(p,r,col,true,-1,true)

func witness_line():
	var talk=g.reactions
	if talk.ttl<=0 or not is_instance_valid(talk.speaker):
		return
	var point=talk.speaker.global_position+Vector3.UP*2.14
	var projected=Vector2(W*.5,202)
	var nearby=not g.camera.is_position_behind(point) and talk.speaker.visible
	if nearby:
		var at=g.camera.unproject_position(point)/scale_ui
		nearby=Rect2(6,120,W-12,H-268).has_point(at)
		if nearby:
			projected=at
	var w=bold.get_string_size(talk.line,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+42
	var x=clampf(projected.x-w*.5,245,W-w-242)
	var y=clampf(projected.y-67,134,H-288)
	var color=AMBER if talk.argued else PAPER
	panel(x+2,y+4,w,48,Color("0b141f98"),16)
	panel(x,y,w,48,color,16)
	txt(x,y+31,talk.line,21,OIL,true,w,HORIZONTAL_ALIGNMENT_CENTER)
	if nearby and absf(projected.x-(x+w*.5))<w*.5 and projected.y>y+50:
		var tip=clampf(projected.x,x+20,x+w-20)
		draw_colored_polygon(PackedVector2Array([Vector2(tip-11,y+47),Vector2(tip+11,y+47),Vector2(tip,y+60)]),color)

func _draw():
	if not g:
		return
	scale_ui=minf(size.x/1280,size.y/720)
	if scale_ui<=0:
		return
	W=size.x/scale_ui
	H=size.y/scale_ui
	origin=Vector2.ZERO
	draw_set_transform(origin,0,Vector2.ONE*scale_ui)
	buttons.clear()
	if g.page=="chapter":
		g.chapter.draw(self)
		return
	var c=g.c
	if g.page=="menu":
		menu()
	else:
		if g.page=="":
			hud(c)
			witness_line()
			g.family_call.badge(self)
		else:
			if g.page not in ["garage","shop","inspect"]:
				panel(0,0,W,H,Color("07161d83"),0)
			if g.page=="call":
				g.family_call.draw(self)
			elif g.page in ["phone","fare","wallet","map"]:
				phone(c)
			else:
				modal(c)
	if g.note_life>0:
		var tw=mini(1030,int(font.get_string_size(g.note,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+68))
		var y=H-163 if g.page=="" else H-86
		panel((W-tw)/2,y,tw,49,OIL,22)
		txt((W-tw)/2,y+31,g.note,20,AMBER,false,tw,HORIZONTAL_ALIGNMENT_CENTER)
	if c.issue!="":
		txt(10,H-6,c.issue,15,RED,true)

func menu():
	for i in range(350):
		var a=i/350.
		draw_rect(Rect2(i*2,0,2.04,H),Color(0.026,0.078,0.106,0.97*(1-pow(a,2.2))))
	var top=H/2-360
	panel(56,top+65,39,39,AMBER,12)
	draw_polyline(PackedVector2Array([Vector2(65,top+95),Vector2(65,top+76),Vector2(75,top+86),Vector2(85,top+76),Vector2(85,top+95)]),OIL,4,true)
	txt(110,top+92,"K A R A C H I     /     P K",18,PAPER,true)
	txt(52,top+212,"Mind The",83,PAPER,true)
	txt(49,top+324,"Van",126,AMBER,true)
	txt(57,top+375,"Drive the city. Name your fare.",25,PAPER,true)
	txt(57,top+409,"Leave room for the next driver.",24,PAPER)
	var seen=g.home.intro_seen
	button(57,top+461,358,63,"Continue career" if seen else "Start at home","career" if seen else "chapter",1,24)
	button(429,top+461,204,63,"Replay opening" if seen else "Quick drive    Q","chapter" if seen else "career",4,19)
	button(57,top+537,358,57,"Wedding challenge","practice",0,21)
	button(57,top+608,171,46,"How to play","help",4)
	button(239,top+608,176,46,"Settings","settings",4)
	panel(W-346,H-78,311,49,Color("101e28e8"),22)
	dot(Vector2(W-319,H-54),6,MINT)
	txt(W-301,H-47,"SOLO   /   PASS & PLAY     0.5.0",16,PAPER,true)

func mini_map(x,y,extent,zoom,focus,c):
	panel(x-5,y-5,extent+10,extent+10,CARD,20)
	var center=Vector2(x,y)+Vector2.ONE*(extent/2)
	var bounds=Rect2(x+5,y+6,extent-10,extent-12)
	var end=bounds.end
	for line in g.map.SIDE:
		var shift=(Vector2(line,line)-focus)*zoom+center
		if shift.x>=x+7 and shift.x<x+extent-7:
			draw_line(Vector2(shift.x,y+6),Vector2(shift.x,end.y),SLATE,zoom*13)
		if shift.y>=y+7 and shift.y<y+extent-7:
			draw_line(Vector2(x+6,shift.y),Vector2(end.x,shift.y),SLATE,zoom*13)
	var hub=center+(g.map.CHOWK-focus)*zoom
	for d in g.map.LANES:
		var tip=hub+d*36*zoom
		if bounds.has_point(hub) or bounds.has_point(tip):
			draw_line(hub.clamp(bounds.position,end),tip.clamp(bounds.position,end),SLATE,7*zoom)
	var last = center+(g.m.pos-focus)*zoom
	for p in g.path:
		var spot=(p-focus)*zoom+center
		draw_line(last.clamp(bounds.position,end),spot.clamp(bounds.position,end),MINT,5,true)
		last=spot
	for i in range(c.STOPS.size()):
		var point=(c.STOPS[i]-focus)*zoom+center
		if bounds.has_point(point):
			var sel=g.goal==i
			dot(point,9 if sel else 4,AMBER if sel else MUTED)
			if extent>350:
				var dx=[-96,-55,14,-87,-93,-55,8,4,-94,4,9][i]
				txt(clampf(point.x+dx,x+2,end.x-104),point.y-10,c.NAMES[i],14,AMBER if sel else PAPER,true)
	if g.goal>=0:
		dot(last.clamp(bounds.position,end),8,AMBER)
	var p=center+(g.m.pos-focus)*zoom
	var f=Vector2.UP.rotated(g.m.yaw)
	var r=Vector2.RIGHT.rotated(g.m.yaw)
	draw_colored_polygon(PackedVector2Array([p+f*14,p-f*10+r*10,p-f*6,p-f*10-r*10]),PAPER)
	txt(x+12,y+23,"N",15,MINT,true)

func guides():
	if not g.home.options.assist or g.c.stage in ["doors","trolley"]:
		return
	var m=g.m
	if absf(m.speed)>4.5 or (g.camera_mode not in [2,3] and m.gear>0 and g.c.stage not in ["park","van"]):
		return
	var direction=-1 if g.camera_mode==3 else m.gear
	var size_m=m.SIZE[m.model]
	var f=Vector2.UP.rotated(m.yaw)
	var axle=m.pos-f*(m.BASE[m.model]*0.5)
	var yaw=m.yaw
	var step=direction*0.25
	var turn=tan(m.steer)*step/m.BASE[m.model]
	var extras=g.traffic.physical_boxes(m.pos,13.)
	if g.c.stage=="van":
		extras.append(g.parked)
	if g.guest.visible:
		extras.append(g.map.box(Vector2(g.guest.position.x,g.guest.position.z),0,Vector2.ONE*.88))
	var prev=[]
	var distance=0.
	for k in range(25):
		var front=Vector2.UP.rotated(yaw)
		var p=axle+front*m.BASE[m.model]*0.5
		var corners=g.map.box(p,yaw,size_m)
		var blocked=g.map.blocked(corners,p,extras)
		var pair=[]
		for j in [0,1]:
			var corner=corners[j if direction>0 else 3-j]
			var world_point=Vector3(corner.x,0.11,corner.y)
			if not g.camera.is_position_behind(world_point):
				pair.append(g.camera.unproject_position(world_point)/scale_ui)
		if pair.size()==2 and prev.size()==2 and k>1:
			for j in [0,1]:
				draw_line(prev[j],pair[j],RED if blocked else Color("72facecc"),3,true)
			if blocked or k in [8,16,24]:
				draw_line(pair[0],pair[1],RED if blocked else Color("8affd783"),4 if blocked else 2,true)
		if blocked:
			if k<12:
				panel(W/2-114,125,228,38,OIL,12)
				txt(W/2-114,151,"Obstacle  •  ~%.1f m"%distance,18,RED,true,228,HORIZONTAL_ALIGNMENT_CENTER)
			break
		prev=pair
		axle+=Vector2.UP.rotated(yaw+turn*0.5)*step
		yaw+=turn
		distance+=0.25

func hud(c):
	guides()
	if g.bump_flash>0:
		draw_rect(Rect2(6,6,W-12,H-12),Color(RED,clampf(g.bump_flash*2,0,1)),false,12)
	if g.m.contact!="" and g.note_life<=0:
		panel(W/2-180,H-154,360,43,CARD)
		txt(W/2-180,H-125,g.impact_text+"  •  "+("Reverse with R" if g.m.gear>0 else "Shift to drive"),18,RED,true,360,HORIZONTAL_ALIGNMENT_CENTER)
	var touch=g.touch()
	var obj=g.objective()
	panel(26,23,545,95,CARD,16)
	panel(40,38,6,64,AMBER,3)
	txt(60,57,obj[0],23,PAPER,true,501)
	txt(60,92,obj[1],18,MUTED,false,503)
	button(W-197,24,105,56,"Phone","phone",1)
	button(W-82,24,58,56,"II","pause",4,22)
	panel(W-452,24,245,56,CARD)
	txt(W-435,59,str(c.credits)+" Cr",21,AMBER,true)
	txt(W-320,58,"ONLINE" if c.online else "OFFLINE",16,MINT if c.online else MUTED,true)
	mini_map(W-216,103,186,1.35,g.m.pos,c)
	button(W-218,306,191,42,"Map   M","map",4,17)
	if c.stage=="idle" and not g.practice:
		for k in range(2):
			var idx=k*2
			var near=g.services.present(g,idx)
			var hint=("Parked" if k==0 else "Enter") if near else "%d m"%roundi(g.m.pos.distance_to(c.STOPS[idx]))
			var by=361+k*62
			var shade=MINT if k==0 else AMBER
			button(W-218,by,191,54,"","garage_nav" if k==0 else "shop_nav",4)
			var title="Garage" if k==0 else "Showroom"
			txt(W-205,by+23,title+("" if touch else ("   G" if k==0 else "   B")),17,shade,true)
			txt(W-205,by+43,"Repair & switch" if k==0 else "Buy cars",14,PAPER)
			txt(W-101,by+43,hint,14,shade,true,62,HORIZONTAL_ALIGNMENT_RIGHT)
	var y=H-116 if not touch else 148
	panel(25,y,210,88,CARD,18)
	txt(43,y+59,"%02d"%roundi(absf(g.m.speed)*3.6),45,PAPER,true)
	txt(114,y+56,"km/h",16,MUTED)
	button(167,y+18,52,53,"D" if g.m.gear==1 else "R","gear",2 if g.m.gear==1 else 1,24)
	button(25,y-57 if not touch else y+100,210,47,["Chase","Cockpit","Overhead","Rear"][g.camera_mode]+"    C","camera",4,17)
	if g.m.condition_percent()<100:
		var health=g.m.condition_percent()
		var by=312 if touch else y-141
		var tint=AMBER if health>50 else RED
		panel(25,by,210,75,CARD,13)
		buttons.append([Rect2(25,by,210,75),"inspect"])
		txt(41,by+63,"Inspect   I   ›",16,PAPER,true)
		txt(41,by+25,"Condition   %d%%"%health,17,tint,true)
		panel(41,by+34,178,6,SLATE,3)
		if health>0:
			panel(41,by+34,1.78*health,6,tint,3)
	if not g.practice and c.stage in ["idle","drive","pickup"]:
		button(25,399 if touch else y-201,210,50,"Exit car    X","exit_car",4,18)
	if g.walking>0. and g.party.count>1:
		txt(260,H-127,"Family    •    %d / %d seated"%[int(g.m.load_kg/68),g.party.count],19,MINT,true)
	var act=g.context()
	if act!="":
		button(W/2-185,H-98,370,58,act+("" if touch else "   E"),"use",1,22)
	elif not touch:
		panel(W/2-332,H-77,664,48,Color("101f29e9"),24)
		txt(W/2-332,H-46,"WASD  Drive    ·    R  Reverse    ·    Space  Stop    ·    P  Phone    ·    Esc  Pause",16,PAPER,true,664,HORIZONTAL_ALIGNMENT_CENTER)
	if touch:
		button(24,H-143,120,115,"<","left",4,36)
		button(159,H-143,120,115,">","right",4,36)
		button(W-287,H-143,117,115,"Brake","brake",4,23)
		button(W-154,H-165,129,137,"Go","gas",2,25)
	if g.practice:
		panel(25,126,310,33,CARD,10)
		txt(38,149,"PRACTICE   •   No career credits",16,AMBER,true)

func phone(c):
	var wide=g.page=="map"
	var w=638 if wide else 462
	var left=(W-w)/2
	var t=(H-670)/2
	var x=left+25
	panel(left-5,t-5,w+10,680,Color("859796"),39)
	panel(left,t,w,670,OIL,36)
	panel(left+w/2-42,t+11,84,8,SLATE,4)
	txt(x,t+58,{"phone":"Shoaib   /   Driver","fare":"Ride offer","wallet":"Wallet","map":"City map"}[g.page],30,PAPER,true)
	button(left+w-80,t+26,55,44,"×","close",0,28)
	if wide:
		mini_map(left+242-169,t+89,492,1.28,Vector2(0,-11),c)
		button(x,t+601,181,47,"Home    H","home_nav",2)
		button(x+193,t+601,181,47,"Garage    G","garage_nav",0)
		button(x+386,t+601,200,47,"Showroom    B","shop_nav",1)
		return
	if g.page=="phone":
		panel(x,t+83,412,80,SLATE)
		dot(Vector2(x+20,t+107),6,MINT if c.online else MUTED)
		txt(x+35,t+113,"Online" if c.online else "Offline",19,PAPER,true)
		txt(x+16,t+144,g.m.TITLES[g.m.model],17,MUTED)
		button(x+230,t+98,167,50,"Go offline" if c.online else "Go online","online",2 if not c.online else 3)
		if c.stage!="idle":
			txt(x,t+213,"Trip in progress",24,AMBER,true)
			txt(x,t+252,c.ride.name+"   /   "+str(c.ride.price)+" Cr",20)
			txt(x,t+292,g.objective()[0],20)
			button(x,t+340,412,63,"Resume trip","close",2)
			button(x,t+415,412,57,"End trip without pay","abandon",0)
		elif not c.online:
			txt(x,t+237,"Ready when you are.",25,AMBER,true)
			txt(x,t+282,"Go online to see offers, negotiate",20)
			txt(x,t+311,"a fare and pick up a passenger.",20)
			txt(x,t+368,"CAR SERVICES    /    GPS",16,MINT,true)
			button(x,t+389,412,64,"Gul Garage    •    Repair & switch","garage_nav",2,19)
			button(x,t+466,412,64,"Clifton showroom    •    Buy a car","shop_nav",1,19)
			txt(x,t+569,"Park in the marked bay to meet the staff.",17,MUTED)
		else:
			txt(x,t+196,"NEARBY REQUESTS",15,MUTED,true)
			button(x+293,t+170,119,33,"Refresh","refresh",3,16)
			var row=t+209
			var index=0
			for job in c.offers():
				var id="select"+str(index)
				panel(x,row,412,88,SLATE if hover!=id else Color("3a5658"))
				txt(x+13,row+28,(job.name+"   /   "+job.kind if job.seats==1 else "Ali family   •   %d riders"%job.seats),18,AMBER if job.kind=="Wedding" else PAPER,true)
				txt(x+273,row+28,str(job.price)+" Cr  ›",18,MINT,true,123,HORIZONTAL_ALIGNMENT_RIGHT)
				txt(x+13,row+63,c.NAMES[job.from]+"  to  "+c.NAMES[job.to],17,PAPER,false,314)
				var trip_m=g.map.metres(c.STOPS[job.from],c.STOPS[job.to])
				txt(x+325,row+63,str(trip_m)+" m",16,MUTED,true,72,HORIZONTAL_ALIGNMENT_RIGHT)
				buttons.append([Rect2(x,row,412,88),id])
				row+=95
				index+=1
		button(x,t+602,195,47,"Wallet   "+str(c.credits),"wallet",3,17)
		button(x+207,t+602,205,47,"Map & GPS","map",3,17)
	elif g.page=="fare":
		var job=c.ride
		txt(x,t+117,job.name+"  /  "+job.kind,23,MINT,true)
		txt(x,t+175,"FROM    "+c.NAMES[job.from],20)
		txt(x,t+215,"TO         "+c.NAMES[job.to],20)
		panel(x,t+249,412,115,SLATE)
		txt(x+17,t+283,"Passenger counteroffer" if job.rounds else "Passenger offer",18,MUTED)
		txt(x+17,t+339,str(job.price)+" Cr",36,PAPER,true)
		button(x,t+382,412,63,"Accept ride","accept",2,22)
		button(x,t+461,198,58,"Ask +50 Cr","ask50")
		button(x+212,t+461,200,58,"Ask +100 Cr","ask100")
		button(x,t+541,412,51,"Decline","decline",3)
		var trip_m=g.map.metres(c.STOPS[job.from],c.STOPS[job.to])
		txt(x,t+630,"%d rider%s   •   %d m by road"%[job.seats,"s" if job.seats>1 else "",trip_m],18,MUTED)
	else:
		txt(x,t+137,str(c.credits)+" Cr",42,AMBER,true)
		txt(x,t+187,str(c.rides)+" rides completed",22)
		txt(x,t+240,"RECENT TRANSACTIONS",16,MUTED,true)
		for i in range(mini(6,c.ledger.size())):
			var r=c.ledger[-1-i]
			txt(x,t+279+i*44,r.label,19)
			txt(x+248,t+279+i*44,"%+d Cr"%int(r.amount),19,MINT if r.amount>0 else RED,true,154,HORIZONTAL_ALIGNMENT_RIGHT)
		button(x,t+531,412,50,"Find showroom","shop_nav",1)
		button(x,t+595,412,50,"Find my garage","garage_nav",0)

func layouts(x,y,parked,van,route,title):
	panel(x,y,263,167,SLATE,12)
	txt(x+12,y+22,title,15,PAPER,true)
	var center=Vector2(x+131,y+94)
	var offset=Vector2(0,-165)
	draw_line(center+Vector2(-19,-56),center+Vector2(19,-56),AMBER,5)
	for pos in [parked,van]:
		if not pos.is_empty():
			var pts=PackedVector2Array()
			for point in pos:
				pts.append(center+(point-offset)*4.5)
			draw_colored_polygon(pts,AMBER if pos==parked else PAPER)
	for point in route:
		dot(center+(point-offset)*4.5,2,MINT)

func service_panel(c,page):
	var shop=page=="shop"
	var x=62.
	var y=H*.5-285.
	var w=505.
	var right=W*.745
	var svc=g.services
	var accent=AMBER if shop else MINT
	var id=g.exhibit
	panel(x-29,y-29,w+58,625,CARD,27)
	txt(x,y+10,"CLIFTON    /    SHOWROOM" if shop else "GUL    /    WORKSHOP",16,accent,true)
	txt(x,y+53,"Clifton Cars" if shop else "Gul Garage",34,PAPER,true)
	button(x+w-49,y-4,49,49,"×","close",0,25)
	panel(x,y+76,w,105,SLATE,16)
	panel(x+14,y+92,4,72,accent,2)
	txt(x+32,y+109,svc.NAMES[svc.speaker],18,accent,true)
	var fs=20
	while fs>14 and font.get_string_size(svc.line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w-45:
		fs-=1
	txt(x+32,y+148,svc.line,fs,PAPER,false,w-44)
	panel(right-207,y-4,414,76,CARD,17)
	txt(right-207,y+26,g.m.TITLES[id],24,PAPER,true,414,HORIZONTAL_ALIGNMENT_CENTER)
	txt(right-207,y+54,"%.2f m   /   %d kg   /   %s"%[g.m.SIZE[id].y,g.m.MASS[id],"Comfort" if id==1 else "City"],16,accent,true,414,HORIZONTAL_ALIGNMENT_CENTER)
	button(right-183,y+476,63,52,"‹","turn_left",4,27)
	button(right+120,y+476,63,52,"›","turn_right",4,27)
	if shop:
		button(right-105,y+476,210,52,"Compare hatch" if id else "Compare sedan","compare",0,17)
		txt(x,y+223,"Touring sedan",23,PAPER,true)
		txt(x,y+223,"Owned" if c.owns_sedan else "1,050 Cr",22,AMBER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
		txt(x,y+258,"Stronger brakes and quicker acceleration.",18,PAPER)
		txt(x,y+286,"Unlocks higher-paying Comfort requests.",18,MUTED)
		button(x,y+310,245,48,"Ask about Comfort","specs",0,17)
		button(x+258,y+310,247,48,"Ask about price","price",0,17)
		var balance="Wallet   %d Cr"%c.credits
		if not c.owns_sedan and c.credits<c.PRICE:
			balance+="     /     %d Cr left to earn"%(c.PRICE-c.credits)
		txt(x,y+401,balance,19,MINT,true)
		if c.owns_sedan:
			button(x,y+424,w,59,"Drive to garage to switch","garage_nav",2)
		elif id==0:
			button(x,y+424,w,59,"View touring sedan","compare",1)
		else:
			button(x,y+424,w,59,"Buy touring sedan    •    1,050 Cr","buy",1)
		button(x,y+499,w,52,"Back to the street","close",0,18)
	else:
		var health=g.m.condition_percent()
		txt(x,y+223,g.m.TITLES[id],23,PAPER,true)
		txt(x,y+223,"%d%% condition"%health,20,MINT if health==100 else AMBER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
		panel(x,y+243,w,8,SLATE,4)
		panel(x,y+243,maxf(1,w*health/100.),8,MINT if health==100 else AMBER,4)
		var damage=[]
		for k in range(4):
			if g.m.damage[k]>0:
				damage.append(["Front","Right","Rear","Left"][k])
		txt(x,y+285,"No panel damage" if damage.is_empty() else "Damage    /    "+"  •  ".join(damage),17,MUTED)
		button(x,y+308,w,46,"Ask about the inspection","diagnose",0,18)
		txt(x,y+397,"MY CARS",16,MINT,true)
		txt(x,y+397,"Wallet   %d Cr"%c.credits,17,PAPER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
		button(x,y+412,243,57,"Hatch  •  Active" if c.active==0 else "Drive hatch","hatch",2 if c.active==0 else 0,17)
		var label="Visit showroom" if not c.owns_sedan else ("Sedan  •  Active" if c.active==1 else "Drive sedan")
		button(x+255,y+412,250,57,label,"sedan" if c.owns_sedan else "shop_nav",2 if c.active==1 else 0,17)
		button(x,y+495,266,56,"Repair car    •    Free" if health<100 else "No repairs needed","repair" if health<100 else "diagnose",1 if health<100 else 3,18)
		button(x+278,y+495,227,56,"Back on foot","close",0,18)

func modal(c):
	var x=W/2-277
	var y=H/2-285
	var page=g.page
	if page=="inspect":
		var center=W*.755
		var id=g.m.model
		panel(42,y-10,530,580,CARD,22)
		txt(74,y+44,g.m.TITLES[id],32,PAPER,true)
		txt(74,y+92,"Condition   %d%%"%g.m.condition_percent(),22,AMBER,true)
		for k in range(4):
			var row=y+155+57*k
			var amount=g.m.damage[k]
			txt(74,row,["Front","Right side","Rear","Left side"][k],19,PAPER,true)
			panel(220,row-13,188,9,SLATE,4)
			panel(220,row-13,maxf(2.,1.88*(100-amount)),9,RED if amount>35 else AMBER if amount else MINT,4)
			txt(426,row,"Intact" if amount==0 else "Damaged",17,AMBER if amount else MINT,true)
		txt(74,y+386,"Engine power   %d%%"%roundi(g.m.power()*100),20,MINT,true)
		var hint="Retry the van to replace it." if id==2 else ("Practice only. Your cars are safe." if g.practice else "Free repairs at Gul garage when off duty.")
		txt(74,y+429,hint,18,MUTED)
		if c.stage=="idle" and not g.practice:
			button(74,y+476,222,57,"Garage & repairs","garage_nav",2,18)
			button(308,y+476,228,57,"Back to street","close",0,18)
		else:
			button(74,y+476,462,57,"Back to the street","close",1)
		button(center-124,y+492,106,57,"<","turn_left",4,24)
		button(center+18,y+492,106,57,">","turn_right",4,24)
		return
	if page=="blocked":
		x=50
	if page in ["shop","garage"]:
		service_panel(c,page)
		return
	var names={"pause":"Paused","settings":"Settings","help":"How to play","handoff":"Pass the controls","shop":"Clifton cars","garage":"Gul garage","result":"Ride complete","blocked":"Check the clearance","abandon":"Leave this booking?"}
	panel(x-32,y-24,618,615,CARD,29)
	txt(x,y+39,names.get(page,"Mind The Van"),36,PAPER,true)
	if page not in ["result","handoff","blocked"]:
		button(x+497,y-1,54,49,"×","close",0,25)
	if page=="pause":
		var list=[["Resume","close"],["How to play","help"],["Settings","settings"],["Return to last clear spot","recover"]]
		if c.stage in ["van","doors","trolley"]:
			list.append(["Retry van","retry"])
			list.append(["Move the first car","repark"])
		list.append(["Main menu","menu"])
		for i in range(list.size()):
			button(x,y+75+i*68,553,56,list[i][0],list[i][1],1 if i==0 else 0)
	elif page=="help":
		var lines=["W / ↑    Accelerate      S / ↓    Brake","A D / ← →    Steer      Space    Handbrake","R    Reverse / drive when stopped","P    Phone      M    Map      C    Camera","X    Exit     E    Interact / enter     Esc    Pause","On foot    WASD to walk, drag to look","Go online to choose a fare. Follow the mint","line and stop inside the gold pickup marker.","B   •   Showroom GPS, sedan 1,050 Cr","G    Park, exit, take your keys to Ustad","At the marquee, leave room for both rear","doors and the trolley. Retry via Pause."]
		for i in range(lines.size()):
			txt(x,y+97+34*i,lines[i],20,MINT if i<5 else PAPER)
		button(x,y+511,553,53,"Got it","close",1)
	elif page=="settings":
		var settings=c.options
		var j=0
		for key in ["sound","assist","touch","motion","quality","night"]:
			var value=["Eco","Balanced","High"][settings.quality] if key=="quality" else ("On" if settings[key] else "Off")
			button(x,y+78+j*69,553,56,{"sound":"Sound","assist":"Parking guides","touch":"Show touch controls","motion":"Camera smoothing","quality":"Graphics","night":"Night lighting"}[key]+"     /     "+value,"set_"+key)
			j+=1
		button(x,y+504,553,57,"Save settings","close",1)
	elif page=="handoff":
		txt(x,y+102,"Photographer's turn",26,MINT,true)
		txt(x,y+154,"That first car stays exactly where you left it.",21)
		txt(x,y+192,"Bring the van into the courtyard. Leave 2.3 m",21)
		txt(x,y+230,"at the back for both doors and the equipment.",21)
		txt(x,y+295,"Park, then press E to open the doors.",21,AMBER)
		txt(x,y+335,"Play solo or hand over to a friend.",21)
		button(x,y+411,553,66,"Drive the van","retry",1)
		button(x,y+492,553,54,"Reposition first car","repark")
	elif page=="blocked":
		txt(x,y+103,g.blocker,25,RED,true)
		txt(x,y+153,"Leave room behind the doors for the trolley.",20)
		txt(x,y+188,"Adjust your angle or move the first car.",20)
		button(x,y+258,553,64,"Adjust van","close",1)
		button(x,y+339,553,64,"Retry van approach","retry")
		button(x,y+420,553,64,"Move first car","repark")
	elif page=="abandon":
		txt(x,y+140,"This unfinished trip will earn no credits.",22)
		button(x,y+255,553,64,"Return to trip","close",2)
		button(x,y+345,553,64,"Leave booking","end")
	elif page=="result":
		var pay=c.ledger.back()
		var wedding=c.ride.kind=="Wedding"
		txt(x,y+95,"Equipment delivered" if wedding else c.ride.name+" reached "+c.NAMES[c.ride.to],23,MINT,true)
		txt(x,y+143,"Practice   /   Career wallet unchanged" if g.practice else "Fare %d     +     Safe driving %d     =     %d Cr"%[pay.fare,pay.bonus,pay.amount],21,AMBER,true)
		if wedding:
			layouts(x,y+172,g.before_car,g.before_van,[],"FIRST ATTEMPT")
			layouts(x+288,y+172,g.parked,g.m.footprint(),g.trail,"DELIVERY")
			txt(x,y+373,"Gold car   /   Ivory van   /   Mint trolley path    •    %.1f m"%((g.trail.size()-1)*0.5),17,MUTED)
			txt(x,y+412,"Earlier   •   "+g.first_issue if g.first_issue!="" else "The doors and trolley had a clear path.",18)
			button(x,y+446,256,55,"Swap roles","practice")
			button(x+270,y+446,283,55,"Replay wedding","practice")
		else:
			txt(x,y+221,"Wallet   /   "+str(c.credits)+" Cr",29,PAPER,true)
			if not c.owns_sedan:
				txt(x,y+281,str(maxi(0,c.PRICE-c.credits))+" Cr to unlock the touring sedan",20)
				button(x,y+382,553,62,"Navigate to dealership","deal_after",2)
		button(x,y+511,553,55,"Continue career","finish",1)
