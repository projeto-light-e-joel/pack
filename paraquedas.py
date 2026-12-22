"""Gera o paraquedas aberto para o ItemDisplay do Battle Royale."""
import json
from math import cos, radians, sin
from pathlib import Path

from PIL import Image, ImageDraw

PT = Path(__file__).resolve().parent / "java/assets/planetaterra"
NOME = "paraquedas_aberto"
REF = f"planetaterra:item/{NOME}"
atlas = Image.new("RGB", (128, 128), "#14243b")
d = ImageDraw.Draw(atlas)
elementos = []
# Do centro às pontas, da costura à luz.
laranja = ("#b6372a", "#ef5524", "#ff8428", "#ffb537", "#ffe282")
marfim = ("#659da8", "#abd3d4", "#e1eee0", "#fff6db", "#fffff4")
turquesa = ("#085a7f", "#008ca3", "#0cc2c7", "#40e2d8", "#acfff0")
azul = ("#102847", "#154468", "#196a88", "#2398aa", "#74dedd")
cores = [laranja, laranja, marfim, turquesa, turquesa, azul]
LARGURA = 2.9
ALTURA = 18.7
ESPESSURA = 2.2


def face(x, y, largura, altura):
    return {"texture": "#tecido", "uv": [x/8, y/8, (x+largura)/8, (y+altura)/8]}


def caixa(a, b, faces, giro=None):
    obj = {"from": a, "to": b, "faces": faces}
    if giro:
        obj["rotation"] = giro
    elementos.append(obj)


def tecido(i):
    x = 8 * (i + 5)
    c = cores[abs(i)]
    # As duas faces recebem o mesmo desenho, inclusive na visão de quem cai.
    for u in range(8):
        lateral = min(u, 7-u)
        raio = int(abs(x+u-43.5))
        for v in range(40):
            borda = min(v, 39-v)
            luz = [1, 2, 3, 3][lateral]
            if lateral == 2 and v % 9 not in (0, 1):
                luz = 4
            tinta = c[luz]
            # Faixas em V nas pontas e estrela em losango no painel central.
            faixa = v - (42-raio)//2
            if 22 <= raio <= 41 and (3 <= faixa <= 5 or 8 <= faixa <= 9):
                tinta = marfim[luz]
            if raio < 12:
                dist = abs(v-19)
                if raio + dist <= 11:
                    tinta = azul[1] if raio + dist >= 10 else azul[2]
                    if raio*2 + dist <= 7 or dist*2 + raio <= 7:
                        tinta = marfim[3]
                    if raio + dist <= 2:
                        tinta = laranja[3]
            if borda < 3:
                tinta = (azul[0], c[1], c[4])[borda]
            d.point((x+u, v), tinta)

    # Bainha e pequenas entradas de ar na frente e atrás.
    for u in range(8):
        for v in range(8):
            canto = u in (0, 7)
            tinta = c[(3, 4, 3, 2, 2, 1, 1, 0)[v]]
            if canto:
                tinta = c[1 if v < 6 else 0]
            elif v == 3 or (v == 4 and 2 <= u <= 5):
                tinta = azul[0]
            d.point((x+u, 40+v), tinta)
    y = abs(i)*8 + 48
    for v in range(8):
        d.line((0, y+v, 39, y+v), c[(4, 3, 3, 2, 2, 1, 1, 0)[v]])
    for u in (3, 34):
        d.rectangle((u, y, u+2, y+7), marfim[3])
    lado = face(0, y, 40, 8)
    frente = face(x, 40, 8, 8)
    painel = face(x, 0, 8, 40)
    return dict(up=painel, down=painel, north=frente, south=frente, east=lado, west=lado)


def liso(x, cor):
    d.rectangle((x, 96, x+7, 103), cor)
    return dict.fromkeys(("up", "down", "north", "south", "east", "west"), face(x, 96, 8, 8))


# A base das fitas fica em (8,0,8). Um bloco equivale a 8 unidades no display 2x.
def painel(i, origem, angulo):
    sinal = 1 if i >= 0 else -1
    x, y = origem
    a, b = sorted((x, round(x + sinal*LARGURA, 5)))
    giro = {"origin": [x, y, 8], "axis": "z", "angle": -sinal*angulo} if angulo else None
    faces = tecido(i)
    # Encurte as pontas para arredondar a silhueta também vista de cima.
    meia = (7.5, 7.5, 7.35, 7.1, 6.6, 5.8)[abs(i)]
    caixa([a, round(y-ESPESSURA, 5), 8-meia], [b, y, 8+meia], faces, giro)
    # Relevo das câmaras de ar, sem degraus na face inferior.
    topo = dict.fromkeys(("north", "south", "east", "west"), face(8, 48+8*abs(i), 4, 2))
    topo["up"] = face(8*(i+5)+1, 1, 6, 38)
    caixa([round(a+.32, 5), y, 8.32-meia], [round(b-.32, 5), round(y+.37, 5), 7.68+meia], topo, giro)
    return (round(x+sinal*LARGURA*cos(radians(angulo)), 5), round(y-LARGURA*sin(radians(angulo)), 5))


# Dobre o tecido pela aresta superior para que as células se encontrem sem frestas.
painel(0, (8-LARGURA/2, ALTURA), 0)
fita = liso(0, "#223956")
fivela = liso(8, "#ffb52d")
corda = liso(16, "#d6e7df")
lateral = liso(24, "#416080")
for sinal in (-1, 1):
    origem = (8+sinal*LARGURA/2, ALTURA)
    for i, angulo in enumerate((0, 22.5, 22.5, 45, 45), 1):
        origem = painel(sinal*i, origem, angulo)

    x = 8 + sinal*3
    caixa([x-.38, 0, 7.64], [x+.38, 2, 8.36], fita)
    caixa([x-.46, 1.36, 7.56], [x+.46, 2.12, 8.44], fivela)
    # Um eixo por cabo para manter compatibilidade com os clientes 1.21.
    for eixo, angulo, altura, material in [
        ("z", -45*sinal, 11.15, lateral), ("z", -22.5*sinal, 15.3, corda),
        ("x", -22.5, 16.85, lateral), ("x", 22.5, 16.85, corda)]:
        fim = 2 + (altura-2)/cos(radians(angulo))
        caixa([x-.11, 2, 7.89], [x+.11, round(fim, 4), 8.11], material,
              {"origin": [x, 2, 8], "axis": eixo, "angle": angulo})

atlas.save(PT / f"textures/item/{NOME}.png")
(PT / f"items/{NOME}.json").write_text(json.dumps({
    "model": {"type": "minecraft:model", "model": REF}
}, indent=2) + "\n")
cabecalho = {"textures": {"tecido": REF, "particle": REF},
             "display": {"fixed": {"translation": [0, 8, 0]}}}
linhas = [json.dumps(obj, separators=(",", ":")) for obj in elementos]
(PT / f"models/item/{NOME}.json").write_text(
    json.dumps(cabecalho, indent=2)[:-2] + ',\n  "elements": [\n    ' +
    ",\n    ".join(linhas) + "\n  ]\n}\n")
