shader_type spatial;
render_mode cull_disabled,diffuse_lambert,specular_disabled;
#include "res://sight.gdshaderinc"
#include "res://luoxia/clearance.gdshaderinc"

uniform sampler2DArray surfaces:source_color,filter_nearest_mipmap,repeat_enable;
uniform bool can_clear=true;
uniform bool clay=false;
uniform bool flat_pass=false;
uniform float night=0.;
uniform float wet=0.;
uniform float snow=0.;
uniform float sight_amount=0.;
uniform bool sight_enabled=false;
uniform float threshold_cut=0.;
uniform float sight_near=0.;
uniform vec3 sight_focus;
uniform bool town_palette=true;
uniform bool courtyard=false;
uniform bool shopfront=false;
uniform bool counters=false;
instance uniform float open_bay=0.;
instance uniform vec3 actor_feet;
uniform bool terrace=false;
varying vec3 world;
varying vec3 meters;
varying float uplift;
varying flat float contrast; // Identical modules weather differently on each street.
float hash(vec2 p){
	vec3 v=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
	v+=dot(v,v.yxz+23.89);
	return fract((v.x+v.y)*v.z);
}
float noise(vec2 p){
	vec2 a=floor(p),u=smoothstep(vec2(0.),vec2(1.),fract(p));
	return mix(mix(hash(a),hash(a+vec2(1,0)),u.x),mix(hash(a+vec2(0,1)),hash(a+1.),u.x),u.y);
}
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	meters=VERTEX;
	uplift=normalize(MODEL_NORMAL_MATRIX*NORMAL).y;
	contrast=hash(floor(MODEL_MATRIX[3].xz*7.+.5));
}
void fragment(){
	if(counters){
		vec3 focus=(VIEW_MATRIX*vec4(actor_feet,1.)).xyz;
		vec2 gap=VERTEX.xy*focus.z/min(-.1,VERTEX.z)-focus.xy;
		float keep=smoothstep(.418,.864,length(gap*vec2(1.,.881)));
		if(sight_noise(FRAGCOORD.xy)>open_bay*keep)discard;
	}
	if(!IN_SHADOW_PASS && (sight_enabled||threshold_cut>0.)){
		vec3 target=(VIEW_MATRIX*vec4(sight_focus,1.)).xyz;
		float mask=sight_enabled?ridge_mask(VERTEX,target,.518*sight_amount):0.;
		float cut=courtyard?1.-smoothstep(threshold_cut*15.-1.45,threshold_cut*15.,abs(world.x-164.)):threshold_cut;
		if(sight_noise(FRAGCOORD.xy)<max(max(mask,sight_amount),cut))discard;
	}else if(!IN_SHADOW_PASS && sight_amount>.0){
		float mask=can_clear?1.:max(sight_near,sight_mask(VERTEX,(VIEW_MATRIX*vec4(sight_focus,1.)).xyz));
		if(shopfront){
			// On a cutaway keep the lower wall, post feet and display step.
			// Fade the low rim too when it sits directly in front of the feet.
			vec3 target=(VIEW_MATRIX*vec4(sight_focus,1.)).xyz;
			vec2 delta=VERTEX.xy*target.z/min(-.1,VERTEX.z)-target.xy;
			float crossing=1.-smoothstep(.579,1.243,length(delta*vec2(1.,.69)));
			mask*=max(crossing,smoothstep(.655,.695,meters.y));
		}
		if(sight_noise(FRAGCOORD.xy)<sight_amount*mask)discard;
	}
	if(clay){
		ALBEDO=vec3(.441,.472,.527);
		ROUGHNESS=.97;
	}else{
		int category=int(round(UV2.y));
		vec3 p=floor(world*32.)/32.;
		vec2 st=p.xz+vec2(.326,.507)*p.y;
		float age=noise(st*1.44)*.63+noise(st*6.61)*.284+.086*hash(st*32.);
		vec4 texel=texture(surfaces,vec3(UV,round(UV2.x)),-.24);
		if(category==9 && texel.a<.409)discard;
		vec3 paint=texel.rgb;
		vec3 base=COLOR.rgb*paint;
		float sky=smoothstep(.07,.72,uplift);
		float weathered=1.-smoothstep(.186,.816,meters.y+age*.261);
		float frost=smoothstep(.16,.811,snow-.335*age)*smoothstep(.184,.692,uplift);
		base*=.854+.193*age;
		vec3 glow=vec3(0.);
		if(category==9){
			// Each spray is attached to a modelled twig. Snow accumulates
			// along the pale upper edge of the needles on both sides.
			float blade=smoothstep(.025,.263,dot(base,vec3(.234,.63,.136)));
			float tip=1.-fract(2.*UV.y);
			float mantle=smoothstep(.14,.74,tip*.389+blade*.619+age*.152);
			frost=smoothstep(.136,.993,snow+blade*.257)*(.18+.809*mantle);
			base=mix(base,vec3(dot(base,vec3(.294,.536,.17))),.147)*vec3(.931,.877,.889);
			base*=.727+.491*tip;
			NORMAL=normalize((VIEW_MATRIX*vec4(0.,1.,.074,0.)).xyz+NORMAL*.277);
			glow=base*(.24+blade*.16)*(1.-night*.68);
		}else if(category==1){
			base*=vec3(.869,.939,1.161)*(.786+.28*contrast+.227*age);
			base=mix(base,vec3(.072,.089,.052),.392*smoothstep(.62,.84,age));
		}else if(category==2){
			float edge=pow(clamp(abs(dot(VIEW,NORMAL)),0.,1.),1.71);
			glow=base*mix(vec3(.98,.94,1.02),vec3(1.6,2.31,3.14),edge)*(.746+night*2.782);
			glow+=vec3(1.,.486,.104)*edge*(.366+night*1.18);
			frost=0.;
		}else if(category==3){
			vec2 room=floor(vec2(meters.x*.406+.17,meters.y*.307)+.309);
			float on=smoothstep(.112,.392,hash(room+floor(MODEL_MATRIX[3].xz)));
			float pool=1.-.47*smoothstep(.19,.51,abs(fract(meters.y/3.22)-.511));
			base*=mix(.362,.882,on);
			glow=base*vec3(1.,.53,.217)*(night*.914+.095)*(.732+.52*age)*(.112+.891*on)*pool;
			frost=0.;
		}else if(category==4){
			glow=base*(.157+sky*.103);
		}else if(category==5){
			base*=mix(vec3(.59,.71,.643),vec3(1.),smoothstep(-.06,.497,meters.y+.369*age));
			base*=vec3(.916,.933,.987);
		}else if(category==6){
			base*=mix(vec3(.84,.966,1.048),vec3(1.184,.992,.847),contrast);
			glow=base*(.127+.047*night);
		}else if(category==7){
			base*=mix(vec3(.8,.847,.929),vec3(.936,.889,.82),contrast)*(.92+.143*age-.19*weathered);
		}else if(category==8){
			glow=base*.18;
		}else{
			base*=mix(vec3(.933,.934,1.083),vec3(1.124,1.018,.86),contrast);
			glow=base*vec3(.079,.081,.125)*(1.-night*.69);
		}
		if(courtyard && meters.y<.069 && abs(world.y-23.3)<.15){
			vec2 local=world.xz-vec2(164.,-154.);
			float outer=min(7.53-abs(local.x),5.88-abs(local.y));
			float bucket=length(vec2(abs(local.x)-1.1,local.y-3.2));
			float rack=length((local-vec2(-4.2,0.))*vec2(.84,1.));
			float contact=smoothstep(.12,.53,bucket)*smoothstep(.30,.89,rack);
			base*=(.68+.32*smoothstep(-.45,1.44,outer))*(.61+.39*contact);
			frost*=.22+.64*smoothstep(2.87,6.3,length(local)+age);
		}
		if(terrace && category==2 && world.z< -154.6 && world.z> -156.2 && world.x<124. && world.y<30.6){
			// The back of an open firebox remains dark between flame tips.
			// Sample in steps so a moving coal still has pixel boundaries.
			vec2 fire=floor(meters.xy*42.)/42.;
			float heat=noise(fire*vec2(6.43,3.1)-vec2(0.,TIME*4.75));
			float hot=1.-smoothstep(1.,1.91,fire.y+.39*heat);
			if(COLOR.r<.81){
				base*=.12+.26*hot;
				glow=vec3(1.,.124,.015)*hot*(.163+.385*heat);
			}else{
				float white=smoothstep(.069,.526,COLOR.g);
				float burn=(.62+.71*heat)*(.36+.71*hot);
				glow=mix(vec3(1.94,.247,.016),vec3(4.27,1.716,.172),white)*burn;
				base*=.698;
			}
		}
		base*=1.-wet*(.09+.134*age);
		if(counters){
			frost=0.;
			float pool=length((meters.xz-vec2(.36,.81))*vec2(.293,.374));
			float warm=.64-.36*smoothstep(.106,1.13,pool);
			base*=.84+.18*age;
			glow+=base*mix(vec3(.878,.82,.687),vec3(1.,.616,.327),night)*warm;
		}
		base=mix(base,vec3(.651,.745,.908)*(.871+.193*age),frost);
		ALBEDO=flat_pass?vec3(0.):base;
		EMISSION=flat_pass?base:glow;
		ROUGHNESS=.905;
	}
}
