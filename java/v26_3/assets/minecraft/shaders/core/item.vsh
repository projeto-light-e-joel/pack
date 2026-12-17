#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:light.glsl>
#include <minecraft:fog.glsl>
#include <minecraft:dynamictransforms.glsl>
#include <minecraft:projection.glsl>
#include <minecraft:sample_lightmap.glsl>

layout(location = 0) in vec3 Position;
layout(location = 1) in vec4 Color;
layout(location = 2) in vec2 UV0;
layout(location = 3) in ivec2 UV1;
layout(location = 4) in ivec2 UV2;
#ifdef GLINT_SPECIAL
layout(location = 5) in vec2 UV3;
#endif
layout(location = 6) in vec3 Normal;

uniform sampler2D Sampler0;
#ifndef OIT_ALPHA_ONLY
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;
layout(location = 0) out float sphericalVertexDistance;
layout(location = 1) out float cylindricalVertexDistance;
layout(location = 3) out vec4 lightMapColor;
layout(location = 4) out vec4 overlayColor;
#endif
layout(location = 2) out vec4 vertexColor;
layout(location = 5) out vec2 texCoord0;
#ifdef GLINT
layout(location = 6) out vec2 texCoordGlint;
#endif

// Dois pares no mesmo vetor para caber nas 16 posições da interface.
layout(location = 7) flat out int ptBorda;
layout(location = 8) flat out float ptAlfa;
layout(location = 9) noperspective out vec3 ptCantos[4];
layout(location = 13) noperspective out vec3 ptInicio;
layout(location = 14) noperspective out vec3 ptDirecao;
layout(location = 15) flat out vec4 ptParametros;
#define ptClip ptParametros.xy
#define ptFrente ptParametros.zw
#define PT_VERTEX gl_VertexIndex
#define PT_Z_INVERTIDO
#include <minecraft:pt_projecao.glsl>

void main() {
    texCoord0 = UV0;
#ifdef GLINT
#ifdef GLINT_SPECIAL
    vec2 brilho = UV3;
#else
    vec2 brilho = UV0;
#endif
    texCoordGlint = (TextureMat * vec4(brilho, 0.0, 1.0)).xy;
#endif
    if (ptProjetar()) {
        vertexColor = vec4(1.0);
#ifndef OIT_ALPHA_ONLY
        sphericalVertexDistance = 0.0;
        cylindricalVertexDistance = 0.0;
        lightMapColor = vec4(1.0);
        overlayColor = vec4(0.0);
#endif
        return;
    }
    gl_Position = ProjMat * (ModelViewMat * vec4(Position, 1.0));
    vertexColor = minecraft_mix_light(Light0_Direction, Light1_Direction, Normal, Color);
#ifndef OIT_ALPHA_ONLY
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    lightMapColor = sample_lightmap(Sampler2, UV2);
    overlayColor = texelFetch(Sampler1, UV1, 0);
#endif
}
