shader_type canvas_item;
render_mode unshaded;
uniform sampler2D highlights : filter_linear, repeat_disable;
void fragment(){
	// A normalized tent kernel. Hardware bilinear taps cover a 6x6 area.
	vec2 t=1.5/vec2(textureSize(highlights,0));
	vec2 x=vec2(t.x,0.);
	vec2 y=vec2(0.,t.y);
	vec3 b=texture(highlights,UV).rgb*4.;
	b+=2.*(texture(highlights,UV+x).rgb+texture(highlights,UV-x).rgb
		+texture(highlights,UV+y).rgb+texture(highlights,UV-y).rgb);
	b+=texture(highlights,UV+t).rgb+texture(highlights,UV-t).rgb
		+texture(highlights,UV+x-y).rgb+texture(highlights,UV+y-x).rgb;
	COLOR=vec4(b/16.,1.);
}
