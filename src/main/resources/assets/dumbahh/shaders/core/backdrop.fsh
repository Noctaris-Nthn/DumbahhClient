#version 330
uniform sampler2D Sampler0;
in vec2 uv;
in vec4 tint;
out vec4 fragColor;
void main(){
    vec2 px=1.0/vec2(textureSize(Sampler0,0));
    // Nine bilinear samples cover a contiguous Gaussian footprint.
    const float o=1.3333333;
    const float c=0.29411765;
    const float s=0.35294118;
    vec4 color=texture(Sampler0,uv)*(c*c);
    color+=(texture(Sampler0,clamp(uv+vec2(o*px.x,0.0),0.0,1.0))+texture(Sampler0,clamp(uv-vec2(o*px.x,0.0),0.0,1.0)))*(c*s);
    color+=(texture(Sampler0,clamp(uv+vec2(0.0,o*px.y),0.0,1.0))+texture(Sampler0,clamp(uv-vec2(0.0,o*px.y),0.0,1.0)))*(c*s);
    color+=(texture(Sampler0,clamp(uv+vec2(o*px.x,o*px.y),0.0,1.0))+texture(Sampler0,clamp(uv+vec2(o*px.x,-o*px.y),0.0,1.0))+texture(Sampler0,clamp(uv+vec2(-o*px.x,o*px.y),0.0,1.0))+texture(Sampler0,clamp(uv-vec2(o*px.x,o*px.y),0.0,1.0)))*(s*s);
    fragColor=color*tint;
}
