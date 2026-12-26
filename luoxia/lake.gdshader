shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D reflection: filter_linear,repeat_disable;
uniform bool mirrored=false;
uniform bool waterfall=false;
uniform vec4 climate;
uniform sampler2D flow : filter_linear_mipmap,repeat_enable;
varying vec2 pos;
void vertex(){
	pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	// Wind travels across the lake in world space. Turning the camera only
	// changes the direction of the reflection, never the wave pattern.
	vec2 drift=texture(flow,pos*.098+TIME*vec2(.007,-.019)).gb-.5;
	vec2 ripples=texture(flow,pos.yx*vec2(.216,.067)+.125*drift+TIME*vec2(.016,.004)).gb-.5;
	float wave=sin(pos.y*3.45+pos.x*.83+TIME*.84+drift.x*3.14);
	float ripple=ripples.x*2.6+drift.x*.58;
	float radial=length((UV-.5)*2.4);
	if(radial>1.12)discard;
	float facing=clamp(abs((mat3(INV_VIEW_MATRIX)*VIEW).y),.0,1.);
	vec3 jade=mix(vec3(.105,.298,.313),vec3(.42,.635,.51),radial*.66+.052*wave+.115*ripple);
	jade+=vec3(.09,.126,.145)*(1.-facing);
	if(mirrored){
		vec2 tilt=vec2(drift.y*.62+ripples.y,ripple+.26*wave);
		vec2 offset=vec2(dot(tilt,INV_VIEW_MATRIX[0].xz),dot(tilt,INV_VIEW_MATRIX[2].xz));
		vec2 reflected=vec2(SCREEN_UV.x,1.-SCREEN_UV.y)+offset*vec2(.006,.016);
		vec3 glint=texture(reflection,clamp(reflected,vec2(.003),vec2(.997))).rgb;
		jade=mix(jade,glint,.26+.32*(1.-facing));
	}
	if(waterfall){
		float spray=length((pos-vec2(134.,-138.2))*vec2(.6,1.));
		jade+=vec3(.54,.6,.61)*(1.-smoothstep(.43,2.35,spray+.27*ripple));
		jade+=.17*smoothstep(.63,1.,sin(spray*7.-TIME*4.+ripple*1.91))*(1.-smoothstep(1.1,4.9,spray));
	}
	jade+=vec3(.42,.40,.29)*smoothstep(.57,1.,ripple+.21*wave)*(.91-facing*.61);
	jade=mix(jade,vec3(.76,.85,.91),climate.z*smoothstep(.5,1.1,radial)*.78);
	ALBEDO=jade*mix(vec3(1.),vec3(.38,.48,.68),climate.w);
}
