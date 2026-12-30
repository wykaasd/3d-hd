shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "res://world/cover.gdshaderinc"
varying vec3 w;
varying vec4 tone;
uniform float clock=0.;
float bits(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
void vertex(){
    tone=INSTANCE_CUSTOM;
    VERTEX.x+=sin(clock*1.4+tone.a*12.4)*.036*(1.-UV.y);
    w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 actor=(VIEW_MATRIX*vec4(hero_at+vec3(0.,1.07,0.),1.)).xyz;
    if(hidden_at(w,VERTEX,actor,FRAGCOORD.xy)){discard;}
    // A branch between the camera and its boom must never fill the frame.
    if(!atlas && !IN_SHADOW_PASS && VERTEX.z>actor.z*.48){
        float keep=smoothstep(.22,.49,VERTEX.z/actor.z);
        if(keep<stipple(FRAGCOORD.xy)){discard;}
    }
    vec2 px=floor(UV*vec2(27.,18.));
    vec2 local=(px+.5)/vec2(27.,18.)*2.-1.;
    vec2 seed=px+floor(tone.a*100.);
    float spatter=bits(floor(seed/vec2(3.,2.)));
    float small=bits(seed);
    float shape=dot(local,local)+.53*spatter+.22*small;
    if(shape>1.09){discard;}
    float facet=clamp(.46-local.y*.31+.47*spatter+.39*small-.22*shape,0.,1.);
    float band=floor(facet*5.)*.2;
    vec3 ink=mix(tone.rgb*vec3(.38,.55,.69),tone.rgb*vec3(1.46,1.23,.88),band);
    ALBEDO=ink*.78;
    EMISSION=ink*(.08+.12*band)+vec3(.09,.085,.025)*step(.97,facet);
    NORMAL=normalize((VIEW_MATRIX*vec4(local.x*.47,.86,-local.y*.42+.3,0.)).xyz);
    ROUGHNESS=.94;
}
