// Albedo details share one metric grid. Sample at cell centres so narrow
// grooves have the same weight on either side of a seam.
global uniform float TEXEL_PER_M;

vec2 texel_uv(vec2 metres) {
    return (floor(metres*TEXEL_PER_M)+.5)/TEXEL_PER_M;
}
vec3 texel_point(vec3 metres) {
    return (floor(metres*TEXEL_PER_M)+.5)/TEXEL_PER_M;
}
// Recover the supplied UV at the centre of a cell, including on a tapered
// waterfall or a skewed leaf card. The normal component drops out.
vec2 texel_flow(vec3 point,vec2 uv) {
    vec3 dx=dFdx(point), dy=dFdy(point);
    vec3 n=cross(dx,dy);
    vec3 gap=texel_point(point)-point;
    vec2 step_uv=vec2(dot(cross(gap,dy),n),dot(cross(dx,gap),n))/max(dot(n,n),1.e-20);
    return uv+dFdx(uv)*step_uv.x+dFdy(uv)*step_uv.y;
}
