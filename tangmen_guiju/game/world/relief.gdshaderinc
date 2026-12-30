// All slopes are evaluated at metric cell centres, never from screen-space
// derivatives of stepped albedo. They stay attached through pan and zoom.
vec2 joint_slope(vec2 cell, vec2 size_m, float height) {
    vec2 d=(.5-abs(cell-.5))*size_m*TEXEL_PER_M;
    vec2 edge=smoothstep(vec2(.0),vec2(.48),d)*(1.-smoothstep(vec2(.64),vec2(1.68),d));
    return sign(cell-.5)*edge*height;
}
vec3 face_slope(vec2 slope, bool top, bool end) {
    return top?vec3(slope.x,0.,slope.y):(end?vec3(0.,slope.y,slope.x):vec3(slope,0.));
}
vec3 tilt(vec3 normal, vec3 slope) {
    return normalize(normal+slope-normal*dot(normal,slope));
}
// Ordered coverage breaks only the inner edge. In clear plaster a full
// patch of the same warm paper colour survives around the window bays.
float bayer4(vec2 px){
    ivec2 p=ivec2(mod(floor(px),4.));
    float cell[16]=float[16](0.,8.,2.,10.,12.,4.,14.,6.,3.,11.,1.,9.,15.,7.,13.,5.);
    return (cell[p.y*4+p.x]+.5)/16.;
}
vec3 wall_ink(vec3 ink,vec2 q,vec2 rim,vec2 radius,float foot,float head,bool lime){
    float edge=min(rim.x,rim.y);
    float patch=min(6.,.4*min(radius.x,radius.y));
    float stipple=bayer4(q*TEXEL_PER_M);
    if(patch>1. && edge<patch && edge/patch<stipple) ink*=lime?.55:.49;
    if(edge<1.21 && patch>1.) ink*=vec3(.21,.145,.18);
    float top=head*TEXEL_PER_M;
    float bottom=foot*TEXEL_PER_M;
    if(top<5.+3.*stipple) ink*=vec3(.108,.083,.126);
    if(bottom<4.+2.*stipple) ink*=mix(vec3(.23,.15,.121),vec3(.31,.37,.14),step(.6,stipple));
    return ink;
}
