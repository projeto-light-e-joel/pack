#version 330

// Planeta Terra - borda (cliente 26.2): igual ao item.vsh vanilla, exceto pelo quadrado marcador da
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

#define PT_VERTEX gl_VertexID
#define PT_Z_INVERTIDO
#moj_import <minecraft:pt_projecao.glsl>

void main() {
    if (ptProjetar()) {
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
