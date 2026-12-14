#version 330

// Planeta Terra - borda (cliente 26.2+): igual ao item.fsh vanilla, exceto pelo quadrado marcador da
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

// Diagonais de 45 graus. O intervalo quase transparente deixa o terreno visível.
const float PERIODO = 1.25;
const float FAIXA = 0.22; // fração do período
const float TOPO = 320.0;
const float TAU = 6.28318530718;

void parede() {
    // A diagonal compartilhada é 0–2 ou 1–3. Dividir pelo peso de cada
    // extremo evita amplificar erros de arredondamento em bordas grandes.
    bool par = min(ptCantos[0].z, ptCantos[2].z) >= min(ptCantos[1].z, ptCantos[3].z);
    vec3 p = par ? ptCantos[0] : ptCantos[1];
    vec3 q = par ? ptCantos[2] : ptCantos[3];
    vec2 inicio = p.xy / max(p.z, 1.0e-8);
    vec2 fim = q.xy / max(q.z, 1.0e-8);
    vec2 centro = 0.5 * (inicio + fim);
    float raio = length(fim - inicio) * 0.35355339059; // diagonal / (2 * sqrt(2))

    // Interseção com o cilindro. O parâmetro t também dá a profundidade,
    // sem normalizar a direção nem projetar o ponto de volta por pixel.
    vec2 oc = ptInicio.xz - centro;
    float a = max(dot(ptDirecao.xz, ptDirecao.xz), 1.0e-10);
    float b = dot(oc, ptDirecao.xz);
    float c = dot(oc, oc) - raio * raio;
    float disc = b * b - a * c;
    float raiz = sqrt(max(disc, 0.0));
    float t = (-b > raiz ? -b - raiz : -b + raiz) / a;
    vec3 hit = ptInicio + ptDirecao * max(t, 0.0);
    vec2 rel = hit.xz - centro;
    float y = hit.y + float(CameraBlockPos.y) - CameraOffset.y;

    // Mede a variação em blocos antes de descartar pixels. Usar a tangente
    // evita que o salto do atan em ±pi apareça como uma linha na textura.
    vec2 tangente = vec2(-rel.y, rel.x) / max(raio, 0.001);
    vec3 grad = vec3(tangente.x, 1.0, tangente.y);
    float largura = (abs(dot(grad, dFdx(hit))) + abs(dot(grad, dFdy(hit)))) / PERIODO;
    float dist2 = a * t * t;
    float limite2 = FogRenderDistanceEnd * FogRenderDistanceEnd;
    if (disc < 0.0 || t <= 0.0 || dist2 >= limite2 || y >= TOPO) {
        discard;
    }

    // Mantém a emenda atrás da câmera (ou no lado oculto, se vista de fora).
    // O produto vetorial indica quando o ângulo precisa de mais ou menos uma volta.
    vec2 ref = -centro;
    float fora = dot(centro, centro) - raio * raio;
    if (fora < 0.0) {
        float proj = dot(centro, ptFrente);
        ref += ptFrente * (proj + sqrt(proj * proj - fora));
    }
    float ang = atan(rel.y, rel.x);
    float lado = ref.x * rel.y - ref.y * rel.x;
    if (ref.y >= 0.0 && rel.y < 0.0 && lado > 0.0) ang += TAU;
    if (ref.y < 0.0 && rel.y >= 0.0 && lado < 0.0) ang -= TAU;

    // 60 ciclos por dia de jogo, sem salto na virada. À distância, troca
    // faixas menores que um pixel pela opacidade média para não cintilar.
    float fase = (ang * raio + y) / PERIODO - GameTime * 60.0;
    float d = abs(fract(fase + 0.5) - 0.5);
    float aa = clamp(0.55 * largura, 0.006, 0.5 * FAIXA);
    float faixa = 1.0 - smoothstep(0.5 * FAIXA - aa, 0.5 * FAIXA + aa, d);

    // Todo pixel que sobra grava a profundidade da parede, e a água (desenhada depois) não passa
    // atrás dele. Por isso o vão entre as faixas é vazio, como na borda vanilla. Longe, onde a
    // faixa fica menor que um pixel, a média vem de um pontilhado 4x4 e não de alfa em todo pixel.
    float longe = smoothstep(0.16, 0.48, largura);
    ivec2 px = ivec2(gl_FragCoord.xy) & 3;
    ivec2 bloco = px >> 1;
    int bayer = (((px.x ^ px.y) & 1) * 2 + (px.y & 1)) * 4 + ((bloco.x ^ bloco.y) * 2 + bloco.y);
    float limiar = mix(0.02, (float(bayer) + 0.5) / 16.0, longe);
    if (mix(faixa, FAIXA, longe) <= limiar) discard;

    float fade = 1.0 - smoothstep(0.49 * limite2, limite2, dist2);
    fade *= 1.0 - smoothstep(TOPO - 12.0, TOPO, y);
    float alfa = 0.62 * mix(faixa, 1.0, longe) * fade * ptAlfa;
    if (alfa < 0.005) discard;

    gl_FragDepth = clamp(t / (ptClip.x + t * ptClip.y), 0.0, 1.0);
    // 1 vermelha (diminuindo ou movendo), 2 verde (aumentando), 3 azul como a borda vanilla (parada)
    vec3 cor = ptBorda == 2 ? vec3(0.33, 1.0, 0.53) : ptBorda == 3 ? vec3(0.13, 0.63, 1.0) : vec3(1.0, 0.27, 0.29);
    fragColor = vec4(cor, alfa);
}

void main() {
    if (ptBorda != 0) {
        parede();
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
