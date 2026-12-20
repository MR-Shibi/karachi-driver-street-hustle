extends RefCounted
## Metric X/Z plan shared by navigation, collisions and world art.
const SPACE = 72.0
const CHOWK = Vector2(-108,108)
const START = CHOWK + Vector2(-9,2.05)
const LANES = [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]
const LANDING = CHOWK + Vector2(3.16,7.4)
const GATE = Vector2(0,-177)
const COURT = Rect2(-19,-179,38,29)
const SIDE = [-144,-72,0,72,144]
var blocks = []
var props = []
var lot=[]
var fallen=[]
var guests = [Vector2(-9.6,-157),Vector2(-9.9,-158.3),Vector2(9.63,-161.7),Vector2(-9.75,-166),Vector2(9.68,-169.6),Vector2(-9.65,-172.8),Vector2(9.44,-174.3),Vector2(9.78,-175.6),Vector2(-9.75,-174.1)]
var edges = []
var points = []
# Keep the physical border independent of finite wall thickness.
const LIMIT = 153.0
const NORTH = -179.0
const MOUTH = 19.0
var pavement=preload("res://scripts/pavement.gd").new()
var fixtures = []
var distances = {}
# Index the static geometry once. A cell includes every obstacle within the
# original 4 m broad phase. Moving cars, guests and falls remain live.
const BUCKET=12.
var solids={}
var empty_cell=[]
var exit_paths={}

func _init():
	for x in range(-2,2):
		for z in range(-2,2):
			var block=Rect2(x*72+9,z*72+9,54,54)
			if block.get_center()==CHOWK:
				for dx in [-27,4]:
					for dz in [-27,4]:
						blocks.append(Rect2(CHOWK+Vector2(dx,dz),Vector2(23,23)))
			else:
				blocks.append(block)
	# The entrances to all four alleys stay open.
	for p in [Vector2(-2.96,-11),Vector2(2.96,-18),Vector2(-17,2.96),Vector2(17,-2.96)]:
		fixtures.append(Rect2(CHOWK+p-Vector2(.16,.16),Vector2(.32,.32)))
	# Curbs and outer walls leave an opening to the marquee forecourt.
	edges = [Rect2(-158,-191,139,38),Rect2(19,-191,139,38),Rect2(-19,-190,38,11),
		Rect2(-160,-190,7,350),Rect2(153,-190,7,350),Rect2(-153,153,306,7)]
	for x in [-13,13]:
		for z in [-174,-167,-160]:
			props.append(Rect2(x-2.35,z-1.02,4.7,2.04))
	for p in guests:
		edges.append(Rect2(p-Vector2.ONE*0.415,Vector2.ONE*0.83))
	for side in [-1,1]:
		for j in range(4):
			edges.append(Rect2(side*16.7-0.64,-155.64-j*6,1.28,1.28))
	for s in [-1,1]:
		for x in [3.6,5,9,14,17]:
			fixtures.append(Rect2(s*x-0.425,-179.2,0.85,1.0))
		for z in range(-176,-151,6):
			fixtures.append(Rect2(s*18-0.09,z-0.09,0.18,0.18))
		fixtures.append(Rect2(16*s-0.18,-176.18,0.36,0.36))
	for x in SIDE:
		for z in SIDE:
			points.append(Vector2(x,z))
	for rect in blocks+edges+fixtures:
		var broad=rect.grow(4.)
		var item=[broad,box(rect.get_center(),0.,rect.size),rect]
		for x in range(floori(broad.position.x/BUCKET),floori(broad.end.x/BUCKET)+1):
			for z in range(floori(broad.position.y/BUCKET),floori(broad.end.y/BUCKET)+1):
				var cell=Vector2i(x,z)
				if not solids.has(cell):
					solids[cell]=[]
				solids[cell].append(item)

func near_nodes(p):
	var q = p.clamp(Vector2(-144,-144),Vector2(144,144))
	var result = []
	var delta = (q-q.snapped(Vector2(72,72))).abs()
	for i in range(points.size()):
		var d = (points[i]-q).abs()
		if (d.x <= 9 and d.y <= 72 and delta.x <= delta.y) or (d.y <= 9 and d.x <= 72 and delta.y <= delta.x):
			result.append(i)
	if result.is_empty():
		result.append(12)
	return result

func metres(a,b):
	var key=Vector4(a.x,a.y,b.x,b.y)
	if not distances.has(key):
		var points_on_route=route(a,b)
		var total=0.
		for k in range(1,points_on_route.size()):
			total+=points_on_route[k-1].distance_to(points_on_route[k])
		distances[key]=roundi(total)
	return distances[key]

# Advisory only. Leave space to turn after braking, with extra lead for
# the 0.32 s route refresh, controller reaction and a loaded or damaged car.
func turn_advice(m,metres,limit):
	if m==null or m.speed*3.6<=limit+2.:
		return ""
	var decel=m.BRAKE[m.model]*sqrt(m.MASS[m.model]/m.mass())*(.86+.0014*m.condition_percent())
	var braking=(m.speed*m.speed-pow(limit/3.6,2))/(2.*decel)
	if metres>braking+m.speed*.95+(14. if limit==40 else 6.):
		return ""
	return "Slow to %d km/h"%limit

func end_guidance(m):
	if m.speed<5. or absf(m.pos.y)>LIMIT:
		return ""
	var direction=Vector2.UP.rotated(m.yaw)
	var north_south=absf(direction.y)>.94
	if not north_south and absf(direction.x)<=.94:
		return ""
	if direction.y<-.94 and absf(m.pos.x)<MOUTH:
		return "" # open entrance to the court
	var gap=144.-(m.pos.y*signf(direction.y) if north_south else m.pos.x*signf(direction.x))
	if gap< -4. or gap>SPACE:
		return ""
	var slow=turn_advice(m,gap,40)
	if slow.is_empty() and gap>maxf(18.,m.speed*2.):
		return ""
	return "%d m to junction   •   "%maxi(0,roundi(gap))+(slow if slow else "Turn when clear")

func next_instruction(path,yaw,m=null):
	if path.size()<2:
		return ""
	for c in CIRCLES:
		if path[0].distance_squared_to(c)>30.*30.:
			continue
		for k in range(1,path.size()):
			if is_equal_approx(path[k].distance_to(c),RING):
				var j=k
				while j+1<path.size() and path[j].distance_to(c)<8.:
					j+=1
				var cardinal=["east","south","west","north"][posmod(roundi((path[j]-c).angle()/(PI*.5)),4)]
				return CIRCLES[c]+"  •  Clockwise, exit "+cardinal
	var ahead=Vector2.UP.rotated(yaw)
	var prev=path[0]
	var travel=0.
	for i in range(1,path.size()):
		var leg=path[i]-prev
		if leg.length()<1.1:
			continue
		var a=ahead.angle_to(leg)
		if travel==0 and absf(a)>2.3:
			return "Turn around when clear"
		if absf(a)>0.82 and travel<120:
			var side="Right" if a>0 else "Left"
			var narrow=local_lane(prev) or local_lane(path[i])
			var slow=turn_advice(m,travel,20 if narrow else 40)
			if slow!="":
				return side+"  •  "+slow if travel<10. else side+" in %d m  •  "%roundi(travel)+slow
			var lead=8. if m==null or narrow else clampf(m.speed*1.25,8.,15.)
			return side+" here" if travel<lead else side+" in %d m"%roundi(travel)
		ahead=leg.normalized()
		prev=path[i]
		travel+=leg.length()
	return "Follow the mint route"

func local_lane(at):
	var offset=(at-CHOWK).abs()
	return maxf(offset.x,offset.y)<30. and minf(offset.x,offset.y)<=4.1

# Use actual road widths and both ends of the car. A zero reading on
# the speedometer alone is not permission to stop at a traffic light.
static func roadside(p,yaw,size):
	var along=Vector2.UP.rotated(yaw).abs()
	var vertical=along.y>=along.x
	var slant=minf(along.x,along.y)
	if slant>.36:
		return false
	var projected=(size.x*maxf(along.x,along.y)+size.y*slant)*.5
	var half_length=(size.y*maxf(along.x,along.y)+size.x*slant)*.5
	var a=p.y if vertical else p.x
	var b=p.x if vertical else p.y
	var town=CHOWK if vertical else Vector2(CHOWK.y,CHOWK.x)
	var run=absf(a-town.y)
	var offset=absf(b-town.x)
	if run<27. and offset<4.:
		return run>=4.5+half_length and run<=27.-half_length and offset>=1.75 and offset+projected<=4.01
	if absf(a)>144. or absf(b)>153.:
		return false
	var axis=snappedf(b,SPACE)
	var edge=absf(b-axis)
	if edge<5.5 or edge+projected>9.01 or absf(a-snappedf(a,SPACE))<9.6+half_length:
		return false
	# Four smaller streets meet the main roads between major junctions.
	if absf(axis-town.x)==36. and offset<36. and run<4.5+half_length:
		return false
	# Leave the entrance to Rose Court clear.
	if not vertical and b< -144. and absf(a)<MOUTH+half_length:
		return false
	return true

static func parking_pose(stop):
	if stop==CHOWK:
		return [START,PI*.5]
	var local=(stop-CHOWK).abs()
	if maxf(local.x,local.y)<27. and minf(local.x,local.y)<4.:
		return [stop,PI*.5 if local.x>local.y else 0.]
	# Return saved trips to the shoulder nearest their original stop.
	var p=stop
	var angle=0.
	if stop.y< -144.:
		p=Vector2(5.8,-131.)
		angle=PI
	elif absf(stop.x-snappedf(stop.x,SPACE))<9.:
		var side=signf(stop.x-snappedf(stop.x,SPACE))
		p.x=snappedf(stop.x,SPACE)+side*5.8
		angle=PI if side>0. else 0.
	else:
		p.y=snappedf(stop.y,SPACE)+signf(stop.y-snappedf(stop.y,SPACE))*5.8
		if absf(p.x-CHOWK.x)<7. and absf(p.y-CHOWK.y)<36.:
			p.x=CHOWK.x+signf(p.x-CHOWK.x)*8.
		angle=-signf(stop.y-snappedf(stop.y,SPACE))*PI*.5
	return [p,angle]

# Aligned lay-bys. A sign identifies the middle of each marked stretch.
const CIRCLES={Vector2(-72,72):"Shah Latif",Vector2(0,0):"Gul",Vector2(72,-72):"Mehran",Vector2(-72,-72):"Umeed",Vector2(72,72):"Saahil"}
var bays=[]

func place_bays(stops):
	bays.clear()
	for stop in stops:
		bays.append(parking_pose(stop))
	# Complete the fourth gali, then mark both sides of each main street
	# away from signals, entrances and existing stops.
	bays.append([CHOWK+Vector2(-2.1,19.),0.])
	for road in [-72.,0.,72.]:
		for along in [-110.,-36.,36.,110.]:
			for axis in 2:
				var side=5.8 if along<0 else -5.8
				var point=Vector2(road+side,along) if axis==0 else Vector2(along,road+side)
				var yaw=0. if axis==0 else PI*.5
				if not roadside(point,yaw,Vector2(1.92,4.78)) or bays.any(func(b):return b[0].distance_to(point)<14.):
					continue
				bays.append([point,yaw])

func signed_parking(p,yaw,size):
	if not roadside(p,yaw,size):
		return false
	for bay in bays:
		var offset=(p-bay[0]).rotated(-bay[1]).abs()
		if offset.y<=4. and offset.x<=2. and absf(cos(yaw-bay[1]))>.92:
			return true
	return false

const ISLAND=2.65
const RING=5.7

static func usable_stop(p):
	var c=p.snapped(Vector2.ONE*SPACE)
	if CIRCLES.has(c) and p.distance_to(c)<RING:
		return c+(Vector2.RIGHT if p==c else (p-c).normalized())*6.35
	return p

# Build clockwise arcs after reversing any home-lane paths. Never mutate
# the cached grid paths or send the driver through a central island.
func route(p, dest):
	var path=raw_route(p,usable_stop(dest))
	for c in CIRCLES:
		path=around(path,c)
	return path

static func around(path,c):
	var first=-1
	var last=-1
	for i in range(path.size()-1):
		var close=Geometry2D.get_closest_point_to_segment(c,path[i],path[i+1])
		if close.distance_squared_to(c)<5.45*5.45:
			if first<0:
				first=i
			last=i+1
	if first<0:
		return path
	var a=path[first]-c
	var b=path[last]-c
	if a.length()<.1 or b.length()<.1:
		return path
	var sweep=fposmod(a.angle_to(b),TAU)
	if sweep>TAU-.65 and minf(a.length(),b.length())<9.:
		return path
	var result=path.slice(0,first+1)
	var start_trim=minf(.57,sweep*.30)*smoothstep(6.,11.,a.length())
	var end_trim=minf(.57,sweep*.30)*smoothstep(6.,11.,b.length())
	if a.length()>12.:
		result.append(c+a.normalized()*12.)
	var n=maxi(1,ceili((sweep-start_trim-end_trim)/.24))
	for k in range(n+1):
		var pt=c+Vector2.from_angle(a.angle()+lerpf(start_trim,sweep-end_trim,float(k)/n))*RING
		if result.back().distance_to(pt)>.08:
			result.append(pt)
	if b.length()>12.:
		result.append(c+b.normalized()*12.)
	result.append_array(path.slice(last))
	return result

func raw_route(p, dest):
	if local_lane(p) and local_lane(dest):
		var u=(p-CHOWK).abs()
		var v=(dest-CHOWK).abs()
		return [p,dest] if (u.x>u.y)==(v.x>v.y) else [p,CHOWK,dest]
	if local_lane(dest):
		var back=raw_route(dest,p)
		back.reverse()
		return back
	if not local_lane(p):
		return grid_route(p,dest)
	# Project to the lane centre before the first turn. Check all four exits.
	var delta=p-CHOWK
	var axis=Vector2.RIGHT if absf(delta.x)>absf(delta.y) else Vector2.DOWN
	var centre=CHOWK+axis*delta.dot(axis)
	var best=INF
	var chosen=[]
	for direction in LANES:
		var exit_point=CHOWK+direction*36.
		var trail=[p]
		if centre.distance_to(p)>.25:
			trail.append(centre)
		if direction.dot(centre-CHOWK)<0.01 and centre.distance_to(CHOWK)>.3:
			trail.append(CHOWK)
		var route_key=[exit_point,dest]
		if not exit_paths.has(route_key):
			if exit_paths.size()>=64:
				exit_paths.clear()
			exit_paths[route_key]=grid_route(exit_point,dest)
		trail.append_array(exit_paths[route_key])
		var length=0.
		for j in range(1,trail.size()):
			length+=trail[j].distance_to(trail[j-1])
		if length<best:
			best=length
			chosen=trail
	return chosen

func grid_route(p, dest):
	var costs = {}
	var prev = {}
	var open = near_nodes(p)
	var ends = near_nodes(dest)
	for id in open:
		costs[id] = p.distance_to(points[id])
	var best = INF
	var final_id = -1
	while open.size() > 0:
		var u = open.front()
		for id in open:
			if costs[id] < costs[u]:
				u = id
		open.erase(u)
		var total = costs[u] + points[u].distance_to(dest)
		if u in ends and total < best:
			best = total
			final_id = u
		for v in [u-1,u+1,u-5,u+5]:
			if v < 0 or v >= points.size() or points[u].distance_to(points[v]) > 73:
				continue
			var next = costs[u] + SPACE
			if next < costs.get(v,INF):
				costs[v] = next
				prev[v] = u
				open.append(v)
	var path = [dest]
	while final_id >= 0:
		path.push_front(points[final_id])
		final_id = prev.get(final_id,-1)
	path.push_front(p)
	# Direct sight within a single clear street eliminates unnecessary U-turns.
	for i in range(path.size()-1,1,-1):
		var clear = true
		for rect in blocks + edges:
			if Geometry2D.segment_intersects_segment(p,path[i],rect.position-Vector2.ONE,Vector2(rect.end.x+1,rect.position.y-1)) != null or not segment_clear(p,path[i],rect.grow(1.0)):
				clear = false
				break
		if clear:
			return [p]+path.slice(i)
	return path

func segment_clear(a,b,r):
	var top = Vector2(r.end.x,r.position.y)
	var bottom = Vector2(r.position.x,r.end.y)
	return not r.has_point(a) and not r.has_point(b) and Geometry2D.segment_intersects_segment(a,b,r.position,bottom)==null and Geometry2D.segment_intersects_segment(a,b,r.end,top)==null and Geometry2D.segment_intersects_segment(a,b,r.end,bottom)==null

static func box(p:Vector2, angle:float, size:Vector2) -> PackedVector2Array:
	if angle==0.:
		var h=size*.5
		var d=Vector2(h.x,-h.y)
		return PackedVector2Array([p-h,p+d,p+h,p-d])
	var right = Vector2.RIGHT.rotated(angle)*size.x*0.5
	var front = Vector2.UP.rotated(angle)*size.y*0.5
	return PackedVector2Array([p-right+front,p+right+front,p+right-front,p-right-front])

static func overlap(a:PackedVector2Array,b:PackedVector2Array) -> bool:
	# Separating axes for two convex oriented rectangles.
	# Project the same four corners, without allocating a temporary pair of
	# packed arrays or entering an inner interpreted loop on every axis.
	for i in 4:
		var axis:Vector2
		match i:
			0: axis=a[1]-a[0]
			1: axis=a[2]-a[1]
			2: axis=b[1]-b[0]
			_: axis=b[2]-b[1]
		var x0=axis.dot(a[0])
		var x1=axis.dot(a[1])
		var x2=axis.dot(a[2])
		var x3=axis.dot(a[3])
		var y0=axis.dot(b[0])
		var y1=axis.dot(b[1])
		var y2=axis.dot(b[2])
		var y3=axis.dot(b[3])
		if minf(minf(x0,x1),minf(x2,x3))>=maxf(maxf(y0,y1),maxf(y2,y3)):
			return false
		if minf(minf(y0,y1),minf(y2,y3))>=maxf(maxf(x0,x1),maxf(x2,x3)):
			return false
	return true

func outside(poly):
	for q in poly:
		if absf(q.x)>LIMIT or q.y>LIMIT or q.y<NORTH or (q.y< -LIMIT and absf(q.x)>MOUTH):
			return true
	return false

func touches_rect(poly, center, rects):
	for r in rects:
		if r.grow(4).has_point(center) and overlap(poly,box(r.get_center(),0,r.size)):
			return true
	return false

func person_down(poly,center):
	for f in fallen:
		if center.distance_squared_to(f.at)<42 and overlap(poly,f.area):
			return true
	return false

# Closest point of the oriented vehicle rectangle to a circular kerb.
static func island_hit(poly,center):
	var c=center.snapped(Vector2.ONE*SPACE)
	var local=c-center
	if local.length_squared()>49. or not CIRCLES.has(c):
		return Vector2.ZERO
	var gap=local
	for i in [1,3]:
		var edge=poly[i]-poly[0]
		gap-=edge*clampf(local.dot(edge)/edge.length_squared(),-.5,.5)
	if gap.length_squared()>=ISLAND*ISLAND:
		return Vector2.ZERO
	return gap.normalized() if not gap.is_zero_approx() else Vector2.UP

func hard_edge(poly:PackedVector2Array,center:Vector2) -> bool:
	if outside(poly) or island_hit(poly,center)!=Vector2.ZERO or (not fallen.is_empty() and person_down(poly,center)):
		return true
	for item in solids.get(Vector2i((center/BUCKET).floor()),empty_cell):
		if item[0].has_point(center) and overlap(poly,item[1]):
			return true
	return false

# The camera sweeps an axis-aligned square. Its intersection with a static
# rectangle is exact without generating two polygons and four separating axes.
func lens_blocked(center:Vector2) -> bool:
	const R=.18
	var c=center.snapped(Vector2.ONE*SPACE)
	if CIRCLES.has(c) and ((center-c).abs()-Vector2.ONE*R).max(Vector2.ZERO).length_squared()<ISLAND*ISLAND:
		return true
	var footprint=Rect2(center-Vector2(R,R),Vector2(2.*R,2.*R))
	if absf(center.x)+R>LIMIT or center.y+R>LIMIT or center.y-R<NORTH or (center.y-R< -LIMIT and absf(center.x)+R>MOUTH):
		return true
	for item in solids.get(Vector2i((center/BUCKET).floor()),empty_cell):
		if footprint.intersects(item[2]):
			return true
	if lot.is_empty():
		for r in props:
			if footprint.intersects(r):
				return true
	else:
		for vehicle in lot:
			if center.distance_squared_to(vehicle.p)<42 and overlap(box(center,0,footprint.size),vehicle.box):
				return true
	return not fallen.is_empty() and person_down(box(center,0,footprint.size),center)

func parked_at(poly,center):
	if lot.is_empty():
		return null
	for a in lot:
		if center.distance_squared_to(a.p)<42 and overlap(poly,a.box):
			return a
	return null

func blocked(poly, center, extra=[]):
	if hard_edge(poly,center) or (touches_rect(poly,center,props) if lot.is_empty() else parked_at(poly,center)!=null):
		return true
	for obstacle in extra:
		if overlap(poly,obstacle):
			return true
	return false

# Direction from our body into the obstacle, using the shallowest contact axis.
static func contact_axis(car,other):
	var depth=INF
	var normal=Vector2.ZERO
	for rect in [car,other]:
		for k in range(2):
			var axis=(rect[k+1]-rect[k]).normalized()
			var a=INF
			var b=-INF
			var c=INF
			var d=-INF
			for j in range(4):
				var one=car[j].dot(axis)
				var two=other[j].dot(axis)
				a=minf(a,one)
				b=maxf(b,one)
				c=minf(c,two)
				d=maxf(d,two)
			if minf(b-c,d-a)<depth:
				depth=minf(b-c,d-a)
				normal=axis if b-c<d-a else -axis
	return normal

func surface_normal(poly,center):
	var island=island_hit(poly,center)
	if island!=Vector2.ZERO:
		return island
	var car=parked_at(poly,center)
	if car!=null:
		return contact_axis(poly,car.box)
	for group in [blocks,edges,props if lot.is_empty() else [],fixtures]:
		for r in group:
			if r.grow(4).has_point(center):
				var body=box(r.get_center(),0,r.size)
				if overlap(poly,body):
					return contact_axis(poly,body)
	return Vector2.ZERO

func describe(poly,center):
	if person_down(poly,center):
		return "Person down"
	if outside(poly):
		return "Boundary wall"
	if island_hit(poly,center)!=Vector2.ZERO:
		return "Traffic island"
	if touches_rect(poly,center,blocks):
		return "Kerb"
	if (touches_rect(poly,center,props) if lot.is_empty() else parked_at(poly,center)!=null):
		return "Parked vehicle"
	if touches_rect(poly,center,fixtures):
		return "Post"
	for p in guests:
		if overlap(poly,box(p,0,Vector2.ONE*0.83)):
			return "Guest"
	if touches_rect(poly,center,edges):
		return "Planter"
	return "Obstacle"

func exit_clear(pos, yaw, size, obstacles, sides=[-1,1]):
	for side in sides:
		var exit = pos+Vector2(side*(size.x/2+0.55),0.35).rotated(yaw)
		if not blocked(box(exit,yaw,Vector2(1.1,1.3)),exit,obstacles):
			return side
	return 0

# Keep the walking passenger clear of bumpers, including when approached in reverse.
# Reserve short axis-aligned swept boxes for other moving traffic until boarding ends.
func walk_corridor(points,obstacles):
	var reserved=[]
	for i in range(1,points.size()):
		var a=points[i-1]
		var b=points[i]
		var n=maxi(1,ceili(a.distance_to(b)/.16))
		var step=(b-a)/n
		for j in range(n):
			var p=a+step*(j+.5)
			var body=box(p,0,Vector2.ONE*.88+step.abs())
			if blocked(body,p,obstacles):
				return []
			reserved.append(body)
	return reserved

func doorway(pos,yaw,size,nearby,origin,pickup):
	var local=(origin-pos).rotated(-yaw)
	var preferred=1 if pickup and local.x>0 else -1
	var obstacles=nearby.duplicate()
	obstacles.append(box(pos,yaw,size))
	var reach=(absf(cos(yaw))+absf(sin(yaw)))*.44+.14
	for side in [preferred,-preferred]:
		if not exit_clear(pos,yaw,size,nearby,[side]):
			continue
		var lateral=side*(size.x*.5+reach)
		var door=pos+Vector2(lateral,.35).rotated(yaw)
		var options=[]
		if pickup:
			options.append([origin,door])
			for end in [1,-1]:
				var z=end*(size.y*.5+reach)
				var edge=pos+Vector2(lateral,z).rotated(yaw)
				options.append([origin,edge,door])
				var corner=pos+Vector2(-lateral,z).rotated(yaw)
				options.append([origin,corner,edge,door])
		else:
			for length in [1.45,.65,.22]:
				options.append([door,door+Vector2.RIGHT.rotated(yaw)*side*length])
		for points_on_path in options:
			var reserved=walk_corridor(points_on_path,obstacles)
			if not reserved.is_empty():
				return {"points":points_on_path,"reserved":reserved}
	return {}
