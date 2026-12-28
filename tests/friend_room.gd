extends SceneTree
const Room=preload("res://scripts/friend_room.gd")
var failures=0
var host=Room.new()
var clients=[Room.new(),Room.new(),Room.new()]
var port=32000+randi()%9000

func check(ok,label):
	if not ok:
		printerr(label)
		failures+=1

func _initialize():
	call_deferred("run")

func state(i):
	return {"pos":Vector2(3*i,-55),"yaw":.4,"speed":12.,"model":[0,1,3,4][i],"bits":i}

func spin(n):
	for frame in n:
		host.tick(.016,state(0))
		for i in 3:
			clients[i].tick(.016,state(i+1))
		OS.delay_msec(2)

func run():
	check(host.host(port),"bind host")
	if host.peer==null:
		quit(1)
		return
	var one=clients[0]
	check(not one.join("999.2.1.1","123456",port),"invalid address")
	check(not one.join("127.0.0.1","abc",port),"malformed code")
	one.join("127.0.0.1","222222" if host.pin!=222222 else "111111",port)
	spin(70)
	check(one.peer==null and "code" in one.error and host.remote.is_empty(),"wrong code denied")
	for player in clients:
		check(player.join("127.0.0.1",str(host.pin),port),"join requested")
	spin(140)
	check(host.remote.size()==3,"all three guests connected")
	for player in clients:
		check(player.remote.size()==3 and player.remote.has(0) and player.remote[0].pos==state(0).pos and not player.remote.has(player.slot),"roster and host pose")
	if not host.remote.has(one.slot):
		quit(1)
		return
	var packet=one.packet(Room.DRIVE,5+Room.ROW)
	one.write(packet,5,0,state(1))
	packet.encode_float(7,NAN)
	host.receive(one.peer.get_unique_id(),packet)
	check(host.remote[one.slot].pos==state(1).pos,"reject invalid floats")
	for n in range(5+Room.ROW):
		host.receive(one.peer.get_unique_id(),packet.slice(0,n))
	check(host.remote.size()==3,"truncated packets ignored")
	var who=one.slot
	one.stop()
	spin(70)
	check(not host.remote.has(who) and clients[1].remote.size()==2,"leaving removes guest")
	one.join("127.0.0.1",str(host.pin),port)
	spin(80)
	check(one.slot==who and host.remote.size()==3,"slot reused")
	host.stop()
	spin(550)
	for player in clients:
		check(player.peer==null and player.slot==-1 and player.remote.is_empty(),"host disconnect")
	print("Private drive network • four peers, invalid joins, state, reconnect and loss • ",failures," failures")
	quit(1 if failures else 0)
