bool ptCor(vec4 c, vec2 alvo) {
    return c.a > 0.99 && all(lessThan(abs(c.rg - alvo / 255.0), vec2(1.5 / 255.0)));
}

bool ptProjetar() {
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
        int i = PT_VERTEX & 3;
        vec2 canto = i == 0 ? vec2(-1.0, -1.0) : i == 1 ? vec2(1.0, -1.0) : i == 2 ? vec2(1.0, 1.0) : vec2(-1.0, 1.0);
        ptBorda = tipo;
        ptCantos[i] = vec3(Position.xz, 1.0);
        // Desprojeta só os quatro cantos. A diferença homogênea entre os
        // planos fornece um raio válido mesmo com o plano distante no infinito.
        mat4 inv = inverse(ProjMat * ModelViewMat);
#ifdef PT_Z_INVERTIDO
        // 26.2 em diante: Z invertido, o plano próximo fica em 1. O distante fica em 0 com
        // GL_ARB_clip_control (ProjMat[2][2] = perto / (longe - perto), entre 0 e 0,5) e em
        // -1 sem a extensão (ProjMat[2][2] perto de 1).
        vec4 perto = inv * vec4(canto, 1.0, 1.0);
        vec4 longe = inv * vec4(canto, ProjMat[2][2] < 0.5 ? 0.0 : -1.0, 1.0);
#else
        // A projeção do RenderPearl também pode usar profundidade de 0 a 1.
#ifdef RENDERPEARL_DEPTH_IS_ZERO_TO_ONE
        vec4 perto = inv * vec4(canto, 0.0, 1.0);
#else
        vec4 perto = inv * vec4(canto, -1.0, 1.0);
#endif
        vec4 longe = inv * vec4(canto, 1.0, 1.0);
#endif
        ptInicio = perto.xyz / perto.w;
        ptDirecao = longe.xyz - longe.w * ptInicio;
        // Para hit = início + t * direção, w de recorte = ptClip.x + t * ptClip.y.
        ptClip = vec2(1.0 / perto.w, 1.0 - longe.w / perto.w);
        vec2 frente = (inverse(ModelViewMat) * vec4(0.0, 0.0, -1.0, 0.0)).xz;
        ptFrente = dot(frente, frente) > 1.0e-6 ? normalize(frente) : vec2(1.0, 0.0);
        gl_Position = vec4(canto, 0.0, 1.0);
        return true;
    }
    return false;
}
