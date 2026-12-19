extends RefCounted
## Each head has the same neck pivot. Nine indexed face surfaces share a single atlas.
const Gait=preload("res://scripts/gait.gd")
const Kit=preload("res://scripts/forms.gd")
const COMPLEXION=["af6e4e","a06343","a6684d","bb7a52","ba7451","995e44","cc906d","a0654b","b67855"]
const HAIR=["221c1b","2d2521","8b8580","201919","241c1b","595352","211912","2c2320","544b44"]
var faces={}
var skin=StandardMaterial3D.new()
var crown
var back
var wrap
var tuft
var neck

func _init():
	skin.albedo_texture=preload("res://assets/surfaces/residents.png")
	skin.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	skin.roughness=.74
	skin.emission_enabled=true
	skin.emission_texture=skin.albedo_texture
	skin.emission_energy_multiplier=.066
	back=Kit.loft([[-.117,.052,.027,.075],[-.101,.103,-.015,.082],[-.07,.146,-.064,.08],[-.038,.17,-.089,.062],[.017,.181,-.111,.052],[.066,.18,-.106,.045],[.123,.128,-.072,.038]],.89,22,true,true,true)
	neck=Kit.loft([[1.279,.181,-.08,.073],[1.346,.13,-.064,.059],[1.397,.115,-.063,.063],[1.43,.133,-.061,.074],[1.485,.156,-.068,.085]],.88,18,true,true,true)
	crown=Kit.loft([[-.048,.116,-.102,-.046],[-.013,.168,-.127,-.018],[.045,.202,-.132,.028],[.076,.204,-.127,.084],[.107,.188,-.112,.1],[.133,.151,-.088,.084],[.147,.086,-.05,.058],[.15,.044,-.019,.03]],.89,22,true,true,true)
	wrap=Kit.loft([[-.305,.402,-.161,-.01],[-.255,.437,-.18,.047],[-.169,.319,-.158,.052],[-.071,.264,-.141,.043],[.03,.236,-.147,.053],[.085,.225,-.145,.104],[.127,.195,-.123,.108],[.155,.113,-.073,.088],[.166,.044,-.05,.051]],.95,24,true,true,true)
	tuft=Kit.loft([[-.03,.008,-.005,.004,-.02],[.002,.049,-.019,.018],[.03,.036,-.019,.011,.016],[.043,.003,-.007,-.005,.026]],.92,9,true,true,true)

func surface(index):
	if faces.has(index):
		return faces[index]
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tile=Vector2(index%3,index/3)
	var eyes=[.319,.307,.313,.277,.278,.276,.317,.288,.3][index]
	var brow=eyes-.08
	var nose=[.584,.586,.60,.54,.55,.55,.625,.61,.58][index]
	var mouth=[.78,.765,.76,.724,.733,.733,.825,.81,.8][index]
	var key=[.017,brow,eyes,nose,mouth,.984]
	var rows=[.0,.295,.42,.66,.81,1.]
	for j in 21:
		var v=j*.05
		var row=0
		while rows[row+1]<v:
			row+=1
		var t=lerpf(key[row],key[row+1],inverse_lerp(rows[row],rows[row+1],v))
		var jaw=smoothstep(.6,1.,v)
		var width=[.092,.088,.095,.091,.089,.097,.088,.091,.089][index]
		for i in 21:
			var u=i*.05
			var sine=(u-.5)*1.96
			var x=sine*(width-.034*jaw)
			var y=.11-.222*v+.018*jaw*sine*sine
			var z=.01+.103*sqrt(1.-sine*sine)-.012*pow(2.*v-1.,2)+.03*jaw*(1.-sqrt(1.-sine*sine))
			z+=.0045*exp(-pow((absf(x)-.031)/.022,2)-pow((v-.325)/.061,2))
			z+=.004*exp(-pow((absf(x)-.013)/.008,2)-pow((v-.651)/.029,2))
			z+=.006*exp(-pow(x/.027,2)-pow((v-.922)/.056,2))
			z+=.025*exp(-pow(x/.018,2)-pow((v-.611)/.127,2))
			z-=.006*exp(-pow((absf(x)-.04)/.02,2)-pow((v-.42)/.06,2))
			z+=.007*exp(-pow((absf(x)-.045)/.023,2)-pow((v-.55)/.093,2))
			z+=.006*exp(-pow(x/.031,2)-pow((v-.8)/.041,2))
			st.set_uv((tile+Vector2(.024+.952*u,t))/3.)
			st.add_vertex(Vector3(x,y,z))
			if j>0 and i>0:
				var q=j*21+i
				for n in [q-22,q-21,q,q-22,q,q-1]:
					st.add_index(n)
	st.generate_normals()
	# Reuse one set of face surfaces per atlas tile. The live instances can
	# close their lids and lower the jaw without rebuilding any triangles.
	var mesh=ArrayMesh.new()
	mesh.add_blend_shape("Lids")
	mesh.add_blend_shape("Speech")
	mesh.blend_shape_mode=Mesh.BLEND_SHAPE_MODE_RELATIVE
	var source=st.commit_to_arrays()
	var shapes=[]
	for shape in 2:
		var data=[]
		data.resize(Mesh.ARRAY_MAX)
		var delta=PackedVector3Array()
		for point in source[Mesh.ARRAY_VERTEX]:
			var eye=exp(-pow((absf(point.x)-.033)/.022,4)-pow((point.y-.017)/.019,2))
			var jaw=(1.-smoothstep(-.078,-.038,point.y))*(1.-smoothstep(.025,.071,absf(point.x)))
			delta.append(Vector3(0,(.017-point.y)*eye*1.21,.002*eye) if shape==0 else Vector3(0,-.009*jaw,-.002*jaw))
		data[Mesh.ARRAY_VERTEX]=delta
		var normals=PackedVector3Array()
		normals.resize(delta.size())
		data[Mesh.ARRAY_NORMAL]=normals
		shapes.append(data)
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,source,shapes)
	faces[index]=mesh
	return faces[index]

func build(w,body,index,trim):
	var head=w.part(body,Vector3(0,1.543,.017))
	head.name="Head"
	body.set_meta("head",head)
	var kit=Kit.new(head,26.)
	var col=COMPLEXION[index]
	kit.mesh_node(head,back,Vector3.ZERO,Vector3.ONE,col)
	var face=kit.mesh_node(head,surface(index),Vector3.ZERO,Vector3.ONE,skin)
	head.set_meta("expression",face)
	if index>=6:
		w.piece(head,Vector3.ZERO,Vector3.ONE,trim,Vector3.ZERO,wrap)
		kit.put(Vector3(0,-.207,.065),Vector3(.44,.134,.282),trim,kit.egg,Vector3(.28,0,.26))
		for s in [-1,1]:
			kit.put(Vector3(.103*s,-.018,.028),Vector3(.046,.275,.151),trim,kit.egg,Vector3(-.22,0,-s*.10))
			var hem=Color(trim).darkened(.15).to_html(false)
			for i in 10:
				var t=i/10.
				var a=Vector3(s*(.073+.008*sin(t*PI)),.091-.213*t,.069+.019*sin(PI*(t+.15)))
				var b=Vector3(s*(.073+.008*sin((t+.1)*PI)),.091-.213*(t+.1),.069+.019*sin(PI*(t+.25)))
				kit.line(a,b,.008,hem)
			kit.put(Vector3(.103*s,-.076,.013),Vector3(.042,.208,.152),hem,kit.egg,Vector3(.24,0,.19*s))
	else:
		var hair=HAIR[index]
		var h=[1.08,1.03,.99,1.02,1.06,1.][index]
		w.piece(head,Vector3.ZERO,Vector3(1,h,1),hair,Vector3(0,0,.026),crown)
		for s in [-1,1]:
			kit.put(Vector3(.09*s,0,.006),Vector3(.031,.058,.025),col,kit.egg)
			kit.put(Vector3(.093*s,-.014,.011),Vector3(.022,.024,.023),col,kit.egg)
			kit.put(Vector3(.098*s,.001,.015),Vector3(.012,.034,.01),"854a32",kit.egg)
			kit.put(Vector3(.088*s,.047,.016),Vector3(.026,.083,.067),hair,kit.egg,Vector3(.33,0,0))
			if index in [2,5]:
				kit.put(Vector3(.073*s,-.046,.044),Vector3(.022,.083,.043),hair,kit.egg,Vector3(-.4,s*.26,-s*.21))
				for j in 8:
					var f=j/7.
					kit.put(Vector3(s*(.017+.069*f),.083+.024*(1.-f),.077-.048*f),Vector3(.52,.65,.64),hair,tuft,Vector3(-.32,.05,s*.12))
			kit.put(Vector3(.086*s,.034,.021),Vector3(.018,.086,.03),hair,kit.egg)
		if index in [0,3,4]:
			for j in 15:
				var f=j/14.
				kit.put(Vector3(.16*f-.08,.105+.018*sin(PI*f)+.006*sin(j*17),.05+.035*sin(PI*f)),Vector3(.85,.91+.18*cos(15*f),1.),hair,tuft,Vector3(-.41,.2,.36*sin(7.*f)+.11*sin(j*11.)))
	kit.flush()

static func stride(limbs,phase,moving,weight=1.):
	for i in 2:
		var a=phase+PI*i
		var swing=cos(a-.19)*weight if moving else 0.
		var leg=limbs[i*2] # phase follows ground speed
		var arm=limbs[i*2+1]
		var knee=leg.get_meta("knee")
		var elbow=arm.get_meta("elbow")
		var foot=Gait.foot(a,TAU/5.1) if moving else Vector3.ZERO
		var roll=foot.z*weight
		var rise=absf(sin(roll))*(.19 if roll>0. else .08)+foot.y*weight
		var angles=Gait.solve(.406,.444,foot.x*weight,.849-rise-(.015+.044*pow(cos(a),2))*weight)
		leg.rotation.x=angles.x if moving else 0.
		knee.rotation.x=angles.y if moving else .05
		leg.get_meta("shoe").rotation.x=-leg.rotation.x-knee.rotation.x+roll
		arm.rotation.x=.316*swing-.032
		arm.rotation.z=(2.*i-1.)*(.051+.024*absf(swing))
		arm.rotation.y=-.082*swing
		elbow.rotation.x=-.222+.127*swing-.044*sin(a)*weight if moving else -.19

static func express(head,time,talking):
	var face=head.get_meta("expression")
	var t=fposmod(time,8.39)
	var blink=maxf(0.,1.-minf(absf(t-2.31),absf(t-6.82))/.109)
	var jaw=clampf(.36+.33*sin(time*24.)+.23*sin(time*35.)+.16*sin(time*7.),0.,1.) if talking else 0.
	face.set_blend_shape_value(0,blink)
	face.set_blend_shape_value(1,jaw)
