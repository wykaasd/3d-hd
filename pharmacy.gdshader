shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
uniform float removal=0.;
uniform float night;
uniform bool forge=false;
varying vec3 local;
varying vec3 pigment;
void vertex(){
	local=VERTEX;
	pigment=COLOR.rgb;
	if(forge && distance(pigment,vec3(1.,.071,.001))<.04 && VERTEX.y>.93){
		float wave=TIME*5.+VERTEX.x*10.;
		VERTEX.x+=.073*sin(wave);
		VERTEX.y+=.099*cos(wave*1.17);
	}
}
float noise_at(vec3 spot){
	vec3 seed=fract(spot*.1031);
	seed+=dot(seed,seed.yxz+33.33);
	return fract((seed.x+seed.y)*seed.z);
}
void fragment(){
	if(!IN_SHADOW_PASS && removal>0. && sight_noise(FRAGCOORD.xy)<removal)discard;
	vec3 base=pow(max(pigment,vec3(.001)),vec3(.76));
	float grain=noise_at(floor(local*56.));
	float fleck=noise_at(floor(local*vec3(6.,23.,26.)));
	float vein=sin(local.z*61.+3.*sin(local.x*2.6+local.z*2.)+local.y*39.);
	float wood=smoothstep(.04,.24,base.r-base.b);
	float fiber=.88+.105*grain+.072*fleck+.043*wood*vein;
	float pane=1.-smoothstep(.003,.039,distance(pigment,vec3(1.,.66,.204)));
	ALBEDO=base*fiber;
	EMISSION=base*.059+pane*mix(vec3(1.,.59,.21),vec3(.66,.29,.07),night);
	if(local.y<.055){
		float stripe=local.x+.61*local.z;
		float glow=(1.-smoothstep(.47,1.91,abs(stripe+2.45)))*smoothstep(-3.,1.,local.z);
		glow*=.21+.79*smoothstep(.03,.105,abs(fract(stripe*2.4)-.5));
		EMISSION+=glow*vec3(.38,.25,.085)*(1.-night);
	}
	if(forge){
		float heat=1.-smoothstep(.008,.055,distance(pigment,vec3(1.,.071,.001)));
		EMISSION+=heat*vec3(2.,.46,.027)*(1.15+.45*sin(TIME*7.+local.x*12.+local.y*4.));
		EMISSION+=base*vec3(.078,.122,.172);
		EMISSION+=vec3(.99,.53,.052)*(1.-smoothstep(.01,.06,distance(pigment,vec3(1.,.43,.006))));
	}
	ROUGHNESS=.89;
	SPECULAR=.15;
}
