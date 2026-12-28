extends RefCounted
## Direct ENet star. Only compact numeric car states cross the network.
## Unlike a SceneMultiplayer session there are no remote calls or objects.
const PORT=28743
const CAP=4
const STEP=1./15.
const JOIN=1
const DENIED=2
const DRIVE=3
const FRAME=4
const ROW=19
const MAGIC=0x3144484b # protocol version
var peer
var pin=0
var slot=-1
var hosting=false
var error=""
var connected=[]
var slots={}
var deadline={}
var remote={}
var next_frame=0.
var timeout=0.
var invited=false

func stop(message=""):
	if peer!=null:
		peer.close()
		peer=null
	pin=0
	slot=-1
	hosting=false
	invited=false
	connected.clear()
	slots.clear()
	deadline.clear()
	remote.clear()
	error=message

func host(port=PORT):
	stop()
	peer=ClassDB.instantiate("ENetMultiplayerPeer")
	if peer==null or peer.create_server(port,CAP-1)!=OK:
		stop("Unable to host. Check the network or try joining.")
		return false
	pin=100000+Crypto.new().generate_random_bytes(4).decode_u32(0)%900000
	slot=0
	peer.peer_connected.connect(func(id):connected.append(id))
	peer.peer_disconnected.connect(func(id):connected.erase(id))
	hosting=true
	next_frame=0.
	return true

func join(address,code,port=PORT):
	stop()
	if not address.is_valid_ip_address() or ":" in address or address=="0.0.0.0" or code.length()!=6 or not code.is_valid_int() or code.to_int()<100000:
		error="Enter the host’s IPv4 address and six-digit code."
		return false
	peer=ClassDB.instantiate("ENetMultiplayerPeer")
	if peer==null or peer.create_client(address,port)!=OK:
		stop("Could not connect. Check the host address.")
		return false
	pin=code.to_int()
	timeout=10.
	next_frame=0.
	return true

func packet(kind,size):
	var bytes=PackedByteArray()
	bytes.resize(size)
	bytes.encode_u32(0,MAGIC)
	bytes[4]=kind
	return bytes

func send(to,data,reliable=false):
	peer.set_target_peer(to)
	peer.transfer_mode=MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	peer.put_packet(data)

func write(data,i,who,state):
	data[i]=who
	data[i+1]=state.model
	data.encode_float(i+2,state.pos.x)
	data.encode_float(i+6,state.pos.y)
	data.encode_float(i+10,state.yaw)
	data.encode_float(i+14,state.speed)
	data[i+18]=state.bits

func read(data,i):
	var p=Vector2(data.decode_float(i+2),data.decode_float(i+6))
	var angle=data.decode_float(i+10)
	var v=data.decode_float(i+14)
	var model=int(data[i+1])
	if model not in [0,1,3,4] or not p.is_finite() or absf(p.x)>160. or p.y< -180. or p.y>160. or not is_finite(angle) or absf(angle)>4. or not is_finite(v) or absf(v)>95.:
		return {}
	return {"pos":p,"yaw":angle,"model":model,"speed":v,"bits":int(data[i+18])}

func receive(id,data):
	if data.size()<5 or data.decode_u32(0)!=MAGIC:
		return
	var kind=data[4]
	if hosting:
		if kind==JOIN and data.size()==9 and not slots.has(id):
			if data.decode_u32(5)!=pin:
				send(id,packet(DENIED,5),true)
				deadline[id]=.45
				return
			for index in range(1,CAP):
				if index not in slots.values():
					slots[id]=index
					deadline[id]=8.
					break
		elif kind==DRIVE and data.size()==5+ROW and slots.has(id):
			var state=read(data,5)
			# A client cannot pick another driver's slot or replace their car.
			var key=slots[id]
			if not state.is_empty() and (not remote.has(key) or remote[key].model==state.model):
				remote[key]=state
				deadline[id]=8.
	elif id==1:
		if kind==DENIED:
			stop("Room code did not match. Check with the host.")
		elif kind==FRAME and data.size()>=6+ROW and data.size()<=6+ROW*CAP and (data.size()-6)%ROW==0:
			var assigned=int(data[5])
			if assigned<1 or assigned>=CAP or (slot>=0 and slot!=assigned):
				return
			var roster={}
			for i in range(6,data.size(),ROW):
				var key=int(data[i])
				var state=read(data,i)
				if key>=CAP or key==assigned or roster.has(key) or state.is_empty():
					return
				roster[key]=state
			if roster.has(0):
				slot=assigned
				remote=roster
				timeout=8.

func tick(dt,state):
	if peer==null:
		return
	peer.poll()
	var status=peer.get_connection_status()
	if not hosting:
		timeout-=dt
		if timeout<=0. or status==MultiplayerPeer.CONNECTION_DISCONNECTED:
			stop("Host unreachable. Check Wi-Fi and host address.")
			return
		if status!=MultiplayerPeer.CONNECTION_CONNECTED:
			return
		if not invited:
			var invite=packet(JOIN,9)
			invite.encode_u32(5,pin)
			send(1,invite,true)
			invited=true
	else:
		for id in connected:
			if not deadline.has(id):
				deadline[id]=5.
		for id in deadline.keys():
			deadline[id]-=dt
			if id not in connected or deadline[id]<=0.:
				if slots.has(id):
					remote.erase(slots[id])
					slots.erase(id)
				deadline.erase(id)
				if id in connected:
					connected.erase(id)
					peer.disconnect_peer(id,true)
	for i in mini(peer.get_available_packet_count(),64):
		var sender=peer.get_packet_peer()
		receive(sender,peer.get_packet())
		if peer==null:
			return
	next_frame-=dt
	if slot<0 or next_frame>0. or state.is_empty():
		return
	next_frame=STEP
	if hosting:
		for id in slots:
			var who=slots[id]
			var count=1+remote.size()-int(remote.has(who))
			var frame=packet(FRAME,6+ROW*count)
			frame[5]=who
			write(frame,6,0,state)
			var i=6+ROW
			for key in remote:
				if key!=who:
					write(frame,i,key,remote[key])
					i+=ROW
			send(id,frame)
	else:
		var car=packet(DRIVE,5+ROW)
		write(car,5,slot,state)
		send(1,car)
