#version 330
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
in vec3 Position;
in vec4 Color;
in vec2 UV0;
out vec2 uv;
out vec2 localUV;
flat out float radiusPixels;
out vec4 tint;
void main() {
    gl_Position=ProjMat*ModelViewMat*vec4(Position,1.0);
    uv=UV0;
    // RGB carries panel-local coordinates and the physical corner radius.
    localUV=Color.rg;
    radiusPixels=Color.b*255.0;
    tint=ColorModulator;
}
