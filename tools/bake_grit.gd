extends SceneTree
## Offline, tileable mineral texture. Run Godot --headless -s tools/bake_grit.gd.
## The runtime only reads imported mipmaps. No startup noise generation.
const N=256
var rng=RandomNumberGenerator.new()

func sample_at(field:PackedFloat32Array,x:int,z:int):
	return field[posmod(x,N)+N*posmod(z,N)]

func _init():
	rng.seed=617391
	var field=PackedFloat32Array()
	field.resize(N*N)
	# Periodic value noise, from old broad repairs to individual stones.
	for cells in [4,8,16,32,64,128,256]:
		var step=N/cells
		var lattice=PackedFloat32Array()
		for i in cells*cells:
			lattice.append(rng.randf_range(-1.,1.))
		for z in N:
			var v=smoothstep(0.,step,z%step)
			var row=z/step*cells
			var next=(row+cells)%(cells*cells)
			for x in N:
				var u=smoothstep(0.,step,x%step)
				var col=x/step
				var right=(col+1)%cells
				var a=lerpf(lattice[row+col],lattice[row+right],u)
				var b=lerpf(lattice[next+col],lattice[next+right],u)
				field[x+z*N]+=lerpf(a,b,v)*(.43 if cells<64 else 1.)
	# RG is a signed tangent-space slope, B roughness, A pore occlusion.
	# Separate scalar albedo so aggregate colour can vary between districts.
	var surface=Image.create(N,N,false,Image.FORMAT_RGBA8)
	var stones=Image.create(N,N,false,Image.FORMAT_L8)
	for z in N:
		for x in N:
			var h=sample_at(field,x,z)
			var dx=sample_at(field,x-1,z)-sample_at(field,x+1,z)
			var dz=sample_at(field,x,z-1)-sample_at(field,x,z+1)
			var ao=1.-.32*smoothstep(.55,2.7,-h)
			var rough=.96-.34*smoothstep(-1.45,1.75,h)
			surface.set_pixel(x,z,Color(.5+.102*dx,.5+.102*dz,rough,ao))
			var grey=clampf(.56+.127*h+.22*smoothstep(1.45,2.1,h),.19,1.)
			stones.set_pixel(x,z,Color(grey,grey,grey))
	var a=surface.save_png("res://assets/surfaces/mineral.png")
	var b=stones.save_png("res://assets/surfaces/aggregate.png")
	quit(0 if a==OK and b==OK else 1)
