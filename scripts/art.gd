extends Node3D
## Original low-poly meshes. World props are grouped by mesh and instanced with per-instance colours.
const Motor = preload("res://scripts/motor.gd")
const INK = "172638"
const GLASS = "264459"
const BRASS = "ffaf39"
const WHITE = "fff1d1"
const TEAL = "0a726d"
const PAINT = ["e76823","277f8a","cee2db"]
var venue_people=[]
var cube = BoxMesh.new()
var stucco=BoxMesh.new()
var luminous=BoxMesh.new()
const Finishes=preload("res://scripts/materials.gd")
var tube = CylinderMesh.new()
var ball = SphereMesh.new()
var materials = {}
var web=preload("res://scripts/web_finish.gd").new()
var atmosphere
var sky
var night=true
var lamp_centers=[]

func lighting(dark):
	night=dark
	sky.sky_top_color=Color("061129" if dark else "23508a")
	sky.sky_horizon_color=Color("283953" if dark else "ffd4a2")
	sky.sky_curve=.29 if dark else .245
	sky.ground_horizon_color=sky.sky_horizon_color
	sky.ground_bottom_color=Color("181527" if dark else "857084")
	atmosphere.ambient_light_color=Color("a4bcec" if dark else "b8d5f4")
	atmosphere.ambient_light_energy=.249 if dark else .42
	var key=get_node("Evening")
	key.light_color=Color("c0d7ff" if dark else "ffdaab")
	key.light_energy=.155 if dark else .421
	RenderingServer.global_shader_parameter_set("after_dark",dark)

var groups = {}
var rng = RandomNumberGenerator.new()

func _init():
	tube.top_radius=0.5
	tube.bottom_radius=0.5
	tube.height=1
	tube.radial_segments=12
	tube.rings=0
	ball.radial_segments=7
	ball.rings=3
	rng.seed=8467

func mat(color):
	if not materials.has(color):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.45 if color in PAINT or color==GLASS else 0.91
		if color in ["ffe497","fff3c1","ff1735"]:
			m.emission_enabled=true
			m.emission=Color("ffbb55" if color=="ffe497" else color)
			m.emission_energy_multiplier=1.35 if color=="fff3c1" else .93
		materials[color]=web.finish_for(m) if (OS.has_feature("web") or OS.has_feature("android")) else m
	return materials[color]

func piece(parent,p,dim,col,rot=Vector3.ZERO,mesh=null):
	if mesh==null:
		mesh=cube
	var tr = Transform3D(Basis.from_euler(rot).scaled_local(dim),p)
	if parent==self:
		var tile = Vector2i(floori(p.x/54),floori(p.z/54)) if dim.length()<18 else Vector2i(20,20)
		var key=[mesh,tile]
		if not groups.has(key):
			groups[key]=[]
		groups[key].append([tr,Color(col)])
		return
	var obj=MeshInstance3D.new()
	obj.mesh=mesh
	obj.material_override=mat(col)
	parent.add_child(obj)
	obj.transform=tr
	return obj

func bake():
	var material=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	var finish=web.finish_for(material) if (OS.has_feature("web") or OS.has_feature("android")) else material
	var plaster=Finishes.mineral("render")
	var lamp=mat("ffe497")
	for key in groups:
		var mesh=key[0]
		var list=groups[key]
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.mesh=mesh
		mm.instance_count=list.size()
		for i in range(list.size()):
			mm.set_instance_transform(i,list[i][0])
			mm.set_instance_color(i,list[i][1])
		var inst=MultiMeshInstance3D.new()
		inst.multimesh=mm
		if key[1].x!=20:
			inst.visibility_range_end=160.0 if mesh in [cube,stucco] else 95.0
			inst.visibility_range_end_margin=9.0
		inst.material_override=plaster if mesh==stucco else (lamp if mesh==luminous else finish)
		if mesh==luminous:
			shadowless(inst)
		add_child(inst)
	groups.clear()

func part(node,p=Vector3.ZERO):
	var obj=Node3D.new()
	node.add_child(obj)
	obj.position=p
	return obj

func label3(node,title,p,angle,size,col=WHITE):
	var sign = Label3D.new()
	sign.text=title
	sign.font_size=64
	sign.pixel_size=size/64.
	sign.modulate=Color(col)
	sign.outline_size=2
	sign.rotation.y=angle
	sign.position=p
	sign.double_sided=false
	sign.visibility_range_end=65
	node.add_child(sign)
	return sign

func urdu(title,p,a,size):
	var sign=label3(self,title,p,a,size)
	sign.font=preload("res://assets/fonts/NotoNastaliqUrdu.ttf")
	sign.outline_size=0
	sign.language="ur"
	return sign

func plank(a,b,width,col):
	var y=(b-a).normalized()
	var x=y.cross(Vector3.FORWARD)
	if x.length_squared()<0.01:
		x=y.cross(Vector3.RIGHT)
	x=x.normalized()
	piece(self,(a+b)/2,Vector3(width,a.distance_to(b),width),col,Basis(x,y,x.cross(y)).get_euler())

func palm(x,z,h):
	var top=Vector3(x,h,z)
	piece(self,Vector3(x,h/2,z),Vector3(0.35,h,0.35),"856049",Vector3.ZERO,tube)
	for i in range(9):
		var a = i*2.4
		var vec=Vector3(sin(a),0,cos(a))
		var shade=["337357","467950","245d50","649144"][i%4]
		var rot=Vector3(-0.42,a,0)
		piece(self,top+vec*0.88+Vector3.UP*0.37,Vector3(0.76,0.21,2.34),shade,rot,ball)
		piece(self,top+vec*2.16+Vector3.UP*0.17,Vector3(0.67,0.15,1.85),shade,Vector3(0.61,a,0),ball)

var market=preload("res://scripts/bazaar.gd").new()

func end_arrows(center,normal,road,angle):
	var along=Vector3.RIGHT.rotated(Vector3.UP,angle)
	piece(self,center+normal*.035,Vector3(11.,1.26,.06),INK,Vector3(0,angle,0))
	for index in [-3,-2,-1,1,2,3]:
		var direction=-signf(road) if absf(road)==144. else signf(index)
		var mark=center+normal*.085+along*(index*1.54)
		for half in [-1,1]:
			piece(self,mark+Vector3.UP*(half*.214),Vector3(.84,.21,.05),"ffcd54",Vector3(0,angle,-half*direction*.64))

func block(r):
	var base=r.get_center()
	piece(self,Vector3(base.x,0.085,base.y),Vector3(54,0.17,54),"bba88d")
	for side in range(4):
		var a=side*PI/2
		var f=Vector3(sin(a),0,cos(a))
		var right=Vector3(cos(a),0,-sin(a))
		var mid=Vector3(base.x,0,base.y)+f*27
		for i in range(18):
			piece(self,mid+right*(i*3-25.5)+Vector3.UP*0.12,Vector3(3,0.24,0.24),"f3d598" if i%2==0 else "484854",Vector3(0,a,0))
		market.begin(self)
		for i in range(4):
			var p=mid+right*(i*11-16.5)
			var height=3.7+rng.randi_range(0,3)*3.05
			var wall=["deb287","c38261","e4bd92","c99985","edd0a1","91b5a6"][rng.randi_range(0,5)]
			var accent=[TEAL,"aa593c","266376","853d41","38536c"][rng.randi_range(0,4)]
			var rot=Vector3(0,a,0)
			if absf(p.z-63.)<.1 and absf(p.x-36.)<10.:
				piece(self,p-f*6+Vector3.UP*5.84,Vector3(10.98,3.48,10),"375264",rot)
				continue
			if p.distance_to(Vector3(-9,0,91.5))<.1:
				# Leave the street-facing ground floor open for Gul Garage.
				piece(self,p-f*7+Vector3.UP*5.58,Vector3(10.93,3.2,8),wall,rot)
				continue
			var shallow=p.distance_to(Vector3(-19.5,0,81))<.1
			if not shallow:
				piece(self,p-f*8.16+Vector3.UP*1.53,Vector3(10.93,3.06,5.68),wall,rot,stucco)
			piece(self,p-f*7+Vector3.UP*(height+3.)*.5,Vector3(10.93,height-3.,8.),wall,rot,stucco)
			piece(self,p-f*7+Vector3.UP*height,Vector3(11.1,0.3,8.6),WHITE,rot)
			# Vary the skyline without advancing the street/traffic seed.
			# All details use the existing instanced meshes and wall footprint.
			var style=posmod(int(base.x/36)*13+int(base.y/36)*7+side*5+i*3,17)
			if style%4==0:
				var tank=p-f*6.2+right*2.65+Vector3.UP*(height+1.)
				piece(self,tank,Vector3(1.74,1.71,1.74),"384855",rot,tube)
				piece(self,tank+Vector3.UP*.89,Vector3(1.27,.13,1.27),"213441",rot,tube)
				for dy in [-.65,-.41,.41,.65]:
					piece(self,tank+Vector3.UP*dy,Vector3(1.81,.084,1.81),"52606a",rot,tube)
				var pipe=tank+right*1.09
				plank(pipe,pipe-right*.36,.105,"8c9594")
				plank(pipe,pipe-Vector3.UP*1.,.105,"8c9594")
			var rail=accent if style%3==0 else wall
			for j in range(1,int(height/3)):
				var up=Vector3.UP*(j*3+1.75)
				for w in [-1,0,1]:
					var pane=posmod(style*3+w*7+j*5,13)
					var glass="ffdd93" if pane<2 else ("4c6876" if pane<6 else GLASS)
					piece(self,p-f*2.92+up+right*w*3,Vector3(1.52,1.92,0.16),glass,rot,luminous if pane==0 else cube)
					piece(self,p-f*2.81+up+right*w*3,Vector3(0.09,1.92,0.15),wall,rot)
				var balcony=p+up
				var span=9.
				if style%3==1:
					span=6.
					balcony+=right*(1.5 if style%2 else -1.5)
				piece(self,balcony-f*2.46-Vector3.UP,Vector3(span+.16,0.18,1.22),WHITE,rot)
				balustrade(balcony,f,right,span,rot,rail,style)
				if j==1 and style%3!=0:
					condenser(p+up+right*(4.43 if style%2 else -4.43),f,right,rot)
				if style%3==2:
					piece(self,balcony-f*2.42+Vector3.UP*1.03,Vector3(9.28,.13,1.33),accent,rot)
			piece(self,p-f*2.26+Vector3.UP*3,Vector3(9.1,0.27,1.92),accent,Vector3(0.18,a,0))
			piece(self,p-f*1.31+Vector3.UP*3.26,Vector3(8.94,0.91,0.15),accent,rot)
			var kind=posmod(int(base.x+base.y)+side+i,8)
			if p.distance_to(Vector3(-113.5,0,-135))<.1:
				kind=1
				label3(self,"BOMBAY  BAKERS",p-f*1.21+Vector3.UP*3.27,a,.55)
				label3(self,"MILK   •   30 Cr     /     UDHAR BAND HAI",p-f*2.50+Vector3.UP*2.67,a,.21)
				market.milk_counter=Vector2(p.x-f.x*2.8,p.z-f.z*2.8)
			elif absf(p.x)<86 and absf(p.z)<154 and i%2==0:
				kind=rng.randi_range(0,7)
				var store=["GUL • FABRICS","BOMBAY BAKERS","NAZ  OPTICS","CHAI   &   PARATHA","SADDAR   MOTORS","KARACHI   MART","SALIM   TYRES","ROSHAN  STUDIO"][kind]
				label3(self,store,p-f*1.21+Vector3.UP*3.27,a,0.55)
			elif i%2==1 and absf(p.x)<85 and absf(p.z)<135:
				var id=posmod(int(base.x+base.y)+side+i,5)
				kind=[5,3,1,0,5][id]
				var urdu_store=["کراچی بازار","چائے خانہ","شیرمال ہاؤس","کپڑے کی دکان","پھول والے"][id]
				urdu(urdu_store,p-f*1.21+Vector3.UP*3.32,a,0.505)
			market.register_shop(self,p,a,kind,accent,wall)
		market.near_goods.flush()
		var plant = mid+right*23-f*1.65
		palm(plant.x,plant.z,rng.randf_range(5.0,8.0))
		var lamp=mid-right*16-f*0.52
		plank(lamp,lamp+Vector3.UP*7,0.16,INK)
		plank(lamp+Vector3.UP*6.75,lamp+Vector3.UP*7.25+f*2,0.12,INK)
		var hood=lamp+Vector3.UP*7.2+f*2
		lamp_centers.append(hood-Vector3.UP*1.28)
		piece(self,hood,Vector3(.54,.18,1.32),INK,Vector3(0,a,0))
		piece(self,hood-Vector3.UP*.108,Vector3(.45,.078,1.13),"ffe497",Vector3(0,a,0),luminous)
		for h in [6.1,6.4]:
			for k in range(4):
				var v=lamp+Vector3.UP*h
				plank(v+right*(k*11-11)-Vector3.UP*sin(k*PI/4)*0.5,v+right*((k+1)*11-11)-Vector3.UP*sin((k+1)*PI/4)*0.5,0.034,INK)

func balustrade(center,f,right,span,rot,rail,style):
	var at=center-f*1.89
	if style%3==0:
		piece(self,at-Vector3.UP*.63,Vector3(span,.56,.125),rail,rot)
	else:
		for j in [0,1]:
			piece(self,at-Vector3.UP*(.39+j*.29),Vector3(span,.047,.056),INK,rot)
	for i in range(int(span/1.5)+1):
		piece(self,at+right*(i*1.5-span*.5)-Vector3.UP*.54,Vector3(.073,.82,.079),INK,rot)
	piece(self,at-Vector3.UP*.13,Vector3(span+.12,.081,.12),"594843" if style%2==0 else INK,rot)
	for side in [-1,1]:
		piece(self,at+right*(span*.5*side)-Vector3.UP*.13-f*.55,Vector3(.074,.081,1.14),INK,rot)

func condenser(center,f,right,rot):
	var at=center-f*2.74+Vector3.UP*.49
	piece(self,at,Vector3(1.02,.62,.46),"d9cabe",rot)
	var fan=at+f*.244-right*.137
	piece(self,fan,Vector3(.51,.038,.51),"354556",Vector3(PI/2.,rot.y,0),tube)
	for bar in range(-2,3):
		piece(self,fan+f*.032+Vector3.UP*.086*bar,Vector3(.53,.025,.034),"b7afa9",rot)
	for side in [-1,1]:
		piece(self,at-Vector3.UP*.35+right*.38*side,Vector3(.061,.073,.59),INK,rot)
	piece(self,at+right*.316+f*.24,Vector3(.21,.075,.036),"9b5144",rot)

func district(map):
	var env=WorldEnvironment.new()
	env.environment=Environment.new()
	var e=env.environment
	e.background_mode=Environment.BG_SKY
	e.sky=Sky.new()
	atmosphere=e
	sky=ProceduralSkyMaterial.new()
	sky.sky_top_color=Color("354c86")
	sky.sky_horizon_color=Color("999abd")
	sky.ground_horizon_color=Color("87819b")
	sky.ground_bottom_color=Color("857084")
	e.sky.sky_material=sky
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color("bdc9ed")
	e.ambient_light_energy=0.42
	# The height and lamp volumes are integrated once at the scene depth.
	e.fog_enabled=false
	add_child(env)
	var sun=DirectionalLight3D.new()
	sun.sky_mode=DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sun.name="Evening"
	sun.rotation_degrees=Vector3(-36,-42,0)
	sun.light_color=Color("ffdeb2")
	sun.light_energy=0.31
	sun.shadow_enabled=not (OS.has_feature("web") or OS.has_feature("android"))
	sun.directional_shadow_max_distance=55
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	lighting(true)
	piece(self,Vector3(0,-0.34,0),Vector3(400,0.3,400),"50515c")
	var asphalt_node=MeshInstance3D.new()
	asphalt_node.name="BrokenAsphalt"
	asphalt_node.mesh=map.pavement.mesh()
	asphalt_node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	asphalt_node.material_override=Finishes.mineral("asphalt")
	add_child(asphalt_node)
	for r in map.blocks:
		if r.size.x==54:
			block(r)
	preload("res://scripts/chowk.gd").new().build(self,map)
	preload("res://scripts/signs.gd").new().install(self,map)
	for r in map.edges.slice(0,6):
		var mid=r.get_center()
		piece(self,Vector3(mid.x,1,mid.y),Vector3(r.size.x,2,r.size.y),"bd9275")
		for i in range(14):
			var x=rng.randf_range(r.position.x+3.1,r.end.x-3.1)
			var z=rng.randf_range(r.position.y+3.1,r.end.y-3.1)
			if z< -161 and absf(x)<20:
				continue
			var roof=rng.randf_range(8,43)*.5
			var tone=posmod(roundi(x*3+z*5),4)
			piece(self,Vector3(x,0,z),Vector3(6,roof*2.,6),["bf9a83","949b99","c4967a","b5a38f"][tone])
			# A few recessed-looking window bands on the skyline facing town.
			var facade=Vector3(-signf(x),0,0) if r.size.x<r.size.y else Vector3(0,0,-signf(z))
			var across=facade.cross(Vector3.UP)
			var size=across.abs()*1.65+Vector3.UP*1.14+facade.abs()*.06
			for floor_id in range(1,int(roof/3.)):
				for side in [-1,1]:
					var lit=posmod(floor_id*5+i*3+side,9)==0
					piece(self,Vector3(x,roof-floor_id*3.,z)+facade*3.01+across*side*1.27,size,"ffde95" if lit else "596273")
			if tone==1:
				piece(self,Vector3(x,roof+.59,z),Vector3(3.4,1.2,3.4),"6e777d")
	# Arrows mark available exits. A corner has just one, the court stays open.
	for side in [-1,1]:
		for road in map.SIDE:
			end_arrows(Vector3(side*map.LIMIT,1.04,road),Vector3.LEFT*side,road,-PI*.5)
			if side==1 or road!=0:
				end_arrows(Vector3(road,1.04,side*map.LIMIT),Vector3.FORWARD*side,road,0.)
	var wear=RandomNumberGenerator.new()
	wear.seed=2291
	for cross in map.SIDE:
		for axis in range(2):
			var a = axis*PI/2
			for i in range(-24,25):
				if i%12 in [0,1,-1]:
					continue
				var p=Vector3(cross,0.0,i*6).rotated(Vector3.UP,a)
				if wear.randf()>.21:
					var tint=["e1d8b7","afa997","908f8b","b5ab93"][wear.randi()%4]
					piece(self,p,Vector3(.125,.012,wear.randf_range(1.2,3.18)),tint,Vector3(0,a,0))
				for side in [-1,1]:
					if wear.randf()>.3:
						piece(self,p+Vector3(7.45*side,0,0).rotated(Vector3.UP,a),Vector3(.1,.012,wear.randf_range(1.8,5.84)),"a89061",Vector3(0,a,0))
	for z in [12,-60,60,-132]:
		for i in range(-7,8):
			if wear.randf()>.09:
				piece(self,Vector3(i,0,z),Vector3(.53,.01,wear.randf_range(1.54,2.65)),"b5ac97" if i%3 else "8e8b85")
	venue()
	for rect in map.props:
		var shade=["99433f","34515c","e8d6b5"][rng.randi_range(0,2)]
		var pos=rect.get_center()
		var n=part(self,Vector3(pos.x,0,pos.y))
		n.rotation.y=-PI/2.
		var size=Vector2(2.04,4.7)
		var panel=preload("res://scripts/fleet.gd").fit(n,size,shade,false,false)
		map.lot.append({"node":n,"p":pos,"home_pos":pos,"size":size,"forward":Vector2.RIGHT,
			"box":map.box(pos,PI*.5,size),"stationary":true,"bike":false,"rick":false,
			"v":0.,"mass":1280.,"damage":[0,0,0,0],"finish":traffic_finish(n,panel,size),"hit":false})
	bake()
	market.hire(self)
	for i in range(map.guests.size()):
		var pos=Vector3(map.guests[i].x,0,map.guests[i].y)
		var guest=human(["b44449","166c65","a14c76","d89240"][i%4])
		venue_people.append(guest)
		guest.position=pos
		guest.rotation.y=-signf(pos.x)*1.57

func venue():
	piece(self,Vector3(0,0,-166),Vector3(38,0.01,26),"aa8673")
	piece(self,Vector3(0,5,-181),Vector3(38,10,4),"d5a476")
	piece(self,Vector3(0,3.25,-178.93),Vector3(6.6,6.5,0.04),"622336")
	piece(self,Vector3(0,0.02,-176.5),Vector3(4.2,0.03,5),"9c3541")
	for s in [-1,1]:
		for x in [3.6,5,9,14,17]:
			piece(self,Vector3(s*x,4,-178.8),Vector3(0.55,8,0.8),WHITE)
			for h in [0.45,1,6,7.85]:
				piece(self,Vector3(s*x,h,-178.7),Vector3(0.85,0.28,1),BRASS)
		for x in [4,8,12,16]:
			piece(self,Vector3(s*x,0.016,-164),Vector3(0.09,0.01,6),WHITE)
		palm(16*s,-176,9.3)
	for i in range(29):
		var a=i*PI/28
		var p=Vector3(3.7*cos(a),4.2+3.7*sin(a),-178)
		piece(self,p,Vector3(0.88,0.86,0.9),["fb6449","ffe497","da3953"][i%3],Vector3.ZERO,ball)
		piece(self,p+Vector3(0,-0.2,0.43),Vector3.ONE*0.23,"ffe497",Vector3.ZERO,ball)
	for z in range(-176,-151,6):
		for s in [-1,1]:
			plank(Vector3(18*s,0,z),Vector3(18*s,8,z),0.12,INK)
		for i in range(-18,19):
			var h=5.8+2.2*pow(i/18.0,2)
			var p=Vector3(i,h,z)
			if i<18:
				plank(p,Vector3(i+1,5.8+2.2*pow((i+1)/18.0,2),z),0.04,INK)
			piece(self,p,Vector3(0.19,0.27,0.19),"ffe497",Vector3.ZERO,ball)
	label3(self,"R O S E    M A R Q U E E",Vector3(0,8.95,-178.55),0,1.04,"703439")
	urdu("خوش آمدید",Vector3(0,5.27,-178.1),0,1.07)
	label3(self,"FAMILY    •    ENTRANCE",Vector3(0,3.66,-178.1),0,0.39)
	for side in [-1,1]:
		for x in [6.8,11.5]:
			piece(self,Vector3(x*side,3.65,-178.89),Vector3(2.24,5.65,0.13),"924349")
			piece(self,Vector3(x*side,6.58,-178.64),Vector3(2.82,0.19,0.49),BRASS)
			for j in range(5):
				piece(self,Vector3(x*side,1.5+j*1.07,-178.72),Vector3(0.49,0.49,0.11),"ffce70",Vector3(0,0,0.785))
		for j in range(6):
			var x=side*(4.75+j*1.57)
			piece(self,Vector3(x,8.0,-178.56),Vector3(0.81,0.63,0.9),"df434d",Vector3.ZERO,ball)
			piece(self,Vector3(x+side*0.65,7.8,-178.53),Vector3(0.72,0.59,0.96),"ffb136",Vector3.ZERO,ball)
		for i in range(4):
			piece(self,Vector3(side*16.7,0.16,-155-i*6),Vector3(1.25,0.3,1.26),"9c503c")
			piece(self,Vector3(side*16.7,0.75,-155-i*6),Vector3(1.31,1.25,1.32),"558153",Vector3.ZERO,ball)

# Shared tailored silhouettes keep the animated limb pivots used by pedestrian physics.
const Tailor=preload("res://scripts/forms.gd")
var clothes={}
var fabrics={}

func fabric(node,col):
	if not fabrics.has(col):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(col).lightened(.04)
		m.albedo_texture=preload("res://assets/surfaces/plaster.png")
		m.uv1_triplanar=true
		m.uv1_scale=Vector3.ONE*2.5
		m.roughness=.92
		fabrics[col]=m
	node.material_override=fabrics[col]
var distant={}
var portraits=preload("res://scripts/portraits.gd").new()

# Replace small costume pieces with one coloured mesh at street distance.
# The independent legs still walk, and all collision bodies stay active.
func distant_body(body,col,skin,index,casual):
	if not (OS.has_feature("web") or OS.has_feature("android")):
		return
	var key=[col,index]
	if not distant.has(key):
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var hair=portraits.HAIR[index] if index<6 else "d1ad97"
		var parts=[[clothes.shirt if casual else clothes.tunic,col,Vector3.ZERO], [portraits.neck,skin,Vector3.ZERO],
				[portraits.back,skin,Vector3(0,1.543,.043)], [portraits.crown,hair,Vector3(0,1.543,.017)]]
		# Add both arms and legs to one distant silhouette, instead of drawing
		# separate sleeves, hands, shoes and joints for every tiny figure.
		var lower="273444" if casual else ("ded1bc" if index%3 else col)
		for side in [-1,1]:
			var hip=Vector3(side*.101,.862,side*.076)
			var shoulder=Vector3(side*.227,1.25,-side*.064)
			parts.append([clothes.trouser,lower,hip])
			parts.append([clothes.shin,lower,hip-Vector3.UP*.406])
			parts.append([clothes.shoe,INK,hip-Vector3.UP*.85])
			parts.append([clothes.sleeve,col,shoulder])
			parts.append([clothes.forearm,skin if casual else col,shoulder-Vector3.UP*.307])
		for item in parts:
			var arrays=item[0].surface_get_arrays(0)
			var vertices=arrays[Mesh.ARRAY_VERTEX]
			var normals=arrays[Mesh.ARRAY_NORMAL]
			var ids=arrays[Mesh.ARRAY_INDEX]
			for i in (ids if ids!=null else range(vertices.size())):
				st.set_color(Color(item[1]))
				st.set_normal(normals[i])
				st.add_vertex(vertices[i]+item[2])
		st.index()
		distant[key]=st.commit()
	var proxy=MeshInstance3D.new()
	proxy.mesh=distant[key]
	var tint=StandardMaterial3D.new()
	tint.vertex_color_use_as_albedo=true
	proxy.material_override=web.finish_for(tint)
	proxy.visibility_range_begin=23.3
	proxy.visibility_range_end=74.
	body.add_child(proxy)

func human(col,variant=0):
	if clothes.is_empty():
		clothes.tunic=Tailor.loft([[.55,.474,-.159,.162],[.567,.474,-.165,.16],[.79,.424,-.138,.146],[.91,.377,-.137,.152],[1.09,.393,-.135,.141],[1.19,.42,-.149,.153],[1.27,.45,-.131,.133],[1.324,.39,-.108,.107],[1.377,.164,-.078,.063]],.85,18,true,true,true)
		clothes.shirt=Tailor.loft([[.847,.406,-.146,.144],[.892,.395,-.145,.147],[.91,.387,-.14,.145],[.94,.394,-.139,.148],[1.09,.393,-.135,.141],[1.19,.42,-.149,.153],[1.27,.45,-.131,.133],[1.324,.39,-.108,.107],[1.377,.164,-.078,.063]],.85,18,true,true,true)
		clothes.sleeve=Tailor.loft([[-.339,.117,-.061,.056],[-.283,.142,-.075,.071],[-.237,.132,-.069,.08],[-.065,.152,-.083,.089],[.021,.152,-.085,.083],[.063,.082,-.048,.043]],.91,12,true,true,true)
		clothes.forearm=Tailor.loft([[-.278,.097,-.054,.05],[-.227,.114,-.058,.054],[-.083,.133,-.066,.066],[-.044,.131,-.064,.061],[.02,.116,-.062,.053]],.92,12,true,true,true)
		clothes.trouser=Tailor.loft([[-.439,.149,-.074,.084],[-.354,.171,-.088,.093],[-.173,.184,-.103,.11],[.0,.205,-.122,.126],[.055,.172,-.094,.102]],.94,12,true,true,true)
		clothes.shin=Tailor.loft([[-.378,.137,-.088,.067],[-.348,.151,-.088,.076],[-.314,.135,-.078,.064],[-.161,.173,-.101,.081],[-.044,.15,-.085,.074],[.041,.153,-.067,.085]],.88,12,true,true,true)
		clothes.shoe=Tailor.loft([[-.004,.132,-.084,.197],[.044,.134,-.088,.197],[.071,.126,-.087,.18],[.11,.103,-.075,.079],[.123,.093,-.057,.045]],.68,14,true,true,true)
	var body=part(self)
	var limbs=[]
	var scarf=col in ["9e4064","ab4974","784a87","a14c76","d2bd8c"]
	var index=(6+posmod(col.hex_to_int()+variant,3)) if scarf else posmod(col.hex_to_int()+variant,6)
	if col in ["506a87","996939","ae6846","4a6277","8d513a"]:
		index={"506a87":1,"996939":2,"ae6846":3,"4a6277":4,"8d513a":5}[col]
	if col=="9e4064":
		index=6
	if col in ["326783","c48c35","406553"]:
		index={"326783":4,"c48c35":1,"406553":2}[col]
	var complexion=portraits.COMPLEXION[index]
	var casual=index in [0,4]
	var lower="273444" if casual else ("ded1bc" if index%3 else col)
	var trim=["ddbd96","b7d9d7","ecbd7a","a8b8ce","f4dcca"][col.hex_to_int()%5]
	fabric(piece(body,Vector3.ZERO,Vector3.ONE,col,Vector3.ZERO,clothes.shirt if casual else clothes.tunic),col)
	piece(body,Vector3.ZERO,Vector3.ONE,complexion,Vector3.ZERO,portraits.neck)
	portraits.build(self,body,index,trim)
	var detail=Tailor.new(body,24.)
	var shadow=detail.contact(body,Vector3(.58,1.,.35),.48)
	shadow.name="GroundShade"
	shadow.visibility_range_end=23.
	if scarf:
		detail.put(Vector3(.119,1.041,.145),Vector3(.126,.597,.039),trim,detail.rounded,Vector3(0,0,.104))
		for j in 3:
			detail.put(Vector3(.15,.766+j*.015,.17),Vector3(.116,.007,.008),col)
	elif casual:
		detail.put(Vector3(0,.861,.007),Vector3(.397,.033,.292),"252224",detail.egg)
		detail.put(Vector3(0,.869,.153),Vector3(.057,.034,.01),"b2a68b")
	else:
		detail.put(Vector3(0,1.358,.002),Vector3(.177,.059,.169),col,detail.rod)
		detail.put(Vector3(-.093,1.131,.127),Vector3(.114,.114,.011),col,detail.box,Vector3(0,-.29,0))
		detail.line(Vector3(-.14,1.183,.121),Vector3(-.049,1.183,.154),.004,trim)
		detail.line(Vector3(-.123,1.19,.132),Vector3(-.122,1.137,.136),.009,INK)
	for j in 4:
		detail.put(Vector3(0,1.241-j*.067,.156-.003*j),Vector3.ONE*.012,trim,detail.egg)
	for s in [-1,1]:
		var leg=part(body,Vector3(s*.092,.862,0))
		var knee=part(leg,Vector3(0,-.406,0))
		var shoe=part(knee,Vector3(0,-.444,0))
		var arm=part(body,Vector3(s*.209,1.25,0))
		var elbow=part(arm,Vector3(s*.032,-.306,0))
		leg.set_meta("knee",knee)
		leg.set_meta("shoe",shoe)
		arm.set_meta("elbow",elbow)
		elbow.rotation.x=-.18
		limbs.append(leg)
		limbs.append(arm)
		fabric(piece(leg,Vector3.ZERO,Vector3.ONE,lower,Vector3.ZERO,clothes.trouser),lower)
		fabric(piece(knee,Vector3.ZERO,Vector3.ONE,lower,Vector3.ZERO,clothes.shin),lower)
		piece(shoe,Vector3.ZERO,Vector3.ONE,"332820" if not casual else INK,Vector3.ZERO,clothes.shoe)
		fabric(piece(arm,Vector3.ZERO,Vector3.ONE,col,Vector3(0,0,s*.11),clothes.sleeve),col)
		var sleeve=piece(elbow,Vector3.ZERO,Vector3.ONE,complexion if casual else col,Vector3.ZERO,clothes.forearm)
		if not casual:
			fabric(sleeve,col)
		piece(elbow,Vector3(0,-.318,0),Vector3(.068,.112,.089),complexion,Vector3.ZERO,detail.egg)
		var fingers=Tailor.new(elbow,15.)
		for j in 4:
			fingers.put(Vector3(-s*.008,-.376,.018*(j-1.5)),Vector3(.03,.077-.009*absf(j-1.),.022),complexion,fingers.egg,Vector3(.07,0,-s*.24))
		fingers.put(Vector3(-s*.025,-.326,.043),Vector3(.031,.074,.033),complexion,fingers.egg,Vector3(.42,0,0))
		fingers.flush()
		if casual:
			detail.put(Vector3(s*.054,1.323,.092),Vector3(.115,.03,.038),lower,detail.egg,Vector3(0,0,s*.71))
		else:
			piece(elbow,Vector3(0,-.26,0),Vector3(.109,.029,.111),trim,Vector3.ZERO,tube)
	if not casual:
		detail.line(Vector3(-.01,1.353,.085),Vector3(-.011,1.265,.137),.008,trim)
		detail.line(Vector3(-.011,1.265,.137),Vector3(-.011,1.076,.15),.008,trim)
		for side in [-1,1]:
			detail.put(Vector3(side*.05,1.325,.084),Vector3(.037,.102,.026),col,detail.rounded,Vector3(-.52,0,-side*.66))
	detail.flush()
	if (OS.has_feature("web") or OS.has_feature("android")):
		for element in body.find_children("*","GeometryInstance3D",true,false):
			element.visibility_range_end=minf(24.,element.visibility_range_end) if element.visibility_range_end>0. else 24.
		distant_body(body,col,complexion,index,casual)
	body.set_meta("joints",limbs)
	return body

func joints(body):
	return body.get_meta("joints")

func coachwork(parent,profiles,paint):
	# Cross sections describe width, height and fore/aft limits of each body panel.
	var builder=SurfaceTool.new()
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev=[]
	for section in profiles:
		var y=section[0]
		var w=section[1]*0.5
		var nose=section[2]
		var tail=section[3]
		var bevel=section[4]
		var points=[
			Vector3(-w+bevel,y,nose),Vector3(w-bevel,y,nose),
			Vector3(w,y,nose+bevel),Vector3(w,y,tail-bevel),
			Vector3(w-bevel,y,tail),Vector3(-w+bevel,y,tail),
			Vector3(-w,y,tail-bevel),Vector3(-w,y,nose+bevel)]
		if prev.size()>0:
			for k in range(8):
				var j=(k+1)%8
				for v in [prev[k],points[j],points[k],prev[k],prev[j],points[j]]:
					builder.add_vertex(v)
		prev=points
	for k in range(1,7):
		for j in [0,k,k+1]:
			builder.add_vertex(prev[j])
	builder.generate_normals()
	var body=MeshInstance3D.new()
	body.mesh=builder.commit()
	body.material_override=mat(paint)
	parent.add_child(body)
	return body

func traffic_skin(n,sz,paint):
	var w=sz.x
	var l=sz.y*.5
	return coachwork(n,[[.22,w-.13,-l+.08,l-.08,.16],[.36,w,-l,l,.09],
		[.63,w,-l,l,.09],[.85,w-.04,-l+.07,l-.07,.11],[.94,w-.08,-l+.2,l-.2,.11]],paint)

func traffic_finish(n,panel,sz):
	var shadow=Tailor.new(n).contact(n,Vector3(sz.x*.84,1.,sz.y*.75),.76)
	shadow.visibility_range_end=52.
	for side in [-1,1]:
		piece(n,Vector3(0,.36,side*sz.y*.5),Vector3(sz.x-.14,.13,.07),INK)
	return preload("res://scripts/bodywork.gd").new(self,n,panel,sz,[])

func car(i):
	if i==0:
		return preload("res://scripts/hatch.gd").new().build(self)
	if i in [1,3,4]:
		return preload("res://scripts/touring.gd").new().build(self,i)
	var root=part(self)
	var w=Motor.SIZE[i].x
	var l=Motor.SIZE[i].y
	Tailor.new(root).contact(root,Vector3(w*.81,1.,l*.75),.74)
	var paint=PAINT[i]
	var tall=2.26 if i==2 else 1.51
	var front=-l/2.0+ (0.54 if i==2 else 1.15)
	var rear=l/2.0- [0.24,0.92,0.12][i]
	var roof=part(root)
	roof.name="Shell"
	var shade=piece(root,Vector3(0,0.024,0),Vector3(w*1.24,0.007,l*1.075),"37333a",Vector3.ZERO,tube)
	shadowless(shade)
	var wheels=[]
	var lamps=[]
	var doors=[]
	var headlights=[]
	var soft=Tailor.new(roof).rounded
	var panel=coachwork(roof,[
		[0.23,w-0.16,-l/2+0.08,l/2-0.08,0.18],
		[0.35,w-0.02,-l/2,l/2,0.14],
		[0.65,w,-l/2+0.03,l/2-0.026,0.14],
		[0.8,w-0.03,-l/2+0.105,l/2-0.078,0.17],
		[0.916,w-0.105,-l/2+0.33,l/2-0.13,0.20],
		[0.974,w-0.12,front-0.28,rear+0.12,0.165]
	],paint)
	var glazing=coachwork(roof,[[0.94,w-0.117,front-0.31,rear+0.12,0.115],[tall,w-0.314,front+0.08,rear-0.1,0.102]],GLASS)
	if i==1:
		var tint=StandardMaterial3D.new()
		tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		tint.albedo_color=Color("49617680")
		tint.roughness=.17
		glazing.material_override=tint
		piece(roof,Vector3(0,.66,1.037),Vector3(w-.19,.82,.19),"433c39",Vector3(-.14,0,0))
	coachwork(roof,[[tall-0.03,w-0.25,front+0.016,rear-0.042,0.129],[tall+0.054,w-0.38,front+0.124,rear-0.108,0.15]],paint)
	for side in [-1,1]:
		piece(roof,Vector3(0,0.35,side*(l/2-0.031)),Vector3(w-0.2,0.149,0.084),INK)
		if side==-1:
			for j in range(4):
				piece(roof,Vector3(0,0.31+0.029*j,-l/2-0.016),Vector3(w-0.62,0.011,0.017),"647075")
			for s in [-1,1]:
				piece(roof,Vector3(s*(w/2-0.24),0.36,-l/2-0.02),Vector3(0.15,0.056,0.024),"ffdda5")
	for side in [-1,1]:
		var z = front if side==-1 else rear
		for s in [-1,1]:
			var A=Vector3(s*(w/2-0.09),0.92,z+side*(0.31 if side<0 else 0.127))
			var B=Vector3(s*(w/2-0.158),tall,z-side*0.09)
			var rod=piece(roof,(A+B)/2,Vector3(0.09,0.09,A.distance_to(B)+.052),paint,Vector3.ZERO,soft)
			rod.look_at_from_position((A+B)/2,B,Vector3.FORWARD)
			var pivot=part(root,Vector3(s*(w/2-0.055),0.335,side*Motor.BASE[i]/2))
			var tire=part(pivot)
			wheels.append(tire)
			for r in [0.66,0.421,0.31,0.14]:
				var tint=INK if r>0.5 or r==0.31 else "b1b5b5"
				piece(tire,Vector3(s*(0.66-r)*0.055,0,0),Vector3(r,0.224,r),tint,Vector3(0,0,PI/2),tube)
			for n in range(5):
				piece(tire,Vector3(0.139*s,0,0),Vector3(0.018,0.033,0.36),"b1b5b5",Vector3(n*PI/5,0,0))
			var lamp=piece(roof,Vector3(s*(w/2-0.298),0.69,side*(l/2-0.032)),Vector3(0.455,0.158,0.083),"e6e5d6" if side<0 else "bb2736",Vector3(0,side*s*.112,0),soft)
			if side>0:
				lamps.append(lamp)
			else:
				headlights.append(lamp)
			piece(roof,Vector3(s*(w/2-0.158),0.707,side*(l/2-0.021)),Vector3(0.07,0.119,0.072),BRASS,Vector3.ZERO,soft)
		piece(roof,Vector3(0,0.55,side*(l/2-0.054)),Vector3(0.51,0.15,0.081),"ffd57c")
		label3(roof,["KA • 802","KHI • 49","ST • 521"][i],Vector3(0,0.554,side*(l/2+0.006)),0 if side>0 else PI,0.088,INK)
		piece(roof,Vector3(side*(w/2-0.078),0.96,(front+rear)*0.5),Vector3(0.049,0.036,rear-front+0.28),INK)
		piece(roof,Vector3(side*(w/2-0.10),1.21,front+0.93),Vector3(0.051,0.55,0.105),INK,Vector3(0,0,0.175*side))
		piece(roof,Vector3(side*(w/2+0.045),1.07,front+0.018),Vector3(0.24,0.155,0.15),paint,Vector3.ZERO,soft)
		piece(roof,Vector3(side*(w/2+0.047),1.076,front+0.094),Vector3(0.202,0.115,0.019),"8bb5c4",Vector3.ZERO,ball)
		piece(roof,Vector3(side*w/2,0.439,0),Vector3(0.03,0.07,l*0.51),INK)
		for j in [0.72,1.5]:
			piece(roof,Vector3(side*w/2,0.79,front+j),Vector3(0.044,0.052,0.19),INK,Vector3.ZERO,soft)
		if i==2:
			piece(roof,Vector3(side*(w/2-0.06),1.54,0.72),Vector3(0.12,1.39,3.46),paint)
			piece(roof,Vector3(side*(w/2+0.01),1.32,0.72),Vector3(0.026,0.36,3.46),TEAL)
			var door=part(roof,Vector3(side,0,l/2))
			doors.append(door)
			piece(door,Vector3(-0.5*side,1.42,0),Vector3(0.99,1.67,0.08),paint)
			piece(door,Vector3(-0.5*side,1.73,0.05),Vector3(0.85,0.61,0.04),GLASS)
			piece(door,Vector3(-0.86*side,1.22,0.067),Vector3(0.09,0.21,0.03),INK)
	piece(roof,Vector3(0,0.69,-l/2+0.018),Vector3(w-1.055,0.174,0.11),INK)
	if i!=2:
		piece(roof,Vector3(0,0.9,l/2-0.083),Vector3(0.89,0.055,0.05),INK)
		piece(roof,Vector3(0,1.478,rear-0.005),Vector3(w-0.24,0.074,0.24),paint)
	if i==2:
		piece(roof,Vector3(0,0.98,-l/2+0.125),Vector3(w-0.13,0.33,0.185),paint)
		piece(roof,Vector3(0,1.12,-l/2+0.095),Vector3(w-0.27,0.067,0.15),INK)
	var interior=part(root)
	var dy=0.31 if i==2 else 0.0
	piece(interior,Vector3(0,0.83+dy,front+0.1),Vector3(w-0.18,0.32,0.45),INK)
	var gauge=label3(interior,"0 km/h",Vector3(0.37,1.036+dy,front+0.235),0,0.042,"a7ffdc")
	piece(interior,Vector3(0.37,1.035+dy,front+0.196),Vector3(0.36,0.112,0.055),"0c1722")
	for j in range(7):
		piece(interior,Vector3(-0.16+0.04*j,0.937+dy,front+0.33),Vector3(0.016,0.068,0.021),"4f666a")
	for s in [-1,1]:
		piece(interior,Vector3(0.405*s,0.69,front+(1.31 if i==1 else 1.1)),Vector3(0.55,0.85,0.25),"684639")
		piece(interior,Vector3(0.405*s,1.15,front+(1.31 if i==1 else 1.1)),Vector3(0.32,0.26,0.16),INK)
	var wheel = part(interior,Vector3(0.374,0.927+dy,front+0.45))
	var ring=TorusMesh.new()
	ring.inner_radius=0.15
	ring.outer_radius=0.185
	piece(wheel,Vector3.ZERO,Vector3.ONE,INK,Vector3(PI/2,0,0),ring)
	piece(wheel,Vector3.ZERO,Vector3(0.34,0.064,0.06),"464552")
	piece(wheel,Vector3.ZERO,Vector3(0.107,0.091,0.08),INK)
	var finish=preload("res://scripts/bodywork.gd").new(self,roof,panel,Motor.SIZE[i],headlights)
	return {"node":root,"finish":finish,"shell":roof,"wheels":wheels,"tail":lamps,"doors":doors,"gauge":gauge,"steering":wheel,"eye":Vector3(0.374,1.30 if i!=2 else 1.63,front+0.98)}

func shadowless(obj):
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func pose(car_model,m,braking,cockpit=false):
	var root=car_model.node
	var lit=m.headlights(night)
	var direction=Vector2.UP.rotated(m.yaw)
	RenderingServer.global_shader_parameter_set("headlights",Vector4(m.pos.x,m.pos.y,direction.x,direction.y) if lit and m.damage[0]<=22 else Vector4(8000,8000,0,-1))
	if car_model.has("beam"):
		car_model.beam.light_energy=3.55*maxf(.05,1.-m.damage[0]*.017) if lit else 0.
	car_model.finish.apply_damage(m.damage,self)
	var front="53443d" if m.damage[0]>22 else "fff3c1" if lit else "abb6bd"
	if car_model.get("front_tint")!=front:
		car_model.front_tint=front
		for lamp in car_model.finish.front_lights:
			lamp.material_override=mat(front)
	root.position=Vector3(m.pos.x,0,m.pos.y)
	root.rotation.y=-m.yaw
	car_model.shell.visible=m.model!=2 or not cockpit
	car_model.shell.position.y=-m.drop
	car_model.shell.rotation.x=m.accel*0.003+m.pitch
	car_model.shell.rotation.z=m.steer*m.speed*0.008+m.roll
	car_model.gauge.visible=cockpit and m.model==2
	if cockpit and m.model!=2 and not car_model.has("dash"):
		car_model.dash=preload("res://scripts/cockpit.gd").new(self,car_model,m.model)
	if car_model.has("dash"):
		car_model.dash.display(m,cockpit,lit)
	if car_model.gauge.visible:
		car_model.gauge.text=("%d km/h  "%roundi(absf(m.speed)*3.6))+("D" if m.gear>0 else "R")
	car_model.steering.rotation.z=-m.steer*5
	for k in range(4):
		var tire=car_model.wheels[k]
		tire.position.y=-m.dips[k]
		tire.rotation.x=m.spin
		if k<2:
			tire.get_parent().rotation.y=-m.steer
	var rear="472728" if m.damage[2]>22 else "ff1735" if braking else ("ffe497" if m.gear<0 else "a72536")
	if car_model.get("rear_tint")!=rear:
		car_model.rear_tint=rear
		for lamp in car_model.tail:
			lamp.material_override=mat(rear)
