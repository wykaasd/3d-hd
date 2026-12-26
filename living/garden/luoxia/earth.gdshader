shader_type spatial;
render_mode cull_disabled;
#include "res://living/garden/scenery/relief.gdshaderinc"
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
	float fine=1.-smoothstep(.012,.036,pixel);
	float detail=1.-smoothstep(.03,.093,pixel);
	float grain=mix(.5,hash(floor(v*39.)),fine);
	float patch=noise2(v*.76)+.27*noise2(v*4.1)+.13*grain;
	float autumn=smoothstep(8.,44.,p.y);
	vec3 turf=mix(vec3(.33,.38,.19),vec3(.54,.36,.17),.19+autumn*.71);
	turf=mix(turf,vec3(.36,.51,.21),max(climate.x,climate.y)*.85);
	turf=mix(turf*.67,turf*1.37,patch*.76);
	turf+=.112*(grain-.4)+.09*detail*(hash(floor(v*9.))-.5);
	float mottled=noise2(v*.3+vec2(.02*TIME,.0))*.6+noise2(v*1.3)*.4;
	// Break up the strata and project into the two vertical planes. UVs on
	// a horizontal plane alone would stretch into stripes on a sheer wall.
	vec2 offset=vec2(noise2((p.xy+p.zy)*.44),noise2((p.zy-p.xy*.43)*.49));
	vec3 a=texture(lithic,p.xy*vec2(.136,.113)+.16*offset).rgb;
	vec3 b=texture(lithic,p.zy*vec2(.123,.093)+.16*offset).rgb;
	float side=abs(slope_normal.x)/(abs(slope_normal.x)+abs(slope_normal.z)+.001);
	vec3 rock=mix(a,b,smoothstep(.24,.76,side))*vec3(.68,.71,.72);
	rock=mix(rock,vec3(.38,.398,.32),.29*offset.x);
	rock*=.77+.42*offset.y+.073*mix(.5,hash(floor((p.xy+p.zy)*24.)),fine);
	turf=mix(turf,rock,smoothstep(.09,.41,steep+.18*(patch-.67)));
	// Weathered stone flags, broken by moss at the joints.
	vec2 cell=v*vec2(.91,1.74)+.039*noise2(v*5.);
	cell.x+=hash(vec2(floor(cell.y),.5))*1.87;
	vec2 edge=.5-abs(fract(cell)-.5);
	float joint=min(edge.x,edge.y*.55);
	float flags=1.-smoothstep(.115,.402,pixel);
	float tone=.41*patch+.49*mix(.5,hash(floor(cell)),flags);
	vec3 stone=mix(vec3(.378,.382,.38),vec3(.69,.63,.51),tone);
	stone+=.057*grain+.047*mix(.5,hash(floor(v*13.)),detail);
	float inset=smoothstep(.0,.032+.4*pixel,joint+.018*grain);
	stone*=1.-.35*(1.-inset)*(.22*flags+.78*detail);
	stone+=.093*(1.-smoothstep(.009,.024,abs(edge.y-.055)))*fine;
	float moss=mix(.18,1.-smoothstep(.0,.067,joint),flags);
	stone=mix(stone,vec3(.29,.34,.16),.59*smoothstep(.42,.94,patch)*moss);
	vec3 dust=vec3(.59,.45,.28)*(.62+.37*patch+.22*grain);
	float path=1.-smoothstep(-.29,.21,UV.x+(.33+.42*UV.y)*(patch-.69));
	ALBEDO=mix(turf,mix(stone,dust,UV.y),path)*mix(.7,1.04,smoothstep(.17,.63,mottled));
	float frost=climate.z*(1.-smoothstep(.07,.48,steep))*(.84-.42*path+.13*grain);
	ALBEDO=mix(ALBEDO*(1.-.16*wet),vec3(.83,.89,.96),frost);
	float height=.014*patch+.008*fine*grain+.015*inset*detail*path*(1.-UV.y);
	NORMAL=from_height(VERTEX,NORMAL,height*(.32+.68*fine));
	SPECULAR=.14+.17*wet;
	ROUGHNESS=.92-.34*wet;
}
