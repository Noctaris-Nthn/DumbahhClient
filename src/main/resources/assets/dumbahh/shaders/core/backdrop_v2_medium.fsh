#version 330
uniform sampler2D Sampler0;
in vec2 uv;
in vec2 localUV;
flat in float radiusPixels;
in vec4 tint;
out vec4 fragColor;
void main() {
    vec2 texel=1.0/vec2(textureSize(Sampler0,0));
    vec2 size=1.0/max(fwidth(localUV),vec2(0.00001));
    float radius=min(radiusPixels,min(size.x,size.y)*0.5);
    vec2 p=(localUV-0.5)*size;
    vec2 q=abs(p)-size*0.5+radius;
    float d=length(max(q,0.0))+min(max(q.x,q.y),0.0)-radius;
    float coverage=1.0-smoothstep(-0.8,0.8,d);
    // Analytic normal stays stable at panel edges and rounded corners.
    vec2 outward;
    if(max(q.x,q.y)>0.0) outward=normalize(max(q,0.0)+vec2(0.00001))*sign(p);
    else outward=(q.x>q.y)?vec2(sign(p.x),0.0):vec2(0.0,sign(p.y));
    outward.y=-outward.y;
    float edge=exp(-max(-d,0.0)/20.0);
    vec2 ripple=vec2(sin(localUV.y*10.0+localUV.x*3.0),
                     cos(localUV.x*9.0-localUV.y*3.0))*1.2;
    vec2 centre=clamp(uv+(outward*(13.0*edge)+ripple)*texel,texel,1.0-texel);
    if(coverage<=0.0) discard;
    // Gaussian paired-linear taps sample adjacent physical pixels. Keeping the
    // spacing at one texel avoids the grid/ghosting of large sparse tap steps.
    // Medium: 49 samples. The source sampler is LINEAR.
    const float offsets[7]=float[7](-5.319850667,-3.382226212,-1.448740395,0.000000000,1.448740395,3.382226212,5.319850667);
    const float weights[7]=float[7](0.039722540,0.131039984,0.254198599,0.150077755,0.254198599,0.131039984,0.039722540);
    vec4 colour=vec4(0.0);
    for(int y=0;y<7;y++) {
        for(int x=0;x<7;x++) {
            vec2 sampleUV=clamp(centre+vec2(offsets[x],offsets[y])*texel,texel,1.0-texel);
            colour+=texture(Sampler0,sampleUV)*weights[x]*weights[y];
        }
    }
    fragColor=vec4(colour.rgb*tint.rgb,tint.a*coverage);
}
