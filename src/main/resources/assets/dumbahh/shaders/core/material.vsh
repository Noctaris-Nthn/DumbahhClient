#version 150
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV1;
in vec3 Normal;
out vec2 uv;
out vec3 normal;
flat out int anchor;
flat out float charge;
void main(){gl_Position=ProjMat*ModelViewMat*vec4(Position,1);uv=UV0;normal=Normal;anchor=UV1.y==1?1:0;charge=float(UV1.x)/4.0;}
