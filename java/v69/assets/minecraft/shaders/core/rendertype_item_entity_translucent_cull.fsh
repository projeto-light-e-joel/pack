#version 330
#define PT_ALTURA_RELATIVA

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:globals.glsl>

// Igual ao vanilla, exceto pelo quadrado marcador da borda do Planeta Terra: para cada pixel, acha onde o raio da
// câmera bate no cilindro da borda e desenha ali as diagonais no estilo do /worldborder.

uniform sampler2D Sampler0;

in float sphericalVertexDistance;
in float cylindricalVertexDistance;
in vec4 vertexColor;
in vec2 texCoord0;
in vec2 texCoord1;

flat in int ptBorda;
flat in float ptAlfa;
noperspective in vec3 ptCantos[4];
noperspective in vec3 ptInicio;
noperspective in vec3 ptDirecao;
flat in vec2 ptClip;
flat in vec2 ptFrente;

out vec4 fragColor;

#moj_import <minecraft:pt_parede.glsl>

void main() {
    if (ptBorda != 0) {
        fragColor = ptParede(gl_FragDepth);
        return;
    }
    gl_FragDepth = gl_FragCoord.z;
    vec4 color = texture(Sampler0, texCoord0) * vertexColor * ColorModulator;
    if (color.a < 0.1) {
        discard;
    }
    fragColor = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
}
