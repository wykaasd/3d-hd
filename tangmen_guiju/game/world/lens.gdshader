shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform sampler2D source : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform bool damp=false;
uniform bool night=false;
uniform bool red=false;
uniform bool spirit=false;
uniform float bloom=0.;
void vertex() {
    POSITION = vec4(VERTEX.xy,1.,1.);
}
void fragment(){
    vec2 uv=SCREEN_UV;
    vec2 focus=vec2(.5,.413);
    float defocus=smoothstep(.169,.47,abs(uv.y-focus.y))*.90;
    float radial=length((uv-focus)*vec2(1.21,.91));
    float border=smoothstep(.23,.88,radial);
    float blend=clamp(defocus+.36*border,0.,1.);
    vec3 tex=textureLod(source,uv,0.).rgb;
    vec3 soft=textureLod(source,uv,2.4).rgb;
    vec3 col=mix(tex,soft,blend*.77);
    float luma=dot(col,vec3(.213,.715,.072));
    col=col*(1.064+.04*luma)-.013;
    col+=max(soft-.49,vec3(0.))*.23;
    col*=1.-.32*border;
    vec3 shade=vec3(.032,.095,.113);
    if(red){shade=vec3(.122,.024,.036);}
    if(spirit){shade=vec3(.02,.142,.168);}
    float haze=(1.-smoothstep(.02,.35,uv.y))*(night?.23:.19);
    col=mix(col,shade,.021+haze+.08*border);
    if(damp){col=mix(col,vec3(.048,.14,.18),.09);}
    col+=.48*vec3(.52,1.,.91)*bloom;
    ALBEDO=col;
    ALPHA=1.;
}
