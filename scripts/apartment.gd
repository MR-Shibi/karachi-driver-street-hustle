extends RefCounted
const Forms=preload("res://scripts/forms.gd")
var plaster
const WOOD="693925"
const RAIL="412624"
const IRON="43324b"
const BLUE="1f365a"
const BLACK="171d26"
var k
var chalk
var cotton
var led
var keys
var fan
var room
var lamp
var screen
var van

func build(parent):
	room=Node3D.new()
	parent.add_child(room)
	room.name="Upstairs"
	room.position=Vector3(520,0,0)
	k=Forms.new(room)
	var drape=k.texture(preload("res://assets/surfaces/chadar.png"),.53,"414974")
	plaster=k.texture(preload("res://assets/surfaces/plaster.png"),3.6,"f5e9dc")
	chalk=k.texture(preload("res://assets/surfaces/plaster.png"),1.41,"e1d4c7")
	chalk.roughness=.32
	cotton=k.texture(preload("res://assets/surfaces/chadar.png"),.94)
	led=k.material("fef4cd",.38,0.,1.6)
	k.put(Vector3(0,-.065,.14),Vector3(4.38,.13,4.82),chalk)
	k.put(Vector3(0,2.97,.14),Vector3(4.38,.13,4.82),plaster)
	for s in [-1,1]:
		k.put(Vector3(2.16*s,1.46,.14),Vector3(.12,3.,4.88),plaster)
		k.put(Vector3(1.39*s,1.46,-2.1),Vector3(1.57,3.,.15),plaster)
		k.put(Vector3(1.61*s,.004,.11),Vector3(.035,.009,4.6),BLACK)
		k.put(Vector3(2.07*s,.064,.14),Vector3(.081,.13,4.78),"413630")
	k.put(Vector3(0,1.46,2.48),Vector3(4.38,3.,.12),plaster)
	k.put(Vector3(-2.075,1.55,.14),Vector3(.084,1.74,1.67),WOOD)
	k.put(Vector3(-2.019,1.55,.14),Vector3(.04,1.58,1.56),k.material("162137",.15,.32))
	for i in 5:
		k.put(Vector3(-1.99,1.55,i*.32-.51),Vector3(.02,1.55,.024),BLACK)
	for s in [-1,1]:
		for j in range(9):
			var z=.14+s*(.25+j*.094)
			k.put(Vector3(-1.893+.029*sin(j*3.1),1.42,z),Vector3(.13,2.8,.161),drape,k.rod)
			for y in [.25,.296,.71+.049*cos(.72*j),.748+.049*cos(.72*j),2.16,2.33]:
				k.put(Vector3(-1.903,y,z),Vector3(.171,.035,.173),"b6a890",k.rod)
	k.put(Vector3(0,2.598,-2.1),Vector3(1.3,.744,.15),plaster)
	k.put(Vector3(.592,1.114,-1.572),Vector3(.074,2.228,1.011),WOOD)
	for z in [-1.06,-1.88]:
		k.put(Vector3(.546,1.124,z),Vector3(.019,2.14,.038),"95583d")
	for j in range(7):
		k.put(Vector3(.55,.25+j*.294,-1.55),Vector3(.025,.239,.709),"804832",k.rounded)
	k.line(Vector3(.446,1.04,-1.22),Vector3(.616,1.04,-1.22),.029,"bfbcb6")
	k.put(Vector3(.439,1.04,-1.22),Vector3(.071,.084,.084),"d3c9b8",k.egg)
	k.line(Vector3(-1.56,.055,.38),Vector3(-1.984,.038,.48),.012,BLACK)
	k.line(Vector3(-1.984,.038,.48),Vector3(-2.014,.608,.51),.012,BLACK)
	k.put(Vector3(-2.03,.617,.51),Vector3(.141,.112,.076),"d7cabc",k.rounded)
	var under=k.contact(room,Vector3(1.06,1,1.72),.71)
	under.position=Vector3(-1.14,.018,-.19)
	bed()
	prototype_screen()
	passage()
	k.flush()
	k.lamp(Vector3(.38,2.38,.24),"ffcc99",4.65,.87,true)
	k.lamp(Vector3(-1.45,1.99,-.794),"ffac60",1.75,.37)
	lamp=k.lamp(Vector3(-1.12,1.02,.155),"91bfff",1.29,.143)
	k.lamp(Vector3(-1.79,1.47,.12),"80a2e9",1.93,.16)
	room.visible=false

func bed():
	k.place(Vector3(-1.141,0,.01))
	for s in [-1,1]:
		for j in [-1,1]:
			k.line(Vector3(.586*s,0,.998*j),Vector3(.586*s,.69,.998*j),.042,IRON)
		k.line(Vector3(.586*s,.327,-.996),Vector3(.586*s,.327,.996),.057,IRON)
		for i in range(16):
			var corner=func(n):return Vector3(-.586+n*.07325,.636-.091*sin(PI*n/8),.998*s)
			k.line(corner.call(i),corner.call(i+1),.025,IRON)
	k.put(Vector3(0,.342,0),Vector3(1.17,.086,1.97),"86352d",k.rounded)
	for j in range(42):
		k.put(Vector3(0,.342,j*.0468-.964),Vector3(1.176,.087,.019),"c09a61")
	k.put(Vector3(0,.452,0),Vector3(1.17,.162,1.985),cotton,k.rounded)
	k.put(Vector3(0,.603,-.821),Vector3(.936,.206,.369),cotton,k.rounded,Vector3(-.21,.06,0))
	k.put(Vector3(-.089,.604,.835),Vector3(.924,.173,.282),cotton,k.rounded,Vector3(.22,-.1,0))
	var folds=k.material("39333a")
	for i in range(11):
		k.put(Vector3(.18+i*.033,.558+.02*sin(i*2),.591-i*.024),Vector3(.34+i*.022,.116+.055*cos(i),.213),folds,k.egg,Vector3(.07,.13*i,-i*.04))
	var left=k.texture(preload("res://assets/surfaces/plaster.png"),.34,"37313a")
	# A softly draped throw beside the laptop, falling past the edge of the mattress.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 19:
		for i in 32:
			var u=i/31.
			var v=j/18.
			var x=.013+.751*u-.52*maxf(0.,u-.79)+.025*sin(v*11.)
			var z=.339+v*.58+.058*sin(u*8.)
			var y=.633+.023*sin(24.*u+v*3.)+.018*sin(v*17.-u*11.)+.022*cos(u*43.+v*11.)-.329*smoothstep(.762,1.,u)
			st.add_vertex(Vector3(x,y,z))
			if i and j:
				var a=j*32+i
				for id in [a-33,a-32,a,a-33,a,a-1]:
					st.add_index(id)
	st.generate_normals()
	left.cull_mode=BaseMaterial3D.CULL_DISABLED
	k.mesh_node(room,st.commit(),Vector3(-1.141,0,.01),Vector3.ONE,left)
	k.put(Vector3(-.177,.751,-1.46),Vector3(.873,1.5,.732),cotton,k.rounded)
	for i in range(4):
		var quilt=k.texture(preload("res://assets/surfaces/chadar.png"),.69,["876d59","762936","ad3442","e1d4bd"][i])
		k.put(Vector3(-.168,1.54+i*.161,-1.463),Vector3(.997-.071*i,.217,.672),quilt,k.rounded,Vector3(.054*i,.121*i,-.043))
	# Laptop on the mattress, one visible fan ring and mesh vents.
	k.put(Vector3(.018,.575,.239),Vector3(.448,.063,.321),BLACK,k.rounded)
	fan=Node3D.new()
	room.add_child(fan)
	fan.position=Vector3(-1.123,.579,.249)
	for i in range(12):
		var a=i*TAU/12
		var pt=func(t):return Vector3(.143*cos(t)+.018,.61,.239+.143*sin(t))
		k.line(pt.call(a),pt.call(a+TAU/12),.011,k.material("4bc8ff" if i<6 else "9e4eff",.5,0.,2.))
		k.put(Vector3(.018+(i-5.5)*.032,.577,.403),Vector3(.024,.016,.007),k.material("598dff" if i<6 else "a948ff",.3,0.,1.4))
		if i%2==0:
			k.mesh_node(fan,k.egg,Vector3(.074*sin(a),.032,.074*cos(a)),Vector3(.052,.009,.12),BLUE,Vector3(0,a+.28,0))
	k.put(Vector3(.018,.632,.221),Vector3(.415,.028,.266),"30313b",k.rounded)
	for j in 5:
		for i in 13:
			k.put(Vector3(.018+(i-6)*.028,.65,.184+.028*j),Vector3(.024,.009,.024),BLACK)
	k.put(Vector3(.018,.649,.128),Vector3(.11,.002,.061),"605e69",k.rounded)
	k.put(Vector3(.018,.777,.378),Vector3(.422,.258,.018),"252530",k.rounded,Vector3(.225,0,0))
	screen=k.material("17263e",.3,0.,.63)
	k.put(Vector3(.018,.777,.364),Vector3(.393,.226,.008),screen,k.box,Vector3(.225,0,0))
	for j in 11:
		k.put(Vector3(.103,.686+j*.016,.335+j*.0037),Vector3(.13-.022*(j%4),.004,.004),k.material(["58bce7","e8ad56","38ae97"][j%3],.55,0.,.9))
	k.line(Vector3(-.193,.601,.233),Vector3(-.631,.451,.312),.008,BLACK)
	k.line(Vector3(-.631,.451,.312),Vector3(-.806,.281,.41),.008,BLACK)
	k.put(Vector3(-.383,.554,.478),Vector3(.283,.033,.206),"d7d0c0",k.rounded,Vector3(0,.2,0))
	for i in 9:
		k.put(Vector3(-.387,.572,.411+.017*i),Vector3(.238,.001,.002),"89899a",k.box,Vector3(0,.2,0))
	k.put(Vector3(-.412,.578,.51),Vector3(.132,.016,.082),"51372d",k.rounded,Vector3(0,.12,0))
	k.put(Vector3(-.412,.588,.51),Vector3(.112,.005,.061),"342423",k.rounded,Vector3(0,.12,0))
	k.line(Vector3(-.277,.582,.39),Vector3(-.258,.58,.557),.009,"185980")
	keys=Node3D.new()
	room.add_child(keys)
	keys.position=Vector3(-1.52,.588,.48)
	k.mesh_node(keys,k.rounded,Vector3.ZERO,Vector3(.05,.026,.068),BLACK)
	k.mesh_node(keys,k.rod,Vector3(.057,0,0),Vector3(.023,.114,.023),"c6b286",Vector3(0,0,PI*.5))
	k.place(Vector3.ZERO)

func prototype_screen():
	# The tiny parking layout is modelled on the laptop, including the two players' bays.
	var panel=Node3D.new()
	room.add_child(panel)
	panel.transform=Transform3D(Basis(Vector3.RIGHT,.225)*Basis(Vector3.UP,PI),Vector3(-1.123,.778,.3615))
	var pen=Forms.new(panel)
	var paper=pen.material("ffdfa3",.7,0.,1.18)
	var mint=pen.material("55cebf",.7,0.,1.)
	var slate=pen.material("3f5268",.9,0.,.48)
	var sign_text=Label3D.new()
	panel.add_child(sign_text)
	sign_text.position=Vector3(.079,.076,.003)
	sign_text.text="PEHLA PLAYER"
	sign_text.font_size=44
	sign_text.pixel_size=.00051
	sign_text.outline_size=0
	sign_text.modulate=Color("ffdb90")
	for n in 3:
		pen.put(Vector3(.015+n*.066,-.009,.003),Vector3(.002,.112,.001),slate)
	pen.put(Vector3(.081,.046,.003),Vector3(.134,.003,.001),slate)
	pen.put(Vector3(.048,.006,.004),Vector3(.042,.064,.001),mint,pen.rounded)
	pen.put(Vector3(.048,.025,.005),Vector3(.038,.013,.001),slate)
	pen.put(Vector3(.048,-.011,.005),Vector3(.035,.008,.001),slate)
	for i in 6:
		pen.put(Vector3(.114,-.068+.021*i,.003),Vector3(.003,.01,.001),paper)
	pen.flush()
	van=Node3D.new()
	panel.add_child(van)
	van.position=Vector3(.114,-.054,.005)
	pen.mesh_node(van,pen.rounded,Vector3.ZERO,Vector3(.044,.082,.001),paper)
	pen.mesh_node(van,pen.rounded,Vector3(0,.023,.001),Vector3(.039,.012,.001),slate)
	pen.mesh_node(van,pen.rounded,Vector3(0,-.031,.001),Vector3(.035,.007,.001),slate)

func passage():
	# Hallway opens to the stair flight. Walk and camera use the same floor profile.
	k.put(Vector3(0,-.07,-4.51),Vector3(2.56,.14,4.88),chalk)
	k.put(Vector3(0,2.92,-4.52),Vector3(2.56,.1,5.5),plaster)
	for s in [-1,1]:
		k.put(Vector3(1.26*s,1.45,-4.55),Vector3(.112,3.,5.),plaster)
		k.put(Vector3(.77*s,.007,-4.51),Vector3(.08,.012,4.87),BLACK)
		k.put(Vector3(1.19*s,.056,-4.51),Vector3(.067,.114,4.87),BLACK)
		for j in 33:
			k.put(Vector3(.77*s,.015,-2.14-j*.143),Vector3(.048,.009,.048),"c69166",k.box,Vector3(0,.786,0))
		for j in 6:
			k.put(Vector3(s*(.669+j*.10),1.13,-6.68),Vector3(.021,2.26,.035),"91724e")
		for j in 4:
			k.put(Vector3(s*.91,.162+.65*j,-6.681),Vector3(.58,.032,.043),"91724e")
	for j in 12:
		k.put(Vector3(-1.11,1.42,-2.33-j*.117),Vector3(.232,2.82,.193),"772630" if j%2 else "641c27",k.rod)
	for j in 3:
		k.put(Vector3(0,2.841,-2.7-j*1.46),Vector3(1.64,.09,.937),"a38664")
		k.put(Vector3(0,2.77,-2.7-j*1.46),Vector3(.204,.04,.204),led,k.rod)
	k.put(Vector3(0,.025,-6.24),Vector3(1.28,.043,.698),"273a6a")
	var pot=Vector3(.85,0,-4.59)
	for s in [-1,1]:
		for j in [-1,1]:
			k.line(pot+Vector3(.183*s,0,.161*j),pot+Vector3(.14*s,.559,.121*j),.016,"2e506e")
			k.line(pot+Vector3(.14*s,.38,.139*j),pot+Vector3(.14*s,.38,-.139*j),.016,"2e506e")
	k.mesh_node(room,Forms.loft([[.465,.12,-.06,.06],[.53,.421,-.21,.21],[.616,.5,-.25,.25],[.717,.417,-.21,.21],[.779,.203,-.101,.101],[.86,.25,-.125,.125]]),pot,Vector3.ONE,"9a492e")
	k.put(pot+Vector3.UP*.617,Vector3(.509,.025,.509),"62321f",k.rod)
	k.put(pot+Vector3.UP*.87,Vector3(.24,.045,.24),k.material("c6bbaa",.24,.45),k.rod)
	k.lamp(Vector3(0,2.4,-4.66),"ffcd94",4.13,1.4)
	var marble=k.texture(preload("res://assets/surfaces/marble.png"),1.64)
	marble.roughness=.27
	for i in range(10):
		k.put(Vector3(-.925,.7,-7.15-i*.205),Vector3(.043,2.86,.029),"b78d5c")
	for i in 4:
		k.put(Vector3(-.92,.08+i*.46,-8.12),Vector3(.045,.036,2.16),"c6a361")
	k.put(Vector3(-.948,.858,-8.12),Vector3(.044,2.45,2.1),"6d543f")
	k.lamp(Vector3(-.74,.78,-8.4),"ffcf8d",2.4,.71)
	for s in [-1,1]:
		k.put(Vector3(.984*s,-.7,-9.92),Vector3(.125,7.27,6.01),plaster)
	k.put(Vector3(0,2.894,-9.92),Vector3(2.08,.17,6.01),plaster)
	k.put(Vector3(0,2.404,-6.68),Vector3(2.57,.478,.056),"725938")
	k.put(Vector3(0,-.52,-12.95),Vector3(2.1,7.2,.21),plaster)
	for i in range(16):
		var y=-.18*(i+1)
		var z=-7.10-i*.30
		k.put(Vector3(0,y-.103,z),Vector3(1.86,.206,.30),marble)
		k.put(Vector3(0,y,z+.136),Vector3(1.86,.02,.032),"514a4c")
		var p=Vector3(-.71,y,z)
		k.line(p,p+Vector3.UP*.97,.067,RAIL)
		for n in [ .147,.557,.759 ]:
			k.put(p+Vector3.UP*n,Vector3(.093,.173,.093),WOOD,k.egg)
	k.line(Vector3(-.71,.89,-6.96),Vector3(-.71,-2.,-11.76),.091,WOOD)
	k.put(Vector3(0,-2.988,-12.34),Vector3(2.02,.216,1.20),chalk)
	k.put(Vector3(0,-1.74,-12.798),Vector3(1.39,2.29,.084),"825736")
	for x in [-.504,.504]:
		k.put(Vector3(x,-1.78,-12.74),Vector3(.046,2.05,.052),"623a27")
	for y in [-2.74,-.784]:
		k.put(Vector3(0,y,-12.74),Vector3(1.01,.047,.052),"623a27")
	k.put(Vector3(.37,-1.71,-12.729),Vector3(.327,.04,.051),BLACK)
	k.lamp(Vector3(0,1.29,-7.67),"ffd3a2",4.,1.24)
	k.lamp(Vector3(.3,-.67,-12.13),"ffb675",4.,1.8)

static func floor_height(z):
	return clampf((z+6.95)*.60,-2.88,0.)
