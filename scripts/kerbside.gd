extends RefCounted
## People stay along the road shoulder. Their footprint stays active beyond draw distance.
const District=preload("res://scripts/district.gd")
class Walker:
	var node:Node3D
	var anchor:Vector2
	var axis:Vector2
	var face:Vector2
	var still:bool
	var step:float
	var dir:int
	var pause:=0.
	var pace:float
	var stride:=0.
	var limbs:Array
	var span:float
	var alley:bool
	var responding:=false
	var p:Vector2
	var box:PackedVector2Array
	var origin:Vector2
	var turning_back:=false
	var blocked_for:=0.
	var walking:=false
	var heading:=0.
	var head:Node3D
	var shade:Node3D

var people:Array[Walker]=[]
var deferred_pose=false
var web=(OS.has_feature("web") or OS.has_feature("android"))
var palettes=["385974","ab4f41","cc8734","784a87","d2bd8c","217664","ab4974","405464"]
var elapsed=0.
var has_visitors=false
var layout

func _init(world):
	for road in [-72,0,72]:
		for block in [-108,-36,36,108]:
			for axis in [0,1]:
				for side in [-1,1]:
					if axis==1 and road==0 and abs(block)==108:
						continue
					var unit=Vector2.DOWN if axis==0 else Vector2.RIGHT
					var across=Vector2.RIGHT if axis==0 else Vector2.DOWN
					var spot=unit*block+across*(road+side*8.03)
					add(world,spot,unit,-side*across,false)
					if road==0 or (side>0 and axis==1):
						add(world,spot+unit*18,unit,-side*across,true)
					if road!=0 and side<0:
						add(world,spot-unit*18,unit,-side*across,false,1.7)
	# Keep foot traffic on the shoulders, clear of the utility poles and parked cars.
	for route in [[Vector2(-12,-2.89),Vector2.LEFT,Vector2.DOWN,6.0],
			[Vector2(2.79,-10.5),Vector2.UP,Vector2.LEFT,5.5],
			[Vector2(13,2.92),Vector2.RIGHT,Vector2.UP,7.0],
			[Vector2(-2.88,11.5),Vector2.DOWN,Vector2.RIGHT,6.5]]:
		add(world,District.CHOWK+route[0],route[1],route[2],false,route[3],true)

func add(world,spot,unit,facing,waiting,span=14.5,alley=false):
	var id=people.size()
	var node=world.human(palettes[(id*3+id/4)%palettes.size()],id/3)
	var limbs=world.joints(node)
	var person=Walker.new()
	person.node=node
	person.head=node.get_meta("head")
	person.shade=node.get_node("GroundShade")
	person.axis=unit
	person.anchor=spot
	person.face=facing
	person.still=waiting
	person.step=float((id*29)%24)-12.
	person.dir=1 if id%3==1 else -1
	person.pace=1.0+(id%5)*.095
	person.limbs=limbs
	person.span=span
	person.alley=alley
	person.responding=false
	people.append(person)
	if waiting or span<14.5:
		person.step=0.
	person.p=spot+unit*person.step
	person.box=District.box(person.p,0,Vector2.ONE*.84)
	node.position=Vector3(person.p.x,.01,person.p.y)
	node.rotation.y=-facing.angle()+PI/2
	person.heading=node.rotation.y
	node.visible=false

func advance(dt,m,guest,reserved=[],agents=[]):
	elapsed+=dt
	# Only agents off their normal lanes need extra pedestrian checks.
	var hazards=[]
	for vehicle in agents:
		if vehicle.shift!=0. or vehicle.fall!=null or vehicle.hit or vehicle.joining or vehicle.rest>0:
			hazards.append(vehicle)
	var pos:Vector2=m.pos
	var player=m.footprint()
	var fallen=layout!=null and not layout.fallen.is_empty()
	var visiting=[]
	if has_visitors:
		for other in people:
			if other.responding:
				visiting.append(other)
	for person in people:
		var gap=person.p.distance_squared_to(pos)
		var active=gap<8100 or (not guest.is_empty() and guest[0].distance_squared_to(person.p)<5625)
		if person.node.visible!=active:
			person.node.visible=active
		if person.still or person.responding:
			continue
		var walking=false
		if person.pause>0:
			person.pause-=dt
		else:
			var step=person.step+dt*person.pace*person.dir
			var p=person.anchor+person.axis*step
			var body=District.box(p,0.,Vector2.ONE*.84)
			var occupied=(gap<30 and District.overlap(body,player)) or (fallen and layout.person_down(body,p))
			if gap<324 or not guest.is_empty():
				for section in reserved:
					if District.overlap(body,section):
						occupied=true
						break
			if has_visitors:
				for other in visiting:
					if p.distance_squared_to(other.p)<2 and District.overlap(body,other.box):
						occupied=true
						break
			for vehicle in hazards:
				if vehicle.p.distance_squared_to(p)<18 and District.overlap(body,vehicle.box):
					occupied=true
					break
			if absf(step)>person.span or occupied or (not guest.is_empty() and District.overlap(body,guest)):
				person.dir*=-1
				person.pause=1.4
			else:
				person.step=step
				person.p=p
				person.box=body
				person.stride+=dt*person.pace*5.1
				walking=true
		if active:
			var face=person.axis*person.dir if walking else person.face
			var target=-face.angle()+PI/2
			person.heading=lerp_angle(person.heading,target,minf(1,dt*9))
			person.walking=walking
	if not deferred_pose:
		render(pos)

# Keep motion and collision at 60 Hz, but pose the skeleton only for the
# frame that will be displayed, even if the renderer needed several ticks.
func render(pos:Vector2,cam:Camera3D=null):
	# Keep physics and the walking phase running off camera. Update actual
	# bone transforms only for bodies that could contribute to this view.
	var clip=cam.get_frustum() if cam else []
	for person in people:
		if person.node.visible and not person.still and not person.responding:
			var gap=person.p.distance_squared_to(pos)
			var walking=person.walking
			person.node.rotation.y=person.heading
			person.node.position=Vector3(person.p.x,-.005-(.015+.044*pow(cos(person.stride),2) if walking else 0.),person.p.y)
			# The 36-degree sun casts a standing walker's shadow less than 3 m.
			# Keep a 6 m margin for the body, shadow and moving chase camera.
			if (web and gap>1156) or not in_frame(person.node.position,clip,1.7 if web else 6.):
				continue
			person.shade.position.y=.019-person.node.position.y
			preload("res://scripts/portraits.gd").stride(person.limbs,person.stride,walking)
			var head=person.head
			head.rotation.y=.16*sin(elapsed*1.37+person.anchor.x) if not walking else .052*sin(person.stride)
			head.rotation.x=.03*sin(elapsed*2.+person.anchor.y)
			if gap<144:
				preload("res://scripts/portraits.gd").express(head,elapsed+person.anchor.x,false)
			if walking:
				person.node.rotation.y+=.026*sin(person.stride)
				person.node.rotation.z=.022*sin(person.stride-.4)
				head.rotation.z=-person.node.rotation.z*.64
			else:
				person.node.rotation.z=.009*sin(elapsed*1.83+person.anchor.y)
				head.rotation.z=.012*sin(elapsed*.97+person.anchor.x)

func in_frame(p:Vector3,planes:Array,margin:float=1.7)->bool:
	var mid=p+Vector3.UP*.86
	for plane:Plane in planes:
		if plane.distance_to(mid)>margin:
			return false
	return true
