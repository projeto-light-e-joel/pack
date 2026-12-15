#version 150

#moj_import <light.glsl>
#moj_import <fog.glsl>
uniform mat4 ModelViewMat;
uniform mat4 ProjMat;
uniform int FogShape;


// Igual ao vanilla, exceto pelo quadrado marcador da borda do Planeta Terra (textura planetaterra:item/borda, cor
// #EB0BDA; planetaterra:item/borda_verde, #0BEBDA, quando a borda está abrindo; planetaterra:item/borda_azul, #0B0BDA, parada). O plugin põe o quadrado
// com centro no centro da borda e lado = diâmetro; aqui ele vira um quadro na tela inteira e o .fsh
// desenha a parede redonda por cima.

in vec3 Position;
in vec4 Color;
in vec2 UV0;
in vec2 UV1;
in ivec2 UV2;
in vec3 Normal;

uniform vec3 Light0_Direction;
uniform vec3 Light1_Direction;
uniform sampler2D Sampler0;
uniform sampler2D Sampler2;

out float vertexDistance;
out vec4 vertexColor;
out vec2 texCoord0;
out vec2 texCoord1;
out vec2 texCoord2;

flat out int ptBorda;
flat out float ptAlfa;
noperspective out vec3 ptCantos[4];
noperspective out vec3 ptInicio;
noperspective out vec3 ptDirecao;
flat out vec2 ptClip;
flat out vec2 ptFrente;

#define PT_VERTEX gl_VertexID
#moj_import <pt_projecao.glsl>

void main() {
    if (ptProjetar()) {
        vertexDistance = 0.0;
        vertexColor = vec4(1.0);
        texCoord0 = UV0;
        texCoord1 = UV1;
        texCoord2 = UV2;
        return;
    }

    gl_Position = ProjMat * ModelViewMat * vec4(Position, 1.0);

    vertexDistance = fog_distance(Position, FogShape);
    vertexColor = minecraft_mix_light(Light0_Direction, Light1_Direction, Normal, Color) * texelFetch(Sampler2, UV2 / 16, 0);
    texCoord0 = UV0;
    texCoord1 = UV1;
    texCoord2 = UV2;
}
