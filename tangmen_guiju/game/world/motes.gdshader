shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,fog_disabled,blend_add;
uniform int mode=0;
uniform float clock=0.;
uniform vec3 glow : source_color = vec3(.98,.72,.29);
varying float dim;
void vertex() {
    float seed=INSTANCE_CUSTOM.x;
    float scale=INSTANCE_CUSTOM.y;
    float rate=INSTANCE_CUSTOM.z;
    float angle=INSTANCE_CUSTOM.w*6.283;
    vec3 world=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
    float duty=fract(seed+clock*(.082+.10*rate));
    vec2 size=vec2(.024+.041*scale);
    dim=smoothstep(0.,.21,duty)*(1.-smoothstep(.66,1.,duty));
    if(mode==5){
        float phase=fract(seed+clock*(1.4+rate*.49));
        world.y+=8.-phase*12.;
        world.x-=phase*1.76;
        size=vec2(.018,.31+.34*rate);
        dim=.27*smoothstep(0.,.11,phase)*(1.-smoothstep(.8,1.,phase));
    } else {
        float speed=mode==2 ? 3.5 : .94;
        world.x+=sin(clock*speed+angle)*(.31+scale);
        world.z+=cos(clock+angle)*.44;
        world.y+=(duty-.5)*(mode==2?5.:3.6);
        if(mode==3 || mode==1 || mode==6) size*=1.37;
        dim*=.6+.4*sin(clock*2.75+seed*14.);
    }
    vec2 delta=VERTEX.xy*size;
    if(mode==5){delta.x+=delta.y*.184;}
    vec4 eye=VIEW_MATRIX*vec4(world,1.);
    eye.xy+=delta;
    POSITION=PROJECTION_MATRIX*eye;
}
void fragment(){
    ALBEDO=glow;
    ALPHA=dim;
}
