#version 150
uniform sampler2D Sampler0;
uniform sampler2D Palette;
uniform sampler2D Artwork;
in vec2 uv;
in vec3 normal;
flat in int anchor;
flat in float charge;
out vec4 fragColor;
void main(){
 vec3 a=texelFetch(Palette,ivec2(0,anchor),0).rgb,b=texelFetch(Palette,ivec2(1,anchor),0).rgb;
 vec2 encoded=texelFetch(Palette,ivec2(2,anchor),0).rg;
 float frame=floor((encoded.x*65280.+encoded.y*255.)/65536.*8.);
 int style=int(texelFetch(Palette,ivec2(3,anchor),0).r*255.+.5);
 if(anchor==0 && style==9){
  vec4 base=texture(Sampler0,uv); if(base.a<.1)discard;
  float lum=dot(base.rgb,vec3(.2126,.7152,.0722));
  float chroma=max(base.r,max(base.g,base.b))-min(base.r,min(base.g,base.b));
  vec3 tint=mix(a,b,smoothstep(.22,.85,lum));
  fragColor=vec4(mix(base.rgb,tint*max(.25,lum),smoothstep(.025,.13,chroma)),base.a);
  return;
 }
 vec2 local=clamp(uv,0.,1.)*(63./64.)+vec2(.5/64.);
 vec2 sampleUV=(vec2(float(style),frame+(anchor==1?floor(charge*4.+.5)*8.:0.))+local)/vec2(anchor==1?6.:9.,anchor==1?40.:8.);
 vec4 art=texture(Artwork,sampleUV);
 vec3 colour=mix(a,b,art.r);
 if(anchor==0){
  vec4 base=texture(Sampler0,uv);if(base.a<.1)discard;
  float chroma=max(base.r,max(base.g,base.b))-min(base.r,min(base.g,base.b));
  fragColor=vec4(mix(base.rgb,colour,smoothstep(.025,.13,chroma)),base.a);
 }else{
  float edge=min(min(uv.x,uv.y),min(1.-uv.x,1.-uv.y));if(edge<.085)discard;
  // Prepainted yellow lamps show the exact charge independently of custom tint.
  if(art.r-art.b>.1)colour=art.rgb;
  if(art.r<.18)colour=art.rgb;
  colour*=max(.3,texelFetch(Palette,ivec2(3,1),0).b*2.);
  fragColor=vec4(colour,art.a);
 }
}
