#version 150
in vec2 texCoord;
in vec4 vertexColor;
out vec4 fragColor;
void main(){
    float sides=smoothstep(0.,.2,texCoord.x)*smoothstep(0.,.2,1.-texCoord.x);
    float fade=1.-smoothstep(.55,1.,texCoord.y);
    fragColor=vec4(vertexColor.rgb,vertexColor.a*sides*fade);
    if(fragColor.a<.004)discard;
}
