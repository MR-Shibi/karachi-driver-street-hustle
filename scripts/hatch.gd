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
	paint=k.material("f4f4f2",.245,.08,.055)
	paint.clearcoat_enabled=true
	paint.clearcoat=.76
	paint.clearcoat_roughness=.15
	chrome=k.material("c6c8d1",.29,.48)
	glass=k.material("576575",.14,.26)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color("5260719d")
	glass.cull_mode=BaseMaterial3D.CULL_BACK
	var skin=k.mesh_node(shell,Forms.loft([
		[.175,1.48,-1.815,1.81],[.227,1.607,-1.89,1.88],[.34,1.663,-1.91,1.904],
		[.5,1.68,-1.902,1.89],[.73,1.683,-1.862,1.846],[.816,1.672,-1.799,1.83],
		[.877,1.654,-1.596,1.815],[.926,1.635,-1.283,1.794],[.981,1.599,-.997,1.766]
	],.32,40,false),Vector3.ZERO,Vector3.ONE,paint)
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
		k.put(Vector3(.921*x,1.099,-.716),Vector3(.228,.152,.149),paint,k.rounded)
		k.put(Vector3(.921*x,1.099,-.635),Vector3(.191,.127,.016),"5a7088",k.rounded)
		for z in [-.91,.258,1.37]:
			k.line(Vector3(x*.828,.282,z),Vector3(x*.844,.72,z),.012,"545659")
			k.line(Vector3(x*.844,.72,z),Vector3(x*.815,.978,z),.013,"545659")
		for z in [.073,1.125]:
			k.put(Vector3(.84*x,.84,z),Vector3(.02,.081,.174),"73747c",k.egg)
			k.put(Vector3(.857*x,.863,z),Vector3(.032,.04,.196),paint,k.rounded)
		k.line(Vector3(.82*x,.294,-.87),Vector3(.82*x,.294,.87),.024,chrome)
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
	k.mesh_node(shell,k.rounded,Vector3(0,.365,-1.895),Vector3(1.2,.194,.062),RUBBER)
	for y in [.322,.39]:
		k.mesh_node(shell,k.rounded,Vector3(0,y,-1.934),Vector3(1.204,.025,.033),paint)
	for end in [-1,1]:
		k.mesh_node(shell,k.rounded,Vector3(.264 if end<0 else 0.,.373,1.93*end),Vector3(.39,.18,.036),LIGHT)
	k.put(Vector3(0,.743,1.868),Vector3(.219,.052,.036),DASH,k.rounded)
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
	var p=Vector3(.55*x,.69,-1.790)
	var rot=Vector3(-.18,-x*.225,-.11*x)
	k.mesh_node(shell,k.rounded,p,Vector3(.344,.27,.105),RUBBER,rot)
	k.mesh_node(shell,k.rounded,p+Vector3(0,0,-.024),Vector3(.326,.246,.109),chrome,rot)
	var reflector=k.material("bec1c2",.13,.27,.2)
	k.mesh_node(shell,k.rounded,p+Vector3(0,0,-.047),Vector3(.307,.212,.089),reflector,rot)
	var housing=p+Vector3(.024*x,.008,-.089)
	k.mesh_node(shell,k.egg,housing,Vector3(.194,.185,.041),"646673")
	k.mesh_node(shell,k.egg,housing+Vector3(0,0,-.009),Vector3(.178,.166,.048),chrome)
	heads.append(k.mesh_node(shell,k.egg,housing+Vector3(0,0,-.029),Vector3(.116,.113,.041),k.material("fff1ce",.18,.27,1.43)))
	k.mesh_node(shell,k.egg,p+Vector3(-.105*x,-.019,-.112),Vector3(.052,.099,.021),"e89043")
	for i in 4:
		k.mesh_node(shell,k.rounded,p+Vector3(.011*x,(i-1.5)*.046,-.119),Vector3(.239,.004,.005),LIGHT,rot)
	var rear=Vector3(.538*x,.414,1.874)
	k.mesh_node(shell,k.rounded,rear,Vector3(.372,.188,.078),"571e25",Vector3(0,.13*x,0))
	brakes.append(k.mesh_node(shell,k.rounded,rear+Vector3(0,0,.031),Vector3(.345,.147,.078),"b31923",Vector3(0,.13*x,0)))
	k.mesh_node(shell,k.rounded,rear+Vector3(-.086*x,.015,.077),Vector3(.094,.094,.015),LIGHT)

func wheel(w,s,end):
	var pivot=w.part(root,Vector3(.771*s,.331,end*Motor.BASE[0]*.5))
	var roll=w.part(pivot)
	tires.append(roll)
	var kit=Forms.new(roll)
	var rim=kit.material("c2c2c3",.32,.48)
	for i in range(4):
		var radius=[.657,.596,.43,.39][i]
		kit.put(Vector3(.017*s*i,0,0),Vector3(radius,.213,radius),[RUBBER,"252429","101116",rim][i],kit.rod,Vector3(0,0,PI*.5))
	for i in range(10):
		var a=TAU*i/10.
		kit.put(Vector3(s*.162,sin(a)*.143,cos(a)*.143),Vector3(.017,.052,.056),"444346",kit.egg,Vector3(-a,0,0))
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
