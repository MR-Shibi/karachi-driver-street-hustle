extends RefCounted
## A clockwise outer loop and a second, independent left-side circuit.
const District=preload("res://scripts/district.gd")
var agents=[]
var circuits=[]
var bodies=[]
var world

func _init(art):
	world=art
	for index in range(2):
		var curve=Curve2D.new()
		var rect=Rect2(-75,-75,150,150) if index==0 else Rect2(3,-69,66,138)
		var p=rect.position
		var b=rect.end
		var r=6
		var points=[Vector2(p.x+r,p.y),Vector2(b.x-r,p.y),Vector2(b.x,p.y+r),Vector2(b.x,b.y-r),Vector2(b.x-r,b.y),Vector2(p.x+r,b.y),Vector2(p.x,b.y-r),Vector2(p.x,p.y+r)]
		for k in range(9):
			var i=k%8 if index==0 else posmod(8-k,8)
			var dir=[Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP][i/2]
			var left=-dir*3.35 if i%2==0 else Vector2.ZERO
			var right=dir*3.35 if i%2==1 else Vector2.ZERO
			curve.add_point(points[i],left if index==0 else right,right if index==0 else left)
		curve.bake_interval=0.35
		circuits.append(curve)
		for i in range(4):
			var along=curve.get_baked_length()*(i+0.4)/4.0
			var node=build_vehicle(i)
			var obj={"node":node,"curve":curve,"s":along,"v":0.,"cruise":5.4+i*0.7,"rick":i%2==0}
			agents.append(obj)
	reset()

func build_vehicle(index):
	var auto=world.part(world)
	var rick=index%2==0
	var paint=["18a481","ba4c37","f89a20","9abdd0"][index]
	var length=2.54 if rick else 4.18
	var w=1.37 if rick else 1.73
	world.piece(auto,Vector3(0,0.58,0),Vector3(w,0.67,length),paint)
	world.piece(auto,Vector3(0,1.15,0.12),Vector3(w-0.14,0.79,length-0.88),"30414a")
	world.piece(auto,Vector3(0,1.57,0.12),Vector3(w-0.06,0.12,length-0.79),"f8c264" if rick else paint)
	for side in [-1,1]:
		world.piece(auto,Vector3(side*w/2,1.14,0.18),Vector3(0.08,0.81,0.09),paint)
		for end in [-1,1]:
			world.piece(auto,Vector3(side*(w/2-0.195),0.64,end*length/2),Vector3(0.27,0.134,0.04),"ffe497" if end==-1 else "ba3728")
			if rick and end==-1 and side<0:
				continue
			world.piece(auto,Vector3(side*(w/2-0.04) if end>0 or not rick else 0,0.32,end*(length/2-0.46)),Vector3(0.63,0.22,0.63),"162635",Vector3(0,0,PI/2),world.tube)
	if rick:
		world.piece(auto,Vector3(0,1.19,0.97),Vector3(w,0.83,0.08),"e7b356")
	return auto

func place(agent):
	var curve=agent.curve
	var pos=curve.sample_baked(agent.s)
	var dir=(curve.sample_baked(fposmod(agent.s+0.33,curve.get_baked_length()))-pos).normalized()
	agent.node.position=Vector3(pos.x,0,pos.y)
	agent.node.rotation.y=-dir.angle()-PI/2
	agent.p=pos
	agent.forward=dir
	agent.box=District.box(pos,-agent.node.rotation.y,Vector2(1.41,2.56) if agent.rick else Vector2(1.82,4.22))

func reset():
	for i in range(agents.size()):
		var agent=agents[i]
		agent.s=agent.curve.get_baked_length()*(i%4+(0.24 if i>=4 else 0.63))/4.
		agent.v=0
		place(agent)

func advance(dt,m):
	bodies.clear()
	for i in range(agents.size()):
		var a=agents[i]
		var next=agents[(i/4)*4+(i+1)%4]
		var length=a.curve.get_baked_length()
		var ahead=fposmod(next.s-a.s,length)
		var gap=m.pos-a.p
		var range_to_car=gap.dot(a.forward)
		if gap.length_squared()<225 and range_to_car>=0 and absf(gap.cross(a.forward))<3.95:
			ahead=minf(ahead,range_to_car)
		var desired=clampf((ahead-6)*0.9,0,a.cruise)
		a.v=move_toward(a.v,desired,dt*(4.9 if desired<a.v else 1.8))
		var prev=a.s
		a.s=fposmod(prev+a.v*dt,length)
		place(a)
		if m.pos.distance_squared_to(a.p)<49:
			if District.overlap(a.box,m.footprint()):
				a.s=prev
				a.v=0
				place(a)
			bodies.append(a.box)
	return bodies
