extends RefCounted
## A repeatable height field shared between the road surface and individual wheels.
const Career=preload("res://scripts/career.gd")
const LEVEL=-0.01
const CELL=18.
var holes={}
var tiles=[]
var rand=RandomNumberGenerator.new()
var st=SurfaceTool.new()
var cracks=0

func _init():
	rand.seed=28129
	for x in range(-8,9):
		for z in range(-8,9):
			if x%4!=0 and z%4!=0:
				continue
			var key=Vector2i(x,z)
			var center=Vector2(key)*CELL
			tiles.append(key)
			if (x%4==0 and z%4==0) or rand.randf()<0.54:
				continue
			var offset=Vector2(rand.randf_range(1.6,5.5)*(-1 if rand.randi()%2 else 1),rand.randf_range(-5,5))
			var p=center+(offset if x%4==0 else Vector2(offset.y,offset.x))
			add_hole(key,p,rand.randf_range(.43,.87),rand.randf_range(.065,.132))
	# A visible broken patch to the left of the first pickup approach.
	add_hole(Vector2i(0,3),Vector2(-3.7,53.4),.86,.107)
	add_hole(Vector2i(0,1),Vector2(2.9,20.5),.68,.085)

func add_hole(key,p,r,depth):
	for stop in Career.STOPS:
		if stop.distance_to(p)<7:
			return
	holes[key]={"point":p,"radius":r,"depth":depth,"stretch":rand.randf_range(.85,1.38),"phase":rand.randf()*TAU}

func edge(h,a):
	return h.radius*(1.+.103*sin(h.phase+3*a)+.067*cos(7*a-h.phase)+.055*sin(11*a))

func dip(p):
	var key=Vector2i((p/CELL).round())
	if not holes.has(key):
		return 0.
	var h=holes[key]
	var v=p-h.point
	if v.length_squared()>3:
		return 0.
	v.y/=h.stretch
	var t=v.length()/edge(h,v.angle())
	return h.depth*clampf((1.-t)/.53,0,1)

func point(p,y=LEVEL):
	return Vector3(p.x,y,p.y)

func tri(a,b,c,col):
	st.set_color(col)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)

func quad(a,b,c,d,col):
	tri(a,b,c,col)
	tri(a,c,d,col)

func colour(hex):
	return Color(hex)

func ring(key):
	var mid=Vector2(key)*CELL
	var h=holes.get(key)
	var base=colour("494d59")*rand.randf_range(.969,1.027)
	var corners=[Vector2(-9,-9),Vector2(9,-9),Vector2(9,9),Vector2(-9,9)]
	if not h:
		quad(point(mid+corners[0]),point(mid+corners[1]),point(mid+corners[2]),point(mid+corners[3]),base)
		return
	var last=[]
	for i in range(33):
		var rim=mid+corners[(i/8)%4].lerp(corners[(i/8+1)%4],(i%8)/8.)
		var v=rim-h.point
		v.y/=h.stretch
		var ray=v.normalized()*edge(h,v.angle())
		ray.y*=h.stretch
		var cur=[point(rim),point(h.point+ray*1.24),point(h.point+ray),point(h.point+ray*.47,LEVEL-h.depth)]
		if i:
			quad(last[0],cur[0],cur[1],last[1],base)
			quad(last[1],cur[1],cur[2],last[2],colour("978878")*rand.randf_range(.58,1.07))
			quad(last[2],cur[2],cur[3],last[3],colour("413935")*rand.randf_range(.46,1.1))
			tri(last[3],cur[3],point(h.point,LEVEL-h.depth),colour("1e1c20"))
		last=cur

func crack(p,dir,n,w,branch):
	cracks+=1
	for i in range(n):
		var q=p+dir.rotated(rand.randf_range(-.83,.83))*rand.randf_range(.19,.77)
		if dip(q)>0. or dip(p)>0.:
			return
		var side=dir.orthogonal()*w*(1.-float(i)/n)
		quad(point(p-side,-.005),point(p+side,-.005),point(q+side*.72,-.005),point(q-side*.72,-.005),colour("1e1e26"))
		if branch and i==3:
			crack(q,dir.rotated(1.03),6,w*.56,false)
		p=q

func mesh():
	rand.seed=92183
	cracks=0
	st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for key in tiles:
		ring(key)
		var mid=Vector2(key)*CELL
		var along=Vector2.DOWN if key.x%4==0 else Vector2.RIGHT
		var side=along.orthogonal()
		for i in range(2):
			var p=mid+Vector2(rand.randf_range(-6,6),rand.randf_range(-6,6))
			crack(p,along.rotated(rand.randf()*TAU),rand.randi_range(6,14),rand.randf_range(.028,.072),true)
		for i in range(3):
			var p=mid+Vector2(rand.randf_range(-6,6),rand.randf_range(-6,6))
			if holes.has(key) and holes[key].point.distance_to(p)<3.6:
				continue
			var v=along*rand.randf_range(.45,1.72)
			var u=side*rand.randf_range(.52,1.91)
			quad(point(p-v-u,-.008),point(p-v+u,-.008),point(p+v+u*.97,-.008),point(p+v-u,-.008),colour("3e404b")*rand.randf_range(.88,1.15))
		if key.x%4==0 and key.y%4==0:
			continue
		for s in [-1,1]:
			for j in range(12):
				var p=mid+along*rand.randf_range(-8.8,8.8)+side*s*rand.randf_range(7.25,8.93)
				var v=along*rand.randf_range(.12,1.33)
				var u=side*rand.randf_range(.03,.28)
				tri(point(p-v,-.004),point(p+v,-.004),point(p+u,-.004),colour("907b67")*rand.randf_range(.48,.91))
	st.generate_normals()
	return st.commit()
