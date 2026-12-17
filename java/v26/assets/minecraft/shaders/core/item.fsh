#version 330

// Planeta Terra - borda (cliente 26.2): igual ao item.fsh vanilla, exceto pelo quadrado marcador da
// borda: para cada pixel, acha onde o raio da camera bate no cilindro da borda e desenha ali as listras.

#moj_import <minecraft:fog.glsl>
#moj_import <minecraft:dynamictransforms.glsl>
#moj_import <minecraft:globals.glsl>

uniform sampler2D Sampler0;

in float sphericalVertexDistance;
in float cylindricalVertexDistance;
in vec4 vertexColor;
in vec4 lightMapColor;
in vec4 overlayColor;
in vec2 texCoord0;

flat in int ptBorda;
flat in float ptAlfa;
noperspective in vec3 ptCantos[4];
noperspective in vec3 ptInicio;
noperspective in vec3 ptDirecao;
flat in vec2 ptClip;
flat in vec2 ptFrente;

out vec4 fragColor;

#define PT_Z_INVERTIDO
#moj_import <minecraft:pt_parede.glsl>

void main() {
    if (ptBorda != 0) {
        fragColor = ptParede(gl_FragDepth);
        return;
    }
    gl_FragDepth = gl_FragCoord.z;
    vec4 color = texture(Sampler0, texCoord0);
#ifdef ALPHA_CUTOUT
    if (color.a < ALPHA_CUTOUT) {
        discard;
    }
#endif

    color *= vertexColor * ColorModulator;
    color.rgb = mix(overlayColor.rgb, color.rgb, overlayColor.a);
    color *= lightMapColor;

    fragColor = apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, FogColor);
}
