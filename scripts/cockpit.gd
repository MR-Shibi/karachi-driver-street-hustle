extends RefCounted
## Driver-only details share the real car's transform. Only the two needles,
## wheel and instrument readouts move. Build once, on first use.
const Kit=preload("res://scripts/forms.gd")
const BLACK="12151b"
const RIM="818994"
const FACE="090e16"
const ACCENT=["ffe0a3","74eee4","","ff6344","84bcff"]
var root
var spokes
var speed
var gear
var lamps
var needles=[]
var last_speed=-1
var last_gear=-5

func dial(w,k,p,accent,rev):
	var light=k.material("eaf4ff",.38,.05,.67)
	var hot=k.material(accent,.4,0.,1.3)
	for ring in [[.144,0.,RIM],[.138,.002,BLACK],[.129,.004,FACE]]:
		k.put(p+Vector3.BACK*ring[1],Vector3(ring[0],.008,ring[0]),ring[2],k.rod,Vector3(PI*.5,0,0))
	for i in 41:
		var a=lerpf(-2.28,2.28,i/40.)
		var major=i%5==0
		var d=Vector3(sin(a),cos(a),0.)
		k.put(p+d*(.055 if major else .058)+Vector3.BACK*.009,Vector3(.0024 if major else .001,.011 if major else .005,.002),hot if i>=31 else light,k.box,Vector3(0,0,-a))
		if major:
			w.label3(root,str(i/5 if rev else i*4),p+d*.041+Vector3.BACK*.011,0,.012,"ffc2ab" if i>=31 else "e4efff")
	w.label3(root,"x1000" if rev else "km/h",p+Vector3(0,-.024,.011),0,.011,accent)
	var pivot=w.part(root,p+Vector3.BACK*.012)
	k.mesh_node(pivot,k.rounded,Vector3(0,.019,0),Vector3(.0037,.067,.003),k.material("ff5229",.38,.03,1.55))
	k.put(p+Vector3.BACK*.014,Vector3(.015,.006,.015),RIM,k.rod,Vector3(PI*.5,0,0))
	needles.append(pivot)

func _init(w,car,id):
	var small=id==0
	var gt=id==4
	var sporty=id==3
	var hue=ACCENT[id]
	root=w.part(car.node)
	spokes=w.part(car.steering)
	var k=Kit.new(root)
	var x=.365 if small else .382
	var y=1.003 if small else 1.058
	var z=-.493 if small else (-.708 if gt else -.628)
	var detail=k.material(hue,.37,.13,.76)
	var satin=k.material("bfc5cc",.31,.52)
	# Binnacle, two mechanical dials and a central LCD.
	k.put(Vector3(x,y,z-.067),Vector3(.402,.174,.145),BLACK,k.rounded)
	k.put(Vector3(x,y,z+.004),Vector3(.38,.155,.012),FACE,k.rounded)
	for s in [-1,1]:
		dial(w,k,Vector3(x+s*.108,y,z+.011),hue,s==-1)
	k.put(Vector3(x,y,z+.014),Vector3(.07,.089,.009),"132935",k.rounded)
	speed=w.label3(root,"",Vector3(x,y+.02,z+.021),0,.031,"f2fffc")
	gear=w.label3(root,"",Vector3(x,y-.009,z+.021),0,.021,hue)
	lamps=w.label3(root,"LIGHTS",Vector3(x,y+.054,z+.021),0,.012,"73ffaf")
	# A recessed audio unit and model-specific fascia.
	var face=-.519 if small else z-.013
	var fy=.863 if small else .905
	if not small:
		var trim="874634" if gt else ("4a2422" if sporty else "273e46")
		k.put(Vector3(0,.805,face-.09),Vector3(1.62,.299,.17),BLACK,k.rounded)
		k.put(Vector3(0,.843,face+.002),Vector3(1.59,.056,.013),trim,k.rounded)
		k.put(Vector3(0,.873,face+.008),Vector3(1.59,.004,.007),detail)
		for s in [-1,1]:
			k.put(Vector3(s*.823,.686,-.097),Vector3(.119,.483,1.53),BLACK,k.rounded)
			k.line(Vector3(s*.767,.851,-.69),Vector3(s*.767,.81,.089),.015,satin)
			k.line(Vector3(s*.76,.785,-.443),Vector3(s*.76,.779,-.31),.028,satin)
			k.line(Vector3(s*.743,.954,-1.131),Vector3(s*.104,.961,-1.106),.018,BLACK)
		var mirror_y=1.368 if gt else 1.407
		k.line(Vector3(0,mirror_y,-.517),Vector3(0,mirror_y+.081,-.484),.019,BLACK)
		k.put(Vector3(0,mirror_y,-.517),Vector3(.25,.073,.05),BLACK,k.rounded)
		k.put(Vector3(0,mirror_y,-.49),Vector3(.234,.06,.013),"7a899a",k.rounded)
		for vx in [-.67,-.17,.17,.68]:
			k.put(Vector3(vx,.939,face-.006),Vector3(.104,.091,.06),RIM,k.egg if sporty else k.rounded)
			k.put(Vector3(vx,.939,face+.005),Vector3(.096,.077,.048),BLACK,k.egg if sporty else k.rounded)
			for i in 5:
				k.put(Vector3(vx,.911+i*.014,face+.031),Vector3(.075,.003,.006),RIM)
		for vx in [-.078,0.,.078]:
			k.put(Vector3(vx,.756,face+.022),Vector3(.057,.034,.057),satin,k.rod,Vector3(PI*.5,0,0))
			k.put(Vector3(vx,.756,face+.027),Vector3(.049,.039,.049),BLACK,k.rod,Vector3(PI*.5,0,0))
			k.put(Vector3(vx,.772,face+.049),Vector3(.004,.012,.003),detail)
	k.put(Vector3(0,fy,face),Vector3(.239,.122,.033),BLACK,k.rounded)
	k.put(Vector3(0,fy,face+.018),Vector3(.205,.093,.007),"11202d",k.rounded)
	w.label3(root,"KARACHI   FM",Vector3(0,fy+.023,face+.024),0,.014,hue)
	w.label3(root,"  96.0  MHz",Vector3(0,fy-.003,face+.024),0,.02,"fff7e8")
	for i in 27:
		k.put(Vector3((i-13)*.006,fy-.031,face+.024),Vector3(.002,.007 if i%4 else .013,.003),detail if i<13 else RIM)
	k.flush()
	k=Kit.new(spokes)
	k.put(Vector3(0,0,.046),Vector3(.139,.103,.038),BLACK,k.rounded)
	k.put(Vector3(0,-.09,.004),Vector3(.05,.151,.022),BLACK,k.rounded)
	for s in [-1,1]:
		k.line(Vector3(s*.083,-.003,.037),Vector3(s*.145,.004,.037),.007,satin)
		k.line(Vector3(s*.046,-.031,.044),Vector3(s*.017,-.148,.013),.009,satin)
		for j in 3:
			k.put(Vector3(s*(.086+j*.019),.012,.034),Vector3(.016,.015,.006),BLACK,k.rounded)
			k.put(Vector3(s*(.086+j*.019),.012,.038),Vector3(.007,.002,.001),detail)
		k.line(Vector3(0,-.012,.068),Vector3(.022*s,.012,.068),.006,satin)
	if gt or sporty:
		k.put(Vector3(0,.16,.004),Vector3(.017,.031,.031),detail,k.rounded)
	k.flush()
	w.web.prepare(root)
	w.web.prepare(spokes)

func display(m,active,lit):
	root.visible=active
	spokes.visible=active
	if not active:
		return
	var value=absf(m.speed)*3.6
	needles[0].rotation.z=2.28-4.56*clampf(m.rpm/8000.,0.,1.)
	needles[1].rotation.z=2.28-4.56*minf(value/160.,1.)
	if last_speed!=roundi(value):
		last_speed=roundi(value)
		speed.text=str(last_speed)
	var drive=-1 if m.gear<0 else m.ratio_index+1
	if last_gear!=drive:
		gear.text="R" if drive<0 else "D"+str(drive)
		last_gear=drive
	lamps.visible=lit
