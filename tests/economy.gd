extends SceneTree
const Career = preload("res://scripts/career.gd")
class Mirror:
	var values={}
	var writable=true
	func readSlot(path):
		return values.get(path,"")
	func writeSlot(path,value):
		if writable:
			values[path]=value
		return writable

var failures = 0
var checks = 0

func check(ok, label):
	checks += 1
	if not ok:
		failures += 1
		if failures < 6:
			printerr(label)

func _init():
	for n in range(1000):
		var c = Career.new()
		check(c.credits == 0 and c.offers().is_empty() and not c.buy() and not c.switch_car(1), "new")
		c.online = true
		c.turn = n
		check(c.offers().size()==3 and c.select(0), "offers")
		check(c.counter(-5) == "invalid" and c.counter(1990)=="declined", "reject")
		for i in range(3):
			check(c.select(i%2), "select")
			if n%2 == 0:
				check(c.counter(c.ride.cap+20)=="counter" and c.counter(c.ride.cap)=="accepted","negotiate")
			else:
				check(c.accept(),"accept")
			var a = c.STOPS[c.ride.from]
			var b = c.STOPS[c.ride.to]
			var before = c.credits
			var agreed = c.ride.price
			check(not c.interact(b,0) and not c.interact(a,1) and not c.settle(i+1), "location gate")
			check(c.interact(a,0) and not c.interact(a,0), "boarding")
			c.bumps = n%4
			var pay = agreed + maxi(70-30*c.bumps,0)
			check(c.interact(b,0) and c.credits == before+pay, "settle")
			check(not c.settle(i+1) and not c.interact(b,0) and c.credits==before+pay,"no duplicate")
			c.cancel()
			if i==0:
				check(not c.buy() and c.credits == pay,"funds")
			if c.credits >= c.PRICE:
				break
		var money = c.credits
		check(c.rides in [2,3] and c.buy() and not c.buy() and c.credits == money-c.PRICE, "buy once")
		check(c.switch_car(1) and c.offers().size() == 4, "premium")
		var copy = Career.new()
		check(copy.restore(JSON.parse_string(JSON.stringify(c.snapshot()))) and copy.credits == c.credits and copy.owns_sedan and copy.active == 1, "load")
		check(copy.switch_car(0) and copy.switch_car(1) and not copy.switch_car(2), "switch")
		var tamper = c.snapshot()
		tamper.transactions.append(tamper.transactions[0])
		check(not copy.restore(tamper) and not copy.restore({}), "malformed")
	var disk = Career.new()
	disk.file = "user://test-wallet-"+str(Time.get_ticks_usec())
	disk.save()
	disk.save()
	var broken = FileAccess.open(disk.file+"0", FileAccess.WRITE)
	broken.store_string("truncated")
	broken.close()
	var recovery = Career.new()
	check(recovery.load_slots(disk.file) and recovery.serial == 1 and recovery.issue != "", "recovery")
	for i in range(2):
		DirAccess.remove_absolute(disk.file+str(i))
	# Simulate a reload before either asynchronous filesystem slot has flushed.
	var browser=Career.new()
	var cache=Mirror.new()
	var base="user://test-immediate-"+str(Time.get_ticks_usec())
	browser.file=base
	browser.mirror=cache
	browser.online=true
	for j in range(3):
		browser.select(0)
		browser.accept()
		browser.interact(browser.STOPS[browser.ride.from],0)
		browser.interact(browser.STOPS[browser.ride.to],0)
		browser.cancel()
	var stale=cache.values.duplicate()
	var balance=browser.credits
	check(browser.buy() and browser.switch_car(1),"buy and switch before reload")
	for path in stale:
		var writer=FileAccess.open(path,FileAccess.WRITE)
		writer.store_string(stale[path])
		writer.close()
	var fresh=Career.new()
	fresh.mirror=cache
	check(fresh.load_slots(base) and fresh.credits==balance-1050 and fresh.owns_sedan and fresh.active==1 and fresh.rides==3,"mirror ahead of disk")
	cache.writable=false
	fresh.switch_car(0)
	var again=Career.new()
	again.mirror=cache
	check(again.load_slots(base) and again.active==0 and again.serial==fresh.serial and again.owns_sedan,"disk ahead of blocked mirror")
	cache.values[base+"0"]="invalid"
	var fallback=Career.new()
	fallback.mirror=cache
	check(fallback.load_slots(base) and fallback.serial==fresh.serial and fallback.credits==fresh.credits and fallback.issue!="","ignore corrupt mirror")
	for path in stale:
		DirAccess.remove_absolute(path)
	print("Economy: ",checks," checks, ",failures," failures")
	quit(1 if failures else 0)
