shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"

uniform bool spectral=false;
uniform bool pine=false;
varying vec3 spot;
varying vec3 tint;
varying float base_h;
void vertex(){
    if(pine){
        float height=smoothstep(1.8,6.5,VERTEX.y);
        VERTEX.x+=sin(TIME*1.24+MODEL_MATRIX[3].x*1.5+VERTEX.y)*.052*height;
    }
    spot=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    base_h=VERTEX.y;
    vec3 rgb=COLOR.rgb;
    if(OUTPUT_IS_SRGB) {
        rgb=mix(rgb*12.92,1.055*pow(max(rgb,vec3(0.)),vec3(.41666667))-.055,step(vec3(.0031308),rgb));
    }
    tint=rgb;
}
void fragment(){
    vec3 anchor=(VIEW_MATRIX*vec4(hero_at+vec3(0.,1.07,0.),1.)).xyz;
    if(!IN_SHADOW_PASS && hidden_at(spot,VERTEX,anchor,FRAGCOORD.xy)){discard;}
    float grain=stipple(floor((spot.xz+spot.y*vec2(.41,.83))*19.));
    vec3 paint=tint*(.928+.097*grain);
    if(pine){
        paint*=mix(vec3(.54,.76,.69),vec3(.97,1.08,.84),smoothstep(.4,6.7,base_h));
    }
    float gold=smoothstep(.81,1.,paint.r)*smoothstep(.28,.63,paint.g)*(1.-smoothstep(.66,.92,paint.b));
    if(spectral){
        float ion=dot(paint,vec3(.25,.6,.15));
        paint=mix(paint,vec3(.15,.73,.68)*ion,.81);
        EMISSION=paint*.42;
    }else{
        EMISSION=paint*(.04+gold*(dark?.45:.22));
    }
    ALBEDO=paint*(1.-.13*rain);
    ROUGHNESS=.84-rain*.39;
    METALLIC=gold*.18;
    SPECULAR=.19;
}
