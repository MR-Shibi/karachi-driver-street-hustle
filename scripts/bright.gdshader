shader_type canvas_item;
render_mode unshaded;
global uniform bool after_dark;
uniform sampler2D source_view : filter_linear, repeat_disable;
vec3 highlight(vec2 st) {
	vec3 c=texture(source_view,st).rgb;
	float peak=max(max(c.r,c.g),c.b);
	float neutral=min(c.r,min(c.g,c.b));
	// Red brake LEDs survive a luminance-only threshold. Suppress the neutral
	// body panels and sunlit walls the LDR renderer shares with the lights.
	float warm=smoothstep(.10,.36,peak-neutral);
	float lobe=smoothstep(after_dark?.74:.91,1.,peak);
	float energy=mix(.31,1.,warm)*lobe;
	return c*c*energy;
}
void fragment(){
	vec2 t=1./vec2(textureSize(source_view,0));
	COLOR=vec4(.25*(highlight(UV-t)+highlight(UV+t)+highlight(UV+vec2(-t.x,t.y))+highlight(UV+vec2(t.x,-t.y))),1.);
}
