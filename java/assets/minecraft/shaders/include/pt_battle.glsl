// EventoBattle: minimapa no alto à direita (títulos de bossbar) e mapa grande no cabeçalho da lista de jogadores.
// O SweetEventServer manda cada título com avanço total zero (espaços negativos da fonte planetaterra:eventobattle),
// então todo título começa na metade da largura da GUI. O tipo de cada glifo vai no nibble baixo do vermelho:
//   1 relevo, 2 ponto, 3 seta, 4 anel, 6 bloco rígido (moldura, fundo, ícones e números) no minimapa;
//   7 relevo, 8 ponto, 11 seta, 12 anel no mapa grande; 14 ficha do squad (alto à esquerda).
// Relevo, anel, bloco rígido e ficha levam azul 165; ponto e seta levam x e y somados a 128 no verde e no azul (a
// sombra, cor x 0,25, nunca chega a 128). Além da cor, o glifo tem de estar onde o servidor põe: na faixa do título a
// partir do meio da GUI e no alto da tela. Textos comuns da GUI, do chat, do TAB e de itens não mudam.
// Cantos do quad de um glifo, na ordem do vértice: 0 alto-esquerda, 1 baixo-esquerda, 2 baixo-direita, 3 alto-direita.

const float PT_MAPA = 96.0;
const float PT_AZUL = 165.0;

vec3 ptBattleCor(int i) {
    // 0 fora do círculo, 1 água funda, 2 água, 3 areia, 4 grama, 5 floresta, 6 pedra, 7 neve, 8 terra,
    // 9 construção, 10 telhado, 11 asfalto, 12 lava, 13 gelo, 14 madeira, 15 vazio
    vec3 c[16] = vec3[16](
        vec3(0.08, 0.09, 0.11), vec3(0.13, 0.26, 0.55), vec3(0.22, 0.42, 0.75), vec3(0.86, 0.80, 0.55),
        vec3(0.36, 0.62, 0.25), vec3(0.20, 0.42, 0.16), vec3(0.50, 0.50, 0.52), vec3(0.93, 0.95, 0.97),
        vec3(0.55, 0.40, 0.25), vec3(0.70, 0.66, 0.60), vec3(0.62, 0.25, 0.20), vec3(0.25, 0.25, 0.27),
        vec3(0.90, 0.40, 0.10), vec3(0.60, 0.75, 0.95), vec3(0.50, 0.38, 0.22), vec3(0.05, 0.05, 0.07));
    return c[i & 15];
}

vec3 ptBattle(vec3 pos, inout vec4 cor, int vertice) {
    if (ProjMat[3][3] != 1.0 || cor.a < 0.01) return pos;
    ivec3 c = ivec3(round(cor.rgb * 255.0));
    int tipo = c.r & 15;
    bool grande = tipo == 7 || tipo == 8 || tipo == 11 || tipo == 12;
    int base = tipo == 7 ? 1 : tipo == 8 ? 2 : tipo == 11 ? 3 : tipo == 12 ? 4 : tipo;
    if (base != 1 && base != 2 && base != 3 && base != 4 && base != 6 && base != 14) return pos;
    bool ponto = base == 2 || base == 3;
    if (!ponto && c.b != int(PT_AZUL)) return pos;
    if (ponto && (c.g < 128 || c.g > 224 || c.b < 128 || c.b > 224)) return pos;

    float largura = round(2.0 / ProjMat[0][0]);
    float altura = 2.0 / abs(ProjMat[1][1]);
    float meio = floor(largura * 0.5);
    float rel = pos.x - meio;
    // onde o servidor põe cada glifo: largura dele a partir do meio, no alto da tela
    // (a ficha tem folga de 8 px: a largura do nick e dos números é calculada no servidor e pode errar um pouco)
    float faixa = base == 1 || base == 4 ? 128.0 : ponto ? 8.0 : base == 6 ? 101.0 : 149.0;
    float inicio = base == 14 ? -8.0 : -0.5;
    if (rel < inicio || rel > faixa + 0.5) return pos;
    // a linha do título tem de estar na faixa das bossbars ou do cabeçalho (até um terço da altura): títulos,
    // subtítulos, chat e itens ficam mais abaixo. Desconta a altura máxima do glifo abaixo da linha.
    float abaixo = base == 1 ? 100.0 : base == 4 ? 128.0 : base == 6 ? 100.0 : base == 14 ? 24.0 : 8.0;
    if (pos.y < 0.0 || pos.y - abaixo > altura / 3.0 + 4.0) return pos;
    if (base == 14 && ((c.r >> 4) > 3 || (c.g >> 4) > 6 || (c.g & 15) > 4)) return pos;
    // Canto do vértice, na ordem do quad do glifo (alto-esq, baixo-esq, baixo-dir, alto-dir). Nada abaixo depende de
    // onde o glifo estava na vertical, então a mesma conta serve pra bossbar e pro cabeçalho da lista.
    int v = vertice & 3;
    float dx = (v == 2 || v == 3) ? 1.0 : 0.0;
    float dy = (v == 1 || v == 2) ? 1.0 : 0.0;

    // minimapa: moldura de 100 px a 4 px da borda; o relevo (96 px) fica 2 px pra dentro
    vec2 moldura = vec2(largura - 104.0, 4.0);
    vec2 origem = moldura + 2.0;
    float escala = 1.0;
    if (grande) {
        // mapa grande: até 2x, cabendo na GUI, centralizado e logo abaixo da primeira linha do cabeçalho (que fica em
        // y 10 na lista de jogadores); as linhas vazias que o servidor manda empurram a lista pra baixo do mapa
        // 1,6x (156 px) cabe nas 18 linhas vazias do cabeçalho; a lista de jogadores vem logo abaixo
        escala = clamp(min((largura - 24.0) / PT_MAPA, 156.0 / PT_MAPA), 1.0, 2.0);
        origem = vec2(meio - PT_MAPA * escala * 0.5, 22.0);
    }

    vec2 p;
    vec3 tinta = vec3(1.0);
    if (base == 1) {
        int linha = c.g & 31;
        int tom = c.g >> 5;
        float coluna = clamp(floor(rel / 4.0), 0.0, 31.0);
        p = origem + (vec2(coluna, float(linha)) + vec2(dx, dy)) * 3.0 * escala;
        tinta = ptBattleCor(c.r >> 4) * clamp(0.72 + 0.06 * float(tom), 0.0, 1.2);
    } else if (base == 4) {
        // anel de 128 px com o traço na beira: meio lado = raio * 64 / 63
        float raio = float(c.g) * 0.5 * escala;
        vec2 centro = origem + PT_MAPA * escala * 0.5;
        p = centro + (vec2(dx, dy) * 2.0 - 1.0) * raio * (64.0 / 63.0);
        tinta = (c.r >> 4) == 1 ? vec3(1.0, 0.35, 0.3) : vec3(1.0);
    } else if (ponto) {
        vec2 centro = origem + vec2(float(c.g - 128), float(c.b - 128)) * escala;
        vec2 canto = (vec2(dx, dy) - 0.5) * 8.0;
        if (base == 3) {
            // seta: 16 direções no sentido horário, 0 = norte (pra cima no mapa)
            float a = radians(float(c.r >> 4) * 22.5);
            canto = vec2(canto.x * cos(a) - canto.y * sin(a), canto.x * sin(a) + canto.y * cos(a));
        } else {
            int qual = c.r >> 4;
            tinta = qual == 0 ? vec3(0.35, 0.85, 1.0) : qual == 3 ? vec3(0.55) : vec3(1.0);
        }
        p = centro + canto;
    } else if (base == 14) {
        // ficha do squad: membro no nibble alto do vermelho; no verde, cor (nibble alto) e parte (nibble baixo):
        // 0 painel 140 x 24, 1 cabeça (8 x 8 desenhada 16 x 16), 2 linha de cima, 3 linha de baixo, 4 microfone
        int membro = c.r >> 4;
        int parte = c.g & 15;
        float topo = 4.0 + float(membro) * 27.0;
        if (parte == 1) {
            p = vec2(8.0 + dx * 16.0, topo + 4.0 + dy * 16.0);
        } else {
            float y0 = parte == 0 ? 0.0 : parte == 2 ? 3.0 : parte == 3 ? 14.0 : 1.0;
            float h = parte == 0 ? 24.0 : parte == 4 ? 13.0 : 8.0;
            p = vec2(4.0 + rel, topo + y0 + dy * h);
        }
        int qual = c.g >> 4;
        tinta = qual == 1 ? vec3(0.62) : qual == 2 ? vec3(1.0, 0.33, 0.33) : qual == 3 ? vec3(1.0, 0.72, 0.15)
            : qual == 4 ? vec3(1.0, 0.92, 0.3) : qual == 5 ? vec3(0.35, 0.95, 0.4) : qual == 6 ? vec3(0.4, 0.9, 1.0)
            : vec3(1.0);
    } else {
        // bloco rígido do minimapa: mantém o desenho, só leva da linha do título pro lugar
        int h = c.r >> 4;
        float alturaGlifo = h == 1 ? 12.0 : h == 2 ? 100.0 : 8.0;
        p = vec2(moldura.x + rel, moldura.y + float(c.g - 16) + dy * alturaGlifo);
    }
    cor.rgb = tinta;
    return vec3(p, pos.z);
}
