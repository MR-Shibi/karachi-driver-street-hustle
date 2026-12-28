extends RefCounted
## A pin is independent of the booking and errand. Route the car to a usable street.
const FOCUS=Vector2(0,-13)
const SCALE=1.6
const SIZE=560.
const CORAL=Color("ff907d")
var pin=Vector2.INF
var curb=Vector2.INF
var open_foot=false
var find_car=false
var panel_rect=Rect2()
var last_start=Vector2.INF
var last_end=Vector2.INF
var cached=[]

func reset():
	pin=Vector2.INF
	curb=Vector2.INF
	open_foot=false
	find_car=false

func on_foot(g):
	return g.page=="chapter" and g.chapter.step=="street" and not g.chapter.walk.inside

func routing(g):
	return pin.is_finite() and g.c.stage=="idle"

func road(map,q):
	# Project a point in a building to the nearest road, including all four alleys.
	var candidates=[]
	for v in map.SIDE:
		candidates.append(Vector2(v,clampf(q.y,-144.,144.)))
		candidates.append(Vector2(clampf(q.x,-144.,144.),v))
	for lane in map.LANES:
		candidates.append(map.CHOWK+lane*clampf((q-map.CHOWK).dot(lane),0.,36.))
	candidates.append(Vector2(0.,clampf(q.y,-175.,-144.)))
	var best=candidates[0]
	for p in candidates:
		if q.distance_squared_to(p)<q.distance_squared_to(best):
			best=p
	return map.usable_stop(q if best.distance_to(q)<=3. and not map.blocked(map.box(q,0,Vector2(2.4,4.6)),q) else best)

func set_pin(g,q):
	if not q.is_finite():
		return
	pin=q.clamp(Vector2(-153,-179),Vector2(153,153))
	curb=road(g.map,pin)
	find_car=false
	g.refresh()

func tap(g,point):
	if not (open_foot or g.page=="map") or not panel_rect.has_point(point):
		return false
	set_pin(g,FOCUS+(point-panel_rect.get_center())/SCALE)
	return true

func handle(g,a):
	if a=="map" and on_foot(g) and not g.chapter.paused and g.chapter.retail.phase=="" and not g.chapter.door.active:
		open_foot=not open_foot
		g.hud.held.clear()
		return true
	if not open_foot and g.page!="map":
		return false
	match a:
		"clear_pin":
			pin=Vector2.INF
			curb=Vector2.INF
			find_car=false
			g.refresh()
		"find_car":
			find_car=true
			open_foot=false
		"close","pause","map":
			open_foot=false
			if g.page=="map":
				g.page=""
		_:
			return open_foot
	g.hud.held.clear()
	return true

func foot_target(g):
	if not find_car and pin.is_finite():
		return pin
	return g.m.pos

func foot_path(g):
	var p=g.chapter.walk.p
	var dest=foot_target(g)
	if last_end!=dest or last_start.distance_squared_to(p)>.45:
		last_start=p
		last_end=dest
		var start=road(g.map,p)
		var finish=road(g.map,dest)
		if p.distance_to(dest)<10. or start.distance_to(finish)<1.:
			cached=[p,dest]
		else:
			cached=[p]+g.map.route(start,finish)+[dest]
	cached[0]=p
	return cached

func car_icon(ui,p):
	ui.dot(p,13,ui.OIL)
	ui.dot(p,11,ui.AMBER)
	ui.panel(p.x-7,p.y-3,14,7,ui.OIL,2)
	ui.panel(p.x-5,p.y-6,10,6,ui.OIL,2)
	ui.panel(p.x-3,p.y-5,6,3,ui.AMBER,1)
	for side in [-1,1]:
		ui.dot(p+Vector2(4*side,4),2,ui.OIL)

func marker(ui,p):
	ui.draw_colored_polygon(PackedVector2Array([p,p+Vector2(-7,-12),p+Vector2(7,-12)]),CORAL)
	ui.dot(p-Vector2(0,14),9,CORAL)
	ui.dot(p-Vector2(0,14),4,ui.OIL)

func draw_map(ui):
	var g=ui.g
	var foot=on_foot(g)
	var x=(ui.W-952)*.5
	var y=(ui.H-656)*.5
	ui.panel(0,0,ui.W,ui.H,Color("06121ccf"),0)
	ui.panel(x,y,952,656,ui.OIL,26)
	ui.txt(x+29,y+51,"Karachi    /    City map",27,ui.PAPER,true)
	ui.txt(x+369,y+49,"Tap anywhere to drop a pin",16,ui.MUTED)
	ui.button(x+868,y+18,60,46,"×","close",0,27)
	panel_rect=Rect2(x+29,y+74,SIZE,SIZE)
	ui.mini_map(x+29,y+74,SIZE,SCALE,FOCUS,g.c)
	var col=x+618
	var here=g.chapter.walk.p if foot else g.m.pos
	ui.panel(col,y+75,308,119,ui.CARD,16)
	ui.dot(Vector2(col+26,y+105),6,ui.PAPER)
	ui.txt(col+46,y+112,ui.g.c.display_name()+("   /   On foot" if foot else "   /   Driving"),19,ui.PAPER,true,307)
	car_icon(ui,Vector2(col+26,y+142))
	ui.txt(col+46,y+149,"My car   •   %d m"%ceili(here.distance_to(g.m.pos)) if foot else g.m.TITLES[g.m.model],19,ui.AMBER,true,253)
	ui.txt(col+46,y+178,"Mint line shows the route",16,ui.MINT)
	marker(ui,Vector2(col+27,y+245))
	ui.txt(col+48,y+237,"Waypoint   •   %d m"%ceili(here.distance_to(pin)) if pin.is_finite() else "Set a waypoint",22,CORAL,true)
	var hint="Tap the map to choose a spot."
	if pin.is_finite():
		hint="Tap elsewhere to move the pin."
		if not foot and g.c.stage!="idle":
			hint="GPS follows your fare first."
		elif not foot and pin.distance_to(curb)>3.:
			hint="GPS stops at the nearest road."
	ui.txt(col+9,y+273,hint,17,ui.MUTED)
	if pin.is_finite():
		ui.button(col,y+295,308,50,"Clear waypoint","clear_pin",0,18)
	if foot:
		ui.button(col,y+387,308,63,"Find my car","find_car",1,20)
		ui.txt(col+4,y+482,"Follow the gold car marker.",17,ui.PAPER)
	else:
		ui.button(col,y+368,308,51,"Home    H","home_nav",0)
		ui.button(col,y+428,308,51,"Garage    G","garage_nav",0)
		ui.button(col,y+488,308,51,"Showroom    B","shop_nav",0)
	ui.button(col,y+572,308,61,"Back to walking    M" if foot else "Back to driving    M","close",2,19)

func car_arrow(ui):
	var g=ui.g
	var walk=g.chapter.walk
	var target=Vector3(g.m.pos.x,1.85,g.m.pos.y)
	var pos=(g.camera.unproject_position(target)-ui.origin)/ui.scale_ui
	var delta=(g.m.pos-walk.p).rotated(-walk.yaw)
	var direction=Vector2.DOWN
	var bounds=Rect2(104,163,ui.W-208,ui.H-304)
	if g.camera.is_position_behind(target) or not bounds.has_point(pos):
		direction=delta.normalized()
		if direction.is_zero_approx():
			direction=Vector2.DOWN
		var limits=bounds.size*.5
		pos=bounds.get_center()+direction*minf(limits.x/maxf(.001,absf(direction.x)),limits.y/maxf(.001,absf(direction.y)))
		if pos.x>ui.W-298 and pos.y<358:
			pos.y=358
		if pos.x<314:
			pos.y=clampf(pos.y,238.,ui.H-248.)
		if pos.y>ui.H-202. and absf(pos.x-ui.W*.5)<167.:
			pos.x=ui.W*.5+175.*signf(direction.x if direction.x!=0 else 1.)
	var side=direction.orthogonal()
	var label=pos-direction*34.
	ui.panel(label.x-75,label.y-18,150,36,ui.OIL,16)
	ui.txt(label.x-75,label.y+6,"MY CAR   •   %d m"%ceili(delta.length()),16,ui.AMBER,true,150,HORIZONTAL_ALIGNMENT_CENTER)
	if absf(direction.x)>.4:
		pos=label+direction*maxf(34.,80.*absf(direction.x))
	ui.draw_colored_polygon(PackedVector2Array([pos+direction*8,pos-direction*9+side*12,pos-direction*5,pos-direction*9-side*12]),ui.AMBER)
