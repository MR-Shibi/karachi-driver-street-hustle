shader_type canvas_item;
render_mode unshaded;
global uniform bool after_dark;
uniform sampler2D glow : filter_linear, repeat_disable;
void fragment(){
	vec3 c=texture(TEXTURE,UV).rgb;
	float y=dot(c,vec3(.2126,.7152,.0722));
	// Split-tone the display-referred scene. HUD and map live on a later layer.
	float toe=1.-smoothstep(.04,.56,y);
	float high=smoothstep(.36,.95,y);
	vec3 warm=after_dark?vec3(.046,.012,-.026):vec3(.043,.007,-.044);
	vec3 cool=after_dark?vec3(-.024,.005,.021):vec3(-.019,.006,.025);
	c+=(cool*toe+warm*high)*(4.*y*(1.-y));
	c=mix(vec3(y),c,after_dark?1.105:1.085);
	c+=c*(1.-c)*(c-.45)*(after_dark?.40:.34);
	vec3 halo=texture(glow,UV).rgb;
	c+=halo*(after_dark?.86:.31)*(1.-c);
	vec2 r=UV*2.-1.;
	c*=1.-.094*smoothstep(.47,1.98,dot(r,r));
	COLOR=vec4(clamp(c,0.,1.),1.);
}
