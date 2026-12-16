"""Gera o paraquedas aberto para o ItemDisplay do Battle Royale."""
import json
from math import cos, radians
from pathlib import Path

from PIL import Image, ImageDraw

PT = Path(__file__).resolve().parent / "java/assets/planetaterra"
NOME = "paraquedas_aberto"
REF = f"planetaterra:item/{NOME}"
atlas = Image.new("RGB", (128, 128), "#14243b")
d = ImageDraw.Draw(atlas)
elementos = []
# Do centro às pontas, da costura à luz.
laranja = ("#932e26", "#d44921", "#fa7825", "#ffa63c", "#ffd272")
cores = [laranja, laranja,
         ("#477e99", "#8ebed0", "#cbe8e9", "#ebfaf3", "#fffef2"),
         ("#065371", "#00839b", "#03b9bf", "#2adadb", "#90fff0"),
         ("#0e2949", "#10476a", "#126685", "#1b86a1", "#47b4c2")]


def face(x, y, largura, altura):
    return {"texture": "#tecido", "uv": [x/8, y/8, (x+largura)/8, (y+altura)/8]}


def caixa(a, b, faces, giro=None):
    obj = {"from": a, "to": b, "faces": faces}
    if giro:
        obj["rotation"] = giro
    elementos.append(obj)


def tecido(i):
    x = 8 * (i + 4)
    c = cores[abs(i)]
    # Painéis superior e inferior. As costuras seguem o sentido do voo.
    for u in range(8):
        for v in range(36):
            borda = min(u, 7-u)
            luz = [1, 2, 3, 3][borda] if v not in (0, 35) else 0
            if u == 2 and 2 <= v <= 32 and v % 7:
                luz = 4
            cor = c[luz]
            # Duas divisas claras na parte central.
            delta = v - abs(x+u-35.5)//1
            if abs(i) <= 1 and (6 <= delta <= 9 or 13 <= delta <= 14):
                cor = "#c7d9ce" if not borda else "#fff7d7"
            d.point((x+u, v), cor)
            d.point((x+u, 36+v), c[0 if not borda or v in (2, 33) else 2])
    # Bocas de entrada de ar e bainha frontal.
    for v in range(12):
        d.line((x, 72+v, x+7, 72+v), c[[3,4,3,2,2,2,2,2,1,1,0,0][v]])
    for u in (0, 7):
        d.line((x+u, 72, x+u, 83), c[0])
    d.rectangle((x+1, 75, x+6, 79), "#14243b")
    d.line((x+2, 79, x+5, 79), c[0])
    d.line((x+2, 80, x+5, 80), c[3])
    y = abs(i)*12
    for v in range(12):
        d.line((80, y+v, 115, y+v), c[[4,3,3,2,2,2,2,1,1,1,0,0][v]])
    for u in (2, 32):
        d.rectangle((80+u, y, 81+u, y+11), c[1])
    lado = face(80, y, 36, 12)
    frente = face(x, 72, 8, 12)
    return dict(up=face(x, 0, 8, 36), down=face(x, 36, 8, 36),
                north=frente, south=frente, east=lado, west=lado)


def liso(x, cor):
    d.rectangle((x, 96, x+7, 103), cor)
    return dict.fromkeys(("up", "down", "north", "south", "east", "west"), face(x, 96, 8, 8))


# A base das fitas fica em (8,0,8). Um bloco equivale a 8 unidades no display 2x.
for i in range(-4, 5):
    x = 8 + i*4
    y = (24, 23, 21, 18, 14)[abs(i)]
    faces = tecido(i)
    caixa([x-2, y, -1], [x+2, y+6, 17], faces)
    # Relevo arredondado sobre cada célula, com o mesmo desenho do tecido.
    topo = dict.fromkeys(("north", "south", "east", "west"), face(82, 12*abs(i)+1, 4, 2))
    topo["up"] = face(8*(i+4)+1, 2, 6, 32)
    caixa([x-1.5, y+6, 0], [x+1.5, y+7, 16], topo)

fita = liso(0, "#243452")
fivela = liso(8, "#f8a634")
corda = liso(16, "#aebfbe")
lateral = liso(24, "#596b80")
for sinal in (-1, 1):
    x = 8 + sinal*3
    caixa([x-.45, 0, 7.6], [x+.45, 2, 8.4], fita)
    caixa([x-.55, 1.5, 7.5], [x+.55, 2.25, 8.5], fivela)
    # Um eixo por cabo para manter compatibilidade com clientes 1.21.
    for eixo, angulo, altura, material in [
        ("z", -45*sinal, 14.6, lateral), ("z", -22.5*sinal, 21.6, corda),
        ("x", -22.5, 23.35, lateral), ("x", 22.5, 23.35, corda)]:
        fim = 2 + (altura-2)/cos(radians(angulo))
        caixa([x-.14, 2, 7.86], [x+.14, round(fim, 4), 8.14], material,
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
