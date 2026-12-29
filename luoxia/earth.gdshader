shader_type spatial;
render_mode cull_disabled;
#include "res://qinghe_relief.gdshaderinc"
#include "res://luoxia/gate_path.gdshaderinc"
uniform int material_quality = 1;
varying vec3 p;
varying float steep;
varying vec3 slope_normal;
uniform vec4 climate;
uniform float wet;
uniform sampler2D lithic : source_color, filter_linear_mipmap, repeat_enable;

float hash(vec2 v){
	vec3 a=fract(v.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float noise2(vec2 v){
	vec2 i=floor(v), f=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex(){
	p=VERTEX;
	steep=1.-NORMAL.y;
	slope_normal=NORMAL;
}
void fragment(){
	vec2 v=p.xz;
	float pixel=max(length(dFdx(p)),length(dFdy(p)));
	float detail=1.-smoothstep(.015,.082,pixel);
	// Keep the same low-frequency field on all settings. It also defines
	// the edge of the paths and the transition from turf to steep rock.
	float field=noise2(v*.76);
	float grain=.5;
	float grit=.5;
	float scatter=.5;
	if(material_quality>0){
		grain=mix(.5,hash(floor(v*25.)),1.-smoothstep(.014,.043,pixel));
		grit=mix(.5,hash(floor(v*9.)),detail);
		scatter=noise2(v*4.1);
	}
	float patch=field+.27*scatter+.13*grain;
	float autumn=smoothstep(8.,44.,p.y);
	vec3 turf=mix(vec3(.33,.38,.19),vec3(.54,.36,.17),.19+autumn*.71);
	turf=mix(turf,vec3(.36,.51,.21),max(climate.x,climate.y)*.85);
	turf=mix(turf*.67,turf*1.37,patch*.76);
	turf+=.009+.046*(grain-.5)+.047*(grit-.5);
	float shade=noise2(v*.3+vec2(.02*TIME,.0));
	float mottled=.6*shade+.4*field;
	if(material_quality>0) mottled=.6*shade+.4*noise2(v*1.3);
	// Break up the strata and project into the two vertical planes. UVs on
	// a horizontal plane alone would stretch into stripes on a sheer wall.
	vec2 offset=vec2(noise2((p.xy+p.zy)*.44),field);
	vec3 rock;
	if(material_quality==0){
		// A single oblique projection has no abrupt axis switch at corners.
		vec2 diagonal=vec2(.113*p.x+.092*p.z,.106*p.y+.027*(p.z-p.x));
		rock=texture(lithic,diagonal+.078*offset).rgb;
	}else{
		offset.y=noise2((p.zy-p.xy*.43)*.49);
		vec3 a=texture(lithic,p.xy*vec2(.136,.113)+.126*offset).rgb;
		vec3 b=texture(lithic,p.zy*vec2(.123,.093)+.126*offset).rgb;
		float side=abs(slope_normal.x)/(abs(slope_normal.x)+abs(slope_normal.z)+.001);
		rock=mix(a,b,smoothstep(.24,.76,side));
	}
	rock*=vec3(.68,.71,.72);
	rock=mix(rock,vec3(.38,.398,.32),.29*offset.x);
	rock*=.865+.31*offset.y;
	if(material_quality==2) rock*=1.+.021*detail*(hash(floor((p.xy+p.zy)*19.))-.5);
	float cliff=smoothstep(.09,.41,steep+.18*(patch-.67));
	turf=mix(turf,rock,cliff);
	// Weathered stone flags, broken by moss at the joints.
	vec2 cell=v*vec2(.91,1.74)+.039*scatter;
	cell.x+=hash(vec2(floor(cell.y),.5))*1.87;
	vec2 edge=.5-abs(fract(cell)-.5);
	float joint=min(edge.x,edge.y*.55);
	float flags=1.-smoothstep(.115,.402,pixel);
	float tone=.41*patch+.49*mix(.5,hash(floor(cell)),flags);
	vec3 stone=mix(vec3(.378,.382,.38),vec3(.69,.63,.51),tone);
	stone+=.047+.024*(grain-.5)+.027*(grit-.5);
	float inset=smoothstep(.0,.032+.4*pixel,joint+.018*grain);
	stone*=1.-.31*(1.-inset)*(.22*flags+.78*detail);
	stone+=.052*(1.-smoothstep(.009,.024,abs(edge.y-.055)))*(1.-smoothstep(.012,.04,pixel));
	float moss=mix(.18,1.-smoothstep(.0,.067,joint),flags);
	stone=mix(stone,vec3(.29,.34,.16),.59*smoothstep(.42,.94,patch)*moss);
	vec3 dust=vec3(.59,.45,.28)*(.62+.37*patch+.22*grain);
	float path=1.-smoothstep(-.29,.21,UV.x+(.33+.42*UV.y)*(patch-.69));
	vec3 land=mix(turf,mix(stone,dust,UV.y),path);
	ALBEDO=soften_pigment(land,.061)*mix(.735,1.025,smoothstep(.17,.63,mottled));
	float frost=climate.z*(1.-smoothstep(.07,.48,steep))*(.84-.42*path+.13*grain);
	ALBEDO=mix(ALBEDO*(1.-.16*wet),vec3(.83,.89,.96),frost);
	float relief=mix(.006*patch,.062*rock.g,cliff);
	relief=mix(relief,.012*inset+.004*patch,path*(1.-UV.y));
	NORMAL=surface_relief(VERTEX,NORMAL,relief*detail*(1.-.8*frost),material_quality);
	SPECULAR=.14+.13*wet;
	ROUGHNESS=.92-.31*wet;
	gate_path(v,pixel,wet,climate.z,ALBEDO,ROUGHNESS,SPECULAR);
}
