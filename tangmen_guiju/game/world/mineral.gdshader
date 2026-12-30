shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"
#include "res://world/relief.gdshaderinc"
#include "res://world/tiles.gdshaderinc"

uniform bool spectral=false;
uniform bool pine=false;
uniform bool facade=false;
uniform bool weathered=false;
varying vec3 spot;
varying vec3 local_m;
varying vec3 axis;
varying vec3 tint;
varying float base_h;
void vertex(){
    // The archive is painted with vertex colours and contains no UVs.
    // Measure each rotated axis in metres, before the wind animation.
    vec3 scale_m=vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
    local_m=VERTEX*scale_m;
    axis=abs(normalize(NORMAL/scale_m));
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
    vec3 anchor=actor_center(hero_at,VIEW_MATRIX);
    if(!IN_SHADOW_PASS && hidden_at(spot,VERTEX,anchor,FRAGCOORD.xy,VIEW_MATRIX)){discard;}
    vec3 p=texel_point(local_m);
    vec2 uv=axis.y>.76?p.xz:vec2(axis.x>axis.z?p.z:p.x,p.y);
    vec2 px=painted_cell(uv);
    vec3 paint=tint;
    vec3 slope=vec3(0.);
    float rough=.82;
    float spec=.16;
    float metal=0.;
    bool top=axis.y>.76;
    bool end=axis.x>axis.z;
    bool slate=!pine && tint.b>tint.r*1.32 && tint.b>.13 && tint.g<.46 && axis.y>.32;
    // Hide the archive's polyhedral leaf hulls in both views. Their shadow
    // supports the individual cutout sprays, even when foreground cards fold.
    if(pine && tint.g>tint.r && base_h>1.8 && !IN_SHADOW_PASS)discard;
    if(slate){
        vec2 pan=painted_cell(end?p.zx:p.xz);
        vec2 roll=gradient_at(0.,pan)*vec2(.57,.38);
        slope=face_slope(end?roll.yx:roll,true,end);
        paint=texture(tile_roof,pan/48.).rgb*.98;
        rough=.49-.11*rain;
        spec=.40+.065*rain;
    }else if(tint.r>.64 && tint.g>tint.r*.60 && tint.g<tint.r*.86 && tint.b<tint.g*.69){
        rough=.39;
        spec=.48;
        metal=.53;
    }else if(pine || (tint.r>tint.b*1.26 && tint.g<.52)){
        vec2 timber=top?px:px.yx;
        paint=mix(cedar(timber,tint,false),tint,pine?.14:.23);
        vec2 grain_slope=gradient_at(1.,timber)*.155;
        slope=face_slope(top?grain_slope:grain_slope.yx,top,end);
        rough=.72-.16*rain;
        spec=.23+.12*rain;
    }else if(abs(tint.r-tint.b)<.144 && tint.g<.71){
        paint=mix(granite(px,tint,top),tint,.38);
        slope=face_slope(gradient_at(4.,px)*.21,top,end);
        rough=.78-.35*rain;
        spec=.21+.20*rain;
    }
    if(weathered && !slate) paint*=mix(vec3(.75,.83,.86),vec3(1.02,.92,.72),step(paint.b,paint.r));
    if(facade && axis.y<.5){
        float scale_y=length(MODEL_MATRIX[1].xyz);
        paint=wall_ink(paint,uv,vec2(90.),vec2(90.),p.y,4.61*scale_y-p.y,false);
    }
    paint=glaze(paint,pine?.24:.15);
    float gold=step(.42,metal)*smoothstep(.74,.98,paint.r);
    if(spectral){
        float ion=dot(paint,vec3(.25,.6,.15));
        paint=mix(paint,vec3(.15,.73,.68)*ion,.81);
        EMISSION=paint*.42;
    }else{
        EMISSION=paint*gold*(dark?.45:.22);
    }
    ALBEDO=paint*(1.-.13*rain);
    // Keep slopes in metres even on stretched and rotated kit pieces.
    vec3 world_slope=normalize(MODEL_MATRIX[0].xyz)*slope.x
                    +normalize(MODEL_MATRIX[1].xyz)*slope.y
                    +normalize(MODEL_MATRIX[2].xyz)*slope.z;
    NORMAL=tilt(NORMAL,(VIEW_MATRIX*vec4(world_slope,0.)).xyz);
    ROUGHNESS=rough;
    METALLIC=max(metal,gold*.18);
    SPECULAR=spec;
}
