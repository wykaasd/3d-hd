// In Compatibility the GeometryInstance transparency property is ineffective.
// A view-space cutaway follows the actual projected torso, leaving shadows intact.
uniform vec3 hero_at;
uniform bool atlas = false;
uniform bool chamber = false;
uniform bool spirit = false;
uniform bool dark = false;
uniform float rain = 0.0;
float stipple(vec2 p) {
    return fract(52.9829189*fract(dot(floor(p),vec2(.06711056,.00583715))));
}
bool hidden_at(vec3 w, vec3 view_pos, vec3 player_view, vec2 px) {
    if (atlas) { return false; }
    if (chamber) {
        if ((spirit && w.z>18.0) || (!spirit && w.z<16.87 && w.y>3.95)) { return true; }
    }
    if(w.y<hero_at.y+.025 || view_pos.z<player_view.z-.12) {return false;}
    vec3 diff=view_pos-player_view*(view_pos.z/player_view.z);
    vec2 uv=diff.xy*clamp(player_view.z/view_pos.z,.8,4.);
    float veil=1.0-smoothstep(.83,1.37,length(uv*vec2(.76,.57)));
    float edge=1.0-smoothstep(2.7,5.0,length(uv*vec2(.85,.88)));
    float farfade=smoothstep(3.,8.,view_pos.z-player_view.z)*edge;
    return max(veil,farfade*.92)>stipple(px);
}
