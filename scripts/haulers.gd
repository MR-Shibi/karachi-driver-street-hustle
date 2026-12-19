extends RefCounted
## Pakistani cargo body, aggregate tipper and high-roof family 4x4.
const Kit=preload("res://scripts/forms.gd")
const SIZE=[Vector2(2.34,6.42),Vector2(2.38,6.28),Vector2(2.02,5.01)]
const MASS=[5610.,6890.,2220.]
const VERSE=[
	["ماں کی دعا ساتھ چلے","دھوپ میں بھی چھاؤں ملے"],
	["ریت اٹھائے، خواب سجائے","شہر مرا ہر روز بنائے"],
	["رات کراچی، روشن راہیں","گھر کی جانب کھنچتی بانہیں"]]

static func poetry(w,n,id,y,z):
	for row in 2:
		var sign=w.label3(n,VERSE[id][row],Vector3(0,y-row*(.363 if id<2 else .264),z),0.,.178 if id<2 else .129,"fff4ca")
		sign.font=preload("res://assets/fonts/NotoNastaliqUrdu.ttf")
		sign.language="ur"
		sign.outline_size=0
		sign.visibility_range_end=30.

static func build(w,id):
	var n=w.part(w)
	var k=Kit.new(n,91.)
	var sz=SIZE[id]
	var half=sz.y*.5
	var x=sz.x*.5
	var cab=["ac2c30","ef9128","233b4a"][id]
	var green="047165" if id==0 else "216096"
	var gold="ffc841"
	var black="182026"
	var silver="d4d6c4"
	var skin=w.traffic_skin(n,sz,cab)
	if id==2:
		var glass=Kit.loft([[.91,1.95,-1.59,2.39],[1.42,1.83,-1.18,2.26],[1.78,1.72,-.87,2.14]],.26,24)
		k.mesh_node(n,glass,Vector3.ZERO,Vector3.ONE,k.material("152631",.18,.37))
		k.put(Vector3(0,1.8,.63),Vector3(1.82,.149,3.22),cab,k.rounded)
		for s in [-1,1]:
			for p in [[-1.13,-.69],[.21,-.12],[1.29,-.12],[2.15,-.12]]:
				k.put(Vector3(.919*s,1.34,p[0]),Vector3(.097,1.056,.128),cab,k.rounded,Vector3(p[1],0,s*.16))
			k.put(Vector3(.705*s,1.91,.61),Vector3(.071,.096,2.79),silver,k.rounded)
			k.put(Vector3(.878*s,1.,2.349),Vector3(.206,.377,.099),"fd3433",k.rounded)
			k.put(Vector3(s,1.13,-1.09),Vector3(.296,.184,.15),cab,k.rounded)
		k.put(Vector3(0,1.31,2.428),Vector3(1.43,.609,.053),black,k.rounded)
		poetry(w,n,id,1.491,2.465)
	else:
		var height=3.13 if id==0 else 2.45
		k.put(Vector3(0,1.03,-half+.997),Vector3(sz.x,.935,1.968),cab,k.rounded)
		k.put(Vector3(0,1.947,-half+1.04),Vector3(sz.x-.08,1.02,1.829),"1d3540",k.rounded)
		k.put(Vector3(0,2.493,-half+.967),Vector3(sz.x,.195,2.04),cab,k.rounded)
		k.put(Vector3(0,2.391,-half+.124),Vector3(sz.x+.12,.098,.534),green,k.rounded)
		k.put(Vector3(0,1.966,-half+.074),Vector3(.063,.96,.087),silver)
		k.put(Vector3(0,1.17,-half),Vector3(1.92,.21,.045),gold,k.rounded)
		for j in range(-4,5):
			k.put(Vector3(.258*j,2.592,-half+.039),Vector3(.126,.144,.106),"fff1be",k.egg)
		var span=sz.y-2.16
		k.put(Vector3(0,(height+.95)*.5,1.046),Vector3(sz.x-.13,height-.95,span),green)
		if id==1:
			for i in 7:
				k.put(Vector3(.25*sin(i*7.),2.31,-.53+i*.49),Vector3(1.71,.58+i%3*.19,1.09),"bc9372" if i%2 else "957a60",k.egg)
		else:
			k.put(Vector3(0,2.818,-half+.38),Vector3(2.28,.496,.127),green,k.rounded)
		for s in [-1,1]:
			for z in [.112,1.87]:
				k.put(Vector3((x-.06)*s,1.94,-half+z),Vector3(.14,1.02,.136),cab)
			k.put(Vector3(s*(x+.018),1.92,-half+.02),Vector3(.16,.405,.125),black,k.rounded)
			k.put(Vector3(x*s,1.28,-half+1.),Vector3(.033,.074,1.775),gold)
			k.put(Vector3(x*s,2.294,-half+.87),Vector3(.047,.116,1.54),silver)
			for y in [.994,height-.09]:
				k.put(Vector3(s*(x-.025),y,1.04),Vector3(.115,.119,span+.058),gold)
			for j in 8:
				var z=half-.077-j*(span/7.)
				k.put(Vector3((x-.02)*s,(height+1.)*.5,z),Vector3(.124,height-1.,.074),cab if id==0 else silver)
				if j<7:
					for band in (2 if id==0 else 1):
						var p=Vector3(x*s,1.618+.829*band,z-.303)
						k.put(p,Vector3(.06,.382,.382),"db4323",null,Vector3(PI*.25,0,0))
						k.put(p,Vector3(.076,.216,.216),gold,k.egg)
		k.put(Vector3(0,1.8,half-.042),Vector3(2.246,1.245,.095),"163943")
		poetry(w,n,id,2.042,half+.03)
		for side in [-1,1]:
			k.put(Vector3(side*1.032,1.8,half+.013),Vector3(.097,1.13,.034),gold)
			for j in range(-4,5):
				k.put(Vector3(j*.221,1.8+side*.53,half+.013),Vector3(.139,.139,.045),gold if j%2 else "ee6050",null,Vector3(0,0,PI/4))
		for j in range(-6,7):
			k.put(Vector3(.132*j,.296,half+.035),Vector3(.035,.26+.092*cos(j),.035),silver,k.rod)
	for s in [-1,1]:
		for z in ([-half+1.04,half-1.,half-2.02] if id<2 else [-half+.91,half-.91]):
			for layer in [[.0,.948,.316,black],[.175,.629,.053,silver],[.209,.404,.036,green],[.239,.221,.047,gold]]:
				var d=layer[1]*(.87 if id==2 else 1.)
				k.put(Vector3(s*(x-.128+layer[0]),.45 if id<2 else .396,z),Vector3(d,layer[2],d),layer[3],k.rod,Vector3(0,0,PI/2))
		k.put(Vector3(.782*s,.67,-half-.021),Vector3(.417,.178,.065),"fff3c3",k.rounded)
		k.put(Vector3(.786*s,.609,half+.014),Vector3(.439,.168,.067),"dd2520",k.rounded)
	for j in 5:
		k.put(Vector3(0,.46+j*.082,-half-.018),Vector3(1.017,.055,.053),black if j%2 else silver)
	k.flush()
	n.set_meta("finish",w.traffic_finish(n,skin,sz))
	return n
