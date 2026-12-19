extends RefCounted
## Shared four-door platform. Axles and body extents use the physics dimensions.
const Kit=preload("res://scripts/forms.gd")
const Motor=preload("res://scripts/motor.gd")
const DARK="171b23"
const SEAT="2b303c"
var k
var metal
var paint
var trim
var root
var shell
var tires=[]
var brakes=[]
var heads=[]
var gt
var sport
var half
var edge
var axle

func build(w,id):
	gt=id==4
	sport=id==3
	var width=Motor.SIZE[id].x
	edge=width*.5
	half=Motor.SIZE[id].y*.5
	axle=Motor.BASE[id]*.5
	root=w.part(w)
	shell=w.part(root)
	shell.name="Shell"
	k=Kit.new(shell)
	k.contact(root,Vector3(width*.84,1.,half*1.59),.73)
	paint=k.material("195bd4" if gt else ("dc302d" if sport else "247e89"),.235,.29,.042)
	paint.clearcoat_enabled=true
	paint.clearcoat=.88
	paint.clearcoat_roughness=.115
	metal=k.material("c1c8ce",.23,.53)
	trim=k.material("252833",.37,.19)
	# Keep the body open between the two windscreens. Bodywork needs an
	# unindexed surface to rebuild individual triangles on impact.
	var nose=-1.21 if gt else -1.13
	var boot=1.72 if gt else (1.87 if sport else 1.53)
	var height=1.44 if gt else (1.505 if sport else 1.53)
	var skin=k.mesh_node(shell,Kit.loft([
		[.151,width-.17,-half+.09,half-.105],[.217,width-.036,-half+.015,half-.035],
		[.312,width-.015,-half+.038,half-.013],[.405,width-.022,-half,half],
		[.526,width-.014,-half+.009,half-.005],[.685,width,-half+.058,half-.024],
		[.762,width-.009,-half+.153,half-.043],[.806,width-.018,-half+.27,half-.065],
		[.871,width-.064,-half+.61,half-.09],[.924,width-.106,nose,half-.16]
	],.265,88,false),Vector3.ZERO,Vector3.ONE,paint)
	var top_front=-.42 if gt else -.49
	var top_back=.875 if gt else (1.26 if sport else .99)
	var bottom=edge-.056 # lower window seal
	var top=edge-.17
	var glass=k.material("4c6477",.125,.21)
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color("30445b86")
	var panels=preload("res://scripts/hatch.gd").new()
	for end in [-1,1]:
		var limit=nose if end<0 else boot
		var crown=top_front if end<0 else top_back
		panels.pane(k,[Vector3(-bottom,.92,limit),Vector3(bottom,.92,limit),Vector3(top,height,crown),Vector3(-top,height,crown)],glass)
		for s in [-1,1]:
			panels.strut(k,Vector3(s*bottom,.91,limit),Vector3(s*top,height,crown),.064,.074 if end<0 else .122,paint)
			wheel(w,s,end)
		face(w,end,id)
	for s in [-1,1]:
		var rail=trim if sport else paint
		k.put(Vector3(s*top,height-.004,(top_front+top_back)*.5),Vector3(.071,.063,top_back-top_front+.097),rail,k.rounded)
		k.line(Vector3(s*top,height-.037,top_front),Vector3(s*top,height-.037,top_back),.022,DARK)
		panels.pane(k,[Vector3(s*bottom,.917,nose),Vector3(s*bottom,.917,boot),Vector3(s*top,height,top_back),Vector3(s*top,height,top_front)],glass)
		panels.strut(k,Vector3(s*bottom,.912,.183),Vector3(s*top,height,.237),.053,.108,trim)
		k.line(Vector3(s*bottom,.922,nose),Vector3(s*bottom,.922,boot),.024,trim if sport else metal)
		k.line(Vector3(s*bottom,.924,boot),Vector3(s*top,height,top_back),.023,trim if sport else metal)
		k.put(Vector3(s*(edge-.033),.193,0),Vector3(.107,.088,2.*axle-.68),trim,k.rounded)
		for door_z in [-.914,.181,.988]:
			k.line(Vector3(s*(edge-.041),.911,door_z),Vector3(s*(edge+.002),.803,door_z-.014),.008,DARK)
			k.line(Vector3(s*(edge+.002),.803,door_z-.014),Vector3(s*(edge+.004),.701,door_z-.028),.009,DARK)
			k.line(Vector3(s*(edge+.004),.701,door_z-.028),Vector3(s*edge,.252,door_z-.066),.008,DARK)
		for door_z in [.014,.84]:
			k.put(Vector3((edge-.008)*s,.786,door_z),Vector3(.036,.042,.173),metal if not sport else trim,k.rounded)
		k.line(Vector3(s*bottom,.961,-.834),Vector3(s*(edge+.073),1.021,-.77),.054,DARK)
		k.put(Vector3(s*(edge+.073),1.034,-.8),Vector3(.237,.119,.168),trim if gt else paint,k.egg)
		k.put(Vector3(s*(edge+.073),1.036,-.721),Vector3(.188,.091,.038),metal,k.egg)
		k.line(Vector3(s*(edge+.073),1.029,-.885),Vector3(s*(edge+.166),1.029,-.843),.012,"ffe8c6")
		for end in [-1,1]:
			var prev=Vector3.ZERO
			for j in 21:
				var a=PI*(.025+.95*j/20.)
				var p=Vector3(s*(edge-.006),.327+.371*sin(a),axle*end+.373*cos(a))
				if j>0:
					k.line(prev,p,.033,trim if sport else paint)
				prev=p
	for z in [top_front,top_back]:
		k.put(Vector3(0,height-.006,z),Vector3(top*2+.049,.06,.074),trim if sport else paint,k.rounded)
	# Shorter roof and a longer bonnet on the grand tourer.
	k.mesh_node(shell,Kit.loft([[height-.035,2.*top+.075,top_front-.048,top_back+.079],[height+.008,2.*top+.039,top_front-.018,top_back+.058],[height+.052,2.*top-.084,top_front+.068,top_back-.038],[height+.074,2.*top-.317,top_front+.193,top_back-.167]],.36,48,true,true,true),Vector3.ZERO,Vector3.ONE,trim if sport else paint)
	k.put(Vector3(0,.916,nose+.03),Vector3(width-.151,.048,.214),paint,k.rounded)
	k.put(Vector3(0,.923,(half+boot-.169)*.5),Vector3(width-.165,.057,half-boot-.099),paint,k.rounded)
	if sport or gt:
		var lip=1.046 if sport else .967
		for s in [-1,1]:
			k.put(Vector3(s*.535,.961,half-.219),Vector3(.057,lip-.878,.089),trim,k.rounded)
		k.put(Vector3(0,lip,half-.209),Vector3(width-.181,.043,.181),trim,k.rounded,Vector3(-.09,0,0))
		k.put(Vector3(0,lip,half-.115),Vector3(.343,.018,.012),"e13b37",k.rounded)
	# Hood creases and a continuous shoulder line catch side lighting.
	for s in [-1,1]:
		k.line(Vector3(s*.52,.803,-half+.29),Vector3(s*.61,.88,-half+.658),.014,paint)
		k.line(Vector3(s*.61,.88,-half+.658),Vector3(s*.665,.931,nose),.014,paint)
		k.line(Vector3(s*(edge-.003),.757,-axle-.28),Vector3(s*(edge-.003),.757,axle+.28),.013,paint)
		k.line(Vector3(s*(edge-.009),.24,-axle+.392),Vector3(s*(edge-.009),.24,axle-.392),.017,metal)
	k.flush()
	var beam=SpotLight3D.new()
	shell.add_child(beam)
	beam.position=Vector3(0,.63,-half-.08)
	beam.rotation.x=-.081
	beam.spot_angle=36.
	beam.spot_range=Motor.SPEED[id]+6.
	beam.light_energy=0.
	beam.light_color=Color("ebf6ff")
	var cabin=interior(w,nose)
	var finish=preload("res://scripts/bodywork.gd").new(w,shell,skin,Motor.SIZE[id],heads)
	return {"node":root,"shell":shell,"finish":finish,"wheels":tires,"doors":[],"beam":beam,"tail":brakes,"gauge":cabin[0],"steering":cabin[1],"eye":Vector3(.387,1.284 if gt else 1.304,-.013)}

func face(w,end,id):
	var front=end<0
	var bar=half*end
	var layer=end
	var ink=k.rounded
	var plate={1:"KHI  •  49",3:"KHI  •  84",4:"KHI  •  105"}
	k.mesh_node(shell,ink,Vector3(0,.208,bar-.03*end),Vector3(edge*1.67,.068,.099),trim)
	k.mesh_node(shell,ink,Vector3(0,.491,bar+layer*.012),Vector3(.466,.139,.036),"ffbe58")
	w.label3(shell,plate[id],Vector3(0,.494,bar+layer*.034),PI if front else 0.,.073,DARK)
	if front:
		k.mesh_node(shell,ink,Vector3(0,.345,bar),Vector3(.938,.172,.051),DARK)
		k.mesh_node(shell,ink,Vector3(0,.626,bar+.026),Vector3(.81,.129,.064),trim)
		for i in 4:
			k.put(Vector3(0,.283+i*.032,bar-.03),Vector3(.856,.009,.016),"535962")
		k.put(Vector3(0,.632,bar-.011),Vector3(.791,.016,.016),metal)
	else:
		k.mesh_node(shell,ink,Vector3(0,.703,bar-.017),Vector3(.811,.082,.045),trim)
		w.label3(shell,["","T O U R I N G","","S A H I L","F A L C O N"][id],Vector3(0,.704,bar+.015),0,.042,"f3f6f9")
	for s in [-1,1]:
		var turn=Vector3(0,s*end*.159,0)
		# A tapered lens follows the shoulder. The inner end meets the centre grille.
		var pos=Vector3(s*(edge-.336),.641 if front else .696,bar-(.088 if front else .062)*end)
		var bucket=Kit.loft([[-.065,.307,-.035,.035],[-.034,.456,-.042,.042],[.021,.479,-.041,.041],[.063,.411,-.038,.032],[.066,.344,-.035,.027]],.35,24,true,true,true)
		k.mesh_node(shell,bucket,pos,Vector3.ONE,trim,turn)
		var lamp=k.mesh_node(shell,ink,pos+Vector3(0,.017,.044*end),Vector3(.428,.032 if gt else .046,.016),"e3f4ff" if front else "c12432",turn)
		for n in 3:
			k.put(pos+Vector3(s*(n*.058-.041),-.025,(.047-n*.009)*end),Vector3(.038,.021,.013),"d1e8ff" if front else "ef5252",ink,turn)
		if front:
			heads.append(lamp)
			k.mesh_node(shell,ink,Vector3(.605*s,.36,bar+.036),Vector3(.205,.124,.069),DARK,turn)
			k.put(Vector3(.607*s,.359,bar-.001),Vector3(.152,.024,.03),metal,ink,turn)
		else:
			brakes.append(lamp)
			if gt or sport or s<0:
				for j in (2 if gt else 1):
					var p=Vector3(s*(.524+.121*j),.244,bar-.025)
					k.put(p,Vector3(.102,.141,.102),metal,k.rod,Vector3(PI*.5,0,0))
					k.put(p+Vector3(0,0,.011),Vector3(.079,.125,.079),DARK,k.rod,Vector3(PI*.5,0,0))
		k.put(pos+Vector3(s*.157,-.024,.021*end),Vector3(.054,.022,.018),"ffa233",ink,turn)

func wheel(w,s,end):
	var pivot=w.part(root,Vector3((edge-.074)*s,.336,end*axle))
	var spin=w.part(pivot)
	tires.append(spin)
	var kit=Kit.new(spin)
	kit.rod.radial_segments=36
	var rot=Vector3(0,0,PI*.5)
	var radius=.249 if gt else (.226 if sport else .209)
	for ring in [[.668,.20,.0,"18171e"],[.617,.21,.003,"27262c"],[radius*2,.214,.011,metal],[radius*2-.023,.219,.014,DARK],[radius*1.53,.223,.016,"68676a"],[.125,.23,.034,trim]]:
		kit.put(Vector3(s*ring[2],0,0),Vector3(ring[0],ring[1],ring[0]),ring[3],kit.rod,rot)
	var spokes=10 if gt else (6 if sport else 8)
	for j in spokes:
		var a=j*TAU/spokes
		kit.put(Vector3(s*.14,radius*.558*sin(a),radius*.558*cos(a)),Vector3(.024,.031,radius*.897),metal,kit.box,Vector3(-a+.189,0,0))
	kit.put(Vector3(s*.159,0,0),Vector3(.035,.079,.079),metal,kit.egg)
	kit.flush()
	k.mesh_node(pivot,k.rounded,Vector3(.132*s,.021,.134),Vector3(.013,.141,.057),"ffbc2e" if gt else "bf291f")

func interior(w,nose):
	var kit=Kit.new(root)
	var leather="754132" if gt else SEAT
	for s in [-1,1]:
		for z in [.151,1.036]:
			kit.put(Vector3(.382*s,.79,z),Vector3(.55,.679,.161),leather,kit.rounded,Vector3(.119,0,0))
			kit.put(Vector3(.382*s,1.154,z+.049),Vector3(.298,.222,.171),leather,kit.rounded)
			for d in [-1,1]:
				kit.put(Vector3(.382*s+d*.216,.827,z-.063),Vector3(.107,.492,.111),leather,kit.egg,Vector3(.113,0,0))
	kit.put(Vector3(0,.813,nose+.22),Vector3(edge*1.81,.276,.464),trim,kit.rounded)
	kit.put(Vector3(0,.86,nose+.455),Vector3(edge*1.65,.02,.021),metal)
	kit.put(Vector3(.377,.979,nose+.374),Vector3(.435,.17,.13),DARK,kit.rounded)
	var gauge=w.label3(root,"0 km/h",Vector3(.377,1.01,nose+.45),0,.054,"a7ffdc")
	var hub=w.part(root,Vector3(.382,.887,-.528))
	var ring=TorusMesh.new()
	ring.inner_radius=.148
	ring.outer_radius=.178
	ring.rings=40
	kit.mesh_node(hub,ring,Vector3.ZERO,Vector3.ONE,DARK,Vector3(PI*.5,0,0))
	kit.mesh_node(hub,kit.rounded,Vector3.ZERO,Vector3(.342,.048,.06),metal)
	kit.mesh_node(hub,kit.rounded,Vector3.ZERO,Vector3(.124,.088,.08),DARK)
	kit.flush()
	return [gauge,hub]
