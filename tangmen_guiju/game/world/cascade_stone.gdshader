shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/texels.gdshaderinc"
#include "res://world/cover.gdshaderinc"
varying vec3 spot;
varying float up;
uniform bool gorge = false;

float grain(vec2 p){
    vec3 v=fract(p.xyx*vec3(.1031,.1373,.0973));
    v+=dot(v,v.yzx+27.19);
    return fract((v.x+v.z)*v.y);
}
float haze(vec2 p){
    vec2 q=floor(p), f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(grain(q),grain(q+vec2(1.,0.)),f.x),
               mix(grain(q+vec2(0.,1.)),grain(q+1.),f.x),f.y);
}
void vertex(){
    spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    up=NORMAL.y;
}
void fragment(){
    if(!IN_SHADOW_PASS && hidden_at(spot,VERTEX,actor_center(hero_at,VIEW_MATRIX),FRAGCOORD.xy,VIEW_MATRIX))discard;
    vec3 cell=texel_point(spot);
    vec2 p=floor((cell.xz+cell.y*vec2(.38,1.23))*TEXEL_PER_M);
    vec2 local=texel_flow(spot,UV);
    float small=grain(p);
    float clump=grain(floor(p*.22));
    float band=sin(cell.x*1.6+cell.y*13.+.9*clump+small*.45);
    float moss=step(.91,.59*up+.48*clump+.28*small+.13*sin(cell.x*3.));
    float cut=.38*small+.45*clump+.085*band;
    float relief=step(.35,cut)+step(.60,cut);
    vec3 rock=COLOR.rgb*(.795+.117*relief+.061*small);
    vec3 green=mix(vec3(.16,.35,.22),vec3(.68,.78,.28),clump*.42+up*.36+small*.22);
    vec3 tint=UV.x>.5?COLOR.rgb:mix(rock,green,moss*.77);
    if(gorge && UV.x>2.){
        vec2 leaf=local-vec2(4.,0.);
        float small_leaf=small;
        float fleck=grain(floor(leaf*7.));
        if(dot(leaf,leaf)+.28*small_leaf+.41*fleck>1.20) discard;
        float tuft=.38*leaf.y+.42*fleck+.35*small_leaf;
        float light=.5*(step(.37,tuft)+step(.69,tuft));
        tint=mix(COLOR.rgb*vec3(.36,.51,.62),COLOR.rgb*vec3(1.37,1.21,.92),light);
    }else if(gorge){
        vec2 q=vec2(cell.x+.33*cell.z,cell.y);
        float drift=haze(q*vec2(.58,.18));
        float grainy=haze(q*vec2(2.2,.73));
        float joints=fract(q.x*.64+drift*.68+q.y*.19+.16*grainy);
        float shelf=fract(q.y*.37-q.x*.11+drift*.42+grainy*.12+small*.03);
        float cut=(1.-smoothstep(.0,.06,joints))*smoothstep(.34,.73,drift);
        float lip=(1.-smoothstep(.0,.066,shelf))*smoothstep(.26,.64,grainy);
        float shade=.58+.35*drift+.22*grainy+.1*small-.45*cut-.32*lip;
        tint=COLOR.rgb*(shade+.12*step(.94,joints)+.073*step(.95,shelf));
        float lichen=smoothstep(.60,.86,drift+.16*small-.4*grainy+.36*up);
        tint=mix(tint,vec3(.24,.32,.16),.44*lichen+.25*moss*max(0.,up));
        // Dark damp ledges and deeper joints keep the pale cliff distinct
        // from the whitewater through the valley's bright atmospheric haze.
        tint*=mix(.72,.91,smoothstep(2.0,4.3,spot.y));
        tint*=mix(1.,.52,smoothstep(33.,74.,-VERTEX.z));
    }
    ALBEDO=tint;
    float dry=max(moss,step(.5,UV.x));
    EMISSION=tint*(UV.x>.5?.09:(gorge?.05:.025));
    SPECULAR=mix(.43,.16,dry);
    ROUGHNESS=mix(.43+.1*clump,.91,dry);
}
