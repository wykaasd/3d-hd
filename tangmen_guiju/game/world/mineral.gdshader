shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_schlick_ggx;
#include "res://world/cover.gdshaderinc"

uniform bool spectral=false;
uniform bool pine=false;
uniform bool weathered=false;
uniform vec3 needles : source_color;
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
    float relief=0.;
    if(pine){
        if(tint.g>tint.r && base_h>1.8){
            float patch=stipple(floor((spot.xz+spot.y)*5.));
            paint=needles*(.37+grain*.21+.19*patch+.37*tint.g);
            paint*=vec3(.76,.86,.89);
        }else{ paint*=.68+.29*grain; }
    }else{
        // Hand-cut slate shingles follow the slope of each roof face.
        vec3 axis=abs((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
        bool slate=tint.b>tint.r*1.32 && tint.b>.13 && tint.g<.46 && axis.y>.32;
        if(slate){
            vec2 uv=(axis.x>axis.z?spot.zx:spot.xz)*vec2(3.9,2.8);
            uv.y+=spot.y*1.37;
            uv.x+=.5*mod(floor(uv.y),2.);
            vec2 tile=fract(uv);
            float ridge=smoothstep(.75,.96,tile.x);
            relief=step(.88,tile.y)+ridge*.46;
            paint*=(.77+.36*stipple(floor(uv))+.39*ridge)*(1.-.3*step(.92,tile.y));
            paint+=vec3(.043,.068,.079)*step(tile.y,.08);
        }else if(tint.r>tint.b*1.26 && tint.g<.52){
            float fiber=stipple(floor(vec2(spot.x+spot.z,spot.y)*vec2(24.,2.5)));
            paint*=.84+.24*fiber;
        }else{
            paint*=.88+.14*stipple(floor((spot.xy+spot.z)*6.));
        }
    }
    if(weathered){
        float v=dot(paint,vec3(.36,.53,.11));
        vec3 wood=mix(vec3(.18,.124,.087),vec3(.63,.48,.31),v);
        vec3 ash=mix(vec3(.17,.20,.21),vec3(.64,.61,.52),v);
        paint=mix(wood,ash,step(paint.r*.84,paint.b));
        paint*=.87+.21*grain;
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
    ROUGHNESS=.84-rain*.39-.21*relief;
    METALLIC=gold*.18;
    SPECULAR=.19;
}
