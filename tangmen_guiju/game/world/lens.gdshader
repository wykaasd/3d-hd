shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D source : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
#include "res://world/cloud_sea.gdshaderinc"
#include "res://world/texels.gdshaderinc"
uniform int map_id=1;
uniform vec3 district_origin;
uniform bool damp=false;
uniform float night=0.;
uniform bool red=false;
uniform bool spirit=false;
uniform bool overview=false;
uniform bool sidebar=false;
uniform float bloom=0.;
uniform float focus_depth=38.;
uniform float shafts=0.;
uniform float daylight=1.;
uniform vec3 tint : source_color;
void vertex() {
    POSITION = vec4(VERTEX.xy,1.,1.);
}
void fragment(){
    vec2 uv=SCREEN_UV;
    vec3 tex=textureLod(source,uv,0.).rgb;
    float z=textureLod(depth_tex,uv,0.).r;
    vec4 eye=INV_PROJECTION_MATRIX*vec4(vec3(uv,z)*2.-1.,1.);
    if(overview){
        vec3 world=(INV_VIEW_MATRIX*vec4(eye.xyz/eye.w,1.)).xyz;
        world-=district_origin;
        if(map_id==6) {
            // 血室与识海隔着同一道门槛，两边都要能看清。
            float beyond=1.-smoothstep(15.94,18.24,world.z);
            if(world.y<-1.) beyond=1.-smoothstep(10.,25.,world.z+4.*sin(world.x*.3));
            vec3 cool=vec3(.12,.36,.40)*dot(tex,vec3(.4,.45,.15));
            float luma=dot(tex,vec3(.34,.51,.15));
            vec3 river=mix(tex,vec3(.42,1.28,1.44)*luma,.78)+cool*.43;
            vec3 vault=mix(tex,vec3(1.49,.65,.62)*luma,.53);
            tex=mix(vault,river,beyond);
        }
        // No blur on landmarks. Mist only veils the unplayable outer band.
        vec2 box=sidebar?abs((uv-vec2(.402,.514))/vec2(.40,.438)):abs((uv-.5)/.511);
        float rim=smoothstep(.81,1.16,max(box.x,box.y));
        vec3 mist=mix(vec3(.86,.89,.81),vec3(.17,.26,.36),night);
        ALBEDO=mix(tex,mist,.55*rim)*(1.-.31*rim);
    }else{
        // Compatibility uses GL clip space. Axial distances are in metres.
        float delta=-eye.z/eye.w-focus_depth;
        vec2 offset=(uv-vec2(.5,.55))*vec2(1.18,.95);
        float border=smoothstep(.28,.82,length(offset));
        // Keep the actor and its immediate neighbours clear of bloom/blur.
        float stage=smoothstep(1.35,4.55,abs(delta));
        float shift=smoothstep(.12,.38,abs(offset.y));
        float blur=smoothstep(3.9,15.,abs(delta));
        float defocus=clamp(max(blur,shift*.85)+.13*border,0.,1.)*stage;
        defocus*=delta>0.?.55:1.;
        vec3 soft=tex;
        vec3 halo=vec3(0.);
        vec2 step_uv=vec2(.5625,1.)*(.0011+(delta<0.?.0082:.0057)*defocus);
        vec2 ray=vec2(1.,0.);
        for(int i=0;i<8;i++){
            vec3 far_tap=textureLod(source,uv+ray*step_uv,0.).rgb;
            vec3 near_tap=textureLod(source,uv+ray*step_uv*.48,0.).rgb;
            halo+=max(far_tap-.60,vec3(0.));
            soft+=near_tap+far_tap;
            ray=mat2(vec2(.707107,.707107),vec2(-.707107,.707107))*ray;
        }
        soft/=17.;
        halo*=.125;
        vec3 col=mix(tex,soft,defocus);
        vec3 shine=(max(soft-.50,vec3(0.))*.26+halo*.43)*mix(.64,.93,night)*stage;
        float u=uv.x+uv.y*.32+CAMERA_POSITION_WORLD.x*.037;
        float beam=pow(.5+.5*sin(u*19.3+.8*sin(u*37.)),5.)*.58
                  +pow(.5+.5*sin(u*45.1),9.)*.2+.18;
        float fog=1.-smoothstep(.0,.7,uv.y);
        // Keep the sun shafts in the distant mist, away from the dark
        // cavities in the hero plane. The environment supplies the shoulder.
        float far_air=smoothstep(4.,31.,delta);
        col+=tint*beam*shafts*fog*.056*far_air;
        float luma=dot(col,vec3(.213,.715,.072));
        col=mix(vec3(luma),col,mix(1.055,1.08,daylight));
        float lit=smoothstep(.38,.84,luma);
        vec3 shadow=mix(vec3(.018,.009,.013),vec3(.009,.014,.037),night);
        float near_ink=1.-smoothstep(.0,.40,luma);
        col=mix(col,shadow,near_ink*mix(.56,.27,night)*(1.-.76*far_air));
        col+=mix(.48,.8,night)*shine;
        col+=vec3(.041,.023,.0)*lit*daylight;
        col*=1.-mix(.19,.22,night)*border;
        if(damp) col=mix(col,vec3(.09,.15,.24),.024);
        col+=.39*vec3(.52,1.,.91)*bloom;
        ALBEDO=max(col,vec3(0.));
    }
    ALPHA=1.;
}
