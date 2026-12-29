shader_type spatial;
#include "res://qinghe_relief.gdshaderinc"
#include "res://luoxia/gate_path.gdshaderinc"
uniform int material_quality = 1;
uniform sampler2D coverage : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D shelter : filter_linear_mipmap, repeat_disable;
uniform sampler2D paving : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D meadow_map : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D slab : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool flat_pass=false;
uniform bool clay=false;
uniform sampler2D weathering : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float wet;
uniform float snow;
uniform float green;
uniform float night;
uniform vec3 canopy_cast;
varying vec2 place;
float brick_hash(vec2 p){
	vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v+=dot(v,v.yxz+23.89);
	return fract((v.x+v.y)*v.z);
}
void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 map_uv=(place-vec2(75.,-74.))/vec2(200.,150.);
	float amount=texture(coverage,map_uv).r;
	vec3 light_map=texture(shelter,map_uv).rgb;
	float shade=light_map.r;
	vec3 earth=texture(weathering,place*.14).rgb;
	vec3 dust=.5+.72*(earth.brg-.5);
	vec3 broad=earth;
	if(material_quality>0){
		dust=texture(weathering,place*.411).rgb;
		broad=texture(weathering,place*.041+.3).rgb;
	}
	// Laid in alternating half courses. The cut at each verge must follow
	// the boundary of individual flags, even where the road forks.
	vec2 p=floor(place*32.+.5)/32.;
	vec2 lane=p+.092*(broad.gb-.5);
	vec2 unit=vec2(.6875,.34375);
	vec2 cell=lane/unit;
	float offset=mod(floor(cell.y),2.)*.5;
	vec2 brick=floor(cell+vec2(offset,0.));
	float tone=brick_hash(brick+.054);
	float wear=brick_hash(brick+87.);
	vec2 center=(brick+vec2(.5-offset,.5))*unit;
	float course=textureLod(coverage,(center-vec2(75.,-74.))/vec2(200.,150.),0.).r;
	float chips=.73*dust.g+.27*dust.r;
	float grain=brick_hash(p*32.);
	float track=smoothstep(.37,.57,amount*.43+course*.57+(wear-.5)*.41+(chips-.5)*.17);
	track=mix(track,smoothstep(.36,.77,amount),smoothstep(.05,.19,fwidth(place.x)+fwidth(place.y)));
	float verge=smoothstep(.0,.35,amount)*(1.-smoothstep(.34,.91,amount));
	vec3 rock=texture(paving,lane/(unit*vec2(4.,8.))).rgb;
	float cracks=1.-smoothstep(.22,.67,rock.g);
	float moss=smoothstep(.43,.7,earth.r-.14*tone+.16*chips);
	vec3 chalk=texture(slab,p*.46).rgb;
	vec3 granite=rock*mix(vec3(.189,.229,.277),vec3(.378,.331,.257),smoothstep(.18,.77,earth.g*.67+.33*tone));
	granite*=.55+.384*tone+.214*chips+.176*chalk.g;
	vec3 stone=mix(granite,vec3(.059,.105,.039),.61*moss*cracks);
	stone*=.84+.16*smoothstep(.63,.97,amount);
	float ring=length(place-vec2(182.,-10.));
	float width=min(.3,fwidth(ring));
	stone*=1.-.39*(1.-smoothstep(.032,.119+width,abs(ring-8.35)));
	stone+=.08*(1.-smoothstep(.058,.157+width,abs(ring-8.11)));
	vec2 patch_uv=p*.24+.187*(earth.bg-.5);
	vec3 meadow=texture(meadow_map,patch_uv).rgb;
	meadow*=mix(vec3(.409,.752,.706),vec3(.719,.834,.663),smoothstep(.223,.727,earth.g*.49+chips*.51));
	meadow*=mix(vec3(1.),vec3(.64,1.11,1.04),green);
	meadow=mix(meadow,vec3(.29,.215,.139)*chalk+.049*chips,.716*verge);
	stone=mix(meadow,stone,track);
	stone*=.949+.101*grain;
	// Soft contact light and broad, moving cloud cover rather than noisy speckling.
	float dapples;
	if(material_quality>0) dapples=texture(weathering,place*.047+vec2(TIME*.0019,.0)).g;
	else dapples=.50+.108*sin(dot(place,vec2(.173,.119))+TIME*.062);
	float sunlight=smoothstep(.18,.72,dapples*.48+earth.g*.31+chips*.21);
	stone*=mix(vec3(.90,.935,.98),vec3(1.093,1.038,.99),sunlight);
	stone*=1.-shade*vec3(.76,.729,.65);
	vec2 crown_uv=map_uv-(canopy_cast.xy+(earth.gb-.5)*1.3)/vec2(200.,150.);
	float canopy=texture(shelter,crown_uv).g;
	float leaves=dust.g;
	if(material_quality==2){
		float wind=sin(TIME*.68+place.x+place.y*.38);
		leaves=texture(weathering,place*.69+vec2(.021*wind,.0)).g;
	}
	float dappling=smoothstep(.24,.61,.74*leaves+.24*dust.b);
	stone*=1.-smoothstep(.05,.86,canopy)*(.33+.67*dappling)*canopy_cast.z*vec3(.405,.349,.251);
	float pool=wet*smoothstep(.52,.73,earth.g*.68+chips*.2+sunlight*.12)*track;
	stone*=1.-.27*wet;
	stone=mix(stone,vec3(.097,.151,.201)+.092*chips,pool*.69);
	float snow_track=track*smoothstep(.35,.85,amount);
	float cover=smoothstep(.025,.637,snow-.778*snow_track+snow*(.36*(earth.g-.46)+.41*(chips-.51)+.09*(grain-.5)+.277*(wear-.45)));
	ALBEDO=mix(soften_pigment(stone,.052),vec3(.74,.79,.90)+chips*.05,cover);
	EMISSION=ALBEDO*night*light_map.b*vec3(.73,.367,.13)*(1.+wet*.48);
	float bump=mix(.008*chips,.012*rock.r,track)*(1.-.8*cover)*(1.-pool);
	NORMAL=surface_relief(VERTEX,NORMAL,bump,material_quality);
	ROUGHNESS=.95-.595*pool;
	SPECULAR=.075+.303*pool;
	gate_path(place,max(length(dFdx(place)),length(dFdy(place))),wet,snow,ALBEDO,ROUGHNESS,SPECULAR);
	if(clay){ALBEDO=vec3(.441,.472,.527);EMISSION=vec3(0.);NORMAL=normalize(NORMAL);}
	if(flat_pass){EMISSION=ALBEDO;ALBEDO=vec3(0.);}
}
