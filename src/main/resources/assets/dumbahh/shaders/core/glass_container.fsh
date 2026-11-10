#version 330
uniform sampler2D Sampler0;
in vec2 texCoord0;
in vec4 vertexColor;
out vec4 fragColor;

void main() {
    vec4 texel = texture(Sampler0, texCoord0);
    if (texel.a < 0.01) discard;
    float lo = min(texel.r, min(texel.g, texel.b));
    float hi = max(texel.r, max(texel.g, texel.b));
    float neutral = 1.0 - smoothstep(0.06, 0.22, hi - lo);
    float light = dot(texel.rgb, vec3(0.2126, 0.7152, 0.0722));
    // Preserve bevels, slot wells, arrows and colored machine artwork from the source atlas.
    vec3 glass = mix(vec3(0.04, 0.055, 0.065), vec3(0.095, 0.115, 0.13), light);
    vec3 rgb = mix(texel.rgb, glass, neutral);
    float alpha = texel.a * mix(1.0, 0.72, neutral);
    fragColor = vec4(rgb, alpha) * vertexColor;
}
