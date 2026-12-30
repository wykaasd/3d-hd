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
// Foot damp and eave shade use the height of the whole wall, including
// window returns. A cut in a panel must not create another tide line.
vec3 patina(vec3 ink,float foot,float head,float streak,float fleck,float moss) {
    float damp=1.-smoothstep(.04,.61+.35*streak,foot+.11*fleck);
    float stain=damp*(.67+.19*streak+.14*fleck);
    vec3 tones=mix(vec3(.70,.69,.74),vec3(.51,.64,.54),moss);
    ink*=mix(vec3(1.),tones,stain);
    float eave=(1.-smoothstep(.04,.68,head)) * smoothstep(-.20,.0,head);
    return ink*mix(vec3(1.),vec3(.64,.69,.76),eave);
}
