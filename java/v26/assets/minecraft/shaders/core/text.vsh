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

// Cada membro ocupa 140 px no título original de uma bossbar (passo de 19 px).
// A fonte planetaterra:hud reserva alturas distintas para ícones e barras.
// Os vértices são reposicionados em pixels da GUI, sem mudar o avanço do título.
vec3 ptHud(vec3 pos, inout vec4 cor) {
    if (ProjMat[3][3] != 1.0 || cor.a < 0.01) return pos;
    ivec3 c = ivec3(round(cor.rgb * 255.0));
    if ((c.r & 15) != 9) return pos;
    int i = c.g & 15;
    int n = (c.b & 15) + 1;
    if (n < 2 || i >= n) return pos;

    // Somente as cores de SquadHud.cor, sem deslocar textos comuns da GUI.
    ivec3 tom = c >> 4;
    bool branco = all(equal(tom, ivec3(15)));
    bool cinza = all(equal(tom, ivec3(9)));
    bool quantidade = all(equal(tom, ivec3(15, 13, 4)));
    bool extra = all(equal(tom, ivec3(15, 12, 2)));
    bool verde = all(equal(tom, ivec3(5, 13, 5)));
    bool laranja = all(equal(tom, ivec3(15, 9, 2)));
    bool vermelho = all(equal(tom, ivec3(14, 3, 3)));
    if (!(branco || cinza || quantidade || extra || verde || laranja || vermelho)) return pos;

    // Evita que 960 vire 959,99994 antes do cálculo do centro da GUI.
    float largura = round(2.0 / ProjMat[0][0]);
    float altura = 2.0 / abs(ProjMat[1][1]);
    if (pos.y < 1.5 || pos.y > altura / 3.0 + 24.0) return pos;
    float inicio = floor(largura * 0.5) - float(n) * 70.0;
    float x = pos.x - inicio - float(i) * 140.0;
    if (x < -1.5 || x > 143.0) return pos;
    float y = mod(round(pos.y) - 2.0, 19.0);
    vec2 p;
    vec3 tinta = vec3(1.0);
    if ((y == 0.0 || y == 18.0) && (x < 1.5 || x > 138.5)) {
        p = vec2(x < 70.0 ? 0.0 : 185.0, y == 0.0 ? 0.0 : 24.0);
    } else if (y == 12.0 || y == 14.0) {
        // A barra passa sob o nome e os itens. Todos os pedaços usam a mesma escala.
        p = vec2(27.0 + (x - 12.0) * (152.0 / 124.0), y == 12.0 ? 17.0 : 20.0);
        if (verde) tinta = vec3(0.21, 1.0, 0.06);
        if (laranja) tinta = vec3(1.0, 0.60, 0.04);
        if (vermelho) tinta = vec3(1.0, 0.16, 0.08);
    } else if (x < 11.5) {
        // Cabeça e segunda camada da skin usam os mesmos quatro cantos.
        p = vec2(x < 6.0 ? 5.0 : 21.0, y < 5.0 ? 4.0 : 20.0);
        if (cinza) tinta = vec3(0.58);
    } else if ((y == 2.0 || y == 15.0) && x >= 67.0 && x <= 82.0) {
        // Voz e totem começam em x=68 no título. Só o microfone ocupa y=2..15.
        p = vec2(x < 74.5 ? 80.0 : 93.0, y);
    } else if ((y == 3.0 || y == 11.0) && x >= 67.0) {
        if (x < 85.0) {
            p = vec2(x < 72.0 ? 94.0 : 110.0, y < 7.0 ? 0.0 : 16.0);
            if (cinza) tinta = vec3(0.62);
        } else if (x < 105.0) {
            p = vec2(x < 94.0 ? 124.0 : 137.0, y < 7.0 ? 2.0 : 15.0);
        } else {
            // O coração dourado pode vir depois de uma vida de três dígitos.
            p = vec2(151.0 + x - 112.0 + (x >= 119.0 ? 5.0 : 0.0), y < 7.0 ? 2.0 : 15.0);
        }
    } else {
        p = vec2(x, y + 4.0);
        if (x < 74.0) {
            p.x += 13.0;
            if (cinza) tinta = vec3(0.84);
        } else if (x < 95.0) {
            p.x += 34.0;
            // A contagem fica amarela mesmo em zero, como na referência.
            tinta = vec3(1.0, 0.92, 0.12);
        } else {
            p.x += extra ? 45.0 : 40.0;
            if (cinza) tinta = vec3(0.86);
        }
    }

    // Reserva para o FPS e, em telas estreitas, para as três bossbars centrais.
    float margem = largura < 570.0 ? 59.0 : 14.0;
    cor.rgb = tinta;
    return vec3(vec2(4.0, margem + 25.0 * float(i)) + p, pos.z);
}

void main() {
    vec4 tint = Color;
    gl_Position = ProjMat * ModelViewMat * vec4(ptHud(Position, tint), 1.0);

#if !defined(IS_GUI) && !defined(IS_SEE_THROUGH)
    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);
    vertexColor = tint * sample_lightmap(Sampler2, UV2);
#else
    vertexColor = tint;
#endif
    texCoord0 = UV0;
}
