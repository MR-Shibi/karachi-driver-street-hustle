shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never, depth_test_disabled, cull_disabled, blend_mix;
global uniform bool after_dark;
global uniform vec4 headlights;
uniform sampler2D scene_depth : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 lamp_a;
uniform vec3 lamp_b;
uniform vec3 sun;
uniform float reach=138.;

void vertex(){
	POSITION=vec4(VERTEX.xy,1.,1.);
}

// Integrate a smooth ellipsoidal volume from the camera to the opaque hit.
// In unit space density is 1-r^2. Clipping the chord before integrating keeps
// foreground cars and building corners in front of the light.
float scatter(vec3 origin,vec3 dir,float limit,vec3 radii){
	vec3 o=origin/radii;
	vec3 v=dir/radii;
	float speed=length(v);
	vec3 unit=v/speed;
	float center=-dot(o,unit);
	vec3 miss=o+center*unit;
	float r2=max(0.,1.-dot(miss,miss));
	float r=sqrt(r2);
	float lo=clamp(-center,-r,r);
	float hi=clamp(limit*speed-center,-r,r);
	return .75*(hi-lo)*(r2-(hi*hi+hi*lo+lo*lo)/3.);
}

void fragment(){
	float depth=textureLod(scene_depth,SCREEN_UV,0.).r;
	vec4 ray=INV_PROJECTION_MATRIX*vec4(SCREEN_UV*2.-1.,mix(CLIP_SPACE_FAR,1.,depth),1.);
	vec3 pos=ray.xyz/max(.000001,ray.w);
	vec3 dir=mat3(INV_VIEW_MATRIX)*normalize(pos);
	float dist=min(length(pos),reach);
	vec3 eye=CAMERA_POSITION_WORLD;
	// Analytic Beer-Lambert transmittance in an exponential atmosphere.
	// The height falloff is integrated along the ray, including the horizon limit.
	float dy=max(-eye.y,dir.y*dist)*.115;
	float column=abs(dy)<.001 ? 1.-.5*dy : (1.-exp(-dy))/dy;
	float tau=max(0.,dist-2.)*exp(-.115*max(eye.y,0.))*column;
	float fog=1.-exp(-tau*(after_dark?.012:.0094));
	float horizon=1.-smoothstep(.01,.32,dir.y);
	if(depth<.000001){fog*=horizon*.52;}
	vec3 air=after_dark ? vec3(.215,.29,.42) : vec3(.90,.779,.658);
	float facing=max(0.,dot(dir,sun));
	air+=vec3(.32,.197,.102)*pow(facing,8.)*(after_dark?.11:1.);
	vec3 energy=air*fog;
	float halo=0.;
	if(after_dark){
		vec3 radii=vec3(3.06,4.28,3.06);
		halo=scatter(eye-lamp_a,dir,dist,radii)*(1.-smoothstep(11.,21.,distance(eye,lamp_a)));
		halo+=scatter(eye-lamp_b,dir,dist,radii)*(1.-smoothstep(11.,21.,distance(eye,lamp_b)));
		energy+=vec3(.183,.126,.068)*halo;
		if(headlights.x<300.){
			vec2 travel=headlights.zw;
			vec2 right=vec2(-travel.y,travel.x);
			vec2 delta=eye.xz-headlights.xy;
			vec3 local=vec3(dot(delta,right),eye.y-.61,dot(delta,travel)-6.5);
			vec3 beam=vec3(dot(dir.xz,right),dir.y,dot(dir.xz,travel));
			float light=scatter(local,beam,dist,vec3(2.14,.78,5.15));
			energy+=vec3(.126,.115,.092)*light;
			halo+=light;
		}
	}
	float opacity=clamp(fog+halo*.136,0.,1.);
	ALBEDO=energy/max(opacity,.001);
	ALPHA=opacity;
}
