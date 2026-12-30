shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"
#include "res://world/texels.gdshaderinc"
#include "res://world/paint.gdshaderinc"

uniform bool spectral=false;
uniform bool pine=false;
uniform bool weathered=false;
uniform vec3 needles : source_color;
varying vec3 spot;
varying vec3 local_m;
varying vec3 axis;
varying vec3 tint;
varying float base_h;
float grain_at(vec2 p){
    vec3 n=fract(p.xyx*vec3(.1031,.1030,.0973));
    n+=dot(n,n.yzx+33.33);
    return fract((n.x+n.y)*n.z);
}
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
    float grain=grain_at(floor(uv*TEXEL_PER_M));
    vec3 paint=tint*(.943+.084*grain);
    float relief=0.;
    if(pine){
        if(tint.g>tint.r && base_h>1.8){
            float patch=grain_at(floor((p.xz+p.y)*5.));
            float band=step(.34,patch+.13*grain)+step(.80,patch+.13*grain);
            paint=needles*(.41+grain*.099+.10*band+.35*tint.g);
            paint*=mix(vec3(.67,.82,.98),vec3(.98,.94,.84),.5*band);
        }else{
            float bark=grain_at(floor(uv*vec2(11.,1.83)));
            paint*=.61+.18*grain+.24*bark;
        }
    }else{
        // Hand-cut slate shingles follow the slope of each roof face.
        bool slate=tint.b>tint.r*1.32 && tint.b>.13 && tint.g<.46 && axis.y>.32;
        if(slate){
            vec2 slate_m=axis.x>axis.z?p.zx:p.xz;
            vec2 tile_px=floor(slate_m*TEXEL_PER_M);
            tile_px.y+=floor(p.y*TEXEL_PER_M*.5);
            vec2 tile=mod(tile_px,vec2(6.,9.));
            float ridge=step(5.,tile.x);
            float join=step(8.,tile.y);
            relief=join+ridge*.46;
            paint*=(.78+.31*grain_at(floor(tile_px/vec2(6.,9.)))+.36*ridge)*(1.-.35*join);
            paint+=vec3(.051,.072,.086)*(1.-step(1.,tile.y));
        }else if(tint.r>tint.b*1.26 && tint.g<.52){
            float long_cut=grain_at(floor(uv*vec2(6.,1.1)));
            float fiber=grain_at(floor(uv*vec2(TEXEL_PER_M,2.5)+long_cut));
            paint*=.80+.21*fiber+.147*long_cut;
        }else{
            float ash=grain_at(floor(uv*vec2(4.,5.)));
            float fleck=step(.87,grain)*step(.57,ash);
            float plane=.84+.075*step(.41,ash)+.067*step(.75,ash)+.07*axis.y;
            paint=paint*plane+vec3(.046,.041,.027)*fleck;
        }
    }
    if(weathered){
        float v=dot(paint,vec3(.36,.53,.11));
        vec3 wood=mix(vec3(.18,.124,.087),vec3(.63,.48,.31),v);
        vec3 ash=mix(vec3(.17,.20,.21),vec3(.64,.61,.52),v);
        paint=mix(wood,ash,step(paint.r*.84,paint.b));
        paint*=.87+.21*grain;
    }
    paint=glaze(paint,pine?.24:.15);
    float gold=smoothstep(.81,1.,paint.r)*smoothstep(.28,.63,paint.g)*(1.-smoothstep(.66,.92,paint.b));
    if(spectral){
        float ion=dot(paint,vec3(.25,.6,.15));
        paint=mix(paint,vec3(.15,.73,.68)*ion,.81);
        EMISSION=paint*.42;
    }else{
        EMISSION=paint*(.04+gold*(dark?.45:.22));
    }
    ALBEDO=paint*(1.-.13*rain);
    ROUGHNESS=.84-rain*.39-.21*relief;
    METALLIC=gold*.18;
    SPECULAR=.19;
}
