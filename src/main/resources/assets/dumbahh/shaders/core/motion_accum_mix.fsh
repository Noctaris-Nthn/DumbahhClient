#version 330

// Natural Motion Blur's accumulation mix: a long, smooth trail built by
// repeatedly mixing the current frame into a persistent accumulation buffer
// (linear-space average).

uniform sampler2D MainSampler;
uniform sampler2D PrevSampler;

layout(std140) uniform AccumulationUniforms {
    float blendFactor;
    int   padding0;
    int   padding1;
    int   padding2;
};

in vec2 texCoord;
out vec4 fragColor;

void main() {
    vec3 curr = texture(MainSampler, texCoord).rgb;
    vec3 prev = texture(PrevSampler, texCoord).rgb;
    vec3 currLinear = curr * curr;
    vec3 prevLinear = prev * prev;

    vec3 blended = mix(currLinear, prevLinear, blendFactor);
    fragColor = vec4(sqrt(blended), 1.0);
}
