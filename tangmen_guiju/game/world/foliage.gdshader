shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"
varying vec3 w;
varying vec4 tone;
varying vec2 card_size_m;
uniform float clock=0.;
float bits(vec2 p){
    vec3 q=fract(p.xyx*vec3(.1031,.11369,.13787));
    q+=dot(q,q.yzx+19.19);
    return fract((q.x+q.y)*q.z);
}
void vertex(){
    tone=INSTANCE_CUSTOM;
    card_size_m=vec2(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz));
    VERTEX.x+=sin(clock*1.4+tone.a*12.4)*.036*(1.-UV.y);
    if(!atlas && !IN_SHADOW_PASS){
        // Clear by branch centre, not by fragment. An entire crossing
        // spray folds away before the actor cutaway could punch a hole.
        vec3 pivot=(VIEW_MATRIX*MODEL_MATRIX[3]).xyz;
        vec3 focus=actor_center(hero_at,VIEW_MATRIX);
        float nearer=smoothstep(1.2,5.8,pivot.z-focus.z);
        float magnification=focus.z/min(-1.,pivot.z);
        vec2 offset=abs(pivot.xy*magnification-focus.xy)-.45*card_size_m*magnification;
        float center=1.-smoothstep(4.7,9.5,offset.x);
        float stage=1.-smoothstep(4.6,7.7,offset.y);
        VERTEX.xy*=1.-nearer*center*stage;
    }
    w=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
    vec3 actor=actor_center(hero_at,VIEW_MATRIX);
    if(hidden_at(w,VERTEX,actor,FRAGCOORD.xy,VIEW_MATRIX)){discard;}
    // A branch between the camera and its boom must never fill the frame.
    if(!atlas && !IN_SHADOW_PASS && VERTEX.z>actor.z*.48){
        float keep=smoothstep(.22,.49,VERTEX.z/actor.z);
        if(keep<stipple(FRAGCOORD.xy)){discard;}
    }
    // One metre always contains 24 samples, even on the largest crowns.
    // Anchor them to the card, so the wind moves the pixels with the twig.
    vec2 metres=texel_uv(UV*card_size_m);
    vec2 local=metres/card_size_m*2.-1.;
    vec2 seed=metres*TEXEL_PER_M+floor(tone.a*107.);
    float small=bits(floor(seed));
    float spray=bits(floor((seed+vec2(.36*seed.y,0.))/vec2(4.,2.)));
    float clump=bits(floor((seed+spray*1.3)/vec2(8.,6.)));
    float shape=dot(local,local)+.32*spray+.26*clump+.13*small;
    if(shape>1.08){discard;}
    float facet=.46-local.y*.27+.30*spray+.32*clump+.19*small-.22*shape;
    // Three leaf masses under the same key light. Separate flecks break
    // the sunlit silhouette without turning the whole canopy into glitter.
    float band=.5*(step(.48,facet)+step(.77,facet));
    vec3 shade=tone.rgb*vec3(.45,.60,.73);
    vec3 sun=tone.rgb*vec3(1.42,1.24,.89);
    vec3 ink=glaze(mix(shade,sun,band)*(.87+.19*spray+.08*small),.21);
    float sunlit=smoothstep(.74,1.1,facet);
    ALBEDO=ink*(.78+(dark?0.:.051)*sunlit);
    EMISSION=ink*(.04+.06*band)+vec3(.095,.084,.026)*step(.96,facet)*step(.62,small);
    NORMAL=normalize((VIEW_MATRIX*vec4(local.x*.47,.86,-local.y*.42+.3,0.)).xyz);
    ROUGHNESS=.94;
}
