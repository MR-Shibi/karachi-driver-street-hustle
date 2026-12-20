extends RefCounted
## Articulated motorcycle rigs. Opposite circuits share the centre street and split at both ends.
static func make_path(side):
	var line=Curve2D.new()
	# The centre passes have irregular offsets, abrupt merges and a brief wrong-side cut.
	var knots=[[-1.05,-122],[-.92,-96],[.12,-79],[-1.02,-60],[-.61,-34],
		[-1.22,-19],[-3.28,-5],[-4.05,0],[-3.28,5],[-1.15,23],[-.5,47],[-1.32,66],[-1.34,100],
		[-.81,130],[-3.3,140],[-14,144.9],[-54,145.7],[-92,142.3],[-132,145],
		[-143,141],[-146,131],[-144,101],[-146,62],[-142,40],[-145,-23],[-143,-76],
		[-146,-129],[-142,-141],[-130,-145],[-91,-142],[-66,-146],[-15,-144],
		[-3.5,-141],[1.0,-134]]
	for i in range(14):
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
	var k=preload("res://scripts/forms.gd").new(n,65.)
	k.put(Vector3(0,1.096,.09),Vector3(.485,.693,.362),shirt,k.egg,Vector3(-.235,0,0))
	k.put(Vector3(0,1.368,.018),Vector3(.178,.167,.199),"a86544",k.rod)
	var helmet=["2e3440","7e3030","d3c7ad","1e232f","27425c","902c26"][id]
	k.put(Vector3(0,1.559,-.04),Vector3(.314,.345,.368),helmet,k.egg)
	k.put(Vector3(0,1.566,-.143),Vector3(.314,.191,.24),rubber,k.egg)
	k.put(Vector3(0,1.581,-.154),Vector3(.309,.133,.239),k.material("425760",.22,.46),k.egg)
	k.put(Vector3(0,1.487,-.134),Vector3(.273,.121,.219),helmet,k.egg)
	k.put(Vector3(0,1.488,-.24),Vector3(.101,.019,.014),rubber)
	for side in [-1,1]:
		k.put(Vector3(side*.15,1.566,-.11),Vector3(.024,.052,.052),"bab9b1",k.egg)
		k.line(Vector3(side*.152,1.571,-.036),Vector3(side*.082,1.595,.113),.011,"e9daba")
	for s in [-1,1]:
		var elbow=Vector3(.302*s,1.066,-.136)
		var hand=Vector3(.292*s,.978,-.491)
		var knee=Vector3(.213*s,.623,-.208)
		var shoe=Vector3(.208*s,.32,.052)
		k.line(Vector3(.174*s,1.298,.043),elbow,.15,shirt)
		k.put(elbow,Vector3.ONE*.149,shirt,k.egg)
		k.line(elbow,hand,.109,shirt)
		k.put(hand,Vector3(.129,.092,.129),"a56445",k.egg)
		k.line(Vector3(.113*s,.857,.192),knee,.187,"263548")
		k.put(knee,Vector3.ONE*.187,"263548",k.egg)
		k.line(knee,shoe,.146,"263548")
		k.put(shoe+Vector3(0,0,-.049),Vector3(.157,.138,.277),rubber,k.egg)
		k.line(Vector3(.252*s,.973,-.524),Vector3(.328*s,1.212,-.583),.02,bright)
		k.put(Vector3(.328*s,1.212,-.583),Vector3(.132,.099,.051),rubber,k.egg)
	k.flush()
	return rig_root
