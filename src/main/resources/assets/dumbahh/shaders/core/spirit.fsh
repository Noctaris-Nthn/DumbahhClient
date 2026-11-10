#version 150
uniform sampler2D Sampler0;
uniform sampler2D Dissolve;
in vec4 vertexColor;
in vec2 texCoord;
in vec3 parameters;
in float rim;
out vec4 fragColor;
void main(){
  vec4 skin=texture(Sampler0,texCoord);
  float noise=texture(Dissolve,texCoord).r;
  float dissolve=parameters.x;
  float coverage=1.0-smoothstep(noise-0.035,noise+0.035,dissolve);
  if(dissolve<0.001)coverage=1.0;
  float edge=(1.0-smoothstep(0.0,0.085,abs(noise-dissolve)))*step(0.005,dissolve);
  vec3 base=mix(vec3(1.0),skin.rgb,parameters.z)*vertexColor.rgb;
  base+=vertexColor.rgb*parameters.y*(0.12+rim*.5+edge*1.5);
  float alpha=skin.a*vertexColor.a*coverage;
  if(alpha<0.004)discard;
  fragColor=vec4(base,alpha);
}
