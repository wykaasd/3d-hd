shader_type canvas_item;
uniform float urban=0.;
uniform float panorama = 0.0;
uniform sampler2D frame_tex : hint_screen_texture, repeat_disable, filter_linear_mipmap;
void fragment(){
	vec2 coord=SCREEN_UV;
	float blur=1.65*smoothstep(.752,.91,coord.y)+1.12*(1.-smoothstep(.185,.39,coord.y));
	vec3 scene=textureLod(frame_tex,coord,blur*(1.-panorama*.95)).rgb;
	if(urban>.01){
		vec3 flare=textureLod(frame_tex,coord,2.7).rgb;
		vec3 haze=textureLod(frame_tex,coord,4.5).rgb;
		scene+=urban*(max(flare-.61,vec3(0.))*.43+max(haze-.54,vec3(0.))*.29);
		float luma=dot(scene,vec3(.28,.58,.14));
		scene+=urban*mix(vec3(.012,.022,.046),vec3(.065,.032,-.005),smoothstep(.13,.73,luma));
		scene=mix(scene,(scene-.38)*1.04+.38,urban);
	}
	float shade=1.-.36*smoothstep(.34,.72,length(coord-.5));
	shade-=(.51-.23*urban)*smoothstep(.78,1.,coord.y)+.38*(1.-smoothstep(.0,.22,coord.y))*(1.-smoothstep(.15,.53,coord.x));
	scene=mix(scene,vec3(1.,.77,.48),.12*(1.-smoothstep(.0,.7,coord.y)));
	scene=scene*vec3(.98,.975,1.)*shade+vec3(.029,.02,.033);
	COLOR=vec4(scene,1.);
}
