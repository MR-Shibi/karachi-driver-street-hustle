extends RefCounted
## Traverse the real inspection state machine. Test driver can place Shoaib beside each objective.
static func finish_door(g):
	for i in 28:
		if not g.chapter.door.active:
			break
		g.chapter.tick(g,.1)

static func inspect_car(g):
	if g.page!="chapter":
		g.action("exit_car")
	finish_door(g)
	var w=g.services.work
	var ch=g.chapter
	if g.page!="chapter" or ch.step!="street":
		return false
	ch.walk.p=w.at+Vector2.RIGHT*.87
	for i in 130:
		if w.duty!="busy":
			break
		w.tick(g,.1)
	g.action("use")
	ch.walk.p=Vector2(-11.7,92.5)
	for i in 180:
		if w.duty=="report":
			break
		w.tick(g,.1)
	ch.walk.p=w.at+w.at.direction_to(g.m.pos)*(-.87)
	g.action("use")
	return g.page=="garage"

static func showroom(g):
	g.spawn(g.c.active,Vector2(36,66.2),PI*.5)
	g.action("use")
	finish_door(g)
	if g.page!="chapter" or g.services.can_shop(g):
		return false
	var w=g.chapter.walk
	for step in 85:
		if w.p.y<59.6:
			break
		w.advance(g,Vector2.UP,.09)
	g.action("use")
	return g.page=="shop"

static func manoeuvre(g,arriving):
	var bay=g.yard
	if not bay.manual or bay.inbound!=arriving:
		return false
	var forward=(cos(bay.pilot.yaw)<0.)!=arriving
	var signum=-1. if arriving else 1.
	var goal=-1.47 if arriving else 5.5
	for i in 580:
		var braking=(goal-bay.pilot.pos.y)*signum<.44
		bay.physics(g,1./60.,0,forward and not braking,not forward and not braking,braking)
		if braking and bay.pilot.speed==0.:
			break
	g.chapter.tick(g,.016)
	if not (bay.in_slot(g) if arriving else bay.ready_to_leave()):
		return false
	g.action("use")
	return not bay.manual

static func at_home(g,id):
	if g.page=="shop" or g.page=="garage":
		g.action("close")
		g.chapter.hide(g)
	g.spawn(g.c.active,g.map.START,PI*.5)
	g.action("use")
	if g.chapter.step!="yard" or not g.yard.fleet.has(id):
		return false
	if g.yard.manual and not manoeuvre(g,true):
		return false
	if g.yard.stage!="park":
		for k in 14:
			g.chapter.tick(g,.1)
		g.action("use")
	g.chapter.walk.p=Vector2(g.yard.SLOTS[id],1.35)
	g.action("use")
	return manoeuvre(g,false) and g.c.active==id and g.page==""
