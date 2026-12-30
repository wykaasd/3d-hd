shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
#include "res://world/texels.gdshaderinc"
uniform int map_id=1;
uniform bool spirit=false;
uniform bool atlas=false;
uniform bool night=false;
varying vec2 pos;
#include "res://world/cloud_sea.gdshaderinc"
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 p=texel_uv(pos);
    float t=TIME*.098;
    float cloud_a=cloud(p*.13+vec2(t,0.));
    float cloud_b=cloud(p*vec2(.38,.63)-vec2(t,0.));
    float ripple=cloud(p*vec2(.49,4.01)+cloud_a*.56+vec2(t,-t*1.2));
    float shard=cloud(p*vec2(.88,7.01)-t);
    float mist=cloud_a*.65+cloud_b*.35;
    vec3 color=mix(vec3(.023,.080,.112),vec3(.120,.27,.293),mist);
    if(map_id==1 && !night){
        color=cloud_sea(p,t);
    }
    if(map_id==5) {
        // 地窖湿砖上留有一层薄水，只反出药廊纸灯的碎光。
        vec2 course=p*vec2(.62,1.29);
        course.x+=.5*mod(floor(course.y),2.);
        vec2 brick=fract(course);
        float seam=step(.042,min(brick.x,brick.y));
        float patina=.63*mist+.22*shard+.15*noise_hash(floor(course));
        color=mix(vec3(.044,.075,.096),vec3(.15,.274,.31),patina)*(.74+.26*seam);
        float wick=abs(fract(p.x/8.+.06*mist)-.5);
        float flame=1.-smoothstep(.012,.176,wick+.12*(ripple-.5));
        float pool=smoothstep(.32,.73,.72*cloud(p*.129)+.28*shard);
        color+=vec3(.29,.167,.074)*flame*pool*smoothstep(.16,.84,ripple);
        color+=vec3(.17,.29,.31)*smoothstep(.77,.91,.53*ripple+.47*shard);
    }
    if(map_id==6){
        color=mix(vec3(.053,.018,.034),vec3(.257,.037,.054),mist*.56+ripple*.24+shard*.20);
        if(atlas || spirit){
            vec3 dream=mix(vec3(.016,.048,.094),vec3(.073,.29,.29),pow(mist,1.6));
            dream+=vec3(.48,.93,.87)*step(.9977,noise_hash(floor(p*5.)))*(.46+.41*sin(TIME*1.22+p.x*4.));
            float border=1.-smoothstep(10.,24.,p.y+(mist-.5)*8.);
            color=mix(color,dream,atlas?border:1.);
        }
    }
    ALBEDO=color;
}
