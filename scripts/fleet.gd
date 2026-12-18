extends RefCounted
## Body skin stays independent for impact deformation. Batch the brightwork,
## rubber and fittings by mesh to keep the busier junctions practical on Web.
const Kit=preload("res://scripts/forms.gd")
const RUBBER="191d23"
const ALLOY="abb3ba"
const LENS="e1e9d9"
const STOP="b62c26"

static func fit(n,sz,paint,rick=false,occupied=true):
	var k=Kit.new(n,95.)
	var w=sz.x
	var l=sz.y*.5
	var coat=k.material(paint,.29,.24)
	var tint=k.material("31404b",.18,.37)
	var roof_height=1.84 if rick else 1.48
	var nose=-l+(.19 if rick else .87)
	var tail=l-(.095 if rick else .68)
	var rise=.19 if rick else .58
	var slope=.05 if rick else .39
	var base=Kit.loft([[.214,w-.18,-l+.096,l-.13],[.305,w-.026,-l,l],
		[.409,w,-l,l],[.628,w,-l+.029,l-.013],[.744,w-.012,-l+.064,l-.042],
		[.797,w-.04,-l+.156,l-.087],[.93,w-.084,nose,tail]],.32,40)
	var skin=k.mesh_node(n,base,Vector3.ZERO,Vector3.ONE,coat)
	var cap=Kit.loft([[roof_height-.03,w-.187,nose+rise-.089,tail-slope+.083],
		[roof_height+.033,w-.193,nose+rise-.073,tail-slope+.075],
		[roof_height+.082,w-.47,nose+rise+.084,tail-slope-.088]],.205,40,true,true,true)
	k.mesh_node(n,cap,Vector3.ZERO,Vector3.ONE,k.material("e7b150" if rick else paint,.44,.12))
	if not rick:
		tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		tint.albedo_color=Color("344458a4")
		var windows=Kit.loft([[.92,w-.098,nose-.02,tail+.014],[1.31,w-.211,nose+.39,tail-.22],[roof_height,w-.275,nose+rise,tail-slope]],.224,32,false,false)
		k.mesh_node(n,windows,Vector3.ZERO,Vector3.ONE,tint)
		k.put(Vector3(0,1.04,tail-.36),Vector3(w-.36,.32,.233),"373638",k.rounded)
		for s in [-1,1]:
			k.put(Vector3(s*.386,1.09,.28),Vector3(.42,.39,.156),"272c33",k.egg)
	else:
		tint.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		tint.albedo_color=Color("334551a6")
		k.put(Vector3(0,1.384,nose+.093),Vector3(w-.13,.899,.038),tint,k.rounded,Vector3(.207,0,0))
		k.put(Vector3(0,1.36,tail-.075),Vector3(w-.133,.912,.108),"d7a441",k.rounded)
		k.put(Vector3(0,1.4,tail-.012),Vector3(.81,.325,.03),tint,k.rounded)
		k.put(Vector3(0,1.012,.492),Vector3(w-.22,.202,.55),"4a2f25",k.rounded)
		for j in 3:
			k.put(Vector3(0,.488+.063*j,tail+.096),Vector3(.73,.028,.028),RUBBER)
	# Drivers, headrests, wing mirrors and seals.
	if occupied:
		var x=0. if rick else .363
		var h=1.456 if rick else 1.222
		var z=-.43 if rick else -.021
		k.put(Vector3(x,h-.227,z),Vector3(.47,.44,.335),"5d6c78",k.egg)
		k.put(Vector3(x,h,z-.036),Vector3(.25,.318,.283),"a46d4b",k.egg)
		k.put(Vector3(x,h+.086,z-.013),Vector3(.269,.201,.284),"241f21",k.egg)
		for s in [-1,1]:
			k.line(Vector3(x+s*.17,h-.19,z),Vector3(x+s*.148,h-.274,z-.32),.097,"725348")
	for s in [-1,1]:
		var x=s*w*.5
		var belt=s*(w*.5-.046)
		var upper=s*(w*.5-.159)
		for ends in [[nose,nose+rise],[tail,tail-slope],[.175,.175]]:
			var p=Vector3(belt*.984,.92,ends[0])
			var q=Vector3(upper,roof_height+.014,ends[1])
			var up=(q-p).normalized()
			var right=up.cross(Vector3.BACK).normalized()
			k.put((p+q)*.5,Vector3(.073,p.distance_to(q)+.05,.111),RUBBER if ends[0]==.175 else coat,k.rounded,Basis(right,up,right.cross(up)).get_euler())
		k.line(Vector3(belt,.934,nose+.014),Vector3(belt,.934,tail-.01),.036,RUBBER)
		k.put(Vector3(x,1.024,nose+.239),Vector3(.215,.13,.193),coat,k.egg)
		k.put(Vector3(x,1.029,nose+.319),Vector3(.16,.086,.027),ALLOY,k.egg)
		k.put(Vector3(x,.373,0),Vector3(.029,.055,sz.y-.79),RUBBER)
		if rick:
			k.put(Vector3(upper,1.59,.226),Vector3(.115,.489,.11),"d19b40",k.rounded)
		else:
			for z in [.015,.932]:
				k.put(Vector3(x,.748,z),Vector3(.036,.042,.177),ALLOY,k.rounded)
			k.line(Vector3(x,.788,.18),Vector3(x,.346,.18),.012,"363638")
		for end in [-1,1]:
			var radius=.568 if rick else .663
			var z=end*(l-(.457 if rick else .704))
			if rick and end<0 and s<0:
				continue
			var cx=0. if rick and end<0 else x-.048*s
			for j in 4:
				var d=radius*[1.,.683,.54,.256][j]
				k.put(Vector3(cx,radius*.5,z),Vector3(d,.192+.013*j,d),[RUBBER,ALLOY,"535964",ALLOY][j],k.rod,Vector3(0,0,PI/2))
			for j in 6:
				var a=j*TAU/6
				k.put(Vector3(cx+.113*s,radius*.5+.122*sin(a),z+.122*cos(a)),Vector3(.026,.041,.13),ALLOY,k.rounded,Vector3(-a,0,0))
	for end in [-1,1]:
		k.put(Vector3(0,.489,l*end),Vector3(.411,.109,.031),"e5d7bb",k.rounded)
		for s in [-1,1]:
			var c=Vector3(s*(w*.5-.31),.657,end*(l-.043))
			var angle=s*end*.147
			k.put(c,Vector3(.474,.166,.103),RUBBER,k.rounded,Vector3(0,angle,0))
			k.put(c+Vector3(0,.005,end*.035),Vector3(.426,.135,.094),LENS if end==-1 else STOP,k.rounded,Vector3(0,angle,0))
			k.put(c+Vector3(s*.156,0,end*.061),Vector3(.071,.106,.037),"e89d30",k.rounded)
	k.put(Vector3(0,.655,-l+.003),Vector3(w-.986,.149,.052),RUBBER,k.rounded)
	for j in 2:
		k.put(Vector3(0,.626+j*.062,-l-.026),Vector3(w-1.,.013,.012),ALLOY)
	k.flush()
	return skin
