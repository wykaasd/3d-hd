shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "res://sight.gdshaderinc"

uniform sampler2D grain:source_color,filter_nearest_mipmap,repeat_enable;
uniform vec4 season; // snow, wet, dark, leaf
uniform vec3 focus;
uniform vec2 sun;
uniform float power=1.;
uniform float removal=0.;
uniform int surface=0; // 1 tile, 2 lamp, 3 lattice, 4 bronze, 5 stone, 6 silk, 7 plaster
uniform bool indoors=false;
uniform bool skyline=false;
uniform bool soften=false;
uniform bool flat_pass=false;
varying vec3 position_m;
varying float up;
void vertex(){
	position_m=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	up=normalize(MODEL_NORMAL_MATRIX*NORMAL).y;
}
float dice(vec2 i){
	vec3 h=fract(i.xyx*vec3(.1031,.11369,.13787));
	h+=dot(h,h.yzx+19.19);
	return fract((h.x+h.y)*h.z);
}
float cloud(vec2 p){
	vec2 o=floor(p),a=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(dice(o),dice(o+vec2(1,0)),a.x),mix(dice(o+vec2(0,1)),dice(o+1.),a.x),a.y);
}
void fragment(){
	float fade=removal;
	if(soften&&!IN_SHADOW_PASS){
		vec3 target=(VIEW_MATRIX*vec4(focus,1.)).xyz;
		vec2 separation=VERTEX.xy*(-target.z)/max(.01,-VERTEX.z)-target.xy;
		float distance_mask=1.-smoothstep(.612,1.131,length(separation*vec2(1.087,.861)));
		fade=max(fade,sight_mask(VERTEX,target)*distance_mask*smoothstep(-.762,-.275,position_m.y-focus.y));
	}
	if(fade>.001&&sight_noise(FRAGCOORD.xy)<fade)discard;
	vec3 ink=texture(grain,UV).rgb;
	vec3 base=ink*COLOR.rgb;
	vec3 p=floor(position_m*32.)/32.;
	float age=cloud(p.xz*1.26+p.y*.63);
	float erosion=cloud(p.xz*5.25+p.y*1.93);
	float grain2=dice(p.xz*32.+p.y*12.);
	float sky=smoothstep(.1,.87,up);
	float dark=season.z;
	float grain_mask=(age*.56+erosion*.28+grain2*.16);
	base*=.926+.115*age+.041*erosion;
	if(surface==1){
		base*=vec3(.957,.944,1.224)*(.773+.408*grain_mask);
		base=mix(base,base*vec3(1.28,1.34,.82),smoothstep(.64,.787,grain_mask)*.58);
	}else if(surface==4){
		base*=vec3(.96,.93,.91)*(.93+.14*grain2);
	}else if(surface==5){
		vec3 damp=vec3(.48,.66,.58);
		base*=mix(damp,vec3(1.),smoothstep(-.38,.32,p.y+.14*grain_mask));
	}else if(surface==7){
		base*=.755+.24*smoothstep(.2,1.32,p.y+.4*grain_mask);
	}
	float snow=0.;
	if(!indoors){
		if(surface!=2&&surface!=3){
			snow=smoothstep(.04,.42,season.x-.49*grain_mask)*smoothstep(.17,.68,up);
			vec3 frost=vec3(.758,.823,.939)*(.664+.416*grain_mask);
			if(surface==1)frost*=.812+.235*smoothstep(.045,.321,ink.r+.052*grain_mask);
			base=mix(base,frost,snow);
			base*=1.-season.y*(.09+.109*grain_mask);
		}
	}
	vec3 light=vec3(0.);
	if(surface==2){
		// The translucent body and surrounding pool use different radiance.
		float edge=pow(clamp(abs(dot(VIEW,NORMAL)),0.,1.),1.62);
		light=mix(base,base*vec3(1.54,2.59,3.63),edge)*(.76+power*.82+dark*1.42);
		light+=vec3(1.,.523,.164)*edge*(.19+.67*power);
	}else if(surface==3){
		light=base*(.023+dark*.62)*(.51+.74*age)*vec3(1.,.67,.492);
	}else if(surface==4){
		light=base*(.107+.102*sky);
	}else{
		light=base*vec3(.074,.086,.134)*(1.-dark*.51);
	}
	ALBEDO=base;
	// Aerial perspective is still needed in the overhead map. The low
	// shelves are buried in cloud and the peaks catch more daylight.
	if(skyline) {
		// Broken cleavage and separate cap deposits. Sample the same stone
		// at the scale of a hill and again as metre-scale rubble.
		vec3 q=floor(p*3.2)*.3125;
		float rise=smoothstep(3.,48.,p.y);
		vec2 bedding=vec2(dot(q.xz,vec2(.83,.62)),q.y+.173*q.x-.091*q.z);
		float seam=cloud(q.xz*.057+q.y*.0072);
		float talus=cloud(bedding*vec2(.167,.65));
		float chips=dice(floor(bedding*1.12));
		float ledge=fract(bedding.y*.346+seam*.52+talus*.148);
		float crest=1.-smoothstep(.032,.152,ledge);
		float line=smoothstep(.891,.949,ledge);
		float apron=smoothstep(.16,.79,up+.287*(talus-.5));
		float level=dot(COLOR.rgb,vec3(.25,.52,.23));
		float grain_luma=dot(texture(grain,UV*.187).rgb,vec3(.26,.565,.175));
		vec3 tone=mix(vec3(.057,.071,.114),vec3(.19,.221,.255),seam*.538+talus*.462);
		tone*=.59+level*2.48;
		tone=mix(tone,base*vec3(.904,.99,1.209),.396);
		tone*=.697+.372*grain_luma+.142*chips+.081*crest-.246*line;
		float moss=smoothstep(.338,.691,seam*.536+talus*.464);
		vec3 sod=mix(vec3(.109,.154,.133),vec3(.143,.203,.077),moss);
		tone=mix(tone,sod*(.723+.566*chips),apron*(1.-.778*rise)*.64);
		tone*=1.-.192*season.y;
		float rime=season.x*smoothstep(.04,.68,apron+talus*.265+crest*.15);
		tone=mix(tone,vec3(.601,.668,.787)*(.62+.316*talus+.244*chips),rime);
		ALBEDO=tone;
		float fog=.018+.116*(1.-rise)+.065*seam;
		light=tone*.108+mix(vec3(.139,.217,.298),vec3(.016,.029,.057),dark)*fog;
	}
	ROUGHNESS=.91;
	EMISSION=light;
	if(flat_pass){EMISSION=base;ALBEDO=vec3(0.);}
}
