#version 330
uniform sampler2D Sampler0;
in vec2 uv;
in vec4 tint;
out vec4 fragColor;
void main(){
    vec2 pixel=1.0/vec2(textureSize(Sampler0,0));
    vec4 col=vec4(0.0); float sum=0.0;
    for(int y=-5;y<=5;y++) for(int x=-5;x<=5;x++){
        float weight=exp(-float(x*x+y*y)/12.5);
        col+=texture(Sampler0,clamp(uv+vec2(x,y)*pixel,0.0,1.0))*weight; sum+=weight;
    }
    fragColor=(col/sum)*tint;
}
