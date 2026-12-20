extends RefCounted
## Physical island, alternating kerb stones and four clockwise road arrows.
func island(w,c,r,colour,index):
	var mid=Vector3(c.x,0,c.y)
	w.piece(w,mid+Vector3.UP*.125,Vector3(r*2.,.25,r*2.),"384044",Vector3.ZERO,w.tube)
	w.piece(w,mid+Vector3.UP*.24,Vector3(4.94,.16,4.94),"779555",Vector3.ZERO,w.tube)
	w.piece(w,mid+Vector3.UP*.36,Vector3(2.54,.34,2.54),colour,Vector3.ZERO,w.tube)
	w.piece(w,mid+Vector3.UP*.54,Vector3(2.58,.09,2.58),"e8d6ac",Vector3.ZERO,w.tube)
	w.palm(c.x,c.y,4.15+index*.18)
	for k in 24:
		var a=k*TAU/24.
		var radial=Vector3(sin(a),0,cos(a))
		w.piece(w,mid+radial*(r-.155)+Vector3.UP*.165,Vector3(.687,.33,.29),"ffbe41" if k%2==0 else "242b37",Vector3(0,a,0))
		if k%3==0:
			w.piece(w,mid+radial*1.78+Vector3.UP*.5,Vector3(.91,.58,.83),"398057" if k%2 else "589646",Vector3(0,a,0),w.ball)
		if k%6==0:
			var tangent=Vector3(-cos(a),0,sin(a))
			var tip=mid+radial*5.65+tangent*.78+Vector3.UP*.042
			w.piece(w,tip-tangent*.83,Vector3(1.74,.012,.16),"fff2c9",Vector3(0,a,0))
			for side in [-1,1]:
				w.piece(w,tip-tangent*.32+radial*side*.235,Vector3(.84,.014,.16),"fff2c9",Vector3(0,a-side*.64,0))
			for j in range(4):
				w.piece(w,mid+radial*10.6+tangent*(1.3+j*1.77)+Vector3.UP*.036,Vector3(1.23,.012,.26),"f8eac9",Vector3(0,a,0))

func install(w,d):
	var palette=["086658","154462","9c362e","0e5865","324881"]
	var i=0
	for crossing in d.CIRCLES:
		island(w,crossing,d.ISLAND,palette[i],i)
		for axis in 2:
			var a=axis*PI*.5
			var across=Vector3.RIGHT.rotated(Vector3.UP,a)
			var normal=Vector3.BACK.rotated(Vector3.UP,a)
			var mid=Vector3(crossing.x,5.72,crossing.y)+normal*(11.6 if axis==0 else -11.6)
			var rot=Vector3(0,a,0)
			w.piece(w,mid,Vector3(10.8,1.86,.087),palette[i],rot)
			for side in [-1,1]:
				w.piece(w,mid+Vector3.UP*side*.89,Vector3(26.2,.047,.046),"283445",rot)
				w.piece(w,mid+Vector3.UP*side*.828,Vector3(10.65,.064,.112),"ffd278",rot)
				var face=mid+normal*side*.059
				var turn=a if side>0 else a+PI
				w.label3(w,d.CIRCLES[crossing]+" Chowrangi",face+Vector3.UP*.207,turn,.705,"ffffff")
				w.label3(w,"K A R A C H I",face-Vector3.UP*.47,turn,.314,"ffde8e")
				for edge in [-1,1]:
					for dot in 3:
						w.piece(w,face+across*edge*(4.8-dot*.299)+Vector3.DOWN*.48,Vector3(.155,.155,.018),"ffdb8c",Vector3(0,a,PI/4.))
		i+=1
	for side in [-1,1]:
		for along in [-110.,-36.,36.,110.]:
			paint(w,Vector3(side*152.9,1.,along),-side*PI*.5)
		paint(w,Vector3(36,1.,side*152.9),PI if side>0 else 0.)

func paint(w,p,a):
	var f=Vector3.BACK.rotated(Vector3.UP,a)
	var rot=Vector3(0,a,0)
	w.piece(w,p,Vector3(9.8,1.74,.039),"eee4bd",rot)
	for side in [-1,1]:
		w.piece(w,p+Vector3.UP*side*.777+f*.034,Vector3(9.6,.047,.021),"a93320",rot)
	var nastaliq=w.urdu("من پسند کی شادی کے لیے رابطہ کریں  •  بنگش بابا",p+Vector3.UP*.34+f*.038,a,.38)
	nastaliq.modulate=Color("8f211a")
	w.label3(w,"Man pasand ki shadi ke liye rabta karein",p-Vector3.UP*.247+f*.034,a,.308,"163750").outline_size=0
	w.label3(w,"BANGASH  BABA",p-Vector3.UP*.552+f*.034,a,.32,"9d241e").outline_size=0
