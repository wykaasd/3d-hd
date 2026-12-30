// 云底和山脚使用同一片云纹。山脚按视线落到云层的交点取色，转动相机不会滑动。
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
vec3 cloud_sea(vec2 p, float t) {
    float bottom=cloud(p*vec2(.049,.131)+vec2(t*.36,0.));
    float curl=cloud(p*vec2(.113,.219)-vec2(t*.62,0.)+bottom);
    float fiber=cloud(p*vec2(.25,.67)+vec2(t,0.)+curl*.76);
    float veil=smoothstep(.21,.77,.55*bottom+.32*curl+.13*fiber);
    return mix(vec3(.47,.68,.727),vec3(.973,.979,.95),veil);
}
