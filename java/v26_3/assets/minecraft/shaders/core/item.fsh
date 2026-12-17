#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:globals.glsl>
#include <minecraft:fog.glsl>
#include <minecraft:dynamictransforms.glsl>

// A geometria do marcador cobre a tela. As três etapas da transparência
// precisam da profundidade do cilindro, inclusive ao consultar os coeficientes.
float ptProfundidade;
#if defined(OIT_TRANSMITTANCE) || defined(OIT_ACCUMULATE)
#include <minecraft:oit_common.glsl>
#include <minecraft:oit_depth_sample.glsl>
float ptNormalizar(float original) {
    return normalizeDepth(ptProfundidade);
}
#define normalizeDepth ptNormalizar
#endif
#include <minecraft:oit.glsl>
#ifdef normalizeDepth
#undef normalizeDepth
#endif

uniform sampler2D Sampler0;
#ifndef OIT_ALPHA_ONLY
layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
layout(location = 3) in vec4 lightMapColor;
layout(location = 4) in vec4 overlayColor;
layout(location = 0) out vec4 fragColor;
#endif
layout(location = 2) in vec4 vertexColor;
layout(location = 5) in vec2 texCoord0;
#ifdef GLINT
uniform sampler2D GlintSampler;
layout(location = 6) in vec2 texCoordGlint;
#endif

layout(location = 7) flat in int ptBorda;
layout(location = 8) flat in float ptAlfa;
layout(location = 9) noperspective in vec3 ptCantos[4];
layout(location = 13) noperspective in vec3 ptInicio;
layout(location = 14) noperspective in vec3 ptDirecao;
layout(location = 15) flat in vec4 ptParametros;
#define ptClip ptParametros.xy
#define ptFrente ptParametros.zw
#define PT_Z_INVERTIDO
#include <minecraft:pt_parede.glsl>

void main() {
    vec4 cor;
    if (ptBorda != 0) {
        cor = ptParede(ptProfundidade);
    } else {
        ptProfundidade = gl_FragCoord.z;
        cor = texture(Sampler0, texCoord0);
#ifdef ALPHA_CUTOUT
        if (cor.a < ALPHA_CUTOUT) discard;
#endif
        cor *= vertexColor * ColorModulator;
#ifdef GLINT
        cor.a = max(cor.a, GlintAlpha);
#endif
#ifndef OIT_ALPHA_ONLY
        cor.rgb = mix(overlayColor.rgb, cor.rgb, overlayColor.a);
        cor *= lightMapColor;
#ifdef GLINT
        vec3 brilho = texture(GlintSampler, texCoordGlint).rgb * GlintAlpha;
        cor.rgb += brilho * brilho;
#endif
#endif
    }

#ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(ptProfundidade, cor.a);
#else
    vec4 nevoa = FogColor;
#ifdef OIT_ACCUMULATE
    cor = sampleColorForAccumulation(cor);
    nevoa.rgb *= cor.a;
#endif
    // A parede já calcula seu próprio desvanecimento pela distância.
    fragColor = ptBorda != 0 ? cor : apply_fog(cor, sphericalVertexDistance,
        cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd,
        FogRenderDistanceStart, FogRenderDistanceEnd, nevoa);
#endif
    // Alguns caminhos de OIT escrevem gl_FragCoord.z durante a acumulação.
    gl_FragDepth = ptProfundidade;
}
