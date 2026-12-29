shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
#include "res://flow_noise.gdshaderinc"
uniform sampler2D reflection:filter_linear,repeat_disable;
uniform bool mirrored=false;
uniform float aspect=1.;
uniform vec4 climate;
varying vec2 p;
void vertex() {
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment() {
	float t=TIME*(1.-.86*climate.x);
	vec2 tile=floor(p*50.)*.02;
	float weed=noise(tile*.69+vec2(.03*t,.015*t));
	float crest=noise(tile*vec2(2.38,9.2)+vec2(.35*t,weed-t*.6))-.5;
	float curl=sin(length(p-vec2(56.63,8.6))*13.-t*3.05);
	float r=crest*.58+weed-.53+.053*curl;
	vec3 water=mix(vec3(.031,.294,.297),vec3(.247,.573,.478),weed);
	water+=r*vec3(.036,.112,.101);
	if (mirrored) {
		vec2 uv=vec2((SCREEN_UV.x-.5)*aspect+.5,1.-SCREEN_UV.y)+vec2(r*.014,crest*.034);
		vec3 bank=texture(reflection,uv).rgb;
		float edge=1.-smoothstep(.449,.497,max(abs(uv.x-.5),abs(uv.y-.5)));
		water=mix(water,bank*vec3(.92,.98,.96),.346*edge);
	}
	float sheen=smoothstep(.29,.47,crest+.12*weed+.025*curl);
	water+=vec3(.36,.435,.31)*sheen;
	ALBEDO=mix(water,vec3(.625,.792,.836),climate.x*.81);
	ROUGHNESS=.52;
	SPECULAR=.25;
	EMISSION=water*vec3(.18,.22,.21)*(1.-climate.z*.35)+vec3(.067,.099,.087)*sheen;
}
