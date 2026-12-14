"""Monta PlanetaTerra-Borda.zip (Java) e PlanetaTerra-Borda.mcpack (Bedrock) a partir de java/ e bedrock/.

Ordem e data fixas: o mesmo conteúdo dá sempre o mesmo zip (e o mesmo sha1).
uso: python3 montar.py [pasta de saída]  (padrão: a raiz do repo)
"""
import hashlib
import pathlib
import sys
import zipfile

AQUI = pathlib.Path(__file__).resolve().parent
SAIDA = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else AQUI
DATA = (2026, 1, 1, 0, 0, 0)


def montar(origem: pathlib.Path, destino: pathlib.Path) -> str:
    destino.parent.mkdir(parents=True, exist_ok=True)
    with zipfile.ZipFile(destino, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        for arq in sorted(p for p in origem.rglob('*') if p.is_file()):
            info = zipfile.ZipInfo(arq.relative_to(origem).as_posix(), DATA)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = 0o644 << 16
            z.writestr(info, arq.read_bytes())
    return hashlib.sha1(destino.read_bytes()).hexdigest()


for pasta, nome in (('java', 'PlanetaTerra-Borda.zip'), ('bedrock', 'PlanetaTerra-Borda.mcpack')):
    sha1 = montar(AQUI / pasta, SAIDA / nome)
    print(f'{nome} {sha1}')
