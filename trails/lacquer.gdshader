shader_type spatial;
render_mode cull_disabled, diffuse_lambert;
#include "res://sight.gdshaderinc"
#include "res://flow_noise.gdshaderinc"

uniform sampler2D fibres: filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D lithic: filter_linear_mipmap_anisotropic,repeat_enable;
uniform vec4 climate;
uniform vec3 focus;
uniform bool cutaway;
uniform float breeze;
varying vec3 pos;
varying float up;
varying float craft;
varying vec3 dye;

void vertex() {
	craft = UV2.x;
	pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
	up = max(0.,(MODEL_MATRIX*vec4(NORMAL,0.)).y);
	// glTF imports vertex pigment in linear space. Compatibility's
	// lighting path expects display-space colours.
	dye = OUTPUT_IS_SRGB ? pow(max(COLOR.rgb,vec3(0.)),vec3(1./2.2)) : COLOR.rgb;
	if (abs(craft-6.)<.1) {
		float reed = smoothstep(.18,.95,pos.y);
		VERTEX.x+=reed*breeze*(.03*sin(TIME*2.2+pos.x*3.)+.012*sin(pos.z*2.9+TIME*2.88));
	}
}

void fragment() {
	// Preserve the deck underfoot. Posts and hanging paper can open a small
	// feathered gap between a rotating camera and the player's shoulders.
	if (!IN_SHADOW_PASS && cutaway && pos.y>focus.y-.85) {
		vec3 aim=(VIEW_MATRIX*vec4(focus,1.)).xyz;
		vec2 offset=VERTEX.xy*aim.z/min(-.01,VERTEX.z)-aim.xy;
		float front=smoothstep(.15,.83,VERTEX.z-aim.z);
		float gap=front*(1.-smoothstep(.56,1.16,length(offset*vec2(1.48,.86))));
		if (sight_noise(FRAGCOORD.xy)<gap) discard;
	}
	vec3 base=dye;
	float foot=max(length(dFdx(pos)),length(dFdy(pos)));
	float fine=1.-smoothstep(.012,.07,foot);
	float dust=(hash12(floor(pos.xz*38.)+floor(pos.y*38.)*2.57)-.5)*fine;
	float wear=texture(fibres,UV*vec2(.68,1.21)).r;
	ROUGHNESS=.84;
	SPECULAR=.18;
	if (craft<.5) {
		base*=.763+.42*wear+.127*dust;
		// Cool waterline on the submerged piles.
		base=mix(base,vec3(.101,.157,.126),.49*(1.-smoothstep(-.34,.11,pos.y)));
	} else if (craft<2.5) {
		float block=texture(lithic,pos.xz*.135+pos.y*.027).g;
		float scuff=noise(floor(pos.xz*25.)*.093);
		base*=.698+.31*block+.23*scuff+dust*.16;
	} else if (craft<3.5) {
		base*=.97+.105*dust;
		ROUGHNESS=.45;
		SPECULAR=.41;
	} else if (craft<4.5) {
		float core=pow(abs(dot(NORMAL,VIEW)),1.8);
		EMISSION=mix(vec3(.98,.104,.012),vec3(1.44,.74,.225),core)*(.13+1.09*climate.z);
	} else if (craft<5.5) {
		base*=.935+.09*wear+.087*dust;
		EMISSION=base*.14;
	} else if (craft<7.5) {
		if (craft>6.5) {
			base*=.78+.28*noise(pos.xz*1.04)+.13*noise(pos.xz*8.6)+dust*.16;
		}
		base=mix(base,base*vec3(.85,1.27,1.15),climate.w);
		base=mix(base,vec3(.43,.45,.27),climate.x*.6);
		EMISSION=base*.12;
	} else {
		EMISSION=base*.195;
	}
	base*=1.-.13*climate.y;
	ROUGHNESS-=up*.31*climate.y;
	float snow=climate.x*smoothstep(.58,.98,up)*(.87+.19*dust);
	ALBEDO=mix(base,vec3(.842,.903,.972),snow);
}
