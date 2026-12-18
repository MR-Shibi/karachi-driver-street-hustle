extends RefCounted
## White city hatch. Body, glasshouse and interior share the driving rig's local axes.
const Forms=preload("res://scripts/forms.gd")
const Motor=preload("res://scripts/motor.gd")
const RUBBER="191a20"
const DASH="383942"
const LIGHT="cbc9c5"
var shell
var paint
var glass
var chrome
var k
var root
var tires=[]
var brakes=[]
var heads=[]

func build(w):
	root=w.part(w)
	shell=w.part(root)
	shell.name="Shell"
	k=Forms.new(shell)
	paint=k.material("fffdfa",.207,.12,.089)
	paint.clearcoat_enabled=true
	paint.clearcoat=.76
	paint.clearcoat_roughness=.15
	chrome=k.material("c6c8d1",.29,.48)
	glass=k.material("576575",.14,.26)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color("44556578")
	glass.clearcoat_enabled=true
	glass.clearcoat=.93
	glass.clearcoat_roughness=.085
	glass.cull_mode=BaseMaterial3D.CULL_BACK
	var skin=k.mesh_node(shell,Forms.loft([
		[.175,1.48,-1.815,1.81],[.227,1.607,-1.89,1.88],[.34,1.663,-1.91,1.904],
		[.5,1.68,-1.902,1.89],[.73,1.683,-1.862,1.846],[.811,1.672,-1.79,1.831],
		[.844,1.663,-1.708,1.824],[.885,1.642,-1.555,1.811],[.942,1.629,-1.268,1.791],[.981,1.599,-.997,1.766]
	],.344,56,false),Vector3.ZERO,Vector3.ONE,paint)
	k.mesh_node(shell,Forms.loft([[.95,1.613,-1.11,1.772],[1.28,1.54,-.823,1.704],[1.572,1.397,-.5,1.592]],.27,36,false,false),Vector3.ZERO,Vector3.ONE,glass)
	k.mesh_node(shell,Forms.loft([[1.532,1.435,-.543,1.633],[1.59,1.456,-.495,1.62],[1.627,1.37,-.415,1.576],[1.658,1.14,-.315,1.455]],.34,32),Vector3.ZERO,Vector3.ONE,paint)
	# Fade the contact shadow around the sills and tyres.
	var contact=StandardMaterial3D.new()
	contact.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	contact.vertex_color_use_as_albedo=true
	contact.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	contact.cull_mode=BaseMaterial3D.CULL_DISABLED
	var shade=SurfaceTool.new()
	shade.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 40:
		for uv in [Vector2(i,0),Vector2(i,.71),Vector2(i+1,.71),Vector2(i,.71),Vector2(i+1,.71),Vector2(i,1),Vector2(i,1),Vector2(i+1,.71),Vector2(i+1,1)]:
			var a=uv.x*TAU/40
			shade.set_normal(Vector3.UP)
			shade.set_color(Color(.021,.014,.031,.6 if uv.y<1. else 0.))
			shade.add_vertex(Vector3(1.29*Forms.power(cos(a),.57)*uv.y,.011,2.27*Forms.power(sin(a),.57)*uv.y))
	var shadow=k.mesh_node(root,shade.commit(),Vector3.ZERO,Vector3.ONE,contact)
	w.shadowless(shadow)
	for s in [-1,1]:
		var x=float(s)
		k.line(Vector3(.764*x,.943,-.955),Vector3(.662*x,1.568,-.392),.093,paint)
		k.line(Vector3(.808*x,.95,.248),Vector3(.699*x,1.566,.292),.094,RUBBER)
		k.line(Vector3(.784*x,.946,1.518),Vector3(.656*x,1.575,1.425),.184,paint)
		k.line(Vector3(.765*x,.936,1.622),Vector3(.62*x,1.562,1.535),.138,paint)
		k.line(Vector3(.799*x,.984,-.93),Vector3(.796*x,.994,1.564),.037,RUBBER)
		k.line(Vector3(.72*x,1.521,-.361),Vector3(.718*x,1.526,1.402),.031,RUBBER)
		k.line(Vector3(.77*x,1.01,-.735),Vector3(.936*x,1.073,-.706),.048,RUBBER)
		k.put(Vector3(.921*x,1.099,-.716),Vector3(.232,.164,.162),paint,Forms.loft([[-.5,.63,-.29,.27],[-.405,.96,-.44,.396],[-.01,1.,-.5,.481],[.381,.956,-.401,.426],[.5,.57,-.213,.149]],.51,18))
		k.put(Vector3(.921*x,1.099,-.635),Vector3(.191,.127,.016),"5a7088",k.rounded)
		k.put(Vector3(.834*x,.789,-1.255),Vector3(.031,.041,.079),"d19847",k.egg)
		k.line(Vector3(.778*x,.975,-.835),Vector3(.842*x,1.056,-.724),.069,RUBBER)
		k.line(Vector3(.719*x,.966,-1.001),Vector3(.619*x,1.536,-.442),.027,"30333a")
		k.line(Vector3(.766*x,.957,1.533),Vector3(.648*x,1.557,1.426),.175,paint)
		k.line(Vector3(.689*x,.979,1.677),Vector3(.582*x,1.523,1.569),.04,RUBBER)
		k.line(Vector3(.799*x,.964,.222),Vector3(.699*x,1.551,.25),.045,paint)
		k.line(Vector3(.787*x,.966,.334),Vector3(.693*x,1.535,.355),.023,RUBBER)
		k.line(Vector3(.817*x,.817,1.393),Vector3(.779*x,.821,1.569),.005,"696469")
		for z in [-.91,.258,1.37]:
			k.line(Vector3(x*.828,.282,z),Vector3(x*.844,.72,z),.007,"626469")
			k.line(Vector3(x*.844,.72,z),Vector3(x*.815,.978,z),.008,"626469")
		for z in [.073,1.125]:
			k.put(Vector3(.84*x,.84,z),Vector3(.02,.081,.174),"73747c",k.egg)
			k.put(Vector3(.857*x,.863,z),Vector3(.032,.04,.196),paint,k.rounded)
		k.line(Vector3(.82*x,.294,-.87),Vector3(.82*x,.294,.87),.025,chrome)
		k.line(Vector3(.839*x,.364,-.841),Vector3(.839*x,.364,.868),.024,paint)
		k.line(Vector3(.832*x,.759,-.915),Vector3(.833*x,.795,1.204),.012,paint)
		k.line(Vector3(.687*x,.661,1.799),Vector3(.648*x,.563,1.844),.006,DASH)
		k.line(Vector3(.622*x,.972,1.746),Vector3(.687*x,.661,1.799),.008,DASH)
		for j in [-1,1]:
			var z=j*Motor.BASE[0]*.5
			k.put(Vector3(.814*x,.328,z),Vector3(.723,.071,.723),RUBBER,k.rod,Vector3(0,0,PI*.5))
			for i in 16:
				var arch=func(n):return Vector3(.843*x,.323+.373*sin(n*PI/16.),z+.373*cos(n*PI/16.))
				k.line(arch.call(i),arch.call(i+1),.028,paint)
		lenses(s)
	for end in [-1,1]:
		for s in [-1,1]:
			wheel(w,s,end)
	for i in 4:
		k.mesh_node(shell,k.rounded,Vector3(-.068-.068*i,.666,-1.872),Vector3(.034,.137,.022),RUBBER)
	k.mesh_node(shell,k.rounded,Vector3(.202,.668,-1.889),Vector3(.221,.025,.035),RUBBER)
	var split=k.material("8b8d94",.38)
	for i in range(20):
		var seam=func(n):
			var t=(n-10.)*.05
			return Vector3(t*1.41,.821+.009*t*t,-1.789+.112*pow(absf(2.*t),6.))
		k.line(seam.call(i),seam.call(i+1),.008,split)
	for s in [-1,1]:
		k.line(Vector3(.259*s,.95,-1.08),Vector3((.563+s*.11)*s,.986,-1.064),.014,RUBBER)
	k.mesh_node(shell,Forms.loft([[.231,1.046,-.032,.033],[.266,1.124,-.033,.019],[.445,1.061,-.024,.012],[.49,.991,-.013,.026]],.37,24),Vector3(0,0,-1.892),Vector3.ONE,RUBBER)
	for n in 9:
		k.mesh_node(shell,k.rounded,Vector3(.112*(n-4),.351,-1.922),Vector3(.009,.192,.01),"383b3c")
	for i in 28:
		var lip=func(n):
			var t=(n-14.)/14.
			return Vector3(.637*t,.572+.004*pow(t,2),1.895-.056*pow(t,6))
		k.line(lip.call(i),lip.call(i+1),.006,DASH)
	for i in 4:
		k.line(Vector3(-.501,1.129+.079*i,1.739-.019*i),Vector3(.501,1.129+.079*i,1.739-.019*i),.003,"64513e")
	for i in 22:
		var seal=func(n):
			var t=(n-11.)/11.
			return Vector3(.611*t,1.524-.014*pow(t,4),-.566+.11*pow(t,6))
		k.line(seal.call(i),seal.call(i+1),.03,RUBBER)
	for y in [.305,.395]:
		k.mesh_node(shell,k.rounded,Vector3(0,y,-1.934),Vector3(1.121,.022,.028),paint)
	for end in [-1,1]:
		k.mesh_node(shell,k.rounded,Vector3(.197 if end<0 else 0.,.36,1.944*end),Vector3(.394,.205,.031),chrome)
		k.mesh_node(shell,k.rounded,Vector3(.197 if end<0 else 0.,.36,1.966*end),Vector3(.365,.184,.023),"e4e1d6")
		for s in [-1,1]:
			k.mesh_node(shell,k.egg,Vector3((.197 if end<0 else 0.)+.136*s,.414,1.981*end),Vector3(.012,.012,.006),DASH)
	k.put(Vector3(0,.72,1.862),Vector3(.203,.093,.043),DASH,k.rounded)
	k.put(Vector3(0,.736,1.881),Vector3(.202,.066,.058),paint,k.rounded)
	k.line(Vector3(.31,1.002,1.806),Vector3(-.197,1.075,1.782),.021,RUBBER)
	k.line(Vector3(-.608,.978,1.79),Vector3(.608,.978,1.79),.014,"55555b")
	k.put(Vector3(0,1.534,1.629),Vector3(.427,.043,.038),"b6242e",k.rounded)
	k.flush()
	# The shared low beam follows pitch and steering yaw. It fades with front damage.
	var beam=SpotLight3D.new()
	shell.add_child(beam)
	beam.position=Vector3(0,.695,-1.949)
	beam.rotation.x=-.118
	beam.spot_angle=39.
	beam.spot_angle_attenuation=1.46
	beam.spot_attenuation=.79
	beam.spot_range=16.
	beam.light_energy=3.
	beam.light_color=Color("ffeace")
	var cockpit=cabin(w)
	var finish=preload("res://scripts/bodywork.gd").new(w,shell,skin,Motor.SIZE[0],heads)
	return {"beam":beam,"node":root,"finish":finish,"shell":shell,"wheels":tires,"tail":brakes,"doors":[],
		"gauge":cockpit[0],"steering":cockpit[1],"eye":Vector3(.366,1.33,.145)}

func lenses(s):
	var x=float(s)
	# The main reflector sits high on the wing. The inside corner wraps toward the bonnet.
	var p=Vector3(.526*x,.681,-1.757)
	var rot=Vector3(-.425,-x*.361,.026*x)
	var bezel=Forms.loft([[-.152,.242,-.043,.033],[-.14,.323,-.064,.051],[-.101,.366,-.076,.066],[.056,.357,-.076,.074],[.094,.332,-.071,.081,.012*x],[.13,.241,-.061,.069,.035*x],[.156,.136,-.047,.037,.067*x],[.163,.076,-.032,.017,.075*x]],.43,28)
	var transparent=k.material("cde3ef",.073,.38)
	transparent.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	transparent.albedo_color=Color("d8edff45")
	for part in [[1.063,0.,paint],[1.,-.018,RUBBER],[.938,-.026,chrome],[.881,-.037,"292b30"]]:
		k.mesh_node(shell,bezel,p+Vector3(0,0,part[1]),Vector3.ONE*part[0],part[2],rot)
	var housing=p+Vector3(.038*x,.009,-.101)
	var ring=TorusMesh.new()
	ring.inner_radius=.083
	ring.outer_radius=.098
	ring.rings=30
	ring.ring_segments=8
	k.mesh_node(shell,ring,housing,Vector3.ONE,chrome,Vector3(PI*.5,0,0))
	k.mesh_node(shell,k.egg,housing,Vector3(.171,.166,.031),k.material("aeb4bc",.21,.52,.13))
	for j in 16:
		var a=TAU*j/16
		k.mesh_node(shell,k.egg,housing+Vector3(.064*sin(a),.064*cos(a),-.014),Vector3(.011,.045,.013),chrome,Vector3(0,0,-a))
	heads.append(k.mesh_node(shell,k.egg,housing+Vector3(0,0,-.022),Vector3(.081,.071,.036),k.material("fff1ce",.17,.27,1.17)))
	k.mesh_node(shell,k.rounded,p+Vector3(-.091*x,-.001,-.127),Vector3(.063,.098,.031),chrome,rot)
	k.mesh_node(shell,k.egg,p+Vector3(-.091*x,-.003,-.149),Vector3(.048,.058,.018),"de8b34")
	k.mesh_node(shell,bezel,p+Vector3(0,0,-.081),Vector3(.916,.922,.93),transparent,rot)
	var rear=Vector3(.552*x,.371,1.854)
	var rear_rot=Vector3(.071,.21*x,.061*x)
	k.mesh_node(shell,k.rounded,rear,Vector3(.331,.146,.066),RUBBER,rear_rot)
	brakes.append(k.mesh_node(shell,k.rounded,rear+Vector3(0,0,.023),Vector3(.307,.119,.052),"b31923",rear_rot))
	k.mesh_node(shell,k.rounded,rear+Vector3(-.086*x,.015,.071),Vector3(.072,.06,.013),LIGHT,rear_rot)

func wheel(w,s,end):
	var pivot=w.part(root,Vector3(.771*s,.331,end*Motor.BASE[0]*.5))
	var roll=w.part(pivot)
	tires.append(roll)
	var kit=Forms.new(roll)
	var rim=kit.material("d0d1d4",.29,.47)
	kit.rod.radial_segments=36
	for i in range(4):
		var radius=[.657,.596,.43,.39][i]
		kit.put(Vector3(.017*s*i,0,0),Vector3(radius,.213,radius),[RUBBER,"252429","101116",rim][i],kit.rod,Vector3(0,0,PI*.5))
	for j in 3:
		var groove=TorusMesh.new()
		groove.inner_radius=.314
		groove.outer_radius=.332
		groove.ring_segments=5
		groove.rings=40
		kit.put(Vector3(.052*(j-1),0,0),Vector3.ONE,"272629",groove,Vector3(0,0,PI*.5))
	for i in range(7):
		var a=TAU*i/7.
		kit.put(Vector3(s*.162,sin(a)*.143,cos(a)*.143),Vector3(.019,.058,.079),"303037",kit.egg,Vector3(-a,0,0))
	for i in range(4):
		var a=PI*.5*i
		kit.put(Vector3(.166*s,sin(a)*.063,cos(a)*.063),Vector3(.024,.027,.027),"4c4a4a",kit.egg)
	kit.put(Vector3(s*.17,0,0),Vector3(.035,.085,.085),rim,kit.egg)
	kit.flush()

func cabin(w):
	var cabin_root=w.part(root)
	k=Forms.new(cabin_root)
	k.put(Vector3(0,.27,.22),Vector3(1.48,.09,2.75),RUBBER)
	k.put(Vector3(0,.753,-.865),Vector3(1.55,.401,.51),DASH,k.rounded)
	k.put(Vector3(0,.864,-.805),Vector3(1.552,.174,.441),"645f60",k.rounded)
	k.put(Vector3(.36,.973,-.71),Vector3(.404,.218,.317),"282831",k.egg)
	k.put(Vector3(.36,.968,-.56),Vector3(.33,.175,.043),"101217",k.rounded)
	var gauge=w.label3(cabin_root,"0 km/h",Vector3(.36,.971,-.528),0,.034,"cef7eb")
	for side in [-1,1]:
		for z in [.39,1.28]:
			k.put(Vector3(side*.38,.856,z),Vector3(.561,.68,.171),"44444a",k.rounded,Vector3(.14,0,0))
			k.put(Vector3(side*.38,.556,z-.182),Vector3(.567,.155,.541),"55545b",k.rounded)
			k.put(Vector3(side*.38,1.237,z+.055),Vector3(.286,.216,.153),"38393f",k.rounded)
		k.put(Vector3(side*.645,.867,-.58),Vector3(.133,.028,.133),RUBBER,k.rod,Vector3(PI*.5,0,0))
		k.put(Vector3(side*.176,.857,-.58),Vector3(.082,.133,.035),RUBBER,k.rounded)
		for j in range(5):
			k.put(Vector3(side*.646,.825+.021*j,-.549),Vector3(.098,.006,.015),"716f6e")
			k.put(Vector3(side*.176,.809+.021*j,-.548),Vector3(.074,.006,.015),"716f6e")
	k.put(Vector3(0,.859,-.561),Vector3(.226,.128,.045),"17181f",k.rounded)
	k.put(Vector3(0,.863,-.536),Vector3(.187,.081,.009),"313340",k.rounded)
	for j in range(3):
		k.put(Vector3((j-1)*.089,.722,-.54),Vector3(.068,.046,.068),"171819",k.rod,Vector3(PI*.5,0,0))
	for i in 13:
		var a=-.95+.168*i
		k.put(Vector3(.36+.142*sin(a),.93+.108*cos(a),-.533),Vector3(.004,.014,.004),"d2cdc8",k.box,Vector3(0,0,-a))
	for x in [-.606,-.216]:
		k.put(Vector3(x,.667,-.6),Vector3(.006,.233,.084),"22232a")
	for s in [-1,1]:
		k.put(Vector3(s*.726,.734,-.239),Vector3(.045,.091,.202),RUBBER,k.rounded)
		k.put(Vector3(s*.694,.748,-.237),Vector3(.027,.029,.154),chrome,k.rounded)
		k.put(Vector3(.382*s,.879,.31),Vector3(.326,.439,.084),"57565f",k.rounded,Vector3(.14,0,0))
	for x in [.293,.429,.516]:
		k.put(Vector3(x,.393,-.581),Vector3(.075,.113,.047),RUBBER,k.rounded,Vector3(-.44,0,0))
	k.line(Vector3(0,.44,-.292),Vector3(0,.69,-.261),.029,chrome)
	k.put(Vector3(0,.695,-.261),Vector3(.081,.085,.081),RUBBER,k.egg)
	k.line(Vector3(0,1.466,-.579),Vector3(0,1.564,-.467),.021,RUBBER)
	k.put(Vector3(0,1.47,-.579),Vector3(.27,.082,.059),RUBBER,k.rounded)
	k.put(Vector3(0,1.47,-.543),Vector3(.257,.067,.01),"738191",k.rounded)
	for s in [-1,1]:
		k.put(Vector3(.759*s,.655,.164),Vector3(.062,.618,2.327),DASH,k.rounded)
	k.flush()
	var steering=w.part(cabin_root,Vector3(.365,.844,-.375))
	var torus=TorusMesh.new()
	torus.inner_radius=.156
	torus.outer_radius=.185
	k.mesh_node(steering,torus,Vector3.ZERO,Vector3.ONE,"29282a",Vector3(PI/2,0,0))
	k.mesh_node(steering,k.rounded,Vector3.ZERO,Vector3(.34,.053,.049),DASH)
	k.mesh_node(steering,k.rounded,Vector3(0,-.087,0),Vector3(.054,.17,.049),DASH)
	k.mesh_node(steering,k.egg,Vector3(0,0,.021),Vector3(.164,.136,.078),"464448")
	return [gauge,steering]
