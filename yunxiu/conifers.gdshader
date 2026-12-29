shader_type spatial;
render_mode cull_disabled, world_vertex_coords, diffuse_lambert, specular_disabled;
uniform sampler2D needles:source_color,filter_nearest_mipmap,repeat_disable;
uniform vec4 season;
varying float seed;
varying float warmth;
varying float frost_line;
void vertex(){
	vec3 stem=MODEL_MATRIX[3].xyz;
	float w=length(MODEL_MATRIX[0].xyz),h=length(MODEL_MATRIX[1].xyz);
	seed=INSTANCE_CUSTOM.x;
	warmth=INSTANCE_CUSTOM.y;
	float s=1.-UV.y;
	float tilt=.104*sin(seed*136.6)+.012*sin(TIME*1.43+stem.z*.775);
	vec3 lateral=normalize(vec3(INV_VIEW_MATRIX[0].x,0.,INV_VIEW_MATRIX[0].z));
	vec3 vertical=vec3(0.,1.,0.);
	if(!IN_SHADOW_PASS){
		float high=smoothstep(.48,.91,INV_VIEW_MATRIX[2].y);
		vertical=normalize(mix(vertical,INV_VIEW_MATRIX[1].xyz,.562*high));
	}
	VERTEX=stem+lateral*((UV.x-.5+tilt*s*s)*w)+vertical*(s*h);
	NORMAL=normalize(vec3((UV.x-.5)*.48,.71+s,UV.x*1.14-.64));
	frost_line=smoothstep(12.,35.,stem.y);
	if(seed>.5)UV.x=1.-UV.x;
}
void fragment(){
	vec4 c=texture(needles,UV,-.21);
	if(c.a<.454) discard;
	float tip=1.-UV.y;
	float lum=dot(c.rgb,vec3(.219,.672,.109));
	float blade=smoothstep(.012,.195,lum)*smoothstep(.012,.166,tip);
	vec3 green=c.rgb*mix(vec3(.562,.82,.741),vec3(.842,.991,1.022),seed);
	vec3 ochre=vec3(1.652,.811,.348)*lum;
	green=mix(green,ochre,warmth*(1.-season.w)*.517);
	float snow=smoothstep(.044,.417,season.x+.24*blade-.327);
	float cover=smoothstep(.021,.123,lum+tip*.055-.019);
	vec3 silver=mix(vec3(.239,.362,.529),vec3(.922,.977,1.),blade);
	green=mix(green,silver,snow*cover);
	green*=.552+.446*smoothstep(.052,.739,tip);
	vec3 shade=green*(1.-.143*season.y);
	shade=mix(shade,vec3(.024,.051,.087),.137+.049*frost_line);
	ALBEDO=shade;
	ROUGHNESS=.987;
	EMISSION=shade*(.193+.12*snow)*(1.-.65*season.z);
}
