extends RefCounted

const Forms=preload("res://scripts/forms.gd")
const AMBER="ffcb7b"
const GOODS=["b83f31","ebaf4a","16857f","345476","809d5a","d46b54","915279","dfdac1"]
const INK="28272b"
var milk_counter=Vector2.INF
var fronts=[]
var by_cell={}
var staff=[]
var near_goods
var rim
var tube
var elapsed=0.
var focus=Vector2.INF

func begin(w):
	near_goods=Forms.new(w,42.)
	near_goods.cell_size=11.
	near_goods.rod.radial_segments=10
	near_goods.egg.radial_segments=10
	near_goods.egg.rings=4
	rim=TorusMesh.new()
	rim.inner_radius=.21
	rim.outer_radius=.37
	rim.rings=20
	rim.ring_segments=9
	tube=near_goods.material("ffecbd",.35,0.,1.65)

func register_shop(w,p,a,kind,accent,wall):
	var out=Vector3(sin(a),0,cos(a))
	var axis=Vector3(cos(a),0,-sin(a))
	var door=Vector2(p.x,p.z)
	var entry={"p":door,"f":Vector2(out.x,out.z),"a":a,"kind":kind}
	fronts.append(entry)
	for x in [-4.,4.]:
		for d in [-4.,.5]:
			var cell=Vector2i(((door+entry.f*d+entry.f.orthogonal()*x)/12.).floor())
			if not by_cell.has(cell):
				by_cell[cell]=[]
			if not by_cell[cell].has(entry):
				by_cell[cell].append(entry)
	var featured=door.distance_to(Vector2(-113.5,-135))<.1
	var rot=Vector3(0,a,0)
	# Recess the ground floor, leaving two piers, a soffit and a tiled apron.
	w.piece(w,p-out*5.39+Vector3.UP*1.65,Vector3(8.85,3.,.2),"ecc593",rot)
	w.piece(w,p-out*4.13+Vector3.UP*2.98,Vector3(10.95,.24,2.58),wall,rot)
	w.piece(w,p-out*2.63+Vector3.UP*.183,Vector3(8.64,.046,5.22),"cdbba0",rot)
	w.piece(w,p-out*2.88+Vector3.UP*2.66,Vector3(8.94,.25,.23),"b6aa92",rot)
	for side in [-1,1]:
		w.piece(w,p-out*4.16+axis*side*4.91+Vector3.UP*1.55,Vector3(1.1,3.1,2.36),wall,rot)
		w.piece(w,p-out*2.95+axis*side*4.36+Vector3.UP*1.44,Vector3(.17,2.66,.25),accent,rot)
		w.piece(w,p-out*4.96+axis*side*2.58+Vector3.UP*1.45,Vector3(3.2,2.45,.45),"53392b",rot)
		w.piece(w,p-out*2.46+axis*side*3.57+Vector3.UP*.59,Vector3(1.41,.81,2.05),"734936",rot)
		w.piece(w,p-out*2.46+axis*side*3.57+Vector3.UP,Vector3(1.46,.079,2.16),AMBER,rot)
	w.piece(w,p-out*3.84+Vector3.UP*.63,Vector3(6.4,.89,.72),accent,rot)
	w.piece(w,p-out*3.84+Vector3.UP*1.1,Vector3(6.53,.09,.87),"e1d6b1",rot)
	var k=near_goods
	k.place(p,a)
	k.put(Vector3(0,2.773,-3.78),Vector3(6.28,.055,.095),tube)
	k.put(Vector3(0,2.65,-5.23),Vector3(8.47,.046,.095),tube)
	for i in 5:
		k.put(Vector3(0,2.556+i*.055,-2.749),Vector3(8.55,.024,.055),"807965")
	for i in 13:
		k.put(Vector3(0,.206,-.08-i*.407),Vector3(8.5,.004,.012),"9c846c")
	for i in 15:
		k.put(Vector3((i-7)*.6,2.746,-1.30),Vector3(.595,.146,.082),"f3e5c8" if i%2 else accent)
	for side in [-1,1]:
		for row in 4:
			var y=.87+row*.446
			k.put(Vector3(side*2.59,y,-4.89),Vector3(3.19,.061,.67),"cd9155")
			for j in 7:
				var x=side*(1.28+j*.432)
				var col=GOODS[posmod(row*7+j*3+kind+side,8)]
				var at=Vector3(x,y+.045,-4.78)
				match kind:
					0:
						for h in 3:
							k.put(at+Vector3(0,.05+h*.115,0),Vector3(.39,.096,.39),GOODS[(j+h+row)%8])
					1,3:
						if featured and row==1:
							k.put(at+Vector3.UP*.018,Vector3(.384,.036,.384),"fff7ee",k.rod)
							var frosting=["e99890","542924","f3e6c9"][(j+side+1)%3]
							k.put(at+Vector3.UP*.123,Vector3(.332,.18,.332),frosting,k.rod)
							k.put(at+Vector3.UP*.127,Vector3(.334,.032,.334),"edce98",k.rod)
							for n in 8:
								var cherry=Vector3(0,.222,.129).rotated(Vector3.UP,n*PI*.25)
								k.put(at+cherry,Vector3.ONE*.058,"fff4dd",k.egg)
								if n%2:
									k.put(at+cherry+Vector3.UP*.026,Vector3.ONE*.04,"a51e26",k.egg)
						elif featured and row==2:
							var tint=["1d655e","c46738","cba464"][(j+side+1)%3]
							k.put(at+Vector3.UP*.125,Vector3(.359,.24,.31),tint,k.rounded)
							k.put(at+Vector3.UP*.244,Vector3(.372,.04,.322),"fbddb5")
							k.put(at+Vector3(0,.129,.156),Vector3(.177,.105,.009),"f9f0e2",k.egg)
							k.put(at+Vector3(0,.129,.161),Vector3(.096,.019,.006),tint)
						else:
							k.put(at+Vector3(0,.077,0),Vector3(.413,.16,.32),"db8a39" if j%3 else "f1be6b",k.egg)
							if featured:
								for n in [-1,0,1]:
									k.put(at+Vector3(n*.085,.127,.079),Vector3(.024,.045,.143),"ffe1a3",k.egg,Vector3(.43,.2,0))
					_:
						var height=.21+.043*((j+row)%4)
						k.put(at+Vector3.UP*height*.5,Vector3(.32,height,.27),col)
						k.put(at+Vector3(0,.136,.139),Vector3(.25,.067,.01),"fff4cd")
		for j in 3:
			var at=Vector3(side*3.56,1.044,-1.81-j*.65)
			var col=GOODS[(kind+j+side+8)%8]
			match kind:
				4,6:
					k.put(at+Vector3.UP*.37,Vector3.ONE,INK,rim,Vector3(PI/2,0,.26))
					k.put(at+Vector3.UP*.37,Vector3(.41,.16,.41),"a7a19a",k.rod,Vector3(PI/2,0,0))
				1,3:
					k.put(at+Vector3.UP*.035,Vector3(1.31,.06,.59),"c9b8a2")
					for i in 4:
						for layer in (2 if kind==1 else 4):
							k.put(at+Vector3(i*.30-.45,.107+.073*layer,0),Vector3(.30,.105,.48),"e9ae5e" if layer>0 else "be7635",k.egg)
				0:
					for i in 5:
						k.put(at+Vector3(i*.236-.46,.44,0),Vector3(.197,.83+.13*(i%3),.197),GOODS[(j*3+i)%8],k.rod,Vector3(.08,0,.057*(2-i)))
				2,7:
					k.put(at+Vector3(0,.20,0),Vector3(.93,.4,.36),INK)
					k.put(at+Vector3(0,.217,.191),Vector3(.82,.325,.025),"84b4b6" if kind==7 else "e7c99f")
					if kind==2:
						for x in [-.23,.23]:
							k.put(at+Vector3(x,.225,.236),Vector3(.48,.51,.355),INK,rim,Vector3(PI/2,0,0))
						k.put(at+Vector3(0,.256,.23),Vector3(.19,.021,.027),INK)
				_:
					k.put(at+Vector3.UP*.099,Vector3(1.27,.172,.54),"936035")
					for i in 6:
						k.put(at+Vector3(.184*i-.47,.23,.06),Vector3(.215,.21,.235),col,k.egg)
						k.put(at+Vector3(.171*i-.45,.313,-.073),Vector3(.216,.20,.198),col,k.egg)
	if featured:
		for s in [-1,1]:
			k.put(Vector3(s*.97,1.56,-4.794),Vector3(.08,2.18,.62),"a17853")
			k.put(Vector3(s*2.55,2.45,-4.74),Vector3(3.17,.045,.51),"845033")
			k.put(Vector3(s*2.55,2.41,-4.56),Vector3(3.07,.023,.024),tube)
			for row in 3:
				k.put(Vector3(s*2.55,.821+.446*row,-4.555),Vector3(3.16,.032,.046),"563f30")
		k.put(Vector3(0,1.15,-3.79),Vector3(1.12,.009,.59),"69442d")
		k.put(Vector3(0,1.155,-3.79),Vector3(1.09,.004,.56),"d4bb87")
		k.put(Vector3(0,1.158,-3.79),Vector3(1.075,.002,.545),"69442d")
		for i in range(3):
			var q=Vector3(-1.21+i*.21,1.147,-3.92)
			k.put(q+Vector3.UP*.135,Vector3(.19,.27,.19),"bf874d",k.rod)
			k.put(q+Vector3.UP*.145,Vector3(.192,.118,.192),"efe3bf",k.rod)
			k.put(q+Vector3.UP*.281,Vector3(.196,.034,.196),"21615a",k.rod)
		w.label3(w,"UDHAR BAND HAI",p-out*5.245+Vector3.UP*2.32,a,.174,"713826")
	if kind==3:
		k.put(Vector3(1.5,1.30,-3.81),Vector3(.37,.34,.37),"b2b2ad",k.rod)
		k.line(Vector3(1.64,1.24,-3.81),Vector3(1.84,1.44,-3.81),.073,"ddd3be")
		k.put(Vector3(1.5,1.476,-3.81),Vector3(.38,.048,.38),INK,k.rod)
		for j in 4:
			k.put(Vector3(.43+j*.21,1.232,-3.62),Vector3(.13,.166,.13),"faf0d8",k.rod)
	else:
		k.put(Vector3(1.87,1.24,-3.74),Vector3(.458,.21,.39),INK)
		k.put(Vector3(1.87,1.37,-3.56),Vector3(.38,.12,.02),"5e9c91")
	for i in 6:
		k.put(Vector3(-2.56+.214*i,1.32,-3.77),Vector3(.14,.35,.14),GOODS[(i+kind)%8],k.rod)
		k.put(Vector3(-2.56+.214*i,1.516,-3.77),Vector3(.079,.049,.079),"d4a441",k.rod)

func counter(q):
	for front in by_cell.get(Vector2i((q/12.).floor()),[]):
		var d=q-front.p
		if -d.dot(front.f)>1.96 and -d.dot(front.f)<3.2 and absf(d.cross(front.f))<1.85:
			return front
	return {}

func accessible(q,r):
	for front in by_cell.get(Vector2i((q/12.).floor()),[]):
		var d=q-front.p
		var depth=-d.dot(front.f)
		if depth>=-.36 and depth<3.38-r and absf(d.cross(front.f))<2.78-r:
			return true
	return false

func hire(w):
	for col in ["ae6846","4a6277","417061","ab4974","d2bd8c","e3dabd","8d513a","506a87","815769","30615c","996939","887364"]:
		var body=w.human(col)
		body.hide()
		var apron=Forms.new(body,18.)
		var dye="224e4c" if staff.size()%2 else "703e31"
		apron.put(Vector3(0,1.052,.144),Vector3(.31,.355,.046),dye,apron.rounded)
		for s in [-1,1]:
			apron.line(Vector3(s*.114,1.212,.153),Vector3(s*.113,1.336,.077),.032,dye)
			apron.put(Vector3(s*.113,1.208,.166),Vector3.ONE*.019,"e7b56a",apron.egg)
		apron.put(Vector3(0,.975,.171),Vector3(.23,.116,.012),dye,apron.rounded)
		apron.put(Vector3(0,1.029,.179),Vector3(.229,.009,.004),"d7b16a")
		apron.put(Vector3(.061,1.143,.169),Vector3(.118,.049,.006),"fff2d9")
		apron.put(Vector3(.06,1.144,.173),Vector3(.077,.01,.004),dye)
		apron.flush()
		var light=OmniLight3D.new()
		body.add_child(light)
		light.position=Vector3(0.,2.19,1.15)
		light.light_color=Color("ffe5c0")
		light.omni_range=5.3
		light.light_energy=2.01
		light.omni_attenuation=1.23
		light.light_specular=.21
		staff.append(body)

func update(view,dt):
	elapsed+=dt
	var q=Vector2(view.x,view.z)
	if focus.distance_squared_to(q)>1.:
		focus=q
		var nearest=[]
		for f in fronts:
			var dist=q.distance_squared_to(f.p)
			if dist<32.*32. and (q-f.p).dot(f.f)>-4.:
				nearest.append(f)
		nearest.sort_custom(func(a,b):return a.p.distance_squared_to(q)<b.p.distance_squared_to(q))
		var active=nearest.slice(0,staff.size())
		var available=[]
		for actor in staff:
			var site=actor.get_meta("site",Vector2.INF)
			var keep=false
			for f in active:
				if actor.visible and f.p==site:
					keep=true
					active.erase(f)
					break
			if not keep:
				actor.hide()
				available.append(actor)
		for f in active:
			var actor=available.pop_back()
			actor.set_meta("site",f.p)
			actor.show()
			actor.position=Vector3(f.p.x,.21,f.p.y)-Vector3(f.f.x,0,f.f.y)*4.59
			actor.rotation.y=f.a
	for i in staff.size():
		var actor=staff[i]
		if actor.visible:
			actor.get_meta("head").rotation.y=.31*sin(elapsed*1.3+i)
			var arms=actor.get_meta("joints")
			arms[1].rotation.x=-.57-.23*sin(elapsed*2.4+i)
			arms[3].rotation.x=-.39+.16*cos(elapsed*1.7+i)
