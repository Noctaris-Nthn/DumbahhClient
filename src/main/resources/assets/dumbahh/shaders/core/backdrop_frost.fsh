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
    float edge=exp(-max(-d,0.0)/9.0);
    vec2 ripple=vec2(0.0);
    vec2 centre=clamp(uv+(outward*(3.5*edge)+ripple)*texel,texel,1.0-texel);
    if(coverage<=0.0) discard;
    // Denser Gaussian sampling produces a more diffuse frosted surface.
    // Each linear tap combines adjacent texels; no spaced sampling grid.
    const float offsets[13]=float[13](-11.386985824,-9.406126897,-7.425557483,-5.445220765,-3.465057055,-1.485004498,0.000000000,1.485004498,3.465057055,5.445220765,7.425557483,9.406126897,11.386985824);
    const float weights[13]=float[13](0.011717645,0.026918619,0.052777441,0.088315322,0.126131344,0.153749662,0.080779934,0.153749662,0.126131344,0.088315322,0.052777441,0.026918619,0.011717645);
    vec4 colour=vec4(0.0);
    for(int y=0;y<13;y++) {
        for(int x=0;x<13;x++) {
            vec2 sampleUV=clamp(centre+vec2(offsets[x],offsets[y])*texel,texel,1.0-texel);
            colour+=texture(Sampler0,sampleUV)*weights[x]*weights[y];
        }
    }
    fragColor=vec4(colour.rgb*tint.rgb,tint.a*coverage);
}
