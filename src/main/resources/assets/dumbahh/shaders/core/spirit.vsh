#version 150
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV1;
in ivec2 UV2;
in vec3 Normal;
out vec4 vertexColor;
out vec2 texCoord;
out vec3 parameters;
out float rim;
void main(){
  gl_Position=ProjMat*ModelViewMat*vec4(Position,1.0);
  vertexColor=Color*ColorModulator;
  texCoord=UV0;
  parameters=vec3(UV1.x,UV1.y,UV2.x)/32767.0;
  vec3 viewPosition=(ModelViewMat*vec4(Position,1.0)).xyz;
  vec3 normal=normalize(mat3(ModelViewMat)*Normal);
  rim=pow(1.0-abs(dot(normal,normalize(-viewPosition))),3.0);
}
