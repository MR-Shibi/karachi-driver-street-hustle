extends SceneTree

const Game=preload("res://scripts/main.gd")
const Visit=preload("res://tests/visit.gd")
var failed=0
var checks=0

func check(ok,label):
	checks+=1
	if not ok:
		if failed<8:
			printerr(label)
		failed+=1

func _initialize():
	call_deferred("run")

func run():
	var g=Game.new()
	root.add_child(g)
	g.home=Game.Career.new()
	g.home.options.sound=false
	g.home.intro_seen=true
	g.start()
	var c=g.c
	var ch=g.chapter
	var shop=ch.retail
	var market=g.world.market
	var w=ch.walk
	check(not c.purchase(-1) and not c.purchase(8) and not c.purchase(1),"invalid stock or insufficient balance")
	c.ride=c.request("Ali",1,7,600,"Solo")
	c.stage="drive"
	check(not c.purchase(1) and c.settle(1),"no purchase on duty")
	c.errand=1
	g.start()
	g.action("use")
	Visit.finish_door(g)
	var spot=market.milk_counter
	check(spot.is_finite() and g.page=="chapter","bakery exists and driver outside")
	print("Walk from bakery resume ",g.m.pos," via ",w.p," to ",spot," heading ",w.yaw)
	for step in 90:
		if w.p.distance_to(spot)<.18 or w.p.y>=spot.y:
			break
		w.advance(g,Vector2.UP.rotated(w.yaw),.072)
	check(w.p.distance_to(spot)<.65,"continuous walk from parked car to counter "+str(w.p))
	check(w.verb(g)=="Ask for milk","reachable counter")
	var before=c.credits
	g.action("use")
	g.action("use")
	check(shop.phase=="request" and c.credits==before,"early input")
	g.action("pause")
	ch.tick(g,5.)
	check(shop.phase=="request","suspended conversation")
	g.action("pause")
	ch.tick(g,3.)
	g.action("close")
	check(shop.phase=="" and c.credits==before and c.errand==1,"cancel quote")
	g.action("use")
	ch.tick(g,3.)
	w.p=spot+Vector2.UP*3.
	g.action("use")
	check(c.credits==before and shop.phase=="","cannot pay away from counter")
	var done=[]
	for f in market.fronts:
		w.p=f.p-f.f*2.8
		check(market.counter(w.p)==f and market.counter(f.p).is_empty(),"counter bounds "+str(f.p))
		if f.kind in done:
			continue
		g.world.market.update(Vector3(w.p.x,1.86,w.p.y),.03)
		check(market.staff.any(func(a):return a.visible and a.get_meta("site")==f.p),"missing staff")
		var old=c.credits
		g.action("use")
		ch.tick(g,3.1)
		check(shop.phase=="quote","quote "+shop.phase+" "+ch.step+" "+g.page+" "+w.verb(g))
		g.action("use")
		ch.tick(g,.62)
		check(shop.phase=="paid" and shop.note.visible,"cash handover")
		g.action("use")
		g.action("use")
		check(shop.phase=="" and c.credits==old-c.GOODS[f.kind][1],"exactly one payment")
		done.append(f.kind)
	check(done.size()==8 and c.rides==1 and c.ledger.size()==9,"shop receipts are separate from bookings")
	check(c.errand==2 and not c.purchase(c.MILK),"no repeat payment for Mama")
	var state=c.snapshot()
	var copy=Game.Career.new()
	check(copy.restore(JSON.parse_string(JSON.stringify(state))) and copy.credits==c.credits and copy.errand==2 and copy.rides==1,"reload mixed ledger")
	for bad in [{"sku":-1},{"sku":1.25},{"sku":88},{"amount":0},{"amount":30},{"label":"other"}]:
		var corrupt=state.duplicate(true)
		if corrupt.transactions.size()<2:
			break
		corrupt.transactions[1].merge(bad,true)
		check(not copy.restore(corrupt),"reject bad receipt")
	check(copy.credits==c.credits,"failed reload preserves balance")
	g.queue_free()
	await process_frame
	print("Market ",checks," checks, ",failed," failures")
	quit(1 if failed else 0)
