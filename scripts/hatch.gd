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
var hinges=[]

func build(w):
	root=w.part(w)
	shell=w.part(root)
	shell.name="Shell"
	k=Forms.new(shell)
	paint=k.material("fffdfa",.207,.12,.032)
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
	# Clip the side panels at both jambs. The void goes through the belt line
	# and the window. Keep the outer skin unindexed for the dent solver.
	var raw=Forms.loft([
		[.175,1.48,-1.815,1.81],[.227,1.607,-1.89,1.88],[.34,1.663,-1.91,1.904],
		[.5,1.68,-1.902,1.89],[.73,1.683,-1.862,1.846],[.811,1.672,-1.79,1.831],
		[.844,1.663,-1.708,1.824],[.885,1.642,-1.555,1.811],[.942,1.629,-1.268,1.791],[.981,1.599,-.997,1.766]
	],.315,88,false)
	var surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts=raw.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	for i in range(0,pts.size(),3):
		var tri=[pts[i],pts[i+1],pts[i+2]]
		for edge in [-.87,.236]:
			var polygon=[]
			var prev=tri.back()
			for point in tri:
				if (prev.z<edge)!=(point.z<edge):
					polygon.append(prev.lerp(point,(edge-prev.z)/(point.z-prev.z)))
				if (point.z-edge)*signf(edge)>=0:
					polygon.append(point)
				prev=point
			for j in range(1,polygon.size()-1):
				for v in [polygon[0],polygon[j],polygon[j+1]]:
					surface.add_vertex(v)
	surface.generate_normals()
	var skin=k.mesh_node(shell,surface.commit(),Vector3.ZERO,Vector3.ONE,paint)
	pane(k,[Vector3(-.766,.97,-1.052),Vector3(.766,.97,-1.052),Vector3(.678,1.546,-.468),Vector3(-.678,1.546,-.468)],glass)
	pane(k,[Vector3(-.724,.966,1.754),Vector3(.724,.966,1.754),Vector3(.644,1.541,1.574),Vector3(-.644,1.541,1.574)],glass)
	k.mesh_node(shell,Forms.loft([[1.516,1.454,-.515,1.613],[1.553,1.458,-.51,1.62],[1.593,1.379,-.45,1.578],[1.618,1.185,-.336,1.489]],.205,56,true,true,true),Vector3.ZERO,Vector3.ONE,paint)
	k.put(Vector3(0,.217,-.32),Vector3(1.65,.123,1.145),paint,k.rounded)
	k.put(Vector3(0,.967,-1.006),Vector3(1.53,.036,.258),DASH,k.rounded)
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
		var a=Vector3(.749*x,.975,-1.016)
		var b=Vector3(.654*x,1.544,-.45)
		var rear_top=Vector3(.655*x,1.533,1.556)
		# Low, radiused pillars meet the roof skin without exposed tube ends.
		strut(k,a-Vector3.UP*.015,b+Vector3.UP*.008,.095,.084,paint)
		strut(k,Vector3(.795*x,.969,.268),Vector3(.696*x,1.538,.268),.057,.107,RUBBER)
		# The rear quarter turns continuously from the side glass to the hatch.
		var quarter=Forms.loft([[.948,.132,1.425,1.739,.709*x],[.995,.14,1.423,1.732,.704*x],[1.509,.134,1.335,1.592,.627*x],[1.558,.126,1.332,1.579,.621*x]],.376,28,true,true,true)
		k.mesh_node(shell,quarter,Vector3.ZERO,Vector3.ONE,paint)
		pane(k,[Vector3(.798*x,.96,.242),Vector3(.763*x,.96,1.51),Vector3(.688*x,1.548,1.393),Vector3(.693*x,1.548,.242)],glass)
		k.line(Vector3(.803*x,.979,.234),Vector3(.774*x,.979,1.506),.034,RUBBER)
		k.line(b,rear_top,.038,RUBBER)
		k.line(Vector3(.816*x,.782,-1.25),Vector3(.825*x,.783,-1.305),.034,"d19847")
		k.line(Vector3(.821*x,.287,1.04),Vector3(.82*x,.973,1.382),.008,"6b7074")
		k.put(Vector3(.836*x,.835,1.106),Vector3(.025,.06,.184),"757681",k.egg)
		k.put(Vector3(.849*x,.848,1.106),Vector3(.033,.034,.17),paint,k.rounded)
		k.line(Vector3(.82*x,.257,-.86),Vector3(.82*x,.257,.867),.018,chrome)
		front_door(w,x)
		k.line(Vector3(.687*x,.661,1.799),Vector3(.648*x,.563,1.844),.006,DASH)
		k.line(Vector3(.622*x,.972,1.746),Vector3(.687*x,.661,1.799),.008,DASH)
		for j in [-1,1]:
			var z=j*Motor.BASE[0]*.5
			k.put(Vector3(.804*x,.328,z),Vector3(.723,.071,.723),RUBBER,k.rod,Vector3(0,0,PI*.5))
			for i in 16:
				var arch=func(n):return Vector3(.843*x,.323+.373*sin(n*PI/16.),z+.373*cos(n*PI/16.))
				k.line(arch.call(i),arch.call(i+1),.019,paint)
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
			return Vector3(.611*t,1.524-.014*pow(t,4),-.492+.009*pow(t,6))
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
	return {"beam":beam,"node":root,"finish":finish,"shell":shell,"wheels":tires,"tail":brakes,"doors":[],"hinges":hinges,
		"gauge":cockpit[0],"steering":cockpit[1],"eye":Vector3(.366,1.33,.145)}

func strut(kit,a,b,width,depth,finish):
	var delta=b-a
	var up=delta.normalized()
	var side=up.cross(Vector3.BACK).normalized()
	var axes=Basis(side,up,side.cross(up))
	kit.put((a+b)*.5,Vector3(width,delta.length()+.024,depth),finish,kit.rounded,axes.get_euler())

func pane(kit,vertices,material):
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in [0,1,2,0,2,3]:
		st.add_vertex(vertices[i])
	st.generate_normals()
	var tint=material.duplicate()
	tint.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.mesh_node(kit.group,st.commit(),Vector3.ZERO,Vector3.ONE,tint)

func front_door(w,x):
	var hinge=w.part(shell,Vector3(.81*x,0,-.87))
	hinges.append(hinge)
	var d=Forms.new(hinge)
	var panel=Forms.loft([[.278,.066,.008,1.099,-.021*x],[.332,.081,.004,1.103,-.009*x],[.693,.089,.004,1.103,-.01*x],[.804,.086,.004,1.103,-.014*x],[.921,.075,.008,1.099,-.032*x],[.979,.069,.009,1.098,-.046*x]],.105,40)
	d.mesh_node(hinge,panel,Vector3.ZERO,Vector3.ONE,paint)
	d.put(Vector3(-.078*x,.624,.566),Vector3(.076,.606,1.009),DASH,d.rounded)
	d.put(Vector3(-.136*x,.694,.494),Vector3(.086,.074,.48),"57535a",d.rounded)
	d.put(Vector3(-.128*x,.808,.365),Vector3(.042,.04,.161),chrome,d.rounded)
	d.put(Vector3(.026*x,.82,.924),Vector3(.027,.065,.184),"87878b",d.egg)
	d.put(Vector3(.047*x,.832,.924),Vector3(.033,.034,.177),paint,d.rounded)
	var a=Vector3(-.03*x,.979,.0)
	var b=Vector3(-.118*x,1.534,.467)
	var c=Vector3(-.114*x,1.534,1.087)
	var e=Vector3(-.014*x,.978,1.087)
	pane(d,[a,e,c,b],glass)
	pane(d,[a,b,Vector3(-.137*x,1.534,.376),Vector3(-.04*x,.975,-.144)],paint)
	for pair in [[a,b],[b,c],[a,e],[e,c]]:
		d.line(pair[0],pair[1],.034,RUBBER)
	d.line(Vector3(-.021*x,.988,.114),Vector3(.102*x,1.04,.124),.057,RUBBER)
	d.put(Vector3(.131*x,1.079,.121),Vector3(.229,.154,.162),paint,d.egg)
	d.put(Vector3(.133*x,1.078,.169),Vector3(.204,.134,.069),RUBBER,d.egg)
	d.put(Vector3(.134*x,1.079,.186),Vector3(.185,.114,.042),"648198",d.egg)
	d.flush()

func wedge_light(x):
	return Forms.loft([[-.139,.245,-.021,.044],[-.128,.308,-.029,.073],[-.098,.337,-.032,.083],[.047,.345,-.033,.088],[.099,.316,-.029,.096,.012*x],[.133,.227,-.025,.084,.048*x],[.146,.106,-.017,.071,.061*x]],.35,28)

func lenses(s):
	var x=float(s)
	# One sealed unit. Keep reflector, bulb and indicator inside a flat perimeter.
	var lens=wedge_light(x)
	var mount=Node3D.new()
	shell.add_child(mount)
	mount.position=Vector3(.548*x,.674,-1.836)
	mount.rotation=Vector3(.255,-x*.259,0.)
	var unit=Forms.new(mount)
	for layer in [[1.04,.0,paint],[1.,-.018,RUBBER],[.928,-.023,chrome],[.85,-.028,"45505b"]]:
		unit.mesh_node(mount,lens,Vector3(0,0,layer[1]),Vector3(layer[0],layer[0],1.),layer[2])
	var housing=Vector3(.038*x,.012,-.066)
	var ring=TorusMesh.new()
	ring.inner_radius=.082
	ring.outer_radius=.097
	ring.rings=28
	ring.ring_segments=8
	unit.mesh_node(mount,ring,housing,Vector3.ONE,chrome,Vector3(PI*.5,0,0))
	unit.mesh_node(mount,unit.egg,housing,Vector3(.162,.162,.025),unit.material("b9c6d0",.22,.63,.11))
	heads.append(unit.mesh_node(mount,unit.egg,housing+Vector3(0,0,-.018),Vector3(.059,.059,.027),unit.material("fff1ce",.17,.27,1.17)))
	unit.put(Vector3(-.087*x,-.019,-.066),Vector3(.06,.07,.023),"df993e",unit.egg)
	var cover=unit.material("d1edff",.09,.34)
	cover.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	cover.albedo_color=Color("cbe8ff44")
	unit.mesh_node(mount,lens,Vector3(0,0,-.089),Vector3(.947,.943,.37),cover)
	unit.flush()
	var rear=Vector3(.552*x,.371,1.854)
	var rear_rot=Vector3(.071,.21*x,.061*x)
	k.mesh_node(shell,k.rounded,rear,Vector3(.331,.146,.066),RUBBER,rear_rot)
	brakes.append(k.mesh_node(shell,k.rounded,rear+Vector3(0,0,.023),Vector3(.307,.119,.052),"b31923",rear_rot))
	k.mesh_node(shell,k.rounded,rear+Vector3(-.086*x,.015,.071),Vector3(.072,.06,.013),LIGHT,rear_rot)

func wheel(w,s,end):
	var pivot=w.part(root,Vector3(.726*s,.331,end*Motor.BASE[0]*.5))
	var roll=w.part(pivot)
	tires.append(roll)
	var kit=Forms.new(roll)
	var rim=kit.material("d0d1d4",.29,.47)
	kit.rod.radial_segments=36
	for i in range(4):
		var radius=[.657,.606,.421,.381][i]
		kit.put(Vector3(.017*s*i,0,0),Vector3(radius,.195,radius),[RUBBER,"252429","101116",rim][i],kit.rod,Vector3(0,0,PI*.5))
	for j in 3:
		var groove=TorusMesh.new()
		groove.inner_radius=.314
		groove.outer_radius=.332
		groove.ring_segments=5
		groove.rings=40
		kit.put(Vector3(.052*(j-1),0,0),Vector3.ONE,"272629",groove,Vector3(0,0,PI*.5))
	for i in range(7):
		var a=TAU*i/7.
		kit.put(Vector3(s*.156,sin(a)*.143,cos(a)*.143),Vector3(.019,.058,.079),"303037",kit.egg,Vector3(-a,0,0))
	for i in range(4):
		var a=PI*.5*i
		kit.put(Vector3(.155*s,sin(a)*.063,cos(a)*.063),Vector3(.024,.027,.027),"4c4a4a",kit.egg)
	kit.put(Vector3(s*.154,0,0),Vector3(.035,.085,.085),rim,kit.egg)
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
		k.put(Vector3(.382*s,.879,.31),Vector3(.326,.439,.084),"57565f",k.rounded,Vector3(.14,0,0))
	for x in [.293,.429,.516]:
		k.put(Vector3(x,.393,-.581),Vector3(.075,.113,.047),RUBBER,k.rounded,Vector3(-.44,0,0))
	k.line(Vector3(0,.44,-.292),Vector3(0,.69,-.261),.029,chrome)
	k.put(Vector3(0,.695,-.261),Vector3(.081,.085,.081),RUBBER,k.egg)
	k.line(Vector3(0,1.466,-.579),Vector3(0,1.564,-.467),.021,RUBBER)
	k.put(Vector3(0,1.47,-.579),Vector3(.27,.082,.059),RUBBER,k.rounded)
	k.put(Vector3(0,1.47,-.543),Vector3(.257,.067,.01),"738191",k.rounded)
	for s in [-1,1]:
		k.put(Vector3(.759*s,.655,.871),Vector3(.062,.618,1.185),DASH,k.rounded)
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
