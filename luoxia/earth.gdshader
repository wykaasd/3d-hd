shader_type spatial;
render_mode cull_disabled;
#include "res://qinghe_relief.gdshaderinc"
#include "res://luoxia/gate_path.gdshaderinc"
uniform int material_quality=1;
varying vec3 p;
varying vec3 slope;
uniform vec4 climate; // spring, summer, snow cover and night
uniform float wet=0.;
uniform sampler2D lithic : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D flags : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grass : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D grit : source_color, filter_nearest_mipmap, repeat_enable;
uniform sampler2D slab : source_color, filter_nearest_mipmap, repeat_enable;
uniform bool flat_pass=false;
uniform bool clay=false;
void vertex(){
	p=VERTEX;
	slope=NORMAL;
}
float field(vec2 v){
	vec2 i=floor(v),f=smoothstep(vec2(0.),vec2(1.),fract(v));
	return mix(mix(gate_hash(i),gate_hash(i+vec2(1.,0.)),f.x),mix(gate_hash(i+vec2(0.,1.)),gate_hash(i+1.),f.x),f.y);
}
void fragment(){
	vec3 q=floor(p*32.)/32.;
	vec2 v=q.xz;
	float pixel=max(length(dFdx(p)),length(dFdy(p)));
	float detail=1.-smoothstep(.027,.21,pixel);
	float height=smoothstep(8.,42.,p.y);
	float slope_age=1.-abs(slope.y);
	float damp=max(climate.x,climate.y);
	float broad=field(v*.31+vec2(.125,-.617));
	float stain=field(v*1.47);
	float granule=mix(.5,gate_hash(v*32.),detail);
	float chips=texture(slab,v*.332).g;
	float scatter=field(v*5.38);
	float patch=.42*broad+.32*stain+.15*scatter+.11*granule;
	// Sparse turf above the pass and damp moss around the first pond.
	vec3 blades=texture(grass,v*.23+vec2(stain,broad)*.088).rgb;
	vec3 sand=texture(grit,v*.29+vec2(.15,.136)*patch).rgb;
	vec3 cool=blades*mix(vec3(.388,.773,.696),vec3(.879,1.035,.714),patch);
	cool=mix(cool,cool*vec3(.68,1.17,1.32),damp);
	vec3 ochre=sand*vec3(.696,.622,.503)+vec3(.034,.019,.009)*stain;
	float drought=smoothstep(.42,.82,patch+.218*height-.297*damp);
	vec3 turf=mix(cool,ochre,.811*drought);
	// Break the stratum into ledges. World projection on the two vertical axes
	// avoids stretching at the wall above the cascade.
	float blend=abs(slope.x)/(abs(slope.x)+abs(slope.z)+.001);
	vec2 grain_plane=vec2(q.x+q.z,q.y);
	float cut=field(grain_plane*vec2(.27,.71));
	float crease=field(grain_plane*vec2(1.32,2.18));
	vec2 strat=vec2(.091*stain,.108*cut);
	vec3 a=texture(lithic,p.xy*vec2(.271,.372)+strat).rgb;
	vec3 b=texture(lithic,p.zy*vec2(.271,.372)+strat).rgb;
	float vein=abs(fract(q.y*.678+.27*cut+.036*crease+q.x*.069-q.z*.038+.18*broad)-.52);
	float fissure=(1.-smoothstep(.013,.059,vein))*smoothstep(.16,.68,crease);
	vec3 rock=mix(a,b,smoothstep(.15,.85,blend));
	rock*=mix(vec3(.113,.147,.187),vec3(.285,.279,.247),cut);
	rock*=.76+.33*crease+.16*broad-.241*fissure;
	float moss=smoothstep(.44,.85,stain+.243*crease-.538*slope_age);
	rock=mix(rock,vec3(.067,.105,.041)*chips,moss*.74);
	float cliff=smoothstep(.096,.366,slope_age+.156*(patch-.49));
	vec3 land=mix(turf,rock,cliff);
	// UV.x is the signed shoulder distance sampled by land.gd. Preserve the
	// original road width. Align displaced flags to their own centre so the
	// seam fails in whole stones near the verge.
	vec2 unit=vec2(.713,.364);
	vec2 pos=v/unit;
	float offset=.5*mod(floor(pos.y),2.);
	vec2 brick=floor(pos+vec2(offset,0.));
	float tone=gate_hash(brick+49.);
	vec2 within=(fract(pos+vec2(offset,0.))-.5)*unit;
	vec2 gradient=vec2(dFdx(UV.x),dFdy(UV.x));
	mat2 jac=mat2(dFdx(p.xz),dFdy(p.xz));
	float side=0.;
	if(abs(determinant(jac))>.000001)side=clamp(dot(gradient,inverse(jac)*within),-.55,.55);
	float course=UV.x-side*detail+.401*(tone-.5)+.077*(scatter-.49);
	float broken=1.-smoothstep(-.274,.218,course);
	vec3 relief=texture(flags,v/(unit*vec2(4.,8.))).rgb;
	float dirt=smoothstep(.048,.826,UV.y);
	float centre=1.-smoothstep(-.41,.244,UV.x+.557*(patch-.48));
	float road=mix(mix(broken,centre,.364),centre,dirt);
	vec3 slate=relief*mix(vec3(.169,.194,.231),vec3(.386,.346,.279),.78*patch+.22*tone);
	slate*=.663+.407*tone+.242*chips;
	float seam=1.-smoothstep(.181,.491,relief.g);
	slate=mix(slate,vec3(.062,.126,.042),seam*moss*.68);
	vec3 dust=sand*vec3(1.044,.873,.721)+vec3(.061,.043,.032)*chips;
	land=mix(land,mix(slate,dust,dirt),road);
	float dapple=broad;
	if(material_quality>0)dapple=field(p.xz*.217+vec2(.041*TIME,.0));
	land*=mix(vec3(.76,.822,.911),vec3(1.112,1.063,1.009),.59*dapple+.41*patch);
	float frost=smoothstep(.117,.684,climate.z-.643*road+.59*(patch-.5)+.067*(granule-.5));
	frost*=1.-smoothstep(.149,.643,slope_age-.166*patch);
	ALBEDO=mix(soften_pigment(land,.058)*(1.-.214*wet),vec3(.77,.835,.937)*(.79+.332*chips),frost);
	float bump=mix(.0057*chips,.036*rock.g+.015*crease,cliff);
	bump=mix(bump,.014*relief.r+.002*scatter,road*(1.-dirt));
	NORMAL=surface_relief(VERTEX,NORMAL,bump*detail*(1.-.762*frost),material_quality);
	SPECULAR=.083+.159*wet;
	ROUGHNESS=.93-.324*wet;
	gate_path(v,pixel,wet,climate.z,ALBEDO,ROUGHNESS,SPECULAR);
	if(clay)ALBEDO=vec3(.441,.472,.527);
	if(flat_pass){EMISSION=ALBEDO;ALBEDO=vec3(0.);}
}
