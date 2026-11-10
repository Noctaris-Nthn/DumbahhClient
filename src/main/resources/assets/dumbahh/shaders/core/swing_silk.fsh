#version 150
uniform sampler2D Sampler0;
in vec4 vertexColor;
in vec2 texCoord;
in vec3 parameters;
in float rim;
out vec4 fragColor;
void main(){
 vec4 skin=texture(Sampler0,texCoord);
 vec2 stepUV=max(fwidth(texCoord)*1.4,vec2(.00001));
 float edge=1.-min(min(texture(Sampler0,texCoord+vec2(stepUV.x,0)).a,texture(Sampler0,texCoord-vec2(stepUV.x,0)).a),min(texture(Sampler0,texCoord+vec2(0,stepUV.y)).a,texture(Sampler0,texCoord-vec2(0,stepUV.y)).a));
 edge=max(edge,rim*.7);
 vec3 tint=vertexColor.rgb;
 vec3 base=mix(vec3(1.),skin.rgb,parameters.z)*tint;
 vec3 highlight=mix(tint,vec3(1.),.25);
 vec3 rgb=mix(base*.45,highlight,edge*.95)+highlight*parameters.y*(.12+edge*1.5);
 float alpha=skin.a*vertexColor.a*(.3+edge*3.5);
 if(alpha<.002)discard;
 fragColor=vec4(rgb,alpha);
}
