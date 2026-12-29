shader_type spatial;
render_mode diffuse_lambert, specular_disabled;
// Shared timber floor and fitted stone margin below the cutaway shops. The
// plinth still holds the original lot, bearing and rocking ground elevation.
uniform sampler2D ashlar:source_color,filter_nearest_mipmap,repeat_enable;
uniform sampler2D plank:source_color,filter_nearest_mipmap,repeat_enable;
uniform float night=0.;
uniform bool clay=false;
uniform bool flat_pass=false;
instance uniform vec2 half_span;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec3 p=floor(local*32.)/32.;
	if(local.y>1.998){
		vec2 gap=half_span-abs(p.xz);
		float edge=min(gap.x,gap.y);
		vec3 stain=texture(plank,p.xz*vec2(.326,.418)).rgb;
		vec3 timber=mix(vec3(.341,.153,.063),vec3(.492,.272,.099),.5+.5*sin(floor(p.z*3.1)*91.));
		vec3 floor_color=timber*stain;
		if(edge<.46){
			floor_color=texture(ashlar,p.xz*.392).rgb*vec3(.381,.349,.293);
		}else if(edge<.61){
			floor_color=vec3(.137,.064,.03);
		}else if(edge<.67){
			floor_color=vec3(.589,.362,.109)*stain;
		}
		// A subdued inlay around the shop's central bay.
		vec2 marks=abs(abs(p.xz)-half_span+1.037);
		float line=1.-smoothstep(.011,.037,min(marks.x,marks.y));
		if(edge>.77)floor_color*=1.-.491*line;
		ALBEDO=floor_color;
		EMISSION=floor_color*vec3(.181,.131,.12)*(.914+.54*night);
	}else{
		vec2 u=vec2(p.x+p.z,p.y);
		ALBEDO=texture(ashlar,u*.383).rgb*vec3(.201,.189,.178);
	}
	ROUGHNESS=.91;
	if(clay){ALBEDO=vec3(.441,.472,.527);EMISSION=vec3(0.);}
	if(flat_pass){EMISSION=ALBEDO;ALBEDO=vec3(0.);}
}
