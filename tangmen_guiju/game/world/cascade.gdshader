shader_type spatial;
render_mode cull_disabled, unshaded;
#include "res://world/texels.gdshaderinc"

uniform float clock = 0.;
uniform bool night = false;
uniform bool gorge = false;
varying vec3 resting;

float hash(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1091,.1513,.0973));
    v+=dot(v,v.zxy+19.19);
    return fract((v.x+v.z)*v.y);
}
float noise2(vec2 p){
    vec2 q=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash(q),hash(q+vec2(1.,0.)),f.x),
               mix(hash(q+vec2(0.,1.)),hash(q+1.),f.x),f.y);
}
void vertex(){
    resting=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.z+=.028*sin(16.*UV.y+27.*UV.x-clock*7.);
    if(gorge) VERTEX.x+=.083*UV.y*sin(UV.y*17.+UV.x*28.-clock*5.);
}
void fragment(){
    vec2 uv=texel_flow(resting,UV);
    float seed=COLOR.r*23.;
    float t=clock*(gorge?.49:(.94+COLOR.r*.23));
    float stream=uv.x+.016*sin(uv.y*11.-t*2.+seed);
    float flow=noise2(vec2(stream*12.+seed,uv.y*2.-t*1.83));
    float strands=noise2(vec2(stream*38.,uv.y*3.6-t*4.9+seed));
    float spray=noise2(vec2(stream*52.,uv.y*10.-t*10.8+seed));
    float edge=abs(2.*uv.x-1.);
    if(edge>.95+.096*flow-.097*spray*uv.y){discard;}
    float wake=smoothstep(.70,.96,uv.y+.22*(spray-.48));
    float crest=1.-smoothstep(.035,.29,uv.y);
    float film=flow*.48+strands*.32+spray*.2;
    float band=sin(uv.y*14.+seed)*.045;
    vec3 deep=vec3(.065,.39,.49), teal=vec3(.20,.73,.72);
    vec3 water=mix(deep,teal,smoothstep(.20,.68,film+band));
    float foam=.74*smoothstep(.48,.77,film)+.34*edge*edge+.41*crest+.67*wake;
    foam+=.42*step(.72,strands)*step(.33,spray);
    foam+=.27*step(.79,spray);
    vec3 color=mix(water,vec3(.86,.97,.94),clamp(foam,0.,1.));
    color+=vec3(.24,.17,.09)*step(.75,spray)*step(.50,strands);
    if(gorge){
        float threads=noise2(vec2(stream*80.+9.4,uv.y*6.-t*4.8));
        float veil=noise2(vec2(stream*19.,uv.y*8.-t*7.));
        float density=.03+film*.71+threads*.22+veil*.13+.15*crest;
        density+=.25*step(.66,strands)+.21*step(.71,spray);
        density+=.27*smoothstep(.84,1.,uv.y+.11*(threads-.45));
        // Preserve blue-grey channels between the white jets, including under
        // the broad daylight shoulder and the spray at the foot of the falls.
        float channel=noise2(vec2(stream*12.+seed,uv.y*1.46-t*.34));
        float ribbon=smoothstep(.28,.72,.78*channel+.22*flow);
        density-=.26*ribbon*(1.-.54*wake);
        color=mix(vec3(.27,.47,.54),vec3(.936,.981,.952),smoothstep(.19,.99,density));
        if(edge>.77+.13*flow+.15*strands && threads<.53) discard;
    }
    if(night) color*=vec3(.42,.69,.80);
    ALBEDO=color;
}
