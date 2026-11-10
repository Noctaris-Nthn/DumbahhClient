#version 330
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
uniform sampler2D Sampler0;
in float sphericalVertexDistance;
in float cylindricalVertexDistance;
in vec4 vertexColor;
in vec2 texCoord0;
out vec4 fragColor;
void main() {
    // Integrate coverage over the screen pixel when a high-resolution glyph is reduced.
    vec2 dx=dFdx(texCoord0),dy=dFdy(texCoord0);
    float coverage=0.0;
    for(int y=0;y<3;y++)for(int x=0;x<3;x++)
        coverage+=texture(Sampler0,texCoord0+dx*(float(x)-1.0)/3.0+dy*(float(y)-1.0)/3.0).r;
    coverage/=9.0;
    // Coverage belongs in alpha, not RGB as well: squaring it erases thin strokes.
    vec4 color=vertexColor*ColorModulator;
    color.a*=coverage;
    if(color.a<0.005)discard;
    fragColor=apply_fog(color,sphericalVertexDistance,cylindricalVertexDistance,
        FogEnvironmentalStart,FogEnvironmentalEnd,FogRenderDistanceStart,FogRenderDistanceEnd,FogColor);
}
