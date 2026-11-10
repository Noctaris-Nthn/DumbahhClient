#version 150
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
in vec3 Position;
in vec2 UV0;
in vec4 Color;
out vec4 vertexColor;
out vec2 uv;
out vec3 worldPosition;
void main() {
  gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);
  vertexColor = Color * ColorModulator;
  uv = UV0;
  worldPosition = Position;
}
