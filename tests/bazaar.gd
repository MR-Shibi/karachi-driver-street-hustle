extends SceneTree
const Game=preload("res://scripts/main.gd")
var failures=0
var checks=0
func check(ok,msg):
	checks+=1
	if not ok:
		failures+=1
		if failures<6:
			printerr(msg)

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.start()
	var shops=g.world.market
	var walk=g.chapter.walk
	walk.inside=false
	check(shops.fronts.size()==237,"every retail unit")
	var count=get_node_count()
	var kinds={}
	for f in shops.fronts:
		kinds[f.kind]=true
		for j in 18:
			var q=f.p+f.f*(.3-.195*j)
			check(shops.accessible(q,.235),"entry "+str(f.p))
		check(not shops.accessible(f.p-f.f*3.4,.235),"counter")
		check(not shops.accessible(f.p-f.f*2.+f.f.orthogonal()*3.,.235),"merchandise")
		var q=f.p-f.f*2.75
		check(walk.clear_at(g,q),"walk up to counter "+str(f.p))
		check(g.map.blocked(g.map.box(q,0,Vector2(1.7,3.8)),q),"keep car outside")
		shops.update(Vector3(f.p.x,1.45,f.p.y),.1)
		check(shops.staff.any(func(person):return person.visible and person.get_meta("site")==f.p),"staff "+str(f.p))
	check(kinds.size()==8 and count==get_node_count(),"eight shop types with stable pool")
	print("Bazaar ",shops.fronts.size()," open units, ",checks," checks, ",failures," failures")
	quit(int(failures>0))
