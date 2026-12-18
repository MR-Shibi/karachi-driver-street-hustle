extends SceneTree
const Career=preload("res://scripts/career.gd")
const District=preload("res://scripts/district.gd")
func _init():
	var c=Career.new()
	var d=District.new()
	var faults=0
	var distances=[]
	for r in c.ROUTES+[[1,4],[2,9]]:
		var length=d.metres(c.STOPS[r[0]],c.STOPS[r[1]])
		distances.append(length)
		if length<135 or length>520:
			faults+=1
	for a in c.STOPS:
		for b in c.STOPS:
			var path=d.route(a,b)
			if path.front()!=a or path.back()!=b or d.metres(a,b)<floori(a.distance_to(b)):
				faults+=1
			for k in range(1,path.size()):
				var steps=maxi(1,ceili(path[k-1].distance_to(path[k])/0.6))
				for t in range(steps+1):
					var p=path[k-1].lerp(path[k],float(t)/steps)
					if d.blocked(d.box(p,0,Vector2.ONE*1.81),p):
						if faults<4:
							printerr("Bad GPS ",a," ",b," ",p)
						faults+=1
						break
	if not d.next_instruction([Vector2.ZERO,Vector2(0,-35),Vector2(22,-35)],0).begins_with("Right"):
		faults+=1
	if not d.next_instruction([Vector2.ZERO,Vector2(0,35)],0).begins_with("Turn around"):
		faults+=1
	for lane in d.LANES:
		for n in range(0,73):
			var p=d.CHOWK+lane*n*.5
			if d.blocked(d.box(p,lane.angle()+PI*.5,Vector2(2.04,5.1)),p):
				faults+=1
	for destination in c.STOPS:
		for lane in d.LANES:
			var path=d.route(d.CHOWK+lane*13.,destination)
			for i in range(1,path.size()):
				var steps=ceili(path[i].distance_to(path[i-1]))
				for n in steps:
					var p=path[i-1].lerp(path[i],float(n)/steps)
					if d.blocked(d.box(p,0,Vector2.ONE*1.83),p):
						faults+=1
	print("GPS ",c.STOPS.size()**2," pairs and all four lanes, metres ",distances," faults ",faults)
	quit(1 if faults else 0)
