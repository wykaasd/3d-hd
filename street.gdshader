shader_type spatial;
#include "res://qinghe_relief.gdshaderinc"
uniform sampler2D coverage : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D shelter : filter_linear_mipmap, repeat_disable;
uniform sampler2D flags : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D weathering : filter_linear_mipmap_anisotropic, repeat_enable;
uniform float wet;
uniform float snow;
uniform float green;
uniform float night;
uniform vec3 canopy_cast;
varying vec2 place;
void vertex(){
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	vec2 map_uv=(place-vec2(75.,-74.))/vec2(200.,150.);
	float amount=texture(coverage,map_uv).r;
	vec3 light_map=texture(shelter,map_uv).rgb;
	float shade=light_map.r;
	vec3 earth=texture(weathering,place*.14).rgb;
	vec3 dust=texture(weathering,place*.411).rgb;
	vec3 broad=texture(weathering,place*.041+.3).rgb;
	vec2 lane=place+vec2(.11*broad.b,.065*broad.g);
	vec3 rock=texture(flags,lane/vec2(9.35,9.93)).rgb;
	float cracks=1.-smoothstep(.37,.71,rock.g);
	float moss=sin(place.x*.87+sin(place.y*.92))*sin(place.y*.7+sin(place.x*1.53));
	float chips=.73*dust.g+.27*dust.r;
	float waterline=smoothstep(.39,.77,earth.g+.17*(chips-.46));
	float track=smoothstep(.29,.91,amount+moss*.042+(chips-.5)*.19);
	float verge=smoothstep(.0,.35,amount)*(1.-smoothstep(.34,.94,amount));
	vec3 stone=mix(vec3(.319,.347,.37),vec3(.638,.586,.489),rock.b*.72+earth.g*.28);
	stone*=.36+.88*rock.g+.12*chips;
	stone=mix(stone,vec3(.237,.276,.148),.62*waterline*cracks);
	stone*=.89+.11*smoothstep(.74,.98,amount);
	float ring=length(place-vec2(182.,-10.));
	float width=min(.3,fwidth(ring));
	stone*=1.-.19*(1.-smoothstep(.032,.119+width,abs(ring-8.35)));
	stone+=.05*(1.-smoothstep(.058,.157+width,abs(ring-8.11)));
	vec3 meadow=mix(vec3(.184,.254,.145),vec3(.473,.466,.22),.18+.53*earth.g+.15*moss+.24*chips);
	meadow*=.66+.44*earth.g+.19*chips;
	meadow*=mix(vec3(1.),vec3(.66,1.15,.92),green);
	meadow=mix(meadow,vec3(.4,.322,.234)+.16*chips,.56*verge);
	stone=mix(meadow,stone,track);
	// Soft contact light and broad, moving cloud cover rather than noisy speckling.
	float dapples=texture(weathering,place*.047+vec2(TIME*.0019,.0)).g;
	float sunlight=smoothstep(.18,.72,dapples*.48+earth.g*.31+chips*.21);
	stone*=mix(vec3(.90,.935,.98),vec3(1.093,1.038,.99),sunlight);
	stone*=1.-shade*vec3(.76,.729,.65);
	vec2 crown_uv=map_uv-(canopy_cast.xy+(earth.gb-.5)*1.3)/vec2(200.,150.);
	float canopy=texture(shelter,crown_uv).g;
	float wind=sin(TIME*.68+place.x+place.y*.38);
	float leaves=texture(weathering,place*.69+vec2(.021*wind,.0)).g;
	float dappling=smoothstep(.24,.61,.74*leaves+.24*dust.b);
	stone*=1.-smoothstep(.05,.86,canopy)*(.33+.67*dappling)*canopy_cast.z*vec3(.405,.349,.251);
	float pool=wet*smoothstep(.52,.73,earth.g*.68+chips*.2+sunlight*.12)*track;
	stone*=1.-.27*wet;
	stone=mix(stone,vec3(.35,.477,.533)+.19*chips,pool*.77);
	float cover=snow*clamp(.82+(earth.g-.3)*1.4+chips*.19-.38*track,.12,1.);
	ALBEDO=mix(stone,vec3(.74,.79,.90)+chips*.05,cover);
	EMISSION=ALBEDO*night*light_map.b*vec3(.73,.367,.13)*(1.+wet*.48);
	float bump=mix(.014*chips,.029*rock.r,track)*(1.-.8*cover)*(1.-pool);
	NORMAL=from_height(VERTEX,NORMAL,bump);
	ROUGHNESS=.95-.7*pool;
	SPECULAR=.075+.37*pool;
}
