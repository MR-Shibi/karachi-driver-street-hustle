shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D reflected : filter_linear, repeat_disable;
uniform sampler2D relief : filter_linear_mipmap, repeat_enable;
uniform vec3 floor_color : source_color;
uniform float coverage=0.;
uniform bool water=false;
global uniform bool after_dark;
varying vec3 world;

void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
	vec2 uv=world.xz;
	vec4 grit=texture(relief,uv*.57);
	if(water){
		float rim=length(UV*2.-1.)+.82*(texture(relief,uv*.148).b-.84)+.24*(grit.b-.81);
		if (rim>.85 || coverage<.001) {discard;}
	}
	// Mirroring the camera's Y basis preserves handedness. Undo the vertical
	// image flip at the same screen ray, with only subpixel surface ripples.
	vec2 st=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+(grit.rg-.5)*(water?.015:.002);
	vec3 echo=texture(reflected,st).rgb;
	float edge=1.-clamp(abs(dot(NORMAL,VIEW)),0.,1.);
	float fresnel=edge*edge;
	float top=smoothstep(.1,.95,(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y);
	float strength=top*((water?.41:.245)+(water?.39:.26)*fresnel);
	float light=after_dark?.71:.90;
	vec3 tile=floor_color*(light+.1*(grit.b-.8));
	if(!water){
		vec2 cuts=abs(fract(uv*.5)-.5)/max(fwidth(uv*.5),vec2(.0001));
		tile*=.88+.12*smoothstep(.0,.92,min(cuts.x,cuts.y));
	}
	ALBEDO=mix(tile,echo,coverage*strength);
}
