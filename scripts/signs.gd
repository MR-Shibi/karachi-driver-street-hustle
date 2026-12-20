extends RefCounted
## Suspended between the shop roofs. Leave the full width of every street clear.
func install(w,d):
	var palette=["086658","154462","9c362e","0e5865","324881"]
	var i=0
	for crossing in d.CIRCLES:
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
