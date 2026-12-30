shader_type spatial;
render_mode cull_disabled,unshaded,fog_disabled;
uniform int map_id=1;
uniform bool spirit=false;
varying vec2 pos;
float noise_hash(vec2 p) {
    vec3 a=fract(p.xyx*vec3(.1031,.1030,.0973));
    a+=dot(a,a.zyx+31.32);
    return fract((a.x+a.y)*a.z);
}
float cloud(vec2 p) {
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(noise_hash(i),noise_hash(i+vec2(1.,0.)),f.x),mix(noise_hash(i+vec2(0.,1.)),noise_hash(i+1.),f.x),f.y);
}
void vertex(){pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
    vec2 p=floor(pos*17.)/17.;
    float t=TIME*.098;
    float cloud_a=cloud(p*.13+vec2(t,0.));
    float cloud_b=cloud(p*vec2(.38,.63)-vec2(t,0.));
    float ripple=cloud(p*vec2(.49,4.01)+cloud_a*.56+vec2(t,-t*1.2));
    float shard=cloud(p*vec2(.88,7.01)-t);
    float mist=cloud_a*.65+cloud_b*.35;
    vec3 color=mix(vec3(.023,.080,.112),vec3(.120,.27,.293),mist);
    if(map_id==2 || map_id==4 || map_id==3){
        color=mix(vec3(.020,.124,.165),vec3(.148,.346,.349),cloud_a*.45+ripple*.34+shard*.21);
        color+=vec3(.082,.18,.159)*smoothstep(.75,.9,ripple)*step(.56,shard);
    }
    if(map_id==5) {
        vec2 brick=fract(p*vec2(.62,1.3));
        color=mix(vec3(.018,.028,.045),vec3(.116,.175,.178),mist)*(.75+.25*step(.044,min(brick.x,brick.y)));
    }
    if(map_id==6){
        color=mix(vec3(.053,.018,.034),vec3(.257,.037,.054),mist*.56+ripple*.24+shard*.20);
        if(spirit){
            color=mix(vec3(.016,.048,.094),vec3(.073,.29,.29),pow(mist,1.6));
            color+=vec3(.48,.93,.87)*step(.9977,noise_hash(floor(pos*5.)))*(.46+.41*sin(TIME*1.22+p.x*4.));
        }
    }
    ALBEDO=color;
}
