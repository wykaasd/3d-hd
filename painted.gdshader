shader_type spatial;
render_mode cull_disabled;
#include "res://sight.gdshaderinc"
uniform vec3 sight_focus;
uniform float sight_amount=0.;
uniform float sight_near=0.;
uniform float night;
uniform bool town_palette;
uniform vec3 tile_glaze = vec3(1.);
uniform bool lit_windows;
uniform bool lit_lamps;
uniform float lighting_offset;
uniform float snow;
varying float up;
varying vec3 spot;
varying vec3 pigment;
void vertex(){
	up=abs((MODEL_MATRIX*vec4(NORMAL,0.)).y);
	spot=VERTEX;
	pigment=COLOR.rgb;
}
float grain(vec3 point){
	vec3 seed=fract(point*.1031);
	seed+=dot(seed,seed.yxz+33.33);
	return fract((seed.x+seed.y)*seed.z);
}
void fragment(){
	if (!IN_SHADOW_PASS && sight_amount>0.) {
		float mask=sight_mask(VERTEX,(VIEW_MATRIX*vec4(sight_focus,1.)).xyz);
		if (sight_noise(FRAGCOORD.xy)<max(mask,sight_near)*sight_amount) discard;
	}
	vec3 base=pigment;
	float dirt=grain(floor(spot*31.));
	float fibre=grain(floor(spot*vec3(24.,3.,22.)));
	float wood=smoothstep(.04,.17,base.r-base.b);
	float streak=sin(spot.y*64.+sin(spot.x*4.3+spot.z*3.)*1.35);
	float wear=.84+dirt*.23+wood*(.12*fibre+.035*streak);
	float tint=.82+.18*smoothstep(.0,1.3,spot.y);
	ALBEDO=mix(base,vec3(dot(base,vec3(.31,.56,.13))),.13)*wear*tint;
	// The quarter meshes carry linear vertex paint; the compatibility renderer
	// expects display colours. Lift dark lacquers without washing out plaster.
	if (town_palette) {
		if(OUTPUT_IS_SRGB) ALBEDO=mix(ALBEDO,pow(max(ALBEDO,vec3(0.)),vec3(.4545)),.71);
		float roof=(1.-smoothstep(.084,.19,base.r))*smoothstep(.001,.029,base.b-base.r);
		ALBEDO*=mix(vec3(1.),tile_glaze,roof);
		ALBEDO+=roof*vec3(.031,.043,.046)*(.68+dirt*.32);
	}
	float paper=lit_windows?smoothstep(.72,.86,base.r)*smoothstep(.23,.42,base.g)*(1.-smoothstep(.64,.81,base.b)):0.;
	float window=paper*smoothstep(.58,1.,spot.y);
	float lamp=lit_lamps?smoothstep(.56,.78,base.r)*(1.-smoothstep(.15,.28,base.g))*smoothstep(.68,1.5,spot.y):0.;
	float lanterns=smoothstep(lighting_offset,lighting_offset+.62,night);
	EMISSION=paper*base*vec3(.19,.15,.08)+lanterns*(window*vec3(.9,.41,.085)+lamp*vec3(1.,.31,.038));
	ALBEDO=mix(ALBEDO,vec3(.85,.91,1.),snow*smoothstep(.56,.92,up)*smoothstep(2.1,3.35,spot.y)*(.8+.2*dirt));
	ROUGHNESS=.89;
	SPECULAR=.18;
}
