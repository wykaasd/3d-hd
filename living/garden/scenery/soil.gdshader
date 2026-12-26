shader_type spatial;
#include "res://living/garden/scenery/relief.gdshaderinc"
varying vec3 p;
varying vec2 uv;
uniform float planted;
uniform float damp;
uniform float dug;

// The same grain scale and hash as the earth in the mountain trail.
float hash(vec2 v){
	vec3 a=fract(v.xyx*vec3(.1031,.103,.0973));
	a+=dot(a,a.yzx+33.33);
	return fract((a.x+a.y)*a.z);
}
float ink(vec2 v){
	vec2 i=floor(v), f=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
	uv=VERTEX.xz;
}
void fragment() {
	vec2 v=p.xz;
	float fine=1.-smoothstep(.014,.044,max(length(dFdx(v)),length(dFdy(v))));
	float grain=mix(.5,hash(floor(v*39.)),fine);
	float pebble=ink(v*14.);
	float lumps=ink(v*5.2);
	float broad=ink(v*.96);
	float turf=ink(v*vec2(4.5,12.0));
	float x=abs(uv.x)+.064*(pebble-.5)+.06*(lumps-.5);
	float z=abs(uv.y)+.064*(pebble-.5)+.06*(lumps-.5);
	float furrow=smoothstep(.55,.765,z);
	float join=smoothstep(.67,.803,x);
	float rake=sin(uv.y*24.2+1.22*lumps+.48*pebble);
	float dry=dug*(1.-smoothstep(.66,.78,max(x,z)));
	float soaked=damp*(1.-.74*smoothstep(.62,.79,max(x,z)+.087*(pebble-.43)));
	vec3 ochre=vec3(.61,.45,.28);
	vec3 loam=vec3(.532,.331,.195);
	vec3 earth=mix(ochre,loam,dry);
	earth*=.83+.25*broad+.126*turf+.072*(rake-.4)*dry;
	earth*=1.-.179*furrow-.144*join;
	earth+=vec3(1.,.85,.69)*(.144*(pebble-.5)+.133*(grain-.5)+.125*(lumps-.5));
	earth+=vec3(.085,.072,.046)*smoothstep(.73,.98,turf);
	earth=mix(earth,earth*vec3(.58,.64,.72)+vec3(.006,.024,.043),soaked);
	// Reflected flecks along the bottoms of the narrow, watered furrows.
	float film=smoothstep(.66,.91,ink(v*vec2(5.,25.)))*smoothstep(.0,.84,-rake);
	earth+=vec3(.29,.33,.405)*soaked*film;
	float contact=(1.-smoothstep(.12, .61+grain*.055,length(uv)))*planted;
	earth*=1.-.26*contact;
	ALBEDO=OUTPUT_IS_SRGB ? earth : pow(max(earth,vec3(.001)),vec3(2.2));
	float height=.013*pebble+.019*lumps+.007*turf+.006*rake*dry;
	NORMAL=from_height(VERTEX,NORMAL,height*(1.-.38*soaked));
	ROUGHNESS=.97-.29*soaked-.165*soaked*film;
	SPECULAR=.108+.14*soaked;
}
