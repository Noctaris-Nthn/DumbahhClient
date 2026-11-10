#version 330
uniform sampler2D Sampler0;
in vec2 texCoord0;
in vec4 vertexColor;
out vec4 fragColor;
void main() {
    // A small paired-linear Gaussian softens the three supplied backdrops.
    // The texture remains original on disk and the filter uses nine taps.
    vec2 texel=1.0/vec2(textureSize(Sampler0,0));
    const float offsets[3]=float[3](-1.292,0.0,1.292);
    const float weights[3]=float[3](0.341,0.318,0.341);
    vec4 colour=vec4(0.0);
    for(int y=0;y<3;y++)for(int x=0;x<3;x++) {
        vec2 uv=clamp(texCoord0+vec2(offsets[x],offsets[y])*texel,texel*.5,vec2(1.0)-texel*.5);
        colour+=texture(Sampler0,uv)*weights[x]*weights[y];
    }
    fragColor=colour*vertexColor;
}
