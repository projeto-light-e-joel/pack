#version 150
#define PT_ALTURA_RELATIVA

#moj_import <fog.glsl>
uniform vec4 ColorModulator;
uniform vec4 FogColor;
uniform float FogStart;
uniform float FogEnd;
#define FogRenderDistanceEnd FogEnd
// Nem todo cliente antigo envia GameTime. Sem o uniforme, a fase fica parada.
uniform float GameTime;

uniform sampler2D Sampler0;

in float vertexDistance;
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

#moj_import <pt_parede.glsl>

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
    fragColor = linear_fog(color, vertexDistance, FogStart, FogEnd, FogColor);
}
