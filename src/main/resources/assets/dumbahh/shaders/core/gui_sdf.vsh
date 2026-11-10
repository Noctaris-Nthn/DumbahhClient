#version 330
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV1;
in ivec2 UV2;
out vec2 uv;
out vec4 tint;
flat out vec2 extent;
flat out float radius;
flat out int material;
flat out float angle;
void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
    uv = UV0; tint = Color * ColorModulator;
    extent = vec2(UV1) / 8.0;
    radius = float(UV2.x) / 16.0;
    material = UV2.y / 1024;
    angle = float(UV2.y % 1024) / 1024.0 * 6.2831853;
}
