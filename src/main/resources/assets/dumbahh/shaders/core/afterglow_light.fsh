#version 150
uniform sampler2D Sampler0;
in vec2 texCoord;
in vec4 vertexColor;
out vec4 fragColor;
void main(){
 vec2 p=(texCoord-.5)*2.;float r=dot(p,p);
 float halo=exp(-r*4.5)*(1.-smoothstep(.55,1.,r));
 float core=exp(-r*45.);
 vec3 colour=mix(vertexColor.rgb,vec3(1.),core);
 float alpha=(halo*.65+core*.85)*vertexColor.a*texture(Sampler0,vec2(.5)).a;
 if(alpha<.002)discard;
 fragColor=vec4(colour,alpha);
}
