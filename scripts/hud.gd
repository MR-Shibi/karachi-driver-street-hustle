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

var boxes={}
# HUD labels repeat for hundreds of frames. Bound the cache so a long drive
# with changing distances and passenger names cannot grow it indefinitely.
var widths={}
func text_width(face,s,sz):
	var key=[face,sz,s]
	if widths.has(key):
		return widths[key]
	if widths.size()>=320:
		widths.clear()
	var value=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
	widths[key]=value
	return value

func panel(x,y,w,h,color,r=14):
	var key=[color,r]
	var shape=boxes.get(key)
	if not shape:
		shape=StyleBoxFlat.new()
		shape.bg_color=color
		shape.set_corner_radius_all(r)
		shape.corner_detail=6
		if boxes.size()<128:
			boxes[key]=shape
	draw_style_box(shape,Rect2(x,y,w,h))

func txt(x,y,s,sz=20,col=PAPER,heavy=false,limit=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
	var face=bold if heavy else font
	# Keep long driver names and dialogue inside their panels.
	if limit>0 and str(s).length()>=12:
		var width=text_width(face,str(s),sz)
		if width>limit:
			sz=maxi(12,floori(sz*limit/width))
	draw_string(face,Vector2(x,y),str(s),align,limit,sz,col)

const SHORTCUTS=[" E"," Space"," Esc"," M"," G"," B"," Y"," N"," L"," Q"]
func touch_label(label):
	if "   " in label:
		for key in SHORTCUTS:
			if label.ends_with("  "+key):
				return label.trim_suffix(key).strip_edges()
	return label

func button(x,y,w,h,s,action,style=0,sz=19):
	if g.touch():
		s=touch_label(s)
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

# Each pointer owns its held control. Sliding can correct steering, brake,
# accelerate or release without requiring another tap. Never trigger a menu by drag.
const DRIVING=["left","right","gas","brake","hand"]
func slide(id,at):
	var current=held.get(id)
	if current in ["wheel","walk"]:
		g.controls.drag(self,current,(at-origin)/scale_ui)
		return
	if current not in DRIVING and current!="released":
		return
	var next=hit(at)
	if next in DRIVING:
		held[id]=next
	else:
		held[id]="released"

func _input(ev):
	if ev is InputEventMouseMotion:
		hover=hit(ev.position)
		if ev.device!=-1:
			if held.get(-2)=="":
				pan_view(ev.relative)
			elif held.has(-2):
				slide(-2,ev.position)
	elif ev is InputEventScreenDrag:
		if held.get(ev.index)=="":
			pan_view(ev.relative)
		else:
			slide(ev.index,ev.position)
	elif ev is InputEventMouseButton or ev is InputEventScreenTouch:
		if ev is InputEventMouseButton and (ev.button_index!=MOUSE_BUTTON_LEFT or ev.device==-1):
			return
		var index=ev.index if ev is InputEventScreenTouch else -2
		if ev.pressed and not ev.canceled:
			if g.nav.tap(g,(ev.position-origin)/scale_ui):
				held[index]="map_pin"
				return
			var act=hit(ev.position)
			if act in ["wheel","walk"]:
				if not pressed(act):
					held[index]=act
					g.controls.grab(self,act,(ev.position-origin)/scale_ui)
				return
			held[index]=act
			if act!="" and act not in DRIVING:
				g.action(act)
		else:
			held.erase(index)

func pan_view(delta):
	if g.page=="" and g.touch() and g.camera_mode==0:
		g.controls.glance=clampf(g.controls.glance-delta.x/scale_ui*.006,-PI,PI)
		return
	if g.page=="chapter" and not g.nav.open_foot and not g.chapter.paused and g.chapter.step in ["stairs","street","yard"]:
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
		var at=(g.camera.unproject_position(point)-origin)/scale_ui
		nearby=Rect2(6,120,W-12,H-268).has_point(at)
		if nearby:
			projected=at
	var w=text_width(bold,talk.line,21)+42
	var x=clampf(projected.x-w*.5,245,W-w-242)
	var y=clampf(projected.y-67,134,H-288)
	var color=RED if talk.phrase in ["hit","ouch","pain"] or talk.phrase.begins_with("rider") else (AMBER if talk.argued else PAPER)
	panel(x+2,y+4,w,48,Color("0b141f98"),16)
	panel(x,y,w,48,color,16)
	txt(x,y+31,talk.line,21,OIL,true,w,HORIZONTAL_ALIGNMENT_CENTER)
	if nearby and absf(projected.x-(x+w*.5))<w*.5 and projected.y>y+50:
		var tip=clampf(projected.x,x+20,x+w-20)
		draw_colored_polygon(PackedVector2Array([Vector2(tip-11,y+47),Vector2(tip+11,y+47),Vector2(tip,y+60)]),color)

func _draw():
	if not g:
		return
	var area=Rect2(Vector2.ZERO,size)
	if OS.has_feature("android"):
		var safe=Rect2(DisplayServer.get_display_safe_area())
		var ratio=size/Vector2(get_window().size.max(Vector2i.ONE))
		var visible=area.intersection(Rect2(safe.position*ratio,safe.size*ratio))
		if visible.size.x>=size.x*.75 and visible.size.y>=size.y*.75:
			area=visible
	origin=area.position
	scale_ui=minf(area.size.x/1280,area.size.y/720)
	if scale_ui<=0:
		return
	W=area.size.x/scale_ui
	H=area.size.y/scale_ui
	draw_set_transform(origin,0,Vector2.ONE*scale_ui)
	buttons.clear()
	if g.page=="licence":
		g.licence.draw(self)
		return
	if g.page=="school":
		g.school.draw(self)
		return
	if g.page=="chapter":
		g.chapter.draw(self)
		return
	var c=g.c
	if g.page=="friends":
		g.convoy.lobby(self)
		return
	if g.page=="menu":
		menu()
	elif g.convoy.active:
		g.convoy.drive(self)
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
		var tw=mini(1030,int(text_width(font,g.note,21)+68))
		var y=H-163 if g.page=="" else 5
		panel((W-tw)/2,y,tw,49,OIL,22)
		txt((W-tw)/2,y+31,g.note,20,AMBER,false,tw,HORIZONTAL_ALIGNMENT_CENTER)
	if c.issue!="":
		txt(10,H-6,c.issue,15,RED,true)

var wordmark=FontVariation.new()

func title_line(x,y,label,colour,width):
	if not wordmark.base_font:
		wordmark.base_font=font
		wordmark.variation_embolden=1.28
	var stretch=width/text_width(wordmark,label,88)
	var matrix=Transform2D(Vector2(stretch,0),Vector2(-.155,1),Vector2(x,y))
	draw_set_transform_matrix(matrix.scaled(Vector2.ONE*scale_ui).translated(origin))
	draw_string(wordmark,Vector2(0,4),label,HORIZONTAL_ALIGNMENT_LEFT,-1,88,Color("040e18"))
	draw_string(wordmark,Vector2.ZERO,label,HORIZONTAL_ALIGNMENT_LEFT,-1,88,colour)
	draw_set_transform(origin,0,Vector2.ONE*scale_ui)

func band(x,y,w,h,shade):
	var v=Vector2(x,y)
	var d=Vector2(-h*.32,h)
	draw_colored_polygon(PackedVector2Array([v,v+Vector2(w,0),v+d+Vector2(w,0),v+d]),shade)

func menu_link(x,y,w,label,action,primary=false):
	if g.touch():
		label=touch_label(label)
	var h=68 if primary else 51
	var active=hover==action or held.values().has(action)
	var tint=Color("ffb526") if primary else Color("152d39")
	panel(x,y,w,h,tint.lightened(.15) if active else tint,9)
	var p=Vector2(x+29,y+h*.5)
	if primary:
		band(x+w-71,y+17,5,34,Color("d89123"))
		band(x+w-61,y+17,5,34,Color("d89123"))
		var tip=Vector2(x+w-24,y+34)
		draw_polyline(PackedVector2Array([tip+Vector2(-11,-11),tip,tip+Vector2(-11,11)]),OIL,4,true)
		txt(x+23,y+43,label,25,OIL,true,w-105)
	else:
		match action:
			"settings":
				for i in 3:
					var at=p+Vector2(0,i*7-7)
					draw_line(at-Vector2(10,0),at+Vector2(10,0),MINT,1.8,true)
					dot(at+Vector2([-4,4,-2][i],0),3.1,MINT)
			"help":
				draw_circle(p,10,MINT,false,2,true)
				txt(p.x-5,p.y+6,"?",16,MINT,true)
			"licence":
				draw_rect(Rect2(p-Vector2(12,8),Vector2(24,16)),MINT,false,1.7,true)
				dot(p-Vector2(5,0),3.5,MINT)
				for i in [-2,2]:
					draw_line(p+Vector2(1,i),p+Vector2(8,i),MINT,1.6,true)
			"school":
				draw_circle(p,10,MINT,false,2,true)
				draw_line(p-Vector2(10,2),p+Vector2(10,-2),MINT,2,true)
				draw_line(p,p+Vector2(0,10),MINT,2,true)
				dot(p,3,MINT)
			_:
				draw_colored_polygon(PackedVector2Array([p+Vector2(-6,9),p+Vector2(8,0),p+Vector2(-6,-9)]),MINT)
		txt(x+51,y+32,label,18,PAPER,true,w-59)
	buttons.append([Rect2(x,y,w,h),action])

func menu():
	# Two vertex gradients leave the live 3D scene clear on the right.
	var edge=Color("071824")
	var veil=Color("07182400")
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(930,0),Vector2(777,H),Vector2(0,H)]),PackedColorArray([edge,veil,veil,edge]))
	draw_polygon(PackedVector2Array([Vector2.ZERO,Vector2(408,0),Vector2(818,0),Vector2(665,H),Vector2(255,H),Vector2(0,H)]),PackedColorArray([edge,edge,veil,veil,edge,edge]))
	var top=H/2-360
	draw_texture_rect(preload("res://assets/mark.svg"),Rect2(55,top+42,66,66),false)
	draw_line(Vector2(141,top+57),Vector2(141,top+93),Color("38525d"),1.5)
	txt(162,top+81,"D R I V E R    C A R E E R",16,MINT,true)
	title_line(49,top+206,"KARACHI DRIVER",PAPER,562.)
	title_line(48,top+289,"STREET HUSTLE",Color("ffb526"),537.)
	for i in 3:
		band(63+i*15,top+315,10,11,[MINT,Color("39847f"),Color("24505a")][i])
	draw_line(Vector2(114,top+320),Vector2(574,top+320),Color("ffffff35"),1)
	txt(57,top+366,"Drive the city. Name your fare.",24,PAPER,true)
	var count=g.home.lessons
	var seen=g.home.intro_seen
	var licensed=g.home.licensed()
	if licensed:
		txt(57,top+423,"Welcome back, "+g.home.display_name() if seen else "Your first set of keys is waiting at home.",19,MINT,false,527)
		menu_link(57,top+450,353,"Continue career" if seen else "Start at home","career" if seen else "chapter",true)
		menu_link(420,top+459,199,"Replay opening" if seen else "Quick drive   Q","chapter" if seen else "career")
		menu_link(420,top+536,199,"Driving school","school")
		menu_link(57,top+601,353,"Licence    /    "+g.home.display_name(),"licence")
		if not OS.has_feature("web"):
			button(420,top+601,199,51,"Drive with friends","friends",2,17)
	else:
		txt(57,top+409,"DRIVING SCHOOL",15,MINT,true)
		txt(391,top+409,"%d / 6 lessons passed"%count,15,PAPER,false,196,HORIZONTAL_ALIGNMENT_RIGHT)
		for i in 6:
			panel(57+i*89,top+423,83,5,MINT if i<count else Color("37505b"),2)
		var next="Get your licence" if count==6 else ("Start driving school" if count==0 else "Resume lesson "+str(count+1))
		menu_link(57,top+450,528,next,"school",true)
		txt(57,top+627,"Earn your licence to unlock fares and drives with friends." if g.mobile else "Earn your licence to unlock free driving and fares.",17,MUTED)
	var width=171 if licensed else 258
	menu_link(57,top+536,width,"How to play","help")
	menu_link(69+width,top+536,width,"Settings","settings")
	var pin=Vector2(W-258,H-55)
	panel(W-286,H-85,246,58,Color("081b27ef"),10)
	draw_circle(pin-Vector2(0,4),8,AMBER,false,2.5,true)
	dot(pin-Vector2(0,4),2.7,AMBER)
	draw_polyline(PackedVector2Array([pin+Vector2(-6,1),pin+Vector2(0,10),pin+Vector2(6,1)]),AMBER,2.5,true)
	txt(W-236,H-59,"Shah Latif Town",17,PAPER,true)
	txt(W-236,H-39,"KARACHI, PK",13,MUTED,true)
	txt(W-119,H-39,"v"+str(ProjectSettings.get_setting("application/config/version")),13,MUTED,false,64,HORIZONTAL_ALIGNMENT_RIGHT)

func mini_map(x,y,extent,zoom,focus,c):
	if extent<350 and not g.convoy.active:
		buttons.append([Rect2(x,y,extent,extent),"map"])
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
	for circle in g.map.CIRCLES:
		var spot=center+(circle-focus)*zoom
		if bounds.has_point(spot):
			dot(spot,maxf(3.,g.map.ISLAND*zoom),AMBER)
	var foot=g.nav.on_foot(g)
	var last=center+((g.chapter.walk.p if foot else g.m.pos)-focus)*zoom
	for p in (g.nav.foot_path(g) if foot else g.path):
		var spot=(p-focus)*zoom+center
		draw_line(last.clamp(bounds.position,end),spot.clamp(bounds.position,end),MINT,5,true)
		last=spot
	if extent>350:
		for circle in g.map.CIRCLES:
			var screen=center+(circle-focus)*zoom
			if bounds.has_point(screen):
				draw_arc(screen,7,0.,TAU,20,MINT,2.,true)
				txt(screen.x-82,screen.y-19,g.map.CIRCLES[circle]+" Chowrangi",12,MINT,true,164,HORIZONTAL_ALIGNMENT_CENTER)
	for bay in g.map.bays:
		if g.convoy.active:
			break
		var symbol=center+(bay[0]-focus)*zoom
		if bounds.has_point(symbol):
			panel(symbol.x-8,symbol.y-9,16,18,Color("1566c6"),4)
			txt(symbol.x-8,symbol.y+5,"P",13,PAPER,true,16,HORIZONTAL_ALIGNMENT_CENTER)
	for i in range(c.STOPS.size()):
		var point=(c.STOPS[i]-focus)*zoom+center
		if bounds.has_point(point):
			var sel=g.goal==i
			if sel:
				dot(point,5,AMBER)
			if extent>350:
				var dx=[17,-55,14,-87,-93,-55,8,4,-94,4,-65,14,-64][i]
				txt(clampf(point.x+dx,x+2,end.x-104),point.y+(35 if i==0 else (23 if i in [2,5,9] else -12)),c.NAMES[i],14,AMBER if sel else PAPER,true)
	if g.goal>=0 and not foot:
		dot(last.clamp(bounds.position,end),8,AMBER)
	if g.nav.pin.is_finite():
		var point=center+(g.nav.pin-focus)*zoom
		g.nav.marker(self,point.clamp(bounds.position+Vector2(6,16),end-Vector2(6,0)))
	var p=center+(g.m.pos-focus)*zoom
	if foot:
		var here=center+(g.chapter.walk.p-focus)*zoom
		var icon=p.clamp(bounds.position+Vector2.ONE*7,end-Vector2.ONE*7)
		if icon.distance_to(here)<23.:
			var offset=(icon-here).normalized() if icon!=here else Vector2.RIGHT
			icon=here+offset*24.
			draw_line(here,icon,AMBER,2.)
		g.nav.car_icon(self,icon)
		p=here
	var angle=g.chapter.walk.yaw if foot else g.m.yaw
	var f=Vector2.UP.rotated(angle)
	var r=Vector2.RIGHT.rotated(angle)
	draw_colored_polygon(PackedVector2Array([p+f*14,p-f*10+r*10,p-f*6,p-f*10-r*10]),PAPER)
	txt(x+12,y+23,"N",15,MINT,true)

func guides():
	if not g.home.options.assist:
		return
	var m=g.m
	if absf(m.speed)>4.5 or (g.camera_mode not in [2,3] and m.gear>0):
		return
	var direction=-1 if g.camera_mode==3 else m.gear
	var size_m=m.SIZE[m.model]
	var f=Vector2.UP.rotated(m.yaw)
	var axle=m.pos-f*(m.BASE[m.model]*0.5)
	var yaw=m.yaw
	var step=direction*0.25
	var turn=tan(m.steer)*step/m.BASE[m.model]
	var extras=g.traffic.physical_boxes(m.pos,13.)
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
				pair.append((g.camera.unproject_position(world_point)-origin)/scale_ui)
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
		var hint="Hold S to reverse" if g.m.gear>0 else "Hold W to drive"
		if g.touch():
			hint="Hold Brake to reverse" if g.m.gear>0 else "Hold Go to drive"
		txt(W/2-180,H-125,g.impact_text+"  •  "+hint,18,RED,true,360,HORIZONTAL_ALIGNMENT_CENTER)
	var touch=g.touch()
	var obj=g.objective()
	if touch:
		obj[1]=obj[1].replace("Press E","Tap the action").replace("press E","tap the action").replace("M   •   ","Map   •   ").replace("P   •   ","Phone   •   ")
	panel(26,23,545,95,CARD,16)
	panel(40,38,6,64,AMBER,3)
	txt(60,57,obj[0],23,PAPER,true,501)
	txt(60,92,obj[1],18,MUTED,false,503)
	var available=g.can_phone()
	button(W-197,24,105,56,"Phone" if available else "Pull over","phone",1 if available else 3,17)
	button(W-82,24,58,56,"II","pause",4,22)
	panel(W-452,24,245,56,CARD)
	txt(W-435,49 if c.debt else 59,str(c.credits)+" Cr",20,AMBER,true,112)
	if c.debt:
		txt(W-435,69,"Udhar %d Cr"%c.debt,14,PAPER,true,128)
	txt(W-320,58,"ONLINE" if c.online else "OFFLINE",16,MINT if c.online else MUTED,true)
	mini_map(W-216,103,186,1.35,g.m.pos,c)
	button(W-218,306,191,42,"Map" if touch else "Map   M","map",4,17)
	if c.stage=="idle":
		for k in range(2):
			var idx=k*2
			var near=g.services.present(g,idx)
			var hint=("Parked" if k==0 else "Enter") if near else "%d m"%roundi(g.m.pos.distance_to(c.STOPS[idx]))
			var by=361+k*62
			var shade=MINT if k==0 else AMBER
			button(W-218,by,191,54,"","garage_nav" if k==0 else "shop_nav",4)
			var title="Garage" if k==0 else "Showroom"
			txt(W-205,by+23,title+("" if touch else ("   G" if k==0 else "   B")),17,shade,true)
			txt(W-205,by+43,"Inspection" if k==0 else "Buy cars",14,PAPER)
			txt(W-101,by+43,hint,14,shade,true,62,HORIZONTAL_ALIGNMENT_RIGHT)
	var y=H-116 if not touch else 148
	panel(25,y,210,88,CARD,18)
	var velocity=g.m.rpm/350.
	for step in 18:
		panel(41+10*step,y+74,8,4,(MINT if step<14 else AMBER) if velocity>step*.93 else SLATE,2)
	if c.lessons<6:
		panel(248,y,44,44,PAPER,9)
		txt(248,y+32,"L",30,Color("cd2635"),true,44,HORIZONTAL_ALIGNMENT_CENTER)
		buttons.append([Rect2(248,y,44,44),"school"])
		if not touch:
			txt(248,y+68,"%d / 6"%c.lessons,15,PAPER,true,44,HORIZONTAL_ALIGNMENT_CENTER)
	txt(41,y+21,"%d RPM"%roundi(g.m.rpm),14,MUTED,true)
	txt(40,y+61,"%02d"%roundi(absf(g.m.speed)*3.6),38,PAPER,true)
	txt(115,y+58,"km/h",16,MUTED)
	panel(168,y+13,53,52,SLATE,12)
	txt(168,y+47,"D%d"%(1+g.m.ratio_index) if g.m.gear==1 else "R",22,MINT,true,53,HORIZONTAL_ALIGNMENT_CENTER)
	var controls=455 if touch else y-257
	button(25,controls,98,46,"Horn" if touch else "Horn  K","horn",4,16)
	button(130,controls,105,46,"Lights" if touch else "Lights  J","lights",2 if g.m.headlights(g.world.night) else 4,16)
	button(25,y-57 if not touch else y+100,210,47,["Chase","Cockpit","Overhead","Rear"][g.camera_mode]+("" if touch else "    C"),"camera",4,17)
	if g.m.condition_percent()<100:
		var health=g.m.condition_percent()
		var by=312 if touch else y-141
		var tint=AMBER if health>50 else RED
		panel(25,by,210,75,CARD,13)
		buttons.append([Rect2(25,by,210,75),"inspect"])
		txt(41,by+63,"Inspect   ›" if touch else "Inspect   I   ›",16,PAPER,true)
		txt(41,by+25,"Condition   %d%%"%health,17,tint,true)
		panel(41,by+34,178,6,SLATE,3)
		if health>0:
			panel(41,by+34,1.78*health,6,tint,3)
	if c.stage in ["idle","drive","pickup"]:
		button(25,399 if touch else y-201,210,50,"Exit car" if touch else "Exit car    X","exit_car",4,18)
	if g.walking>0. and g.party.count>1:
		txt(260,H-127,"Family    •    %d / %d seated"%[int(g.m.load_kg/68),g.party.count],19,MINT,true)
	var act=g.context()
	if absf(g.m.slip)>.07:
		panel(W/2-79,H-81,158,48,OIL,22)
		txt(W/2-79,H-49,"DRIFT    %d°"%roundi(rad_to_deg(absf(g.m.slip))),22,AMBER,true,158,HORIZONTAL_ALIGNMENT_CENTER)
	elif act!="":
		button(W/2-185,H-98,370,58,act+("" if touch else "   E"),"use",1,22)
	elif not touch:
		panel(W/2-332,H-77,664,48,Color("101f29e9"),24)
		txt(W/2-332,H-46,"W  Drive    ·    S  Brake / reverse    ·    Space + steer  Drift    ·    P  Phone",16,PAPER,true,664,HORIZONTAL_ALIGNMENT_CENTER)
	if touch:
		pedals()

func pedals():
	var pilot=g.school.motor if g.page=="school" else (g.yard.pilot if g.page=="chapter" else g.m)
	button(W-427,H-143,124,115,"Drift" if pilot.speed>7. and absf(pilot.steer)>.01 else "Stop","hand",0,22)
	g.controls.draw(self)
	button(W-287,H-143,117,115,"Brake","brake",4,21)
	txt(W-287,H-51,"+ Reverse",14,AMBER,true,117,HORIZONTAL_ALIGNMENT_CENTER)
	button(W-154,H-165,129,137,"Go","gas",2,25)

func phone(c):
	if g.page=="map":
		g.nav.draw_map(self)
		return
	var w=462
	var left=(W-w)/2
	var t=(H-670)/2
	var x=left+25
	panel(left-5,t-5,w+10,680,Color("859796"),39)
	panel(left,t,w,670,OIL,36)
	panel(left+w/2-42,t+11,84,8,SLATE,4)
	txt(x,t+58,{"phone":c.display_name(),"fare":"Ride offer","wallet":"Wallet","map":"City map"}[g.page],27,PAPER,true,340)
	button(left+w-80,t+26,55,44,"×","close",0,28)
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
		elif c.celebrate>0:
			txt(x,t+239,"Your new car is home",24,AMBER,true)
			txt(x,t+284,"Park inside to collect it before your next ride.",17,PAPER)
			button(x,t+323,412,64,"Navigate home","home_nav",2,19)
		elif not c.online:
			panel(x,t+179,412,156,DARK,16)
			txt(x+18,t+214,"DRIVING SCHOOL    /    USTAD SALEEM",15,MINT,true)
			txt(x+18,t+251,"6 of 6 lessons passed",20,PAPER,true)
			button(x+18,t+270,376,49,"View driver licence","licence",2,18)
			txt(x,t+368,"CAR SERVICES    /    GPS",16,MINT,true)
			button(x,t+389,412,64,"Gul Garage    •    Inspection & repair","garage_nav",2,19)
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
				txt(x+13,row+28,(job.name+"   /   "+job.kind if job.seats==1 else "Ali family   •   %d riders"%job.seats),18,AMBER if job.kind=="Family" else PAPER,true)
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
		txt(x+17,t+283,"Declined %d Cr   •   Try lower"%job.last if job.rounds else "Passenger offer",18,MUTED)
		txt(x+17,t+339,str(job.price)+" Cr",36,PAPER,true)
		txt(x,t+405,"Choose your fare   /   Cr",19,MINT,true)
		for i in 5:
			var amount=job.price+50*i
			var bx=x+i*83
			if amount<job.last:
				button(bx,t+432,78,70,str(amount),"ask"+str(i*50) if i else "accept",0 if i else 2,20)
			else:
				panel(bx,t+432,78,70,SLATE,12)
				txt(bx,t+475,str(amount),19,MUTED,true,78,HORIZONTAL_ALIGNMENT_CENTER)
				draw_line(Vector2(bx+13,t+467),Vector2(bx+65,t+467),RED,2.)
		button(x,t+541,412,51,"Decline","decline",3)
		var trip_m=g.map.metres(c.STOPS[job.from],c.STOPS[job.to])
		txt(x,t+630,"%d rider%s   •   %d m by road"%[job.seats,"s" if job.seats>1 else "",trip_m],18,MUTED)
	else:
		txt(x,t+137,str(c.credits)+" Cr",42,AMBER,true)
		txt(x,t+187,"%d rides   •   Udhar %d Cr"%[c.rides,c.debt],22)
		txt(x,t+240,"RECENT TRANSACTIONS",16,MUTED,true)
		for i in range(mini(6,c.ledger.size())):
			var r=c.ledger[-1-i]
			txt(x,t+279+i*44,r.label,19)
			txt(x+248,t+279+i*44,"%+d Cr"%int(r.amount),19,MINT if r.amount>0 else RED,true,154,HORIZONTAL_ALIGNMENT_RIGHT)
		button(x,t+531,412,50,"Find showroom","shop_nav",1)
		button(x,t+595,412,50,"My cars at home","home_nav",0)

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
	txt(x+32,y+109,c.display_name() if svc.driver_reply else svc.NAMES[svc.speaker],18,accent,true)
	var fs=20
	while fs>14 and font.get_string_size(svc.line,HORIZONTAL_ALIGNMENT_LEFT,-1,fs).x>w-45:
		fs-=1
	txt(x+32,y+148,svc.line,fs,PAPER,false,w-44)
	panel(right-207,y-4,414,76,CARD,17)
	txt(right-207,y+26,g.m.TITLES[id],24,PAPER,true,414,HORIZONTAL_ALIGNMENT_CENTER)
	txt(right-207,y+54,"%.2f m   /   %d kg   /   %s"%[g.m.SIZE[id].y,g.m.MASS[id],c.CLASSES[id]],16,accent,true,414,HORIZONTAL_ALIGNMENT_CENTER)
	button(right-183,y+476,63,52,"‹","turn_left",4,27)
	button(right+120,y+476,63,52,"›","turn_right",4,27)
	if shop:
		button(right-105,y+476,210,52,"Compare hatch" if id else "Back to "+{1:"Touring",3:"Turbo",4:"GT"}[svc.comparison],"compare",0,17)
		for slot in 3:
			var choice=[1,3,4][slot]
			button(x+slot*171,y+196,163,44,["Touring","Sahil Turbo","Falcon GT"][slot],"show"+str(choice),2 if id==choice else 0,17)
		var cost=c.PRICES[id]
		var stats="%d km/h    •    %.1f s to 40    •    %.1f m/s² braking"%[roundi(g.m.SPEED[id]*3.6),g.m.time_to_forty(id),g.m.BRAKE[id]]
		txt(x,y+267,stats,17,PAPER,true,w)
		var offer=c.CLASSES[id]+" rides   /   "+str(c.PREMIUM[id])+" Cr base fare" if id else "Starter car   /   City rides"
		txt(x,y+293,offer,17,MUTED)
		button(x,y+310,245,48,"Ask about "+(c.CLASSES[id] if id else "Comfort"),"specs",0,17)
		button(x+258,y+310,247,48,"Ask about price","price",0,17)
		var balance="Wallet   %d Cr"%c.credits
		if not c.owns(id) and c.credits<cost:
			balance+="     /     %d Cr left to earn"%(cost-c.credits)
		txt(x,y+401,balance,19,MINT,true)
		if c.celebrate>0:
			button(x,y+424,w,59,"Return home for mithai   •   Set GPS","home_nav",2,19)
		elif c.owns(id):
			button(x,y+424,w,59,"Parked inside home   •   Set GPS","home_nav",2,19)
		else:
			button(x,y+424,w,59,"Buy "+g.m.TITLES[id]+"    •    %d Cr"%cost,"buy",1)
		button(x,y+499,w,52,"Walk back to my car" if c.celebrate>0 else "Back to showroom","close",0,18)
	else:
		if svc.debt_question:
			txt(x,y+239,"Pichla udhar",24,PAPER,true)
			txt(x,y+239,"%d Cr"%c.debt,25,AMBER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
			txt(x,y+286,"Wallet",19,MUTED)
			txt(x,y+286,"%d Cr"%c.credits,20,PAPER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
			panel(x,y+314,w,2,SLATE,1)
			var payment=mini(c.debt,c.credits)
			txt(x,y+362,"No credits yet. You can come back after a ride." if not payment else "Balance after payment    •    %d Cr"%(c.debt-payment),18,MUTED)
			if payment:
				button(x,y+404,w,62,"Pay Ustad    •    %d Cr"%payment,"pay_udhar",1,20)
			button(x,y+484,w,62,"Ustad, agli baar pakka","next_time",2,19)
			return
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
		var cost=c.quote()
		var due=maxi(0,cost-c.credits)
		txt(x,y+398,"Repair   %d Cr"%cost,21,MINT,true)
		txt(x,y+398,"Wallet   %d Cr"%c.credits,19,PAPER,true,w,HORIZONTAL_ALIGNMENT_RIGHT)
		txt(x,y+434,"Pay %d Cr now    /    Add %d Cr to udhar"%[cost-due,due],18,PAPER)
		txt(x,y+465,"Udhar   %d Cr   •   Settle with Ustad in person"%c.debt,17,MUTED)
		button(x,y+495,266,56,("Repair on udhar" if due else "Pay & repair") if cost else "No repairs needed","repair" if cost else "diagnose",1 if cost else 3,18)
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
		var hint="Gul repair estimate   •   %d Cr"%c.quote()
		txt(74,y+429,hint,18,MUTED)
		if c.stage=="idle":
			button(74,y+476,222,57,"Garage & repairs","garage_nav",2,18)
			button(308,y+476,228,57,"Back to street","close",0,18)
		else:
			button(74,y+476,462,57,"Back to the street","close",1)
		button(center-124,y+492,106,57,"<","turn_left",4,24)
		button(center+18,y+492,106,57,">","turn_right",4,24)
		return
	if page in ["shop","garage"]:
		service_panel(c,page)
		return
	var names={"pause":"Paused","settings":"Settings","help":"How to play","shop":"Clifton cars","garage":"Gul garage","result":"Ride complete","abandon":"Leave this booking?"}
	panel(x-32,y-24,618,615,CARD,29)
	txt(x,y+39,names.get(page,"Karachi Driver Street Hustle"),36,PAPER,true)
	if page!="result":
		button(x+497,y-1,54,49,"×","close",0,25)
	if page=="pause":
		var list=[["Resume","close"],["How to play","help"],["Settings","settings"],["Return to last clear spot","recover"]]
		list.append(["Main menu","menu"])
		list.append(["Driving school    L","school"])
		for i in range(list.size()):
			button(x,y+75+i*68,553,56,list[i][0],list[i][1],1 if i==0 else (2 if list[i][1]=="school" else 0))
	elif page=="help":
		var lines=["W / Up    Drive      S / Down    Brake, hold to reverse","A D / Left Right    Steer      Space    Handbrake","K    Horn      J    Headlights      M    Map","P    Phone at P signs or after drop-off","X    Exit     E    Interact / enter     Esc    Pause","On foot    WASD to walk, drag to look","Go online to choose a fare. Follow the mint","line and stop inside the gold pickup marker.","B   •   Showroom GPS, sedan 1,050 Cr","G    Park, exit, take your keys to Ustad","Space + steer above 25 km/h to drift.","Release or countersteer to recover."]
		if g.touch():
			lines=["Tap the steering mode beside your left thumb.","Buttons, drag wheel or tilt your phone.","Hold level and tap Recenter to zero tilt.","Go to drive. Hold Brake to reverse after stopping.","Steer and tap Stop above 25 km/h to drift.","Drag to look. Use the thumbstick on foot.","Tap the map to set a destination.","Park at a P sign to use your phone.","Go online in the phone to choose a fare.","Stop in the gold circle for your passenger.","Exit the car to visit shops and the garage.","Get a licence to join a drive with friends."]
		for i in range(lines.size()):
			txt(x,y+97+34*i,lines[i],20,MINT if i<5 else PAPER)
		button(x,y+511,553,53,"Got it","close",1)
	elif page=="settings":
		var settings=c.options
		var j=0
		for key in ["sound","assist","touch","motion","quality","night"]:
			if key=="touch" and g.touch():
				button(x,y+78+j*69,210,56,"Steer   /   "+g.controls.MODES[settings.steering],"next_mode",2,17)
				button(x+218,y+78+j*69,174,56,"Feel   /   "+g.controls.FEEL[settings.sensitivity],"sensitivity",0,16)
				if g.mobile or DisplayServer.is_touchscreen_available():
					button(x+400,y+78+j*69,153,56,"Flip tilt    "+("On" if settings.invert else "Off"),"invert",0,16)
				else:
					button(x+400,y+78+j*69,153,56,"Touch   /   On","set_touch",0,16)
				j+=1
				continue
			var value=["Eco","Balanced","High"][settings.quality] if key=="quality" else ("On" if settings[key] else "Off")
			if key=="quality" and g.mobile:
				value+="    •    "+("30 FPS cap" if settings.quality==0 else "60 FPS cap")
			button(x,y+78+j*69,553,56,{"sound":"Sound","assist":"Parking guides","touch":"Show touch controls","motion":"Camera smoothing","quality":"Graphics","night":"Night lighting"}[key]+"     /     "+value,"set_"+key)
			j+=1
		button(x,y+504,553,57,"Save settings","close",1)
	elif page=="abandon":
		txt(x,y+140,"This unfinished trip will earn no credits.",22)
		button(x,y+255,553,64,"Return to trip","close",2)
		button(x,y+345,553,64,"Leave booking","end")
	elif page=="result":
		var pay=c.ledger[-1]
		if c.debt:
			txt(x,y+178,"Gul Garage    /    Udhar %d Cr"%c.debt,18,AMBER,true)
		txt(x,y+95,c.ride.name+" reached "+c.NAMES[c.ride.to],23,MINT,true)
		txt(x,y+143,"Fare %d     +     Safe driving %d     =     %d Cr"%[pay.fare,pay.bonus,pay.amount],21,AMBER,true)
		txt(x,y+221,"Wallet   /   "+str(c.credits)+" Cr",29,PAPER,true)
		var next=c.STOCK.filter(func(id):return not c.owns(id))
		if next:
			var due=maxi(0,c.PRICES[next[0]]-c.credits)
			txt(x,y+281,("%d Cr to unlock "%due if due else "Ready to buy   /   ")+g.m.TITLES[next[0]],20)
			button(x,y+382,553,62,"Navigate to dealership","deal_after",2)
		if c.ride.kind=="Family":
			txt(x,y+333,"All %d passengers dropped off."%c.ride.seats,20,MINT)
		button(x,y+511,553,55,"Continue career","finish",1)
