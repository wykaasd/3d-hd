shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D reflection: filter_linear,repeat_disable;
uniform bool mirrored=false;
uniform bool waterfall=false;
uniform vec4 climate;
varying vec2 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	// Ripple crests follow the view, never forming a diagonal screen grid.
	float x=dot(pos,INV_VIEW_MATRIX[0].xz);
	float y=dot(pos,normalize(INV_VIEW_MATRIX[2].xz));
	float ripple=sin(y*15.+sin(x*2.1+TIME)+TIME*1.8)*sin(y*21.-TIME*1.8+x*1.4+sin(y*2.6));
	float wave=sin(x*1.35+y*5.2+TIME*.81+sin(y*2.4));
	float radial=length((UV-.5)*2.4);
	if(radial>1.12)discard;
	vec3 jade=mix(vec3(.11,.31,.32),vec3(.38,.61,.52),radial*.6+.093*wave+.15*ripple);
	if(mirrored){
		vec2 offset=vec2(.003*wave+.005*ripple,.005*wave+.01*ripple);
		vec3 glint=texture(reflection,vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+offset).rgb;
		jade=mix(jade,glint,.57);
	}
	if(waterfall){
		float spray=length((pos-vec2(134.,-138.2))*vec2(.6,1.));
		jade+=vec3(.54,.6,.61)*(1.-smoothstep(.43,2.35,spray+.27*ripple));
		jade+=.23*smoothstep(.75,1.,sin(spray*7.-TIME*4.+ripple*.78))*(1.-smoothstep(1.1,4.9,spray));
	}
	jade=mix(jade,vec3(.76,.85,.91),climate.z*smoothstep(.5,1.1,radial)*.78);
	ALBEDO=(jade+.023*ripple+.32*smoothstep(.92,1.,ripple+.13*wave))*mix(vec3(1.),vec3(.38,.48,.68),climate.w);
}
