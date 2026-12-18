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
var shirt
var jeans
var shadow
var keyring
var handover=0.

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
	shirt=k.texture(preload("res://assets/surfaces/plaster.png"),.32,"49444b")
	jeans=k.texture(preload("res://assets/surfaces/plaster.png"),.27,"2d3a50")
	for cloth in [shirt,jeans]:
		cloth.uv1_world_triplanar=false
		cloth.roughness=.92
	shadow=k.contact(body,Vector3(.68,1.,.42),.5)
	k.mesh_node(spine,Kit.loft([[-.08,.372,-.123,.129],[-.038,.396,-.142,.134],[.01,.361,-.126,.127],[.06,.373,-.122,.137],[.14,.352,-.105,.127],[.28,.377,-.12,.131],[.39,.421,-.134,.139],[.47,.457,-.116,.118],[.505,.393,-.094,.099],[.554,.173,-.081,.078]]),Vector3.ZERO,Vector3.ONE,shirt)
	k.put(Vector3(0,.554,0),Vector3(.148,.194,.142),SKIN,k.rod)
	var trim=k.texture(preload("res://assets/surfaces/plaster.png"),.11,"b39e83")
	trim.uv1_world_triplanar=false
	k.put(Vector3(0,.548,-.014),Vector3(.196,.074,.189),trim,k.rod)
	k.put(Vector3(0,.428,.137),Vector3(.044,.152,.011),"36313c",k.rounded,Vector3(-.12,0,0))
	for s in [-1,1]:
		# Pointed collar leaves, stitched along the outside edge.
		var flap=Kit.loft([[.436,.006,.148,.152,.122*s],[.481,.085,.124,.142,.108*s],[.513,.122,.092,.127,.089*s],[.563,.06,.046,.079,.068*s]],.56,14)
		k.mesh_node(spine,flap,Vector3.ZERO,Vector3.ONE,trim)
		k.line(Vector3(s*.073,.564,.061),Vector3(s*.15,.513,.108),.007,EDGE)
		k.line(Vector3(s*.15,.513,.108),Vector3(s*.123,.438,.15),.006,EDGE)
		for n in 4:
			k.put(Vector3(.093*s,.048+n*.028,.102),Vector3(.194,.011,.056),"38363e",k.egg,Vector3(0,s*.18,.14*s))
	for j in 3:
		k.put(Vector3(0,.393+j*.032,.151-j*.004),Vector3(.009,.009,.007),EDGE,k.egg)
	k.flush()
	neck=pivot(spine,Vector3(0,.685,.046))
	face()
	pack=pivot(spine,Vector3.ZERO)
	k=Kit.new(pack)
	k.mesh_node(pack,Kit.loft([[-.01,.26,-.25,-.148],[.023,.366,-.283,-.108],[.136,.39,-.291,-.108],[.395,.37,-.284,-.113],[.465,.339,-.268,-.123],[.501,.283,-.245,-.132],[.514,.19,-.221,-.14]],.5,24),Vector3.ZERO,Vector3.ONE,jeans)
	for i in 14:
		var grip=func(n):return Vector3(.07*cos(n*PI/14.),.493+.064*sin(n*PI/14.),-.183)
		k.line(grip.call(i),grip.call(i+1),.015,"161a25")
	for i in 24:
		var seam=func(n):return Vector3(.159*cos(n*PI/24.),.387+.103*sin(n*PI/24.),-.263)
		k.line(seam.call(i),seam.call(i+1),.008,"111725")
	k.put(Vector3(.125,.431,-.274),Vector3(.014,.056,.01),"aaa28b")
	k.put(Vector3(0,.308,-.299),Vector3(.094,.039,.014),"9d7047",k.rounded)
	for i in 3:
		k.put(Vector3(-.023+.023*i,.308,-.309),Vector3(.004,.022,.003),"402b26",k.box,Vector3(0,0,-.4))
	k.put(Vector3(0,.179,-.288),Vector3(.314,.277,.087),"283149",k.rounded)
	k.put(Vector3(0,.245,-.333),Vector3(.272,.013,.012),"0a1021")
	k.put(Vector3(.106,.223,-.342),Vector3(.014,.04,.009),"b49a71")
	for s in [-1,1]:
		k.put(Vector3(.182*s,.123,-.196),Vector3(.065,.19,.149),"232738",k.rounded)
		k.put(Vector3(.182*s,.212,-.196),Vector3(.071,.017,.154),"131724",k.rounded)
		k.line(Vector3(.142*s,.5,-.154),Vector3(.153*s,.533,.048),.049,"222635")
		k.line(Vector3(.153*s,.533,.048),Vector3(.155*s,.371,.119),.046,"242836")
		k.line(Vector3(.155*s,.371,.119),Vector3(.201*s,.133,-.022),.04,"242836")
		limbs(s)
	k.flush()
	keyring=k.mesh_node(hands[1],k.rounded,Vector3(-.031,-.062,.021),Vector3(.044,.067,.03),"ffb44c")
	k.mesh_node(keyring,k.rod,Vector3(0,-.8,0),Vector3(.36,.81,.43),"d5daea")
	keyring.visible=false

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
	var skin=k.material("fff0df",.67,0.,.035)
	skin.albedo_texture=preload("res://assets/surfaces/visage.png")
	k.mesh_node(neck,st.commit(),Vector3.ZERO,Vector3.ONE,skin)
	k.put(Vector3(0,.022,-.014),Vector3(.186,.245,.161),SKIN,k.egg)
	var hair=k.texture(preload("res://assets/surfaces/plaster.png"),.13,"211d21")
	hair.uv1_world_triplanar=false
	hair.roughness=.62
	k.mesh_node(neck,Kit.loft([[-.048,.131,-.091,-.056],[-.006,.181,-.121,.008],[.053,.208,-.136,.065],[.105,.21,-.113,.094],[.143,.184,-.081,.103],[.166,.119,-.042,.085,-.01],[.172,.07,-.018,.051,-.018]],.94,30),Vector3.ZERO,Vector3.ONE,hair)
	k.put(Vector3(0,.126,.031),Vector3(.205,.102,.158),HAIR,k.egg,Vector3(-.12,0,.113))
	for s in [-1,1]:
		k.put(Vector3(.093*s,.005,.003),Vector3(.038,.064,.026),SKIN,k.egg)
		k.put(Vector3(.094*s,.006,.014),Vector3(.02,.037,.01),"864630",k.egg)
		k.line(Vector3(.082*s,.079,.026),Vector3(.074*s,-.061,.026),.023,HAIR)
		k.line(Vector3(.076*s,-.05,.034),Vector3(.046*s,-.109,.054),.028,HAIR)
	k.mesh_node(neck,Kit.loft([[-.144,.054,.041,.082],[-.13,.109,.021,.105],[-.093,.138,-.006,.099],[-.061,.152,-.021,.074]],.96),Vector3.ZERO,Vector3.ONE,HAIR)
	# Short swept locks, tapered at the brow and temples.
	for i in 46:
		var f=i/45.
		var loc=Vector3(-.092+.167*f,.099+.026*sin(f*PI)+.012*f,.063+.023*sin(f*PI))
		var hue=["1a171c","2b2529","241f23","352e2c"][i%4]
		k.put(loc,Vector3(.029,.082,.038),hair,k.egg,Vector3(-.72,.25,-.95))
		for j in 5:
			var strand=func(n):return loc+Vector3(-.03+.012*n,-.023+.011*n+.011*sin(n*PI/5.+f),.031-.006*n+.007*sin(n*PI/5.))
			k.line(strand.call(j),strand.call(j+1),.0025,hue)
	for i in 36:
		var t=i/35.*2.-1.
		var x=.056*t
		var end=Vector3(x,-.137+.02*t*t+.005*sin(i*65.),.082+.013*(1.-t*t))
		k.line(end+Vector3(t*.008,.039,.006),end,.006,["1f191d","281f20","2b2528"][i%3])
	k.flush()

func limbs(s):
	var hip=pivot(body,Vector3(.097*s,.881,0))
	var knee=pivot(hip,Vector3(0,-.418,0))
	hips.append(hip)
	knees.append(knee)
	var k=Kit.new(hip)
	k.mesh_node(hip,Kit.loft([[-.477,.113,-.054,.06],[-.411,.144,-.071,.087],[-.31,.148,-.089,.081],[-.12,.181,-.113,.111],[.019,.196,-.123,.105],[.093,.177,-.104,.088]]),Vector3.ZERO,Vector3.ONE,jeans)
	k.mesh_node(knee,Kit.loft([[-.393,.126,-.077,.052],[-.366,.136,-.072,.071],[-.335,.115,-.058,.065],[-.152,.145,-.097,.075],[.007,.138,-.077,.082],[.044,.116,-.059,.064]]),Vector3.ZERO,Vector3.ONE,jeans)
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
	k.mesh_node(arm,Kit.loft([[-.229,.135,-.071,.074],[-.179,.143,-.083,.085],[-.04,.166,-.086,.089],[.034,.139,-.071,.068],[.071,.066,-.031,.04]]),Vector3.ZERO,Vector3.ONE,shirt)
	k.mesh_node(arm,k.rod,Vector3(0,-.218,0),Vector3(.149,.031,.166),EDGE)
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
	phase+=dt*(8.6 if moving else 2.6) if motion or moving else 0.
	shadow.visible=not seated and not drive
	var sway=sin(phase)
	handover=maxf(0.,handover-dt)
	keyring.visible=handover>.43 and not drive and not seated
	pack.visible=not seated and not drive
	spine.rotation=Vector3(.315 if seated else (-.07 if drive else (.079 if moving else .023)),.095*sway if moving else 0.,.024*sway if moving else 0.)
	neck.rotation=Vector3(.238+.03*sway if seated else .025*sway,-.052*sway if moving else 0.,0.)
	spine.position.y=.925+.004*sway+(.032*absf(sway)-.025 if moving else 0.)
	for i in range(2):
		var s=i*2-1
		var swing=sway*s if moving else 0.
		hips[i].rotation=Vector3(-1.46 if seated or drive else -.49*swing-.17*maxf(0.,cos(phase)*s),0,0)
		knees[i].rotation=Vector3(1.24 if drive else .05+.77*maxf(0.,cos(phase)*s) if moving else .06,0,0)
		if seated:
			hips[i].rotation.y=s*.79
			knees[i].rotation=Vector3(.21,0,-s*2.39)
		shoes[i].visible=not seated
		shoes[i].rotation.x=-hips[i].rotation.x-knees[i].rotation.x+.26*maxf(0.,swing) if moving else 0.
		shoulders[i].rotation=Vector3(-.71 if seated else (-.38 if drive else .33*swing),0,.071*s)
		elbows[i].rotation=Vector3(-1.29 if drive else (-.696 if seated else (-.31-.14*swing if moving else -.137)),0,-.37*s if seated or drive else 0.)
		hands[i].rotation.x=-.23+sin(phase*6+i)*.073 if seated else 0.
	if handover>0. and not seated and not drive:
		var reach=sin(handover*PI)
		shoulders[1].rotation.x=-1.21*reach
		elbows[1].rotation.x=-.21-.38*reach
		hands[1].rotation.x=.56*reach
