extends RefCounted
## Two Web programs cover opaque materials and alpha glass/contact shadows.
## Keep standard materials on desktop. Shade tiled surfaces and the crowds with
## the same shader so a change in nearby lamp count cannot stall the browser.
var solid=Shader.new()
var untextured=Shader.new()
var clear=Shader.new()
var values={}
var shaders={}
const SOURCE="""shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
global uniform bool after_dark;
global uniform vec4 headlights;
uniform vec4 pigment : source_color = vec4(1.);
uniform sampler2D image : source_color, hint_default_white, filter_linear_mipmap, repeat_enable;
uniform bool painted = false;
uniform float gloss = 0.;
uniform float glow = 0.;
uniform bool clear_coat = false;
uniform float mapping = 0.;
uniform vec3 tiling = vec3(1.);
varying vec4 shade;
varying vec3 shine;
#ifndef FLAT_COLOUR
varying vec3 coords;
varying vec3 weight;
#endif
void vertex() {
	vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	vec3 n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
#ifndef FLAT_COLOUR
	coords=(mapping>1.5?p:VERTEX)*tiling;
	vec3 a=abs(mapping>1.5?n:NORMAL);
	weight=a*a*a*a;
	weight/=max(.001,dot(weight,vec3(1.)));
#endif
	vec3 key=normalize(vec3(-.54,.59,.61));
	vec3 lit=vec3(.60,.65,.75)+.16*n.y+vec3(.41,.33,.22)*max(0.,dot(n,key));
	vec4 base=painted ? COLOR : pigment;
	if (p.x>475.) {
		vec3 lamp=vec3(520.2,2.55,clamp(p.z,-12.,0.))-p;
		lit=vec3(.49,.47,.50)+vec3(.82,.67,.49)*(.38+.62*max(0.,dot(n,normalize(lamp))))/(1.+.085*dot(lamp,lamp));
		lit+=vec3(.10,.19,.37)*max(0.,dot(n,vec3(-.7,.1,.7)));
	} else if (p.x>365. || (p.z>54. && p.z<63. && p.x>25. && p.x<47. && p.y<4.)) {
		lit=lit*vec3(.91,.91,.96)+vec3(.25,.202,.159)*max(n.y,0.);
	} else if (after_dark && p.x<300.) {
		vec2 block=abs(fract(p.xz/72.+.5)-.5);
		float pool=exp(-38.*dot(block,block));
		float shop=smoothstep(5.,10.,min(block.x,block.y)*72.);
		vec2 delta=p.xz-headlights.xy;
		float along=dot(delta,headlights.zw);
		float across=abs(dot(delta,vec2(-headlights.w,headlights.z)));
		float lamp=smoothstep(1.55,3.,along)*(1.-smoothstep(4.,19.,along))*(1.-smoothstep(.5,1.+max(0.,along)*.41,across))*(1.-smoothstep(.75,2.2,p.y));
		lit=lit*vec3(.54,.59,.72)+vec3(.38,.24,.13)*(pool+.74*shop)+vec3(.48,.44,.34)*lamp;
	}
	shine=vec3(0.);
	if (gloss>0.) {
	vec3 v=normalize(CAMERA_POSITION_WORLD-p);
	float fresnel=pow(1.-abs(clamp(dot(n,v),-1.,1.)),3.);
	float highlight=pow(max(0.,dot(n,normalize(v+key))),32.);
	vec3 r=reflect(-v,n);
	float horizon=smoothstep(-.11,.025,r.y)*(1.-smoothstep(.05,.18,r.y));
	shine=gloss*(vec3(.75,.87,1.)*(.10+.42*fresnel+.14*horizon)+highlight*vec3(1.,.88,.65));
	}
	shade=vec4(base.rgb*(lit+glow),base.a);
	if (painted && base.r>.984 && base.g>.83 && base.b<.64) {shade.rgb=vec3(1.,.92,.66);}
}
void fragment(){
#ifdef FLAT_COLOUR
	vec3 color=shade.rgb+shine;
#else
	vec4 tex;
	if(mapping<.5){
		tex=texture(image,UV);
	}else{
		tex=texture(image,coords.zy)*weight.x+texture(image,coords.xz)*weight.y+texture(image,coords.xy)*weight.z;
	}
	vec3 color=tex.rgb*shade.rgb+shine;
	if(clear_coat){
		vec3 ray=(INV_VIEW_MATRIX*vec4(reflect(-VIEW,NORMAL),0.)).xyz;
		float view_edge=pow(1.-abs(clamp(dot(NORMAL,VIEW),-1.,1.)),3.);
		float band=smoothstep(.02,.07,ray.y)*(1.-smoothstep(.11,.22,ray.y));
		float skyline=smoothstep(.11,.36,abs(fract(atan(ray.x,ray.z)*4.)-.5));
		vec3 sky=mix(vec3(.14,.18,.25),vec3(.62,.76,.94),smoothstep(.04,.48,ray.y));
		if(after_dark){sky*=vec3(.45,.52,.69);}
		color=mix(color,sky,.10+view_edge*.37)+vec3(.15,.14,.13)*skyline*band;
	}
#endif
	ALBEDO=mix(color,after_dark ? vec3(.16,.223,.325) : vec3(.92,.79,.659),smoothstep(61.,100.,-VERTEX.z)*.94);
	// GLASS
}"""

func _init():
	if (OS.has_feature("web") or OS.has_feature("android")):
		# The dominant street and crowd batches have no texture or clearcoat.
		# Specialise those materials to avoid sampling a white texture and
		# interpolating unused triplanar coordinates on every pixel.
		untextured.code="#define FLAT_COLOUR\n"+SOURCE
		solid.code=SOURCE
		clear.code=SOURCE.replace("// GLASS","ALPHA=shade.a;")

func finish_for(m):
	if not m is StandardMaterial3D:
		return m
	if values.has(m):
		return values[m]
	# Many different meshes use visually identical finishes. Keep a single
	# uniform set for each distinct variant, including textured and glass parts.
	var key=[m.transparency,m.albedo_color,m.vertex_color_use_as_albedo,m.roughness,
		m.metallic,m.clearcoat_enabled,m.emission_enabled,m.emission_energy_multiplier,
		m.albedo_texture,m.uv1_triplanar,m.uv1_world_triplanar,m.uv1_scale]
	if shaders.has(key):
		values[m]=shaders[key]
		return values[m]
	var out=ShaderMaterial.new()
	shaders[key]=out
	out.shader=solid if m.transparency==BaseMaterial3D.TRANSPARENCY_DISABLED else clear
	if out.shader==solid and not m.albedo_texture and not m.clearcoat_enabled:
		out.shader=untextured
	out.set_shader_parameter("pigment",m.albedo_color)
	out.set_shader_parameter("painted",m.vertex_color_use_as_albedo)
	out.set_shader_parameter("gloss",pow(1.-m.roughness,2)*(.46+.54*m.metallic))
	if m.clearcoat_enabled:
		out.set_shader_parameter("clear_coat",true)
	if m.emission_enabled:
		out.set_shader_parameter("glow",minf(1.2,m.emission_energy_multiplier))
	if m.albedo_texture:
		out.set_shader_parameter("image",m.albedo_texture)
		if m.uv1_triplanar:
			out.set_shader_parameter("mapping",2. if m.uv1_world_triplanar else 1.)
			out.set_shader_parameter("tiling",m.uv1_scale)
	values[m]=out
	return out

func prepare(root):
	if (OS.has_feature("web") or OS.has_feature("android")):
		for obj in root.find_children("*","GeometryInstance3D",true,false):
			if obj.material_override is StandardMaterial3D:
				obj.material_override=finish_for(obj.material_override)
