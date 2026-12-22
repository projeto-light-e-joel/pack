"""Gera os sprites e as camadas do equipamento exclusivo do Battle Royale (Pillow)."""
import json
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

JAVA = Path(__file__).resolve().parent / 'java'
PT = JAVA / 'assets/planetaterra'
ITEM = PT / 'textures/item'
ITEM.mkdir(exist_ok=True, parents=True)
INK = '#15132e'


def write(path, data):
    path.parent.mkdir(exist_ok=True, parents=True)
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + '\n')


def sprite():
    return Image.new('RGBA', (32, 32))


def outline(im):
    edge = Image.new('RGBA', im.size, INK)
    edge.putalpha(im.getchannel('A').filter(ImageFilter.MaxFilter(3)))
    return Image.alpha_composite(edge, im)


def pixels(rows, palette):
    assert len(rows) == 16 and all(len(row) == 16 for row in rows)
    im = Image.new("RGBA", (16, 16))
    d = ImageDraw.Draw(im)
    for y, row in enumerate(rows):
        for x, key in enumerate(row):
            if key != ".":
                d.point((x, y), "#" + palette[key])
    return im


def pearl():
    # Reflexo em degraus e uma pequena onda em V apontando para cima.
    return pixels([
        "................",
        ".....kkkkkk.....",
        "...kkmmmmggkk...",
        "..kmtthhttggdk..",
        "..ktwhgggggmdk..",
        ".kmhhggddgggmdk.",
        ".kmtggdttdggmdk.",
        ".kmgddthhtddmdk.",
        ".kgddthmmhtddsk.",
        ".kgdtmgddgmtssk.",
        ".kdggddssddsgsk.",
        "..kddssssssmgk..",
        "..ksdsssdgmmdk..",
        "...kkdggmmdkk...",
        ".....kkkkkk.....",
        "................",
    ], dict(k="081c1d", s="0a2b2c", d="0d4241", g="126158", m="219580",
            t="50c9ad", h="99f2d5", w="ecfff3"))


def pick(level):
    # Forja. O aço, a braçadeira de latão e o cabo de nogueira ficam frios.
    # O calor avança pelo bico e pela face do martelo e recua no último quadro.
    edge, glow, tip = [
        ("93301e", "e95120", "ff9528"),
        ("da471a", "ff9024", "ffd352"),
        ("ff7f16", "ffca35", "fff5af"),
        ("bc391b", "ff7020", "ffb433"),
    ][level]
    im = pixels([
        ".....kkkkk...bb.",
        "...kkwwwwik.bacb",
        "..kgghhhiiskbcb.",
        ".ktggeessiwikb..",
        ".kgekkkksqlhsk..",
        ".kkk....kkksikk.",
        ".......blqbkwwik",
        "......baqb.kisik",
        ".....bacb..keggk",
        "....bdcb...ktttk",
        "...bamb....kkkkk",
        "..bdcb..........",
        ".blqb...........",
        "bacb............",
        "bcb.............",
        ".b..............",
    ], dict(k="282331", w="fffdf0", h="dde7ef", i="a3b2c5", s="62637d",
            l="ffe48a", q="ca8628", b="321e20", a="cb8346", c="754024",
            d="965135", m="4c2d24", e=edge, g=glow, t=tip))
    # Uma única faísca sobe da face sem voltar para baixo ao fechar o ciclo.
    if level:
        color = ("fff09d", "ffbb36", "ff7b21")[level - 1]
        im.putpixel((15, 5 - level), (*bytes.fromhex(color), 255))
    return im


def chute():
    im = sprite()
    d = ImageDraw.Draw(im)
    for x in (2,10,21,29):
        d.line((x,14,14 if x<16 else 17,26),'#b5d2e9')
    d.rectangle((13,24,18,29),'#99401e')
    d.rectangle((14,24,17,27),'#ffbb40')
    d.line((15,24,15,27),'#fff4c2')
    d.polygon([(2,15),(3,10),(7,5),(12,3),(19,3),(24,5),(28,10),(29,15)],'#12668a')
    for a,b in [(2,9),(10,21),(22,29)]:
        d.ellipse((a,10,b,16), '#174866')
    for x in range(2,30):
        u=min(x,31-x)
        top=[0,0,13,10,8,7,6,5,5,4,4,4,3,3,3,3][u]
        for y in range(top,15):
            if u>=10+(14-y)//3:
                col=['#ffd16a','#ff8327','#da3a20','#9e2730']
            elif u>=6+(14-y)//3:
                col=['#ffffff','#e2fcff','#92d4e4','#4489a7']
            else:
                col=['#6dfff4','#14d6dc','#0097bc','#08577e']
            d.point((x,y),col[0 if y-top<2 else 1 if y<10 else 2 if y<13 else 3])
    return outline(im)


pearl().save(ITEM/'perola_superficie.png')
chute().save(ITEM/'paraquedas.png')
frames=Image.new('RGBA',(16,64))
for i in range(4):
    frames.paste(pick(i),(0,16*i))
frames.save(ITEM/'picareta_quente.png')
write(ITEM/'picareta_quente.png.mcmeta',{'animation':{'frametime':5,'frames':[0,1,2,3]}})

for key,base,cmd in [('paraquedas','elytra',1412110),('perola_superficie','ender_pearl',1412111),
                     ('picareta_quente','iron_pickaxe',1412112)]:
    parent='minecraft:item/'+('handheld' if base=='iron_pickaxe' else 'generated')
    model='planetaterra:item/'+key
    write(PT/f'items/{key}.json',{'model':{'type':'minecraft:model','model':model}})
    write(PT/f'models/item/{key}.json',{'parent':parent,'textures':{'layer0':model}})
    # O último limite devolve os outros valores ao modelo normal da versão antiga.
    overrides=[]
    if base=='elytra':
        overrides.append({'predicate':{'broken':1},'model':'minecraft:item/broken_elytra'})
    overrides.extend([{'predicate':{'custom_model_data':cmd},'model':model},
                      {'predicate':{'custom_model_data':cmd+1},'model':'minecraft:item/'+base}])
    if base=='elytra':
        overrides.append({'predicate':{'custom_model_data':cmd+1,'broken':1},'model':'minecraft:item/broken_elytra'})
    write(JAVA/f'papel_legado/assets/minecraft/models/item/{base}.json',
          {'parent':parent,'textures':{'layer0':'minecraft:item/'+base},'overrides':overrides})

# UV da asa: faces de 10 x 20 em (24,2) e (36,2), com quatro texels por unidade.
wings=Image.new('RGBA',(256,128))
d=ImageDraw.Draw(wings)
d.rectangle((88,0,183,87),'#123550')
for x0 in (96,144):
    for x in range(40):
        for y in range(80):
            u=x if x0==96 else 39-x
            t=u-0.035*y
            row=0 if y<6 else 1 if y<37 else 2 if y<61 else 3
            if t<10: colors=['#ffe68e','#ffa128','#ed571b','#c4302a']
            elif t<16: colors=['#ffffff','#efffff','#acd9ed','#70b1cc']
            elif t<29: colors=['#81fff1','#12d6da','#00a0bc','#067096']
            else: colors=['#2ea8c6','#12658e','#193960','#192440']
            color=colors[row]
            if u%10==0: color='#15567a'
            if 37<=y<=40 and abs(u-20)<17: color='#173755'
            if 8<=y-abs(u-20)<=11 and abs(u-20)<13: color='#f3ffff'
            if y>58 and abs(u-20) in ((78-y)//2,(80-y)//2):color='#baf6ff'
            if y>=77 or u<2 or u>=38 or y<2:color='#102039'
            d.point((x0+x,8+y),color)
p=PT/'textures/entity/equipment/wings/paraquedas.png'
p.parent.mkdir(parents=True,exist_ok=True)
wings.save(p)
for path in ('equipment','models/equipment'):
    write(PT/path/'paraquedas.json',{'layers':{'wings':[{'texture':'planetaterra:paraquedas'}]}})
