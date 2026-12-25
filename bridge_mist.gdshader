shader_type canvas_item;
render_mode unshaded;
uniform float age;
uniform float veil;
uniform vec3 light_tint : source_color;

float hash_at(vec2 cell){
	vec3 seed=fract(cell.xyx*vec3(.1031,.11369,.13787));
	seed+=dot(seed,seed.yzx+19.19);
	return fract((seed.x+seed.y)*seed.z);
}
float cloud_noise(vec2 place){
	vec2 base=floor(place);
	vec2 blend=smoothstep(vec2(0.),vec2(1.),fract(place));
	return mix(mix(hash_at(base),hash_at(base+vec2(1.,0.)),blend.x),
		mix(hash_at(base+vec2(0.,1.)),hash_at(base+vec2(1.)),blend.x),blend.y);
}
float mist(vec2 place){
	float value=0.;
	float strength=.51;
	for(int layer=0;layer<5;layer++){
		value+=strength*cloud_noise(place);
		place=mat2(vec2(1.71,1.16),vec2(-1.16,1.71))*place+5.;
		strength*=.5;
	}
	return value;
}
void fragment(){
	vec2 uv=UV;
	float folds=mist(uv*vec2(5.,13.)+vec2(age*.21,2.));
	float wisps=mist(uv*vec2(3.,23.)-vec2(age*.29,folds));
	float bank=uv.y+.26*(folds-.5)+.16*(wisps-.5);
	float cover=smoothstep(.60,.90,bank+.82*veil);
	float strand=smoothstep(.46,.74,wisps)*smoothstep(.36,.71,uv.y);
	float opacity=clamp(.038+cover*.94+strand*.38+smoothstep(.68,1.,veil),0.,1.);
	vec3 shade=mix(vec3(.55,.62,.67),vec3(1.,.904,.736),.24+folds*.61+wisps*.24);
	COLOR=vec4(shade*light_tint,opacity);
}
