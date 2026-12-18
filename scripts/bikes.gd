extends RefCounted
## Temporary motorcycle rigs. Opposite circuits share the centre street and split at both ends.
static func make_path(side):
	var line=Curve2D.new()
	# The centre passes have irregular offsets, abrupt merges and a brief wrong-side cut.
	var knots=[[-1.05,-122],[-.92,-96],[.12,-79],[-1.02,-60],[-.61,-34],
		[-1.22,-19],[-.85,7],[-1.15,23],[-.5,47],[-1.32,66],[-1.34,100],
		[-.81,130],[-3.3,140],[-14,144.9],[-54,145.7],[-92,142.3],[-132,145],
		[-143,141],[-146,131],[-144,101],[-146,62],[-142,40],[-145,-23],[-143,-76],
		[-146,-129],[-142,-141],[-130,-145],[-91,-142],[-66,-146],[-15,-144],
		[-3.5,-141],[1.0,-134]]
	for i in range(12):
		knots[i][0]*=-1
	# Rotate the opposite circuit. Offset its cut so the two manoeuvres are separated.
	for i in range(knots.size()+1):
		var j=i%knots.size()
		var before=knots[posmod(j-1,knots.size())]
		var after=knots[(j+1)%knots.size()]
		var k=knots[j]
		var tangent=Vector2(after[0]-before[0],after[1]-before[1]).normalized()*side
		var p=Vector2(k[0],k[1])*side
		var reach=clampf(minf(p.distance_to(Vector2(after[0],after[1])*side),p.distance_to(Vector2(before[0],before[1])*side))*.29,1.7,8.)
		line.add_point(p,-tangent*reach,tangent*reach)
	line.bake_interval=.27
	return line

static func rig(world,id):
	var rig_root=world.part(world)
	var n=world.part(rig_root)
	n.name="Bike"
	var shade=["942f24","24699b","2b3740","c1792f","4e5861","aa322e"][id]
	var rubber="1a2027"
	var bright="aeb9b5"
	for side in [-1,1]:
		var wheel=Vector3(0,.31,side*.63)
		world.piece(n,wheel,Vector3(.62,.15,.62),rubber,Vector3(0,0,PI/2),world.tube)
		world.piece(n,wheel,Vector3(.42,.161,.42),bright,Vector3(0,0,PI/2),world.tube)
		world.piece(n,wheel,Vector3(.30,.165,.30),"485158",Vector3(0,0,PI/2),world.tube)
		world.piece(n,Vector3(.094*side,.65,-.55),Vector3(.046,.75,.046),bright,Vector3(.21,0,0))
	world.piece(n,Vector3(0,.52,.08),Vector3(.35,.37,.72),"4e5258")
	world.piece(n,Vector3(0,.71,.38),Vector3(.34,.14,.93),rubber)
	world.piece(n,Vector3(0,.72,-.2),Vector3(.47,.43,.69),shade,Vector3.ZERO,world.ball)
	world.piece(n,Vector3(0,.97,-.5),Vector3(.74,.053,.066),rubber)
	world.piece(n,Vector3(0,.94,-.64),Vector3(.24,.14,.24),"ffe497",Vector3(PI/2,0,0),world.tube)
	world.piece(n,Vector3(0,.7,.86),Vector3(.21,.115,.07),"e0342d")
	n=world.part(rig_root)
	n.name="Rider"
	var shirt=["396483","b2603f","387965","6c5677","9d6337","42668c"][id]
	world.piece(n,Vector3(0,1.09,.09),Vector3(.46,.68,.36),shirt,Vector3(-.19,0,0))
	world.piece(n,Vector3(0,1.575,-.04),Vector3(.424,.46,.44),rubber,Vector3.ZERO,world.ball)
	world.piece(n,Vector3(0,1.59,-.18),Vector3(.368,.19,.205),"586a73",Vector3.ZERO,world.ball)
	for s in [-1,1]:
		world.piece(n,Vector3(.238*s,1.16,-.236),Vector3(.121,.136,.663),shirt,Vector3(-.55,0,0))
		world.piece(n,Vector3(.242*s,.54,.03),Vector3(.15,.52,.28),"243954",Vector3(-.12,0,0))
	return rig_root
