#version 330
in vec2 uv;
in vec4 tint;
flat in vec2 extent;
flat in float radius;
flat in int material;
flat in float angle;
out vec4 fragColor;

float segment(vec2 p, vec2 a, vec2 b) {
    vec2 pa=p-a, ba=b-a;
    return length(pa-ba*clamp(dot(pa,ba)/dot(ba,ba),0.0,1.0));
}
void main() {
    // LiquidGlassV2 uses one antialiased SDF surface per element. The phase is
    // packed in the existing angle field, so highlights move without a new
    // uniform, a texture download, or per-control framebuffer captures.
    if((material >= 24 && material <= 27) || material == 29) {
        vec2 p=(uv-0.5)*extent;
        float r=min(radius,min(extent.x,extent.y)*0.5);
        vec2 q=abs(p)-extent*0.5+r;
        float d=length(max(q,0.0))+min(max(q.x,q.y),0.0)-r;
        float aa=max(fwidth(d),0.3);
        float coverage=1.0-smoothstep(-aa,aa,d);
        float depth=max(-d,0.0);
        float rim=1.0-smoothstep(0.3,1.65,depth);
        float inner=exp(-pow((depth-2.7)/1.25,2.0));
        float bevel=exp(-depth/5.5);
        // The upper half of the packed phase denotes V2 Accent mode.
        bool useAccent=angle>=3.1410;
        float shineAngle=(useAccent?angle-3.14159265:angle)*2.0;
        float edgeAngle=atan((uv.y-0.5)*1.25,uv.x-0.5);
        float travelling=pow(max(0.0,cos(edgeAngle-shineAngle)),8.0);
        float rainbow=0.5+0.5*sin(edgeAngle*2.0+shineAngle);
        vec3 edgeColour=mix(vec3(0.47,0.90,1.0),vec3(0.83,0.72,1.0),rainbow);
        edgeColour=mix(edgeColour,vec3(1.0),0.45+0.45*travelling);
        if(useAccent)edgeColour=mix(tint.rgb,vec3(1.0),0.22+0.35*travelling);
        // A soft, moving diagonal reflection gives the pane an always-on shine.
        float sweepCentre=0.65+0.9*sin(shineAngle);
        float sweep=exp(-pow((uv.x+0.35*uv.y-sweepCentre)/0.12,2.0));
        float quiet=material==29?0.22:1.0;
        float panel=material==24?1.0:0.72;
        float edgeLight=quiet*(rim*(0.50+0.38*travelling)+inner*0.22+bevel*0.14);
        float sheen=quiet*panel*(0.035+0.10*sweep)*(1.0-0.35*uv.y);
        float added=clamp(edgeLight+sheen,0.0,0.94);
        vec3 colour=mix(tint.rgb,edgeColour,clamp(edgeLight+sheen*0.65,0.0,0.95));
        float alpha=(tint.a+added*(1.0-tint.a))*coverage;
        fragColor=vec4(colour,alpha);return;
    }
    if(material==28) {
        // One large SDF halo instead of stacked pixel-sized outlines.
        vec2 p=(uv-0.5)*extent;
        vec2 innerExtent=max(extent-vec2(12.0),vec2(1.0));
        float r=min(max(radius-6.0,0.0),min(innerExtent.x,innerExtent.y)*0.5);
        vec2 q=abs(p)-innerExtent*0.5+r;
        float d=length(max(q,0.0))+min(max(q.x,q.y),0.0)-r;
        float outside=max(d,0.0);
        // Keep the halo near the rim, rather than tinting the whole glass pane.
        // Smooth Gaussian-like falloff replaces the tight, hard-edged halo.
        float halo=exp(-outside*outside/14.0)*(1.0-smoothstep(4.25,6.0,outside))*smoothstep(-4.0,0.0,d);
        fragColor=vec4(tint.rgb,tint.a*halo);return;
    }
    if(material < 2 || material == 22) {
        vec2 p=(uv-0.5)*extent;
        float r=min(radius,min(extent.x,extent.y)*0.5);
        vec2 q=abs(p)-extent*0.5+r;
        float d=length(max(q,0.0))+min(max(q.x,q.y),0.0)-r;
        float aa=max(fwidth(d),0.3);
        float alpha=(1.0-smoothstep(-aa,aa,d))*tint.a;
        if(material==22) alpha*=smoothstep(-1.0-aa,-1.0+aa,d);
        vec3 rgb=tint.rgb;
        if(material==1) {
            // Smooth reflections are computed per fragment, with no texture overlay.
            float depth=max(-d,0.0);
            float top=(1.0-uv.y)*(1.0-uv.y);
            float rim=1.0-smoothstep(0.5,1.8,depth);
            float bevel=1.0-smoothstep(0.0,5.0,depth);
            float highlight=0.07+0.17*top;
            // Composite the rim into the same fragment as the translucent fill.
            float rimAlpha=rim*highlight*(1.0-smoothstep(-aa,aa,d));
            float fillAlpha=alpha;
            alpha=clamp(rimAlpha+fillAlpha*(1.0-rimAlpha),0.0,1.0);
            vec3 surface=mix(tint.rgb,vec3(0.84,0.91,1.0),0.035*top+0.02*bevel);
            rgb=(surface*fillAlpha*(1.0-rimAlpha)+vec3(0.92,0.96,1.0)*rimAlpha)/max(alpha,0.0001);
        }
        fragColor=vec4(rgb,alpha);return;
    }
    vec2 p=(uv-0.5)*2.0;
    if(material==23) { // Smooth radial pointer glow; bounded by the submitted quad.
        float d=length(p);
        float core=exp(-3.5*d*d);
        float fade=1.0-smoothstep(0.72,1.0,d);
        fragColor=vec4(tint.rgb,tint.a*core*fade);return;
    }
    if(material==12) {
        float ax=abs(p.x);
        float upper=-0.9+ax*0.5;
        float lower=0.9-ax*0.5;
        float d=max(ax-0.9,max(upper-p.y,p.y-lower));
        float aa=max(fwidth(d),0.008);
        float cover=1.0-smoothstep(-aa,aa,d);
        float top=1.0-smoothstep(-aa,aa,p.y+ax*0.5);
        vec3 side=tint.rgb*(p.x<0.0?0.64:0.43);
        vec3 col=mix(side,tint.rgb,top);
        float rim=1.0-smoothstep(0.0,0.045,abs(p.y+ax*0.5));
        col+=rim*0.045;
        fragColor=vec4(col,tint.a*cover);return;
    }
    if(material==11) {
        float r=length(p);
        float aa=max(fwidth(r),0.008);
        float core=1.0-smoothstep(0.045-aa,0.045+aa,r);
        float halo=(exp(-r*r*22.0)*0.32+exp(-r*r*5.0)*0.08)*radius;
        float fade=1.0-smoothstep(0.72,1.0,r);
        fragColor=vec4(mix(tint.rgb,vec3(1.0,1.0,0.91),core*0.85),
            clamp(core+halo,0.0,1.0)*tint.a*fade);return;
    }
    if(material==9) {
        float left=segment(p,vec2(-0.48,-0.40),vec2(-0.02,0.43))-0.105;
        float right=segment(p,vec2(0.50,-0.40),vec2(-0.02,0.43))-0.105;
        float d=min(left,right),aa=max(fwidth(d),0.01);
        float opacity=1.0-smoothstep(-aa,aa,d);
        vec3 col=tint.rgb*(left<right?0.79:1.0);
        fragColor=vec4(col,tint.a*opacity);return;
    }
    p=mat2(cos(angle),-sin(angle),sin(angle),cos(angle))*p;
    if(material>=17 && material<=21) {
        float d;
        float detail=0.0;
        if(material==17) {
            vec2 q=abs(p);
            d=(sqrt(q.x)+sqrt(q.y)-sqrt(0.78))*0.38;
            detail=1.0-smoothstep(0.0,0.25,length(p));
        } else if(material==18) {
            d=(abs(p.x)*1.25+abs(p.y)*0.8-0.56)*0.7;
            detail=step(p.x,0.0)*0.3+step(p.y,0.0)*0.1;
        } else if(material==19) {
            vec2 q=vec2(p.x*1.6,-p.y*1.6+0.2);
            float b=dot(q,q)-1.0;
            d=(b*b*b-q.x*q.x*q.y*q.y*q.y)*0.18;
            detail=clamp(-p.x-p.y,0.0,1.0)*0.2;
        } else if(material==20) {
            float a=atan(p.y,p.x);
            a=mod(a+0.5235988,1.0471976)-0.5235988;
            vec2 q=vec2(cos(a),sin(a))*length(p);
            d=segment(q,vec2(0.0),vec2(0.72,0.0))-0.025;
            d=min(d,segment(q,vec2(0.39,0.0),vec2(0.54,0.15))-0.022);
            d=min(d,segment(q,vec2(0.39,0.0),vec2(0.54,-0.15))-0.022);
        } else {
            d=length(vec2(p.x*2.4,p.y))-.66;
            d=max(d,-p.y-.58+abs(p.x)*.65);
            detail=step(0.0,p.x)*.35;
        }
        float aa=max(fwidth(d),0.002);
        float core=1.0-smoothstep(-aa,aa,d);
        float halo=exp(-max(d,0.0)*28.0)*radius*.2;
        float edge=1.0-smoothstep(.85,1.0,max(abs(p.x),abs(p.y)));
        vec3 col=mix(tint.rgb,tint.rgb*.55+vec3(.45),detail);
        fragColor=vec4(col,(core+halo*(1.0-core))*tint.a*edge);
        return;
    }
    if(material==10) { // cracked heart silhouette, antialiased with a fine lavender edge
        vec2 q=vec2(p.x*1.55,-p.y*1.55+0.15);
        float b=dot(q,q)-1.0;
        float f=b*b*b-q.x*q.x*q.y*q.y*q.y;
        float aa=max(fwidth(f),0.003);
        float silhouette=1.0-smoothstep(-aa,aa,f);
        float crack=min(segment(p,vec2(0.0,-0.65),vec2(-0.09,-0.20)),
                        segment(p,vec2(-0.09,-0.20),vec2(0.08,0.02)));
        crack=min(crack,segment(p,vec2(0.08,0.02),vec2(-0.06,0.25)));
        crack=min(crack,segment(p,vec2(-0.06,0.25),vec2(0.0,0.7)));
        float gap=smoothstep(0.013,0.032,crack);
        float rim=smoothstep(-aa*3.0,-aa*0.4,f);
        vec3 col=mix(tint.rgb,vec3(0.81,0.68,0.89),max(rim*0.7,(1.0-gap)*0.8));
        float halo=exp(-max(f,0.0)*7.0)*(1.0-silhouette)*radius*0.16;
        halo*=1.0-smoothstep(0.8,1.0,max(abs(p.x),abs(p.y)));
        fragColor=vec4(col,tint.a*(silhouette*gap+halo));return;
    }
    float d=0.0;
    if(material==2) d=length(p)-0.055;
    else if(material==13) { // tapered petal, distinct from a circular spark
        d=length(vec2(p.x*1.8,p.y*.85))-0.48;
        d=max(d,-p.y-.36+abs(p.x)*.7);
    }
    else if(material==14) { // crisp square fragment
        d=max(abs(p.x),abs(p.y))-.30;
    }
    else if(material==15) { // readable comet head, with the shared bounded halo
        d=length(p)-.22;
    }
    else if(material==16) { // solid tapered crystal shard
        d=abs(p.x)*.85+abs(p.y)*.48-.25;
    }
    else if(material==3) { // an offset crescent, with tapered horns
        float outer=length(p)-0.42;
        float inner=length(p-vec2(0.19,-0.10))-0.38;
        d=max(outer,-inner);
    }
    else if(material==4) { // luminous four-point shard
        p=abs(p);d=(p.x+p.y)*0.5-0.06;
        d=min(d,max(min(p.x,p.y)-0.016,max(p.x,p.y)-0.52));
    }
    else if(material==5) { // wisp
        d=length(vec2(p.x*0.65,(p.y-0.13*sin(p.x*5.0))*3.5))-0.19;
    }
    else if(material==6) { // crystalline prism, all edges in one quad
        d=segment(p,vec2(-0.29,-0.16),vec2(0.05,-0.36));
        d=min(d,segment(p,vec2(0.05,-0.36),vec2(0.35,-0.14)));
        d=min(d,segment(p,vec2(0.35,-0.14),vec2(0.01,0.07)));
        d=min(d,segment(p,vec2(0.01,0.07),vec2(-0.29,-0.16)));
        d=min(d,segment(p,vec2(-0.29,-0.16),vec2(-0.29,0.18)));
        d=min(d,segment(p,vec2(-0.29,0.18),vec2(0.01,0.40)));
        d=min(d,segment(p,vec2(0.01,0.40),vec2(0.35,0.19)));
        d=min(d,segment(p,vec2(0.35,0.19),vec2(0.35,-0.14)));
        d=min(d,segment(p,vec2(0.01,0.07),vec2(0.01,0.40)))-0.006;
    }
    else if(material==7) d=abs(length(p)-0.4)-0.009;
    else {d=segment(p,vec2(-0.5,0.0),vec2(0.45,0.0))-0.007;}
    float aa=max(fwidth(d),0.002);
    float core=1.0-smoothstep(-aa,aa,d);
    float halo=exp(-max(d,0.0)*15.0)*0.33+exp(-max(d,0.0)*5.0)*0.07;
    float edgeFade=1.0-smoothstep(0.78,1.0,max(abs(p.x),abs(p.y)));
    vec3 rgb=mix(tint.rgb,vec3(1.0),core*0.78);
    fragColor=vec4(rgb,(core+halo*radius)*tint.a*edgeFade);
}

