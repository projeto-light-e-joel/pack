#version 330

// Planeta Terra - borda (cliente 26.2+): igual ao item.vsh vanilla, exceto pelo quadrado marcador da
// borda (textura planetaterra:item/borda, cor #EB0BDA; planetaterra:item/borda_verde, #0BEBDA, quando a
// borda esta abrindo). O plugin poe o quadrado com centro no centro da borda e lado = diametro; aqui ele
// vira um quadro na tela inteira e o .fsh desenha a parede redonda por cima.

#moj_import <minecraft:light.glsl>
#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:projection.glsl>
#moj_import <minecraft:sample_lightmap.glsl>

in vec3 Position;
in vec4 Color;
in vec2 UV0;
in ivec2 UV1;
in ivec2 UV2;
in vec3 Normal;

uniform sampler2D Sampler0;
uniform sampler2D Sampler1;
uniform sampler2D Sampler2;

out float sphericalVertexDistance;
out float cylindricalVertexDistance;
out vec4 vertexColor;
out vec4 lightMapColor;
out vec4 overlayColor;

out vec2 texCoord0;

flat out int ptBorda;
flat out float ptAlfa;
noperspective out vec3 ptCantos[4];
noperspective out vec3 ptInicio;
noperspective out vec3 ptDirecao;
flat out vec2 ptClip;
flat out vec2 ptFrente;

bool ptCor(vec4 c, vec2 alvo) {
    return c.a > 0.99 && all(lessThan(abs(c.rg - alvo / 255.0), vec2(1.5 / 255.0)));
}

void main() {
    ptBorda = 0;
    ptAlfa = 1.0;
    ptCantos[0] = ptCantos[1] = ptCantos[2] = ptCantos[3] = vec3(0.0);
    ptInicio = vec3(0.0);
    ptDirecao = vec3(0.0);
    ptClip = vec2(0.0);
    ptFrente = vec2(0.0);

    // Vermelho #EB0B__ e verde #0BEB__; o azul (203 a 218) é a opacidade em 16 níveis.
    vec4 marca = textureLod(Sampler0, UV0, 0.0);
    float nivel = marca.b * 255.0 - 203.0;
    bool azul = nivel > -0.5 && nivel < 15.5;
    int tipo = !azul ? 0 : ptCor(marca, vec2(235.0, 11.0)) ? 1 : ptCor(marca, vec2(11.0, 235.0)) ? 2
        : ptCor(marca, vec2(11.0, 11.0)) ? 3 : 0;
    if (tipo != 0) {
        ptAlfa = (floor(nivel + 0.5) + 1.0) / 16.0;
        // O peso de cada canto interpola junto com suas coordenadas. Assim o
        // fragmento recupera os extremos da diagonal comum aos dois triângulos.
        int i = gl_VertexID & 3;
        vec2 canto = i == 0 ? vec2(-1.0, -1.0) : i == 1 ? vec2(1.0, -1.0) : i == 2 ? vec2(1.0, 1.0) : vec2(-1.0, 1.0);
        ptBorda = tipo;
        ptCantos[i] = vec3(Position.xz, 1.0);
        // Desprojeta só os quatro cantos. A diferença homogênea entre os
        // planos fornece um raio válido mesmo com o plano distante no infinito.
        mat4 inv = inverse(ProjMat * ModelViewMat);
        vec4 perto = inv * vec4(canto, -1.0, 1.0);
        vec4 longe = inv * vec4(canto, 1.0, 1.0);
        ptInicio = perto.xyz / perto.w;
        ptDirecao = longe.xyz - longe.w * ptInicio;
        // Para hit = início + t * direção, w de recorte = ptClip.x + t * ptClip.y.
        ptClip = vec2(1.0 / perto.w, 1.0 - longe.w / perto.w);
        vec2 frente = (inverse(ModelViewMat) * vec4(0.0, 0.0, -1.0, 0.0)).xz;
        ptFrente = dot(frente, frente) > 1.0e-6 ? normalize(frente) : vec2(1.0, 0.0);
        gl_Position = vec4(canto, 0.0, 1.0);
        sphericalVertexDistance = 0.0;
        cylindricalVertexDistance = 0.0;
        vertexColor = vec4(1.0);
        lightMapColor = vec4(1.0);
        overlayColor = vec4(0.0);
        texCoord0 = UV0;
        return;
    }

    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

    sphericalVertexDistance = fog_spherical_distance(Position);
    cylindricalVertexDistance = fog_cylindrical_distance(Position);

    vertexColor = minecraft_mix_light(Light0_Direction, Light1_Direction, Normal, Color);
    lightMapColor = sample_lightmap(Sampler2, UV2);
    overlayColor = texelFetch(Sampler1, UV1, 0);

    texCoord0 = UV0;
}
