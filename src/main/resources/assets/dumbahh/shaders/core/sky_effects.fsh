#version 330
uniform sampler2D Sampler0;
in vec2 texCoord0;
in vec4 vertexColor;
out vec4 fragColor;
void main() {
    vec4 tex = texture(Sampler0, texCoord0);
    float gain = vertexColor.a * 3.0;
    if (tex.a < 0.001 || gain < 0.001) discard;
    // Preserve native artwork for white tint, but allow saturated colour selections.
    float luminance = max(tex.r, max(tex.g, tex.b));
    float strength = max(vertexColor.r,max(vertexColor.g,vertexColor.b)) - min(vertexColor.r,min(vertexColor.g,vertexColor.b));
    vec3 base = mix(tex.rgb, vec3(luminance), strength);
    fragColor = vec4(base * vertexColor.rgb * gain, tex.a * min(gain, 1.0));
}
