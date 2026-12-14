#version 330

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:sample_lightmap.glsl>
#endif

#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>

in vec3 Position;
in vec4 Color;
in vec2 UV0;
#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
in ivec2 UV2;
#endif

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
uniform sampler2D Sampler2;
out float sphericalVertexDistance;
out float cylindricalVertexDistance;
#endif

out vec4 vertexColor;
out vec2 texCoord0;

// Planeta Terra - HUD do squad: o título da bossbar do squad leva cores cujo nibble baixo marca o HUD
// (vermelho & 15 == 9), o membro (verde & 15) e o total de membros - 1 (azul & 15). Cada membro ocupa
// 140 px no título, que o jogo centraliza; aqui cada membro vira uma linha no canto superior esquerdo.
const float PT_HUD_W = 140.0;
const float PT_HUD_LINHA = 19.0;

vec3 ptHud(vec3 pos, vec4 cor) {
    if (ProjMat[3][3] != 1.0 || cor.a < 0.01) {
        return pos;
    }
    ivec3 c = ivec3(round(cor.rgb * 255.0));
    if ((c.r & 15) != 9) {
        return pos;
    }
    float largura = 2.0 / ProjMat[0][0];
    float altura = 2.0 / abs(ProjMat[1][1]);
    int i = c.g & 15;
    int n = (c.b & 15) + 1;
    if (i >= n || pos.y > altura / 3.0 + 24.0) {
        return pos;
    }
    // título da bossbar k na altura 3 + 19k; o painel vai de 1 px acima a 17 px abaixo dele
    float k = floor((pos.y - 2.0) / 19.0);
    float inicio = floor(largura * 0.5) - floor(float(n) * PT_HUD_W * 0.5);
    pos.x += 2.0 - inicio - float(i) * PT_HUD_W;
    // O contador de FPS ocupa a primeira linha. Se o painel alcançar o centro,
    // reserve também espaço para a promoção e as duas barras de desempenho.
    float margem = largura < 480.0 ? 3.0 * PT_HUD_LINHA : 12.0;
    pos.y += margem + (float(i) - k) * PT_HUD_LINHA;
    return pos;
}

void main() {
    gl_Position = ProjMat * ModelViewMat * vec4(ptHud(Position, Color), 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = Color * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = Color;
#endif
    texCoord0 = UV0;
}
