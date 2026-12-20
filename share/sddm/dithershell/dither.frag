#version 440
// dithershell: the greeter fades in through an 8x8 Bayer pattern (like the desktop's
// dither fades) instead of a smooth blend. Compile: qsb --glsl "300 es,150,330" -o dither.frag.qsb dither.frag
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float progress;
    float cell;
};
layout(binding = 1) uniform sampler2D source;

float bayer(vec2 fragCoord) {
    ivec2 p = ivec2(floor(fragCoord / cell)) & 7;
    int a = p.x ^ p.y;
    int v = ((a & 1) << 5) | ((p.x & 1) << 4) | ((a & 2) << 2) | ((p.x & 2) << 1) | ((a & 4) >> 1) | ((p.x & 4) >> 2);
    return (float(v) + 0.5) / 64.0;
}

void main() {
    if (progress < 1.0 && bayer(gl_FragCoord.xy) >= progress)
        discard;
    fragColor = texture(source, qt_TexCoord0) * qt_Opacity;
}
