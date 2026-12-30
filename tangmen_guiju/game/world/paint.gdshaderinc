// Each map has four seven-colour ramps. The nearest swatch supplies the
// hue of the glaze. Retain the pigment of the original modelling kit.
uniform sampler2D pigments : source_color, filter_nearest, repeat_disable;
vec3 glaze(vec3 ink, float amount) {
    vec3 color=clamp(ink,vec3(0.),vec3(1.));
    float y=dot(color,vec3(.28,.58,.14));
    float ramp=color.g>color.r*1.06 && color.g>color.b*1.08 ? 2. :
        (color.r>color.b*1.29 ? (color.r>color.g*1.34?3.:1.) : 0.);
    float tone=floor(27.*y+.5)/27.;
    vec3 dye=texture(pigments,vec2((floor(6.*y+.5)+.5)/7.,(ramp+.5)*.25)).rgb;
    vec3 base=ink+vec3((tone-y)*.74);
    return mix(base,dye,amount);
}
