shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D source : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
#include "res://world/cloud_sea.gdshaderinc"
#include "res://world/texels.gdshaderinc"
uniform int map_id=1;
uniform bool damp=false;
uniform bool night=false;
uniform bool red=false;
uniform bool spirit=false;
uniform bool overview=false;
uniform bool sidebar=false;
uniform float bloom=0.;
uniform float focus_depth=38.;
uniform float shafts=0.;
uniform float skylight=0.;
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
        if(map_id==1 && !night && world.y<.25) {
            vec3 ray=world-CAMERA_POSITION_WORLD;
            float k=(-4.18-CAMERA_POSITION_WORLD.y)/min(-.1,ray.y);
            vec2 under=texel_uv(CAMERA_POSITION_WORLD.xz+k*ray.xz);
            float height=world.y-.8*cloud(under*.41);
            float low=1.-smoothstep(-3.46,.13,height);
            tex=mix(tex,cloud_sea(under,TIME*.098),low);
        }
        if(map_id>=2 && map_id<=4) {
            // 远处水面沿山脚积雾，遮住岸外侧和岛岸交界处的硬折线。
            vec2 basin=abs(world.xz-vec2(45.,31.));
            float edge=max(basin.x/51.,basin.y/37.);
            float swathe=smoothstep(.87,1.31,edge+cloud(world.xz*.23)*.12);
            vec3 haze=night?vec3(.12,.241,.29):vec3(.795,.863,.833);
            float valley=1.-smoothstep(.0,9.,world.y);
            tex=mix(tex,haze,.87*swathe*valley);
        }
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
        vec3 mist=night?vec3(.17,.26,.36):vec3(.86,.89,.81);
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
        vec3 shine=(max(soft-.50,vec3(0.))*.26+halo*.43)*(night?.93:.64)*stage;
        float u=uv.x+uv.y*.32+CAMERA_POSITION_WORLD.x*.037;
        float beam=pow(.5+.5*sin(u*19.3+.8*sin(u*37.)),5.)*.58
                  +pow(.5+.5*sin(u*45.1),9.)*.2+.18;
        float fog=1.-smoothstep(.0,.7,uv.y);
        col+=tint*beam*shafts*fog*.079;
        float luma=dot(col,vec3(.213,.715,.072));
        col=mix(vec3(luma),col,skylight>0.?.965:1.035);
        // Cool the penumbra, let only the highlights turn amber.
        float shade=1.-smoothstep(.11,.56,luma);
        float sun=smoothstep(.56,.93,luma);
        // Lift only the sunlit end of the curve, preserving channel ratios.
        if(skylight>0.){
            col=(col-.415)*1.16+.419+shine*.70;
            float reflected=1.-smoothstep(8.,28.,delta);
            float sunlight=smoothstep(.49,.815,luma);
            col*=1.+(.105+.213*reflected)*sunlight;
        }
        else col=(col-.31)*(night?1.08:1.055)+.31+shine;
        col+=shade*(night?vec3(.020,.032,.068):vec3(.029,.065,.084));
        if(!night) col+=vec3(.039,.018,-.015)*sun;
        col*=1.-(night?.22:.19)*border;
        vec3 air=night?vec3(.06,.10,.19):vec3(.82,.94,1.);
        if(red) air=vec3(.20,.026,.058);
        if(spirit) air=vec3(.025,.16,.22);
        col=mix(col,air,.012+fog*(skylight>0.?.038:.065)+.048*border);
        if(damp) col=mix(col,vec3(.09,.15,.24),.035);
        col+=.39*vec3(.52,1.,.91)*bloom;
        // Bounce is strongest in the penumbra. Preserve the hue of sunlit plaster.
        float bounce=(1.-smoothstep(.18,.49,luma))*smoothstep(.02,.22,luma);
        col+=skylight*bounce*vec3(.04,.10,.14);
        float peak=max(col.r,max(col.g,col.b));
        float room=skylight>0.?.092:.11;
        if(peak>.89) col*=(.89+room*(1.-exp(-1./room*(peak-.89))))/peak;
        ALBEDO=col;
    }
    ALPHA=1.;
}
