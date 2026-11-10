#version 330

// Natural Motion Blur's frame blending: a time-weighted average of up to 12
// history frames, covering the last "strength" seconds of on-screen time.

uniform sampler2D Sample0;
uniform sampler2D Sample1;
uniform sampler2D Sample2;
uniform sampler2D Sample3;
uniform sampler2D Sample4;
uniform sampler2D Sample5;
uniform sampler2D Sample6;
uniform sampler2D Sample7;
uniform sampler2D Sample8;
uniform sampler2D Sample9;
uniform sampler2D Sample10;
uniform sampler2D Sample11;

layout(std140) uniform FrameBlendParamsUniforms {
    float invTotalWeight;
    int   activeCount;
    float Sample0Weight;
    float Sample1Weight;
    float Sample2Weight;
    float Sample3Weight;
    float Sample4Weight;
    float Sample5Weight;
    float Sample6Weight;
    float Sample7Weight;
    float Sample8Weight;
    float Sample9Weight;
    float Sample10Weight;
    float Sample11Weight;
    float padding0;
    float padding1;
};

in vec2 texCoord;
out vec4 fragColor;

vec3 srgbToLinear(vec3 c) {
    return c * c;
}

vec3 linearToSrgb(vec3 c) {
    return sqrt(max(c, vec3(0.0)));
}

vec3 loadSampleLinear(int index) {
    switch (index) {
        case 0: return srgbToLinear(texture(Sample0, texCoord).rgb);
        case 1: return srgbToLinear(texture(Sample1, texCoord).rgb);
        case 2: return srgbToLinear(texture(Sample2, texCoord).rgb);
        case 3: return srgbToLinear(texture(Sample3, texCoord).rgb);
        case 4: return srgbToLinear(texture(Sample4, texCoord).rgb);
        case 5: return srgbToLinear(texture(Sample5, texCoord).rgb);
        case 6: return srgbToLinear(texture(Sample6, texCoord).rgb);
        case 7: return srgbToLinear(texture(Sample7, texCoord).rgb);
        case 8: return srgbToLinear(texture(Sample8, texCoord).rgb);
        case 9: return srgbToLinear(texture(Sample9, texCoord).rgb);
        case 10: return srgbToLinear(texture(Sample10, texCoord).rgb);
        case 11: return srgbToLinear(texture(Sample11, texCoord).rgb);
        default: return vec3(0.0);
    }
}

float loadSampleWeight(int index) {
    switch (index) {
        case 0: return Sample0Weight;
        case 1: return Sample1Weight;
        case 2: return Sample2Weight;
        case 3: return Sample3Weight;
        case 4: return Sample4Weight;
        case 5: return Sample5Weight;
        case 6: return Sample6Weight;
        case 7: return Sample7Weight;
        case 8: return Sample8Weight;
        case 9: return Sample9Weight;
        case 10: return Sample10Weight;
        case 11: return Sample11Weight;
        default: return 0.0;
    }
}

void main() {
    vec3 accumLinear = vec3(0.0);
    for (int i = 0; i < 12; i++) {
        if (i >= activeCount) break;
        float weight = loadSampleWeight(i);
        accumLinear += loadSampleLinear(i) * weight;
    }
    fragColor = vec4(linearToSrgb(accumLinear * invTotalWeight), 1.0);
}
