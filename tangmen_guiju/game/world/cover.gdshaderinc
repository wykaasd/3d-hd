// The world uses cutouts in Compatibility. Preserve shadows and leave
// geometry behind an actor intact, including the set behind a speaker.
uniform vec3 hero_at;
uniform vec3 district_origin;
uniform int speaker_count=0;
uniform vec4 speakers[3];
uniform bool atlas = false;
uniform bool chamber = false;
uniform bool cellar = false;
uniform bool dark = false;
uniform float rain = 0.0;
float stipple(vec2 p) {
    return fract(52.9829189*fract(dot(floor(p),vec2(.06711056,.00583715))));
}
// The foot point is lifted in world Y. The billboard itself rises along
// camera up, so this stays centred at both the entrance and a steep stair.
vec3 actor_center(vec3 sole,mat4 view) {
    return (view*vec4(sole+vec3(0.,.052,0.),1.)).xyz+vec3(0.,1.19,0.);
}
float reveal_actor(vec3 pos,vec3 center,bool lead) {
    if(center.z>=-.1 || pos.z<center.z-.055) return 0.;
    vec2 d=abs(pos.xy*(center.z/min(-.05,pos.z))-center.xy);
    // Rounded silhouette enclosing the hair, robe sleeves and shoes.
    float rim=length(max(d-vec2(lead?.42:.31,1.03),vec2(0.)));
    float keep=1.-smoothstep(.235,lead?.59:.405,rim);
    if(lead){
        float front=smoothstep(3.5,9.,pos.z-center.z);
        float clear=1.-smoothstep(.69,1.62,rim);
        keep=max(keep,front*clear);
    }
    return keep;
}
bool hidden_at(vec3 w,vec3 view_pos,vec3 player_view,vec2 px,mat4 view) {
    if(atlas) return false;
    // At a low pitch the boom can pass through a roof or a cliff in an
    // adjacent district. Cull only the foreground in front of the stage.
    float lead=view_pos.z-player_view.z;
    if(lead>12. && w.y>hero_at.y+.82 && smoothstep(12.,17.,lead)>stipple(px))return true;
    // 地下经架在秤房北侧的下一层。下完暗梯时整层退场，保留玩家脚下的石室。
    vec3 local_at=w-district_origin;
    if(cellar && local_at.z>19.78 && local_at.x<34.58 && (w.y>2.10 || local_at.z>22.57)) return true;
    float veil=w.y>hero_at.y+.025?reveal_actor(view_pos,player_view,true):0.;
    for(int i=0;i<speaker_count;i++){
        vec4 cast_spot=speakers[i];
        vec3 diff=cast_spot.xyz-hero_at;
        if(dot(diff,diff)>=441. || w.y<cast_spot.y+.025) continue;
        vec3 center=actor_center(cast_spot.xyz+vec3(0.,cast_spot.w,0.),view);
        veil=max(veil,reveal_actor(view_pos,center,false));
    }
    return veil>stipple(px);
}
