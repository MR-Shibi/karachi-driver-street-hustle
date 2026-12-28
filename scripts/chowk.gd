extends RefCounted
const Forms=preload("res://scripts/forms.gd")
var k
var stone
var lit
var amber
var plaster={}
var brass
var steel
var wood
const GRILL="28252a"
const SILL="c7b9a7"
const METAL="494346"

func build(w,d):
	var base=w.part(w,Vector3(d.CHOWK.x,0,d.CHOWK.y))
	base.name="FourLanes"
	k=Forms.new(base,106.)
	k.cell_size=14.
	steel=k.material("cdc6bd",.21,.71)
	brass=k.material("b78049",.41,.27)
	wood=k.texture(preload("res://assets/surfaces/plaster.png"),.98,"90523a")
	wood.roughness=.43
	wood.uv1_scale=Vector3(4.5,.62,4.5)
	stone=k.texture(preload("res://assets/surfaces/karostone.png"),1.73,"e2d9cd")
	var sand=preload("res://scripts/materials.gd").mineral("sand")
	lit=k.material("e8f3ff",.2,0.,3.)
	amber=k.material("ffc378",.5,0.,.39)
	k.put(Vector3(0,-.074,0),Vector3(54.12,.12,54.12),sand)
	# A grey lane, B peach return, C tiled flank and D stair entrance.
	for sx in [-1,1]:
		for sz in [-1,1]:
			k.place(Vector3.ZERO)
			var mid=Vector3(15.5*sx,0,15.5*sz)
			k.put(mid+Vector3.UP*.055,Vector3(23,.14,23),"857868")
			var side=1 if sx==sz else -1
			for face in [0,1]:
				var angle=-sx*PI/2. if face==0 else (PI if sz==1 else 0.)
				var flip=side if face==0 else -side
				var out=Vector3.BACK.rotated(Vector3.UP,angle)
				var along=Vector3.RIGHT.rotated(Vector3.UP,angle)*flip
				var origin=Vector3(sx*4,0,sz*4)-out*.62
				var is_home=sx==1 and sz==1
				var is_peach=sx==1 and sz==-1
				for j in 3:
					var wide=[11.,6.,6.][j]
					var at=origin+along*[5.5,14.,20.][j]
					k.place(at,angle)
					if j==0 and is_home:
						k.place(origin+along*(11. if flip<0 else 0.),angle)
						residence(face) # The return shares the main shell.
					else:
						neighbour(wide,is_peach and j==0,(sx*4+sz*2+(face*3 if j!=0 else 0)+j+8)%6,j==0,j!=0 or face==0)
				# Finish the outer faces toward the big streets.
				k.place(mid-out*11.42,angle+PI)
				for j in [-1,0,1]:
					k.put(Vector3(7.52*j,3.9,-1.6),Vector3(7.5,7.74,3.),["88766b","a7917b","82766e"][j+1])
					for h in [4.2,6.6]:
						for x in [-1,1]:
							window(7.52*j+x*1.65,h,.01,1.52,1.3,false)
					gate(j*7.52,3.3,"41393a",false)
	k.place(Vector3.ZERO)
	for i in range(4):
		var rect=d.fixtures[i]
		var p=rect.get_center()-d.CHOWK
		var f=Vector3(p.x,0,p.y)
		k.line(f,f+Vector3.UP*8,.18,"716a63")
		for j in 6:
			k.line(f+Vector3.UP*(5.8+j*.07),f+Vector3.UP*(5.85+j*.07),.23,GRILL)
		var t=TorusMesh.new()
		t.inner_radius=.265
		t.outer_radius=.297
		t.rings=14
		t.ring_segments=6
		k.put(f+Vector3(.12,5.3,.03),Vector3.ONE,GRILL,t,Vector3(1.4,0,.7))
		for j in 3:
			wire(f+Vector3.UP*(6+j*.15),Vector3(-f.z,6.7-j*.11,f.x),.78+j*.21)
	for face in range(4):
		k.place(Vector3.ZERO,face*PI*.5)
		var lamp=Vector3(-3.31,4.58,5.33)
		w.lamp_centers.append(base.position+k.frame*(lamp-Vector3.UP*.92))
		k.line(lamp+Vector3(-1.1,-.3,0),lamp,.043,METAL)
		k.put(lamp,Vector3(.49,.1,.2),lit)
		k.lamp(lamp-Vector3.UP*.18,"d9e6ff",11.2,4.6,face==1 and not (OS.has_feature("web") or OS.has_feature("android")))
		k.line(lamp+Vector3(-.97,-.63,0),lamp+Vector3(-.38,-.125,0),.032,METAL)
		var flood=Vector3(3.23,3.4,20)
		k.put(flood,Vector3(.31,.092,.16),lit)
		k.line(flood,Vector3(4.2,3.56,20),.046,METAL)
		k.lamp(Vector3(3.35,3.4,20),"ffd49a",10.4,2.7)
		for j in 4:
			wire(Vector3(-4,5.5+j*.23,1),Vector3(-3.7,6.+j*.33,26),1.14-j*.21)
		for j in 2:
			wire(Vector3(4,5.7+j*.23,2),Vector3(-4,6.6,6+j*3),.65)
		for s in [-1,1]:
			k.put(Vector3(3.89*s,.002,15.5),Vector3(.21,.014,23),"4b423b")
			for i in 15:
				var z=4.8+i*1.52
				k.put(Vector3(s*3.99,.064,z),Vector3(.205,.132,1.496),rendered("ae9e8b" if (i+face)%3 else "988574"))
				if i%5==face:
					for j in 6:
						k.put(Vector3(3.846*s,.032,z+.065*j),Vector3(.258,.036,.038),METAL)
			for j in 5:
				var z=6.15+j*4.35
				var flat=k.contact(base,Vector3(.98,1.,3.88),.41)
				flat.position=k.frame*Vector3(s*4.,.012,z)
				flat.rotation.y=face*PI*.5
				flat.visibility_range_end=40.
			for i in 52:
				var amt=.031+.092*absf(sin(56.6*i))
				k.put(Vector3(s*(3.5+sin(i*35.47)*.3),.01,4.+i*.44),Vector3(amt,.52*amt,amt*1.3),"776959" if i%3 else "9d8c7c",k.egg)
		k.lamp(Vector3(1.95,4.83,10.3),"d1dfff",8.4,2.85)
		# Vary the raised edge, roadside rubble and the torn wrappers along each lane.
		for n in 39:
			var sign_side=1. if n%2 else -1.
			var t=5.1+20.85*fposmod(n*.693+face*.152,1.)
			var side=sign_side*(2.9+.79*cos(n*8.21+face))
			var pos=Vector3(side,.003,t)
			var scale=.55+.45*absf(cos(n*.29))
			if n%4==0:
				k.put(pos,Vector3(.42,.012,.84)*scale,"685746",k.rod,Vector3(0,n*.47,0))
				continue
			k.put(pos,Vector3(.125,.008,.17)*scale,["a49c8c","666784","ded1b8","8f4134","a49879"][n%5],k.box,Vector3(.09,n*.61,.128))
			k.put(pos+Vector3(.028,.012,.023),Vector3(.091,.011,.06)*scale,"b3a894",k.box,Vector3(.23,n*.61,-.14))
	# Damp patches by the entrance, and a shallow threshold.
	k.place(Vector3.ZERO)
	k.lamp(Vector3(0,5.95,0),"ffdcc4",11.9,3.9)
	k.place(Vector3(4.62,0,4),-PI*.5)
	k.put(Vector3(6,.076,.38),Vector3(3.46,.055,.94),METAL,k.box,Vector3(.164,0,0))
	k.put(Vector3(6,.002,1.56),Vector3(2.74,.012,.67),k.material("53473e",.14,.27),k.rod)
	for j in range(2):
		k.place(Vector3(-154,0,108)-base.position,PI*.5)
		if j:
			k.place(Vector3(-108,0,154)-base.position,PI)
		for n in range(-3,4):
			var col=["807869","6f6966","626571"][posmod(n,3)]
			k.put(Vector3(n*7,4.,-2.),Vector3(6.97,8.+(n%3),3.95),col)
			for s in [-1,1]:
				window(n*7+s*1.53,4.8,0,1.5,1.1,n%2==0)
	k.flush()
	park(w,d,Vector2(2.73,14.2),0.,true)
	park(w,d,Vector2(-22,-2.73),PI/2.,false)
	var sign=w.part(w,Vector3(-9,0,-112))
	sign.rotation.y=PI/2
	w.piece(sign,Vector3(0,3.7,.41),Vector3(10.8,.98,.25),"163844")
	w.label3(sign,"CAMPUS    •    MAIN GATE",Vector3(0,3.7,.55),0,.61)
	for x in [-4.9,4.9]:
		w.piece(sign,Vector3(x,1.66,0),Vector3(.4,3.4,.35),"ccbfab")

func rendered(col):
	if not plaster.has(col):
		plaster[col]=k.texture(preload("res://assets/surfaces/plaster.png"),3.3,col)
	return plaster[col]

func wire(a,b,sag):
	var prev=a
	for j in range(1,9):
		var f=j/8.
		var p=a.lerp(b,f)-Vector3.UP*(4*sag*f*(1.-f))
		k.line(prev,p,.023,GRILL)
		prev=p

func window(x,y,z,width,h,warm):
	var p=Vector3(x,y,z)
	k.put(p,Vector3(width+.16,h+.15,.13),METAL)
	k.put(p+Vector3.BACK*.076,Vector3(width,h,.046),amber if warm else "333842")
	k.put(p+Vector3(0,-h*.51,.082),Vector3(width+.21,.066,.234),SILL)
	for s in [-1,1]:
		k.put(p+Vector3(s*width*.485,0,.102),Vector3(.045,h,.064),"695343")
	if warm:
		for i in 9:
			k.put(p+Vector3((i-4)*width*.103,.0,.102),Vector3(.03+.025*cos(i*3.1),h,.01),"ab713d")
	for j in range(-4,5):
		k.put(p+Vector3(width*j*.117,0,.118),Vector3(.027 if j else .064,h,.04),GRILL)
	for j in range(-2,3):
		k.put(p+Vector3(0,h*j*.19,.136),Vector3(width,.026,.044),GRILL)
	k.put(p+Vector3(0,h*.5+.12,.198),Vector3(width+.42,.126,.59),SILL)

func gate(x,width,col,ornate):
	k.put(Vector3(x,1.45,0),Vector3(width+.15,2.76,.08),GRILL)
	for s in [-1,1]:
		var tx=x+s*width*.25
		k.put(Vector3(tx,1.45,.06),Vector3(width*.495,2.64,.1),wood if ornate else rendered(col))
		for j in range(12):
			k.put(Vector3(tx,.31+j*.207,.116),Vector3(width*.42,.016,.02),"312224")
		if ornate:
			for j in range(2):
				for i in range(10):
					var pt=func(n):return Vector3(tx+s*(.24+j*.084-.28*sin(PI*n/10.)),.36+n*.215,.144)
					k.line(pt.call(i),pt.call(i+1),.045,brass)
		for n in 9:
			var handle=func(i):return Vector3(x+s*(.145+.032*sin(i*TAU/9.)),1.11+i*.07,.137+.089*sin(i*PI/9.))
			k.line(handle.call(n),handle.call(n+1),.038,steel)
		for y in [.278,2.635]:
			k.put(Vector3(tx,y,.125),Vector3(width*.463,.037,.031),brass if ornate else GRILL)
		for j in range(3):
			k.put(Vector3(x+s*width*.491,.46+j*.96,.141),Vector3(.055,.19,.044),GRILL,k.rod)

func residence(face):
	if face==0:
		k.put(Vector3(5.81,1.57,-5.19),Vector3(10.38,3.13,10.38),stone)
		k.put(Vector3(5.58,6.21,-5.0),Vector3(10.92,6.21,10.9),rendered("85868a"))
	k.put(Vector3(5.5,3.14,.24),Vector3(11.93,.22,.74),SILL)
	for j in range(3):
		var x=1.52+j*3.92
		k.put(Vector3(x,6.25,.482),Vector3(2.24,6.18,.111),stone)
		for h in [4.74,7.73]:
			window(x,h,.58,1.58,1.14,j==0 or (h>6 and j==2))
		k.put(Vector3(x,2.9,.21),Vector3(.21,.22,.87),SILL,k.box,Vector3(-.68,0,0))
		for n in range(17):
			k.put(Vector3(x+1.93,3.39+n*.35,.459),Vector3(1.61,.025,.026),METAL)
		if face==1:
			window(x,1.65,.03,1.75,1.13,j==2)
	# Curved grille spandrels, a service lead, and real soffit depth on both elevations.
	wire(Vector3(.2,4.95,.824),Vector3(8.41,3.45,.884),1.21)
	wire(Vector3(8.41,3.45,.884),Vector3(10.41,6.64,.877),.88)
	for j in 5:
		k.put(Vector3(.81+2.34*j,3.02,.37),Vector3(.116,.093,.116),METAL,k.rod)
		k.put(Vector3(.81+2.34*j,2.974,.37),Vector3(.089,.016,.089),amber,k.rod)
	for n in range(6):
		k.put(Vector3(n*2.13,9.74,.33),Vector3(.042,.95,.042),GRILL)
	for n in range(4):
		k.put(Vector3(5.5,9.43+n*.216,.33),Vector3(11.62,.045,.04),GRILL)
	if face==0:
		gate(1.29,1.91,"5c3228",true)
		gate(5.96,3.72,"763c23",true)
		k.put(Vector3(3.4,1.42,.033),Vector3(1.34,2.64,.11),"43211c")
		k.put(Vector3(3.4,1.42,.104),Vector3(1.05,2.4,.05),"241d1e")
		for n in 5:
			k.put(Vector3(3.4,.28+n*.146,.141),Vector3(1.03,.06,.067),"83624e")
		k.put(Vector3(2.93,1.44,.335),Vector3(.082,2.47,.59),"723d22")
		window(9.44,1.62,.04,1.79,1.28,true)
		k.put(Vector3(3.405,.129,.395),Vector3(1.476,.142,.72),rendered("c3b7a4"))
		k.put(Vector3(3.405,.076,.87),Vector3(1.556,.094,.245),rendered("999082"))
		for i in 9:
			k.put(Vector3(2.99+.103*i,2.622,.183),Vector3(.026,.197,.037),GRILL)
		k.line(Vector3(2.87,1.19,.595),Vector3(2.87,1.69,.61),.034,steel)
		k.lamp(Vector3(3.47,2.46,.66),"ffbe79",4.95,2.3)
		k.lamp(Vector3(8.54,2.88,.625),"ffce96",4.63,1.52)
		for j in range(4):
			k.put(Vector3(3.+j*1.46,10.,-2.),Vector3(1.422,.067,3.),"253146",k.box,Vector3(.39,0,0))
			k.line(Vector3(3.+j*1.46,9.,-3.),Vector3(3.+j*1.46,10.4,-3.),.071,METAL)

func neighbour(width,peach,id,corner,solid):
	var wall="f6bb92" if peach else ["747476","837e76","8d9098","a2907a","93938e","7d7d7d"][id]
	var tint="ab4253" if peach else ["694744","4c3c39","684038","3c464a","365974","655850"][id]
	var h=6.33 if peach else 6.1+(id%2)*2.8
	if solid:
		var dep=10.38 if corner else 7.
		k.put(Vector3(0,1.48,-dep*.5),Vector3(9.77 if corner else width-.02,3,dep),rendered(wall))
		k.put(Vector3(0,(h+3.)*.5,.53-dep*.5),Vector3(10.82 if corner else width-.02,h-3.,dep),rendered(wall))
	k.put(Vector3(0,3.12,.54),Vector3(width,.25,.14),tint)
	k.put(Vector3(0,h,.27),Vector3(width,.16,.86),SILL)
	if peach:
		for j in 3:
			k.put(Vector3(3.66,.119+j*.129,.406-j*.154),Vector3(1.46,.151,.35),rendered("988474"))
			k.put(Vector3(-4.54+j*2.677,2.905,.356),Vector3(.118,.275,.928),SILL,k.box,Vector3(-.422,0,0))
		k.lamp(Vector3(-1.35,2.62,.86),"ffe6be",5.91,1.97)
		k.put(Vector3(-2.28,1.48,.09),Vector3(3.13,2.62,.21),"356589")
		for n in 15:
			k.put(Vector3(-3.75+n*.212,1.51,.22),Vector3(.025,2.54,.06),"91aeb9")
		for n in 4:
			k.put(Vector3(-2.28,.56+n*.62,.22),Vector3(3.11,.036,.06),"91aeb9")
		for n in range(3):
			k.put(Vector3(-4.28+n*.4,4.82,.59),Vector3(.114,2.71,.13),tint)
		k.put(Vector3(.8,4.86,.6),Vector3(5.47,2.1,.115),tint)
		window(.8,4.86,.71,5.04,1.73,false)
		k.put(Vector3(3.66,1.38,.05),Vector3(1.16,2.47,.15),"755b46")
	else:
		gate(-width*.202,width*.41,tint,false)
		for j in range(1,roundi(h/3.)):
			for a in [-1,1]:
				window(a*width*.238,1.56+2.98*j,.59,1.48,1.27,(j+id+a*2)%4==0)
	if not peach and id%2:
		k.put(Vector3(.17*width,2.47,.22),Vector3(1.57,.125,.875),rendered("8f9fad"),k.box,Vector3(.115,0,0))
		var unit=Vector3(.315*width,3.73,.837)
		k.put(unit,Vector3(.869,.531,.429),rendered("d2c6b3"),k.rounded)
		k.put(unit+Vector3(-.122,.0,.216),Vector3(.45,.06,.45),GRILL,k.rod,Vector3(PI*.5,0,0))
		for i in 9:
			k.put(unit+Vector3(-.127,.046*i-.182,.252),Vector3(.424,.017,.037),"857e77")
	# Drain pipe with two bends and wall straps, exterior wiring and rooftop tank.
	var offset=width*.436
	var start=Vector3(offset,.14,.143)
	var ledge=Vector3(offset,2.57,.143)
	var knee=Vector3(offset,2.94,.73)
	k.line(start,ledge,.094,"9f9583")
	k.line(ledge,knee,.097,SILL)
	k.line(knee,Vector3(offset,h,.73),.1,"938a7e")
	for y in [.42,2.22,h-.64]:
		k.put(Vector3(offset,y,.16 if y<2.5 else .737),Vector3(.18,.048,.118),METAL)
	wire(Vector3(-width*.5,2.917,.16),ledge,.114+.043*id)
	if not peach:
		for n in 16:
			var x=(.0625*n-.46875)*width
			if (corner and absf(x)>width*.414) or (x<0. and x>-.421*width):
				continue
			var stain=.197+.143*sin(26.5*n+id)
			k.put(Vector3(x,.15+.5*stain,.006),Vector3(width*.061,stain,.009),["64594e","736861","695f55"][(n+id)%3])
		if id%2==0:
			var top=Vector3(0,h+.6,-1.12)
			k.put(top,Vector3(1.34,1.23,1.34),"333440",k.rod)
			for n in 4:
				k.put(top+Vector3.UP*(n*.31-.44),Vector3(1.39,.032,1.39),METAL,k.rod)
			k.put(top+Vector3.UP*.65,Vector3(.63,.163,.63),GRILL,k.rod)
		else:
			for j in 3:
				k.put(Vector3(width*.382,.996+j*.164,.116),Vector3(.344,.109,.198),"625b58",k.rounded)
	window(width*.198,1.58,.027,1.25,1.09,id%2==1)
	for s in [-1,1]:
		k.put(Vector3(s*width*.42,2.78,.19),Vector3(.18,.18,.9),SILL,k.box,Vector3(-.73,0,0))

func park(w,d,offset,yaw,jeep):
	var p=d.CHOWK+offset
	var root=w.part(w,Vector3(p.x,0,p.y))
	root.rotation.y=-yaw
	var size=Vector2(1.68,3.68 if jeep else 4.56)
	var paint="d9d8cf"
	var panel=w.traffic_skin(root,size,paint)
	var a=Forms.new(root,83.)
	var end=size.y*.5
	var front=-.83 if jeep else -1.92
	var glass=a.material("333d48",.22,.34)
	a.put(Vector3(0,1.31,(end+front)/2),Vector3(1.56,.91,end-front-.15),glass,a.rounded)
	a.put(Vector3(0,1.813,(end+front)/2),Vector3(1.63,.16,end-front),paint,a.rounded)
	a.put(Vector3(0,.64,-end-.015),Vector3(1.56,.35,.07),GRILL,a.rounded)
	for s in [-1,1]:
		for z in [front+.13,.42,end-.17]:
			a.put(Vector3(s*.761,1.32,z),Vector3(.118,1.,.115),paint,a.rounded)
		a.put(Vector3(.53*s,.64,-end-.069),Vector3(.24,.24,.11),"c9beb0",a.egg)
		a.put(Vector3(s*.88,1.19,front+.29),Vector3(.151,.26,.14),GRILL,a.rounded)
		for j in [-1,1]:
			for r in [.68,.42,.23]:
				a.put(Vector3(s*(.85-.13*r),.337,j*(end-.59)),Vector3(r,.22,r),["24242a","7a7774","363538"][[.68,.42,.23].find(r)],a.rod,Vector3(0,0,PI*.5))
	for i in 7:
		a.put(Vector3((i-3)*.09,.629,-end-.065),Vector3(.04,.26,.021),"676466",a.rounded)
	for y in [.26,.366]:
		a.put(Vector3(0,y,-end-.041),Vector3(1.65,.09,.103),paint if y>.3 else GRILL,a.rounded)
	for side in [-1,1]:
		a.put(Vector3(side*.793,1.385,(front+end)*.5),Vector3(.02,.044,end-front-.27),GRILL)
		a.put(Vector3(side*.831,.933,.225),Vector3(.056,.05,.204),GRILL,a.rounded)
		for axle in [-1,1]:
			for i in 14:
				var p1=func(n):return Vector3(side*.844,.329+.42*sin(n*PI/14.),axle*(end-.59)+.414*cos(n*PI/14.))
				a.line(p1.call(i),p1.call(i+1),.034,paint)
	a.flush()
	d.lot.append({"node":root,"p":p,"home_pos":p,"home_angle":yaw,"size":size,"forward":Vector2.UP.rotated(yaw),
		"box":d.box(p,yaw,size),"stationary":true,"bike":false,"rick":false,"v":0.,"mass":1250.,
		"damage":[0,0,0,0],"finish":w.traffic_finish(root,panel,size),"hit":false})
