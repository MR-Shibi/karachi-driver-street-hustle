extends RefCounted
## Local +Z is forward. Articulated hips, knees, spine, neck, shoulders and elbows.
const Gait=preload("res://scripts/gait.gd")
const Kit=preload("res://scripts/forms.gd")
const POLO="43414b"
const EDGE="a79371"
const DENIM="252f43"
const HAIR="211c20"
const SKIN="b6724c"
var female=false
var portrait
var hem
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
var stride=0.
var shirt
var jeans
var shadow
var keyring
var handover=0.
var eyelids=[]
var blink_clock=0.

func pivot(parent,p):
	var joint=Node3D.new()
	parent.add_child(joint)
	joint.position=p
	return joint

func build(parent,as_woman=false):
	female=as_woman
	body=pivot(parent,Vector3.ZERO)
	body.name="Student"
	spine=pivot(body,Vector3(0,.925,0))
	var k=Kit.new(spine)
	shirt=k.texture(preload("res://assets/surfaces/plaster.png"),.32,"116567" if female else "49444b")
	jeans=k.texture(preload("res://assets/surfaces/plaster.png"),.27,"2d3a50")
	for cloth in [shirt,jeans]:
		cloth.uv1_world_triplanar=false
		cloth.roughness=.92
	shadow=k.contact(body,Vector3(.68,1.,.42),.5)
	k.mesh_node(spine,Kit.loft([[-.08,.372,-.123,.129],[-.038,.39,-.142,.134],[-.012,.379,-.131,.123],[.013,.394,-.127,.137],[.035,.364,-.119,.128],[.06,.373,-.122,.134],[.14,.352,-.105,.127],[.28,.377,-.12,.131],[.39,.421,-.134,.139],[.47,.457,-.116,.118],[.505,.393,-.094,.099],[.554,.173,-.081,.078]],.93,24,true,true,true),Vector3.ZERO,Vector3.ONE,shirt)
	k.mesh_node(spine,Kit.loft([[.492,.179,-.091,.082],[.548,.136,-.065,.064],[.584,.121,-.06,.062],[.633,.132,-.064,.076],[.689,.159,-.06,.086]],.95,24,true,true,true),Vector3.ZERO,Vector3.ONE,"a56442")
	var trim=k.texture(preload("res://assets/surfaces/plaster.png"),.11,"b39e83")
	trim.uv1_world_triplanar=false
	k.mesh_node(spine,Kit.loft([[.507,.243,-.115,.118],[.524,.201,-.104,.097],[.551,.166,-.087,.083],[.564,.158,-.079,.072]],.87,28,false,false,true),Vector3.ZERO,Vector3.ONE,trim)
	k.mesh_node(spine,Kit.loft([[.493,.242,-.106,.105],[.51,.25,-.112,.114],[.518,.214,-.102,.11]],.83,28,false,false,true),Vector3.ZERO,Vector3.ONE,"3c3941")
	k.put(Vector3(0,.424,.132),Vector3(.031,.111,.008),"36313c",k.rounded,Vector3(-.12,0,0))
	for s in [-1,1]:
		# Pointed collar leaves, stitched along the outside edge.
		var flap=Kit.loft([[.445,.006,.113,.12,.086*s],[.482,.079,.094,.119,.073*s],[.516,.095,.067,.113,.072*s],[.552,.051,.045,.077,.056*s]],.56,14)
		k.mesh_node(spine,flap,Vector3.ZERO,Vector3.ONE,trim)
		k.line(Vector3(s*.033,.546,.074),Vector3(s*.017,.492,.118),.004,EDGE)
		k.line(Vector3(s*.12,.513,.079),Vector3(s*.089,.461,.115),.006,EDGE)
	for j in 3:
		k.put(Vector3(0,.385+j*.031,.141-j*.003),Vector3(.009,.009,.007),EDGE,k.egg)
	k.flush()
	neck=pivot(spine,Vector3(0,.701,.027))
	if female:
		parent.portraits.build(parent,neck,8,"c18a60")
		portrait=neck.get_meta("head")
		portrait.position=Vector3(0,-.018,.002)
		portrait.scale=Vector3.ONE*1.04
		# Teal kurta with an embroidered hem and a draped, copper-coloured scarf.
		var cloth=Kit.new(spine)
		hem=pivot(spine,Vector3.ZERO)
		cloth.mesh_node(hem,Kit.loft([[-.284,.506,-.196,.213],[-.19,.492,-.186,.194],[-.048,.431,-.166,.157],[.10,.387,-.142,.147],[.19,.37,-.125,.129]],.89,24,true,true,true),Vector3.ZERO,Vector3.ONE,shirt)
		for edge in [-.271,-.244]:
			cloth.mesh_node(hem,Kit.loft([[edge,.514,-.201,.218],[edge+.008,.514,-.201,.218]],.89,24),Vector3.ZERO,Vector3.ONE,"d4b375")
		cloth.mesh_node(spine,Kit.loft([[.137,.102,.126,.164,-.127],[.291,.113,.117,.187,-.101],[.431,.151,.112,.179,-.055],[.524,.177,.061,.171,.03]],.7,18),Vector3.ZERO,Vector3.ONE,"c18a60")
	else:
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
		# Flat webbing curves over the shoulder and returns to the bag.
		var route=[Vector3(.133*s,.416,-.14),Vector3(.149*s,.517,-.055),Vector3(.146*s,.524,.046),Vector3(.144*s,.477,.101),Vector3(.145*s,.362,.119),Vector3(.17*s,.185,.07),Vector3(.204*s,.136,-.008),Vector3(.17*s,.099,-.154)]
		for j in range(1,route.size()):
			var edge=route[j]-route[j-1]
			var span=edge.length()
			var turn=Vector3(atan2(edge.z,edge.y),0,-asin(edge.x/span))
			k.put((route[j]+route[j-1])*.5,Vector3(.047,span+.011,.016),"222738",k.box,turn)
		k.put(Vector3(s*.147,.351,.129),Vector3(.055,.042,.015),"10161f",k.rounded)
		k.put(Vector3(s*.147,.351,.139),Vector3(.038,.019,.007),"46515c",k.box)
		k.put(Vector3(s*.155,.315,.119),Vector3(.022,.056,.014),"303849",k.box,Vector3(.2,0,s*.15))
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
			var x=sin(angle)*(.092-.025*jaw)
			var y=.116-.227*v+.018*jaw*pow(sin(angle),2)
			var z=.011+.102*cos(angle)-.014*pow(2.*v-1.,2)+.036*jaw*(1.-cos(angle))
			z+=.024*exp(-pow(x/.018,2)-pow((v-.622)/.128,2))
			z-=.005*exp(-pow((absf(x)-.035)/.021,2)-pow((v-.427)/.058,2))
			z+=.008*exp(-pow((absf(x)-.048)/.025,2)-pow((v-.574)/.105,2))
			z+=.006*exp(-pow(x/.033,2)-pow((v-.802)/.041,2))
			z+=.006*exp(-pow((absf(x)-.014)/.007,2)-pow((v-.668)/.032,2))
			z+=.005*exp(-pow(x/.031,2)-pow((v-.916)/.053,2))
			z+=.005*exp(-pow((absf(x)-.035)/.028,2)-pow((v-.33)/.055,2))
			st.set_uv(Vector2(u,v))
			st.add_vertex(Vector3(x,y,z))
			if j>0 and i>0:
				var r=j*(COLS+1)+i
				for n in [r-COLS-2,r-COLS-1,r,r-COLS-2,r,r-1]:
					st.add_index(n)
	st.generate_normals()
	var skin=k.material("fff0df",.67,0.,.035)
	skin.texture_repeat=false
	skin.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	skin.albedo_texture=preload("res://assets/surfaces/visage.png")
	k.mesh_node(neck,st.commit(),Vector3.ZERO,Vector3.ONE,skin)
	# Pivot at the upper eyelid, with the lash following the curved eye surface.
	for side in [-1.,1.]:
		var lid=pivot(neck,Vector3(side*.036,.027,.102))
		eyelids.append(lid)
		lid.rotation.y=side*.42
		k.mesh_node(lid,k.egg,Vector3(0,-.008,.0),Vector3(.041,.019,.008),"b26e4b")
		k.mesh_node(lid,k.egg,Vector3(0,-.013,.0028),Vector3(.035,.0018,.0025),"472b20")
		lid.hide()
	k.put(Vector3(0,.022,-.014),Vector3(.186,.245,.161),SKIN,k.egg)
	var hair=k.texture(preload("res://assets/surfaces/plaster.png"),.13,"211d21")
	hair.uv1_world_triplanar=false
	hair.roughness=.94
	k.mesh_node(neck,Kit.loft([[-.048,.131,-.091,-.056],[-.006,.181,-.121,.008],[.053,.208,-.136,.065],[.105,.199,-.108,.079],[.132,.18,-.086,.091],[.149,.146,-.066,.081,-.005],[.158,.108,-.048,.07,-.011],[.164,.073,-.032,.057,-.015],[.167,.026,-.01,.041,-.019]],.94,30,true,true,true),Vector3.ZERO,Vector3.ONE,hair)
	k.put(Vector3(-.007,.123,.023),Vector3(.202,.085,.147),HAIR,k.egg,Vector3(-.18,0,.113))
	for s in [-1,1]:
		k.put(Vector3(.093*s,.005,.003),Vector3(.038,.064,.026),SKIN,k.egg)
		k.put(Vector3(.094*s,.006,.014),Vector3(.017,.032,.009),"894c34",k.egg)
		for i in 8:
			var a=PI*i/8.
			var b=PI*(i+1)/8.
			k.line(Vector3(s*(.092+.012*sin(a)),.006+.025*cos(a),.011),Vector3(s*(.092+.012*sin(b)),.006+.025*cos(b),.011),.006,SKIN)
		k.put(Vector3(.008*s,-.034,.128),Vector3(.007,.0024,.003),"633422",k.egg)
		k.put(Vector3(.081*s,.025,.028),Vector3(.02,.111,.034),HAIR,k.egg,Vector3(.03,0,-s*.06))
		# Bridge the hairline and beard into the temples in profile.
		k.put(Vector3(.088*s,.043,.019),Vector3(.023,.087,.061),"2b2221",k.egg,Vector3(.38,0,-s*.07))
		k.put(Vector3(.079*s,-.029,.035),Vector3(.018,.081,.037),"372925",k.egg,Vector3(-.38,s*.21,-s*.18))
		for j in 7:
			var a=j/6.
			k.line(Vector3(s*(.094-.023*a),.063,.017+.063*a),Vector3(s*(.082-.017*a),.105+.018*a,-.047+.098*a),.004,["271f20","312623","19171a"][j%3])
	# A short tapered beard follows the lower cheeks and returns under the chin.
	k.mesh_node(neck,Kit.loft([[-.121,.051,.036,.08],[-.113,.087,.008,.097],[-.10,.117,-.009,.098],[-.081,.129,-.023,.089],[-.057,.147,-.024,.071],[-.023,.163,-.014,.047],[-.006,.166,.012,.041]],.92,32,true,true,true),Vector3.ZERO,Vector3.ONE,hair)
	# Tapered locks follow the parting. Keep the forehead and hairline visible.
	var tuft=Kit.loft([[-.039,.002,-.004,.003,-.024],[-.023,.021,-.013,.012,-.013],[.0,.034,-.024,.019],[.022,.027,-.022,.013,.015],[.032,.014,-.016,.0,.028],[.035,.001,-.014,-.011,.042]],.86,12,true,true,true)
	for i in 26:
		var f=i/25.
		var x=-.094+.179*f
		var sweep=sin(f*PI)
		var loc=Vector3(x*.83,.102+.028*sweep+.006*sin(11*f),.04+.045*sweep+.003*sin(31*f))
		var turn=-.71-.22*sweep+.23*sin(i*15.)
		k.put(loc,Vector3(.56,.61+.17*sweep,.75),hair,tuft,Vector3(-.31,.31,turn*.21))
		var curl=Vector3(.012,.019+.004*sweep,-.012)
		for j in 5:
			var strand=func(n):
				var u=.2*n
				return loc+curl*(2.*u-1.)+Vector3(.008*sin(PI*u),.004*sin(PI*u),.012*sin(PI*u))
			k.line(strand.call(j),strand.call(j+1),.0012,["20191b","281f20","302625"][i%3])
	k.flush()

func limbs(s):
	var hip=pivot(body,Vector3(.097*s,.881,0))
	var knee=pivot(hip,Vector3(0,-.418,0))
	hips.append(hip)
	knees.append(knee)
	var k=Kit.new(hip)
	k.mesh_node(hip,Kit.loft([[-.477,.113,-.054,.06],[-.411,.144,-.071,.087],[-.31,.148,-.089,.081],[-.12,.181,-.113,.111],[.019,.196,-.123,.105],[.093,.177,-.104,.088]],.93,24,true,true,true),Vector3.ZERO,Vector3.ONE,jeans)
	k.mesh_node(knee,Kit.loft([[-.393,.126,-.077,.052],[-.366,.136,-.072,.071],[-.335,.115,-.058,.065],[-.152,.145,-.097,.075],[.007,.138,-.077,.082],[.044,.116,-.059,.064]],.93,24,true,true,true),Vector3.ZERO,Vector3.ONE,jeans)
	var shoe=pivot(knee,Vector3(0,-.391,0))
	shoes.append(shoe)
	k.mesh_node(shoe,k.rounded,Vector3(0,-.046,.047),Vector3(.142,.044,.273),"c6bfb2")
	k.mesh_node(shoe,Kit.loft([[-.028,.139,-.084,.18],[.013,.141,-.083,.181],[.032,.131,-.081,.169],[.055,.127,-.08,.093],[.082,.121,-.074,.032]],.75,22,true,true,true),Vector3.ZERO,Vector3.ONE,"20212b")
	k.mesh_node(shoe,k.rounded,Vector3(0,-.025,.047),Vector3(.143,.01,.274),"848089")
	for i in 4:
		k.mesh_node(shoe,k.rounded,Vector3(0,.075-i*.004,.017+i*.015),Vector3(.081,.008,.009),"706f74")
	var arm=pivot(spine,Vector3(s*.201,.437,0))
	var elbow=pivot(arm,Vector3(0,-.307,0))
	shoulders.append(arm)
	elbows.append(elbow)
	k.mesh_node(arm,Kit.loft([[-.225,.13,-.067,.067],[-.179,.143,-.083,.085],[-.04,.166,-.086,.089],[.034,.139,-.071,.068],[.071,.066,-.031,.04]],.93,24,true,true,true),Vector3.ZERO,Vector3.ONE,shirt)
	k.mesh_node(arm,k.rod,Vector3(0,-.222,0),Vector3(.138,.013,.142),EDGE)
	k.mesh_node(arm,k.rod,Vector3(0,-.207,0),Vector3(.139,.005,.143),"6f615a")
	k.mesh_node(knee,k.rod,Vector3(0,-.351,-.002),Vector3(.135,.024,.136),"273349")
	if s<0:
		k.mesh_node(elbow,k.rod,Vector3(0,-.232,0),Vector3(.081,.027,.085),"281e1d")
		k.mesh_node(elbow,k.rod,Vector3(s*.041,-.232,0),Vector3(.044,.014,.044),k.material("c8ac7a",.26,.62),Vector3(0,0,PI*.5))
		k.mesh_node(elbow,k.rod,Vector3(s*.05,-.232,0),Vector3(.036,.009,.036),"19242c",Vector3(0,0,PI*.5))
	k.mesh_node(arm,Kit.loft([[-.347,.052,-.026,.026],[-.317,.092,-.044,.046],[-.284,.102,-.052,.052],[-.235,.111,-.059,.061],[-.201,.109,-.053,.056]],.96,24,true,true,true),Vector3.ZERO,Vector3.ONE,SKIN)
	k.mesh_node(elbow,Kit.loft([[-.281,.068,-.031,.035],[-.217,.073,-.032,.038],[-.104,.101,-.048,.053],[-.046,.106,-.052,.054],[.002,.098,-.048,.049],[.043,.062,-.03,.031]],.93,24,true,true,true),Vector3.ZERO,Vector3.ONE,SKIN)
	var hand=pivot(elbow,Vector3(0,-.269,0))
	hands.append(hand)
	k.mesh_node(hand,k.egg,Vector3(0,-.038,0),Vector3(.082,.113,.053),SKIN)
	for i in range(4):
		k.mesh_node(hand,k.egg,Vector3(s*(i-1.5)*.018,-.094,.009),Vector3(.0195,.072-.009*absf(i-1.),.021),SKIN,Vector3(-.2-.06*i,0,s*.03*i))
		k.mesh_node(hand,k.egg,Vector3(s*(i-1.5)*.017,-.122+.005*absf(i-1.),.025),Vector3(.017,.038,.018),SKIN,Vector3(-.74,0,0))
	k.mesh_node(hand,k.egg,Vector3(-s*.043,-.044,.011),Vector3(.026,.065,.032),SKIN,Vector3(0,0,-s*.38))

func close_eyes(t):
	for lid in eyelids:
		lid.visible=t>.06
		lid.scale.y=maxf(.025,t)

func animate(mode,dt,motion=true,metres=-1.):
	if motion:
		blink_clock+=dt
	var blink=fmod(blink_clock,8.71)
	close_eyes(clampf(1.-minf(absf(blink-3.26),absf(blink-7.93))/.088,0.,1.) if motion else 0.)
	var seated=mode=="work"
	var drive=mode=="drive"
	var moving=mode=="walk"
	if female:
		hem.visible=not drive and not seated
		preload("res://scripts/portraits.gd").express(portrait,blink_clock,false)
	if moving:
		phase=fposmod(phase+(metres if metres>=0. else dt*2.08)*TAU/Gait.LENGTH,TAU)
	elif motion and stride<=0.:
		phase=fposmod(phase+dt*2.6,TAU)
	stride=move_toward(stride,1. if moving else 0.,dt*12.)
	if seated or drive or dt==0.:
		stride=0.
	shadow.visible=not seated and not drive
	var sway=sin(phase)
	handover=maxf(0.,handover-dt)
	keyring.visible=handover>.43 and not drive and not seated
	pack.visible=not seated and not drive
	var breath=.003*sin(blink_clock*2.09) if motion and not drive else 0.
	var sway_side=.023*sway*stride
	var dip=(.018+.046*pow(cos(phase),2))*stride
	spine.position=Vector3(sway_side,.925+breath-dip,0)
	spine.rotation=Vector3(.315 if seated else (-.07 if drive else .023+.048*stride),-.114*cos(phase)*stride,-.037*sway*stride)
	var glance=.114*sin(blink_clock*1.21)*sin(blink_clock*.78) if motion and not drive else 0.
	neck.rotation=Vector3(.238+.03*sway if seated else -.024*stride+.016*sin(2.*phase)*stride,glance+.088*cos(phase)*stride,.025*sway*stride)
	pack.position.y=-.009*sin(2.*phase-.58)*stride
	pack.rotation.z=.021*sway*stride
	for i in 2:
		var s=i*2-1
		var a=phase+PI*i
		var swing=cos(a-.18)*stride
		hips[i].position=Vector3(.097*s+sway_side,.881-dip,.021*swing)
		hips[i].rotation=Vector3(-1.46 if seated or drive else 0.,s*.79 if seated else 0.,0.)
		knees[i].rotation=Vector3(.21,0,-s*2.39) if seated else Vector3(1.24 if drive else .06,0,0)
		shoes[i].visible=not seated
		shoes[i].rotation.x=0.
		if stride>0.:
			var foot=Gait.foot(a)
			var roll=foot.z*stride
			var heel=(.178 if roll>0. else .083)*absf(sin(roll))
			var down=hips[i].position.y-.068*cos(roll)-heel-foot.y*stride
			var leg=Gait.solve(.418,.391,foot.x*stride-.021*swing,down)
			hips[i].rotation.x=leg.x
			knees[i].rotation.x=leg.y
			shoes[i].rotation.x=roll-leg.x-leg.y
		shoulders[i].rotation=Vector3(-.71 if seated else (-.38 if drive else .335*swing),0.,(.065+.022*stride)*s)
		elbows[i].rotation=Vector3(-1.29 if drive else (-.696 if seated else -.169-.114*stride+.136*swing),0,-.37*s if seated or drive else 0.)
		hands[i].rotation.x=-.23+sin(phase*6+i)*.073 if seated else .096*sin(a-.72)*stride
	if handover>0. and not seated and not drive:
		var reach=sin(handover*PI)
		shoulders[1].rotation.x=-1.21*reach
		elbows[1].rotation.x=-.21-.38*reach
		hands[1].rotation.x=.56*reach
