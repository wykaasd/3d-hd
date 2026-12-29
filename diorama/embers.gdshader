shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform sampler2D mirror : source_color,filter_linear,repeat_disable;
uniform float opacity=0.;
uniform float phase=0.;
uniform float night=0.;
uniform int zone;
uniform sampler3D sky_grid : filter_linear, repeat_disable;
uniform sampler3D lamps : filter_linear, repeat_disable;
uniform bool lighting_enabled=false;
uniform vec3 grid_origin;
uniform vec3 grid_extent;
varying vec3 w;
void vertex(){
	w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float hash(vec2 p) {
	return fract(sin(dot(p,vec2(32.431,75.829)))*18203.232);
}
float noise(vec2 uv) {
	vec2 q=floor(uv),f=fract(uv);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(q),hash(q+vec2(1,0)),f.x),mix(hash(q+vec2(0,1)),hash(q+vec2(1.)),f.x),f.y);
}
void fragment() {
	vec2 p=floor(w.xz*21.)/21.;
	vec2 lane=p*vec2(1.32,9.66);
	float n=noise(lane+vec2(-phase*.63,phase*.46));
	float g=noise(p*vec2(2.5,21.2)+vec2(phase*.96,phase*.51));
	float f=noise(p*vec2(.97,4.1)+vec2(-phase*.31,phase*.28));
	float spec=n*.47+g*.30+f*.23;
	vec2 delta=vec2(g-.5,n-.5)*vec2(.015,.056)+vec2(.003,.009)*sin(p.y*15.+phase*1.9);
	vec2 uv=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+delta;
	vec3 scene=texture(mirror,clamp(uv,.002,.998)).rgb;
	scene=mix(scene,texture(mirror,clamp(uv+delta*.15,.002,.998)).rgb,.5);
	vec3 deep=vec3(.045,.215,.26);
	vec3 jade=vec3(.15,.544,.535);
	float bank=smoothstep(.03,1.8,min(p.y-27.,36.4-p.y));
	vec3 water=mix(deep,jade,.48*bank+spec*.26+f*.21);
	water*=mix(vec3(1.),vec3(.57,.68,.83),night);
	float hit=clamp(.5+.13*sin(p.y*.9)+.16*spec,.34,.76);
	vec3 sun=vec3(.88,.95,.91)*(.098*step(.71,spec)+.30*step(.8,spec)+.18*step(.88,n));
	vec3 c=mix(water,scene*vec3(.68,.80,.84)+vec3(.015,.054,.062),hit*opacity);
	if(zone!=2){
		vec3 local=COLOR.rgb;
		vec2 occ=vec2(0.),lamp=vec2(0.);
		if(lighting_enabled){
			vec3 q=(w+vec3(.0,.16,.0)-grid_origin)/grid_extent;
			occ=texture(sky_grid,q.xzy).rg;
			lamp=texture(lamps,q.xzy).rg;
		}
		vec3 bed=mix(local,vec3(.035,.187,.244),.26+occ.r*.23+occ.g*.25);
		float watery=smoothstep(.4,.79,local.g-local.r*.18);
		vec3 faded=bed*(.75+.24*spec+.18*f+.15*watery);
		vec3 cool=mix(vec3(.86,.94,.99),vec3(.28,.397,.677),night);
		c=mix(faded*cool,scene*vec3(.64,.82,.87)+vec3(.024,.064,.057)*cool,clamp(hit*.81+.09*occ.g,.23,.54)*opacity);
		c+=(vec3(.374,.122,.025)*lamp.x+vec3(.044,.312,.392)*lamp.y)*night;
		if(zone==3)c+=max(local.r-.31,0.)*vec3(.41,.39,.27)*(1.-night*.55);
	}
	float braid=noise(lane*.49+spec*.72+phase*vec2(.15,.06));
	float glitter=smoothstep(.73,.91,braid)*smoothstep(.5,.81,spec);
	c+=vec3(.781,.724,.495)*glitter*mix(1.,.47,night);
	c+=sun*mix(1.,.43,night)+vec3(1.,.55,.21)*smoothstep(.58,.9,scene.r)*opacity*.23;
	c+=vec3(.726,.317,.116)*smoothstep(.6,.89,scene.r)*night*opacity;
	ALBEDO=OUTPUT_IS_SRGB?c:pow(c,vec3(2.2));
}
