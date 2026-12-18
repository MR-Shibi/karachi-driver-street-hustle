extends RefCounted
## Local +Z is forward. Articulated hips, knees, spine, neck, shoulders and elbows.
const Kit=preload("res://scripts/forms.gd")
const POLO="43414b"
const EDGE="a79371"
const DENIM="252f43"
const HAIR="211c20"
const SKIN="b6724c"
var body
var spine
var pack
var neck
var hips=[]
var knees=[]
var shoulders=[]
var elbows=[]
var hands=[]
var shoes=[]
var phase=0.

func pivot(parent,p):
	var joint=Node3D.new()
	parent.add_child(joint)
	joint.position=p
	return joint

func build(parent):
	body=pivot(parent,Vector3.ZERO)
	body.name="Student"
	spine=pivot(body,Vector3(0,.925,0))
	var k=Kit.new(spine)
	k.mesh_node(spine,Kit.loft([[-.08,.372,-.123,.129],[-.038,.396,-.142,.134],[.01,.361,-.126,.127],[.06,.373,-.122,.137],[.14,.352,-.105,.127],[.28,.377,-.12,.131],[.39,.421,-.134,.139],[.47,.457,-.116,.118],[.505,.393,-.094,.099],[.554,.173,-.081,.078]]),Vector3.ZERO,Vector3.ONE,POLO)
	k.put(Vector3(0,.549,0),Vector3(.135,.184,.128),SKIN,k.rod)
	for s in [-1,1]:
		k.put(Vector3(s*.065,.505,.073),Vector3(.063,.013,.143),EDGE,k.rounded,Vector3(.61,s*.22,.04))
		k.line(Vector3(s*.086,.536,.059),Vector3(s*.061,.541,-.06),.017,EDGE)
	for j in 3:
		k.put(Vector3(0,.411+j*.026,.141-j*.007),Vector3(.009,.009,.007),EDGE,k.egg)
	k.flush()
	neck=pivot(spine,Vector3(0,.685,.046))
	face()
	pack=pivot(spine,Vector3.ZERO)
	k=Kit.new(pack)
	k.put(Vector3(0,.254,-.192),Vector3(.384,.525,.188),"192336",k.rounded)
	k.put(Vector3(0,.179,-.288),Vector3(.314,.277,.087),"283149",k.rounded)
	k.put(Vector3(0,.245,-.333),Vector3(.272,.013,.012),"0a1021")
	k.put(Vector3(.106,.223,-.342),Vector3(.014,.04,.009),"b49a71")
	for s in [-1,1]:
		k.line(Vector3(.142*s,.5,-.154),Vector3(.153*s,.533,.048),.049,"222635")
		k.line(Vector3(.153*s,.533,.048),Vector3(.155*s,.371,.119),.046,"242836")
		k.line(Vector3(.155*s,.371,.119),Vector3(.201*s,.133,-.022),.04,"242836")
		limbs(s)
	k.flush()

func face():
	var k=Kit.new(neck)
	# Continuous curved facial surface with eye sockets, cheeks, nose and jaw.
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COLS=44
	const ROWS=46
	for j in ROWS+1:
		var v=float(j)/ROWS
		var jaw=smoothstep(.59,1.,v)
		for i in COLS+1:
			var u=float(i)/COLS
			var angle=asin((u-.5)*1.94)
			var x=sin(angle)*(.091-.033*jaw)
			var y=.116-.225*v
			var z=.011+.102*cos(angle)-.014*pow(2.*v-1.,2)+.036*jaw*(1.-cos(angle))
			z+=.032*exp(-pow(x/.017,2)-pow((v-.606)/.137,2))
			z-=.009*exp(-pow((absf(x)-.035)/.021,2)-pow((v-.427)/.058,2))
			z+=.008*exp(-pow((absf(x)-.048)/.025,2)-pow((v-.574)/.105,2))
			z+=.006*exp(-pow(x/.033,2)-pow((v-.802)/.041,2))
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(x,y,z))
			if j>0 and i>0:
				var r=j*(COLS+1)+i
				for n in [r-COLS-2,r-COLS-1,r,r-COLS-2,r,r-1]:
					st.add_index(n)
	st.generate_normals()
	var skin=k.material("f4e6db")
	skin.albedo_texture=preload("res://assets/surfaces/visage.png")
	k.mesh_node(neck,st.commit(),Vector3.ZERO,Vector3.ONE,skin)
	k.put(Vector3(0,.022,-.014),Vector3(.186,.245,.161),SKIN,k.egg)
	k.put(Vector3(0,.064,-.044),Vector3(.201,.222,.169),HAIR,k.egg)
	k.put(Vector3(0,.126,.031),Vector3(.205,.102,.158),HAIR,k.egg,Vector3(-.12,0,.113))
	for s in [-1,1]:
		k.put(Vector3(.093*s,.005,.003),Vector3(.038,.064,.026),SKIN,k.egg)
		k.put(Vector3(.094*s,.006,.014),Vector3(.02,.037,.01),"864630",k.egg)
		k.line(Vector3(.082*s,.079,.026),Vector3(.074*s,-.061,.026),.023,HAIR)
		k.line(Vector3(.076*s,-.05,.034),Vector3(.046*s,-.109,.054),.028,HAIR)
	k.mesh_node(neck,Kit.loft([[-.144,.054,.041,.082],[-.13,.109,.021,.105],[-.093,.138,-.006,.099],[-.061,.152,-.021,.074]],.96),Vector3.ZERO,Vector3.ONE,HAIR)
	for i in 22:
		var a=i/21.
		k.put(Vector3(-.084+.157*a,.103+.029*sin(a*PI),.068+.016*sin(a*PI)),Vector3(.043,.078,.049),["1a171c","272125","241f23"][i%3],k.egg,Vector3(-.32,0,-.78))
	k.flush()

func limbs(s):
	var hip=pivot(body,Vector3(.097*s,.881,0))
	var knee=pivot(hip,Vector3(0,-.418,0))
	hips.append(hip)
	knees.append(knee)
	var k=Kit.new(hip)
	k.mesh_node(hip,Kit.loft([[-.477,.113,-.054,.06],[-.411,.144,-.071,.087],[-.31,.148,-.089,.081],[-.12,.181,-.113,.111],[.019,.196,-.123,.105],[.093,.177,-.104,.088]]),Vector3.ZERO,Vector3.ONE,DENIM)
	k.mesh_node(knee,Kit.loft([[-.393,.126,-.077,.052],[-.366,.136,-.072,.071],[-.335,.115,-.058,.065],[-.152,.145,-.097,.075],[.007,.138,-.077,.082],[.044,.116,-.059,.064]]),Vector3.ZERO,Vector3.ONE,DENIM)
	var shoe=pivot(knee,Vector3(0,-.391,.047))
	shoes.append(shoe)
	k.mesh_node(shoe,k.rounded,Vector3(0,-.046,0),Vector3(.142,.044,.273),"c6bfb2")
	k.mesh_node(shoe,k.egg,Vector3.ZERO,Vector3(.148,.124,.277),"20212b")
	for i in 4:
		k.mesh_node(shoe,k.rounded,Vector3(0,.059,.015+i*.014),Vector3(.081,.008,.009),"706f74")
	var arm=pivot(spine,Vector3(s*.214,.443,0))
	var elbow=pivot(arm,Vector3(0,-.307,0))
	shoulders.append(arm)
	elbows.append(elbow)
	k.mesh_node(arm,Kit.loft([[-.229,.135,-.071,.074],[-.179,.143,-.083,.085],[-.04,.166,-.086,.089],[.034,.139,-.071,.068],[.071,.066,-.031,.04]]),Vector3.ZERO,Vector3.ONE,POLO)
	k.mesh_node(arm,k.rod,Vector3(0,-.22,0),Vector3(.149,.012,.159),EDGE)
	k.mesh_node(arm,k.egg,Vector3(0,-.254,0),Vector3(.111,.217,.112),SKIN)
	k.mesh_node(elbow,Kit.loft([[-.281,.068,-.031,.035],[-.217,.073,-.032,.038],[-.104,.101,-.048,.053],[-.046,.109,-.053,.054],[.01,.095,-.046,.047]]),Vector3.ZERO,Vector3.ONE,SKIN)
	var hand=pivot(elbow,Vector3(0,-.269,0))
	hands.append(hand)
	k.mesh_node(hand,k.egg,Vector3(0,-.038,0),Vector3(.084,.107,.054),SKIN)
	for i in range(4):
		k.mesh_node(hand,k.egg,Vector3((i-1.5)*.018,-.094,.006),Vector3(.018,.065-.008*absf(i-1.),.021),SKIN)
	k.mesh_node(hand,k.egg,Vector3(-s*.043,-.044,.011),Vector3(.026,.065,.032),SKIN,Vector3(0,0,-s*.38))

func animate(mode,dt,motion=true):
	var seated=mode=="work"
	var drive=mode=="drive"
	var moving=mode=="walk"
	phase+=dt*(8.6 if moving else 2.6) if motion else 0.
	var sway=sin(phase)
	pack.visible=not seated and not drive
	spine.rotation.x=.17 if seated else (-.07 if drive else .023)
	neck.rotation.x=.28+.03*sway if seated else .025*sway
	spine.position.y=.925+.004*sway
	for i in range(2):
		var s=i*2-1
		var swing=sway*s if moving else 0.
		hips[i].rotation=Vector3(-1.46 if seated or drive else -.47*swing,0,0)
		knees[i].rotation=Vector3(1.24 if drive else .05+.57*maxf(0.,-cos(phase)*s) if moving else .06,0,0)
		if seated:
			hips[i].rotation.y=s*.79
			knees[i].rotation=Vector3(.21,0,-s*2.39)
		shoes[i].visible=not seated
		shoulders[i].rotation=Vector3(-.38 if seated or drive else .33*swing,0,.071*s)
		elbows[i].rotation=Vector3(-1.29 if drive else (-.78 if seated else -.137),0,-.37*s if seated or drive else 0.)
		hands[i].rotation.x=-.23+sin(phase*6+i)*.073 if seated else 0.
