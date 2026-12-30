shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D source : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform bool damp=false;
uniform bool night=false;
uniform bool red=false;
uniform bool spirit=false;
uniform float bloom=0.;
uniform float focus_depth=26.;
uniform float shafts=0.;
uniform vec3 tint : source_color;
void vertex() {
    POSITION = vec4(VERTEX.xy,1.,1.);
}
void fragment(){
    vec2 uv=SCREEN_UV;
    float z=textureLod(depth_tex,uv,0.).r;
    // Compatibility uses GL clip space. Reconstruct axial metres so that
    // changing the camera boom at a gate doesn't blur the actors.
    vec4 eye=INV_PROJECTION_MATRIX*vec4(vec3(uv,z)*2.-1.,1.);
    float depth=-eye.z/eye.w;
    float delta=depth-focus_depth;
    float blur=smoothstep(4.8,16.0,abs(delta));
    vec2 offset=(uv-vec2(.5,.415))*vec2(1.18,.95);
    float border=smoothstep(.27,.83,length(offset));
    float shift=smoothstep(.18,.55,abs(offset.y));
    float defocus=clamp(max(blur,shift*.86)+.13*border,0.,1.)*(delta>0.? .56 : .96);
    vec3 tex=textureLod(source,uv,0.).rgb;
    // A compact aperture kernel also works when the Compatibility screen
    // copy has no mip chain. Use screen fractions for resolution independence.
    vec3 soft=tex;
    vec3 halo=vec3(0.);
    vec2 step_uv=vec2(.5625,1.)*(.001+.0058*defocus);
    vec2 ray=vec2(1.,0.);
    for(int i=0;i<8;i++){
        vec3 far_tap=textureLod(source,uv+ray*step_uv,0.).rgb;
        vec3 near_tap=textureLod(source,uv+ray*step_uv*.48,0.).rgb;
        halo+=max(far_tap-.67,vec3(0.));
        soft+=near_tap+far_tap;
        ray=mat2(vec2(.707107,.707107),vec2(-.707107,.707107))*ray;
    }
    soft/=17.;
    halo*=.125;
    vec3 col=mix(tex,soft,defocus*.96);
    vec3 shine=(max(soft-.57,vec3(0.))*.26+halo*.43)*(night?1.:.35);
    // Backlit bands drift across the valley as the camera moves.
    float u=uv.x+uv.y*.32+CAMERA_POSITION_WORLD.x*.037;
    float beam=pow(.5+.5*sin(u*19.3+.8*sin(u*37.)),5.)*.58
              +pow(.5+.5*sin(u*45.1),9.)*.2+.18;
    float fog=1.-smoothstep(.0,.7,uv.y);
    col+=tint*beam*shafts*fog*.079;
    float luma=dot(col,vec3(.213,.715,.072));
    col=mix(vec3(luma),col,1.02);
    col=(col-.28)*(night?1.09:1.02)+.28+shine;
    col+=vec3(.021,.027,.062)*(1.-smoothstep(.02,.32,luma));
    col*=1.-(night?.22:.12)*border;
    vec3 shade=night?vec3(.06,.10,.19):vec3(.82,.94,1.);
    if(red){shade=vec3(.20,.026,.058);}
    if(spirit){shade=vec3(.025,.16,.22);}
    col=mix(col,shade,.014+fog*.074+.08*border);
    if(!night){col+=vec3(.032,.052,.064)*(1.-smoothstep(.11,.67,luma));}
    if(damp){col=mix(col,vec3(.09,.15,.24),.035);}
    col+=.39*vec3(.52,1.,.91)*bloom;
    // Roll off the shoulder in the same hue as the incident light.
    float peak=max(col.r,max(col.g,col.b));
    if(peak>.81) col*=(.81+.19*(1.-exp(-5.25*(peak-.81))))/peak;
    ALBEDO=col;
    ALPHA=1.;
}
