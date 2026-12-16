"""Confere os overlays e compila os programas com os includes de cada cliente oficial.

python3 -I validar.py <pasta com VERSÃO/client.jar> <glslangValidator> [zip]
"""
from itertools import product
from math import cos, radians, sin
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZipFile
import json
import re
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
CLIENTES = Path(sys.argv[1]).resolve()
GLSLANG = Path(sys.argv[2]).resolve()
ARQUIVO = Path(sys.argv[3]) if len(sys.argv) > 3 else ROOT / "4d42ac9649b40aeb.zip"
VERSOES = ["1.21"] + [f"1.21.{i}" for i in range(1, 12)] + ["26.1", "26.1.1", "26.1.2", "26.2", "26.3"]
SHADERS = "assets/minecraft/shaders/"


def girar(ponto, elemento, inverso=False):
    giro = elemento.get("rotation")
    if not giro:
        return ponto
    a = radians(giro["angle"]) * (-1 if inverso else 1)
    origem = giro["origin"]
    i, j = (0, 1) if giro["axis"] == "z" else (1, 2)
    x, y = ponto[i] - origem[i], ponto[j] - origem[j]
    resultado = list(ponto)
    resultado[i] = origem[i] + x*cos(a) - y*sin(a)
    resultado[j] = origem[j] + x*sin(a) + y*cos(a)
    return resultado


def validar_cabos(elementos):
    cabos = [e for e in elementos if e.get("rotation", {}).get("origin", [0, -1])[1] == 2]
    assert len(cabos) == 8
    for cabo in cabos:
        x, _, z = cabo["rotation"]["origin"]
        ponta = girar([x, cabo["to"][1], z], cabo)
        for painel in elementos:
            if painel["from"][1] < 8:
                continue
            local = girar(ponta, painel, inverso=True)
            if all(a <= p <= b for a, p, b in zip(painel["from"], local, painel["to"])):
                break
        else:
            raise AssertionError(f"Cabo solto em {ponta}")


def validar_modelos(pack, cliente, dirs, formato):
    papel = "assets/minecraft/models/item/paper.json"
    modelos = [d + papel for d in dirs if d + papel in pack.namelist()]
    assert len(modelos) == int(formato <= 42)
    if modelos:
        base = "planetaterra:item/papel"
        modelo = json.loads(pack.read(modelos[0]))
        assert modelo["parent"] == base
        normal = "papel_legado/assets/planetaterra/models/item/papel.json"
        assert json.loads(pack.read(normal)) == json.loads(cliente.read(papel))
        esperados = [base, "planetaterra:item/borda", "planetaterra:item/borda_verde",
                     "planetaterra:item/borda_azul", *([base] * 9),
                     "planetaterra:item/paraquedas_aberto", base]
        for valor, esperado in enumerate(esperados, 1412100):
            destino = modelo["parent"]
            for regra in modelo["overrides"]:
                if valor >= regra["predicate"]["custom_model_data"]:
                    destino = regra["model"]
            assert destino == esperado, (valor, destino)
    raiz = "assets/planetaterra/"
    ref = "planetaterra:item/paraquedas_aberto"
    item = json.loads(pack.read(raiz + "items/paraquedas_aberto.json"))
    assert item["model"] == {"type": "minecraft:model", "model": ref}
    aberto = json.loads(pack.read(raiz + "models/item/paraquedas_aberto.json"))
    assert aberto["textures"]["tecido"] == ref
    assert aberto["display"]["fixed"]["translation"] == [0, 8, 0]
    png = pack.read(raiz + "textures/item/paraquedas_aberto.png")
    assert int.from_bytes(png[16:20], "big") == int.from_bytes(png[20:24], "big") == 128
    validar_cabos(aberto["elements"])
    for e in aberto["elements"]:
        assert all(-16 <= a < b <= 32 for a, b in zip(e["from"], e["to"]))
        if "rotation" in e:
            assert e["rotation"]["angle"] in (-45, -22.5, 22.5, 45)
            assert e["rotation"]["axis"] in ("x", "z")
        for face in e["faces"].values():
            assert face["texture"] == "#tecido"
            assert all(0 <= uv <= 16 for uv in face["uv"])

    for nome in ("borda", "borda_verde", "borda_azul"):
        item = json.loads(pack.read(raiz + "items/" + nome + ".json"))
        assert item["model"]["model"] == "planetaterra:item/" + nome
        modelo = json.loads(pack.read(raiz + "models/item/" + nome + ".json"))
        assert modelo["textures"]["borda"] == "planetaterra:item/" + nome
        assert raiz + "textures/item/" + nome + ".png" in pack.namelist()

    for nome, material, cmd in (("paraquedas", "elytra", 1412110),
                               ("perola_superficie", "ender_pearl", 1412111),
                               ("picareta_quente", "iron_pickaxe", 1412112)):
        ref = "planetaterra:item/" + nome
        item = json.loads(pack.read(raiz + "items/" + nome + ".json"))
        assert item["model"]["model"] == ref
        modelo = json.loads(pack.read(raiz + "models/item/" + nome + ".json"))
        assert modelo["textures"]["layer0"] == ref
        png = raiz + "textures/item/" + nome + ".png"
        data = pack.read(png)
        lado = 32 if nome == "paraquedas" else 16
        assert int.from_bytes(data[16:20], "big") == lado
        altura = int.from_bytes(data[20:24], "big")
        if nome == "picareta_quente":
            anim = json.loads(pack.read(png + ".mcmeta"))["animation"]
            assert set(anim["frames"]) == set(range(4)) and altura == 4 * lado
        else:
            assert altura == lado
        antigo = "assets/minecraft/models/item/" + material + ".json"
        modelos = [d + antigo for d in dirs if d + antigo in pack.namelist()]
        assert len(modelos) == int(formato <= 42)
        if modelos:
            regras = json.loads(pack.read(modelos[0]))["overrides"]
            for valor in [0, cmd - 1, cmd, cmd + 1]:
                padrao = "minecraft:item/" + material
                destino = padrao
                for regra in regras:
                    pred = regra["predicate"]
                    if not pred.get("broken") and valor >= pred["custom_model_data"]:
                        destino = regra["model"]
                assert destino == (ref if valor == cmd else padrao)
    if formato >= 42:
        pasta = "models/equipment/" if formato == 42 else "equipment/"
        assert "assets/minecraft/" + pasta + "elytra.json" in cliente.namelist()
        gear = json.loads(pack.read(raiz + pasta + "paraquedas.json"))
        assert gear["layers"]["wings"] == [{"texture": "planetaterra:paraquedas"}]
        assert raiz + "textures/entity/equipment/wings/paraquedas.png" in pack.namelist()


def fontes(pack, cliente, formato):
    meta = json.loads(pack.read("pack.mcmeta"))
    dados = meta["pack"]
    assert dados["pack_format"] == dados["min_format"] == 34
    assert dados["supported_formats"] == [34, dados["max_format"]]
    assert 34 <= formato <= dados["max_format"]
    dirs = [""]
    for entrada in meta["overlays"]["entries"]:
        a, b = entrada["formats"]
        assert (a, b) == (entrada["min_format"], entrada["max_format"])
        if a <= formato <= b:
            dirs.append(entrada["directory"] + "/")

    def ler(nome, obrigatorio=False):
        for prefixo in reversed(dirs):
            caminho = prefixo + SHADERS + nome
            if caminho in pack.namelist():
                return pack.read(caminho).decode()
        assert not obrigatorio, (formato, nome)
        return cliente.read(SHADERS + nome).decode()

    def expandir(nome, obrigatorio=False):
        def incluir(m):
            assert m[1] == ("include" if formato >= 97 else "moj_import"), m[0]
            conteudo = expandir("include/" + m[2])
            return re.sub(r"^#version .*", "", conteudo, flags=re.M)
        return re.sub(r"^\s*#(moj_import|include) <(?:minecraft:)?([^>]+)>", incluir, ler(nome, obrigatorio), flags=re.M)
    return dirs, expandir


def opcoes(formato, texto):
    if formato < 97:
        yield ""
        if formato >= 76 and not texto:
            yield "ALPHA_CUTOUT=0.1"
        if texto and formato == 88:
            yield "IS_GUI"
            yield "IS_SEE_THROUGH"
        return
    bases = ["", "IS_GUI", "IS_SEE_THROUGH", "IS_GRAYSCALE", "IS_GUI IS_GRAYSCALE"] if texto else [
        "", "ALPHA_CUTOUT=0.1", "GLINT", "GLINT GLINT_SPECIAL ALPHA_CUTOUT=0.1"]
    for base in bases:
        yield base
        for n, fase in product([4, 8, 16], ["OIT_ALPHA_ONLY OIT_DEPTH_BOUNDS",
                "OIT_ALPHA_ONLY OIT_TRANSMITTANCE", "OIT_ACCUMULATE"]):
            defines = (f"{base} OIT {fase} OIT_COEFF_COUNT={n} OIT_COEFF_ATTACHMENT_COUNT={n//4} "
                       f"OIT_WAVELET_RANK={n.bit_length()-2}")
            yield defines
            yield defines + " RENDERPEARL_DEPTH_IS_ZERO_TO_ONE RENDERPEARL_EXPLICIT_DEPTH_INVARIANCE"


def validar(versao, pack, tmp):
    with ZipFile(CLIENTES / versao / "client.jar") as cliente:
        info = json.loads(cliente.read("version.json"))
        assert info["id"] == versao
        v = info["pack_version"]
        formato = v.get("resource_major", v.get("resource"))
        dirs, expandir = fontes(pack, cliente, formato)
        validar_modelos(pack, cliente, dirs, formato)
        total = 0
        for texto in (False, True):
            if texto:
                nome = "text" if formato >= 88 else "rendertype_text"
            else:
                nome = "item" if formato >= 76 else "rendertype_item_entity_translucent_cull"
            base = "core/" + nome
            assert SHADERS + base + ".vsh" in cliente.namelist()
            vert = expandir(base + ".vsh", True)
            frag = expandir(base + ".fsh", not texto)
            assert ("ptHud(" if texto else "ptProjetar(") in vert
            assert texto or "ptParede(" in frag
            flags = ["-V", "-R", "--auto-map-bindings", "--auto-map-locations"] if formato >= 97 else []
            for ext, src in (("vert", vert), ("frag", frag)):
                (tmp / ("teste." + ext)).write_text(src)
            for opcao in opcoes(formato, texto):
                cmd = [str(GLSLANG), "-l", *flags, *["-D" + x for x in opcao.split()], "teste.vert", "teste.frag"]
                teste = subprocess.run(cmd, cwd=tmp, capture_output=True, text=True)
                if teste.returncode:
                    raise ValueError((versao, nome, opcao, teste.stdout, teste.stderr))
                total += 1
        print(versao, formato, *dirs[1:], total, "combinações verificadas")
        return total


with ZipFile(ARQUIVO) as pack, TemporaryDirectory() as tmp:
    assert pack.testzip() is None
    total = sum(validar(ver, pack, Path(tmp)) for ver in VERSOES)
    print(len(VERSOES), "clientes,", total, "combinações")
