extends RefCounted
## Shared, non-metallic surfaces. Linear data textures stay out of sRGB.
static func mineral(kind:String):
	var m=ShaderMaterial.new()
	m.shader=preload("res://scripts/mineral.gdshader")
	m.set_shader_parameter("grain",preload("res://assets/surfaces/aggregate.png"))
	m.set_shader_parameter("relief",preload("res://assets/surfaces/mineral.png"))
	m.set_shader_parameter("browser",(OS.has_feature("web") or OS.has_feature("android")))
	m.set_shader_parameter("wall",kind=="render")
	m.set_shader_parameter("lane",kind=="sand")
	if kind=="sand":
		m.set_shader_parameter("base_map",preload("res://assets/surfaces/malir.png"))
		m.set_shader_parameter("tint",Color("b7b4b0"))
	return m
