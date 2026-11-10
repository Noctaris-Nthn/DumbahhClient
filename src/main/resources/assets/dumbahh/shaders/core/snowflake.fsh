#version 150
uniform sampler2D Sampler0;
in vec4 vertexColor;
in vec2 uv;
out vec4 fragColor;
void main(){fragColor=texture(Sampler0,uv)*vertexColor;if(fragColor.a<.004)discard;}
