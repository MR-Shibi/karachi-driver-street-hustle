shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx, diffuse_burley;
global uniform bool after_dark;
global uniform vec4 headlights;
uniform sampler2D grain : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
uniform sampler2D base_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec3 tint : source_color = vec3(1.);
uniform bool lane = false;
uniform bool wall = false;
uniform bool browser = false;
varying vec3 p;
varying vec3 n;

void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	n=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}

void fragment(){
	// World metres keep the grain aligned across potholes and instanced walls.
	vec3 normal=normalize(n);
	vec3 u=wall && abs(normal.x)>.5 ? vec3(0.,0.,1.) : vec3(1.,0.,0.);
	vec3 v=wall && abs(normal.y)<.5 ? vec3(0.,1.,0.) : (wall && abs(normal.x)>.5 ? vec3(1.,0.,0.) : vec3(0.,0.,1.));
	vec2 plane=vec2(dot(p,u),dot(p,v));
	vec2 uv=plane*(wall?.59:.71);
	vec4 micro=texture(relief,uv);
	float grit=texture(grain,uv).r-.56;
	float stain=texture(grain,uv*.193).r-.56;
	vec3 color=COLOR.rgb;
	if (lane) {
		color=texture(base_map,plane/4.4).rgb*tint;
	} else if (wall) {
		color*=.91+.09*smoothstep(0.,.52,fract((p.y-.03)/3.));
	} else {
		// Dust against the kerb, slightly polished wheel paths down each lane.
		vec2 grid=abs(mod(p.xz+36.,72.)-36.);
		float lateral=min(grid.x,grid.y);
		float tracks=1.-smoothstep(.07,.47,abs(abs(lateral-3.65)-.76));
		tracks*=smoothstep(9.,14.,max(grid.x,grid.y));
		color*=vec3(1.07,1.05,1.)*(1.-.075*tracks);
		color=mix(color,vec3(.48,.405,.338),smoothstep(6.6,9.5,lateral+.9*stain)*.59);
		micro.b-=tracks*.095;
	}
	vec2 slope=(micro.rg-.5)*(wall?.41:.71);
	vec3 bump=normalize(normal+u*slope.x+v*slope.y);
	NORMAL=normalize(mat3(VIEW_MATRIX)*bump);
	ALBEDO=color*(1.+(grit*.64+stain*.29)*(wall?.40:1.));
	AO=micro.a;
	ROUGHNESS=clamp(micro.b+(wall?.09:0.),.47,1.);
	METALLIC=0.;
	SPECULAR=wall?.23:.30;
	// Browser vehicles use a shared headlamp instead of per-car spot lights.
	if (browser && after_dark && !wall) {
		vec2 delta=p.xz-headlights.xy;
		float along=dot(delta,headlights.zw);
		float across=abs(dot(delta,vec2(-headlights.w,headlights.z)));
		float power=smoothstep(1.45,3.,along)*(1.-smoothstep(4.,18.,along))*(1.-smoothstep(.5,1.+max(0.,along)*.41,across));
		EMISSION=ALBEDO*power*vec3(.56,.49,.34);
	}
}
