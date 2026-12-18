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
