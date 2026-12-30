shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"
varying vec3 w;
varying vec4 tone;
varying vec2 card_size_m;
uniform float clock=0.;
uniform sampler2D pine_spray : source_color, filter_nearest, repeat_disable;
uniform sampler2D leaf_spray : source_color, filter_nearest, repeat_disable;
uniform sampler2D bamboo_spray : source_color, filter_nearest, repeat_disable;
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
        // Pine sprays are attached to visible branches. Keep the lower
        // boughs dressed right up to the actor's cutaway.
        bool twig=tone.a<.333333;
        float center=1.-(twig?smoothstep(1.12,4.15,offset.x):smoothstep(4.7,9.5,offset.x));
        float stage=1.-(twig?smoothstep(1.47,3.8,offset.y):smoothstep(4.6,7.7,offset.y));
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
    // Anchor the card to the branch so its silhouette sways with the stem.
    vec2 metres=texel_uv(UV*card_size_m);
    vec2 card=metres/card_size_m;
    float species=floor(tone.a*3.);
    if(fract(tone.a*3.)<.5) card.x=1.-card.x;
    vec4 spray=species<1.?texture(pine_spray,card):(species<2.?texture(leaf_spray,card):texture(bamboo_spray,card));
    if(spray.a<.5) discard;
    vec3 pigment=tone.rgb*spray.rgb*vec3(2.05,1.50,2.91);
    // Autumn maple retains the ink values and silhouette of the broadleaf.
    if(tone.r>tone.g*1.14) pigment=tone.rgb*spray.g*vec3(1.86,2.09,2.);
    ALBEDO=mix(pigment,glaze(pigment,.13),step(.25,spray.g));
    vec3 up=normalize(vec3((card.x-.5)*.52,.84,.53-card.y*.47));
    NORMAL=(VIEW_MATRIX*vec4(up,0.)).xyz;
    ROUGHNESS=.94;
}
